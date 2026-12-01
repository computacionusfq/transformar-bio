"""
Improved Main Controller for TransformarBioAI

This module provides the main controller for biomass analysis pipeline that processes
species through comprehensive evaluation categories including transformation processes,
scalability analysis, sustainable development impacts, and market potential.

Features:
- Enhanced error handling and logging
- Support for multiple LLM providers (OpenAI, Perplexity, Claude, Ollama)
- Alternative workflow execution with pre-existing species data
- JSONL (JSON Lines) logging format for structured output
- Comprehensive CSV report generation
- Configurable prompts and timeouts

Usage:
    Basic usage:
        controller = ImprovedBiomassController(model_name="OpenAI_O3")
        output_file = controller.run_analysis()
    
    With custom species data:
        initial_data = {"Biomass": [{"species": "...", "common_name": "...", ...}]}
        output_file = controller.run_analysis(initial_biomass_data=initial_data)

Author: TransformarBioAI Team
Project: BID-funded USFQ biomass revalorization research
"""

import json
import os
import pandas as pd
from datetime import datetime
from typing import Dict, Any, List, Optional
import warnings

#import Prompts as pr
from prompts import Prompts_fewshot as pr
from prompts import Responses_Prompts as rp
from llm.llm_factory import LLMFactory
from config import config
from llm import LLMCommonTools

class ImprovedBiomassController:
    """
    Improved controller for biomass analysis with comprehensive error handling and logging.
    
    This class orchestrates the complete biomass analysis pipeline, processing species
    through six main evaluation categories:
    1. BasicInformation - Species identification and characteristics
    2. TransformationProcess - Processing methods and end products  
    3. Scalability - Technical, economic, and logistical feasibility
    4. SustainableDevelopment - Environmental impact and SDG contributions
    5. MarketPotential - Economic analysis and market opportunities
    6. OtherConsiderations - Regulatory and community aspects
    
    Attributes:
        model_name (str): Name of the LLM model to use (e.g., "OpenAI_O3", "Perplexity")
        output_dir (str): Directory for output files
        logger: Configured logger instance
        responses (dict): Structured responses from LLM by category
        req_responses (dict): Extracted required information for CSV generation
        llm_api: LLM interface instance
        max_tokens (int): Maximum tokens per LLM request
        log_file (str): Path to JSONL log file
    """
    
    def __init__(self, model_name: str = "OpenAI_O3", output_dir: str = "output"):
        """
        Initialize the biomass analysis controller.
        
        Sets up the LLM interface, logging system, and data structures for processing
        biomass species through the complete analysis pipeline.
        
        Args:
            model_name (str): Name of the LLM model to use. Available options:
                - "OpenAI_O3": OpenAI O3 model (reasoning model, slower but higher quality)
                - "ChatGPT4": OpenAI GPT-4o model
                - "ChatGPT35": OpenAI GPT-3.5 model  
                - "Perplexity": Perplexity sonar model
                - "Claude": Claude 3.5 Sonnet model
                - Custom models defined in llm_factory.py
            output_dir (str): Directory where output files will be saved. Created if doesn't exist.
        
        Raises:
            RuntimeError: If LLM setup fails (invalid model name, missing API keys, etc.)
            ValueError: If model is not available in the factory configuration
        
        Note:
            - Requires appropriate API keys in environment variables (.env file)
            - Creates JSONL log files with timestamp in filename
            - Uses DEBUG logging level for detailed troubleshooting
        """
        self.model_name = model_name
        self.output_dir = output_dir
        self.logger = LLMCommonTools.configure_logging(log_level="DEBUG")
        
        # Create output directory
        os.makedirs(output_dir, exist_ok=True)
        
        # Initialize data structures
        self.responses = {}
        self.req_responses = {
            "species": {},
            "trl_eu": {},
            "resulting_products": {},
            "industrial_app": {},
            "description_trans_process": {}
        }
        
        # Initialize LLM
        self._setup_llm()
        
        # Setup log file (using JSONL format - JSON Lines)
        timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
        self.log_file = os.path.join(output_dir, f'Responses_{model_name}_{timestamp}.jsonl')
        
    def _setup_llm(self):
        """
        Setup the LLM instance with comprehensive error handling.
        
        Initializes the LLM interface using the factory pattern, validates model
        availability, and configures token limits based on model capabilities.
        
        Raises:
            ValueError: If the specified model is not available
            RuntimeError: If LLM initialization fails (API keys, network issues, etc.)
        
        Note:
            - Uses LLMFactory to create appropriate LLM interface
            - Sets model-specific token limits (O3 uses 5000, others use 1000)
            - Logs successful initialization for debugging
        """
        try:
            available_models = LLMFactory.get_available_models_config()
            
            if self.model_name not in available_models:
                available_names = list(available_models.keys())
                raise ValueError(f"Model '{self.model_name}' not available. Available models: {available_names}")
            
            self.llm_config = available_models[self.model_name]
            self.llm_api = self.llm_config['llm_api']
            self.max_tokens = self.llm_config['max_tokens']
            
            self.logger.info(f"Successfully initialized LLM: {self.model_name}")
            
        except Exception as e:
            self.logger.error(f"Failed to setup LLM '{self.model_name}': {str(e)}")
            raise RuntimeError(f"LLM setup failed: {str(e)}")
    
    def run_analysis(self, prompts_to_use: Optional[Dict] = None, initial_biomass_data: Optional[Dict] = None) -> str:
        """
        Run the complete biomass analysis pipeline.
        
        This is the main public method that orchestrates the entire analysis process.
        The pipeline consists of three main steps:
        1. Get/use basic species information
        2. Process each species through all analysis categories  
        3. Generate final CSV output with comprehensive results
        
        Args:
            prompts_to_use (Optional[Dict]): Custom prompts dictionary. If None, uses
                default prompts from Prompts.py. Should follow the structure:
                {
                    "BasicInformation": {"Seccion1": "prompt...", ...},
                    "TransformationProcess": {"Seccion1": "prompt...", ...},
                    "Scalability": {...},
                    "SustainableDevelopment": {...},
                    "MarketPotential": {...},
                    "OtherConsiderations": {...}
                }
            
            initial_biomass_data (Optional[Dict]): Pre-existing biomass species data
                to skip the LLM-based species identification step. Must follow format:
                {
                    "Biomass": [
                        {
                            "species": "Scientific name",
                            "common_name": "Common name",
                            "raw_organic_material": "Description",
                            "main_country": "Country"
                        },
                        ...
                    ]
                }
        
        Returns:
            str: Path to the generated CSV file containing comprehensive analysis results
        
        Raises:
            RuntimeError: If any step of the analysis pipeline fails
            ValueError: If initial_biomass_data format is invalid
            FileNotFoundError: If output directory cannot be created
        
        Example:
            Basic usage:
                controller = ImprovedBiomassController("Perplexity")
                csv_file = controller.run_analysis()
            
            With custom species:
                species_data = {"Biomass": [{"species": "Opuntia ficus-indica", ...}]}
                csv_file = controller.run_analysis(initial_biomass_data=species_data)
        
        Note:
            - Creates timestamped JSONL log file with all LLM interactions
            - Progress is logged at INFO level for monitoring
            - Each species goes through ~15 LLM requests (can be expensive)
            - Results are saved as both CSV (structured) and JSONL (detailed logs)
        """
        if prompts_to_use is None:
            prompts_to_use = pr.prompt_obj
        
        try:
            self.logger.info(f"Starting biomass analysis with model: {self.model_name}")
            
            # Step 1: Get basic information (species) or use provided data
            if initial_biomass_data is not None:
                self.logger.info("Using provided initial biomass data, skipping _get_basic_information")
                # Use the provided data instead of calling _get_basic_information
                self.responses["BasicInformation"] = {"Seccion1": initial_biomass_data}
                self._log_response("BasicInformation_Seccion1", initial_biomass_data)
                
                # Extract species from the provided data for further processing
                self._extract_species_from_response(initial_biomass_data)
                self.logger.info(f"Successfully extracted {len(self.req_responses['species'])} species from provided data")
            else:
                self._get_basic_information(prompts_to_use)
            
            # Step 2: Process each species through all prompt categories
            self._process_species_analysis(prompts_to_use)
            
            # Step 3: Generate final output
            output_file = self._generate_final_output()
            
            self.logger.info(f"Analysis completed successfully. Output saved to: {output_file}")
            return output_file
            
        except Exception as e:
            self.logger.error(f"Analysis failed: {str(e)}")
            raise RuntimeError(f"Biomass analysis failed: {str(e)}")
    
    def _get_basic_information(self, prompts_to_use: Dict):
        """
        Get basic species information from LLM using the first prompt section.
        
        This method queries the LLM to identify and extract biomass species data
        that will be used throughout the analysis pipeline. It handles the initial
        species discovery phase when no initial_biomass_data is provided.
        
        Args:
            prompts_to_use (Dict): Dictionary containing all prompt templates.
                Uses prompts_to_use["BasicInformation"]["Seccion1"] for species identification.
        
        Raises:
            Exception: If LLM request fails, response is invalid, or species extraction fails
        
        Side Effects:
            - Populates self.responses["BasicInformation"]["Seccion1"] with LLM response
            - Calls _extract_species_from_response() to populate self.req_responses['species']
            - Logs response to JSONL file
            - Uses longer timeout (120s) for O3 model due to reasoning overhead
        
        Note:
            - This is the entry point for the analysis pipeline when no pre-existing data is provided
            - Response format is validated using rp.BISeccion1 schema
            - Extracted species count is logged for monitoring
        """
        try:
            self.logger.info("Getting basic species information...")
            
            self.responses["BasicInformation"] = {}
            
            # Get species list
            prompt = prompts_to_use["BasicInformation"]["Seccion1"]
            # Use longer timeout for O3 model due to reasoning overhead
            timeout = 120 if self.model_name == "OpenAI_O3" else 30
            
            response = self.llm_api.get_json_response(
                prompt, 
                max_tokens=self.max_tokens,
                response_format=rp.BISeccion1,
                timeout=timeout
            )
            
            self.responses["BasicInformation"]["Seccion1"] = response
            
            # Debug: Print the actual response structure
            self.logger.debug(f"Raw response structure: {response}")
            
            # Log the response
            self._log_response("BasicInformation_Seccion1", response)
            
            # Extract species for further processing
            self._extract_species_from_response(response)
            
            self.logger.info(f"Successfully extracted {len(self.req_responses['species'])} species")
            
        except Exception as e:
            self.logger.error(f"Failed to get basic information: {str(e)}")
            raise
    
    def _extract_species_from_response(self, response: Dict):
        """
        Extract species names from the basic information response with robust error handling.
        
        This method handles various response formats and key naming conventions to reliably
        extract species data for further processing. It supports multiple fallback strategies
        to handle different LLM response structures.
        
        Args:
            response (Dict): LLM response containing biomass species data.
                Expected to contain a 'Biomass' key with list of species objects,
                but handles various alternative formats and key names.
        
        Raises:
            ValueError: If no valid species data can be extracted from the response
        
        Side Effects:
            - Populates self.req_responses['species'] with extracted species names
            - Maps species to sequential keys ("species_0", "species_1", etc.)
            - Logs extraction progress and warnings for debugging
        
        Extraction Strategies:
            1. Direct 'Biomass' key lookup
            2. Case-insensitive biomass key search  
            3. First list value in response (fallback)
            4. Handles multiple species field name variations (species, specie, scientific_name, name)
        
        Note:
            - Critical for pipeline success - all subsequent processing depends on this
            - Designed to be resilient to different LLM response formats
            - Logs detailed debug information for troubleshooting
        """
        try:
            self.logger.debug(f"Response structure: {list(response.keys())}")
            
            # Handle different possible key structures after normalization
            biomass_data = None
            
            # Strategy 1: Direct 'Biomass' key
            if 'Biomass' in response:
                biomass_data = response['Biomass']
            # Strategy 2: Look for normalized keys (with spaces)
            elif 'Biomass' in response or any('biomass' in k.lower() for k in response.keys()):
                for key in response.keys():
                    if 'biomass' in key.lower():
                        biomass_data = response[key]
                        break
            # Strategy 3: Look for the first list in the response
            else:
                for key, value in response.items():
                    if isinstance(value, list) and value:
                        self.logger.info(f"Using key '{key}' as biomass data")
                        biomass_data = value
                        break
            
            if biomass_data is None:
                raise ValueError(f"No biomass data found. Available keys: {list(response.keys())}")
            
            if not isinstance(biomass_data, list):
                raise ValueError(f"Biomass data is not a list, it's a {type(biomass_data)}")
            
            if not biomass_data:
                raise ValueError("Biomass data list is empty")
            
            extracted_count = 0
            for j, specie_data in enumerate(biomass_data):
                if not isinstance(specie_data, dict):
                    self.logger.warning(f"Skipping invalid species data at index {j}: {specie_data}")
                    continue
                    
                # Find the species field (handles variations in field names)
                species_field = None
                species_value = None
                
                # Look for common species field names
                possible_species_fields = ['species', 'specie', 'scientific_name', 'name']
                
                for field_name in possible_species_fields:
                    for actual_field in specie_data.keys():
                        if field_name in actual_field.lower():
                            species_field = actual_field
                            species_value = specie_data[actual_field]
                            break
                    if species_field:
                        break
                
                if species_field and species_value:
                    self.req_responses['species'][f"species_{extracted_count}"] = species_value
                    extracted_count += 1
                    self.logger.debug(f"Extracted species {extracted_count}: {species_value}")
                else:
                    self.logger.warning(f"No species field found in data: {list(specie_data.keys())}")
            
            if extracted_count == 0:
                raise ValueError("No species could be extracted from the response")
                    
        except Exception as e:
            self.logger.error(f"Failed to extract species: {str(e)}")
            self.logger.error(f"Response keys: {list(response.keys()) if isinstance(response, dict) else 'Not a dict'}")
            if isinstance(response, dict):
                for key, value in response.items():
                    self.logger.error(f"  {key}: {type(value)} - {str(value)[:200]}...")
            raise ValueError(f"Species extraction failed: {str(e)}")
    
    def _process_species_analysis(self, prompts_to_use: Dict):
        """
        Process each species through all analysis categories in the prompt template.
        
        This is the main processing loop that takes each extracted species and runs it
        through the complete analysis pipeline covering all six evaluation categories.
        
        Args:
            prompts_to_use (Dict): Dictionary containing all prompt templates organized by:
                - BasicInformation (already processed)
                - TransformationProcess
                - Scalability  
                - SustainableDevelopment
                - MarketPotential
                - OtherConsiderations
        
        Processing Flow:
            1. Iterates through each extracted species
            2. Calls _process_single_species() for comprehensive analysis
            3. Continues processing other species even if one fails
            4. Logs progress and errors for monitoring
        
        Error Handling:
            - Individual species failures don't stop the entire pipeline
            - Errors are logged but processing continues with remaining species
            - Ensures maximum data collection even with partial failures
        
        Note:
            - This is typically the most time-consuming phase (~15 LLM requests per species)
            - Progress is logged for user feedback during long-running analyses
            - Essential for generating comprehensive biomass evaluation reports
        """
        species_count = len(self.req_responses['species'])
        self.logger.info(f"Processing {species_count} species through analysis pipeline...")
        
        for species_idx, species_key in enumerate(self.req_responses['species']):
            species_name = self.req_responses['species'][species_key]
            self.logger.info(f"Processing species {species_idx + 1}/{species_count}: {species_name}")
            
            try:
                self._process_single_species(species_key, species_name, prompts_to_use)
            except Exception as e:
                self.logger.error(f"Failed to process species '{species_name}': {str(e)}")
                # Continue with other species instead of failing completely
                continue
    
    def _process_single_species(self, species_key: str, species_name: str, prompts_to_use: Dict):
        """
        Process a single species through all analysis categories.
        
        Takes one species and systematically processes it through all evaluation
        categories except BasicInformation (which was already processed).
        
        Args:
            species_key (str): Internal species key (e.g., "species_0", "species_1")
            species_name (str): Actual species name for processing and logging
            prompts_to_use (Dict): Complete prompts dictionary with all categories
        
        Processing Categories:
            - TransformationProcess: Processing methods and end products
            - Scalability: Technical, economic, and logistical feasibility
            - SustainableDevelopment: Environmental impact and SDG contributions
            - MarketPotential: Economic analysis and market opportunities
            - OtherConsiderations: Regulatory and community aspects
        
        Error Handling:
            - Section-level failures don't stop processing other sections
            - Errors are logged with specific category and section context
            - Ensures maximum data collection per species
        
        Note:
            - Each category may have multiple sections (Seccion1, Seccion2, etc.)
            - Results are stored in self.responses[category][section][species_name]
            - Essential for building comprehensive species profiles
        """
        for group_name in prompts_to_use:
                
            if group_name not in self.responses:
                self.responses[group_name] = {}
            
            for section_name in prompts_to_use[group_name]:
                if group_name == "BasicInformation" and section_name == "Seccion1":
                    continue  # Already processed
                try:
                    self._process_section(species_key, species_name, group_name, section_name, prompts_to_use)
                except Exception as e:
                    self.logger.error(f"Failed to process {group_name}.{section_name} for {species_name}: {str(e)}")
                    continue
    
    def _process_section(self, species_key: str, species_name: str, group_name: str, section_name: str, prompts_to_use: Dict):
        """
        Process a specific prompt section for a species with comprehensive error handling.
        
        This method handles the core LLM interaction for each analysis section,
        including prompt formatting, API calls, response processing, and data extraction.
        
        Args:
            species_key (str): Internal species identifier (e.g., "species_0")
            species_name (str): Actual species name for the LLM prompt
            group_name (str): Analysis category (e.g., "TransformationProcess")
            section_name (str): Specific section within category (e.g., "Seccion1")
            prompts_to_use (Dict): Complete prompts dictionary
        
        Processing Steps:
            1. Build prompt arguments using previously extracted data
            2. Format the prompt template with species-specific information
            3. Send request to LLM with appropriate timeout and debug settings
            4. Process and store the response
            5. Extract required information for subsequent prompts
            6. Log the interaction to JSONL file
        
        Error Handling:
            - Handles tuple responses from debug mode
            - Continues processing even if individual sections fail
            - Logs detailed error information for troubleshooting
        
        Timeouts:
            - O3 model: 120 seconds (reasoning model requires more time)
            - Other models: 30 seconds
        
        Note:
            - This is where the actual LLM magic happens for each analysis step
            - Results feed into subsequent prompts through _extract_required_info()
            - Critical for building the complete species knowledge base
        """
        self.logger.debug(f"Processing {group_name}.{section_name} for {species_name}")
        
        if section_name not in self.responses[group_name]:
            self.responses[group_name][section_name] = {}
        
        # Build prompt arguments
        prompt_args = self._build_prompt_arguments(species_key, group_name, section_name)
        
        # Format the prompt
        prompt_template = prompts_to_use[group_name][section_name]
        formatted_prompt = prompt_template % prompt_args
        
        # Get response from LLM
        # Use longer timeout for O3 model due to reasoning overhead
        timeout = 120 if self.model_name == "OpenAI_O3" else 30
        
        response_json = self.llm_api.get_json_response(
            formatted_prompt,
            max_tokens=self.max_tokens,
            timeout=timeout,
            debug=True
        )
        
        # Handle debug response format
        if isinstance(response_json, tuple):
            response_json = response_json[0]  # Get the actual response, not debug info
        
        # Store the response
        self.responses[group_name][section_name][species_name] = response_json
        
        # Log the response
        self._log_response(f"{group_name}_{section_name}_{species_name}", response_json)
        
        # Extract required information for future prompts
        self._extract_required_info(species_key, group_name, response_json, species_name)
    
    def _build_prompt_arguments(self, species_key: str, group_name: str, section_name: str) -> tuple:
        """
        Build arguments for prompt formatting based on previous responses.
        
        This method constructs the argument tuple needed to format prompt templates
        by retrieving previously extracted information from earlier analysis steps.
        
        Args:
            species_key (str): Internal species identifier (e.g., "species_0")
            group_name (str): Current analysis category
            section_name (str): Current section within the category
        
        Returns:
            tuple: Ordered arguments matching the prompt template's format string placeholders
        
        Argument Sources:
            - Species name from self.req_responses['species']
            - Previous analysis results from self.req_responses (trl_eu, resulting_products, etc.)
            - Handles missing data gracefully with "Not available" fallback
        
        Data Processing:
            - Converts list values to comma-separated strings
            - Handles missing fields with appropriate defaults
            - Logs warnings for missing required fields
        
        Note:
            - Uses pr.req_prompt to determine required fields for each prompt
            - Essential for building contextual prompts that reference previous analysis
            - Ensures prompts have all necessary information for accurate LLM responses
        """
        try:
            required_fields = pr.req_prompt[group_name][section_name]
            args = []
            
            species_index = species_key.split('_')[1]
            
            for field in required_fields:
                if field == "species":
                    args.append(self.req_responses['species'][species_key])
                else:
                    field_key = f"{field}_{species_index}"
                    if field_key in self.req_responses[field]:
                        value = self.req_responses[field][field_key]
                        # Handle list values
                        if isinstance(value, list):
                            value = ", ".join(str(v) for v in value)
                        args.append(str(value))
                    else:
                        self.logger.warning(f"Missing required field '{field_key}' for prompt {group_name}.{section_name}")
                        args.append("Not available")
            
            return tuple(args)
            
        except Exception as e:
            self.logger.error(f"Failed to build prompt arguments for {group_name}.{section_name}: {str(e)}")
            raise
    
    def _extract_required_info(self, species_key: str, group_name: str, response_data: Dict, species_name: str):
        """
        Extract information needed for subsequent prompts from current response.
        
        This method analyzes LLM responses to extract specific data points that will be
        used as inputs for later prompts in the analysis pipeline, creating a chain of
        contextual information.
        
        Args:
            species_key (str): Internal species identifier (e.g., "species_0")
            group_name (str): Current analysis category being processed
            response_data (Dict): LLM response containing analysis results
            species_name (str): Actual species name for data organization
        
        Extracted Information Types:
            - trl_eu: Technology Readiness Level for EU context
            - resulting_products: Products that can be derived from the biomass
            - industrial_app: Industrial applications and use cases
            - description_trans_process: Transformation process descriptions
        
        Processing Logic:
            - Only processes BasicInformation and TransformationProcess categories
            - Uses flexible key matching to handle various response formats
            - Stores extracted data in self.req_responses for future prompt use
            - Handles nested dictionary structures appropriately
        
        Note:
            - Critical for building contextual prompts that reference earlier analysis
            - Uses _key_matches_info_type() for flexible field name matching
            - Enables the pipeline to build comprehensive, interconnected analyses
        """
        if group_name not in ["BasicInformation", "TransformationProcess"]:
            return
        
        species_index = species_key.split('_')[1]
        
        for info_type in self.req_responses.keys():
            if info_type == "species":
                continue
                
            if len(self.req_responses['species']) != len(self.req_responses[info_type]):
                # Look for the required information in the response
                if species_name in response_data:
                    species_data = response_data[species_name]
                    
                    for response_key, response_value in species_data.items():
                        if self._key_matches_info_type(response_key, info_type):
                            field_key = f"{info_type}_{species_index}"
                            
                            if isinstance(response_value, dict):
                                # Handle nested dictionary values
                                self.req_responses[info_type][field_key] = []
                                for sub_key, sub_value in response_value.items():
                                    if self._key_matches_info_type(sub_key, info_type):
                                        if field_key not in self.req_responses[info_type]:
                                            self.req_responses[info_type][field_key] = []
                                        self.req_responses[info_type][field_key].append(sub_value)
                            else:
                                self.req_responses[info_type][field_key] = response_value
    
    def _key_matches_info_type(self, key: str, info_type: str) -> bool:
        """
        Check if a response key matches the required information type using flexible matching.
        
        This method provides robust field name matching to handle variations in LLM
        response formatting and different naming conventions across models.
        
        Args:
            key (str): Field name from LLM response to check
            info_type (str): Required information type we're looking for
        
        Returns:
            bool: True if the key matches the information type, False otherwise
        
        Matching Strategy:
            - Uses predefined mappings for known information types
            - Handles multiple synonyms and variations for each type
            - Case-insensitive matching for robustness
            - Fallback to simple substring matching
        
        Supported Mappings:
            - trl_eu: ['trl', 'technology_readiness', 'readiness_level']
            - resulting_products: ['products', 'result', 'output']
            - industrial_app: ['industrial', 'application', 'app']
            - description_trans_process: ['description', 'process', 'transformation']
        
        Note:
            - Essential for robust data extraction across different LLM response formats
            - Handles variations in field naming from different models
            - Ensures reliable information chaining throughout the analysis pipeline
        """
        key_lower = key.lower()
        info_lower = info_type.lower()
        
        # Handle different naming conventions
        mappings = {
            'trl_eu': ['trl', 'technology_readiness', 'readiness_level'],
            'resulting_products': ['products', 'result', 'output'],
            'industrial_app': ['industrial', 'application', 'app'],
            'description_trans_process': ['description', 'process', 'transformation']
        }
        
        if info_lower in mappings:
            return any(term in key_lower for term in mappings[info_lower])
        
        return info_lower in key_lower
    
    def _log_response(self, context: str, response: Dict):
        """
        Log response to file in JSON Lines format (JSONL) for analysis and debugging.
        
        This method creates structured logs of all LLM interactions, enabling
        comprehensive analysis, debugging, and PDF report generation.
        
        Args:
            context (str): Descriptive context for the response (e.g., "TransformationProcess_Seccion1_Opuntia ficus-indica")
            response (Dict): LLM response data to log
        
        Log Entry Format:
            {
                "timestamp": "2025-01-28T10:30:45.123456",
                "context": "context_string",
                "response": {response_data}
            }
        
        JSONL Format:
            - Each log entry is a single line of JSON
            - UTF-8 encoding with ensure_ascii=False for international character support
            - Append mode to build comprehensive analysis logs
        
        Error Handling:
            - Logs warnings if file writing fails but doesn't break the analysis
            - Continues processing even if logging fails
        
        Use Cases:
            - Analysis debugging and troubleshooting
            - PDF report generation via LLMResultsPDFConverter.py
            - Research data collection and analysis
            - Performance monitoring and optimization
        
        Note:
            - Creates comprehensive audit trail of all LLM interactions
            - Essential for PDF generation and result analysis
            - File path set during initialization with timestamp
        """
        try:
            with open(self.log_file, 'a', encoding='utf-8') as log:
                log_entry = {
                    "timestamp": datetime.now().isoformat(),
                    "context": context,
                    "response": response
                }
                # Write as single line JSON (JSONL format)
                log.write(json.dumps(log_entry, ensure_ascii=False) + "\n")
        except Exception as e:
            self.logger.warning(f"Failed to log response for {context}: {str(e)}")
    
    @staticmethod
    def read_jsonl_log(log_file_path: str) -> List[Dict]:
        """
        Helper method to read JSONL log files back into Python data structures.
        
        This static utility method provides a convenient way to read and parse
        JSONL log files created by the analysis pipeline for post-processing,
        debugging, or report generation.
        
        Args:
            log_file_path (str): Path to the JSONL log file to read
        
        Returns:
            List[Dict]: List of parsed log entries, each containing:
                - timestamp: ISO format timestamp of the log entry
                - context: Descriptive context string
                - response: Original LLM response data
        
        Error Handling:
            - Returns empty list if file doesn't exist or can't be read
            - Skips malformed JSON lines and continues processing
            - Prints error messages for debugging but doesn't raise exceptions
        
        Use Cases:
            - Post-analysis data processing
            - PDF report generation
            - Debugging and troubleshooting analysis runs
            - Research data extraction and analysis
            - Converting logs to other formats
        
        Note:
            - Static method - can be used without instantiating the controller
            - UTF-8 encoding support for international characters
            - Graceful handling of corrupted or incomplete log files
        """
        entries = []
        try:
            with open(log_file_path, 'r', encoding='utf-8') as log:
                for line in log:
                    line = line.strip()
                    if line:
                        entries.append(json.loads(line))
            return entries
        except Exception as e:
            print(f"Error reading JSONL file {log_file_path}: {e}")
            return []
    
    def _generate_final_output(self) -> str:
        """
        Generate final CSV output with comprehensive analysis results.
        
        This method consolidates all analysis responses into a structured CSV format
        suitable for further analysis, reporting, and data sharing.
        
        Returns:
            str: Path to the generated CSV file
        
        Processing Steps:
            1. Consolidate responses from all analysis categories
            2. Organize data by species with flattened structure
            3. Handle BasicInformation section specially (extract species as index)
            4. Merge all category responses for each species
            5. Create pandas DataFrame and export to timestamped CSV file
        
        Output Structure:
            - Species names as row indices
            - Flattened analysis results as columns
            - Handles nested dictionaries by merging into species records
            - Comprehensive view of all analysis categories per species
        
        File Naming:
            - Format: biomass_analysis_{model_name}_{timestamp}.csv
            - Timestamp format: YYYYMMDD_HHMMSS
            - Saved in output directory specified during initialization
        
        Error Handling:
            - Raises ValueError if no data is available for export
            - Logs detailed error information for troubleshooting
            - Ensures data integrity throughout the consolidation process
        
        Note:
            - Final step in the analysis pipeline
            - Creates the primary deliverable for biomass analysis
            - CSV format enables easy integration with other tools and analyses
        """
        try:
            self.logger.info("Generating final output...")
            
            final_json = {}
            
            for big_section in self.responses:
                for section in self.responses[big_section]:
                    if big_section == "BasicInformation" and section == "Seccion1":
                        # Handle basic information section
                        biomass_data = self.responses[big_section][section].get("Biomass", [])
                        for species_data in biomass_data:
                            if isinstance(species_data, dict):
                                # Find species key
                                species_key = None
                                for key in species_data.keys():
                                    if 'specie' in key.lower():
                                        species_key = key
                                        break
                                
                                if species_key and species_data[species_key]:
                                    species_name = species_data.pop(species_key)
                                    final_json[species_name] = species_data
                    else:
                        # Handle other sections
                        for species_name in self.responses[big_section][section]:
                            if species_name not in final_json:
                                final_json[species_name] = {}
                            
                            species_data = self.responses[big_section][section][species_name]
                            if isinstance(species_data, dict):
                                final_json[species_name].update(species_data)
            
            # Create DataFrame and save to CSV
            if final_json:
                df = pd.DataFrame.from_dict(final_json, orient='index')
                timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
                output_file = os.path.join(self.output_dir, f'biomass_analysis_{self.model_name}_{timestamp}.csv')
                df.to_csv(output_file, index_label='Species')
                
                self.logger.info(f"Final output saved to: {output_file}")
                return output_file
            else:
                raise ValueError("No data to export")
                
        except Exception as e:
            self.logger.error(f"Failed to generate final output: {str(e)}")
            raise

def main():
    """Main function to run the improved biomass analysis"""
    try:
        # Initialize controller
        controller = ImprovedBiomassController(
            model_name="OpenAI_O3",  # Can be changed to "ChatGPT4", "Claude", etc.
            output_dir="output"
        )
        
        # Run analysis
        output_file = controller.run_analysis()
        
        print(f"✅ Analysis completed successfully!")
        print(f"📄 Results saved to: {output_file}")
        
        return output_file
        
    except Exception as e:
        print(f"❌ Analysis failed: {str(e)}")
        raise

if __name__ == "__main__":
    main()