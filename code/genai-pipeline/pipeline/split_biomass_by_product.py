#!/usr/bin/env python3
"""
Enhanced script to split JSONL biomass analysis files by product.
This version handles both OpenAI and Perplexity formats correctly.
Each biomass-product combination will be saved as a separate JSONL file with ALL sections.

Author: TransformarBioAI Project
Enhanced by: Claude Code
"""

import json
import os
import sys
import glob
import argparse
from datetime import datetime
from pathlib import Path
from typing import Dict, List, Any, Tuple, Optional
import re


def load_jsonl_file(file_path: str) -> List[Dict[str, Any]]:
    """Load JSONL file and return list of entries."""
    entries = []
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            for line_num, line in enumerate(f, 1):
                line = line.strip()
                if not line:
                    continue
                try:
                    entry = json.loads(line)
                    # Skip entries with errors (check both top-level and response-level)
                    if entry.get('error', False):
                        print(f"Warning: Skipping error entry on line {line_num}")
                        continue
                    # Also check for errors inside response field
                    response = entry.get('response', {})
                    if isinstance(response, dict) and response.get('error', False):
                        print(f"Warning: Skipping entry with error response on line {line_num}: {entry.get('context', '')}")
                        continue
                    entries.append(entry)
                except json.JSONDecodeError as e:
                    print(f"Warning: Invalid JSON on line {line_num}: {e}")
                    continue
    except FileNotFoundError:
        print(f"Error: File not found: {file_path}")
        sys.exit(1)
    except Exception as e:
        print(f"Error reading file {file_path}: {e}")
        sys.exit(1)
    
    return entries


def sanitize_filename(text: str) -> str:
    """Sanitize text for use in filename."""
    # Replace problematic characters with underscores
    sanitized = re.sub(r'[<>:"/\\|?*\s]+', '_', text)
    # Remove consecutive underscores
    sanitized = re.sub(r'_+', '_', sanitized)
    # Remove leading/trailing underscores
    sanitized = sanitized.strip('_')
    # Limit length
    return sanitized[:100]


def extract_product_keys_from_data(biomass_data: Dict[str, Any]) -> List[str]:
    """Extract product keys from biomass data by analyzing nested dictionaries."""
    product_keys = []
    
    # Look for dictionaries that contain product-specific data
    product_sections = ['industrial_app', 'contaminants', 'technical_scalability', 
                       'technical_scalability_challenges', 'req_equipment', 'req_supplies', 
                       'req_skills', 'logistical_feasibility', 'logistical_challenges',
                       'economic_scalability', 'economic_challenges', 'structure_cost_analysis',
                       'market_summary_analysis', 'min_scale_prod', 'max_scale_prod']
    
    for section in product_sections:
        if section in biomass_data:
            section_data = biomass_data[section]
            # Handle various data types
            if isinstance(section_data, dict):
                keys = list(section_data.keys())
                if keys and len(keys) > len(product_keys):
                    product_keys = keys
            elif isinstance(section_data, str):
                continue  # Skip string values
    
    return product_keys


def detect_data_format(file_path: str, entries: List[Dict[str, Any]]) -> str:
    """Detect whether this is OpenAI, Perplexity, or Claude format based on filename and content."""
    
    # First, try to detect from filename
    filename = os.path.basename(file_path).lower()
    if 'openai' in filename or 'gpt' in filename:
        detected_source = "OpenAI"
    elif 'perplexity' in filename:
        detected_source = "Perplexity"  
    elif 'claude' in filename or 'anthropic' in filename:
        detected_source = "Claude"
    else:
        # Fallback to content analysis
        openai_indicators = 0
        perplexity_indicators = 0
        claude_indicators = 0
        
        for entry in entries[:5]:  # Check first few entries
            response = entry.get('response', {})
            
            for biomass_name, biomass_data in response.items():
                if biomass_name == 'Biomass':
                    continue
                    
                if not isinstance(biomass_data, dict):
                    continue
                    
                # Check for format-specific patterns
                for section_name, section_data in biomass_data.items():
                    if isinstance(section_data, dict):
                        keys = list(section_data.keys())
                        # OpenAI has keys like "spray_dried_vitamin_c_powder"
                        if any('_' in key and len(key) > 10 for key in keys):
                            openai_indicators += 1
                        # Perplexity has keys like "high_ascorbic_acid_fruit_pulp"
                        if any(key.replace('_', ' ').replace('-', ' ') in ['high ascorbic acid fruit pulp', 
                                                                           'anthocyanin rich extracts',
                                                                           'phenolic and flavonoid compounds'] 
                               for key in keys):
                            perplexity_indicators += 1
                        # Claude patterns (you can add specific Claude indicators here)
                        # For now, default to OpenAI if no clear Perplexity patterns
        
        if perplexity_indicators > openai_indicators:
            detected_source = "Perplexity"
        elif openai_indicators > 0:
            detected_source = "OpenAI"
        else:
            detected_source = "Claude"  # Default fallback
    
    print(f"Detected source: {detected_source} (from filename: {filename})")
    return detected_source


def extract_biomass_from_context_with_llm(context: str, llm_factory=None) -> str:
    """Extract actual biomass name from context using LLM for dynamic recognition."""
    if not context:
        return None

    # Fallback to basic pattern matching if no LLM available
    if llm_factory is None:
        return extract_biomass_from_context_basic(context)

    try:
        # Create a more reliable LLM instance for biomass identification
        # OpenAI O3 can be unstable, so we use GPT-4 as a fallback
        try:
            llm = llm_factory.create_llm('openai', 'gpt-4o-2024-08-06')
        except:
            # Fallback to Perplexity if OpenAI is unavailable
            llm = llm_factory.create_llm('perplexity', 'sonar')

        prompt = f"""Analyze this context string and identify the biomass species name:

Context: "{context}"

If this context refers to a specific biomass species, return ONLY the scientific name (genus species format).
If no specific biomass species can be identified, return "NONE".
Do not provide explanations, just the scientific name or "NONE".

Examples:
- "TransformationProcess_Oryza_sativa_ethanol" → Oryza sativa
- "BasicInformation_sugarcane_processing" → Saccharum officinarum
- "general_biomass_analysis" → NONE

Response:"""

        response = llm.get_response(prompt, max_tokens=50, temperature=0.1)

        # Clean and validate the response
        if response and isinstance(response, str):
            cleaned_response = response.strip().replace('"', '').replace("'", '')

            # Check if it's a valid scientific name format (Genus species)
            if cleaned_response != "NONE" and ' ' in cleaned_response:
                parts = cleaned_response.split()
                if len(parts) >= 2 and parts[0][0].isupper() and parts[1][0].islower():
                    return f"{parts[0]} {parts[1]}"

    except Exception as e:
        print(f"Warning: LLM biomass extraction failed: {e}. Using fallback.")

    # Fallback to basic pattern matching
    return extract_biomass_from_context_basic(context)


def extract_biomass_from_context_basic(context: str) -> str:
    """Basic fallback pattern matching for biomass extraction."""
    if not context:
        return None

    context_lower = context.lower()

    # Minimal fallback patterns for most common cases
    basic_patterns = {
        'Oryza sativa': ['oryza', 'sativa', 'rice'],
        'Saccharum officinarum': ['saccharum', 'officinarum', 'sugarcane'],
        'Myrciaria dubia': ['myrciaria', 'dubia', 'camu']
    }

    for species, patterns in basic_patterns.items():
        for pattern in patterns:
            if pattern in context_lower:
                return species

    return None


def extract_biomass_from_context(context: str) -> str:
    """Wrapper function for backward compatibility."""
    return extract_biomass_from_context_basic(context)


def is_process_or_technology_name(name: str) -> bool:
    """Check if a name appears to be a process/technology rather than a biomass species."""
    name_lower = name.lower()
    
    process_indicators = [
        'production', 'generation', 'processing', 'synthesis', 'conversion',
        'bio-oil', 'biochar', 'syngas', 'pyrolysis', 'gasification', 
        'fermentation', 'hydrolysis', 'extraction', 'catalytic',
        'functionalized', 'materials', 'residues', 'treatment'
    ]
    
    # Check if name contains process indicators
    for indicator in process_indicators:
        if indicator in name_lower:
            return True
    
    # Check if name has typical process naming patterns
    if any(char in name for char in ['-', '(', ')', 'and', 'or', '&']):
        return True
    
    return False


def normalize_biomass_name_with_llm(biomass_name: str, context: str, llm_factory=None) -> str:
    """Normalize biomass names using LLM for dynamic pattern recognition."""

    # First, try to extract biomass name from context if the biomass_name looks like a process
    if is_process_or_technology_name(biomass_name):
        context_biomass = extract_biomass_from_context_with_llm(context, llm_factory)
        if context_biomass:
            return context_biomass

    # If we have an LLM, use it for intelligent normalization
    if llm_factory:
        try:
            # Create a more reliable LLM instance for biomass normalization
            try:
                llm = llm_factory.create_llm('openai', 'gpt-4o-2024-08-06')
            except:
                # Fallback to Perplexity if OpenAI is unavailable
                llm = llm_factory.create_llm('perplexity', 'sonar')

            prompt = f"""Normalize this biomass identifier to a standard scientific name:

Biomass identifier: "{biomass_name}"
Context: "{context}"

Analyze the identifier and context to determine the actual biomass species.
Return ONLY the scientific name in "Genus species" format.
If you cannot determine a specific species, return the identifier unchanged.

Examples:
- "bioethanol_from_oryza_sativa" → Oryza sativa
- "sugarcane_ethanol" → Saccharum officinarum
- "camu_camu_products" → Myrciaria dubia
- "rice_bioethanol" → Oryza sativa
- "unknown_biomass" → unknown_biomass

Response:"""

            response = llm.get_response(prompt, max_tokens=50, temperature=0.1)

            if response and isinstance(response, str):
                cleaned_response = response.strip().replace('"', '').replace("'", '')

                # Validate scientific name format
                if ' ' in cleaned_response:
                    parts = cleaned_response.split()
                    if len(parts) >= 2 and parts[0][0].isupper() and parts[1][0].islower():
                        return f"{parts[0]} {parts[1]}"

        except Exception as e:
            print(f"Warning: LLM normalization failed: {e}. Using fallback.")

    # Fallback to basic normalization
    return normalize_biomass_name_basic(biomass_name, context)


def normalize_biomass_name_basic(biomass_name: str, context: str) -> str:
    """Basic fallback normalization for biomass names."""

    # Handle common variations in biomass names
    normalized = biomass_name.lower().strip()

    # Extract original biomass name from context if the key indicates derivation
    derivation_indicators = ['from_', 'produced_by', 'derived_from', 'based_on']
    if any(indicator in normalized for indicator in derivation_indicators):
        context_biomass = extract_biomass_from_context_basic(context)
        if context_biomass:
            return context_biomass

    # Handle only the most essential variations
    essential_variations = {
        'rice': 'Oryza sativa',
        'sugarcane': 'Saccharum officinarum',
        'camu': 'Myrciaria dubia'
    }

    # Check if any essential variation is contained in the name
    for key, species in essential_variations.items():
        if key in normalized:
            return species

    # If no normalization pattern matches, return original
    return biomass_name


def normalize_biomass_name(biomass_name: str, context: str) -> str:
    """Wrapper function for backward compatibility."""
    return normalize_biomass_name_basic(biomass_name, context)


def extract_biomass_info_enhanced(entries: List[Dict[str, Any]], format_type: str, llm_factory=None) -> Dict[str, Dict[str, Any]]:
    """Enhanced extraction that handles both OpenAI and Perplexity formats with biomass name normalization."""
    biomass_info = {}
    
    for entry in entries:
        context = entry.get('context', '')
        response = entry.get('response', {})
        
        # Handle different response structures
        for biomass_name, biomass_data in response.items():
            # Skip error entries
            if not isinstance(biomass_data, dict):
                continue
                
            # Handle metadata sections that should be merged into product files
            if biomass_name.lower() in ['biomass', 'references section', 'references_section']:
                # These are metadata sections - we'll handle them separately in product creation
                continue
                
            # Handle cases where products are top-level keys (Perplexity format issue)
            if biomass_name in ['High-ascorbic acid (Vitamin C) fruit pulp', 
                               'Anthocyanin-rich extracts', 
                               'Phenolic and flavonoid compounds',
                               'Dehydrated fruit powders (freeze-drying/spray-drying)',
                               'Processed nectars with modified bioactive profiles']:
                # These are product entries, skip for now - we'll handle them separately
                continue
            
            # Normalize biomass name to handle variations
            if llm_factory:
                normalized_biomass_name = normalize_biomass_name_with_llm(biomass_name, context, llm_factory)
            else:
                normalized_biomass_name = normalize_biomass_name(biomass_name, context)
            
            if normalized_biomass_name not in biomass_info:
                biomass_info[normalized_biomass_name] = {
                    'basic_info': None,
                    'products': [],
                    'product_keys': [],
                    'all_entries': [],
                    'format_type': format_type,
                    'original_names': set()  # Track all original variations
                }
            
            # Track original names for debugging
            biomass_info[normalized_biomass_name]['original_names'].add(biomass_name)
            
            # Store basic information
            if 'BasicInformation' in context and 'Biomass' in biomass_data:
                biomass_info[normalized_biomass_name]['basic_info'] = biomass_data['Biomass'][0]
            
            # Extract products from transformation process
            if 'resulting_products' in biomass_data:
                products = biomass_data['resulting_products']
                if isinstance(products, list):
                    # Update products list if we found more products
                    if len(products) > len(biomass_info[normalized_biomass_name]['products']):
                        biomass_info[normalized_biomass_name]['products'] = products
            
            # Extract product keys from data structure
            product_keys = extract_product_keys_from_data(biomass_data)
            if product_keys and len(product_keys) > len(biomass_info[normalized_biomass_name]['product_keys']):
                biomass_info[normalized_biomass_name]['product_keys'] = product_keys
            
            # Store the entry for this biomass (update the response key to use normalized name)
            normalized_entry = entry.copy()
            if biomass_name != normalized_biomass_name:
                # Update the response to use normalized name
                normalized_response = {}
                for key, value in response.items():
                    if key == biomass_name:
                        normalized_response[normalized_biomass_name] = value
                    else:
                        normalized_response[key] = value
                normalized_entry['response'] = normalized_response
            
            biomass_info[normalized_biomass_name]['all_entries'].append(normalized_entry)
    
    return biomass_info


def extract_metadata_sections(entries: List[Dict[str, Any]]) -> Dict[str, List[Dict[str, Any]]]:
    """Extract metadata sections that should be merged into product files."""
    metadata_sections = {
        'biomass': [],
        'references': []
    }
    
    for entry in entries:
        response = entry.get('response', {})
        
        for key, data in response.items():
            key_lower = key.lower()
            if key_lower == 'biomass':
                metadata_sections['biomass'].append(entry)
            elif key_lower in ['references section', 'references_section']:
                metadata_sections['references'].append(entry)
    
    return metadata_sections


def create_comprehensive_product_entry(biomass_name: str, biomass_info: Dict[str, Any], 
                                      product_name: str, product_key: str, 
                                      metadata_sections: Dict[str, List[Dict[str, Any]]]) -> List[Dict[str, Any]]:
    """Create a comprehensive entry for a specific product that includes ALL relevant sections."""
    all_entries = biomass_info['all_entries']
    format_type = biomass_info.get('format_type', 'unknown')
    
    product_entries = []
    
    # Create BasicInformation entry first (or use existing biomass metadata)
    if metadata_sections['biomass']:
        # Use the existing biomass metadata entry
        basic_entry = metadata_sections['biomass'][0].copy()
        # Update context to be product-specific
        sanitized_product = sanitize_filename(product_name)
        basic_entry['context'] = f"BasicInformation_Seccion1_Product_{sanitized_product}"
        product_entries.append(basic_entry)
    else:
        # Create BasicInformation entry
        basic_info_entry = create_basic_information_entry(biomass_name, biomass_info, product_name)
        if basic_info_entry:
            product_entries.append(basic_info_entry)
    
    # Process all entries and ensure each product gets relevant data from ALL sections
    for entry in all_entries:
        new_entry = entry.copy()
        response = new_entry['response'].copy()
        
        # Modify entries that contain the biomass data
        if biomass_name in response:
            biomass_data = response[biomass_name].copy()
            
            # Enhanced filtering that preserves ALL sections for the product
            filtered_data = filter_biomass_data_for_product_enhanced(
                biomass_data, product_key, product_name, format_type
            )
            
            # Update the response
            response[biomass_name] = filtered_data
            new_entry['response'] = response
            
            # Update context to reflect the specific product
            original_context = new_entry.get('context', '')
            sanitized_product = sanitize_filename(product_name)
            new_entry['context'] = f"{original_context}_Product_{sanitized_product}"
        
        product_entries.append(new_entry)
    
    # Add references metadata sections if they exist
    for ref_entry in metadata_sections['references']:
        ref_entry_copy = ref_entry.copy()
        sanitized_product = sanitize_filename(product_name)
        ref_entry_copy['context'] = f"{ref_entry_copy.get('context', 'References')}_Product_{sanitized_product}"
        product_entries.append(ref_entry_copy)
    
    return product_entries


def filter_biomass_data_for_product_enhanced(biomass_data: Dict[str, Any], product_key: str, 
                                           product_name: str, format_type: str) -> Dict[str, Any]:
    """Enhanced filtering that preserves ALL sections while focusing on the specific product."""
    filtered_data = {}
    
    # Always copy non-product-specific sections (global sections)
    global_sections = [
        'description_trans_process', 'evidence_references', 'references_section', 
        'references section', 'access_inte_prop', 'patents', 'licenced3rd', 
        'annual_availability', 'climate_biome', 'contribution_preservation', 
        'contribution_economy', 'sdg_contribution', 'circular_gap', 
        'greenhouse_gases_eff', 'value_unit', 'economic_val_est', 
        'transformation_process', 'best_company', 'potential_donors', 
        'biomass_processing_insights', 'Biomass', 'indigenous_comm',
        'biological_resources', 'regulations', 'certifications', 
        'quality_risks', 'waste_management'
    ]
    
    for section_name, section_data in biomass_data.items():
        if section_name in global_sections:
            filtered_data[section_name] = section_data
            continue
            
        # Handle product-specific sections
        if isinstance(section_data, dict):
            # Check if this section has product-specific data
            if product_key in section_data:
                # This is the ideal case - we have data specifically for this product
                if format_type == 'openai':
                    # OpenAI format: keep only the specific product data
                    filtered_data[section_name] = {product_key: section_data[product_key]}
                else:
                    # Perplexity format: might need different handling
                    filtered_data[section_name] = {product_key: section_data[product_key]}
            else:
                # Try to find matching data by product name similarity
                matched_key, confidence = find_matching_product_key(section_data.keys(), product_name, product_key)
                if matched_key and confidence >= 0.3:
                    filtered_data[section_name] = {matched_key: section_data[matched_key]}
                    if confidence < 0.5:
                        filtered_data[section_name]['_matching_confidence'] = confidence
                        print(f"    Warning: Low confidence match ({confidence:.2f}) for product '{product_name}' in section '{section_name}'")
                else:
                    # No reliable match - create empty section to avoid data contamination
                    filtered_data[section_name] = {
                        '_no_specific_data_found': True,
                        '_searched_for_key': product_key,
                        '_available_keys': list(section_data.keys()),
                        '_note': f'No reliable match found for product {product_name}'
                    }
                    print(f"    Warning: No reliable match found for product '{product_name}' in section '{section_name}'")
        else:
            # For non-dict sections, include as-is
            filtered_data[section_name] = section_data
    
    # Always update resulting_products to contain only this product
    filtered_data['resulting_products'] = [product_name]
    
    # Add focused product information to any Biomass sections
    if 'Biomass' in filtered_data and isinstance(filtered_data['Biomass'], list):
        for biomass_item in filtered_data['Biomass']:
            if isinstance(biomass_item, dict):
                biomass_item['focused_product'] = product_name
    
    return filtered_data


def find_matching_product_key(keys: List[str], product_name: str, product_key: str) -> Tuple[Optional[str], float]:
    """Find a matching product key based on name similarity with confidence score."""
    product_words = set(re.findall(r'\w+', product_name.lower()))
    product_key_words = set(re.findall(r'\w+', product_key.lower()))

    best_match = None
    best_score = 0.0

    for key in keys:
        key_words = set(re.findall(r'\w+', key.lower()))

        # Calculate multiple similarity metrics
        name_overlap = len(key_words & product_words)
        key_overlap = len(key_words & product_key_words)

        # Jaccard similarity for product name
        name_jaccard = name_overlap / len(key_words | product_words) if (key_words | product_words) else 0

        # Jaccard similarity for product key
        key_jaccard = key_overlap / len(key_words | product_key_words) if (key_words | product_key_words) else 0

        # Combined score with weighting
        combined_score = (name_jaccard * 0.7) + (key_jaccard * 0.3)

        # Boost score for exact substring matches
        if any(word in key.lower() for word in product_words if len(word) > 3):
            combined_score += 0.2

        if combined_score > best_score:
            best_score = combined_score
            best_match = key

    # Return match only if confidence is above threshold
    return (best_match, best_score) if best_score >= 0.3 else (None, 0.0)


def create_product_specific_entries_enhanced(biomass_name: str, biomass_info: Dict[str, Any], 
                                           metadata_sections: Dict[str, List[Dict[str, Any]]]) -> Dict[str, List[Dict[str, Any]]]:
    """Enhanced version that creates comprehensive product-specific entries."""
    products = biomass_info['products']
    product_keys = biomass_info['product_keys']
    
    if not products:
        print(f"Warning: No products found for {biomass_name}")
        return {sanitize_filename(biomass_name): biomass_info['all_entries']}
    
    # Create product mapping
    product_mapping = {}
    for i, product in enumerate(products):
        if i < len(product_keys):
            product_mapping[product] = product_keys[i]
        else:
            # Generate key from product name
            key = re.sub(r'[^a-zA-Z0-9_]', '_', product.lower()).strip('_')
            key = re.sub(r'_+', '_', key)
            product_mapping[product] = key
    
    print(f"  Product mapping: {product_mapping}")
    
    product_entries = {}
    
    for product_name, product_key in product_mapping.items():
        sanitized_product = sanitize_filename(product_name)
        
        # Create comprehensive entries for this product
        comprehensive_entries = create_comprehensive_product_entry(
            biomass_name, biomass_info, product_name, product_key, metadata_sections
        )
        
        product_entries[sanitized_product] = comprehensive_entries
    
    return product_entries


def create_basic_information_entry(biomass_name: str, biomass_info: Dict[str, Any], product_name: str) -> Dict[str, Any]:
    """Create a BasicInformation_Seccion1 entry for a specific product."""
    # Get basic info from biomass_info or create a default one
    basic_info = biomass_info.get('basic_info') or {}
    
    # Create the BasicInformation_Seccion1 entry structure
    basic_entry = {
        'timestamp': datetime.now().isoformat(),
        'context': 'BasicInformation_Seccion1',
        'response': {
            'Biomass': [
                {
                    'species': biomass_name,
                    'organic_material': basic_info.get('organic_material', biomass_name.lower()) if basic_info else biomass_name.lower(),
                    'common_names': basic_info.get('common_names', [biomass_name]) if basic_info else [biomass_name],
                    'producing_species': basic_info.get('producing_species', biomass_name) if basic_info else biomass_name,
                    'focused_product': product_name,
                    'description': basic_info.get('description', f'Biomass species {biomass_name} used for producing {product_name}') if basic_info else f'Biomass species {biomass_name} used for producing {product_name}',
                    'current_uses': basic_info.get('current_uses', biomass_info.get('products', [product_name])) if basic_info else biomass_info.get('products', [product_name]),
                    'location': basic_info.get('location', 'Various locations') if basic_info else 'Various locations',
                    'availability': basic_info.get('availability', 'Seasonal availability') if basic_info else 'Seasonal availability',
                    'biomass_class': basic_info.get('biomass_class', 'R') if basic_info else 'R',
                    'trl_level': basic_info.get('trl_level', 5) if basic_info else 5,
                    'negative_impact': basic_info.get('negative_impact', 'Minimal environmental impact') if basic_info else 'Minimal environmental impact'
                }
            ]
        }
    }
    
    return basic_entry


def save_jsonl_file(entries: List[Dict[str, Any]], output_path: str) -> None:
    """Save entries to JSONL file."""
    try:
        os.makedirs(os.path.dirname(output_path), exist_ok=True)
        with open(output_path, 'w', encoding='utf-8') as f:
            for entry in entries:
                json.dump(entry, f, ensure_ascii=False, separators=(',', ':'))
                f.write('\n')
        print(f"Created: {output_path}")
    except Exception as e:
        print(f"Error saving {output_path}: {e}")


def check_missing_sections(file_path: str, valid_entries: List[Dict[str, Any]]) -> Dict[str, List[str]]:
    """Check for missing sections due to error entries by analyzing the raw file."""
    expected_sections = [
        "BasicInformation_Seccion1",
        "TransformationProcess_Seccion1",
        "TransformationProcess_Seccion2", 
        "TransformationProcess_Seccion3",
        "Scalability_Seccion1",
        "Scalability_Seccion2",
        "Scalability_Seccion3", 
        "Scalability_Seccion4",
        "Scalability_Seccion5",
        "SustainableDevelopment_Seccion1",
        "SustainableDevelopment_Seccion2",
        "MarketPotential_Seccion1",
        "MarketPotential_Seccion2", 
        "MarketPotential_Seccion3",
        "OtherConsiderations_Seccion1",
        "OtherConsiderations_Seccion2"
    ]
    
    # Check raw file for all contexts (including error entries)
    all_contexts = set()
    error_contexts = []
    error_details = {}  # Store full error details for reporting
    
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            for line_num, line in enumerate(f, 1):
                line = line.strip()
                if not line:
                    continue
                try:
                    entry = json.loads(line)
                    context = entry.get('context', '')
                    
                    # Check if this is an error entry
                    is_error = False
                    error_info = None
                    
                    if entry.get('error', False):
                        is_error = True
                        error_info = {
                            'line_number': line_num,
                            'context': context,
                            'error_location': 'top_level',
                            'error_type': entry.get('error_type', 'Unknown'),
                            'error_message': entry.get('error_message', 'No error message provided'),
                            'timestamp': entry.get('timestamp', 'Unknown'),
                            'raw_entry': entry
                        }
                    else:
                        response = entry.get('response', {})
                        if isinstance(response, dict) and response.get('error', False):
                            is_error = True
                            error_info = {
                                'line_number': line_num,
                                'context': context,
                                'error_location': 'response_level',
                                'error_type': response.get('error_type', 'Unknown'),
                                'error_message': response.get('error_message', 'No error message provided'),
                                'timestamp': entry.get('timestamp', 'Unknown'),
                                'raw_entry': entry
                            }
                    
                    if is_error:
                        error_contexts.append(context)
                        error_details[context] = error_info
                    
                    # Extract base section name from context
                    for section in expected_sections:
                        if context.startswith(section):
                            all_contexts.add(section)
                            break
                            
                except json.JSONDecodeError:
                    continue
    except Exception as e:
        print(f"Warning: Could not analyze raw file for missing sections: {e}")
        return {
            'missing_sections': [],
            'error_contexts': [],
            'present_sections': []
        }
    
    # Check what sections are present in valid entries
    valid_contexts = set()
    for entry in valid_entries:
        context = entry.get('context', '')
        for section in expected_sections:
            if context.startswith(section):
                valid_contexts.add(section)
                break
    
    missing_sections = [section for section in expected_sections if section not in valid_contexts]
    
    return {
        'missing_sections': missing_sections,
        'error_contexts': error_contexts,
        'error_details': error_details,
        'present_sections': sorted(list(valid_contexts)),
        'all_contexts_in_file': sorted(list(all_contexts))
    }


def split_biomass_file_enhanced(input_file: str, output_dir: str = None) -> None:
    """Enhanced main function to split biomass JSONL file by products."""
    print(f"Processing: {input_file}")
    
    # Load entries
    entries = load_jsonl_file(input_file)
    print(f"Loaded {len(entries)} entries")
    
    # Check for missing sections
    section_analysis = check_missing_sections(input_file, entries)
    if section_analysis['missing_sections']:
        print(f"⚠️  WARNING: Missing sections detected:")
        for section in section_analysis['missing_sections']:
            print(f"   - {section}")
        if section_analysis['error_contexts']:
            print(f"📋 Error entries found:")
            for error_context in section_analysis['error_contexts']:
                print(f"   - {error_context}")
    
    # Detect format
    format_type = detect_data_format(input_file, entries)
    
    # Try to import LLM factory for dynamic pattern recognition
    llm_factory = None
    try:
        from llm_factory import LLMFactory
        llm_factory = LLMFactory
        print("✅ LLM factory available - using intelligent biomass pattern recognition")
    except ImportError:
        print("⚠️  LLM factory not available - using basic pattern matching")

    # Extract biomass information with enhanced handling
    biomass_info = extract_biomass_info_enhanced(entries, format_type, llm_factory)
    print(f"Found {len(biomass_info)} biomass species")
    
    # Extract metadata sections that should be merged into product files
    metadata_sections = extract_metadata_sections(entries)
    if metadata_sections['biomass'] or metadata_sections['references']:
        print(f"📋 Found metadata sections to merge:")
        if metadata_sections['biomass']:
            print(f"  - {len(metadata_sections['biomass'])} Biomass metadata entries")
        if metadata_sections['references']:
            print(f"  - {len(metadata_sections['references'])} References metadata entries")
    
    # Set output directory
    if output_dir is None:
        input_path = Path(input_file)
        output_dir = input_path.parent / f"split_{input_path.stem}_fixed"
    
    os.makedirs(output_dir, exist_ok=True)
    
    # Process each biomass
    total_files_created = 0
    
    for biomass_name, info in biomass_info.items():
        print(f"\nProcessing: {biomass_name}")
        print(f"  Products found: {len(info['products'])}")
        print(f"  Product keys found: {info['product_keys']}")
        print(f"  Format type: {info.get('format_type', 'unknown')}")
        print(f"  Sections per product: {len(info['all_entries'])}")
        if len(info.get('original_names', set())) > 1:
            print(f"  ⚠️  Merged from variants: {sorted(info['original_names'])}")
        
        if not info['products']:
            # Save as single file if no products found
            sanitized_biomass = sanitize_filename(biomass_name)
            output_file = os.path.join(output_dir, f"{format_type}_{sanitized_biomass}_complete.jsonl")
            save_jsonl_file(info['all_entries'], output_file)
            total_files_created += 1
            continue
        
        # Create comprehensive product-specific entries
        product_entries = create_product_specific_entries_enhanced(biomass_name, info, metadata_sections)
        
        # Save each product as separate file
        sanitized_biomass = sanitize_filename(biomass_name)
        for product_name, entries in product_entries.items():
            output_file = os.path.join(output_dir, f"{format_type}_{sanitized_biomass}_{product_name}.jsonl")
            save_jsonl_file(entries, output_file)
            total_files_created += 1
    
    print(f"\n✅ Split complete!")
    print(f"Created {total_files_created} files in: {output_dir}")
    
    # Create or append to summary file
    summary_file = os.path.join(output_dir, "split_summary_enhanced.txt")
    
    # Check if file exists to determine if we're appending
    is_new_file = not os.path.exists(summary_file)
    
    with open(summary_file, 'a', encoding='utf-8') as f:
        # Add header for new file or separator for existing file
        if is_new_file:
            f.write(f"Enhanced Split Summary Log\n")
            f.write(f"========================\n")
            f.write(f"This file tracks all processing runs.\n\n")
        else:
            f.write(f"\n{'='*80}\n")
            f.write(f"NEW RUN\n")
            f.write(f"{'='*80}\n\n")
        
        f.write(f"Run Summary\n")
        f.write(f"-----------\n")
        f.write(f"Source file: {input_file}\n")
        f.write(f"Split date: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}\n")
        f.write(f"Total entries processed: {len(entries)}\n")
        f.write(f"Biomass species found: {len(biomass_info)}\n")
        f.write(f"Output files created: {total_files_created}\n")
        f.write(f"Detected source: {format_type}\n")
        f.write(f"Output directory: {output_dir}\n\n")
        
        # Add section analysis
        f.write("Section Analysis:\n")
        f.write("-" * 30 + "\n")
        f.write(f"Present sections: {len(section_analysis['present_sections'])}\n")
        for section in section_analysis['present_sections']:
            f.write(f"  ✅ {section}\n")
        
        if section_analysis['missing_sections']:
            f.write(f"\nMissing sections: {len(section_analysis['missing_sections'])}\n")
            for section in section_analysis['missing_sections']:
                f.write(f"  ❌ {section}\n")
        
        if section_analysis['error_contexts']:
            f.write(f"\nError entries: {len(section_analysis['error_contexts'])}\n")
            for error_context in section_analysis['error_contexts']:
                f.write(f"  🚫 {error_context}\n")
            
            # Add detailed error information
            f.write(f"\nDetailed Error Information:\n")
            f.write("=" * 50 + "\n")
            for error_context, error_info in section_analysis['error_details'].items():
                f.write(f"\nError Context: {error_context}\n")
                f.write(f"Line Number: {error_info['line_number']}\n")
                f.write(f"Timestamp: {error_info['timestamp']}\n")
                f.write(f"Error Location: {error_info['error_location']}\n")
                f.write(f"Error Type: {error_info['error_type']}\n")
                f.write(f"Error Message: {error_info['error_message']}\n")
                f.write(f"\nRaw Entry (JSON):\n")
                f.write("-" * 30 + "\n")
                try:
                    formatted_json = json.dumps(error_info['raw_entry'], indent=2, ensure_ascii=False)
                    f.write(formatted_json)
                except Exception as e:
                    f.write(f"Could not format raw entry: {e}")
                f.write(f"\n{'-' * 30}\n")
        
        f.write("\nBiomass and Products:\n")
        f.write("-" * 50 + "\n")
        for biomass_name, info in biomass_info.items():
            f.write(f"\n{biomass_name}:\n")
            f.write(f"  Format: {info.get('format_type', 'unknown')}\n")
            if info['products']:
                for i, product in enumerate(info['products'], 1):
                    key = info['product_keys'][i-1] if i-1 < len(info['product_keys']) else 'N/A'
                    f.write(f"  {i}. {product} (key: {key})\n")
            else:
                f.write("  No products found\n")
            f.write(f"  Product keys in data: {info['product_keys']}\n")
            f.write(f"  Total sections per product: {len(info['all_entries'])}\n")
    
    print(f"Summary saved to: {summary_file}")


def find_jsonl_files(input_path: str) -> List[str]:
    """Find all JSONL files in a directory or return single file if input is a file."""
    if os.path.isfile(input_path):
        return [input_path]
    elif os.path.isdir(input_path):
        # Find all .jsonl files in the directory
        pattern = os.path.join(input_path, "*.jsonl")
        jsonl_files = glob.glob(pattern)
        if not jsonl_files:
            print(f"Warning: No JSONL files found in directory: {input_path}")
        return sorted(jsonl_files)
    else:
        print(f"Error: Path does not exist: {input_path}")
        sys.exit(1)


def process_batch_files(input_files: List[str], output_base_dir: str) -> Dict[str, Any]:
    """Process multiple JSONL files in batch mode."""
    print(f"🚀 Starting batch processing of {len(input_files)} files")
    print(f"📁 Output base directory: {output_base_dir}")
    print("="*80)

    batch_start_time = datetime.now()
    batch_results = {
        'processed_files': [],
        'failed_files': [],
        'total_files_created': 0,
        'total_entries_processed': 0,
        'total_biomass_species': 0,
        'start_time': batch_start_time.isoformat(),
        'input_files': input_files,
        'output_base_dir': output_base_dir
    }

    # Create base output directory
    os.makedirs(output_base_dir, exist_ok=True)

    for i, input_file in enumerate(input_files, 1):
        file_start_time = datetime.now()
        print(f"\n📄 Processing file {i}/{len(input_files)}: {os.path.basename(input_file)}")
        print("-" * 60)

        try:
            # Create subdirectory for this file's outputs
            input_basename = Path(input_file).stem
            file_output_dir = os.path.join(output_base_dir, f"split_{input_basename}")

            # Count entries before processing
            entries = load_jsonl_file(input_file)
            entries_count = len(entries)

            # Process the file
            split_biomass_file_enhanced(input_file, file_output_dir)

            # Count created files
            created_files = len([f for f in os.listdir(file_output_dir) if f.endswith('.jsonl')])

            # Count unique biomass species from the summary file
            summary_file = os.path.join(file_output_dir, "split_summary_enhanced.txt")
            biomass_count = 0
            if os.path.exists(summary_file):
                # Parse the summary to count biomass species
                with open(summary_file, 'r', encoding='utf-8') as f:
                    content = f.read()
                    # Look for the "Biomass species found:" line
                    for line in content.split('\n'):
                        if 'Biomass species found:' in line:
                            try:
                                biomass_count = int(line.split(':')[1].strip())
                                break
                            except (IndexError, ValueError):
                                pass

            file_duration = datetime.now() - file_start_time

            file_result = {
                'input_file': input_file,
                'output_dir': file_output_dir,
                'entries_processed': entries_count,
                'files_created': created_files,
                'biomass_species': biomass_count,
                'duration': str(file_duration),
                'status': 'success'
            }

            batch_results['processed_files'].append(file_result)
            batch_results['total_files_created'] += created_files
            batch_results['total_entries_processed'] += entries_count
            batch_results['total_biomass_species'] += biomass_count

            print(f"✅ File completed: {created_files} files created, {biomass_count} biomass species")

        except Exception as e:
            file_duration = datetime.now() - file_start_time
            error_result = {
                'input_file': input_file,
                'error': str(e),
                'duration': str(file_duration),
                'status': 'failed'
            }

            batch_results['failed_files'].append(error_result)
            print(f"❌ File failed: {e}")

            # Continue with next file instead of stopping
            continue

    # Calculate batch totals and summary
    batch_end_time = datetime.now()
    batch_duration = batch_end_time - batch_start_time

    batch_results['end_time'] = batch_end_time.isoformat()
    batch_results['total_duration'] = str(batch_duration)

    # Create batch summary
    create_batch_summary(batch_results)

    # Print final results
    print("\n" + "="*80)
    print("🎉 BATCH PROCESSING COMPLETE")
    print("="*80)
    print(f"📊 Total files processed: {len(batch_results['processed_files'])}")
    print(f"❌ Failed files: {len(batch_results['failed_files'])}")
    print(f"📄 Total output files created: {batch_results['total_files_created']}")
    print(f"🧬 Total biomass species processed: {batch_results['total_biomass_species']}")
    print(f"📝 Total entries processed: {batch_results['total_entries_processed']}")
    print(f"⏱️  Total duration: {batch_duration}")
    print(f"📁 Results saved in: {output_base_dir}")

    if batch_results['failed_files']:
        print(f"\n⚠️  Failed files:")
        for failed in batch_results['failed_files']:
            print(f"   - {os.path.basename(failed['input_file'])}: {failed['error']}")

    return batch_results


def create_batch_summary(batch_results: Dict[str, Any]) -> None:
    """Create a comprehensive batch processing summary file."""
    summary_file = os.path.join(batch_results['output_base_dir'], "batch_processing_summary.json")
    detailed_summary_file = os.path.join(batch_results['output_base_dir'], "batch_processing_summary.txt")

    # Save JSON summary
    with open(summary_file, 'w', encoding='utf-8') as f:
        json.dump(batch_results, f, indent=2, ensure_ascii=False)

    # Save detailed text summary
    with open(detailed_summary_file, 'w', encoding='utf-8') as f:
        f.write("TransformarBioAI - Batch Processing Summary\n")
        f.write("==========================================\n\n")

        f.write(f"Processing Details:\n")
        f.write(f"  Start time: {batch_results['start_time']}\n")
        f.write(f"  End time: {batch_results['end_time']}\n")
        f.write(f"  Total duration: {batch_results['total_duration']}\n")
        f.write(f"  Input files: {len(batch_results['input_files'])}\n")
        f.write(f"  Output base directory: {batch_results['output_base_dir']}\n\n")

        f.write(f"Results Summary:\n")
        f.write(f"  Successfully processed: {len(batch_results['processed_files'])}\n")
        f.write(f"  Failed to process: {len(batch_results['failed_files'])}\n")
        f.write(f"  Total output files created: {batch_results['total_files_created']}\n")
        f.write(f"  Total biomass species: {batch_results['total_biomass_species']}\n")
        f.write(f"  Total entries processed: {batch_results['total_entries_processed']}\n\n")

        if batch_results['processed_files']:
            f.write("Successfully Processed Files:\n")
            f.write("-" * 50 + "\n")
            for result in batch_results['processed_files']:
                f.write(f"  File: {os.path.basename(result['input_file'])}\n")
                f.write(f"    Output directory: {result['output_dir']}\n")
                f.write(f"    Entries processed: {result['entries_processed']}\n")
                f.write(f"    Files created: {result['files_created']}\n")
                f.write(f"    Biomass species: {result['biomass_species']}\n")
                f.write(f"    Duration: {result['duration']}\n\n")

        if batch_results['failed_files']:
            f.write("Failed Files:\n")
            f.write("-" * 50 + "\n")
            for result in batch_results['failed_files']:
                f.write(f"  File: {os.path.basename(result['input_file'])}\n")
                f.write(f"    Error: {result['error']}\n")
                f.write(f"    Duration: {result['duration']}\n\n")

        f.write("Input Files List:\n")
        f.write("-" * 50 + "\n")
        for i, input_file in enumerate(batch_results['input_files'], 1):
            f.write(f"  {i}. {input_file}\n")

    print(f"📊 Batch summary saved to: {summary_file}")
    print(f"📝 Detailed summary saved to: {detailed_summary_file}")


def main():
    """Main entry point with enhanced batch processing capability."""
    parser = argparse.ArgumentParser(
        description="Split JSONL biomass analysis files by product with LLM-powered pattern recognition",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog="""
Examples:
  # Single file processing
  python split_biomass_by_product.py single_file.jsonl output_dir/

  # Batch process entire directory
  python split_biomass_by_product.py database_output_flat/ database_split_output/

  # Process specific files with batch mode
  python split_biomass_by_product.py --batch file1.jsonl file2.jsonl --output batch_results/
        """
    )

    parser.add_argument('input',
                       help='Input JSONL file or directory containing JSONL files')

    parser.add_argument('output',
                       nargs='?',
                       help='Output directory (required for batch processing)')

    parser.add_argument('--batch',
                       nargs='+',
                       metavar='FILE',
                       help='Process multiple specific files in batch mode')

    # Legacy support for old command line interface
    if len(sys.argv) >= 2 and not sys.argv[1].startswith('-'):
        # Check if this is a directory (batch processing) or single file
        input_path = sys.argv[1]
        output_path = sys.argv[2] if len(sys.argv) > 2 else None

        if os.path.isdir(input_path):
            # Batch processing mode - process entire directory
            if not output_path:
                print("Error: Output directory is required for batch processing")
                print(f"Usage: python split_biomass_by_product.py {input_path} <output_directory>")
                sys.exit(1)

            print(f"🚀 BATCH PROCESSING MODE")
            print(f"📁 Input directory: {input_path}")
            print(f"📁 Output directory: {output_path}")

            # Find all JSONL files in the directory
            input_files = find_jsonl_files(input_path)

            if not input_files:
                print("No JSONL files found in the input directory")
                sys.exit(1)

            # Process in batch
            batch_results = process_batch_files(input_files, output_path)

            # Exit with appropriate code
            if batch_results['failed_files']:
                print(f"\n⚠️  Some files failed to process. Check the batch summary for details.")
                sys.exit(1)
            else:
                print(f"\n🎉 All files processed successfully!")
                sys.exit(0)

        else:
            # Single file processing mode
            print(f"🔍 SINGLE FILE MODE")
            split_biomass_file_enhanced(input_path, output_path)
            sys.exit(0)

    # Parse arguments for new interface
    args = parser.parse_args()

    if args.batch:
        # Batch processing with specific files
        if not args.output:
            print("Error: --output is required when using --batch mode")
            sys.exit(1)

        print(f"🚀 BATCH PROCESSING MODE (specific files)")
        print(f"📄 Files to process: {len(args.batch)}")
        print(f"📁 Output directory: {args.output}")

        # Validate that all files exist
        missing_files = [f for f in args.batch if not os.path.isfile(f)]
        if missing_files:
            print(f"Error: The following files do not exist:")
            for f in missing_files:
                print(f"  - {f}")
            sys.exit(1)

        # Process in batch
        batch_results = process_batch_files(args.batch, args.output)

        # Exit with appropriate code
        if batch_results['failed_files']:
            sys.exit(1)
        else:
            sys.exit(0)

    else:
        # Single file or directory processing
        if os.path.isdir(args.input):
            # Directory processing
            if not args.output:
                print("Error: Output directory is required for batch processing")
                sys.exit(1)

            print(f"🚀 BATCH PROCESSING MODE (directory)")

            # Find all JSONL files
            input_files = find_jsonl_files(args.input)

            if not input_files:
                print("No JSONL files found in the input directory")
                sys.exit(1)

            # Process in batch
            batch_results = process_batch_files(input_files, args.output)

            # Exit with appropriate code
            if batch_results['failed_files']:
                sys.exit(1)
            else:
                sys.exit(0)

        else:
            # Single file processing
            print(f"🔍 SINGLE FILE MODE")
            split_biomass_file_enhanced(args.input, args.output)
            sys.exit(0)


if __name__ == "__main__":
    main()