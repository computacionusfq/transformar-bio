#!/usr/bin/env python3
"""
Format Converter for TransformarAI and TransformarBio Data Formats

This module provides bidirectional conversion functions between two different
biomass transformation data formats:

1. TransformarAI Format: JSONL files with multiple timestamped entries containing
   LLM-generated responses organized by context sections
2. TransformarBio Format: Single JSON objects with structured sections created
   through human-filled web forms

Author: TransformarBioAI Project
"""

import json
import os
import sys
import re
import logging
from datetime import datetime
from typing import Dict, List, Any, Optional, Union
from collections import defaultdict
from pathlib import Path
import glob


class FormatConverter:
    """
    Handles conversion between TransformarAI and TransformarBio data formats.
    
    The converter maps complex nested JSONL structures from LLM responses to
    standardized JSON objects suitable for database storage and web interfaces.

    """
    
    def __init__(self, enable_logging: bool = True, log_file: str = None):
        """Initialize the converter with field mappings and defaults.

        Args:
            enable_logging: Whether to enable detailed logging
            log_file: Path to log file. If None, uses default format_converter.log
        """
        # Setup logging
        self.logger = self._setup_logging(enable_logging, log_file)

        self.default_values = {
            'biomass_class': 'R',
            'id_source_class': 1,
            'id_source_sub_class': 1,
            'id_source_type': 1,
            'id_trl_eu': 5,
            'id_location': 1,
            'economical_estimated_currency': 34,  # Assuming USD
            'production_estimated_currency': 34,
            'current_negative_impact': "N/A"
        }

        try:
            from prompts.Prompts import categorical_data
            self.categorical_data = categorical_data
        except ImportError:
            self.categorical_data = {}
        
        # Countries list for alphabetical sorting - with safe defaults
        self.countries = self.categorical_data.get('Location', {1: 'Unknown'})
        self.reverse_countries = {value: key for key, value in self.countries.items()}
        self.reverse_class = {value: key for key, value in self.categorical_data.get('Source Class', {1: 'Unknown'}).items()}
        self.reverse_subclass = {value: key for key, value in self.categorical_data.get('Source Subclass', {1: 'Unknown'}).items()}
        self.reverse_source_type = {value: key for key, value in self.categorical_data.get('Source Type', {1: 'Unknown'}).items()}
        self.reverse_TRL = {value: key for key, value in self.categorical_data.get('Technology Readiness Level (TRL-EU)', {1: 'TRL5'}).items()}
        self.reverse_biomass_class = {value: key for key, value in self.categorical_data.get("Biomass Class", {'R': 1}).items()}

        # Initialize LLM for biomass classification
        try:
            from llm.llm_factory import LLMFactory
            # Use ChatGPT35 for classification (faster and cheaper than O3)
            available_models = LLMFactory.get_available_models_config()
            if "ChatGPT35" in available_models:
                self.llm_config = available_models["ChatGPT35"]
                self.llm_api = self.llm_config['llm_api']
            else:
                self.llm_api = None
                print("Warning: ChatGPT35 not available for biomass classification")
        except ImportError:
            self.llm_api = None
            print("Warning: LLM factory not available for biomass classification")

    def _setup_logging(self, enable_logging: bool, log_file: str = None) -> logging.Logger:
        """Setup logging configuration for the format converter.

        Args:
            enable_logging: Whether to enable detailed logging
            log_file: Path to log file. If None, uses default format_converter.log

        Returns:
            logging.Logger: Configured logger instance
        """
        logger = logging.getLogger('FormatConverter')

        # Clear any existing handlers to avoid duplicates
        logger.handlers.clear()

        if not enable_logging:
            logger.disabled = True
            return logger

        logger.setLevel(logging.INFO)

        # Create formatter
        formatter = logging.Formatter(
            '%(asctime)s - %(name)s - %(levelname)s - %(message)s',
            datefmt='%Y-%m-%d %H:%M:%S'
        )

        # Console handler for important messages
        console_handler = logging.StreamHandler(sys.stdout)
        console_handler.setLevel(logging.WARNING)
        console_handler.setFormatter(formatter)
        logger.addHandler(console_handler)

        # File handler for detailed logging
        if log_file is None:
            log_file = 'output/format_converter.log'

        try:
            file_handler = logging.FileHandler(log_file, mode='a', encoding='utf-8')
            file_handler.setLevel(logging.INFO)
            file_handler.setFormatter(formatter)
            logger.addHandler(file_handler)

            logger.info(f"=== Format Converter Session Started at {datetime.now().isoformat()} ===")

        except Exception as e:
            print(f"Warning: Could not setup file logging to {log_file}: {e}")

        return logger

    def ai_to_bio_format(self, ai_file_path: str, output_file_path: str = None) -> Dict[str, Any]:
        """
        Convert TransformarAI format (JSONL) to TransformarBio format (JSON).

        Args:
            ai_file_path (str): Path to the TransformarAI JSONL file
            output_file_path (str, optional): Path for output file. If None, 
                                            generates name based on input file
        
        Returns:
            Dict[str, Any]: Converted data in TransformarBio format
        
        Raises:
            FileNotFoundError: If input file doesn't exist
            ValueError: If file format is invalid
        """
        # Load and parse AI format data
        ai_data = self._load_ai_format(ai_file_path)
        
        # Extract biomass information
        biomass_info = self._extract_biomass_info(ai_data)
        
        # Convert to Bio format
        bio_data = self._convert_to_bio_structure(biomass_info)
        
        # Save if output path provided
        if output_file_path:
            self._save_bio_format(bio_data, output_file_path)
        
        return bio_data
    
    def bio_to_ai_format(self, bio_file_path: str, output_file_path: str = None) -> List[Dict[str, Any]]:
        """
        Convert TransformarBio format (JSON) to TransformarAI format (JSONL).
        
        Args:
            bio_file_path (str): Path to the TransformarBio JSON file
            output_file_path (str, optional): Path for output file. If None,
                                            generates name based on input file
        
        Returns:
            List[Dict[str, Any]]: Converted data in TransformarAI format
        
        Raises:
            FileNotFoundError: If input file doesn't exist
            ValueError: If file format is invalid
        """
        # Load Bio format data
        bio_data = self._load_bio_format(bio_file_path)
        
        # Convert to AI format
        ai_data = self._convert_to_ai_structure(bio_data)
        
        # Save if output path provided
        if output_file_path:
            self._save_ai_format(ai_data, output_file_path)
        
        return ai_data

    def convert_folder_ai_to_bio(self, input_folder: str, output_folder: str) -> None:
        """
        Convert all JSONL files in input_folder from TransformarAI to TransformarBio format.

        Args:
            input_folder (str): Path to folder containing JSONL files
            output_folder (str): Path to folder where JSON files will be saved
        """
        self.logger.info(f"Starting AI to Bio folder conversion: {input_folder} -> {output_folder}")

        input_path = Path(input_folder)
        output_path = Path(output_folder)

        # Validate input folder
        if not input_path.exists():
            error_msg = f"Input folder does not exist: {input_folder}"
            self.logger.error(error_msg)
            raise FileNotFoundError(error_msg)

        # Create output folder if it doesn't exist
        try:
            output_path.mkdir(parents=True, exist_ok=True)
            self.logger.info(f"Created/verified output directory: {output_folder}")
        except Exception as e:
            error_msg = f"Failed to create output directory {output_folder}: {e}"
            self.logger.error(error_msg)
            raise

        # Find all JSONL files in input folder
        jsonl_files = list(input_path.glob("*.jsonl"))
        if not jsonl_files:
            message = f"No JSONL files found in {input_folder}"
            self.logger.warning(message)
            print(message)
            return

        self.logger.info(f"Found {len(jsonl_files)} JSONL files to convert")
        print(f"Found {len(jsonl_files)} JSONL files to convert")

        successful_conversions = 0
        failed_conversions = 0
        failed_files = []

        for jsonl_file in jsonl_files:
            start_time = datetime.now()
            try:
                # Generate output filename (replace .jsonl with .json)
                output_filename = output_path / f"{jsonl_file.stem}.json"

                self.logger.info(f"Starting conversion: {jsonl_file.name} -> {output_filename.name}")
                print(f"Converting {jsonl_file.name} -> {output_filename.name}")

                # Convert the file
                self.ai_to_bio_format(str(jsonl_file), str(output_filename))
                successful_conversions += 1

                elapsed_time = (datetime.now() - start_time).total_seconds()
                self.logger.info(f"✅ Successfully converted {jsonl_file.name} in {elapsed_time:.2f}s")

            except Exception as e:
                import traceback
                elapsed_time = (datetime.now() - start_time).total_seconds()

                # Get detailed traceback information
                tb_str = traceback.format_exc()
                error_type = type(e).__name__
                error_msg = str(e)

                # Extract the specific line where error occurred
                tb_lines = tb_str.strip().split('\n')
                error_location = "Unknown location"
                problematic_code = "Unknown code"

                # Find the last traceback entry that's in our code (not system libraries)
                for i, line in enumerate(tb_lines):
                    if 'File "' in line and 'format_converter.py' in line:
                        error_location = line.strip()
                        # Try to get the code line that caused the error
                        if i + 1 < len(tb_lines):
                            problematic_code = tb_lines[i + 1].strip()

                # Log comprehensive error details
                detailed_error_msg = f"❌ Failed to convert {jsonl_file.name} after {elapsed_time:.2f}s"
                self.logger.error(detailed_error_msg)
                self.logger.error(f"  Exception Type: {error_type}")
                self.logger.error(f"  Exception Message: {error_msg}")
                self.logger.error(f"  Error Location: {error_location}")
                self.logger.error(f"  Problematic Code: {problematic_code}")
                self.logger.error(f"  Full Traceback:\n{tb_str}")

                # Store detailed error info
                failed_files.append({
                    "file": jsonl_file.name,
                    "error": error_msg,
                    "error_type": error_type,
                    "location": error_location,
                    "code": problematic_code,
                    "duration": elapsed_time,
                    "traceback": tb_str
                })

                # Console output (shorter version)
                console_msg = f"❌ Failed to convert {jsonl_file.name} after {elapsed_time:.2f}s: {error_type}: {error_msg}"
                print(console_msg)
                failed_conversions += 1

        # Log final summary
        total_files = len(jsonl_files)
        success_rate = (successful_conversions / total_files * 100) if total_files > 0 else 0

        summary = f"\n✅ Folder conversion complete:"
        summary += f"\n   • Total files: {total_files}"
        summary += f"\n   • Successful: {successful_conversions} files ({success_rate:.1f}%)"
        summary += f"\n   • Failed: {failed_conversions} files"

        self.logger.info(summary)
        print(summary)

        # Log details of failed files
        if failed_files:
            self.logger.error("Failed file details:")
            for failed_file in failed_files:
                self.logger.error(f"  - {failed_file['file']}: {failed_file['error']} (took {failed_file['duration']:.2f}s)")

        self.logger.info("=== AI to Bio folder conversion session complete ===\n")

    def convert_folder_bio_to_ai(self, input_folder: str, output_folder: str) -> None:
        """
        Convert all JSON files in input_folder from TransformarBio to TransformarAI format.

        Args:
            input_folder (str): Path to folder containing JSON files
            output_folder (str): Path to folder where JSONL files will be saved
        """
        import time
        start_time = time.time()

        input_path = Path(input_folder)
        output_path = Path(output_folder)

        # Validate input folder exists
        if not input_path.exists():
            self.logger.error(f"Input folder not found: {input_folder}")
            raise FileNotFoundError(f"Input folder not found: {input_folder}")

        if not input_path.is_dir():
            self.logger.error(f"Input path is not a directory: {input_folder}")
            raise ValueError(f"Input path is not a directory: {input_folder}")

        # Create output folder if it doesn't exist
        output_path.mkdir(parents=True, exist_ok=True)
        self.logger.info(f"Output directory created/verified: {output_folder}")

        # Find all JSON files in input folder
        json_files = list(input_path.glob("*.json"))
        if not json_files:
            message = f"No JSON files found in {input_folder}"
            self.logger.warning(message)
            print(message)
            return

        self.logger.info(f"Starting bio2ai folder conversion: {len(json_files)} files from {input_folder} to {output_folder}")
        print(f"Found {len(json_files)} JSON files to convert")

        successful_conversions = 0
        failed_conversions = 0
        conversion_errors = []

        for json_file in json_files:
            file_start_time = time.time()
            try:
                # Generate output filename (replace .json with .jsonl)
                output_filename = output_path / f"{json_file.stem}.jsonl"

                self.logger.info(f"Converting {json_file.name} -> {output_filename.name}")
                print(f"Converting {json_file.name} -> {output_filename.name}")

                # Convert the file
                self.bio_to_ai_format(str(json_file), str(output_filename))
                successful_conversions += 1

                file_duration = time.time() - file_start_time
                self.logger.info(f"✅ Successfully converted {json_file.name} in {file_duration:.2f}s")

            except Exception as e:
                import traceback
                file_duration = time.time() - file_start_time
                failed_conversions += 1

                # Get detailed traceback information
                tb_str = traceback.format_exc()
                error_type = type(e).__name__
                error_msg = str(e)

                # Extract the specific line where error occurred
                tb_lines = tb_str.strip().split('\n')
                error_location = "Unknown location"
                problematic_code = "Unknown code"

                # Find the last traceback entry that's in our code (not system libraries)
                for i, line in enumerate(tb_lines):
                    if 'File "' in line and 'format_converter.py' in line:
                        error_location = line.strip()
                        # Try to get the code line that caused the error
                        if i + 1 < len(tb_lines):
                            problematic_code = tb_lines[i + 1].strip()

                # Log comprehensive error details
                detailed_error_msg = f"❌ Failed to convert {json_file.name} after {file_duration:.2f}s"
                self.logger.error(detailed_error_msg)
                self.logger.error(f"  Exception Type: {error_type}")
                self.logger.error(f"  Exception Message: {error_msg}")
                self.logger.error(f"  Error Location: {error_location}")
                self.logger.error(f"  Problematic Code: {problematic_code}")
                self.logger.error(f"  Full Traceback:\n{tb_str}")

                # Store detailed error info
                conversion_errors.append({
                    "file": json_file.name,
                    "error": error_msg,
                    "error_type": error_type,
                    "location": error_location,
                    "code": problematic_code,
                    "duration": file_duration,
                    "traceback": tb_str
                })

                # Console output (shorter version)
                console_msg = f"❌ Failed to convert {json_file.name} after {file_duration:.2f}s: {error_type}: {error_msg}"
                print(console_msg)

        total_duration = time.time() - start_time

        # Log comprehensive summary
        self.logger.info(f"Bio2AI folder conversion completed in {total_duration:.2f}s")
        self.logger.info(f"Results: {successful_conversions} successful, {failed_conversions} failed out of {len(json_files)} total files")

        if conversion_errors:
            self.logger.error("Detailed error summary:")
            for error in conversion_errors:
                self.logger.error(f"  - {error['file']}: {error['error']}")

        # Console summary
        print(f"\n✅ Conversion complete:")
        print(f"   • Successful: {successful_conversions} files")
        print(f"   • Failed: {failed_conversions} files")
        print(f"   • Total time: {total_duration:.2f}s")

    def _load_ai_format(self, file_path: str) -> List[Dict[str, Any]]:
        """Load and validate TransformarAI JSONL format."""
        entries = []
        try:
            with open(file_path, 'r', encoding='utf-8') as f:
                for line_num, line in enumerate(f, 1):
                    line = line.strip()
                    if not line:
                        continue
                    try:
                        entry = json.loads(line)
                        entries.append(entry)
                    except json.JSONDecodeError as e:
                        print(f"Warning: Invalid JSON on line {line_num}: {e}")
                        continue
        except FileNotFoundError:
            raise FileNotFoundError(f"TransformarAI file not found: {file_path}")
        except Exception as e:
            raise ValueError(f"Error reading TransformarAI file: {e}")
        
        if not entries:
            raise ValueError("No valid entries found in TransformarAI file")
        
        return entries
    
    def _load_bio_format(self, file_path: str) -> Dict[str, Any]:
        """Load and validate TransformarBio JSON format."""
        try:
            with open(file_path, 'r', encoding='utf-8') as f:
                data = json.load(f)
        except FileNotFoundError:
            raise FileNotFoundError(f"TransformarBio file not found: {file_path}")
        except json.JSONDecodeError as e:
            raise ValueError(f"Invalid JSON in TransformarBio file: {e}")
        except Exception as e:
            raise ValueError(f"Error reading TransformarBio file: {e}")
        
        # Validate required sections
        required_sections = ['basic_information', 'transformation_process']
        for section in required_sections:
            if section not in data:
                raise ValueError(f"Missing required section in TransformarBio format: {section}")
        
        return data
    
    def _extract_biomass_info(self, ai_data: List[Dict[str, Any]]) -> Dict[str, Any]:
        """Extract and consolidate biomass information from AI format entries."""
        biomass_info = {
            'species_name': None,
            'organic_material_name': None,
            'products': [],
            'common_names': None,
            'basic_information': defaultdict(dict),
            'transformation_data': defaultdict(dict),
            'scalability_data': defaultdict(dict),
            'sustainability_data': defaultdict(dict),
            'market_data': defaultdict(dict),
            'other_data': defaultdict(dict),
            'references': set()
        }
        
        for entry in ai_data:
            response = entry.get('response', {})
            context = entry.get('context', '')
            
            # Handle BasicInformation_Seccion1 context specially
            if 'BasicInformation' in context:
                self._process_basic_information(response, biomass_info)
            else:
                # Extract biomass species from response keys
                for biomass_name, biomass_data in response.items():
                    if biomass_name == 'references section':
                        continue
                        
                    if not biomass_info['species_name']:
                        biomass_info['species_name'] = biomass_name
                        # Try to extract organic material name from species
                        biomass_info['organic_material_name'] = biomass_name.lower()
                    
                    # Extract products
                    if 'resulting_products' in biomass_data:
                        products = biomass_data['resulting_products']
                        if isinstance(products, list):
                            biomass_info['products'].extend(products)
                    
                    # Categorize data by context
                    if 'BasicInformation' in context:
                        self._merge_dict_data(biomass_info['basic_information'], biomass_data)
                    elif 'TransformationProcess' in context:
                        self._merge_dict_data(biomass_info['transformation_data'], biomass_data)
                    elif 'Scalability' in context:
                        self._merge_dict_data(biomass_info['scalability_data'], biomass_data)
                    elif 'SustainableDevelopment' in context:
                        self._merge_dict_data(biomass_info['sustainability_data'], biomass_data)
                    elif 'MarketPotential' in context:
                        self._merge_dict_data(biomass_info['market_data'], biomass_data)
                    elif 'OtherConsiderations' in context:
                        self._merge_dict_data(biomass_info['other_data'], biomass_data)
                    
                    # Extract references
                    self._extract_references(biomass_data, biomass_info['references'])
        
        # Remove duplicates from products
        biomass_info['products'] = list(set(biomass_info['products']))
        
        return biomass_info
    
    def _merge_dict_data(self, target: Dict, source: Dict):
        """Merge dictionary data, handling nested structures safely."""
        # Defensive check: ensure source is actually a dictionary
        if not isinstance(source, dict):
            self.logger.warning(f"_merge_dict_data: Expected dict but got {type(source).__name__}: {source}")
            # Convert non-dict sources to a safe default
            if isinstance(source, str):
                # If it's a string, store it with a generic key
                target['_raw_data'] = source
                return
            else:
                # For other types, convert to string and store
                target['_raw_data'] = str(source)
                return

        # Safe iteration over dictionary items
        for key, value in source.items():
            if isinstance(value, dict) and key in target:
                if isinstance(target[key], dict):
                    target[key].update(value)
                else:
                    target[key] = value
            else:
                target[key] = value

    def _process_basic_information(self, response: Dict, biomass_info: Dict):
        """Process BasicInformation_Seccion1 context data."""
        # Handle the special case where response contains 'Biomass' key
        if 'Biomass' in response:
            biomass_list = response['Biomass']
            if isinstance(biomass_list, list) and biomass_list:
                basic_data = biomass_list[0]  # Take first biomass entry
                
                # Update basic information
                if 'species' in basic_data and not biomass_info['species_name']:
                    biomass_info['species_name'] = basic_data['species']

                if 'common_name' in basic_data and not biomass_info['common_names']:
                    biomass_info['common_names'] = basic_data['common_name']

                if 'organic_material' in basic_data and not biomass_info['organic_material_name']:
                    biomass_info['organic_material_name'] = basic_data['organic_material']

                if 'raw_organic_material' in basic_data and not biomass_info['organic_material_name']:
                    biomass_info['organic_material_name'] = basic_data['raw_organic_material']

                # Extract products from focused_product and resulting_products
                if 'focused_product' in basic_data:
                    biomass_info['products'].append(basic_data['focused_product'])
                
                if 'resulting_products' in basic_data:
                    products = basic_data['resulting_products']
                    if isinstance(products, list):
                        biomass_info['products'].extend(products)
                
                # Add to transformation data for bio format compatibility
                if not biomass_info['basic_information'].get('brief_description'):
                    biomass_info['basic_information']['brief_description'] = basic_data.get('description', '')
                
                # Add location info
                if 'location' in basic_data:
                    biomass_info['basic_information']['location'] = basic_data['location']

                if 'main_country' in basic_data:
                    country = basic_data['main_country'].split()[0].capitalize()
                    biomass_info['basic_information']['location'] = self.countries[country]

                # Add technology info
                if 'transformacao_tecnologia' in basic_data:
                    biomass_info['basic_information']['technology_type'] = basic_data['transformacao_tecnologia']

                if 'TLR' in basic_data:
                    biomass_info['basic_information']['technology_type'] = basic_data['TLR']


        else:
            # Handle legacy format - process response keys
            for biomass_name, biomass_data in response.items():
                if biomass_name == 'references section':
                    continue
                    
                if not biomass_info['species_name']:
                    biomass_info['species_name'] = biomass_name
                    biomass_info['organic_material_name'] = biomass_name.lower()
                
                # Extract products
                if 'resulting_products' in biomass_data:
                    products = biomass_data['resulting_products']
                    if isinstance(products, list):
                        biomass_info['products'].extend(products)

                if 'source_class' in biomass_data:
                    biomass_info['basic_information']['id_source_class'] = biomass_data['source_class']

                if 'source_subclass' in biomass_data:
                    biomass_info['basic_information']['id_source_sub_class'] = biomass_data['source_subclass']

                if 'negative_impact' in biomass_data:
                    if isinstance(biomass_data['negative_impact'], dict):
                        biomass_info['basic_information']['current_negative_impact'] = ' '.join(f"<b>{key}</b>: {value}" for key, value in biomass_data['negative_impact'].items())
                    elif isinstance(biomass_data['negative_impact'], list):
                        biomass_info['basic_information']['current_negative_impact'] = ' '.join(str(item) for item in biomass_data['negative_impact'])
                    else:
                        biomass_info['basic_information']['current_negative_impact'] = biomass_data['negative_impact']

                if 'description' in biomass_data:
                    if isinstance(biomass_data['description'], dict):
                        biomass_info['basic_information']['brief_description'] = ' '.join(f"<b>{key}</b>: {value}" for key, value in biomass_data['description'].items())
                    elif isinstance(biomass_data['description'], list):
                        biomass_info['basic_information']['brief_description'] = ' '.join(str(item) for item in biomass_data['description'])
                    else:
                        biomass_info['basic_information']['brief_description'] = biomass_data['description']

                if 'source_type' in biomass_data:
                    biomass_info['basic_information']['id_source_type'] = biomass_data['source_type']

                if 'trl_eu' in biomass_data:
                    biomass_info['basic_information']['id_trl_eu'] = biomass_data['trl_eu']

                if 'biomass_class' in biomass_data:
                    biomass_info['basic_information']['biomass_class'] = biomass_data['biomass_class']

                self._merge_dict_data(biomass_info['basic_information'], biomass_data)
                self._extract_references(biomass_data, biomass_info['references'])
    
    def _extract_references(self, data: Dict[str, Any], references_set: set):
        """Extract references from various fields in the data."""
        reference_fields = ['references_section', 'references section', 'evidence_references']
        
        for field in reference_fields:
            if field in data:
                refs = data[field]
                if isinstance(refs, list):
                    for ref in refs:
                        if isinstance(ref, dict):
                            # Handle structured references (Perplexity format)
                            ref_string = self._format_dict_reference(ref)
                            if ref_string:
                                references_set.add(ref_string)
                        elif isinstance(ref, str):
                            # Handle string references (OpenAI format)
                            ref = ref.strip()
                            if ref:
                                references_set.add(ref)
                elif isinstance(refs, str):
                    # Split string references by common delimiters
                    ref_parts = re.split(r'\n|;|\|', refs)
                    for ref in ref_parts:
                        ref = ref.strip()
                        if ref:
                            references_set.add(ref)
    
    def _format_dict_reference(self, ref_dict: Dict[str, Any]) -> str:
        """Format a dictionary reference into a string."""
        try:
            author = ref_dict.get('author', 'Unknown Author')
            year = ref_dict.get('year', 'Unknown Year')
            title = ref_dict.get('title', 'Unknown Title')
            source = ref_dict.get('source', '')
            url = ref_dict.get('url', '')
            
            # Build reference string in a standard format
            ref_parts = [f"{author} ({year})"]
            if title:
                ref_parts.append(f'"{title}"')
            if source:
                ref_parts.append(f"{source}")
            if url:
                ref_parts.append(f"Available at: {url}")
            
            return '. '.join(ref_parts)
        except Exception as e:
            # Fallback to string representation if formatting fails
            return str(ref_dict)
    
    def _convert_to_bio_structure(self, biomass_info: Dict[str, Any]) -> Dict[str, Any]:
        """Convert consolidated biomass info to TransformarBio structure."""
        bio_data = {
            'basic_information': self._build_basic_information(biomass_info),
            'transformation_process': self._build_transformation_process(biomass_info),
            'scalability': self._build_scalability(biomass_info),
            'sustainability': self._build_sustainability(biomass_info),
            'market': self._build_market(biomass_info),
            'regulations': self._build_regulations(biomass_info)
        }
        
        return bio_data
    
    def _build_basic_information(self, biomass_info: Dict[str, Any]) -> Dict[str, Any]:
        """Build basic_information section."""
        # Determine classifications based on species and products using ChatGPT
        existing_biomass_class = biomass_info['basic_information'].get('biomass_class')
        if existing_biomass_class:
            # Refine existing biomass class to R/N/P using ChatGPT
            biomass_class = self._refine_biomass_class(existing_biomass_class, biomass_info['species_name'], biomass_info['products'])
        else:
            # Determine biomass class from species and products
            biomass_class = self._determine_biomass_class(
                biomass_info['species_name'],
                biomass_info['products']
            )
        
        # Use existing numeric IDs if available, otherwise determine with ChatGPT
        existing_source_type = biomass_info['basic_information'].get('id_source_type')
        source_type_id = (existing_source_type if isinstance(existing_source_type, int) else 
                         self._determine_source_type(biomass_info['species_name'], biomass_info['products']))
        
        existing_source_class = biomass_info['basic_information'].get('id_source_class')
        source_class_id = (existing_source_class if isinstance(existing_source_class, int) else
                          self._determine_source_class(biomass_info['species_name'], biomass_info['products']))
        
        existing_source_subclass = biomass_info['basic_information'].get('id_source_sub_class')
        source_subclass_id = (existing_source_subclass if isinstance(existing_source_subclass, int) else 
                             self._determine_source_subclass(biomass_info['species_name'], biomass_info['products']))
        
        # Handle TRL EU classification
        existing_trl_eu = biomass_info['basic_information'].get('id_trl_eu')
        if existing_trl_eu and not isinstance(existing_trl_eu, int):
            # Refine existing TRL description to integer (1-9) using ChatGPT
            trl_eu_id = self._refine_trl_eu(existing_trl_eu, biomass_info['species_name'], biomass_info['products'])
        elif isinstance(existing_trl_eu, int):
            # Use existing integer value
            trl_eu_id = existing_trl_eu
        else:
            # Determine TRL from species and products
            trl_eu_id = self._determine_trl_eu(biomass_info['species_name'], biomass_info['products'])

        return {
            'biomass_class': biomass_class,
            'brief_biomass_description': biomass_info['basic_information'].get('brief_description') or self._extract_description(biomass_info),
            'common_names': biomass_info['common_names'] or ([biomass_info['species_name']] if biomass_info['species_name'] else []),
            'current_negative_impact': biomass_info['basic_information'].get('current_negative_impact') or self.default_values['current_negative_impact'],
            'current_uses_or_transformations': biomass_info['products'][:10],  # Limit to 10
            'id_location': biomass_info['basic_information'].get('location') or self.default_values['id_location'],
            'id_source_class': source_class_id,
            'id_source_sub_class': source_subclass_id,
            'id_source_type': source_type_id,
            'id_trl_eu': trl_eu_id,
            'organic_material_name': biomass_info['organic_material_name'] or '',
            'producing_species_name': biomass_info['species_name'] or ''
        }
    
    def _build_transformation_process(self, biomass_info: Dict[str, Any]) -> Dict[str, Any]:
        """Build transformation_process section."""
        trans_data = biomass_info['transformation_data']
        _licensed_emmited = trans_data.get('licenced3rd')
        licensed_emmited = _licensed_emmited if (_licensed_emmited and _licensed_emmited in ("yes", "no")) else "idk"

        patents_associated = trans_data.get('patents')
        patents_associated = patents_associated if (patents_associated and patents_associated in ("yes", "no")) else "idk"

        return {
            'associated_pollutants': self._extract_pollutants(trans_data),
            'developed_technologies': self._extract_technologies(trans_data),
            'evidences': self._build_evidences(biomass_info['references']),
            'free_access': self._extract_access_property(trans_data),
            'industrial_applications': self._extract_industrial_applications(trans_data),
            'licenses_emitted': licensed_emmited,
            'patents_associated': patents_associated,
            'products_or_services': biomass_info['products']
        }
    
    def _build_scalability(self, biomass_info: Dict[str, Any]) -> Dict[str, Any]:
        """Build scalability section."""
        scale_data = biomass_info['scalability_data']
        
        return {
            'annual_availability': self._extract_annual_availability(scale_data),
            'economical_scalability': self._extract_yes_no(scale_data.get('economic_scalability', {})),
            'economical_scalability_challenges': self._extract_challenges(scale_data, 'economic_challenges'),
            'id_climate': 5,  # Default climate ID
            'logistical_scalability': self._extract_yes_no(scale_data.get('logistical_feasibility', {})),
            'logistical_scalability_challenges': self._extract_challenges(scale_data, 'logistical_challenges'),
            'max_unit': 'kg',
            'max_value': self._extract_max_scale(scale_data),
            'min_unit': 'kg',
            'min_value': self._extract_min_scale(scale_data),
            'required_equipment': self._extract_equipment(scale_data),
            'required_skills': self._extract_skills(scale_data),
            'required_supplies': self._extract_supplies(scale_data),
            'technical_scalability': self._extract_yes_no(scale_data.get('technical_scalability', 'yes')),
            'technical_scalability_challenges': self._extract_challenges(scale_data, 'technical_scalability_challenges')
        }
    
    def _build_sustainability(self, biomass_info: Dict[str, Any]) -> Dict[str, Any]:
        """Build sustainability section."""
        sust_data = biomass_info['sustainability_data']
        
        return {
            'closes_productive_cycle_gap': self._extract_boolean(sust_data.get('circular_gap', True)),
            'contributes_circular_economy': sust_data.get('contribution_economy', ''),
            'contributes_species_preservation': sust_data.get('contribution_preservation', ''),
            'id_sustainable_development_goals': self._extract_sdg_ids(sust_data),
            'reduces_greenhouse_effect_gasses': self._extract_greenhouse_effect(sust_data),
            'replaces_materials_fossil_origin': True  # Default assumption
        }
    
    def _build_market(self, biomass_info: Dict[str, Any]) -> Dict[str, Any]:
        """Build market section."""
        market_data = biomass_info['market_data']
        
        return {
            'donors_financing_institutions': self._extract_donors(market_data),
            'economical_estimated_currency': self.default_values['economical_estimated_currency'],
            'economical_estimated_unit': 'kg',
            'economical_estimated_value': self._extract_economic_value(market_data),
            'market_analysis': market_data.get('market_summary_analysis', ''),
            'production_estimated_currency': self.default_values['production_estimated_currency'],
            'production_estimated_unit': 'kg',
            'production_estimated_value': self._extract_production_value(market_data),
            'referent_region_businesses': self._extract_businesses(market_data),
            'structure_costs_analysis': self._extract_cost_analysis(market_data)
        }
    
    def _build_regulations(self, biomass_info: Dict[str, Any]) -> Dict[str, Any]:
        """Build regulations section."""
        other_data = biomass_info['other_data']
        
        return {
            'certifications': self._extract_certifications(other_data),
            'indigenous_people_logistics': self._extract_indigenous_logistics(other_data),
            'permissions_access_resource': self._extract_permissions(other_data),
            'quality_risks_standards': self._extract_quality_risks(other_data),
            'regulations': self._extract_regulations_text(other_data),
            'waste_management': other_data.get('waste_management', "Standard waste management practices")
        }
    
    def _convert_to_ai_structure(self, bio_data: Dict[str, Any]) -> List[Dict[str, Any]]:
        """Convert TransformarBio structure to TransformarAI format."""
        ai_entries = []
        
        # Extract basic info
        basic_info = bio_data.get('basic_information', {})
        species_name = basic_info.get('producing_species_name', 'Unknown Species')
        products = bio_data.get('transformation_process', {}).get('products_or_services', [])
        
        # Create timestamp
        timestamp = datetime.now().isoformat()
        
        # Build BasicInformation_Seccion1 entry first
        ai_entries.extend(self._build_basic_information_entries(bio_data, species_name, products, timestamp))
        
        # Build TransformationProcess entries
        ai_entries.extend(self._build_transformation_entries(bio_data, species_name, products, timestamp))
        
        # Build Scalability entries
        ai_entries.extend(self._build_scalability_entries(bio_data, species_name, products, timestamp))
        
        # Build SustainableDevelopment entries
        ai_entries.extend(self._build_sustainability_entries(bio_data, species_name, products, timestamp))
        
        # Build MarketPotential entries
        ai_entries.extend(self._build_market_entries(bio_data, species_name, products, timestamp))
        
        # Build OtherConsiderations entries
        ai_entries.extend(self._build_other_entries(bio_data, species_name, products, timestamp))
        
        return ai_entries
    
    def _build_transformation_entries(self, bio_data: Dict, species_name: str, products: List, timestamp: str) -> List[Dict]:
        """Build transformation process entries."""
        trans_data = bio_data.get('transformation_process', {})
        
        # Main transformation entry
        product_name = products[0].replace(" ", "_") if products else "Unknown Product"
        context = [f"TransformationProcess_Seccion1_{species_name}_Product_{product_name}", f"TransformationProcess_Seccion2_{species_name}_Product_{product_name}", f"TransformationProcess_Seccion3_{species_name}_Product_{product_name}"]

        entries = [
            {
                'timestamp': timestamp,
                'context': context[0],
                'response': {
                    species_name:{
                        'description_trans_process': trans_data.get('developed_technologies', ''),
                        'evidence_references': self._format_references(trans_data.get('evidences', [])),
                        'resulting_products': products,
                        'references_section': []
                    }
                }
            },
            {
                'timestamp': timestamp,
                'context': context[1],
                'response': {
                    species_name:{
                        'industrial_app': trans_data.get('industrial_applications', ''),
                        'contaminants': trans_data.get('associated_pollutants', ''),
                        'references_section': [],
                        'resulting_products': products
                    }
                }
            },
            {
                'timestamp': timestamp,
                'context': context[2],
                'response': {
                    species_name: {
                        'access_inte_prop': trans_data.get('free_access', ''),
                        'patents': trans_data.get('patents_associated', ''),
                        'licenced3rd': trans_data.get('licenses_emitted', ''),
                        'references_section': [],
                        'resulting_products': products
                    }
                }
            }
        ]
        
        return entries
    
    def _build_scalability_entries(self, bio_data: Dict, species_name: str, products: List, timestamp: str) -> List[Dict]:
        """Build scalability entries."""
        scale_data = bio_data.get('scalability', {})
        
        # Main scalability entry
        product_name = products[0].replace(" ", "_") if products else "Unknown Product"
        context = [f"Scalability_Seccion1_{species_name}_Product_{product_name}",
                   f"Scalability_Seccion2_{species_name}_Product_{product_name}",
                   f"Scalability_Seccion3_{species_name}_Product_{product_name}",
                   f"Scalability_Seccion4_{species_name}_Product_{product_name}",
                   f"Scalability_Seccion5_{species_name}_Product_{product_name}"]

        # Build product-specific technical scalability data for Section 1
        # product_scalability = {}
        # for product in products:
        #     product_key = product.replace(" ", "_")
        #     product_scalability[product_key] = {
        #         "technical_scalability": scale_data.get('technical_scalability', 'Yes'),
        #         "technical_scalability_challenges": scale_data.get('technical_scalability_challenges', []),
        #         "req_equipment": scale_data.get('required_equipment', []),
        #         "req_supplies": scale_data.get('required_supplies', []),
        #         "req_skills": scale_data.get('required_skills', [])
        #     }

        # product_scalability['resulting_products'] = products

        entries = [
            {
                'timestamp': timestamp,
                'context': context[0],
                'response': {
                    "technical_scalability": scale_data.get('technical_scalability', 'Yes'),
                    "technical_scalability_challenges": scale_data.get('technical_scalability_challenges', []),
                    "req_equipment": scale_data.get('required_equipment', []),
                    "req_supplies": scale_data.get('required_supplies', []),
                    "req_skills": scale_data.get('required_skills', []),
                    "references": scale_data.get('references_section', []),
                    "resulting_products": products,
                }
            },
            {
                'timestamp': timestamp,
                'context': context[1],
                'response': {
                    species_name: {
                        'min_scale_prod': f"{scale_data.get('min_value', 1)} {scale_data.get('min_unit', 'kg')}",
                        'max_scale_prod': f"{scale_data.get('max_value', 1000)} {scale_data.get('max_unit', 'kg')}",
                        "references_section": scale_data.get('references_section', []),
                        'resulting_products': products
                    }
                }
            },
            {
                'timestamp': timestamp,
                'context': context[2],
                'response': {
                    species_name: {
                        'logistical_feasibility': scale_data.get('logistical_scalability', 'Yes'),
                        'logistical_challenges': scale_data.get('logistical_scalability_challenges', []),
                        'references_section': scale_data.get('references_section', []),
                        'resulting_products': products
                    }
                }
            },
            {
                'timestamp': timestamp,
                'context': context[3],
                'response': {
                    species_name: {
                        'economic_scalability': scale_data.get('economical_scalability', 'Not Yet'),
                        'economic_challenges': scale_data.get('economical_scalability_challenges', []),
                        'references_section': scale_data.get('references_section', []),
                        'resulting_products': products
                    }
                }
            },
            {
                'timestamp': timestamp,
                'context': context[4],
                'response': {
                    species_name: {
                        'annual_availability': scale_data.get('annual_availability', 'Yes'),
                        'climate_biome': scale_data.get('id_climate', ''),
                        'resulting_products': products
                    }
                }
            }
        ]
        
        return entries
    
    def _build_sustainability_entries(self, bio_data: Dict, species_name: str, products: List, timestamp: str) -> List[Dict]:
        """Build sustainability entries."""
        sust_data = bio_data.get('sustainability', {})
        
        product_name = products[0].replace(" ", "_") if products else "Unknown Product"
        context = [f"SustainableDevelopment_Seccion1_{species_name}_Product_{product_name}",
                   f"SustainableDevelopment_Seccion2_{species_name}_Product_{product_name}"]

        entries = [
            {
                'timestamp': timestamp,
                'context': context[0],
                'response': {
                    species_name: {
                        'contribution_preservation': sust_data.get('contributes_species_preservation', ''),
                        'contribution_economy': sust_data.get('contributes_circular_economy', ''),
                        'resulting_products': products
                    }
                }
            },
            {
                'timestamp': timestamp,
                'context': context[1],
                'response': {
                    species_name: {
                        'greenhouse_gases_eff': sust_data.get('reduces_greenhouse_effect_gasses', ''),
                        'circular_gap': sust_data.get('closes_productive_cycle_gap', True),
                        'sdg_contribution': self._build_sdg_contribution(sust_data.get('id_sustainable_development_goals', [])),
                        'resulting_products': products
                    }
                }
            }
        ]
        
        return entries
    
    def _build_market_entries(self, bio_data: Dict, species_name: str, products: List, timestamp: str) -> List[Dict]:
        """Build market potential entries."""
        market_data = bio_data.get('market', {})
        
        product_name = products[0].replace(" ", "_") if products else "Unknown Product"
        context = [f"MarketPotential_Seccion1_{species_name}_Product_{product_name}",
                   f"MarketPotential_Seccion2_{species_name}_Product_{product_name}",
                   f"MarketPotential_Seccion3_{species_name}_Product_{product_name}"]

        entries = [
            {
                'timestamp': timestamp,
                'context': context[0],
                'response': {
                    species_name: {
                        'value_unit': market_data.get('economical_estimated_unit', ''),
                        'economic_val_est': market_data.get('economical_estimated_value', ''),
                        'references_section': market_data.get('references_section', []),
                        'resulting_products': products
                    }
                }
            },
            {
                'timestamp': timestamp,
                'context': context[1],
                'response': {
                    species_name: {
                        'market_summary_analysis': market_data.get('market_analysis', ''),
                        'structure_cost_analysis': market_data.get('structure_costs_analysis', ''),
                        'resulting_products': products
                    }
                }
            },
            {
                'timestamp': timestamp,
                'context': context[2],
                'response': {
                    species_name: {
                        'best_company': self._extract_best_company(market_data.get('referent_region_businesses', [])),
                        'potential_donors': self._build_donors_list(market_data.get('donors_financing_institutions', [])),
                        'references_section': market_data.get('references_section', []),
                        'resulting_products': products
                    }
                }
            }
        ]
        
        return entries
    
    def _build_other_entries(self, bio_data: Dict, species_name: str, products: List, timestamp: str) -> List[Dict]:
        """Build other considerations entries."""
        reg_data = bio_data.get('regulations', {})
        
        product_name = products[0].replace(" ", "_") if products else "Unknown Product"
        context = [f"OtherConsiderations_Seccion1_{species_name}_Product_{product_name}",
                   f"OtherConsiderations_Seccion2_{species_name}_Product_{product_name}"]

        entries = [
            {
                'timestamp': timestamp,
                'context': context[0],
                'response': {
                    species_name: {
                        'regulations': [reg_data.get('regulations', '')],
                        'certifications': [reg_data.get('certifications', '')],
                        'quality_risks': [reg_data.get('quality_risks_standards', '')],
                        'resulting_products': products
                    }
                }
            },
            {
                'timestamp': timestamp,
                'context': context[1],
                'response': {
                    species_name: {
                        'waste_management': [reg_data.get('waste_management', '')],
                        'indigenous_comm': self._build_indigenous_community_data(reg_data.get('indigenous_people_logistics', '')),
                        'biological_resources': {
                            'permits_required': reg_data.get('permissions_access_resource', 'no') != 'no'
                        },
                        'resulting_products': products
                    }
                }
            }
        ]
        
        return entries
    
    def _build_basic_information_entries(self, bio_data: Dict, species_name: str, products: List, timestamp: str) -> List[Dict]:
        """Build BasicInformation_Seccion1 entries."""
        basic_info = bio_data.get('basic_information', {})
        product_name = products[0].replace(" ", "_") if products else "Unknown Product"
        context = [f'BasicInformation_Seccion1_Product_{product_name}', f'BasicInformation_Seccion2_Product_{product_name}', f'BasicInformation_Seccion3_Product_{product_name}']

        entries = [
            {
                'timestamp': timestamp,
                'context': context[0],
                 'response': {
                    'Biomass': [
                        {
                            'species': species_name,
                            'common_names': basic_info.get('common_name', ''),
                            'raw_organic_material': basic_info.get('organic_material_name', species_name.lower()),
                            'main_country': self.reverse_countries[basic_info.get('id_location', 'Unknown')],
                            'references': []
                        }
                    ]
                 }
            },
            {
                'timestamp': timestamp,
                'context': context[1],
                'response': {
                    species_name: [
                        {
                            'description': basic_info.get('brief_biomass_description', ''),
                            'known_use': basic_info.get('current_uses_or_transformations', ''),
                            'negative_impact': basic_info.get('current_negative_impact', species_name.lower()),
                            'source_class': self.reverse_class[basic_info.get('id_source_class', 'Unknown')],
                            'source_subclass': self.reverse_subclass[basic_info.get('id_source_sub_class', 'Unknown')],
                            'resulting_products': []
                        }
                    ]
                }
            },
            {
                'timestamp': timestamp,
                'context': context[2],
                'response': {
                    species_name: [
                        {
                            'biomass_class': self.reverse_biomass_class.get(basic_info.get('biomass_class', ''), 'Unknown'),
                            'source_type': self.reverse_source_type.get(basic_info.get('id_source_type', 1), 'Unknown'),
                            'trl_eu': self.reverse_TRL.get(basic_info.get('id_trl_eu', 1), 'Unknown'),
                            'resulting_products': basic_info.get('current_uses_or_transformations', 'Unknown'),
                            'references': []
                        }
                    ]
                }
            }


        ]



        
        return entries

    
    def _is_categorical_field(self, field_name: str) -> bool:
        """Check if field should use categorical dropdown from Prompts.py."""
        categorical_patterns = ['class', 'type', 'trl', 'climate', 'biome', 'sdg', 'goal']
        field_lower = field_name.lower()
        return any(pattern in field_lower for pattern in categorical_patterns)

    
    # Helper methods for extraction and formatting
    def _extract_description(self, biomass_info: Dict) -> str:
        """Extract brief description from transformation data."""
        desc = biomass_info['transformation_data'].get('description_trans_process', '')
        if not desc:
            desc = f"Biomass transformation process for {biomass_info.get('species_name', 'unknown species')}"
        return desc
    
    def _extract_pollutants(self, trans_data: Dict) -> List[str]:
        """Extract associated pollutants."""
        contaminants_ = trans_data.get('contaminants', {})
        try:
            if not contaminants_:
              product = (trans_data.get('resulting_products',{}))[0]
              contaminants_ = ', '.join(str(x) for x in trans_data[product].get('contaminants', [])) if isinstance(trans_data[product].get('contaminants', []), list) else str(trans_data[product].get('contaminants', []))
        except Exception:
            contaminants_ = {}

        contaminants = contaminants_ if contaminants_ else (trans_data.get('resulting_products',{}))
        if isinstance(contaminants, dict):
            all_contaminants = []
            for product_contaminants in contaminants.values():
                if isinstance(product_contaminants, list):
                    all_contaminants.extend(product_contaminants)
            return all_contaminants[:5] if all_contaminants else ["No significant pollutants"]
        else:
            return contaminants if contaminants else ["No significant pollutants"]
    
    def _extract_technologies(self, trans_data: Dict) -> List[str]:
        """Extract developed technologies."""
        dev_tech = trans_data.get('description_trans_process', {})
        return dev_tech if dev_tech else ["Advanced bioprocessing technology"]
    
    def _build_evidences(self, references: set) -> List[Dict[str, Any]]:
        """Build evidences list from references."""
        evidences = []
        for i, ref in enumerate(list(references)[:5]):  # Limit to 5 references
            # Try to extract year from reference
            year_match = re.search(r'\((\d{4})\)', ref)
            year = int(year_match.group(1)) if year_match else 2023
            url_pattern = r'(https?://[^\s]+)'
            urls = re.findall(url_pattern, ref)

            evidences.append({
                'evidence_url': urls[0] if urls else '',  # URLs not available in AI format
                'publishing_year': year,
                'url_description': ref
            })
        
        return evidences
    
    def _extract_access_property(self, trans_data: Dict) -> str:
        """Extract access to intellectual property."""
        access = trans_data.get('access_inte_prop', 'no')
        return 'yes' if access == 'no' else 'no'  # Inverse logic
    
    def _extract_industrial_applications(self, trans_data: Dict) -> List[str]:
        """Extract industrial applications."""
        apps = trans_data.get('industrial_app', [])
        try:
            if not apps:
                product = trans_data.get('resulting_products', {})[0]
                apps = trans_data[product].get('industrial_app', [])
        except Exception:
            apps = []
        if isinstance(apps, dict):
            all_apps = []
            for product_apps in apps.values():
                if isinstance(product_apps, list):
                    all_apps.extend(product_apps)
            return all_apps[:10]
        else:
            return apps if apps else []
    
    # Month names and abbreviations (English, Spanish, Portuguese) -> 0-based month index
    _MONTHS = {name: i for i, names in enumerate([
        ('january', 'jan', 'enero', 'ene', 'janeiro'), ('february', 'feb', 'febrero', 'fevereiro', 'fev'),
        ('march', 'mar', 'marzo', 'março', 'marco'), ('april', 'apr', 'abril', 'abr'),
        ('may', 'mayo', 'maio', 'mai'), ('june', 'jun', 'junio', 'junho'),
        ('july', 'jul', 'julio', 'julho'), ('august', 'aug', 'agosto', 'ago'),
        ('september', 'sep', 'sept', 'septiembre', 'setiembre', 'setembro', 'set'),
        ('october', 'oct', 'octubre', 'outubro', 'out'), ('november', 'nov', 'noviembre', 'novembro'),
        ('december', 'dec', 'diciembre', 'dic', 'dezembro', 'dez'),
    ]) for name in names}

    def _extract_annual_availability(self, scale_data: Dict) -> int:
        """Annual availability as the portal stores it: a 12-bit field, one bit per
        month, January being the most significant bit (4095 = all year), as decoded
        by the portal's frontend (utils/bitfield.js).

        The models answer with lists of month names under varying keys
        (primary_harvest_window_months, pruning_residue_collection_months...), so
        every list found under a key containing "month" is collected. Free-text
        fields (descriptions) are ignored. Without any month, the opportunity is
        assumed available all year, as the original converter did (it returned 365
        "days"); quality review flags that default.
        """
        avail = scale_data.get('annual_availability', {})
        if isinstance(avail, (int, float)) and 0 < int(avail) <= 4095:
            return int(avail)
        months = set()

        def collect(value):
            if isinstance(value, list):
                for item in value:
                    collect(item)
            elif isinstance(value, str):
                index = self._MONTHS.get(value.strip().lower().rstrip('.'))
                if index is not None:
                    months.add(index)
            elif isinstance(value, int) and 1 <= value <= 12:
                months.add(value - 1)

        if isinstance(avail, dict):
            for key, value in avail.items():
                if 'month' in key.lower():
                    collect(value)
        return sum(1 << (11 - m) for m in months) if months else 4095
    
    def _extract_yes_no(self, value: Any) -> str:
        """Extract yes/no value from various formats."""
        if isinstance(value, str):
            return value.lower() if value.lower() in ['yes', 'no'] else 'idk'
        elif isinstance(value, dict):
            # Check for nested yes/no values
            for v in value.values():
                if isinstance(v, str) and v.lower() in ['yes', 'no']:
                    return v.lower()
        return 'yes'
    
    def _extract_challenges(self, scale_data: Dict, key: str) -> str:
        """Extract challenges text."""
        challenges = scale_data.get(key, {})
        if isinstance(challenges, list):
            return '. '.join(challenges)
        elif isinstance(challenges, dict):
            all_challenges = []
            for product_challenges in challenges.values():
                if isinstance(product_challenges, list):
                    all_challenges.extend(product_challenges)
            return '. '.join(all_challenges)
        elif isinstance(challenges, str):
            return challenges
        return "No significant challenges identified"
    
    def _extract_equipment(self, scale_data: Dict) -> List[str]:
        """Extract required equipment."""
        equipment = scale_data.get('req_equipment', [])
        if isinstance(equipment, list):
            return equipment
        return []
    
    def _extract_skills(self, scale_data: Dict) -> List[str]:
        """Extract required skills."""
        skills = scale_data.get('req_skills', [])
        if isinstance(skills, list):
            return skills
        return []
    
    def _extract_supplies(self, scale_data: Dict) -> List[str]:
        """Extract required supplies."""
        supplies = scale_data.get('req_supplies', [])
        if isinstance(supplies, list):
            return supplies
        return []
    
    def _extract_min_scale(self, scale_data: Dict) -> float:
        """Extract minimum scale value."""
        min_prod = scale_data.get('min_scale_prod', {})
        if isinstance(min_prod, dict):
            for value in min_prod.values():
                if isinstance(value, str):
                    # Extract numeric value from string
                    match = re.search(r'(\d+(?:\.\d+)?)', value)
                    if match:
                        return float(match.group(1))
        return 1.0
    
    def _extract_max_scale(self, scale_data: Dict) -> float:
        """Extract maximum scale value."""
        max_prod = scale_data.get('max_scale_prod', {})
        if isinstance(max_prod, dict):
            for value in max_prod.values():
                if isinstance(value, str):
                    # Extract numeric value from string
                    match = re.search(r'(\d+(?:\.\d+)?)', value)
                    if match:
                        return float(match.group(1))
        return max_prod
    
    def _extract_boolean(self, value: Any) -> bool:
        """Extract boolean value from various formats."""
        if isinstance(value, bool):
            return value
        elif isinstance(value, str):
            return value.lower() in ['true', 'yes', '1']
        return True
    
    def _extract_sdg_ids(self, sust_data: Dict) -> List[int]:
        """Extract SDG IDs."""
        sdg_contrib = sust_data.get('sdg_contribution', {})
        if isinstance(sdg_contrib, dict):
            # Extract SDG numbers from keys
            sdg_ids = []
            for key in sdg_contrib.keys():
                match = re.search(r'SDG_(\d+)', key)
                if match:
                    sdg_ids.append(int(match.group(1)))
            return sorted(sdg_ids)
        return [12, 13]  # Default SDGs for circular economy and climate action
    
    def _extract_greenhouse_effect(self, sust_data: Dict) -> bool:
        """Extract greenhouse gas reduction effect."""
        ghg_data = sust_data.get('greenhouse_gases_eff', {})
        if isinstance(ghg_data, dict):
            assessment = ghg_data.get('qualitative_assessment', '')
            return 'positive' in assessment.lower()
        return True
    
    def _extract_donors(self, market_data: Dict) -> List[str]:
        """Extract donor institutions."""
        donors = market_data.get('potential_donors', [])
        if isinstance(donors, list):
            donor_names = []
            for donor in donors:
                if isinstance(donor, dict):
                    name = donor.get('name', '')
                    if name:
                        donor_names.append(name)
                elif isinstance(donor, str):
                    donor_names.append(donor)
            return donor_names
        return []
    
    def _extract_economic_value(self, market_data: Dict) -> float:
        """Extract economic estimated value."""
        econ_data = market_data.get('economic_val_est', {})
        if isinstance(econ_data, dict):
            return float(econ_data.get('sales_revenue', 0))
        return 0.0
    
    def _extract_production_value(self, market_data: Dict) -> float:
        """Extract production estimated value."""
        econ_data = market_data.get('economic_val_est', {})
        if isinstance(econ_data, dict):
            return float(econ_data.get('production_cost', 0))
        return 0.0
    
    def _extract_businesses(self, market_data: Dict) -> List[str]:
        """Extract referent businesses."""
        company_data = market_data.get('best_company', {})
        if isinstance(company_data, dict):
            name = company_data.get('name', '')
            return [name] if name else []
        return []
    
    def _extract_cost_analysis(self, market_data: Dict) -> str:
        """Extract cost analysis."""
        return market_data.get('structure_cost_analysis', '')
    
    def _extract_certifications(self, other_data: Dict) -> str:
        """Extract certifications."""
        return "Standard industry certifications"
    
    def _extract_indigenous_logistics(self, other_data: Dict) -> str:
        """Extract indigenous people logistics."""
        indigenous_data = other_data.get('indigenous_comm', [])
        if isinstance(indigenous_data, list) and indigenous_data:
            return "Local communities involved in production and supply chain"
        return "No specific indigenous community involvement identified"
    
    def _extract_permissions(self, other_data: Dict) -> str:
        """Extract permissions for resource access."""
        bio_resources = other_data.get('biological_resources', {})
        if isinstance(bio_resources, dict):
            return 'yes' if bio_resources.get('permits_required', False) else 'no'
        return 'no'
    
    def _extract_quality_risks(self, other_data: Dict) -> str:
        """Extract quality risks and standards."""
        risks = other_data.get('quality_risks', [])
        if isinstance(risks, list):
            # Safe join: convert each item to string, handling both str and dict items
            safe_risks = []
            for risk in risks:
                if isinstance(risk, str):
                    safe_risks.append(risk)
                elif isinstance(risk, dict):
                    # Convert dict to readable string representation
                    risk_str = ', '.join(f"{k}: {v}" for k, v in risk.items())
                    safe_risks.append(risk_str)
                else:
                    safe_risks.append(str(risk))
            return '. '.join(safe_risks) if safe_risks else "Standard quality control measures required"
        return "Standard quality control measures required"
    
    def _extract_regulations_text(self, other_data: Dict) -> str:
        """Extract regulations text."""
        regs = other_data.get('regulations', [])
        if isinstance(regs, list):
            # Safe join: convert each item to string, handling both str and dict items
            safe_regs = []
            for reg in regs:
                if isinstance(reg, str):
                    safe_regs.append(reg)
                elif isinstance(reg, dict):
                    # Extract meaningful info from regulation dictionaries
                    if 'scope' in reg and 'regional_instruments' in reg:
                        scope = reg.get('scope', 'General')
                        instruments = reg.get('regional_instruments', [])
                        if isinstance(instruments, list):
                            instruments_str = '; '.join(str(i) for i in instruments)
                            safe_regs.append(f"{scope}: {instruments_str}")
                        else:
                            safe_regs.append(f"{scope}: {str(instruments)}")
                    else:
                        # Generic dict handling
                        reg_str = ', '.join(f"{k}: {v}" for k, v in reg.items())
                        safe_regs.append(reg_str)
                else:
                    safe_regs.append(str(reg))
            return '. '.join(safe_regs) if safe_regs else "Standard regulatory compliance required"
        return "Standard regulatory compliance required"

    
    def _build_industrial_app_dict(self, apps: List[str]) -> Dict[str, List[str]]:
        """Build industrial applications dictionary."""
        if apps:
            return {'general': apps}
        return {}
    
    def _format_references(self, evidences: List[Dict]) -> List[str]:
        """Format evidences as references list."""
        refs = []
        for evidence in evidences:
            desc = evidence.get('url_description', '')
            if desc:
                refs.append(desc)
        return refs
    
    def _build_sdg_contribution(self, sdg_ids: List[int]) -> Dict[str, str]:
        """Build SDG contribution dictionary."""
        sdg_descriptions = {
            2: "Zero Hunger - Contributing to food security through sustainable production",
            3: "Good Health and Well-Being - Providing health benefits through natural products",
            8: "Decent Work and Economic Growth - Creating employment and economic opportunities",
            9: "Industry Innovation and Infrastructure - Promoting technological innovation",
            12: "Responsible Consumption and Production - Supporting circular economy principles",
            13: "Climate Action - Reducing environmental impact and greenhouse gas emissions"
        }
        
        return {f"SDG_{sdg_id}": sdg_descriptions.get(sdg_id, f"Contributing to SDG {sdg_id}") 
                for sdg_id in sdg_ids}
    
    def _extract_best_company(self, businesses: List[str]) -> Dict[str, str]:
        """Extract best company information."""
        if businesses:
            return {
                'name': businesses[0],
                'headquarters': 'Unknown',
                'core_activities': ['Biomass processing and transformation'],
                'relevance_to_biomass': 'Leading company in the sector'
            }
        return {}
    
    def _build_donors_list(self, donors: List[str]) -> List[Dict[str, str]]:
        """Build donors list."""
        donor_list = []
        for donor in donors:
            donor_list.append({
                'name': donor,
                'type': 'Funding institution',
                'programs_relevant': 'Biomass transformation support'
            })
        return donor_list
    
    def _build_indigenous_community_data(self, text: str) -> List[Dict[str, str]]:
        """Build indigenous community data."""
        if text and len(text.strip()) > 10:
            return [{
                'community_name': 'Local communities',
                'country': 'Various',
                'direct_role': text,
                'economic_participation': 'Direct involvement in production'
            }]
        return []
    
    def _refine_biomass_class(self, existing_biomass_class: str, species_name: Optional[str], products: List[str]) -> str:
        """Refine existing biomass class description to R/N/P classification using ChatGPT.

        Takes a descriptive biomass class and refines it to the standardized categories.

        R = Residual Biomass (agricultural residues, food waste, etc.)
        N = Natural Biomass (forest biomass, algae, etc.)
        P = Produced Biomass (crops grown specifically for biomass)

        Args:
            existing_biomass_class: Existing biomass class description from AI response
            species_name: Name of the species
            products: List of products to be made

        Returns:
            str: 'R', 'N', or 'P'
        """
        if not self.llm_api:
            print("Warning: LLM API not available, using default biomass class 'R'")
            return self.default_values['biomass_class']

        # Prepare the prompt for refinement
        products_str = ', '.join(products[:3]) if products else 'Not specified'

        prompt = f"""Refine the following biomass classification to one of these standardized categories:

R = Residual Biomass (agricultural residues, food waste, byproducts, waste materials)
N = Natural Biomass (forest biomass, algae, wild plants, naturally occurring materials)
P = Produced Biomass (crops or materials grown specifically for biomass/energy production)

Existing biomass class description: {existing_biomass_class}
Species: {species_name}
Products to be made: {products_str}

Based on the existing description, species, and intended products, respond with only one letter: R, N, or P

Examples:
- "Agricultural residue" → R
- "Forest biomass" → N
- "Energy crop" → P
- "Oleaginous perennial crop" → P (if grown for oil production)
- "Filamentous Fresh-water Algae" → N (natural algae)

Response:"""

        try:
            # Use the existing LLM API infrastructure
            response = self.llm_api.get_response(
                prompt,
                max_tokens=10,  # Short response expected
                timeout=30,
                temperature=0
            )

            if response:
                classification = response.strip().upper()

                # Try to parse JSON response first
                try:
                    if '{' in response and '}' in response:
                        json_data = json.loads(response)
                        if isinstance(json_data, dict) and 'classification' in json_data:
                            classification = json_data['classification'].strip().upper()
                except json.JSONDecodeError:
                    pass  # Continue with text parsing

                # Extract single letter if response contains more text
                for char in classification:
                    if char in ['R', 'N', 'P']:
                        print(f"Biomass class refined from '{existing_biomass_class}' to '{char}' for {species_name}")
                        return char

                print(f"Warning: Invalid refinement '{classification}' from LLM, using default 'R'")
                return self.default_values['biomass_class']
            else:
                print(f"Warning: Empty response from LLM, using default biomass class 'R'")
                return self.default_values['biomass_class']

        except Exception as e:
            print(f"Warning: Error calling LLM API for refinement: {e}, using default biomass class 'R'")
            return self.default_values['biomass_class']

    def _refine_trl_eu(self, existing_trl_eu: Any, species_name: Optional[str], products: List[str]) -> int:
        """Refine existing TRL description to categorical ID (1-5) using ChatGPT.

        Maps TRL descriptions to categorical_data["Technology Readiness Level (TRL-EU)"] IDs:
        TRL5 = 1, TRL6 = 2, TRL7 = 3, TRL8 = 4, TRL9 = 5

        Args:
            existing_trl_eu: Existing TRL description/object from AI response
            species_name: Name of the species
            products: List of products to be made

        Returns:
            int: Categorical ID (1-5)
        """
        if not self.llm_api:
            print("Warning: LLM API not available, using default TRL ID 1")
            return self.default_values['id_trl_eu']

        # Get TRL options from categorical data
        trl_options = self.categorical_data.get('Technology Readiness Level (TRL-EU)', {})
        if not trl_options:
            return self.default_values['id_trl_eu']

        # Convert complex TRL object to string description
        trl_description = str(existing_trl_eu)
        products_str = ', '.join(products[:3]) if products else 'Not specified'
        options_text = '\n'.join([f"{key}: {value}" for key, value in trl_options.items()])

        prompt = f"""Analyze the Technology Readiness Level (TRL) and select the most appropriate option:

Current TRL information: {trl_description}
Species: {species_name}
Products: {products_str}

Available TRL options:
{options_text}

Based on the TRL information provided, respond with only the exact option name from the list above."""

        try:
            response = self.llm_api.get_response(
                prompt,
                max_tokens=50,
                timeout=30,
                temperature=0
            )

            if response:
                response = response.strip()
                # Try JSON parsing first
                try:
                    if '{' in response:
                        json_data = json.loads(response)
                        if isinstance(json_data, dict):
                            for value in json_data.values():
                                val_str = str(value).strip()
                                if val_str in trl_options:
                                    result_id = trl_options[val_str]
                                    print(f"TRL refined to '{value}' (ID: {result_id}) for {species_name}")
                                    return result_id
                                # Prefix match for JSON values (e.g., "TRL5" -> "TRL5: ...")
                                for option_name in trl_options.keys():
                                    if option_name.lower().startswith(val_str.lower()):
                                        result_id = trl_options[option_name]
                                        print(f"TRL refined to '{option_name}' (ID: {result_id}) for {species_name}")
                                        return result_id
                except json.JSONDecodeError:
                    pass

                # Direct text matching (check both directions)
                response_lower = response.lower()
                for option_name in trl_options.keys():
                    option_lower = option_name.lower()
                    if option_lower in response_lower or response_lower in option_lower:
                        result_id = trl_options[option_name]
                        print(f"TRL refined to '{option_name}' (ID: {result_id}) for {species_name}")
                        return result_id

                # Prefix matching (e.g., "TRL5" matches "TRL5: Technology validated...")
                for option_name in trl_options.keys():
                    if option_name.lower().startswith(response_lower.rstrip(':')):
                        result_id = trl_options[option_name]
                        print(f"TRL refined to '{option_name}' (ID: {result_id}) for {species_name}")
                        return result_id

                print(f"Warning: Invalid TRL refinement '{response}' from LLM, using default ID 1")
                return self.default_values['id_trl_eu']
            else:
                print(f"Warning: Empty response from LLM, using default TRL ID 1")
                return self.default_values['id_trl_eu']

        except Exception as e:
            print(f"Warning: Error calling LLM API for TRL refinement: {e}, using default TRL ID 1")
            return self.default_values['id_trl_eu']

    def _determine_trl_eu(self, species_name: Optional[str], products: List[str]) -> int:
        """Determine TRL categorical ID (1-5) using ChatGPT when no existing TRL data.

        Args:
            species_name: Name of the species
            products: List of products to be made

        Returns:
            int: Categorical ID (1-5) from categorical_data
        """
        if not species_name:
            return self.default_values['id_trl_eu']

        if not self.llm_api:
            print("Warning: LLM API not available, using default TRL ID 1")
            return self.default_values['id_trl_eu']

        # Get TRL options from categorical data
        trl_options = self.categorical_data.get('Technology Readiness Level (TRL-EU)', {})
        if not trl_options:
            return self.default_values['id_trl_eu']

        products_str = ', '.join(products[:3]) if products else 'Not specified'
        options_text = '\n'.join([f"{key}: {value}" for key, value in trl_options.items()])

        prompt = f"""Estimate the Technology Readiness Level (TRL) for biomass transformation:

Species: {species_name}
Products to produce: {products_str}

Available TRL options:
{options_text}

Based on typical biomass transformation for this species and products, respond with only the exact option name from the list above."""

        try:
            response = self.llm_api.get_response(
                prompt,
                max_tokens=50,
                timeout=30,
                temperature=0
            )

            if response:
                response = response.strip()
                # Try JSON parsing first
                try:
                    if '{' in response:
                        json_data = json.loads(response)
                        if isinstance(json_data, dict):
                            for value in json_data.values():
                                val_str = str(value).strip()
                                if val_str in trl_options:
                                    result_id = trl_options[val_str]
                                    print(f"TRL determined as '{value}' (ID: {result_id}) for {species_name}")
                                    return result_id
                                # Prefix match for JSON values (e.g., "TRL5" -> "TRL5: ...")
                                for option_name in trl_options.keys():
                                    if option_name.lower().startswith(val_str.lower()):
                                        result_id = trl_options[option_name]
                                        print(f"TRL determined as '{option_name}' (ID: {result_id}) for {species_name}")
                                        return result_id
                except json.JSONDecodeError:
                    pass

                # Direct text matching (check both directions)
                response_lower = response.lower()
                for option_name in trl_options.keys():
                    option_lower = option_name.lower()
                    if option_lower in response_lower or response_lower in option_lower:
                        result_id = trl_options[option_name]
                        print(f"TRL determined as '{option_name}' (ID: {result_id}) for {species_name}")
                        return result_id

                # Prefix matching (e.g., "TRL5" matches "TRL5: Technology validated...")
                for option_name in trl_options.keys():
                    if option_name.lower().startswith(response_lower.rstrip(':')):
                        result_id = trl_options[option_name]
                        print(f"TRL determined as '{option_name}' (ID: {result_id}) for {species_name}")
                        return result_id

                print(f"Warning: Invalid TRL determination '{response}' from LLM, using default ID 1")
                return self.default_values['id_trl_eu']
            else:
                print(f"Warning: Empty response from LLM, using default TRL ID 1")
                return self.default_values['id_trl_eu']

        except Exception as e:
            print(f"Warning: Error calling LLM API for TRL determination: {e}, using default TRL ID 1")
            return self.default_values['id_trl_eu']

    def  _determine_biomass_class(self, species_name: Optional[str], products: List[str]) -> str:
        """Determine biomass class (R, N, P) using ChatGPT when needed.
        
        R = Residual Biomass (agricultural residues, food waste, etc.)
        N = Natural Biomass (forest biomass, algae, etc.)
        P = Produced Biomass (crops grown specifically for biomass)
        
        Args:
            species_name: Name of the species
            products: List of products to be made
            
        Returns:
            str: 'R', 'N', or 'P'
        """
        if not species_name or not products:
            return self.default_values['biomass_class']
        
        # Use ChatGPT to classify the biomass
        return self._classify_biomass_with_chatgpt(species_name, products)
    
    def _determine_source_type(self, species_name: Optional[str], products: List[str]) -> int:
        """Determine source type ID using ChatGPT when needed.
        
        Args:
            species_name: Name of the species
            products: List of products to be made
            
        Returns:
            int: Source type ID from Prompts.py categorical_data
        """
        if not species_name:
            return self.default_values['id_source_type']
        
        return self._classify_source_type_with_chatgpt(species_name, products)
    
    def _determine_source_class(self, species_name: Optional[str], products: List[str]) -> int:
        """Determine source class ID using ChatGPT when needed.
        
        Args:
            species_name: Name of the species
            products: List of products to be made
            
        Returns:
            int: Source class ID from Prompts.py categorical_data
        """
        if not species_name:
            return self.default_values['id_source_class']
        
        return self._classify_source_class_with_chatgpt(species_name, products)
    
    def _determine_source_subclass(self, species_name: Optional[str], products: List[str]) -> int:
        """Determine source subclass ID using ChatGPT when needed.
        
        Args:
            species_name: Name of the species
            products: List of products to be made
            
        Returns:
            int: Source subclass ID from Prompts.py categorical_data
        """
        if not species_name:
            return self.default_values['id_source_sub_class']
        
        return self._classify_source_subclass_with_chatgpt(species_name, products)
    
    def _classify_biomass_with_chatgpt(self, species_name: str, products: List[str]) -> str:
        """Use ChatGPT to classify biomass type using existing LLM infrastructure.
        
        Args:
            species_name: Name of the species
            products: List of products to be made
            
        Returns:
            str: 'R', 'N', or 'P'
        """
        if not self.llm_api:
            print("Warning: LLM API not available, using default biomass class 'R'")
            return self.default_values['biomass_class']
        
        # Prepare the prompt for classification
        products_str = ', '.join(products[:3])  # Limit to first 3 products
        
        prompt = f"""Classify the following biomass into one of these categories:

R = Residual Biomass (agricultural residues, food waste, byproducts, waste materials)
N = Natural Biomass (forest biomass, algae, wild plants, naturally occurring materials)
P = Produced Biomass (crops or materials grown specifically for biomass/energy production)

Species: {species_name}
Products to be made: {products_str}

Based on the species and intended products, respond with only one letter: R, N, or P

Examples:
- Rice husks → R (agricultural residue)
- Sugarcane bagasse → R (agricultural residue)
- Pine wood → N (natural forest biomass)
- Microalgae → N (natural biomass)
- Corn grown for ethanol → P (produced for biomass)
- Energy crops like switchgrass → P (produced for biomass)

Response:"""
        
        try:
            # Use the existing LLM API infrastructure
            response = self.llm_api.get_response(
                prompt,
                max_tokens=10,  # Short response expected
                timeout=30,
                temperature=0
            )
            
            if response:
                classification = response.strip().upper()
                
                # Try to parse JSON response first
                try:
                    if '{' in response and '}' in response:
                        json_data = json.loads(response)
                        if isinstance(json_data, dict) and 'classification' in json_data:
                            classification = json_data['classification'].strip().upper()
                except json.JSONDecodeError:
                    pass  # Continue with text parsing
                
                # Extract single letter if response contains more text
                for char in classification:
                    if char in ['R', 'N', 'P']:
                        print(f"Biomass classified as '{char}' for {species_name}")
                        return char
                
                print(f"Warning: Invalid classification '{classification}' from LLM, using default 'R'")
                return self.default_values['biomass_class']
            else:
                print(f"Warning: Empty response from LLM, using default biomass class 'R'")
                return self.default_values['biomass_class']
                
        except Exception as e:
            print(f"Warning: Error calling LLM API: {e}, using default biomass class 'R'")
            return self.default_values['biomass_class']
    
    def _classify_source_type_with_chatgpt(self, species_name: str, products: List[str]) -> int:
        """Use ChatGPT to classify source type."""
        if not self.llm_api:
            return self.default_values['id_source_type']
        
        source_types = self.categorical_data.get('Source Type', {})
        options_text = '\n'.join([f"{key}: {value}" for key, value in source_types.items()])
        products_str = ', '.join(products[:3])
        
        prompt = f"""Classify the source type for this biomass:

Species: {species_name}
Products: {products_str}

Available options:
{options_text}

Respond with only the exact option name from the list above."""
        
        try:
            response = self.llm_api.get_response(prompt, max_tokens=20, timeout=30, temperature=0)
            if response:
                response = response.strip()
                # Try JSON parsing first
                try:
                    if '{' in response:
                        json_data = json.loads(response)
                        if isinstance(json_data, dict):
                            for value in json_data.values():
                                if str(value).strip() in source_types:
                                    result_id = source_types[str(value).strip()]
                                    print(f"Source type classified as '{value}' (ID: {result_id}) for {species_name}")
                                    return result_id
                except json.JSONDecodeError:
                    pass
                
                # Direct text matching
                for option_name in source_types.keys():
                    if option_name.lower() in response.lower():
                        result_id = source_types[option_name]
                        print(f"Source type classified as '{option_name}' (ID: {result_id}) for {species_name}")
                        return result_id
        except Exception as e:
            print(f"Warning: Error classifying source type: {e}")
        
        return self.default_values['id_source_type']
    
    def _classify_source_class_with_chatgpt(self, species_name: str, products: List[str]) -> int:
        """Use ChatGPT to classify source class."""
        if not self.llm_api:
            return self.default_values['id_source_class']
        
        source_classes = self.categorical_data.get('Source Class', {})
        options_text = '\n'.join([f"{key}: {value}" for key, value in source_classes.items()])
        products_str = ', '.join(products[:3])
        
        prompt = f"""Classify the source class for this biomass:

Species: {species_name}
Products: {products_str}

Available options:
{options_text}

Respond with only the exact option name from the list above."""
        
        try:
            response = self.llm_api.get_response(prompt, max_tokens=50, timeout=30, temperature=0)
            if response:
                response = response.strip()
                # Try JSON parsing first
                try:
                    if '{' in response:
                        json_data = json.loads(response)
                        if isinstance(json_data, dict):
                            for value in json_data.values():
                                if str(value).strip() in source_classes:
                                    result_id = source_classes[str(value).strip()]
                                    print(f"Source class classified as '{value}' (ID: {result_id}) for {species_name}")
                                    return result_id
                except json.JSONDecodeError:
                    pass
                
                # Direct text matching
                for option_name in source_classes.keys():
                    if option_name.lower() in response.lower():
                        result_id = source_classes[option_name]
                        print(f"Source class classified as '{option_name}' (ID: {result_id}) for {species_name}")
                        return result_id
        except Exception as e:
            print(f"Warning: Error classifying source class: {e}")
        
        return self.default_values['id_source_class']
    
    def _classify_source_subclass_with_chatgpt(self, species_name: str, products: List[str]) -> int:
        """Use ChatGPT to classify source subclass."""
        if not self.llm_api:
            return self.default_values['id_source_sub_class']
        
        source_subclasses = self.categorical_data.get('Source Subclass', {})
        options_text = '\n'.join([f"{key}: {value}" for key, value in source_subclasses.items()])
        products_str = ', '.join(products[:3])
        
        prompt = f"""Classify the source subclass for this biomass:

Species: {species_name}
Products: {products_str}

Available options:
{options_text}

Respond with only the exact option name from the list above."""
        
        try:
            response = self.llm_api.get_response(prompt, max_tokens=30, timeout=30, temperature=0)
            if response:
                response = response.strip()
                # Try JSON parsing first
                try:
                    if '{' in response:
                        json_data = json.loads(response)
                        if isinstance(json_data, dict):
                            for value in json_data.values():
                                if str(value).strip() in source_subclasses:
                                    result_id = source_subclasses[str(value).strip()]
                                    print(f"Source subclass classified as '{value}' (ID: {result_id}) for {species_name}")
                                    return result_id
                except json.JSONDecodeError:
                    pass
                
                # Direct text matching
                for option_name in source_subclasses.keys():
                    if option_name.lower() in response.lower():
                        result_id = source_subclasses[option_name]
                        print(f"Source subclass classified as '{option_name}' (ID: {result_id}) for {species_name}")
                        return result_id
        except Exception as e:
            print(f"Warning: Error classifying source subclass: {e}")
        
        return self.default_values['id_source_sub_class']
    
    def _save_bio_format(self, data: Dict[str, Any], output_path: str):
        """Save data in TransformarBio format."""
        try:
            output_dir = os.path.dirname(output_path)
            if output_dir:  # Only create directory if there is one
                os.makedirs(output_dir, exist_ok=True)
            with open(output_path, 'w', encoding='utf-8') as f:
                json.dump(data, f, ensure_ascii=False, indent=2)
            print(f"TransformarBio format saved to: {output_path}")
        except Exception as e:
            print(f"Error saving TransformarBio format: {e}")
    
    def _save_ai_format(self, data: List[Dict[str, Any]], output_path: str):
        """Save data in TransformarAI format."""
        try:
            output_dir = os.path.dirname(output_path)
            if output_dir:  # Only create directory if there is one
                os.makedirs(output_dir, exist_ok=True)
            with open(output_path, 'w', encoding='utf-8') as f:
                for entry in data:
                    json.dump(entry, f, ensure_ascii=False, separators=(',', ':'))
                    f.write('\n')
            print(f"TransformarAI format saved to: {output_path}")
        except Exception as e:
            print(f"Error saving TransformarAI format: {e}")


def main():
    """Main function for command-line usage."""
    if len(sys.argv) < 3:
        print("Usage: python format_converter.py <conversion_type> <input_path> [output_path]")
        print("\nConversion types:")
        print("  ai2bio        - Convert TransformarAI (JSONL) to TransformarBio (JSON)")
        print("  bio2ai        - Convert TransformarBio (JSON) to TransformarAI (JSONL)")
        print("  ai2bio-folder - Convert folder of JSONL files to JSON files")
        print("  bio2ai-folder - Convert folder of JSON files to JSONL files")
        print("\nExamples:")
        print("  Single file conversion:")
        print("    python format_converter.py ai2bio input.jsonl output.json")
        print("    python format_converter.py bio2ai input.json output.jsonl")
        print("\n  Folder conversion:")
        print("    python format_converter.py ai2bio-folder input_folder/ output_folder/")
        print("    python format_converter.py bio2ai-folder input_folder/ output_folder/")
        sys.exit(1)

    conversion_type = sys.argv[1].lower()
    input_path = sys.argv[2]
    output_path = sys.argv[3] if len(sys.argv) > 3 else None

    converter = FormatConverter()

    try:
        if conversion_type == 'ai2bio':
            # Single file conversion
            result = converter.ai_to_bio_format(input_path, output_path)
            print(f"✅ Successfully converted TransformarAI to TransformarBio format")
            if not output_path:
                print("Result:", json.dumps(result, indent=2)[:500] + "...")

        elif conversion_type == 'bio2ai':
            # Single file conversion
            result = converter.bio_to_ai_format(input_path, output_path)
            print(f"✅ Successfully converted TransformarBio to TransformarAI format")
            print(f"Generated {len(result)} entries")

        elif conversion_type == 'ai2bio-folder':
            # Folder conversion: AI to Bio
            if not output_path:
                print("❌ Output folder is required for folder conversion")
                sys.exit(1)

            converter.convert_folder_ai_to_bio(input_path, output_path)

        elif conversion_type == 'bio2ai-folder':
            # Folder conversion: Bio to AI
            if not output_path:
                print("❌ Output folder is required for folder conversion")
                sys.exit(1)

            converter.convert_folder_bio_to_ai(input_path, output_path)

        else:
            print(f"❌ Unknown conversion type: {conversion_type}")
            print("Valid types: ai2bio, bio2ai, ai2bio-folder, bio2ai-folder")
            sys.exit(1)

    except Exception as e:
        print(f"❌ Conversion failed: {e}")
        sys.exit(1)


if __name__ == "__main__":
    main()