"""
Biomass Orchestrator Module for TransformarBioAI

This module provides the main coordination class for the biomass analysis pipeline,
orchestrating the interaction between specialized components in a clean, maintainable way.

Author: TransformarBioAI Team
Project: BID-funded USFQ biomass revalorization research
"""

import os
from typing import Dict, Any, Optional
import logging

#import Prompts as pr
from prompts import Prompts_fewshot as pr
from llm.llm_factory import LLMFactory
from controllers.species_extractor import SpeciesExtractor
from controllers.response_processor import ResponseProcessor
from controllers.output_generator import OutputGenerator
from llm import LLMCommonTools


class BiomassOrchestrator:
    """
    Main orchestrator for the biomass analysis pipeline.
    
    This class coordinates the interaction between specialized components,
    providing a clean, maintainable architecture that follows single responsibility principles.
    """
    
    def __init__(self, model_name: str = "OpenAI_O3", output_dir: str = "output"):
        """
        Initialize the biomass analysis orchestrator.
        
        Args:
            model_name: Name of the LLM model to use
            output_dir: Directory where output files will be saved
            
        Raises:
            RuntimeError: If LLM setup fails
            ValueError: If model is not available
        """
        self.model_name = model_name
        self.output_dir = output_dir
        
        # Setup logging
        self.logger = LLMCommonTools.configure_logging(log_level="DEBUG")
        
        # Create output directory
        os.makedirs(output_dir, exist_ok=True)
        
        # Initialize LLM
        self._setup_llm()
        
        # Initialize specialized components
        self.species_extractor = SpeciesExtractor(self.logger)
        self.response_processor = ResponseProcessor(
            self.llm_api, 
            self.max_tokens, 
            self.model_name,
            self.logger
        )
        self.output_generator = OutputGenerator(
            self.model_name,
            self.output_dir,
            self.logger
        )
        
        self.logger.info(f"BiomassOrchestrator initialized with model: {model_name}")
    
    def run_analysis(self, prompts_to_use: Optional[Dict] = None, 
                    initial_biomass_data: Optional[Dict] = None) -> str:
        """
        Run the complete biomass analysis pipeline.
        
        Args:
            prompts_to_use: Custom prompts dictionary. If None, uses default prompts
            initial_biomass_data: Pre-existing biomass species data to skip LLM identification
            
        Returns:
            Path to the generated CSV file containing analysis results
            
        Raises:
            RuntimeError: If any step of the analysis pipeline fails
        """
        if prompts_to_use is None:
            prompts_to_use = pr.prompt_obj
        
        try:
            self.logger.info(f"Starting biomass analysis with model: {self.model_name}")
            
            # Step 1: Get or process species information
            if initial_biomass_data is not None:
                species_data = self._process_initial_data(initial_biomass_data)
            else:
                species_data = self._discover_species(prompts_to_use)
            
            # Step 2: Process species through analysis categories
            responses = self._process_species_analysis(species_data, prompts_to_use)
            
            # Step 3: Generate outputs
            output_files = self._generate_outputs(responses, len(species_data))
            
            self.logger.info(f"Analysis completed successfully. Output saved to: {output_files['csv']}")
            return output_files['csv']
            
        except Exception as e:
            self.logger.error(f"Analysis failed: {str(e)}")
            raise RuntimeError(f"Biomass analysis failed: {str(e)}")
    
    def _setup_llm(self):
        """
        Setup the LLM instance with comprehensive error handling.
        
        Raises:
            ValueError: If the specified model is not available
            RuntimeError: If LLM initialization fails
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
    
    def _process_initial_data(self, initial_biomass_data: Dict[str, Any]) -> Dict[str, str]:
        """
        Process provided initial biomass data.
        
        Args:
            initial_biomass_data: Pre-existing biomass species data
            
        Returns:
            Dictionary mapping species keys to species names
        """
        self.logger.info("Using provided initial biomass data, skipping species discovery")
        
        # Log the initial data
        self.output_generator.log_response("BasicInformation_Seccion1", initial_biomass_data)
        
        # Extract species from the provided data
        species_data = self.species_extractor.extract_species_from_response(initial_biomass_data)
        
        self.logger.info(f"Successfully extracted {len(species_data)} species from provided data")
        return species_data
    
    def _discover_species(self, prompts_to_use: Dict[str, Any]) -> Dict[str, str]:
        """
        Discover species using LLM-based identification.
        
        Args:
            prompts_to_use: Dictionary containing all prompt templates
            
        Returns:
            Dictionary mapping species keys to species names
        """
        self.logger.info("Discovering species using LLM...")
        
        # Get basic information from LLM
        basic_response = self.response_processor.get_basic_information(prompts_to_use)
        
        # Log the response
        self.output_generator.log_response("BasicInformation_Seccion1", basic_response)
        
        # Extract species from response
        species_data = self.species_extractor.extract_species_from_response(basic_response)
        
        self.logger.info(f"Successfully discovered {len(species_data)} species")
        return species_data
    
    def _process_species_analysis(self, species_data: Dict[str, str], 
                                 prompts_to_use: Dict[str, Any]) -> Dict[str, Any]:
        """
        Process species through all analysis categories.
        
        Args:
            species_data: Dictionary mapping species keys to species names
            prompts_to_use: Dictionary containing all prompt templates
            
        Returns:
            Complete responses dictionary
        """
        self.logger.info(f"Processing {len(species_data)} species through analysis pipeline...")
        
        # Process species through categories
        responses = self.response_processor.process_species_through_categories(
            species_data, 
            prompts_to_use
        )
        
        # Log all individual responses
        self._log_all_responses(responses)
        
        return responses
    
    def _log_all_responses(self, responses: Dict[str, Any]):
        """
        Log all responses to the JSONL file.
        
        Args:
            responses: Complete responses dictionary
        """
        for category in responses:
            for section in responses[category]:
                if category == "BasicInformation" and section == "Seccion1":
                    continue  # Already logged
                
                for species_name, response_data in responses[category][section].items():
                    context = f"{category}_{section}_{species_name}"
                    self.output_generator.log_response(context, response_data)
    
    def _generate_outputs(self, responses: Dict[str, Any], species_count: int) -> Dict[str, str]:
        """
        Generate all output files.
        
        Args:
            responses: Complete responses dictionary
            species_count: Number of species processed
            
        Returns:
            Dictionary with paths to generated files
        """
        self.logger.info("Generating output files...")
        
        # Generate CSV file
        csv_file = self.output_generator.generate_csv_output(responses)
        
        # Generate summary report
        summary_file = self.output_generator.generate_summary_report(responses, species_count)
        
        return {
            'csv': csv_file,
            'summary': summary_file,
            'log': self.output_generator.get_log_file_path()
        }
    
    def get_log_file_path(self) -> str:
        """
        Get the path to the JSONL log file.
        
        Returns:
            Path to the log file
        """
        return self.output_generator.get_log_file_path()
    
    def get_model_info(self) -> Dict[str, Any]:
        """
        Get information about the configured model.
        
        Returns:
            Dictionary with model configuration info
        """
        return {
            'model_name': self.model_name,
            'max_tokens': self.max_tokens,
            'output_dir': self.output_dir
        }