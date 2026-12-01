"""
Response Processor Module for TransformarBioAI

This module handles LLM interactions, prompt processing, and response management
for the biomass analysis pipeline, providing focused functionality for API communication.

Author: TransformarBioAI Team
Project: BID-funded USFQ biomass revalorization research
"""

from typing import Dict, Any, List, Optional, Tuple
import logging
import json
from datetime import datetime

#import Prompts as pr
from prompts import Prompts_fewshot as pr
from prompts import Responses_Prompts as rp


class ResponseProcessor:
    """
    Handles LLM interactions and response processing for biomass analysis.
    
    This class focuses on managing API calls, processing responses, and extracting
    required information for the analysis pipeline.
    """
    
    def __init__(self, llm_api: Any, max_tokens: int, model_name: str, logger: logging.Logger):
        """
        Initialize the response processor.
        
        Args:
            llm_api: LLM interface instance
            max_tokens: Maximum tokens per request
            model_name: Name of the LLM model being used
            logger: Configured logger instance
        """
        self.llm_api = llm_api
        self.max_tokens = max_tokens
        self.model_name = model_name
        self.logger = logger
        self.responses = {}
        self.required_info = {
            "species": {},
            "trl_eu": {},
            "resulting_products": {},
            "industrial_app": {},
            "description_trans_process": {}
        }
    
    def get_basic_information(self, prompts_to_use: Dict[str, Any]) -> Dict[str, Any]:
        """
        Get basic species information from LLM using the first prompt section.
        
        Args:
            prompts_to_use: Dictionary containing all prompt templates
            
        Returns:
            LLM response containing species data
            
        Raises:
            Exception: If LLM request fails or response is invalid
        """
        try:
            self.logger.info("Getting basic species information...")
            
            self.responses["BasicInformation"] = {}
            
            # Get species list
            prompt = prompts_to_use["BasicInformation"]["Seccion1"]
            timeout = self._get_timeout()
            
            response = self.llm_api.get_json_response(
                prompt, 
                max_tokens=self.max_tokens,
                response_format=rp.BISeccion1,
                timeout=timeout
            )
            
            self.responses["BasicInformation"]["Seccion1"] = response
            
            # Debug: Print the actual response structure
            self.logger.debug(f"Raw response structure: {response}")
            
            self.logger.info("Successfully obtained basic information from LLM")
            return response
            
        except Exception as e:
            self.logger.error(f"Failed to get basic information: {str(e)}")
            raise
    
    def process_species_through_categories(self, species_data: Dict[str, str], 
                                         prompts_to_use: Dict[str, Any]) -> Dict[str, Any]:
        """
        Process each species through all analysis categories.
        
        Args:
            species_data: Dictionary mapping species keys to species names
            prompts_to_use: Dictionary containing all prompt templates
            
        Returns:
            Complete responses dictionary organized by category and section
        """
        species_count = len(species_data)
        self.logger.info(f"Processing {species_count} species through analysis pipeline...")
        
        # Update required info with species data
        self.required_info['species'] = species_data
        
        for species_idx, (species_key, species_name) in enumerate(species_data.items()):
            self.logger.info(f"Processing species {species_idx + 1}/{species_count}: {species_name}")
            
            try:
                self._process_single_species(species_key, species_name, prompts_to_use)
            except Exception as e:
                self.logger.error(f"Failed to process species '{species_name}': {str(e)}")
                # Continue with other species instead of failing completely
                continue
        
        return self.responses
    
    def _process_single_species(self, species_key: str, species_name: str, prompts_to_use: Dict[str, Any]):
        """
        Process a single species through all analysis categories.
        
        Args:
            species_key: Internal species key (e.g., "species_0")
            species_name: Actual species name for processing
            prompts_to_use: Complete prompts dictionary
        """
        for group_name in prompts_to_use:
            if group_name == "BasicInformation":
                continue  # Already processed
                
            if group_name not in self.responses:
                self.responses[group_name] = {}
            
            for section_name in prompts_to_use[group_name]:
                try:
                    self._process_section(species_key, species_name, group_name, section_name, prompts_to_use)
                except Exception as e:
                    self.logger.error(f"Failed to process {group_name}.{section_name} for {species_name}: {str(e)}")
                    continue
    
    def _process_section(self, species_key: str, species_name: str, group_name: str, 
                        section_name: str, prompts_to_use: Dict[str, Any]):
        """
        Process a specific prompt section for a species.
        
        Args:
            species_key: Internal species identifier
            species_name: Actual species name for the LLM prompt
            group_name: Analysis category
            section_name: Specific section within category
            prompts_to_use: Complete prompts dictionary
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
        timeout = self._get_timeout()
        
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
        
        # Extract required information for future prompts
        self._extract_required_info(species_key, group_name, response_json, species_name)
    
    def _build_prompt_arguments(self, species_key: str, group_name: str, section_name: str) -> tuple:
        """
        Build arguments for prompt formatting based on previous responses.
        
        Args:
            species_key: Internal species identifier
            group_name: Current analysis category
            section_name: Current section within the category
            
        Returns:
            Ordered arguments matching the prompt template's format string placeholders
        """
        try:
            required_fields = pr.req_prompt[group_name][section_name]
            args = []
            
            species_index = species_key.split('_')[1]
            
            for field in required_fields:
                if field == "species":
                    args.append(self.required_info['species'][species_key])
                else:
                    field_key = f"{field}_{species_index}"
                    if field_key in self.required_info[field]:
                        value = self.required_info[field][field_key]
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
    
    def _extract_required_info(self, species_key: str, group_name: str, 
                              response_data: Dict[str, Any], species_name: str):
        """
        Extract information needed for subsequent prompts from current response.
        
        Args:
            species_key: Internal species identifier
            group_name: Current analysis category being processed
            response_data: LLM response containing analysis results
            species_name: Actual species name for data organization
        """
        if group_name not in ["BasicInformation", "TransformationProcess"]:
            return
        
        species_index = species_key.split('_')[1]
        
        for info_type in self.required_info.keys():
            if info_type == "species":
                continue
                
            if len(self.required_info['species']) != len(self.required_info[info_type]):
                # Look for the required information in the response
                if species_name in response_data:
                    species_data = response_data[species_name]
                    
                    for response_key, response_value in species_data.items():
                        if self._key_matches_info_type(response_key, info_type):
                            field_key = f"{info_type}_{species_index}"
                            
                            if isinstance(response_value, dict):
                                # Handle nested dictionary values
                                self.required_info[info_type][field_key] = []
                                for sub_key, sub_value in response_value.items():
                                    if self._key_matches_info_type(sub_key, info_type):
                                        if field_key not in self.required_info[info_type]:
                                            self.required_info[info_type][field_key] = []
                                        self.required_info[info_type][field_key].append(sub_value)
                            else:
                                self.required_info[info_type][field_key] = response_value
    
    def _key_matches_info_type(self, key: str, info_type: str) -> bool:
        """
        Check if a response key matches the required information type.
        
        Args:
            key: Field name from LLM response
            info_type: Required information type we're looking for
            
        Returns:
            True if the key matches the information type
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
    
    def _get_timeout(self) -> int:
        """
        Get appropriate timeout based on model type.
        
        Returns:
            Timeout in seconds
        """
        return 120 if self.model_name == "OpenAI_O3" else 30
    
    def get_responses(self) -> Dict[str, Any]:
        """
        Get all processed responses.
        
        Returns:
            Complete responses dictionary
        """
        return self.responses.copy()
    
    def get_required_info(self) -> Dict[str, Any]:
        """
        Get extracted required information.
        
        Returns:
            Required information dictionary
        """
        return self.required_info.copy()