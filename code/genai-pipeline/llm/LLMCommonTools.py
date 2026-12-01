"""
Common Tools Module for TransformarBioAI

This module provides utility functions and tools used across the TransformarBioAI
project, particularly for logging configuration and JSON processing. It centralizes
common functionality to ensure consistency and maintainability.

Key Features:
- Centralized logging configuration with rotation and console output
- JSON extraction utilities for robust data processing
- Environment-based configuration with sensible defaults
- UTF-8 encoding support for international content
- Automatic directory creation for log files

Logging Features:
- Rotating file handler to prevent excessive disk usage
- Console output for development and debugging
- Configurable log levels and file sizes
- Structured timestamp and message formatting
- UTF-8 encoding for international character support

JSON Processing:
- Bracket counting algorithm for JSON extraction
- Handles nested JSON structures reliably
- Fallback mechanism for malformed JSON responses
- Integration with LLM response processing pipeline

Author: TransformarBioAI Team
Project: BID-funded USFQ biomass revalorization research
"""

# Standard library imports
import logging
import os
from logging.handlers import RotatingFileHandler
from typing import Optional

def configure_logging(
    log_file: Optional[str] = None,
    log_level: str = "INFO",
    max_bytes: int = 2000000,
    backup_count: int = 20
) -> logging.Logger:
    """
    Configure centralized logging with rotation and console output for TransformarBioAI.
    
    Sets up a comprehensive logging system with both file and console output,
    automatic log rotation to prevent disk space issues, and configurable
    settings for different deployment environments.
    
    Args:
        log_file (Optional[str], optional): Path to log file. If None, uses 
            LOG_FILE environment variable or defaults to "logs/transformar.app.log".
        log_level (str, optional): Logging level. Supported values:
            "DEBUG", "INFO", "WARNING", "ERROR", "CRITICAL". Defaults to "INFO".
        max_bytes (int, optional): Maximum log file size before rotation in bytes.
            Defaults to 2MB (2000000 bytes).
        backup_count (int, optional): Number of backup log files to retain.
            Defaults to 20 files.
    
    Returns:
        logging.Logger: Configured logger instance ready for use across the project
    
    Features:
        - Rotating File Handler: Prevents unlimited log file growth
        - Console Handler: Real-time logging output for development
        - UTF-8 Encoding: Supports international characters in log messages
        - Automatic Directory Creation: Creates log directory if needed
        - Duplicate Prevention: Clears existing handlers to avoid duplicates
        - Isolation: Prevents propagation to root logger
    
    Log Format:
        "YYYY-MM-DD HH:MM:SS - TransformarBioAI - LEVEL - message"
        Example: "2025-01-28 10:30:45 - TransformarBioAI - INFO - Analysis started"
    
    Environment Integration:
        - Respects LOG_FILE environment variable
        - Supports different log levels for development vs production
        - Configurable via environment variables or direct parameters
    
    File Management:
        - Creates logs directory automatically if it doesn't exist
        - Rotates logs when max_bytes is reached
        - Maintains backup_count old log files
        - Uses UTF-8 encoding for international content
    
    Use Cases:
        - Development logging with console output
        - Production logging with file rotation
        - Debug-level logging for troubleshooting
        - Centralized logging across all project modules
    
    Note:
        - Should be called once per module that needs logging
        - Logger name is "TransformarBioAI" for project consistency
        - Safe to call multiple times (clears existing handlers)
        - Essential for debugging and monitoring system behavior
    """
    
    # Use provided log_file or environment variable or default
    if log_file is None:
        log_file = os.getenv("LOG_FILE", "logs/transformar.app.log")
    
    # Create logs directory if it doesn't exist
    log_dir = os.path.dirname(log_file)
    if log_dir and not os.path.exists(log_dir):
        os.makedirs(log_dir, exist_ok=True)
    
    # Convert string log level to logging constant
    numeric_level = getattr(logging, log_level.upper(), logging.INFO)
    
    # Configure RotatingFileHandler
    file_handler = RotatingFileHandler(
        log_file, 
        maxBytes=max_bytes, 
        backupCount=backup_count,
        encoding='utf-8'
    )
    
    # Configure console handler
    console_handler = logging.StreamHandler()
    
    # Set formatter
    formatter = logging.Formatter(
        '%(asctime)s - %(name)s - %(levelname)s - %(message)s',
        datefmt='%Y-%m-%d %H:%M:%S'
    )
    
    file_handler.setFormatter(formatter)
    console_handler.setFormatter(formatter)
    
    # Get logger and configure
    logger = logging.getLogger("TransformarBioAI")
    logger.setLevel(numeric_level)
    
    # Clear existing handlers to avoid duplicates
    logger.handlers.clear()
    
    # Add handlers
    logger.addHandler(file_handler)
    logger.addHandler(console_handler)
    
    # Prevent propagation to root logger
    logger.propagate = False
    
    return logger

def extract_json_from_brackets(text):
    """
    Extract JSON object from text by finding matching curly brackets.
    
    This function implements a bracket counting algorithm to reliably extract
    JSON objects from text that may contain other content. It's particularly
    useful for processing LLM responses that embed JSON within explanatory text.
    
    Args:
        text (str): Input text that may contain a JSON object
    
    Returns:
        str or None: Extracted JSON string if found, None if no valid JSON detected
    
    Algorithm:
        1. Scan text character by character
        2. Track opening '{' and closing '}' brackets
        3. Maintain running count of bracket nesting level
        4. Return complete JSON when bracket count returns to zero
    
    Features:
        - Handles nested JSON objects correctly
        - Finds the first complete JSON object in text
        - Returns None for malformed or missing JSON
        - Memory efficient single-pass algorithm
    
    Use Cases:
        - Extracting JSON from LLM responses with explanatory text
        - Processing mixed content with embedded structured data
        - Fallback mechanism when regex-based extraction fails
        - Reliable JSON boundary detection
    
    Limitations:
        - Only extracts the first JSON object found
        - Does not handle JSON arrays (starts with '[') 
        - Assumes JSON uses standard curly brackets
        - No validation of JSON content validity
    
    Example:
        Input: "Here is the data: {\"key\": \"value\"} and more text"
        Output: "{\"key\": \"value\"}"
    
    Note:
        - Used as fallback in LLMInterface JSON extraction pipeline
        - Reliable for well-formed JSON embedded in text
        - Part of multi-strategy JSON extraction approach
    """
    start_idx = -1
    bracket_count = 0

    # Scan text character by character to find JSON boundaries
    for i, char in enumerate(text):
        if char == '{':
            if start_idx == -1:
                start_idx = i  # Mark the beginning of the JSON object
            bracket_count += 1
        elif char == '}':
            bracket_count -= 1
            if bracket_count == 0:
                # Found complete JSON object (bracket count returned to zero)
                return text[start_idx:i+1]

    # Return None if no complete JSON object was found
    return None