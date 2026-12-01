"""
Output Generator Module for TransformarBioAI

This module handles the generation of output files (CSV, JSONL) and logging
for the biomass analysis pipeline, providing focused functionality for data export.

Author: TransformarBioAI Team
Project: BID-funded USFQ biomass revalorization research
"""

import json
import os
import pandas as pd
from datetime import datetime
from typing import Dict, Any, List
import logging


class OutputGenerator:
    """
    Handles generation of output files and logging for biomass analysis results.
    
    This class focuses on converting analysis responses into structured output formats
    and managing comprehensive logging of the analysis process.
    """
    
    def __init__(self, model_name: str, output_dir: str, logger: logging.Logger):
        """
        Initialize the output generator.
        
        Args:
            model_name: Name of the LLM model used for analysis
            output_dir: Directory for output files
            logger: Configured logger instance
        """
        self.model_name = model_name
        self.output_dir = output_dir
        self.logger = logger
        
        # Setup log file (using JSONL format - JSON Lines)
        timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
        self.log_file = os.path.join(output_dir, f'Responses_{model_name}_{timestamp}.jsonl')
        
        # Ensure output directory exists
        os.makedirs(output_dir, exist_ok=True)
    
    def log_response(self, context: str, response: Dict[str, Any]):
        """
        Log response to file in JSON Lines format (JSONL) for analysis and debugging.
        
        Args:
            context: Descriptive context for the response
            response: LLM response data to log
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
    
    def generate_csv_output(self, responses: Dict[str, Any]) -> str:
        """
        Generate final CSV output with comprehensive analysis results.
        
        Args:
            responses: Complete responses dictionary from analysis pipeline
            
        Returns:
            Path to the generated CSV file
            
        Raises:
            ValueError: If no data is available for export
        """
        try:
            self.logger.info("Generating final CSV output...")
            
            final_json = self._consolidate_responses(responses)
            
            # Create DataFrame and save to CSV
            if final_json:
                df = pd.DataFrame.from_dict(final_json, orient='index')
                timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
                output_file = os.path.join(self.output_dir, f'biomass_analysis_{self.model_name}_{timestamp}.csv')
                df.to_csv(output_file, index_label='Species')
                
                self.logger.info(f"Final CSV output saved to: {output_file}")
                return output_file
            else:
                raise ValueError("No data to export")
                
        except Exception as e:
            self.logger.error(f"Failed to generate CSV output: {str(e)}")
            raise
    
    def _consolidate_responses(self, responses: Dict[str, Any]) -> Dict[str, Any]:
        """
        Consolidate responses from all analysis categories into a flat structure.
        
        Args:
            responses: Complete responses dictionary
            
        Returns:
            Consolidated data dictionary suitable for DataFrame creation
        """
        final_json = {}
        
        for big_section in responses:
            for section in responses[big_section]:
                if big_section == "BasicInformation" and section == "Seccion1":
                    # Handle basic information section
                    final_json = self._process_basic_information(responses[big_section][section], final_json)
                else:
                    # Handle other sections
                    final_json = self._process_other_sections(responses[big_section][section], final_json)
        
        return final_json
    
    def _process_basic_information(self, basic_info_response: Dict[str, Any], 
                                 final_json: Dict[str, Any]) -> Dict[str, Any]:
        """
        Process BasicInformation section data.
        
        Args:
            basic_info_response: Basic information response data
            final_json: Current consolidated data
            
        Returns:
            Updated consolidated data
        """
        biomass_data = basic_info_response.get("Biomass", [])
        for species_data in biomass_data:
            if isinstance(species_data, dict):
                # Find species key
                species_key = self._find_species_key(species_data)
                
                if species_key and species_data[species_key]:
                    species_name = species_data.pop(species_key)
                    final_json[species_name] = species_data
        
        return final_json
    
    def _process_other_sections(self, section_response: Dict[str, Any], 
                              final_json: Dict[str, Any]) -> Dict[str, Any]:
        """
        Process other analysis sections data.
        
        Args:
            section_response: Section response data
            final_json: Current consolidated data
            
        Returns:
            Updated consolidated data
        """
        for species_name in section_response:
            if species_name not in final_json:
                final_json[species_name] = {}
            
            species_data = section_response[species_name]
            if isinstance(species_data, dict):
                final_json[species_name].update(species_data)
        
        return final_json
    
    def _find_species_key(self, species_data: Dict[str, Any]) -> str:
        """
        Find the species key in species data dictionary.
        
        Args:
            species_data: Species data dictionary
            
        Returns:
            Species key name or None if not found
        """
        for key in species_data.keys():
            if 'specie' in key.lower():
                return key
        return None
    
    def get_log_file_path(self) -> str:
        """
        Get the path to the JSONL log file.
        
        Returns:
            Path to the JSONL log file
        """
        return self.log_file
    
    @staticmethod
    def read_jsonl_log(log_file_path: str) -> List[Dict[str, Any]]:
        """
        Helper method to read JSONL log files back into Python data structures.
        
        Args:
            log_file_path: Path to the JSONL log file to read
            
        Returns:
            List of parsed log entries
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
    
    def generate_summary_report(self, responses: Dict[str, Any], species_count: int) -> str:
        """
        Generate a summary report of the analysis.
        
        Args:
            responses: Complete responses dictionary
            species_count: Number of species processed
            
        Returns:
            Path to the generated summary report
        """
        try:
            timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
            summary_file = os.path.join(self.output_dir, f'analysis_summary_{self.model_name}_{timestamp}.txt')
            
            with open(summary_file, 'w', encoding='utf-8') as f:
                f.write(f"Biomass Analysis Summary Report\n")
                f.write(f"{'=' * 40}\n\n")
                f.write(f"Model Used: {self.model_name}\n")
                f.write(f"Analysis Date: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}\n")
                f.write(f"Species Processed: {species_count}\n")
                f.write(f"Output Directory: {self.output_dir}\n")
                f.write(f"Log File: {os.path.basename(self.log_file)}\n\n")
                
                # Count sections processed
                section_counts = {}
                for category in responses:
                    section_counts[category] = len(responses[category])
                
                f.write("Analysis Categories Processed:\n")
                for category, count in section_counts.items():
                    f.write(f"  - {category}: {count} sections\n")
                
                f.write(f"\nTotal Log Entries: {self._count_log_entries()}\n")
            
            self.logger.info(f"Summary report generated: {summary_file}")
            return summary_file
            
        except Exception as e:
            self.logger.error(f"Failed to generate summary report: {str(e)}")
            return ""
    
    def _count_log_entries(self) -> int:
        """
        Count the number of entries in the log file.
        
        Returns:
            Number of log entries
        """
        try:
            if os.path.exists(self.log_file):
                with open(self.log_file, 'r', encoding='utf-8') as f:
                    return sum(1 for line in f if line.strip())
            return 0
        except Exception:
            return 0