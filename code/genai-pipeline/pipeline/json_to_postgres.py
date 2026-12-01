#!/usr/bin/env python3
"""
Script to upload JSON files from data/reference/format_transformarBio_test/ to PostgreSQL
Inserts data into UserTransformationOBJ table with proper relationships
"""
import psycopg2
import json
import os
from datetime import datetime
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
JSON_DIRECTORY = "data/reference/format_transformarBio_test"

# Validate required environment variables
required_vars = ["POSTGRES_USER", "POSTGRES_PASSWORD"]
missing_vars = [var for var in required_vars if not os.getenv(var)]
if missing_vars:
    raise ValueError(f"Missing required environment variables: {', '.join(missing_vars)}")

def connect_to_db():
    """Connect to PostgreSQL database"""
    try:
        conn = psycopg2.connect(**DB_CONFIG, cursor_factory=RealDictCursor)
        return conn
    except Exception as e:
        print(f"Error connecting to database: {e}")
        return None

def create_transformation_metadata(conn, picture_url="https://transformar.bio/static/img/transformations/1.jpg"):
    """Create a TransformationMetadata record and return its ID"""
    cursor = conn.cursor()
    
    cursor.execute("""
        INSERT INTO "TransformationMetadata" (picture)
        VALUES (%s)
        RETURNING id;
    """, (picture_url,))
    
    metadata_id = cursor.fetchone()['id']
    conn.commit()
    return metadata_id

def insert_user_transformation_obj(conn, user_email, json_data, metadata_id, status="DRAFT", log_description="Imported from AI-generated analysis"):
    """Insert JSON data into UserTransformationOBJ table"""
    cursor = conn.cursor()
    
    cursor.execute("""
        INSERT INTO "UserTransformationOBJ" 
        (id_user, transformation_obj, status, id_metadata, log_description, created_at)
        VALUES (%s, %s, %s, %s, %s, %s)
        RETURNING id_transformation;
    """, (
        user_email,
        json.dumps(json_data),  # Convert to JSON string for jsonb storage
        status,
        metadata_id,
        log_description,
        datetime.now()
    ))
    
    transformation_id = cursor.fetchone()['id_transformation']
    conn.commit()
    return transformation_id

def process_json_file(conn, file_path):
    """Process a single JSON file and insert into database"""
    print(f"Processing {file_path}...")
    
    try:
        # Read JSON file
        with open(file_path, 'r', encoding='utf-8') as f:
            json_data = json.load(f)
        
        # Create metadata record
        picture_url = ""  # Could extract from JSON if needed
        metadata_id = create_transformation_metadata(conn, picture_url)
        print(f"  Created TransformationMetadata with ID: {metadata_id}")
        
        # Insert UserTransformationOBJ
        transformation_id = insert_user_transformation_obj(
            conn, 
            USER_EMAIL, 
            json_data, 
            metadata_id, 
            TRANSFORMATION_STATUS,
            f"Imported from {os.path.basename(file_path)} via AI analysis pipeline"
        )
        print(f"  Created UserTransformationOBJ with ID: {transformation_id}")
        
        return transformation_id
        
    except Exception as e:
        print(f"  Error processing {file_path}: {e}")
        conn.rollback()
        return None

def process_all_json_files(conn, directory):
    """Process all JSON files in the specified directory"""
    if not os.path.exists(directory):
        print(f"Directory {directory} not found!")
        return []
    
    json_files = [f for f in os.listdir(directory) if f.endswith('.json')]
    json_files.sort()  # Process in order
    
    print(f"Found {len(json_files)} JSON files to process")
    
    successful_imports = []
    failed_imports = []
    
    for json_file in json_files:
        file_path = os.path.join(directory, json_file)
        transformation_id = process_json_file(conn, file_path)
        
        if transformation_id:
            successful_imports.append((json_file, transformation_id))
        else:
            failed_imports.append(json_file)
    
    return successful_imports, failed_imports

def verify_imports(conn, transformation_ids):
    """Verify that the imported records exist and are accessible"""
    cursor = conn.cursor()
    
    print(f"\nVerifying {len(transformation_ids)} imported records...")
    
    for filename, trans_id in transformation_ids:
        cursor.execute("""
            SELECT 
                id_transformation,
                id_user,
                status,
                created_at,
                jsonb_extract_path_text(transformation_obj, 'basic_information', 'producing_species_name') as species_name,
                jsonb_extract_path_text(transformation_obj, 'transformation_process', 'products_or_services', '0') as first_product
            FROM "UserTransformationOBJ"
            WHERE id_transformation = %s;
        """, (trans_id,))
        
        result = cursor.fetchone()
        if result:
            print(f"  ✓ {filename} -> ID {trans_id}: {result['species_name']} - {result['first_product']}")
        else:
            print(f"  ✗ {filename} -> ID {trans_id}: Not found!")

def main():
    print("Starting JSON to PostgreSQL upload process...")
    print(f"Target user: {USER_EMAIL}")
    print(f"Status: {TRANSFORMATION_STATUS}")
    print(f"Directory: {JSON_DIRECTORY}")
    
    conn = connect_to_db()
    if not conn:
        return
    
    try:
        # Process all JSON files
        successful_imports, failed_imports = process_all_json_files(conn, JSON_DIRECTORY)
        
        # Report results
        print(f"\n=== IMPORT RESULTS ===")
        print(f"Successful: {len(successful_imports)}")
        print(f"Failed: {len(failed_imports)}")
        
        if failed_imports:
            print(f"Failed files: {', '.join(failed_imports)}")
        
        if successful_imports:
            # Verify imports
            verify_imports(conn, successful_imports)
            
            print(f"\n=== SUMMARY ===")
            print(f"Successfully imported {len(successful_imports)} transformations:")
            for filename, trans_id in successful_imports:
                print(f"  - {filename} -> UserTransformationOBJ ID: {trans_id}")
    
    except Exception as e:
        print(f"Error during processing: {e}")
        conn.rollback()
    
    finally:
        conn.close()

if __name__ == "__main__":
    main()