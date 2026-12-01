#!/usr/bin/env python3
"""
Orchestration script for JSON to PostgreSQL upload process
Handles creation, validation, and reporting of transformation data
"""
import os
import sys
import json
import psycopg2
from datetime import datetime
from pathlib import Path
from psycopg2.extras import RealDictCursor
from dotenv import load_dotenv

# Load environment variables
load_dotenv()

# Database configuration from environment variables
DB_CONFIG = {
    "host": os.getenv("POSTGRES_HOST", "localhost"),
    "database": os.getenv("POSTGRES_DATABASE", "biomassdb"),
    "user": os.getenv("POSTGRES_USER"),
    "password": os.getenv("POSTGRES_PASSWORD"),
    "port": int(os.getenv("POSTGRES_PORT", "5432"))
}

# User and status configuration from environment variables
USER_EMAIL = os.getenv("DEFAULT_USER_EMAIL", "transformarai@example.invalid")
TRANSFORMATION_STATUS = os.getenv("DEFAULT_TRANSFORMATION_STATUS", "DRAFT")
DEFAULT_PICTURE_URL = "https://transformar.bio/static/img/transformations/1.jpg"

class TransformationOrchestrator:
    """Main orchestrator for transformation data upload and validation"""
    
    def __init__(self, json_directory="data/reference/format_transformarBio_test"):
        self.json_directory = json_directory
        self.conn = None
        self.results = {
            'successful_imports': [],
            'failed_imports': [],
            'validation_results': [],
            'total_processed': 0,
            'errors': []
        }
        
        # Validate environment variables
        self._validate_environment()
    
    def _validate_environment(self):
        """Validate required environment variables"""
        required_vars = ["POSTGRES_USER", "POSTGRES_PASSWORD"]
        missing_vars = [var for var in required_vars if not os.getenv(var)]
        if missing_vars:
            raise ValueError(f"Missing required environment variables: {', '.join(missing_vars)}")
    
    def connect_to_database(self):
        """Connect to PostgreSQL database"""
        try:
            self.conn = psycopg2.connect(**DB_CONFIG, cursor_factory=RealDictCursor)
            print("✓ Database connection established")
            return True
        except Exception as e:
            print(f"✗ Database connection failed: {e}")
            self.results['errors'].append(f"Database connection failed: {e}")
            return False
    
    def verify_user_exists(self):
        """Verify that the target user exists in the database"""
        cursor = self.conn.cursor()
        
        try:
            cursor.execute('SELECT email, username, given_name, family_name FROM "User" WHERE email = %s', (USER_EMAIL,))
            user = cursor.fetchone()
            
            if user:
                print(f"✓ User verified: {user['given_name']} {user['family_name']} ({user['email']})")
                return True
            else:
                print(f"✗ User {USER_EMAIL} not found in database")
                self.results['errors'].append(f"User {USER_EMAIL} not found")
                return False
        except Exception as e:
            print(f"✗ Error verifying user: {e}")
            self.results['errors'].append(f"User verification failed: {e}")
            return False
    
    def scan_json_directory(self):
        """Scan and validate JSON directory"""
        if not os.path.exists(self.json_directory):
            print(f"✗ Directory {self.json_directory} not found!")
            self.results['errors'].append(f"Directory not found: {self.json_directory}")
            return []
        
        json_files = [f for f in os.listdir(self.json_directory) if f.endswith('.json')]
        json_files.sort()  # Process in order
        
        print(f"✓ Found {len(json_files)} JSON files in {self.json_directory}")
        
        # Validate JSON structure of first few files
        sample_size = min(3, len(json_files))
        for i, json_file in enumerate(json_files[:sample_size]):
            file_path = os.path.join(self.json_directory, json_file)
            if not self._validate_json_structure(file_path):
                print(f"⚠ Warning: {json_file} has invalid JSON structure")
        
        return json_files
    
    def _validate_json_structure(self, file_path):
        """Validate basic JSON structure"""
        try:
            with open(file_path, 'r', encoding='utf-8') as f:
                data = json.load(f)
            
            # Check for required top-level sections
            required_sections = ['basic_information', 'transformation_process', 'scalability', 
                               'sustainability', 'market', 'regulations']
            
            for section in required_sections:
                if section not in data:
                    return False
            
            return True
        except Exception as e:
            print(f"  JSON validation error in {os.path.basename(file_path)}: {e}")
            return False
    
    def create_transformation_metadata(self, picture_url=None):
        """Create a TransformationMetadata record and return its ID"""
        cursor = self.conn.cursor()
        
        if picture_url is None:
            picture_url = DEFAULT_PICTURE_URL
        
        cursor.execute("""
            INSERT INTO "TransformationMetadata" (picture)
            VALUES (%s)
            RETURNING id;
        """, (picture_url,))
        
        metadata_id = cursor.fetchone()['id']
        self.conn.commit()
        return metadata_id
    
    def insert_transformation(self, json_data, metadata_id, log_description):
        """Insert JSON data into UserTransformationOBJ table"""
        cursor = self.conn.cursor()
        
        cursor.execute("""
            INSERT INTO "UserTransformationOBJ" 
            (id_user, transformation_obj, status, id_metadata, log_description, created_at)
            VALUES (%s, %s, %s, %s, %s, %s)
            RETURNING id_transformation;
        """, (
            USER_EMAIL,
            json.dumps(json_data),
            TRANSFORMATION_STATUS,
            metadata_id,
            log_description,
            datetime.now()
        ))
        
        transformation_id = cursor.fetchone()['id_transformation']
        self.conn.commit()
        return transformation_id
    
    def process_single_file(self, json_file):
        """Process a single JSON file"""
        file_path = os.path.join(self.json_directory, json_file)
        
        try:
            # Read and validate JSON
            with open(file_path, 'r', encoding='utf-8') as f:
                json_data = json.load(f)
            
            # Extract species name for logging
            species_name = json_data.get('basic_information', {}).get('producing_species_name', 'Unknown')
            products = json_data.get('transformation_process', {}).get('products_or_services', ['Unknown'])
            first_product = products[0] if products else 'Unknown'
            
            # Create metadata record
            metadata_id = self.create_transformation_metadata()
            
            # Insert transformation
            log_description = f"Imported {species_name} - {first_product} from {json_file} via orchestration script"
            transformation_id = self.insert_transformation(json_data, metadata_id, log_description)
            
            success_info = {
                'file': json_file,
                'transformation_id': transformation_id,
                'metadata_id': metadata_id,
                'species_name': species_name,
                'first_product': first_product
            }
            
            self.results['successful_imports'].append(success_info)
            print(f"  ✓ {json_file} -> ID {transformation_id}: {species_name} - {first_product}")
            
            return True
            
        except Exception as e:
            error_info = {
                'file': json_file,
                'error': str(e)
            }
            self.results['failed_imports'].append(error_info)
            print(f"  ✗ {json_file}: {e}")
            self.conn.rollback()
            return False
    
    def process_all_files(self, json_files):
        """Process all JSON files"""
        print(f"\n=== PROCESSING {len(json_files)} FILES ===")
        
        for json_file in json_files:
            self.process_single_file(json_file)
            self.results['total_processed'] += 1
    
    def validate_imports(self):
        """Validate that all imports were successful and data is accessible"""
        print(f"\n=== VALIDATING {len(self.results['successful_imports'])} IMPORTS ===")
        cursor = self.conn.cursor()
        
        for import_info in self.results['successful_imports']:
            transformation_id = import_info['transformation_id']
            
            try:
                cursor.execute("""
                    SELECT 
                        id_transformation,
                        id_user,
                        status,
                        created_at,
                        jsonb_extract_path_text(transformation_obj, 'basic_information', 'producing_species_name') as species_name,
                        jsonb_extract_path_text(transformation_obj, 'transformation_process', 'products_or_services', '0') as first_product,
                        jsonb_extract_path_text(transformation_obj, 'market', 'economical_estimated_value') as market_value
                    FROM "UserTransformationOBJ"
                    WHERE id_transformation = %s;
                """, (transformation_id,))
                
                result = cursor.fetchone()
                if result:
                    validation_result = {
                        'file': import_info['file'],
                        'transformation_id': transformation_id,
                        'validated': True,
                        'species_name': result['species_name'],
                        'first_product': result['first_product'],
                        'market_value': result['market_value'],
                        'status': result['status']
                    }
                    self.results['validation_results'].append(validation_result)
                    print(f"  ✓ ID {transformation_id}: {result['species_name']} - {result['first_product']} (${result['market_value']})")
                else:
                    validation_result = {
                        'file': import_info['file'],
                        'transformation_id': transformation_id,
                        'validated': False,
                        'error': 'Record not found after insert'
                    }
                    self.results['validation_results'].append(validation_result)
                    print(f"  ✗ ID {transformation_id}: Record not found!")
                    
            except Exception as e:
                validation_result = {
                    'file': import_info['file'],
                    'transformation_id': transformation_id,
                    'validated': False,
                    'error': str(e)
                }
                self.results['validation_results'].append(validation_result)
                print(f"  ✗ ID {transformation_id}: Validation error - {e}")
    
    def generate_summary_report(self):
        """Generate comprehensive summary report"""
        print(f"\n{'='*60}")
        print("ORCHESTRATION SUMMARY REPORT")
        print(f"{'='*60}")
        print(f"Execution Time: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
        print(f"Target Directory: {self.json_directory}")
        print(f"Target User: {USER_EMAIL}")
        print(f"Target Status: {TRANSFORMATION_STATUS}")
        print(f"Database: {DB_CONFIG['database']} @ {DB_CONFIG['host']}")
        
        print(f"\n📊 PROCESSING STATISTICS")
        print(f"Total Files Processed: {self.results['total_processed']}")
        print(f"Successful Imports: {len(self.results['successful_imports'])}")
        print(f"Failed Imports: {len(self.results['failed_imports'])}")
        print(f"Validation Success: {len([v for v in self.results['validation_results'] if v.get('validated', False)])}")
        
        success_rate = (len(self.results['successful_imports']) / max(1, self.results['total_processed'])) * 100
        print(f"Success Rate: {success_rate:.1f}%")
        
        if self.results['failed_imports']:
            print(f"\n❌ FAILED IMPORTS:")
            for fail in self.results['failed_imports']:
                print(f"  - {fail['file']}: {fail['error']}")
        
        if self.results['errors']:
            print(f"\n⚠️ SYSTEM ERRORS:")
            for error in self.results['errors']:
                print(f"  - {error}")
        
        print(f"\n✅ SUCCESSFUL TRANSFORMATIONS:")
        species_count = {}
        for success in self.results['successful_imports']:
            species = success['species_name']
            species_count[species] = species_count.get(species, 0) + 1
            print(f"  - ID {success['transformation_id']}: {success['species_name']} - {success['first_product']}")
        
        if species_count:
            print(f"\n🔬 SPECIES BREAKDOWN:")
            for species, count in species_count.items():
                print(f"  - {species}: {count} transformations")
    
    def run_full_orchestration(self):
        """Run the complete orchestration process"""
        print("🚀 STARTING JSON TO POSTGRESQL ORCHESTRATION")
        print(f"Target Directory: {self.json_directory}")
        print(f"Target User: {USER_EMAIL}")
        print(f"Target Status: {TRANSFORMATION_STATUS}")
        print("-" * 60)
        
        try:
            # Step 1: Connect to database
            if not self.connect_to_database():
                return False
            
            # Step 2: Verify user exists
            if not self.verify_user_exists():
                return False
            
            # Step 3: Scan and validate JSON directory
            json_files = self.scan_json_directory()
            if not json_files:
                print("✗ No JSON files found to process")
                return False
            
            # Step 4: Process all files
            self.process_all_files(json_files)
            
            # Step 5: Validate imports
            if self.results['successful_imports']:
                self.validate_imports()
            
            # Step 6: Generate report
            self.generate_summary_report()
            
            return len(self.results['successful_imports']) > 0
            
        except Exception as e:
            print(f"💥 ORCHESTRATION FAILED: {e}")
            self.results['errors'].append(f"Orchestration failure: {e}")
            return False
        
        finally:
            if self.conn:
                self.conn.close()
                print(f"\n🔌 Database connection closed")

def main():
    """Main entry point"""
    import argparse
    
    parser = argparse.ArgumentParser(description='Orchestrate JSON to PostgreSQL upload process')
    parser.add_argument('--directory', '-d', 
                       default='data/reference/format_transformarBio_test',
                       help='Directory containing JSON files to upload')
    parser.add_argument('--dry-run', 
                       action='store_true',
                       help='Validate setup without importing data')
    
    args = parser.parse_args()
    
    try:
        orchestrator = TransformationOrchestrator(args.directory)
        
        if args.dry_run:
            print("🔍 DRY RUN MODE - No data will be imported")
            success = orchestrator.connect_to_database()
            success = success and orchestrator.verify_user_exists()
            json_files = orchestrator.scan_json_directory()
            if json_files:
                print(f"✓ Ready to process {len(json_files)} files")
            print("🏁 Dry run completed")
            return success
        else:
            return orchestrator.run_full_orchestration()
    
    except KeyboardInterrupt:
        print("\n⛔ Process interrupted by user")
        return False
    except Exception as e:
        print(f"💥 Unexpected error: {e}")
        return False

if __name__ == "__main__":
    success = main()
    sys.exit(0 if success else 1)