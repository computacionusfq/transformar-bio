"""
Configuration module for TransformarBioAI
Handles environment variables and API configurations securely
"""

import os
from typing import Dict, Any
from dotenv import load_dotenv

# Load environment variables from .env file
load_dotenv()

class Config:
    """Configuration class for managing API keys and settings"""
    
    def __init__(self):
        self._validate_environment()
    
    def _validate_environment(self):
        """Validate that required environment variables are set"""
        required_vars = []
        
        # Check which APIs are being used based on available keys
        if os.getenv("OPENAI_API_KEY"):
            required_vars.extend(["OPENAI_API_KEY"])
        if os.getenv("CLAUDE_API_KEY"):
            required_vars.extend(["CLAUDE_API_KEY"])
        if os.getenv("PERPLEXITY_API_KEY"):
            required_vars.extend(["PERPLEXITY_API_KEY"])
            
        missing_vars = [var for var in required_vars if not os.getenv(var)]
        if missing_vars:
            raise ValueError(f"Missing required environment variables: {missing_vars}")
    
    @property
    def openai_config(self) -> Dict[str, Any]:
        """Get OpenAI configuration"""
        return {
            "gpt3_5": {
                "api_key": os.getenv("OPENAI_API_KEY"),
                "api_url": os.getenv("OPENAI_API_URL", "https://api.openai.com/v1/chat/completions"),
                "model": "gpt-3.5-turbo"
            },
            "gpt4o": {
                "api_key": os.getenv("OPENAI_API_KEY"),
                "api_url": os.getenv("OPENAI_API_URL", "https://api.openai.com/v1/chat/completions"),
                "model": "gpt-4o-2024-08-06"
            },
            "gpt4o1": {
                "api_key": os.getenv("OPENAI_API_KEY"),
                "api_url": os.getenv("OPENAI_API_URL", "https://api.openai.com/v1/chat/completions"),
                "model": "o1-2024-12-17"
            },
            "o3": {
                "api_key": os.getenv("OPENAI_API_KEY"),
                "api_url": os.getenv("OPENAI_API_URL", "https://api.openai.com/v1/chat/completions"),
                "model": "o3"
            }
        }
    
    @property
    def claude_config(self) -> Dict[str, Any]:
        """Get Claude configuration"""
        return {
            "api_key": os.getenv("CLAUDE_API_KEY"),
            "api_url": os.getenv("CLAUDE_API_URL", "https://api.anthropic.com/v1/messages"),
            "model": "claude-3-5-sonnet-20240620"
        }
    
    @property
    def perplexity_config(self) -> Dict[str, Any]:
        """Get Perplexity configuration"""
        return {
            "api_key": os.getenv("PERPLEXITY_API_KEY"),
            "api_url": os.getenv("PERPLEXITY_API_URL", "https://api.perplexity.ai"),
            "model": "sonar"
        }
    
    @property
    def ollama_config(self) -> Dict[str, Any]:
        """Get Ollama configuration"""
        base_url = os.getenv("OLLAMA_API_URL", "http://localhost:11434")
        return {
            "llama": {
                "api_key": "No Key Needed",
                "api_url": f"{base_url}/api/generate",
                "model": "llama3.1:latest"
            },
            "llama_v2": {
                "api_key": "No Key Needed", 
                "api_url": f"{base_url}/",
                "model": "llama3.1:latest"
            },
            "mixtral": {
                "api_key": "No Key Needed",
                "api_url": f"{base_url}/api/generate",
                "model": "mixtral:8x7b"
            },
            "qwen": {
                "api_key": "No Key Needed",
                "api_url": f"{base_url}/api/generate",
                "model": "qwen:32b"
            }
        }
    
    @property
    def logging_config(self) -> Dict[str, Any]:
        """Get logging configuration"""
        return {
            "level": os.getenv("LOG_LEVEL", "INFO"),
            "file": os.getenv("LOG_FILE", "logs/transformar.app.log"),
            "max_bytes": int(os.getenv("LOG_MAX_BYTES", "2000000")),
            "backup_count": int(os.getenv("LOG_BACKUP_COUNT", "20"))
        }

# Global configuration instance
config = Config()

# Legacy compatibility - maintain old interface
def get_openai_gpt3_5():
    return config.openai_config["gpt3_5"]

def get_openai_gpt4o():
    return config.openai_config["gpt4o"]

def get_openai_gpt4o1():
    return config.openai_config["gpt4o1"]

def get_claude():
    return config.claude_config

def get_perplexity():
    return config.perplexity_config

def get_ollama_llama():
    return config.ollama_config["llama"]

def get_ollama_llama_v2():
    return config.ollama_config["llama_v2"]

def get_ollama_mixtral():
    return config.ollama_config["mixtral"]

def get_ollama_qwen():
    return config.ollama_config["qwen"]