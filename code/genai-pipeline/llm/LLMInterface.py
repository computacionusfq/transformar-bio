"""
LLM Interface Module for TransformarBioAI

This module defines the abstract base class for all Large Language Model (LLM)
implementations in the TransformarBioAI project. It provides a standardized
interface and common functionality for interacting with different LLM providers.

Key Features:
- Abstract base class ensuring consistent LLM implementation
- Robust JSON extraction from LLM responses with multiple fallback strategies
- Comprehensive error handling and logging integration
- Parameter validation and standardized error responses
- Support for both text and structured JSON responses
- Configurable logging with centralized configuration management

JSON Extraction Strategies:
1. Markdown code block parsing (```json ... ```)
2. Recursive regex for nested JSON structures
3. Bracket counting fallback mechanism
4. Full text parsing as last resort

Supported Response Formats:
- Plain text responses
- JSON objects with automatic extraction and cleaning
- Debug mode with detailed response information
- Error handling with structured error objects

Author: TransformarBioAI Team
Project: BID-funded USFQ biomass revalorization research
"""

# Standard library imports
from abc import ABC, abstractmethod
import json
import re

# Third-party imports
import regex
import requests
from typing import Dict, Any, Optional, Union, List

# TransformarBioAI imports
from llm import LLMCommonTools

class LLMInterface(ABC):
    """
    Abstract base class for all LLM implementations in TransformarBioAI.
    
    This class defines the common interface and functionality that all LLM
    implementations must provide. It handles initialization, logging setup,
    parameter validation, error handling, and JSON processing.
    
    Key Responsibilities:
        - Standardize LLM interface across all providers
        - Provide robust JSON extraction from various response formats
        - Handle errors consistently with detailed logging
        - Validate input parameters for API calls
        - Manage configuration and logging integration
    
    Required Abstract Methods:
        - _send_request(): Provider-specific API communication
        - get_response(): Clean text response extraction
    
    Common Functionality:
        - JSON response processing with multiple extraction strategies
        - Parameter validation and error handling
        - Logging integration with configurable settings
        - Error standardization and reporting
    
    Subclass Implementation Requirements:
        1. Implement _send_request() for provider-specific API calls
        2. Implement get_response() for clean text extraction
        3. Call parent __init__() for proper initialization
        4. Follow the established error handling patterns
    
    Note:
        - All subclasses automatically inherit JSON processing capabilities
        - Logging is configured based on project-wide settings
        - Error handling provides consistent experience across providers
    """
    
    def __init__(self, api_key: str, api_url: str, model: str):
        """
        Initialize the LLM interface with authentication and logging.
        
        Sets up the basic LLM interface with authentication credentials,
        API endpoint configuration, and logging integration based on
        project-wide configuration settings.
        
        Args:
            api_key (str): API key for authenticating with the LLM provider.
                For local models like Ollama, this can be "No Key Needed".
            api_url (str): The endpoint URL for the LLM API.
                Should include the full path to the API endpoint.
            model (str): The specific model identifier to use for requests.
                Format varies by provider (e.g., "gpt-4o", "claude-3-5-sonnet").
        
        Side Effects:
            - Initializes logger with project configuration
            - Stores authentication and endpoint information
            - Sets up error handling infrastructure
        
        Configuration Integration:
            - Attempts to load logging configuration from config.py
            - Falls back to default logging if configuration unavailable
            - Supports centralized logging management
        
        Note:
            - Must be called by all subclass __init__() methods
            - Provides foundation for consistent behavior across providers
            - Logging configuration supports rotation and level management
        """
        self.api_key = api_key
        self.api_url = api_url
        self.model = model
        
        # Configure logging with project settings (avoid circular imports)
        try:
            from config import config
            log_config = config.logging_config
            self.logger = LLMCommonTools.configure_logging(
                log_file=log_config['file'],
                log_level=log_config['level'],
                max_bytes=log_config['max_bytes'],
                backup_count=log_config['backup_count']
            )
        except ImportError:
            # Fallback to default logging if config unavailable
            self.logger = LLMCommonTools.configure_logging()
    @abstractmethod
    def _send_request(self, prompt: str, max_tokens: int = 4096, temperature: float = 0.7, response_format: str = None, timeout: int = 240) -> Union[Dict[str, Any], str]:
        """
        Abstract method for provider-specific API communication.
        
        This method must be implemented by each LLM provider subclass to handle
        the actual API communication with their specific endpoint and format
        requirements.
        
        Args:
            prompt (str): The input prompt to send to the LLM
            max_tokens (int, optional): Maximum tokens to generate. Defaults to 100.
            temperature (float, optional): Creativity/randomness (0-2). Defaults to 0.7.
            response_format (str, optional): Desired response format. Defaults to None.
            timeout (int, optional): Request timeout in seconds. Defaults to 30.
        
        Returns:
            Union[Dict[str, Any], str]: Raw response data from the API or error dictionary
        
        Implementation Notes:
            - Handle provider-specific authentication (API keys, headers)
            - Manage provider-specific request formatting
            - Implement appropriate error handling for network issues
            - Return raw response data for processing by parent class
            - Should not perform response cleaning (that's handled by get_response)
        
        Error Handling:
            - Return structured error dictionary for API failures
            - Include error type, message, and context information
            - Log errors appropriately using self.logger
        
        Examples:
            OpenAI: POST to /v1/chat/completions with JSON payload
            Claude: POST to /v1/messages with Anthropic headers
            Ollama: POST to /api/generate with local formatting
        """
        pass

    @abstractmethod
    def get_response(self, prompt: str, max_tokens: int = 4096, temperature: float = 0.7, response_format: str = None, timeout: int = 240) -> str:
        """
        Abstract method for extracting clean text responses from LLM APIs.
        
        This method must be implemented by each provider subclass to extract
        and clean the actual text content from their API response format.
        
        Args:
            prompt (str): The input prompt to send to the LLM
            max_tokens (int, optional): Maximum tokens to generate. Defaults to 100.
            temperature (float, optional): Creativity/randomness (0-2). Defaults to 0.7.
            response_format (str, optional): Desired response format. Defaults to None.
            timeout (int, optional): Request timeout in seconds. Defaults to 30.
        
        Returns:
            str: Clean text response from the LLM
        
        Raises:
            RuntimeError: If the API call fails or response is invalid
            ValueError: If parameters are invalid
        
        Implementation Requirements:
            - Call _send_request() to get raw response
            - Extract text content from provider-specific response format
            - Handle provider-specific error responses
            - Return clean, unprocessed text (no JSON parsing)
            - Raise appropriate exceptions for failures
        
        Response Processing:
            - Remove provider-specific wrapper/metadata
            - Extract the actual generated content
            - Preserve original formatting and structure
            - Handle empty or malformed responses appropriately
        
        Provider Examples:
            - OpenAI: Extract from response['choices'][0]['message']['content']
            - Claude: Extract from response['content'][0]['text']
            - Ollama: Extract from response['response']
        
        Note:
            - Used by get_json_response() for JSON extraction
            - Should not perform JSON parsing (handled by parent)
            - Focus on clean text extraction only
        """
        pass
    
    def _validate_parameters(self, prompt: str, max_tokens: int, temperature: float, timeout: int) -> None:
        """
        Validate input parameters for LLM API calls.
        
        Performs comprehensive validation of all parameters before sending
        requests to LLM APIs to ensure valid inputs and appropriate error
        messages for invalid parameters.
        
        Args:
            prompt (str): The input prompt to validate
            max_tokens (int): Maximum tokens parameter to validate  
            temperature (float): Temperature parameter to validate
            timeout (int): Timeout parameter to validate
        
        Raises:
            ValueError: If any parameter is invalid with specific error message
        
        Validation Rules:
            - Prompt: Must be non-empty string
            - max_tokens: Must be positive integer
            - temperature: Must be number between 0 and 2 (LLM standard range)
            - timeout: Must be positive integer (seconds)
        
        Note:
            - Called automatically by get_json_response() and implementations
            - Provides early error detection before expensive API calls
            - Ensures consistent parameter validation across all providers
        """
        if not prompt or not isinstance(prompt, str):
            raise ValueError("Prompt must be a non-empty string")
        if not isinstance(max_tokens, int) or max_tokens <= 0:
            raise ValueError("max_tokens must be a positive integer")
        if not isinstance(temperature, (int, float)) or temperature < 0 or temperature > 2:
            raise ValueError("temperature must be between 0 and 2")
        if not isinstance(timeout, int) or timeout <= 0:
            raise ValueError("timeout must be a positive integer")
    
    def _handle_api_error(self, error: Exception, context: str = "") -> Dict[str, Any]:
        """
        Standardized error handling for API calls with comprehensive categorization.
        
        Provides consistent error handling across all LLM implementations,
        categorizing errors by type and providing structured error information
        for debugging and user feedback.
        
        Args:
            error (Exception): The exception that occurred
            context (str, optional): Additional context about where the error occurred
        
        Returns:
            Dict[str, Any]: Structured error information containing:
                - error: Boolean flag (always True)
                - error_type: Categorized error type string
                - error_message: Human-readable error description
                - context: Additional context information
        
        Error Categories:
            - NetworkError: Network connectivity and HTTP issues
            - JSONParseError: JSON parsing and format issues
            - ValidationError: Parameter validation failures
            - UnexpectedError: Other unexpected errors
        
        Side Effects:
            - Logs error information using configured logger
            - Provides detailed error context for debugging
        
        Use Cases:
            - API call failures (network, authentication, rate limits)
            - Response parsing errors
            - Parameter validation issues
            - Unexpected system errors
        
        Note:
            - Used consistently across all LLM implementations
            - Provides structured error data for error recovery
            - Supports debugging with detailed logging
        """
        if isinstance(error, requests.exceptions.RequestException):
            error_type = "NetworkError"
            error_msg = f"Network request failed: {str(error)}"
        elif isinstance(error, json.JSONDecodeError):
            error_type = "JSONParseError"
            error_msg = f"Failed to parse JSON response: {str(error)}"
        elif isinstance(error, ValueError):
            error_type = "ValidationError"
            error_msg = f"Parameter validation failed: {str(error)}"
        else:
            error_type = "UnexpectedError"
            error_msg = f"Unexpected error occurred: {str(error)}"
        
        full_msg = f"{context} - {error_msg}" if context else error_msg
        self.logger.error(full_msg)
        
        return {
            "error": True,
            "error_type": error_type,
            "error_message": error_msg,
            "context": context
        }

    def get_json_response(self, prompt: str, max_tokens: int = 4096, temperature: float = 0.7, debug: bool = False, response_format: str = None, timeout: int = 240) -> Union[Dict[str, Any], tuple]:
        """
        Extract and clean JSON response from LLM output with robust parsing.
        
        This is the primary method for getting structured JSON responses from LLMs.
        It handles the complete workflow from API call to clean JSON extraction,
        using multiple fallback strategies for reliable JSON parsing.
        
        Args:
            prompt (str): The input prompt for the LLM
            max_tokens (int, optional): Maximum tokens to generate. Defaults to 100.
            temperature (float, optional): Response creativity (0-2). Defaults to 0.7.
            debug (bool, optional): Return additional debug information. Defaults to False.
            response_format (str, optional): Desired response format. Defaults to None.
            timeout (int, optional): Request timeout in seconds. Defaults to 30.
        
        Returns:
            Union[Dict[str, Any], tuple]: 
                - Normal mode: Parsed JSON dictionary
                - Debug mode: Tuple of (json_dict, formatted_json_string)
        
        Raises:
            RuntimeError: If JSON extraction fails after all strategies
            ValueError: If parameters are invalid
        
        Processing Pipeline:
            1. Parameter validation
            2. Get raw text response from LLM
            3. Extract JSON using multiple strategies
            4. Normalize JSON structure for consistency
            5. Return processed JSON (with debug info if requested)
        
        JSON Extraction Strategies:
            1. Markdown code block parsing (```json ... ```)
            2. Recursive regex for nested JSON structures  
            3. Bracket counting fallback mechanism
            4. Full text parsing as last resort
        
        JSON Normalization:
            - Handles various LLM response formats
            - Converts table formats to expected structure
            - Normalizes key naming conventions
            - Preserves important data structures
        
        Error Handling:
            - Comprehensive error categorization
            - Detailed logging for debugging
            - Structured error responses
            - Debug mode provides additional error context
        
        Use Cases:
            - Structured data extraction from LLM responses
            - Biomass analysis pipeline data processing
            - Research data collection and organization
            - Any scenario requiring reliable JSON from LLM text
        
        Note:
            - Core method for structured LLM interactions
            - Handles various LLM response quirks and formats
            - Essential for reliable data extraction in analysis pipeline
        """
        max_retries = 3
        retry_delay = 5  # seconds

        for attempt in range(max_retries):
            try:
                # Get raw response
                llm_response = self.get_response(prompt, max_tokens, temperature, response_format, timeout)

                if not llm_response:
                    raise ValueError("Empty response from LLM")

                # Extract JSON using robust pattern matching
                json_response = self._extract_json_from_text(llm_response)

                # Clean and normalize the JSON
                json_response = self._normalize_json_structure(json_response)

                if debug:
                    return json_response, json.dumps(json_response, indent=2)
                return json_response

            except Exception as e:
                # Check if this is a retryable truncation error
                if attempt < max_retries - 1 and self._is_truncated_json_response(str(e), getattr(e, 'response_text', None)):
                    self.logger.warning(f"JSON truncation detected on attempt {attempt + 1}/{max_retries}, retrying in {retry_delay}s...")
                    import time
                    time.sleep(retry_delay)
                    continue

                # Final attempt or non-retryable error
                error_info = self._handle_api_error(e, "JSON response processing")
                if debug:
                    return error_info, str(e)
                raise RuntimeError(f"JSON processing failed: {error_info['error_message']}")
    
    def _extract_json_from_text(self, text: str) -> Dict[str, Any]:
        """
        Extract JSON object from text using multiple robust strategies.
        
        This method implements a comprehensive approach to JSON extraction from
        LLM responses, handling various formats and edge cases that different
        models may produce.
        
        Args:
            text (str): Raw text response from LLM that may contain JSON
        
        Returns:
            Dict[str, Any]: Extracted and parsed JSON object
        
        Raises:
            ValueError: If no valid JSON can be found using any strategy
        
        Extraction Strategies (in order):
            
            0. Markdown Code Block Parsing:
                - Looks for ```json ... ``` blocks
                - Handles various markdown formatting variations
                - Common with ChatGPT and Claude responses
            
            1. Recursive Regex Matching:
                - Uses recursive regex to find nested JSON structures
                - Handles complex nested objects and arrays
                - Most robust for well-formed JSON embedded in text
            
            2. Bracket Counting Fallback:
                - Uses LLMCommonTools.extract_json_from_brackets()
                - Counts opening/closing braces to find JSON boundaries
                - Fallback for malformed or partial JSON
            
            3. Full Text Parsing:
                - Attempts to parse entire response as JSON
                - Last resort for responses that are pure JSON
                - Handles cases where JSON is the entire response
        
        Text Preprocessing:
            - Cleans common formatting issues before parsing
            - Handles Unicode and encoding problems
            - Removes problematic escape characters
            - Normalizes whitespace and line endings
        
        Debug Logging:
            - Logs text length and preview for debugging
            - Tracks which strategy succeeded
            - Provides detailed failure information
        
        Note:
            - Core component of JSON extraction pipeline
            - Handles various LLM providers' response formats
            - Essential for reliable structured data extraction
        """
        
        # Debug logging
        self.logger.debug(f"Attempting to extract JSON from text length: {len(text)}")
        self.logger.debug(f"Text preview: {text[:200]}...")
        
        # Strategy 0: Handle markdown code blocks (```json ... ```) - Enhanced
        try:
            # Look for markdown-wrapped JSON with more robust patterns
            patterns = [
                # Standard markdown with json tag
                r'```json\s*\n?(.*?)\n?\s*```',
                # Markdown without explicit json tag
                r'```\s*\n?(.*?)\n?\s*```',
                # Handle markdown blocks with extra whitespace
                r'```json\s*(.*?)\s*```',
                r'```\s*(.*?)\s*```',
                # Handle cases where markdown markers might be on separate lines
                r'```json\s*\n+(.*?)\n+\s*```',
                r'```\s*\n+(.*?)\n+\s*```'
            ]
            
            for i, pattern in enumerate(patterns, 1):
                try:
                    markdown_match = re.search(pattern, text, re.DOTALL | re.IGNORECASE)
                    if markdown_match:
                        json_content = markdown_match.group(1).strip()
                        self.logger.debug(f"Pattern {i} matched, content length: {len(json_content)}")

                        # More flexible JSON detection - handle edge cases
                        json_content_clean = json_content.strip()
                        if json_content_clean and (json_content_clean.startswith(('{', '['))):
                            # Extra cleaning for markdown-wrapped JSON
                            json_str = self._clean_markdown_json(json_content_clean)
                            self.logger.debug(f"Attempting to parse markdown JSON: {json_str[:100]}...")
                            try:
                                return json.loads(json_str)
                            except json.JSONDecodeError as parse_error:
                                self.logger.debug(f"JSON parse failed for pattern {i}: {parse_error}")
                                # Continue to next pattern
                                continue
                        else:
                            self.logger.debug(f"Content doesn't start with JSON markers: {json_content_clean[:50]}")
                except re.error as regex_error:
                    self.logger.debug(f"Regex pattern {i} failed: {regex_error}")
                    continue

        except Exception as e:
            self.logger.debug(f"Markdown JSON extraction failed: {e}")
            pass
        
        # Strategy 1: Use regex to find nested JSON
        try:
            json_match = regex.search(r'\{(?:[^{}]|(?R))*\}', text, regex.DOTALL)
            if json_match:
                json_str = json_match.group(0)
                # Clean common formatting issues
                json_str = self._clean_json_string(json_str)
                return json.loads(json_str)
        except (regex.error, json.JSONDecodeError):
            pass
        
        # Strategy 2: Use bracket counting (fallback)
        try:
            json_str = LLMCommonTools.extract_json_from_brackets(text)
            if json_str:
                json_str = self._clean_json_string(json_str)
                return json.loads(json_str)
        except (json.JSONDecodeError, AttributeError):
            pass
        
        # Strategy 3: Try to parse the entire text as JSON
        try:
            cleaned_text = self._clean_json_string(text)
            return json.loads(cleaned_text)
        except json.JSONDecodeError:
            pass
        
        raise ValueError(f"No valid JSON found in response: {text[:200]}...")
    
    def _clean_json_string(self, json_str: str) -> str:
        """
        Clean common JSON formatting issues from LLM responses.
        
        LLM responses often contain formatting issues that break JSON parsing.
        This method addresses common problems to improve parsing success rates.
        
        Args:
            json_str (str): Raw JSON string that may contain formatting issues
        
        Returns:
            str: Cleaned JSON string ready for parsing
        
        Cleaning Operations:
            
            1. Escape Character Removal:
                - Removes incorrect escape characters before word characters
                - Fixes common LLM escaping mistakes
            
            2. Whitespace Normalization:
                - Replaces multiple newlines/carriage returns with spaces
                - Preserves JSON structure while improving readability
            
            3. Quote Normalization:
                - Replaces smart quotes with standard JSON quotes
                - Handles various Unicode quote variations
                - Ensures JSON compliance
            
            4. Character Filtering:
                - Removes non-printable characters
                - Preserves valid JSON whitespace characters
                - Ensures ASCII compatibility
        
        Common Issues Addressed:
            - LLM-generated escape sequences
            - Copy-paste formatting artifacts
            - Unicode quote characters from various sources
            - Inconsistent line endings
            - Non-printable control characters
        
        Note:
            - Applied before JSON parsing attempts
            - Improves success rate of JSON extraction
            - Handles cross-platform formatting differences
        """
        # Remove escape characters before word characters
        json_str = re.sub(r'\\(?=\w)', '', json_str)
        
        # Remove extra newlines and carriage returns
        json_str = re.sub(r'[\r\n]+', ' ', json_str)
        
        # Replace smart quotes with regular quotes
        json_str = json_str.replace(""", '"').replace(""", '"')
        json_str = json_str.replace("'", "'").replace("'", "'")
        
        # Remove any non-printable characters except those valid in JSON
        json_str = ''.join(char for char in json_str if ord(char) >= 32 or char in '\t\n\r')
        
        return json_str.strip()
    
    def _normalize_json_structure(self, json_data: Dict[str, Any]) -> Dict[str, Any]:
        """
        Normalize JSON structure for consistency across different LLM responses.
        
        Different LLM models may return data in slightly different formats.
        This method normalizes the structure to ensure consistent processing
        by the rest of the analysis pipeline.
        
        Args:
            json_data (Dict[str, Any]): Raw JSON data from LLM response
        
        Returns:
            Dict[str, Any]: Normalized JSON structure
        
        Normalization Rules:
            
            1. Preserve Important Structures:
                - "Biomass" and "biomass" keys are preserved as-is
                - Critical for maintaining expected data format
            
            2. Table Format Conversion:
                - Converts {"table_name": X, "data": Y} to {"Biomass": Y}
                - Handles legacy table-based response formats
            
            3. Legacy Format Handling:
                - Processes responses with "principal_node_name" patterns
                - Maintains backward compatibility with older formats
            
            4. Single Species Wrapping:
                - Detects single species responses
                - Wraps in expected {"Biomass": [species]} format
                - Ensures consistent array structure
            
            5. Key Normalization:
                - Replaces underscores with spaces in top-level keys
                - Improves readability while preserving structure
                - Selective normalization to avoid breaking expected formats
        
        Expected Field Detection:
            - Looks for standard biomass fields: species, common_name, 
              raw_organic_material, main_country
            - Automatically wraps single-object responses
            - Ensures pipeline compatibility
        
        Use Cases:
            - Handling different LLM response formats
            - Ensuring pipeline input consistency
            - Backward compatibility with legacy formats
            - Standardizing data structure across providers
        
        Note:
            - Applied after successful JSON extraction
            - Essential for reliable pipeline processing
            - Balances normalization with structure preservation
        """
        if not isinstance(json_data, dict):
            return json_data
        
        # First, preserve important structures - don't normalize these
        important_keys = ["Biomass", "biomass"]
        if any(key in json_data for key in important_keys):
            return json_data
        
        # Handle table format conversion
        if "table_name" in json_data and "data" in json_data:
            return {"Biomass": json_data["data"]}
        
        # Handle special cases for backward compatibility
        if "principal_node_name" in str(json_data):
            # This handles legacy format issues
            keys = list(json_data.keys())
            if len(keys) > 0:
                main_key = keys[0]
                if isinstance(json_data[main_key], dict):
                    normalized_key = main_key.replace("_", " ", 1)
                    return {normalized_key: json_data[main_key]}
        
        # Check if this looks like a single-level response that should be converted to expected format
        # This might happen if the JSON response is a single object instead of the expected structure
        expected_fields = ['species', 'common_name', 'raw_organic_material', 'main_country']
        if all(field in json_data or field.replace('_', ' ') in json_data for field in expected_fields):
            # This looks like a single species response, wrap it in the expected structure
            return {"Biomass": [json_data]}
        
        # Standard normalization: replace underscores with spaces in top-level keys
        # But be careful not to break expected structures
        normalized = {}
        for key, value in json_data.items():
            # Keep certain important keys as-is
            if key in important_keys:
                normalized[key] = value
            else:
                normalized_key = key.replace("_", " ", 1) if isinstance(key, str) else key
                normalized[normalized_key] = value
        
        return normalized

    def _is_truncated_json_response(self, error_message: str, response_text: str = None) -> bool:
        """
        Detect if a JSON parsing error is due to response truncation.

        This method identifies cases where the LLM response was cut off mid-JSON,
        which can be retried with the same or higher token limits.

        Args:
            error_message (str): The error message from JSON parsing
            response_text (str, optional): The actual response text to analyze

        Returns:
            bool: True if this appears to be a truncated JSON response

        Detection Patterns:
            - JSON parsing errors with incomplete structure
            - Response text ending abruptly mid-word or mid-structure
            - Common truncation patterns from various LLM providers

        Note:
            - Used by get_json_response() to determine if retry is appropriate
            - Helps distinguish between malformed and truncated JSON
        """
        if not error_message:
            return False

        # Check for common truncation error patterns
        truncation_indicators = [
            "No valid JSON found in response",
            "Unexpected end of JSON input",
            "Unterminated string",
            "Expecting ',' delimiter",
            "Expecting ':' delimiter",
            "Incomplete JSON structure"
        ]

        # Check if error message suggests truncation
        error_suggests_truncation = any(indicator in error_message for indicator in truncation_indicators)

        # If we have the response text, check for truncation patterns
        if response_text:
            response_suggests_truncation = (
                # Response ends abruptly mid-word (like "cos..." from your examples)
                response_text.strip().endswith('...') or
                # Response ends with incomplete JSON structures
                response_text.count('{') > response_text.count('}') or
                response_text.count('[') > response_text.count(']') or
                # Response ends mid-quote
                response_text.rstrip().endswith('"') == False and '"' in response_text[-50:] or
                # Common mid-word truncation patterns
                len(response_text.strip()) > 100 and response_text.strip()[-10:].count(' ') == 0
            )

            return error_suggests_truncation or response_suggests_truncation

        return error_suggests_truncation

