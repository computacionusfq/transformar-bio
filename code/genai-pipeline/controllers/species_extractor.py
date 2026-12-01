"""
Species Extractor Module for TransformarBioAI

This module handles the extraction and validation of species data from LLM responses,
providing a focused, single-responsibility component for species data processing.

Author: TransformarBioAI Team
Project: BID-funded USFQ biomass revalorization research
"""

from typing import Dict, Any, List
import logging


class SpeciesExtractor:
    """
    Handles extraction and validation of species data from various response formats.
    
    This class focuses solely on parsing LLM responses to extract species information,
    handling different response structures and providing robust error handling.
    """
    
    def __init__(self, logger: logging.Logger):
        """
        Initialize the species extractor.
        
        Args:
            logger: Configured logger instance
        """
        self.logger = logger
        self.extracted_species = {}
    
    def extract_species_from_response(self, response: Dict[str, Any]) -> Dict[str, str]:
        """
        Extract species names from the basic information response with robust error handling.
        
        Args:
            response: LLM response containing biomass species data
            
        Returns:
            Dict[str, str]: Mapping of species keys to species names
            
        Raises:
            ValueError: If no valid species data can be extracted
        """
        try:
            self.logger.debug(f"Response structure: {list(response.keys())}")
            
            # Handle different possible key structures after normalization
            biomass_data = self._find_biomass_data(response)
            
            if biomass_data is None:
                raise ValueError(f"No biomass data found. Available keys: {list(response.keys())}")
            
            if not isinstance(biomass_data, list):
                raise ValueError(f"Biomass data is not a list, it's a {type(biomass_data)}")
            
            if not biomass_data:
                raise ValueError("Biomass data list is empty")
            
            extracted_species = self._extract_species_names(biomass_data)
            
            if not extracted_species:
                raise ValueError("No species could be extracted from the response")
            
            self.extracted_species = extracted_species
            return extracted_species
                    
        except Exception as e:
            self.logger.error(f"Failed to extract species: {str(e)}")
            self.logger.error(f"Response keys: {list(response.keys()) if isinstance(response, dict) else 'Not a dict'}")
            if isinstance(response, dict):
                for key, value in response.items():
                    self.logger.error(f"  {key}: {type(value)} - {str(value)[:200]}...")
            raise ValueError(f"Species extraction failed: {str(e)}")
    
    def _find_biomass_data(self, response: Dict[str, Any]) -> List[Dict[str, Any]]:
        """
        Find biomass data using multiple fallback strategies.
        
        Args:
            response: LLM response dictionary
            
        Returns:
            List of biomass data objects or None if not found
        """
        # Strategy 1: Direct 'Biomass' key
        if 'Biomass' in response:
            return response['Biomass']
        
        # Strategy 2: Look for normalized keys (with spaces or case variations)
        for key in response.keys():
            if 'biomass' in key.lower():
                self.logger.info(f"Found biomass data under key: {key}")
                return response[key]
        
        # Strategy 3: Look for the first list in the response
        for key, value in response.items():
            if isinstance(value, list) and value:
                self.logger.info(f"Using key '{key}' as biomass data")
                return value
        
        return None
    
    def _extract_species_names(self, biomass_data: List[Dict[str, Any]]) -> Dict[str, str]:
        """
        Extract species names from biomass data list.
        
        Args:
            biomass_data: List of biomass objects
            
        Returns:
            Dict mapping species keys to species names
        """
        extracted_species = {}
        extracted_count = 0
        
        for j, specie_data in enumerate(biomass_data):
            if not isinstance(specie_data, dict):
                self.logger.warning(f"Skipping invalid species data at index {j}: {specie_data}")
                continue
                
            # Find the species field (handles variations in field names)
            species_value = self._find_species_field(specie_data)
            
            if species_value:
                species_key = f"species_{extracted_count}"
                extracted_species[species_key] = species_value
                extracted_count += 1
                self.logger.debug(f"Extracted species {extracted_count}: {species_value}")
            else:
                self.logger.warning(f"No species field found in data: {list(specie_data.keys())}")
        
        return extracted_species
    
    def _find_species_field(self, specie_data: Dict[str, Any]) -> str:
        """
        Find species field value from various field name variations.
        
        Args:
            specie_data: Single species data dictionary
            
        Returns:
            Species name string or None if not found
        """
        # Look for common species field names
        possible_species_fields = ['species', 'specie', 'scientific_name', 'name']
        
        for field_name in possible_species_fields:
            for actual_field in specie_data.keys():
                if field_name in actual_field.lower():
                    return specie_data[actual_field]
        
        return None
    
    def get_extracted_species(self) -> Dict[str, str]:
        """
        Get the currently extracted species.
        
        Returns:
            Dict mapping species keys to species names
        """
        return self.extracted_species.copy()
    
    def get_species_count(self) -> int:
        """
        Get count of extracted species.
        
        Returns:
            Number of extracted species
        """
        return len(self.extracted_species)