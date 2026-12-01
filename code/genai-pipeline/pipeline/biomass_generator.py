#!/usr/bin/env python3
"""
Biomass Generator for TransformarBioAI
======================================

This script reads biomass species data from an Excel database and runs the complete
LLM analysis pipeline for each species. It provides configurable options for:
- LLM model selection
- Output directory location
- Batch processing controls
- Error handling and logging

Features:
- Reads from data/input/biomass_db.xlsx
- Supports all TransformarBioAI LLM providers
- Configurable batch processing
- Comprehensive error handling
- Progress tracking and resumption
- Detailed logging and reporting

Author: TransformarBioAI Team
Project: BID-funded USFQ biomass revalorization research
"""

import json
import os
import sys
import argparse
from datetime import datetime
from pathlib import Path
from typing import Dict, Any, List, Optional, Tuple
import traceback

# Core TransformarBioAI imports
try:
    from controllers.improved_main_controller import ImprovedBiomassController
    from llm.llm_factory import LLMFactory
    import pandas as pd
except ImportError as e:
    print(f"❌ Error importing required modules: {e}")
    print("Please ensure you're running this script from the TransformarBioAI project directory")
    print("and that all dependencies from requirements.txt are installed.")
    sys.exit(1)


class BiomassGenerator:
    """
    Main class for generating biomass analyses from Excel database.

    This class handles the complete workflow from reading Excel data to
    running LLM analyses for multiple biomass species.
    """

    def __init__(self,
                 excel_file: str = "data/input/biomass_db.xlsx",
                 model_name: str = "Perplexity",
                 output_dir: str = "output/analyses",
                 batch_size: int = 5,
                 max_species: int = None):
        """
        Initialize the BiomassGenerator.

        Args:
            excel_file (str): Path to Excel database file
            model_name (str): LLM model to use for analysis
            output_dir (str): Directory for output files
            batch_size (int): Number of species to process in each batch
            max_species (int): Maximum number of species to process (None = all)
        """
        self.excel_file = excel_file
        self.model_name = model_name
        self.output_dir = output_dir
        self.batch_size = batch_size
        self.max_species = max_species

        # Create output directory
        Path(self.output_dir).mkdir(parents=True, exist_ok=True)

        # Initialize logging
        self.log_file = os.path.join(self.output_dir, f"biomass_generator_{datetime.now().strftime('%Y%m%d_%H%M%S')}.log")
        self.processed_species = []
        self.failed_species = []
        self.skipped_species = []

        print(f"🚀 BiomassGenerator initialized")
        print(f"   📊 Excel file: {self.excel_file}")
        print(f"   🤖 Model: {self.model_name}")
        print(f"   📁 Output directory: {self.output_dir}")
        print(f"   📦 Batch size: {self.batch_size}")
        print(f"   🔢 Max species: {self.max_species or 'All'}")

    def load_biomass_database(self) -> pd.DataFrame:
        """
        Load and validate the Excel database.

        Returns:
            pd.DataFrame: Loaded biomass data

        Raises:
            FileNotFoundError: If Excel file doesn't exist
            ValueError: If required columns are missing
        """
        try:
            if not os.path.exists(self.excel_file):
                raise FileNotFoundError(f"Excel database not found: {self.excel_file}")

            # Read the Excel file
            df = pd.read_excel(self.excel_file)

            # Check required columns
            required_columns = ['species', 'common_name', 'raw_organic_material', 'main_country']
            missing_columns = [col for col in required_columns if col not in df.columns]

            if missing_columns:
                print(f"⚠️  Missing required columns: {missing_columns}")
                print(f"Available columns: {df.columns.tolist()}")
                # Try alternative column names
                alt_mappings = {
                    'common_name': ['common_names', 'common name', 'name'],
                    'raw_organic_material': ['organic_material', 'material', 'biomass_type'],
                    'main_country': ['country', 'countries', 'location']
                }

                for req_col, alternatives in alt_mappings.items():
                    if req_col in missing_columns:
                        for alt_col in alternatives:
                            if alt_col in df.columns:
                                df[req_col] = df[alt_col]
                                missing_columns.remove(req_col)
                                print(f"✅ Mapped {alt_col} → {req_col}")
                                break

                if missing_columns:
                    raise ValueError(f"Required columns still missing after mapping: {missing_columns}")

            # Handle optional TRL column
            if 'trl_eu_0' not in df.columns:
                if 'trl' in df.columns:
                    df['trl_eu_0'] = df['trl']
                elif 'TRL' in df.columns:
                    df['trl_eu_0'] = df['TRL']
                else:
                    df['trl_eu_0'] = 'TRL-5'  # Default value
                    print("⚠️  No TRL column found, using default TRL-5")

            # Clean and validate data
            df = df.dropna(subset=required_columns)
            df = df.drop_duplicates(subset=['species'])

            print(f"✅ Loaded {len(df)} species from database")
            print(f"   Columns: {df.columns.tolist()}")

            # Log sample data
            self._log_message(f"Loaded {len(df)} species from {self.excel_file}")
            self._log_message(f"Sample species: {df['species'].head().tolist()}")

            return df

        except Exception as e:
            error_msg = f"Failed to load database: {e}"
            print(f"❌ {error_msg}")
            self._log_message(f"ERROR: {error_msg}")
            raise

    def convert_to_biomass_format(self, row: pd.Series) -> Dict[str, Any]:
        """
        Convert a database row to TransformarBioAI biomass format.

        Args:
            row (pd.Series): Database row

        Returns:
            Dict[str, Any]: Formatted biomass data
        """
        return {
            "Biomass": [
                {
                    "species": str(row['species']).strip(),
                    "common_name": str(row['common_name']).strip(),
                    "raw_organic_material": str(row['raw_organic_material']).strip(),
                    "main_country": str(row['main_country']).strip(),
                    "trl_eu_0": str(row.get('trl_eu_0', 'TRL-5')).strip()
                }
            ]
        }

    def process_single_species(self, species_data: Dict[str, Any]) -> Tuple[bool, str, str]:
        """
        Process a single species through the analysis pipeline.

        Args:
            species_data (Dict[str, Any]): Biomass data in TransformarBioAI format

        Returns:
            Tuple[bool, str, str]: (success, output_file_path, error_message)
        """
        species_name = species_data["Biomass"][0]["species"]

        try:
            print(f"🔍 Processing: {species_name}")
            self._log_message(f"Starting analysis for {species_name}")

            # Create species-specific output directory
            species_output_dir = os.path.join(self.output_dir, f"species_{species_name.replace(' ', '_')}")

            # Initialize controller for this species
            controller = ImprovedBiomassController(
                model_name=self.model_name,
                output_dir=species_output_dir
            )

            # Run the analysis
            output_file = controller.run_analysis(
                prompts_to_use=None,  # Use default prompts
                initial_biomass_data=species_data
            )

            if output_file and os.path.exists(output_file):
                print(f"✅ {species_name}: Analysis completed")
                print(f"   📄 Output: {output_file}")
                self._log_message(f"SUCCESS: {species_name} -> {output_file}")
                return True, output_file, ""
            else:
                error_msg = "Analysis completed but no output file found"
                print(f"⚠️  {species_name}: {error_msg}")
                self._log_message(f"WARNING: {species_name} - {error_msg}")
                return False, "", error_msg

        except Exception as e:
            error_msg = f"Analysis failed: {str(e)}"
            print(f"❌ {species_name}: {error_msg}")
            self._log_message(f"ERROR: {species_name} - {error_msg}")
            self._log_message(f"TRACEBACK: {species_name} - {traceback.format_exc()}")
            return False, "", error_msg

    def process_batch(self, batch_data: List[Dict[str, Any]]) -> Dict[str, List]:
        """
        Process a batch of species.

        Args:
            batch_data (List[Dict[str, Any]]): List of biomass data

        Returns:
            Dict[str, List]: Results categorized by success/failure
        """
        batch_results = {
            'successful': [],
            'failed': [],
            'skipped': []
        }

        print(f"\n📦 Processing batch of {len(batch_data)} species...")

        for i, species_data in enumerate(batch_data, 1):
            species_name = species_data["Biomass"][0]["species"]

            # Check if already processed
            if any(result['species'] == species_name for result in self.processed_species):
                print(f"⏭️  Skipping {species_name} (already processed)")
                batch_results['skipped'].append({'species': species_name, 'reason': 'Already processed'})
                continue

            print(f"\n[{i}/{len(batch_data)}] Processing {species_name}")

            success, output_file, error_msg = self.process_single_species(species_data)

            result_entry = {
                'species': species_name,
                'timestamp': datetime.now().isoformat(),
                'output_file': output_file,
                'error_message': error_msg
            }

            if success:
                batch_results['successful'].append(result_entry)
                self.processed_species.append(result_entry)
            else:
                batch_results['failed'].append(result_entry)
                self.failed_species.append(result_entry)

        return batch_results

    def run_generation(self) -> Dict[str, Any]:
        """
        Run the complete biomass generation process.

        Returns:
            Dict[str, Any]: Summary of results
        """
        print(f"🚀 Starting biomass generation process...")
        start_time = datetime.now()

        try:
            # Load database
            df = self.load_biomass_database()

            # Apply max_species limit
            if self.max_species and len(df) > self.max_species:
                df = df.head(self.max_species)
                print(f"📊 Limited to first {self.max_species} species")

            total_species = len(df)
            print(f"📊 Total species to process: {total_species}")

            # Process in batches
            all_results = {
                'successful': [],
                'failed': [],
                'skipped': []
            }

            for batch_start in range(0, total_species, self.batch_size):
                batch_end = min(batch_start + self.batch_size, total_species)
                batch_df = df.iloc[batch_start:batch_end]

                print(f"\n{'='*60}")
                print(f"BATCH {batch_start//self.batch_size + 1}: Species {batch_start+1}-{batch_end}")
                print(f"{'='*60}")

                # Convert to biomass format
                batch_data = [self.convert_to_biomass_format(row) for _, row in batch_df.iterrows()]

                # Process batch
                batch_results = self.process_batch(batch_data)

                # Accumulate results
                for key in all_results.keys():
                    all_results[key].extend(batch_results[key])

                # Progress update
                processed_count = len(all_results['successful']) + len(all_results['failed']) + len(all_results['skipped'])
                print(f"\n📊 Progress: {processed_count}/{total_species} species processed")
                print(f"   ✅ Successful: {len(all_results['successful'])}")
                print(f"   ❌ Failed: {len(all_results['failed'])}")
                print(f"   ⏭️  Skipped: {len(all_results['skipped'])}")

            # Final summary
            end_time = datetime.now()
            duration = end_time - start_time

            summary = {
                'start_time': start_time.isoformat(),
                'end_time': end_time.isoformat(),
                'duration': str(duration),
                'total_species': total_species,
                'successful': len(all_results['successful']),
                'failed': len(all_results['failed']),
                'skipped': len(all_results['skipped']),
                'model_used': self.model_name,
                'output_directory': self.output_dir,
                'detailed_results': all_results
            }

            # Save summary
            summary_file = os.path.join(self.output_dir, f"generation_summary_{datetime.now().strftime('%Y%m%d_%H%M%S')}.json")
            with open(summary_file, 'w', encoding='utf-8') as f:
                json.dump(summary, f, indent=2, ensure_ascii=False)

            print(f"\n🎉 Generation process completed!")
            print(f"⏱️  Duration: {duration}")
            print(f"✅ Successful: {summary['successful']}/{total_species}")
            print(f"❌ Failed: {summary['failed']}/{total_species}")
            print(f"📄 Summary saved: {summary_file}")

            return summary

        except Exception as e:
            error_msg = f"Generation process failed: {e}"
            print(f"❌ {error_msg}")
            self._log_message(f"CRITICAL ERROR: {error_msg}")
            self._log_message(f"TRACEBACK: {traceback.format_exc()}")
            raise

    def _log_message(self, message: str):
        """Write a timestamped message to the log file."""
        timestamp = datetime.now().strftime('%Y-%m-%d %H:%M:%S')
        log_entry = f"[{timestamp}] {message}\n"

        with open(self.log_file, 'a', encoding='utf-8') as f:
            f.write(log_entry)


def get_available_models() -> List[str]:
    """Get list of available LLM models."""
    # Return the actual model names that work with ImprovedBiomassController
    return ["ChatGPT35", "ChatGPT4", "OpenAI_O3", "Perplexity", "Claude"]


def map_model_name(model_name: str) -> str:
    """Map user-friendly model names to internal model names."""
    # The biomass_generator.py uses user-friendly names, but ImprovedBiomassController
    # expects specific internal names. This function maps between them.
    model_mapping = {
        "ChatGPT35": "ChatGPT35",
        "ChatGPT4": "ChatGPT4",
        "OpenAI_O3": "OpenAI_O3",
        "Perplexity": "Perplexity",
        "Claude": "Claude"
    }
    return model_mapping.get(model_name, model_name)


def main():
    """Main entry point with command-line interface."""
    parser = argparse.ArgumentParser(
        description="Generate biomass analyses from Excel database",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog="""
Examples:
  # Basic usage with default settings
  python biomass_generator.py

  # Use specific model and limit species
  python biomass_generator.py --model OpenAI_O3 --max-species 10

  # Custom Excel file and output directory
  python biomass_generator.py --excel my_biomass.xlsx --output my_results

  # Large batch with different model
  python biomass_generator.py --model ChatGPT4 --batch-size 10 --max-species 50
        """
    )

    # Available models
    available_models = get_available_models()

    parser.add_argument('--excel', '-e',
                       default='data/input/biomass_db.xlsx',
                       help='Path to Excel database file (default: data/input/biomass_db.xlsx)')

    parser.add_argument('--model', '-m',
                       default='Perplexity',
                       choices=available_models,
                       help=f'LLM model to use (default: Perplexity)')

    parser.add_argument('--output', '-o',
                       default='output/analyses',
                       help='Output directory for results (default: output/analyses)')

    parser.add_argument('--batch-size', '-b',
                       type=int,
                       default=5,
                       help='Number of species to process per batch (default: 5)')

    parser.add_argument('--max-species', '-n',
                       type=int,
                       help='Maximum number of species to process (default: all)')

    parser.add_argument('--list-models',
                       action='store_true',
                       help='List available LLM models and exit')

    args = parser.parse_args()

    if args.list_models:
        print("Available LLM models:")
        for model in available_models:
            print(f"  - {model}")
        return

    print("🧬 TransformarBioAI - Biomass Generator")
    print("=====================================")

    try:
        # Initialize generator
        generator = BiomassGenerator(
            excel_file=args.excel,
            model_name=args.model,
            output_dir=args.output,
            batch_size=args.batch_size,
            max_species=args.max_species
        )

        # Run generation
        results = generator.run_generation()

        # Exit with appropriate code
        if results['failed'] == 0:
            print("🎉 All analyses completed successfully!")
            sys.exit(0)
        elif results['successful'] > 0:
            print("⚠️  Some analyses completed successfully, some failed.")
            sys.exit(1)
        else:
            print("❌ All analyses failed.")
            sys.exit(2)

    except KeyboardInterrupt:
        print("\n⚠️  Process interrupted by user")
        sys.exit(130)
    except Exception as e:
        print(f"\n❌ Critical error: {e}")
        sys.exit(1)


if __name__ == "__main__":
    main()