"""
LLM Factory Module for TransformarBioAI

This module provides a factory pattern implementation for creating and managing
Large Language Model (LLM) instances across multiple providers. It handles
configuration management, model instantiation, and provides a unified interface
for different LLM providers.

Supported Providers:
- OpenAI: GPT-3.5, GPT-4o, O1, O3 models
- Perplexity: Sonar models for research and reasoning
- Claude: Anthropic's Claude 3.5 Sonnet
- Ollama: Local models (Llama, Mixtral, Qwen)

Key Features:
- Automatic configuration management from environment variables
- Provider-agnostic LLM instantiation
- Backward compatibility with existing model naming conventions
- Error handling and validation for missing configurations
- Support for reasoning models with specialized token limits

Usage:
    # Create specific LLM instance
    llm = LLMFactory.create_llm('openai', 'o3')
    
    # Get available models for UI/selection
    models = LLMFactory.get_available_models_config()
    
    # List models by provider
    by_provider = LLMFactory.list_available_models()

Author: TransformarBioAI Team
Project: BID-funded USFQ biomass revalorization research
"""

# Type hinting imports
from typing import Dict, Any, Optional, List

# Standard library imports
import warnings

# TransformarBioAI core imports
from config import config

# LLM implementation imports
from llm import LLMOpenAIGPT
from llm import LLMPerplexity
from llm import LLMClaude
from llm import LLMOllama

class LLMFactory:
    """
    Factory class for creating and managing LLM instances across multiple providers.
    
    This class implements the factory pattern for LLM instantiation, providing a
    unified interface for creating different types of language models while handling
    provider-specific configuration and instantiation details.
    
    Architecture:
        - Provider-based organization (openai, perplexity, claude, ollama)
        - Model-specific configurations and classes
        - Automatic configuration retrieval from config module
        - Backward compatibility layer for existing code
    
    Supported Models:
        OpenAI:
            - gpt-3.5-turbo: Fast, cost-effective model
            - gpt-4o-2024-08-06: Advanced reasoning model
            - o1-2024-12-17: Reasoning model with enhanced capabilities
            - o3: Latest reasoning model with extended context
        
        Perplexity:
            - sonar: Research-focused model with web access
        
        Claude:
            - claude-3-5-sonnet-20240620: Anthropic's advanced model
        
        Ollama (Local):
            - llama3.1:latest: Meta's open-source model
            - mixtral:8x7b: Mixture of experts model
            - qwen:32b: Alibaba's multilingual model
    
    Configuration Management:
        - Integrates with config.py for environment-based settings
        - Automatic API key validation
        - Provider-specific parameter handling
        - Graceful degradation for missing configurations
    
    Error Handling:
        - Validates provider and model availability
        - Provides clear error messages for misconfigurations
        - Falls back to default models when specific models unavailable
        - Warning system for configuration issues
    
    Note:
        - Central hub for all LLM instantiation in the project
        - Designed for extensibility with new providers
        - Maintains compatibility with legacy model naming
    """
    
    _supported_models = {
        'openai': {
            'gpt-3.5-turbo': LLMOpenAIGPT.LLMOpenAIGPT,
            'gpt-4o-2024-08-06': LLMOpenAIGPT.LLMOpenAIGPT,
            'o1-2024-12-17': LLMOpenAIGPT.LLMOpenAIGPT,
            'o3': LLMOpenAIGPT.LLMOpenAIGPT
        },
        'perplexity': {
            'sonar': LLMPerplexity.LLMPerplexity
        },
        'claude': {
            'claude-3-5-sonnet-20240620': LLMClaude.LLMClaude
        },
        'ollama': {
            'llama3.1:latest': LLMOllama.LLMOllama,
            'mixtral:8x7b': LLMOllama.LLMOllama,
            'qwen:32b': LLMOllama.LLMOllama
        }
    }
    
    @classmethod
    def create_llm(cls, provider: str, model: str = None) -> Any:
        """
        Create an LLM instance based on provider and model with comprehensive validation.
        
        This method is the primary factory method for creating LLM instances.
        It handles provider validation, model selection, configuration retrieval,
        and instantiation with appropriate parameters.
        
        Args:
            provider (str): LLM provider name. Supported values:
                - 'openai': OpenAI GPT models
                - 'perplexity': Perplexity sonar models
                - 'claude': Anthropic Claude models
                - 'ollama': Local Ollama models
            model (str, optional): Specific model name. If None, uses provider default.
        
        Returns:
            Any: Configured LLM instance ready for use
        
        Raises:
            ValueError: If provider is unsupported or model unavailable for provider
            RuntimeError: If configuration retrieval fails
        
        Provider Defaults:
            - openai: gpt-3.5-turbo
            - perplexity: sonar
            - claude: claude-3-5-sonnet-20240620
            - ollama: llama3.1:latest
        
        Configuration Flow:
            1. Validate provider is supported
            2. Retrieve provider-specific configuration
            3. Select model (explicit or default)
            4. Validate model availability
            5. Instantiate LLM class with configuration
        
        Usage Examples:
            # Use default model for provider
            gpt = LLMFactory.create_llm('openai')
            
            # Specify exact model
            o3 = LLMFactory.create_llm('openai', 'o3')
            
            # Local model
            llama = LLMFactory.create_llm('ollama', 'llama3.1:latest')
        
        Note:
            - All created instances follow the LLMInterface protocol
            - Configuration comes from environment variables via config.py
            - Instances are ready to use immediately after creation
        """
        provider = provider.lower()
        
        if provider not in cls._supported_models:
            raise ValueError(f"Unsupported provider: {provider}. Supported: {list(cls._supported_models.keys())}")
        
        # Get configuration for the provider
        provider_config = cls._get_provider_config(provider, model)
        
        # Determine the model class
        if model:
            if model not in cls._supported_models[provider]:
                available_models = list(cls._supported_models[provider].keys())
                raise ValueError(f"Unsupported model '{model}' for provider '{provider}'. Available: {available_models}")
            model_class = cls._supported_models[provider][model]
        else:
            # Use first available model as default
            default_model = list(cls._supported_models[provider].keys())[0]
            model_class = cls._supported_models[provider][default_model]
            model = default_model
        
        # Create and return the LLM instance
        return model_class(
            api_key=provider_config['api_key'],
            api_url=provider_config['api_url'],
            model=model
        )
    
    @classmethod
    def _get_provider_config(cls, provider: str, model: str = None) -> Dict[str, Any]:
        """
        Get configuration for a specific provider with model-specific handling.
        
        This internal method retrieves the appropriate configuration dictionary
        for a given provider, taking into account model-specific requirements
        and configuration variations.
        
        Args:
            provider (str): Provider name (validated by caller)
            model (str, optional): Model name for model-specific configurations
        
        Returns:
            Dict[str, Any]: Configuration dictionary containing:
                - api_key: API authentication key
                - api_url: API endpoint URL
                - model: Model identifier string
        
        Raises:
            ValueError: If provider is unknown
            RuntimeError: If configuration retrieval fails
        
        Provider-Specific Logic:
            OpenAI:
                - GPT-4o models use gpt4o configuration
                - O1 models use gpt4o1 configuration
                - O3 models use o3 configuration
                - Default to gpt3_5 configuration
            
            Ollama:
                - Mixtral models use mixtral configuration
                - Qwen models use qwen configuration
                - Default to llama configuration
            
            Others:
                - Use single provider configuration
        
        Error Handling:
            - Catches configuration access errors
            - Provides detailed error context
            - Ensures graceful failure with meaningful messages
        
        Note:
            - Internal method, not intended for direct use
            - Integrates tightly with config.py structure
            - Handles complex provider configuration hierarchies
        """
        try:
            if provider == 'openai':
                if model and 'gpt-4o' in model:
                    return config.openai_config['gpt4o']
                elif model and 'o1' in model:
                    return config.openai_config['gpt4o1']
                elif model and 'o3' in model:
                    return config.openai_config['o3']
                else:
                    return config.openai_config['gpt3_5']
            elif provider == 'perplexity':
                return config.perplexity_config
            elif provider == 'claude':
                return config.claude_config
            elif provider == 'ollama':
                if model and 'mixtral' in model:
                    return config.ollama_config['mixtral']
                elif model and 'qwen' in model:
                    return config.ollama_config['qwen']
                else:
                    return config.ollama_config['llama']
            else:
                raise ValueError(f"Unknown provider: {provider}")
        except Exception as e:
            raise RuntimeError(f"Failed to get configuration for {provider}: {str(e)}")
    
    @classmethod
    def list_available_models(cls) -> Dict[str, list]:
        """
        List all available models organized by provider.
        
        Provides a comprehensive overview of all models supported by the factory,
        organized by provider for easy browsing and selection.
        
        Returns:
            Dict[str, list]: Dictionary mapping provider names to lists of model names:
                {
                    'openai': ['gpt-3.5-turbo', 'gpt-4o-2024-08-06', 'o1-2024-12-17', 'o3'],
                    'perplexity': ['sonar'],
                    'claude': ['claude-3-5-sonnet-20240620'],
                    'ollama': ['llama3.1:latest', 'mixtral:8x7b', 'qwen:32b']
                }
        
        Use Cases:
            - UI model selection interfaces
            - Documentation generation
            - Validation of model availability
            - Testing and debugging
        
        Note:
            - Returns all theoretically supported models
            - Actual availability depends on configuration (API keys, etc.)
            - Static information based on _supported_models definition
        """
        return {
            provider: list(models.keys()) 
            for provider, models in cls._supported_models.items()
        }
    
    @classmethod
    def get_available_models_config(cls) -> Dict[str, Dict[str, Any]]:
        """
        Get available models with their configurations and instances.
        
        This method provides backward compatibility with existing code that expects
        pre-configured model instances. It creates LLM instances for all properly
        configured providers and returns them with standardized naming.
        
        Returns:
            Dict[str, Dict[str, Any]]: Dictionary mapping legacy model names to configuration:
                {
                    'ChatGPT35': {
                        'max_tokens': 4096,
                        'llm_api': <LLMOpenAIGPT instance>
                    },
                    'ChatGPT4': {
                        'max_tokens': 4096,
                        'llm_api': <LLMOpenAIGPT instance>
                    },
                    'OpenAI_O3': {
                        'max_tokens': 16384,
                        'llm_api': <LLMOpenAIGPT instance>
                    },
                    'Perplexity': {
                        'max_tokens': 4096,
                        'llm_api': <LLMPerplexity instance>
                    },
                    'Claude': {
                        'max_tokens': 4096,
                        'llm_api': <LLMClaude instance>
                    }
                }
        
        Legacy Model Name Mapping:
            - ChatGPT35: OpenAI GPT-3.5 Turbo
            - ChatGPT4: OpenAI GPT-4o
            - OpenAI_O3: OpenAI O3 reasoning model
            - Perplexity: Perplexity Sonar
            - Claude: Anthropic Claude 3.5 Sonnet
        
        Token Limits:
            - Standard models: 4096 tokens
            - O3 reasoning model: 16384 tokens (very high due to reasoning overhead and complex responses)
            - All providers now use higher limits for better analysis quality
        
        Configuration Validation:
            - Only includes models with valid API keys
            - Uses warnings for configuration failures
            - Graceful degradation - returns partial results if some providers fail
        
        Error Handling:
            - Individual provider failures don't stop other providers
            - Warning system alerts to configuration issues
            - Empty result if all configurations fail
        
        Use Cases:
            - Legacy code compatibility
            - ImprovedBiomassController integration
            - Model selection in existing interfaces
            - Configuration validation
        
        Note:
            - Primary interface for existing TransformarBioAI code
            - Creates instances immediately (not lazy loading)
            - Essential for maintaining system compatibility
        """
        available_models = {}
        
        try:
            # OpenAI models
            for model_key, model_config in config.openai_config.items():
                if model_config.get('api_key'):
                    if model_key == 'gpt3_5':
                        available_models['ChatGPT35'] = {
                            'max_tokens': 4096,
                            'llm_api': cls.create_llm('openai', 'gpt-3.5-turbo')
                        }
                    elif model_key == 'gpt4o':
                        available_models['ChatGPT4'] = {
                            'max_tokens': 4096,
                            'llm_api': cls.create_llm('openai', 'gpt-4o-2024-08-06')
                        }
                    elif model_key == 'o3':
                        available_models['OpenAI_O3'] = {
                            'max_tokens': 16384,  # O3 needs very high token limits due to reasoning overhead and complex responses
                            'llm_api': cls.create_llm('openai', 'o3')
                        }
        except Exception as e:
            warnings.warn(f"Failed to configure OpenAI models: {e}")
        
        try:
            # Perplexity
            if config.perplexity_config.get('api_key'):
                available_models['Perplexity'] = {
                    'max_tokens': 4096,
                    'llm_api': cls.create_llm('perplexity')
                }
        except Exception as e:
            warnings.warn(f"Failed to configure Perplexity: {e}")
        
        try:
            # Claude
            if config.claude_config.get('api_key'):
                available_models['Claude'] = {
                    'max_tokens': 4096,
                    'llm_api': cls.create_llm('claude')
                }
        except Exception as e:
            warnings.warn(f"Failed to configure Claude: {e}")
        
        return available_models