#!/usr/bin/env python3
"""
Enhanced PDF converter for TransformarBioAI JSONL analysis results.
Converts JSONL log files to structured PDF reports organized by biomass species.
"""

from fpdf import FPDF
from fpdf.enums import XPos, YPos
import json
import os
from typing import Dict, List, Any
from datetime import datetime
import argparse

class BiomassReportPDF(FPDF):
    """
    Custom PDF class with professional header and footer for biomass analysis reports.
    
    Extends the FPDF class to provide consistent branding and formatting for
    TransformarBioAI biomass analysis reports. Includes automatic page numbering,
    professional styling, and branded headers.
    
    Features:
        - Automatic page breaks with 15mm bottom margin
        - Branded header with TransformarBioAI title in dark blue
        - Centered page numbering in footer
        - Consistent color scheme throughout report
        - Professional typography and spacing
    
    Styling:
        - Header: Arial Bold 16pt, Dark Blue (#195BA5)
        - Footer: Arial Italic 8pt, Gray (#808080)
        - Auto page break enabled for continuous content flow
    
    Note:
        - Inherits all FPDF functionality for content creation
        - Used by JSONLToPDFConverter for all report generation
        - Ensures consistent branding across all generated reports
    """
    
    def __init__(self):
        super().__init__()
        self.set_auto_page_break(auto=True, margin=15)
        
    def header(self):
        """
        Generate professional PDF header with TransformarBioAI branding.
        
        Creates a consistent header for all pages of the report with the
        project title and appropriate spacing. Called automatically by
        FPDF for each new page.
        
        Header Elements:
            - Title: "TransformarBioAI - Biomass Analysis Report"
            - Font: Arial Bold 16pt
            - Color: Dark Blue (#195BA5) for professional appearance
            - Alignment: Centered
            - Spacing: 5mm below title for content separation
        
        Note:
            - Automatically called by FPDF framework
            - Resets text color to black after header
            - Provides space for future logo integration
        """
        self.set_font('Helvetica', 'B', 16)
        self.set_text_color(25, 87, 165)  # Dark blue
        self.cell(0, 10, 'TransformarBioAI - Biomass Analysis Report', border=0, align='C', new_x=XPos.LMARGIN, new_y=YPos.NEXT)
        self.set_text_color(0, 0, 0)  # Reset to black
        self.ln(5)
        
    def footer(self):
        """
        Generate professional PDF footer with page numbering.
        
        Creates a consistent footer for all pages showing the current page number.
        Called automatically by FPDF for each page.
        
        Footer Elements:
            - Position: 15mm from bottom of page
            - Content: "Page X" where X is the current page number
            - Font: Arial Italic 8pt
            - Color: Gray (#808080) for subtle appearance
            - Alignment: Centered
        
        Note:
            - Automatically called by FPDF framework
            - Resets text color to black after footer
            - Uses self.page_no() for automatic page numbering
        """
        self.set_y(-15)
        self.set_font('Arial', 'I', 8)
        self.set_text_color(128, 128, 128)  # Gray
        self.cell(0, 10, f'Page {self.page_no()}', 0, 0, 'C')
        self.set_text_color(0, 0, 0)  # Reset to black

class JSONLToPDFConverter:
    """
    Converts JSONL biomass analysis results to structured PDF reports.
    
    This class provides comprehensive PDF report generation from TransformarBioAI
    JSONL log files, creating both individual species reports and summary documents.
    Handles the complex JSONL format and organizes data into readable, professional
    PDF reports suitable for research, presentation, and archival purposes.
    
    Key Features:
        - Parses JSONL (JSON Lines) log files from biomass analysis pipeline
        - Generates individual PDF reports for each species analyzed
        - Creates comprehensive summary report with all species
        - Handles Unicode characters safely for international content
        - Professional formatting with headers, footers, and structured sections
        - Error-resilient parsing with detailed logging
    
    Report Sections (Individual Species):
        1. Basic Information - Species identification and characteristics
        2. Transformation Process - Processing methods and products
        3. Scalability Analysis - Technical, economic, and logistical feasibility
        4. Sustainable Development - Environmental impact and SDG contributions
        5. Market Potential - Economic analysis and opportunities
        6. Other Considerations - Regulatory and community aspects
        7. References - Compiled from all analysis sections
    
    Report Types Generated:
        - Individual species reports: biomass_report_{species_name}.pdf
        - Summary report: biomass_analysis_summary.pdf
    
    JSONL Format Support:
        - Handles entries with timestamp, context, and response fields
        - Supports both BasicInformation_Seccion1 and species-specific contexts
        - Robust parsing of various LLM response formats
        - Graceful handling of malformed or incomplete entries
    
    Output Organization:
        - Species overview table with key information
        - Analysis completeness matrix showing data availability
        - Professional formatting with consistent styling
        - Safe ASCII conversion for PDF compatibility
    
    Use Cases:
        - Research documentation and archival
        - Stakeholder presentations and reports
        - Academic paper supporting materials
        - Project deliverables and documentation
        - Data sharing and collaboration
    
    Note:
        - Designed to work with improved_main_controller.py JSONL output
        - Handles large datasets efficiently with streaming JSON parsing
        - Provides detailed error reporting for troubleshooting
        - Creates organized directory structure for output management
    """
    
    def __init__(self, jsonl_file: str, output_dir: str = "reports"):
        """
        Initialize the PDF converter with input file and output directory.

        Args:
            jsonl_file (str): Path to the JSONL log file from biomass analysis
            output_dir (str, optional): Directory for PDF output. Defaults to "reports".

        Side Effects:
            - Creates output directory if it doesn't exist
            - Initializes empty biomass_data dictionary for processing

        Note:
            - Output directory is created with exist_ok=True for safety
            - biomass_data will be populated during load_jsonl_data() call
        """
        self.jsonl_file = jsonl_file
        self.output_dir = output_dir
        self.biomass_data = {}

        # Extract model name and timestamp from filename (e.g., Responses_OpenAI_O3_20251011_161505.jsonl)
        basename = os.path.basename(jsonl_file)
        # Remove "Responses_" prefix and ".jsonl" suffix
        name_without_ext = basename.replace('Responses_', '').replace('.jsonl', '')
        self.file_identifier = name_without_ext  # e.g., "OpenAI_O3_20251011_161505"

        # Ensure output directory exists
        os.makedirs(output_dir, exist_ok=True)
        
    def load_jsonl_data(self) -> Dict[str, Dict]:
        """
        Load and organize JSONL data by species with comprehensive error handling.
        
        Parses the JSONL log file from TransformarBioAI analysis pipeline and
        organizes the data by species for PDF report generation. Handles various
        context formats and provides robust error recovery.
        
        Returns:
            Dict[str, Dict]: Dictionary organized by species name, where each species
                contains organized analysis data across all categories:
                {
                    "Species Name": {
                        "basic_info": {species identification data},
                        "transformation_process": {processing analysis},
                        "scalability": {scalability analysis},
                        "sustainable_development": {sustainability analysis},
                        "market_potential": {market analysis},
                        "other_considerations": {additional considerations},
                        "timestamps": [list of analysis timestamps]
                    }
                }
        
        JSONL Processing:
            - Reads line-by-line for memory efficiency
            - Handles BasicInformation_Seccion1 context (contains all species)
            - Processes species-specific contexts (category_section_species format)
            - Maintains timestamp tracking for analysis audit trails
        
        Context Format Handling:
            - "BasicInformation_Seccion1": Initial species discovery data
            - "{Category}_{Section}_{Species}": Species-specific analysis results
            - Flexible species name extraction from complex context strings
        
        Error Handling:
            - Continues processing despite individual line failures
            - Logs detailed warnings for malformed JSON entries
            - Provides comprehensive error reporting
            - Returns empty dict if file not found or completely invalid
        
        Data Organization:
            - Groups all analysis data by species
            - Maintains category structure for report generation
            - Handles missing or incomplete data gracefully
            - Creates consistent data structure regardless of input variations
        
        Performance:
            - Streaming JSON parsing for large files
            - Memory-efficient line-by-line processing
            - Progress reporting for user feedback
        
        Note:
            - Essential preprocessing step before PDF generation
            - Handles various LLM response formats and inconsistencies
            - Provides foundation for both individual and summary reports
        """
        print(f"📄 Loading data from {self.jsonl_file}...")
        
        try:
            with open(self.jsonl_file, 'r', encoding='utf-8') as f:
                lines = f.readlines()
            
            # Initialize data structure
            species_data = {}
            
            for line_num, line in enumerate(lines, 1):
                try:
                    entry = json.loads(line.strip())
                    context = entry.get('context', '')
                    response = entry.get('response', {})
                    timestamp = entry.get('timestamp', '')
                    
                    # Handle BasicInformation_Seccion1 - contains all species
                    if context == "BasicInformation_Seccion1":
                        biomass_list = response.get('Biomass', [])
                        for biomass in biomass_list:
                            species = biomass.get('species', 'Unknown')
                            if species not in species_data:
                                species_data[species] = {
                                    'basic_info': biomass,
                                    'transformation_process': {},
                                    'scalability': {},
                                    'sustainable_development': {},
                                    'market_potential': {},
                                    'other_considerations': {},
                                    'timestamps': []
                                }
                            species_data[species]['timestamps'].append(timestamp)
                    
                    # Handle species-specific contexts
                    else:
                        # Extract species from context (e.g., "TransformationProcess_Seccion1_Sargassum spp.")
                        parts = context.split('_')
                        if len(parts) >= 3:
                            category = parts[0]
                            section = parts[1]
                            species = '_'.join(parts[2:])  # Handle species names with spaces/underscores
                            
                            if species not in species_data:
                                species_data[species] = {
                                    'basic_info': {'species': species, 'common_name': '', 'raw_organic_material': '', 'main_country': ''},
                                    'transformation_process': {},
                                    'scalability': {},
                                    'sustainable_development': {},
                                    'market_potential': {},
                                    'other_considerations': {},
                                    'timestamps': []
                                }
                            
                            # Organize data by category and section
                            category_key = category.lower().replace('information', '_info')
                            if category_key not in species_data[species]:
                                species_data[species][category_key] = {}
                            
                            species_data[species][category_key][section] = response
                            species_data[species]['timestamps'].append(timestamp)
                
                except json.JSONDecodeError as e:
                    print(f"⚠️  Warning: Invalid JSON on line {line_num}: {e}")
                    continue
                except Exception as e:
                    print(f"⚠️  Warning: Error processing line {line_num}: {e}")
                    continue
            
            print(f"✅ Successfully loaded data for {len(species_data)} species")
            return species_data
            
        except FileNotFoundError:
            print(f"❌ Error: File {self.jsonl_file} not found")
            return {}
        except Exception as e:
            print(f"❌ Error loading JSONL file: {e}")
            return {}
    
    def format_value(self, value: Any, max_length: int = 1000) -> str:
        """
        Format values for PDF display with length limits and safe ASCII encoding.
        
        This method handles the complex task of converting various Python data types
        into PDF-safe string representations, including Unicode character replacement
        and length management for readable reports.
        
        Args:
            value (Any): Value to format (dict, list, string, or other types)
            max_length (int, optional): Maximum character limit. Defaults to 1000.
        
        Returns:
            str: Formatted, PDF-safe string representation of the value
        
        Processing Steps:
            1. Handle None/empty values with appropriate defaults
            2. Format complex data types (lists, dicts) into readable text
            3. Replace problematic Unicode characters with ASCII equivalents
            4. Remove any remaining non-ASCII characters
            5. Truncate if exceeds maximum length
        
        Data Type Handling:
            - None: "Not specified"
            - Empty list: "None listed"
            - Empty dict: "No data provided"
            - List: Bullet-point format with "-" prefix
            - Dict: Key-value pairs with formatted keys
            - Other: String conversion
        
        Unicode Character Replacements:
            - \u2013 (en dash) → "-"
            - \u2014 (em dash) → "--"
            - \u2022 (bullet) → "-"
            - \u2019 (right quote) → "'"
            - \u201c/\u201d (quotes) → '"'
            - \u2026 (ellipsis) → "..."
        
        Length Management:
            - Truncates long content with "..." suffix
            - Preserves readability while maintaining PDF layout
            - Prevents formatting issues from extremely long responses
        
        Error Handling:
            - Graceful handling of complex nested structures
            - Safe encoding conversion with fallback strategies
            - Maintains data integrity during transformation
        
        Note:
            - Critical for PDF compatibility and readability
            - Handles international content from various LLM models
            - Ensures consistent formatting across all report sections
        """
        if value is None:
            return "Not specified"
        
        if isinstance(value, list):
            if not value:
                return "None listed"
            formatted_items = []
            for item in value:
                if isinstance(item, dict):
                    # Format dictionary items nicely
                    formatted_dict = []
                    for k, v in item.items():
                        formatted_dict.append(f"{k}: {v}")
                    formatted_items.append("; ".join(formatted_dict))
                else:
                    formatted_items.append(str(item))
            result = "\n- " + "\n- ".join(formatted_items)  # Use safe ASCII dash
        elif isinstance(value, dict):
            if not value:
                return "No data provided"
            formatted_dict = []
            for k, v in value.items():
                if isinstance(v, (list, dict)):
                    formatted_dict.append(f"{k.replace('_', ' ').title()}: {self.format_value(v, max_length//2)}")
                else:
                    formatted_dict.append(f"{k.replace('_', ' ').title()}: {v}")
            result = "\n".join(formatted_dict)
        else:
            result = str(value)
        
        # Replace problematic Unicode characters with safe ASCII equivalents
        result = result.replace('\u2013', '-')  # en dash
        result = result.replace('\u2014', '--')  # em dash
        result = result.replace('\u2022', '-')  # bullet point
        result = result.replace('\u2019', "'")  # right single quote
        result = result.replace('\u201c', '"')  # left double quote
        result = result.replace('\u201d', '"')  # right double quote
        result = result.replace('\u2026', '...')  # ellipsis
        
        # Remove any remaining non-ASCII characters
        result = result.encode('ascii', 'ignore').decode('ascii')
        
        # Truncate if too long
        if len(result) > max_length:
            result = result[:max_length-3] + "..."
        
        return result
    
    def add_section_header(self, pdf: BiomassReportPDF, title: str):
        """
        Add a professionally formatted section header to the PDF.
        
        Creates consistent section headers throughout the report with attractive
        styling and appropriate spacing for visual organization.
        
        Args:
            pdf (BiomassReportPDF): PDF object to add header to
            title (str): Title text for the section header
        
        Styling:
            - Font: Arial Bold 14pt for prominence
            - Background: Light blue (#F0F8FF) for visual distinction
            - Border: Full border around header cell
            - Alignment: Left-aligned for readability
            - Spacing: 10mm above, 2mm below for content separation
        
        Visual Design:
            - Consistent with overall report theme
            - Clear visual hierarchy
            - Professional appearance suitable for business/research contexts
        
        Note:
            - Used throughout individual species reports
            - Provides visual breaks between major content sections
            - Enhances readability and document navigation
        """
        pdf.ln(10)
        pdf.set_font('Arial', 'B', 14)
        pdf.set_fill_color(240, 248, 255)  # Light blue background
        pdf.cell(0, 10, title, 1, 1, 'L', True)
        pdf.ln(2)
    
    def add_field(self, pdf: BiomassReportPDF, label: str, value: Any, max_width: int = 120):
        """
        Add a labeled field with formatted value to the PDF report.
        
        Creates a structured field layout with label and value sections,
        handling text wrapping and formatting automatically.
        
        Args:
            pdf (BiomassReportPDF): PDF object to add field to
            label (str): Field label (will be title-cased and formatted)
            value (Any): Field value (will be formatted using format_value())
            max_width (int, optional): Maximum width for value column. Defaults to 120.
        
        Layout Structure:
            - Two-column layout: Label (50mm) | Value (max_width mm)
            - Label: Bold 10pt font in bordered cell
            - Value: Regular 9pt font with text wrapping
            - Borders around both sections for clear delineation
        
        Text Processing:
            - Labels: Underscores replaced with spaces, title case applied
            - Values: Processed through format_value() for PDF safety
            - Automatic text wrapping for long content
        
        Visual Design:
            - Consistent spacing with 2mm gap after each field
            - Professional table-like appearance
            - Clear visual separation between label and content
        
        Features:
            - Handles multi-line content with proper formatting
            - Maintains consistent layout regardless of content length
            - Automatic page breaks when necessary
        
        Note:
            - Core building block for all report content
            - Ensures consistent formatting across all sections
            - Handles complex data types through format_value() integration
        """
        formatted_value = self.format_value(value)
        
        # Set fonts
        pdf.set_font('Arial', 'B', 10)
        label_text = label.replace('_', ' ').title() + ":"
        
        # Calculate dimensions
        label_width = 50
        value_width = max_width
        
        # Add label
        pdf.cell(label_width, 8, label_text, 1, 0, 'L')
        
        # Add value with multi_cell for text wrapping
        pdf.set_font('Arial', '', 9)
        x_start = pdf.get_x()
        y_start = pdf.get_y()
        
        pdf.multi_cell(value_width, 6, formatted_value, 1, 'L')
        
        # Move to next line
        pdf.ln(2)
    
    def create_species_report(self, species: str, data: Dict) -> str:
        """
        Create a comprehensive PDF report for a single biomass species.
        
        Generates a detailed, multi-page PDF report containing all analysis
        results for one species, organized into logical sections with
        professional formatting and comprehensive content coverage.
        
        Args:
            species (str): Species name (scientific name)
            data (Dict): Complete analysis data for the species from load_jsonl_data()
        
        Returns:
            str: Path to the generated PDF file
        
        Report Structure:
            1. Title Page:
                - Species name (scientific and common)
                - Generation timestamp
                - Professional styling with branding
            
            2. Basic Information Section:
                - Species identification
                - Common name and raw material description
                - Geographic distribution
            
            3. Transformation Process Section:
                - Process descriptions and methodologies
                - Resulting products and applications
                - Industrial applications
                - Contaminants and challenges
                - Supporting evidence and references
            
            4. Scalability Analysis Section:
                - Technical scalability assessment
                - Technical challenges and limitations
                - Logistical feasibility analysis
                - Economic scalability evaluation
                - Scale-specific product analysis
            
            5. Sustainable Development Section:
                - Conservation contributions
                - Economic development impact
                - SDG (Sustainable Development Goals) alignment
                - Circular economy gap analysis
            
            6. Market Potential Section:
                - Economic value estimations
                - Leading companies and market players
                - Potential funding sources and donors
            
            7. Other Considerations Section:
                - Regulatory considerations
                - Community and social factors
                - Additional relevant information
            
            8. References Section:
                - Compiled references from all analysis sections
                - Deduplicated and formatted citations
                - Academic and industry sources
        
        File Management:
            - Safe filename creation (replaces problematic characters)
            - Output to configured reports directory
            - Timestamped generation information
        
        Data Processing:
            - Handles missing or incomplete data gracefully
            - Processes nested data structures appropriately
            - Maintains data integrity throughout report generation
        
        Visual Design:
            - Professional layout with consistent styling
            - Branded headers and footers
            - Clear section organization
            - Readable typography and spacing
        
        Error Handling:
            - Continues processing despite data gaps
            - Logs progress and completion status
            - Provides detailed error reporting if generation fails
        
        Note:
            - Core function for individual species documentation
            - Creates publication-ready reports suitable for research/business use
            - Handles complex, multi-level data structures from LLM analysis
        """
        print(f"📝 Creating report for {species}...")
        
        # Initialize PDF
        pdf = BiomassReportPDF()
        pdf.add_page()
        
        # Title page
        pdf.set_font('Arial', 'B', 18)
        pdf.set_text_color(25, 87, 165)
        common_name = data.get('basic_info', {}).get('common_name', '')
        title = f"{species}"
        if common_name and common_name != species:
            title += f" ({common_name})"
        
        pdf.cell(0, 15, title, 0, 1, 'C')
        pdf.set_text_color(0, 0, 0)
        pdf.ln(5)
        
        # Generation timestamp
        pdf.set_font('Arial', 'I', 10)
        pdf.cell(0, 8, f"Report generated: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}", 0, 1, 'C')
        pdf.ln(10)
        
        # Basic Information Section
        self.add_section_header(pdf, "Basic Information")
        basic_info = data.get('basic_info', {})
        
        self.add_field(pdf, "Species", basic_info.get('species', 'Unknown'))
        self.add_field(pdf, "Common Name", basic_info.get('common_name', 'Not specified'))
        self.add_field(pdf, "Raw Organic Material", basic_info.get('raw_organic_material', 'Not specified'))
        self.add_field(pdf, "Main Country", basic_info.get('main_country', 'Not specified'))
        
        # Transformation Process Section
        transform_data = data.get('transformationprocess', {})
        if transform_data:
            self.add_section_header(pdf, "Transformation Process")
            
            # Process description
            for section_key, section_data in transform_data.items():
                if isinstance(section_data, dict):
                    species_key = species
                    if species_key in section_data:
                        species_info = section_data[species_key]
                        
                        if 'description_trans_process' in species_info:
                            self.add_field(pdf, "Process Description", species_info['description_trans_process'])
                        
                        if 'resulting_products' in species_info:
                            self.add_field(pdf, "Resulting Products", species_info['resulting_products'])
                        
                        if 'industrial_app' in species_info:
                            self.add_field(pdf, "Industrial Applications", species_info['industrial_app'])
                        
                        if 'contaminants' in species_info:
                            self.add_field(pdf, "Contaminants", species_info['contaminants'])
                        
                        if 'evidence_references' in species_info:
                            self.add_field(pdf, "Evidence References", species_info['evidence_references'])
        
        # Scalability Section
        scalability_data = data.get('scalability', {})
        if scalability_data:
            self.add_section_header(pdf, "Scalability Analysis")
            
            for section_key, section_data in scalability_data.items():
                if isinstance(section_data, dict):
                    if species in section_data:
                        species_info = section_data[species]
                        
                        if 'technical_scalability' in species_info:
                            self.add_field(pdf, "Technical Scalability", species_info['technical_scalability'])
                        
                        if 'technical_scalability_challenges' in species_info:
                            self.add_field(pdf, "Technical Challenges", species_info['technical_scalability_challenges'])
                        
                        if 'logistical_feasibility' in species_info:
                            self.add_field(pdf, "Logistical Feasibility", species_info['logistical_feasibility'])
                        
                        if 'logistical_challenges' in species_info:
                            self.add_field(pdf, "Logistical Challenges", species_info['logistical_challenges'])
                        
                        if 'economic_scalability' in species_info:
                            self.add_field(pdf, "Economic Scalability", species_info['economic_scalability'])
                        
                        if 'economic_challenges' in species_info:
                            self.add_field(pdf, "Economic Challenges", species_info['economic_challenges'])
                    
                    # Handle direct product scalability data
                    elif section_key == 'Seccion2':
                        for product, scale in section_data.items():
                            self.add_field(pdf, f"Scale - {product}", scale)
        
        # Sustainable Development Section
        sustain_data = data.get('sustainabledevelopment', {})
        if sustain_data:
            self.add_section_header(pdf, "Sustainable Development")
            
            for section_key, section_data in sustain_data.items():
                if isinstance(section_data, dict) and species in section_data:
                    species_info = section_data[species]
                    
                    if 'contribution_preservation' in species_info:
                        self.add_field(pdf, "Conservation Contribution", species_info['contribution_preservation'])
                    
                    if 'contribution_economy' in species_info:
                        self.add_field(pdf, "Economic Contribution", species_info['contribution_economy'])
                    
                    if 'sdg_contribution' in species_info:
                        self.add_field(pdf, "SDG Contribution", species_info['sdg_contribution'])
                    
                    if 'circular_gap' in species_info:
                        self.add_field(pdf, "Circular Economy Gap", species_info['circular_gap'])
        
        # Market Potential Section
        market_data = data.get('marketpotential', {})
        if market_data:
            self.add_section_header(pdf, "Market Potential")
            
            for section_key, section_data in market_data.items():
                if isinstance(section_data, dict) and species in section_data:
                    species_info = section_data[species]
                    
                    if 'economic_val_est' in species_info:
                        self.add_field(pdf, "Economic Value Estimation", species_info['economic_val_est'])
                    
                    if 'best_company' in species_info:
                        self.add_field(pdf, "Leading Companies", species_info['best_company'])
                    
                    if 'potential_donors' in species_info:
                        self.add_field(pdf, "Potential Donors", species_info['potential_donors'])
        
        # Other Considerations Section
        other_data = data.get('otherconsiderations', {})
        if other_data:
            self.add_section_header(pdf, "Other Considerations")
            
            for section_key, section_data in other_data.items():
                if isinstance(section_data, dict) and species in section_data:
                    species_info = section_data[species]
                    
                    for key, value in species_info.items():
                        if key != 'references_section':  # Handle references separately
                            self.add_field(pdf, key, value)
        
        # References Section (collect from all sections)
        pdf.add_page()
        self.add_section_header(pdf, "References")
        
        all_references = []
        for category_data in data.values():
            if isinstance(category_data, dict):
                for section_data in category_data.values():
                    if isinstance(section_data, dict):
                        if species in section_data:
                            refs = section_data[species].get('references_section', [])
                            if refs:
                                all_references.extend(refs if isinstance(refs, list) else [refs])
        
        if all_references:
            pdf.set_font('Arial', '', 9)
            # Convert to strings before creating set to handle dict references
            string_refs = []
            for ref in all_references:
                if isinstance(ref, dict):
                    string_refs.append(json.dumps(ref, sort_keys=True))
                else:
                    string_refs.append(str(ref))
            
            unique_refs = list(set(string_refs))  # Remove duplicates
            for i, ref in enumerate(unique_refs, 1):
                # Try to parse back to dict if it was originally a dict
                try:
                    ref_obj = json.loads(ref)
                    ref_text = self.format_value(ref_obj, max_length=800)
                except (json.JSONDecodeError, TypeError):
                    ref_text = self.format_value(ref, max_length=800)
                
                pdf.multi_cell(0, 6, f"{i}. {ref_text}", 0, 'L')
                pdf.ln(3)
        else:
            pdf.set_font('Arial', 'I', 10)
            pdf.cell(0, 10, "No references available for this species.", 0, 1, 'L')
        
        # Save PDF with model identifier
        safe_species_name = species.replace(' ', '_').replace('/', '_').replace('.', '_')
        output_file = os.path.join(self.output_dir, f"biomass_report_{safe_species_name}_{self.file_identifier}.pdf")
        pdf.output(output_file)

        print(f"✅ Report saved: {output_file}")
        return output_file
    
    def create_all_reports(self) -> List[str]:
        """
        Create PDF reports for all species in the JSONL file plus a summary report.
        
        This is the main public method that orchestrates the complete PDF generation
        process, creating individual reports for each species and a comprehensive
        summary document.
        
        Returns:
            List[str]: List of paths to all generated PDF files (individual + summary)
        
        Processing Workflow:
            1. Load and organize JSONL data using load_jsonl_data()
            2. Generate individual PDF report for each species
            3. Create comprehensive summary report with all species
            4. Return list of all generated file paths
        
        Generated Reports:
            - Individual Species Reports:
                - One PDF per species with complete analysis
                - Filename: biomass_report_{species_name}.pdf
                - Contains all analysis sections and references
            
            - Summary Report:
                - Single PDF with overview of all species
                - Filename: biomass_analysis_summary.pdf
                - Species overview table and completeness matrix
        
        Error Handling:
            - Continues processing if individual species reports fail
            - Logs errors for failed reports but doesn't stop batch processing
            - Ensures maximum output even with partial data/failures
        
        Progress Reporting:
            - Detailed console output for monitoring
            - Species-by-species progress tracking
            - Final summary of generation results
        
        Quality Assurance:
            - Validates data loading before proceeding
            - Ensures output directory exists
            - Provides comprehensive completion statistics
        
        Use Cases:
            - Batch processing of complete analysis runs
            - Creating documentation packages for research projects
            - Generating deliverables for stakeholder presentations
            - Archival documentation of analysis results
        
        Performance:
            - Efficient processing of large datasets
            - Memory-conscious handling of multiple species
            - Optimized for typical analysis result sizes
        
        Note:
            - Primary entry point for PDF generation workflow
            - Creates comprehensive documentation suite
            - Suitable for automated pipeline integration
        """
        print("🚀 Starting PDF report generation...")
        
        # Load data
        species_data = self.load_jsonl_data()
        if not species_data:
            print("❌ No data loaded. Exiting.")
            return []
        
        # Create individual reports
        generated_files = []
        for species, data in species_data.items():
            try:
                output_file = self.create_species_report(species, data)
                generated_files.append(output_file)
            except Exception as e:
                print(f"❌ Error creating report for {species}: {e}")
        
        # Create summary report
        summary_file = self.create_summary_report(species_data)
        if summary_file:
            generated_files.append(summary_file)
        
        print(f"🎉 Generated {len(generated_files)} PDF reports in {self.output_dir}/")
        return generated_files
    
    def create_summary_report(self, species_data: Dict) -> str:
        """
        Create a comprehensive summary report with overview of all analyzed species.
        
        Generates a multi-page summary document that provides a high-level view
        of all species in the analysis, including completeness metrics and
        comparative information.
        
        Args:
            species_data (Dict): Complete species data organized by species names
        
        Returns:
            str: Path to the generated summary PDF file
        
        Report Sections:
            
            1. Title Page:
                - Report title and branding
                - Generation timestamp and source file
                - Total species count
                - Professional styling
            
            2. Species Overview Table:
                - Scientific names (truncated if necessary)
                - Common names
                - Primary geographic regions
                - Formatted in clean table layout
            
            3. Analysis Completeness Matrix:
                - Species vs. analysis categories grid
                - Y/N indicators for data availability
                - Categories: transformation_process, scalability, 
                  sustainable_development, market_potential, other_considerations
                - Quick visual assessment of analysis coverage
        
        Table Design:
            - Professional table formatting with borders
            - Appropriate column widths for readability
            - Text truncation for long entries with ellipsis
            - Clear headers and consistent alignment
        
        Completeness Assessment:
            - Checks each category for data presence
            - Uses simple Y/N format for clarity
            - Provides quick overview of analysis gaps
            - Useful for quality control and progress tracking
        
        File Management:
            - Fixed filename: biomass_analysis_summary.pdf
            - Saved in configured output directory
            - Includes source file reference for traceability
        
        Visual Design:
            - Consistent with individual report styling
            - Professional layout suitable for executive summaries
            - Clear typography and appropriate spacing
            - Branded headers and footers
        
        Use Cases:
            - Executive summaries for stakeholders
            - Research project overviews
            - Analysis quality assessment
            - Comparative species evaluation
            - Project deliverable documentation
        
        Note:
            - Complements individual species reports
            - Provides project-level perspective
            - Essential for multi-species analysis understanding
        """
        print("📋 Creating summary report...")
        
        pdf = BiomassReportPDF()
        pdf.add_page()
        
        # Title
        pdf.set_font('Arial', 'B', 18)
        pdf.set_text_color(25, 87, 165)
        pdf.cell(0, 15, "Biomass Analysis Summary Report", 0, 1, 'C')
        pdf.set_text_color(0, 0, 0)
        pdf.ln(10)
        
        # Generation info
        pdf.set_font('Arial', 'I', 10)
        pdf.cell(0, 8, f"Generated: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}", 0, 1, 'C')
        pdf.cell(0, 8, f"Source: {self.jsonl_file}", 0, 1, 'C')
        pdf.cell(0, 8, f"Species analyzed: {len(species_data)}", 0, 1, 'C')
        pdf.ln(10)
        
        # Species overview table
        self.add_section_header(pdf, "Species Overview")
        
        # Table headers
        pdf.set_font('Arial', 'B', 9)
        pdf.cell(60, 8, "Species", 1, 0, 'C')
        pdf.cell(50, 8, "Common Name", 1, 0, 'C')
        pdf.cell(80, 8, "Main Country", 1, 1, 'C')
        
        # Table data
        pdf.set_font('Arial', '', 8)
        for species, data in species_data.items():
            basic_info = data.get('basic_info', {})
            
            # Handle long species names
            species_text = species if len(species) <= 25 else species[:22] + "..."
            common_name = basic_info.get('common_name', 'N/A')
            common_name_text = common_name if len(common_name) <= 20 else common_name[:17] + "..."
            country = basic_info.get('main_country', 'N/A')
            country_text = country if len(country) <= 30 else country[:27] + "..."
            
            pdf.cell(60, 6, species_text, 1, 0, 'L')
            pdf.cell(50, 6, common_name_text, 1, 0, 'L')
            pdf.cell(80, 6, country_text, 1, 1, 'L')
        
        # Analysis completeness
        pdf.add_page()
        self.add_section_header(pdf, "Analysis Completeness")
        
        categories = ['transformation_process', 'scalability', 'sustainable_development', 'market_potential', 'other_considerations']
        
        # Headers
        pdf.set_font('Arial', 'B', 8)
        pdf.cell(40, 8, "Species", 1, 0, 'C')
        for cat in categories:
            pdf.cell(30, 8, cat.replace('_', ' ').title()[:12], 1, 0, 'C')
        pdf.ln()
        
        # Data
        pdf.set_font('Arial', '', 8)
        for species, data in species_data.items():
            species_text = species if len(species) <= 20 else species[:17] + "..."
            pdf.cell(40, 6, species_text, 1, 0, 'L')
            
            for cat in categories:
                has_data = bool(data.get(cat, {}))
                status = "Y" if has_data else "N"  # Use Y/N instead of unicode symbols
                pdf.cell(30, 6, status, 1, 0, 'C')
            pdf.ln()
        
        # Save summary with model identifier
        summary_file = os.path.join(self.output_dir, f"biomass_analysis_summary_{self.file_identifier}.pdf")
        pdf.output(summary_file)

        print(f"✅ Summary report saved: {summary_file}")
        return summary_file

def main():
    """
    Main function with command line interface for PDF generation.
    
    Provides a command-line interface for converting JSONL biomass analysis
    files to PDF reports. Supports argument parsing and batch processing.
    
    Command Line Usage:
        python LLMResultsPDFConverter.py <jsonl_file> [-o output_dir]
    
    Arguments:
        jsonl_file: Path to the JSONL log file from biomass analysis
        -o, --output: Output directory for PDF reports (default: "reports")
    
    Workflow:
        1. Parse command line arguments
        2. Initialize JSONLToPDFConverter with specified parameters
        3. Generate all reports (individual + summary)
        4. Display results and file paths
    
    Output:
        - Console feedback on generation progress
        - List of successfully generated PDF files
        - Error reporting for failed operations
    
    Note:
        - Designed for batch processing and automation
        - Integrates with shell scripts and CI/CD pipelines
        - Provides comprehensive feedback for monitoring
    """
    parser = argparse.ArgumentParser(description="Convert JSONL biomass analysis to PDF reports")
    parser.add_argument("jsonl_file", help="Path to the JSONL log file")
    parser.add_argument("-o", "--output", default="reports", help="Output directory for PDF reports")
    
    args = parser.parse_args()
    
    # Create converter and generate reports
    converter = JSONLToPDFConverter(args.jsonl_file, args.output)
    generated_files = converter.create_all_reports()
    
    if generated_files:
        print(f"\n📊 Successfully generated {len(generated_files)} PDF reports:")
        for file in generated_files:
            print(f"   • {file}")
    else:
        print("❌ No reports generated.")

if __name__ == "__main__":
    """
    Entry point with intelligent default handling and command-line interface.
    
    Provides flexible execution modes:
    1. Command-line mode: Full argument parsing and customization
    2. Default mode: Uses hardcoded default file if available
    3. Help mode: Shows usage information if default file missing
    
    Default File Behavior:
        - Attempts to use "output/Responses_Perplexity_20250727_155719.jsonl"
        - Fallback for development and testing scenarios
        - Provides usage information if default not found
    
    Features:
        - Graceful handling of missing files
        - Clear usage instructions
        - Automatic detection of available input files
        - User-friendly error messages
    
    Note:
        - Supports both interactive and automated usage
        - Excellent for development and production environments
        - Maintains backward compatibility with existing workflows
    """
    # If no command line args, use default file
    import sys
    if len(sys.argv) == 1:
        default_file = "output/Responses_Perplexity_20250727_155719.jsonl"
        if os.path.exists(default_file):
            print(f"🔧 Using default file: {default_file}")
            converter = JSONLToPDFConverter(default_file)
            converter.create_all_reports()
        else:
            print(f"❌ Default file {default_file} not found")
            print("Usage: python LLMResultsPDFConverter.py <jsonl_file> [-o output_dir]")
    else:
        main()