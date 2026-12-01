from llm import LLMInterface
from config import get_openai_gpt3_5
from openai import OpenAI
#import Prompts as pr
from prompts import Prompts_fewshot as pr
import json
import requests
from typing import Union, Dict, Any

class LLMOpenAIGPT(LLMInterface.LLMInterface):

    def _send_request(self, prompt: str, max_tokens: int = 4096, temperature: float = 0.7, response_format: str = None, timeout: int = 240) -> Union[Dict[str, Any], Any]:
        try:
            self._validate_parameters(prompt, max_tokens, temperature, timeout)
            
            client = OpenAI(api_key=self.api_key, timeout=timeout)
            
            messages = [
                {"role": "system", "content": "You are a professional that works in biology and industry making "
                                              "transformations with that biomass and you return the answers in a "
                                              "Json Format"},
                {"role": "user", "content": prompt}
            ]
            
            kwargs = {
                "model": self.model,
                "messages": messages
            }
            
            # Handle parameter differences for O1/O3 models
            if self.model in ["o1-2024-12-17", "o3-2024-12-17", "o3"]:
                kwargs["max_completion_tokens"] = max_tokens
                # O1/O3 models only support temperature = 1 (default), so don't set it
                # O1/O3 models don't support response_format parameter
            else:
                kwargs["max_tokens"] = max_tokens
                kwargs["temperature"] = temperature
                # Add response format if specified for other models
                if response_format:
                    kwargs["response_format"] = {"type": "json_object"}
            
            response = client.chat.completions.create(**kwargs)
            
            # Debug logging for O3 model
            if self.model in ["o3", "o3-2024-12-17"]:
                self.logger.debug(f"O3 raw response: {response}")
                if hasattr(response, 'choices') and len(response.choices) > 0:
                    self.logger.debug(f"O3 response content: {response.choices[0].message.content}")
            
            return response
            
        except Exception as e:
            return self._handle_api_error(e, f"OpenAI API request ({self.model})")

    def get_response(self, prompt: str, max_tokens: int = 4096, temperature: float = 0.7, response_format: str = None, timeout: int = 240) -> str:
        max_retries = 3
        retry_delay = 5  # seconds
        
        for attempt in range(max_retries):
            try:
                if attempt == 0:
                    self.logger.info(f"{self.model}: {prompt[:100]}...")
                else:
                    self.logger.info(f"{self.model} retry attempt {attempt}: {prompt[:100]}...")
                
                api_response = self._send_request(prompt, max_tokens, temperature, response_format, timeout)
                
                # Check for error response
                if isinstance(api_response, dict) and api_response.get("error"):
                    raise RuntimeError(f"API request failed: {api_response['error_message']}")
                
                # Handle potential None response content (common with O3)
                if not hasattr(api_response, 'choices') or len(api_response.choices) == 0:
                    if attempt < max_retries - 1:
                        self.logger.warning(f"No choices in OpenAI API response, retrying in {retry_delay}s...")
                        import time
                        time.sleep(retry_delay)
                        continue
                    raise ValueError("No choices in OpenAI API response")
                
                message_content = api_response.choices[0].message.content
                if message_content is None:
                    if attempt < max_retries - 1:
                        self.logger.warning(f"Message content is None from OpenAI API (attempt {attempt + 1}/{max_retries}), retrying in {retry_delay}s...")
                        import time
                        time.sleep(retry_delay)
                        continue
                    raise ValueError("Message content is None from OpenAI API - this may indicate the model is still processing or hit a limit")
                
                response_text = message_content.strip()
                
                if not response_text:
                    if attempt < max_retries - 1:
                        self.logger.warning(f"Empty response content from OpenAI API (attempt {attempt + 1}/{max_retries}), retrying in {retry_delay}s...")
                        import time
                        time.sleep(retry_delay)
                        continue
                    raise ValueError("Empty response content from OpenAI API")
                
                self.logger.info(f"{self.model} response: {response_text[:100]}...")
                return response_text
                
            except Exception as e:
                if attempt < max_retries - 1:
                    # For retryable errors, log warning and retry
                    if "Empty response content" in str(e) or "Message content is None" in str(e) or "No choices" in str(e):
                        self.logger.warning(f"Retryable error on attempt {attempt + 1}/{max_retries}: {str(e)}")
                        import time
                        time.sleep(retry_delay)
                        continue
                
                # Final attempt or non-retryable error
                error_info = self._handle_api_error(e, f"OpenAI response processing ({self.model})")
                raise RuntimeError(f"Failed to get response: {error_info['error_message']}")

if __name__ == "__main__":
    _cfg = get_openai_gpt3_5()
    api_key = _cfg["api_key"]
    api_url = _cfg["api_url"]
    model = _cfg["model"]

    llm_api = LLMOpenAIGPT(api_key, api_url, model)

    response = llm_api.get_response(pr.prompt_obj["BasicInformation"]["Seccion1"], max_tokens=50)

    biomass_data = json.loads(response)

    for entry in biomass_data["Biomass"]:
        specie = entry["species"]
        common_name = entry["common_name"]
        raw_material = entry["raw_organic_material"]
        country = entry["main_country"]

        new_prompt = pr.prompt_obj["BasicInformation"]["Seccion2"] % specie
        #print(f"New Prompt: {new_prompt}")
        #print("-" * 30)
        print(f"Species: {specie}")
        print(f"Common Name: {common_name}")
        print(f"Raw Organic Material: {raw_material}")
        print(f"Main Country: {country}")
        print("-" * 30)
        response = llm_api.get_response(pr.prompt_obj["BasicInformation"]["Seccion2"] % specie, max_tokens=50)
        #print(f"New Response: {response}")
        biomass_data_s2 = json.loads(response)
        # Extracting data from the JSON object
        description = biomass_data_s2["Biomass"]["Description"]
        known_use = biomass_data_s2["Biomass"]["known_use"]
        negative_impact = biomass_data_s2["Biomass"]["negative_impact"]
        source_class = biomass_data_s2["Biomass"]["source_class"]
        source_subclass = biomass_data_s2["Biomass"]["source_subclass"]
        print(f"Description: {description}")
        print(f"Known Use: {known_use}")
        print(f"Negative Impact: {negative_impact}")
        print(f"Source Class: {source_class}")
        print(f"Source Subclass: {source_subclass}")
        print("-" * 30)

        break

