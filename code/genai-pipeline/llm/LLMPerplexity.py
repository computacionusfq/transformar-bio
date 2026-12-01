from llm import LLMInterface
from config import get_perplexity
from openai import OpenAI
#import Prompts as pr
from prompts import Prompts_fewshot as pr
import json
from llm import LLMCommonTools

class LLMPerplexity(LLMInterface.LLMInterface):
    def _send_request(self, prompt: str, max_tokens: int = 4096, temperature: float = 0.7, response_format: str = None, timeout: int = 240):
        try:
            self._validate_parameters(prompt, max_tokens, temperature, timeout)
            
            client = OpenAI(api_key=self.api_key, base_url=self.api_url, timeout=timeout)
            
            kwargs = {
                "model": self.model,
                "messages": [{"role": "user", "content": prompt}],
                "max_tokens": max_tokens,
                "temperature": temperature
            }
            
            # Add response format if provided
            if response_format:
                kwargs["response_format"] = {
                    "type": "json_schema",
                    "json_schema": {
                        "strict": True,
                        "schema": response_format.model_json_schema()
                    }
                }
            # Note: Perplexity doesn't support generic "json_object" format
            # Only use response_format when we have a specific schema
            
            response = client.chat.completions.create(**kwargs)
            return response
            
        except Exception as e:
            return self._handle_api_error(e, f"Perplexity API request ({self.model})")

    def get_response(self, prompt: str, max_tokens: int = 4096, temperature: float = 0.7, response_format: str = None, timeout: int = 240):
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
                
                # Handle potential None response content (similar to OpenAI)
                if not hasattr(api_response, 'choices') or len(api_response.choices) == 0:
                    if attempt < max_retries - 1:
                        self.logger.warning(f"No choices in Perplexity API response, retrying in {retry_delay}s...")
                        import time
                        time.sleep(retry_delay)
                        continue
                    raise ValueError("No choices in Perplexity API response")
                
                message_content = api_response.choices[0].message.content
                if message_content is None:
                    if attempt < max_retries - 1:
                        self.logger.warning(f"Message content is None from Perplexity API (attempt {attempt + 1}/{max_retries}), retrying in {retry_delay}s...")
                        import time
                        time.sleep(retry_delay)
                        continue
                    raise ValueError("Message content is None from Perplexity API")
                
                response_text = message_content.strip()
                
                if not response_text:
                    if attempt < max_retries - 1:
                        self.logger.warning(f"Empty response from Perplexity API (attempt {attempt + 1}/{max_retries}), retrying in {retry_delay}s...")
                        import time
                        time.sleep(retry_delay)
                        continue
                    raise ValueError("Empty response from Perplexity API")
                
                self.logger.info(f"{self.model} response: {response_text[:100]}...")
                return response_text
                
            except Exception as e:
                if attempt < max_retries - 1:
                    # For retryable errors, log warning and retry
                    if "Empty response" in str(e) or "Message content is None" in str(e) or "No choices" in str(e):
                        self.logger.warning(f"Retryable error on attempt {attempt + 1}/{max_retries}: {str(e)}")
                        import time
                        time.sleep(retry_delay)
                        continue
                
                # Final attempt or non-retryable error
                error_info = self._handle_api_error(e, f"Perplexity response processing ({self.model})")
                raise RuntimeError(f"Failed to get response: {error_info['error_message']}")

if __name__ == "__main__":
    _cfg = get_perplexity()
    api_key = _cfg["api_key"]
    api_url = _cfg["api_url"]
    model = _cfg["model"]

    llm_api = LLMPerplexity(api_key, api_url, model)

    response = llm_api.get_response(pr.prompt_obj["BasicInformation"]["Seccion1"], max_tokens=50)
    json_extract = LLMCommonTools.extract_json_from_brackets(response)

    biomass_data = json.loads(json_extract)

    for entry in biomass_data["Biomass"]:
        specie = entry["species"]
        common_name = entry["common_name"]
        raw_material = entry["raw_organic_material"]
        country = entry["main_country"]

        new_prompt = pr.prompt_obj["BasicInformation"]["Seccion2"] % specie
        # print(f"New Prompt: {new_prompt}")
        # print("-" * 30)
        print(f"Species: {specie}")
        print(f"Common Name: {common_name}")
        print(f"Raw Organic Material: {raw_material}")
        print(f"Main Country: {country}")
        print("-" * 30)
        response = llm_api.get_response(pr.prompt_obj["BasicInformation"]["Seccion2"] % specie, max_tokens=50)
        # print(f"New Response: {response}")
        json_extract_2 = LLMCommonTools.extract_json_from_brackets(response)
        biomass_data_s2 = json.loads(json_extract_2)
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
