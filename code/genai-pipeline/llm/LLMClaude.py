from llm import LLMInterface
import anthropic
from config import get_claude
#import Prompts as pr
from prompts import Prompts_fewshot as pr
import json
from llm import LLMCommonTools
from typing import Union, Dict, Any

class LLMClaude(LLMInterface.LLMInterface):
    def _send_request(self, prompt: str, max_tokens: int = 4096, temperature: float = 0.7, response_format: str = None, timeout: int = 240):
        try:
            self._validate_parameters(prompt, max_tokens, temperature, timeout)
            
            client = anthropic.Anthropic(
                api_key=self.api_key,
                timeout=timeout
            )
            
            message = client.messages.create(
                model=self.model,
                system="You are a professional that works in biology and industry making "
                       "transformations with that biomass and you return the answers in JSON format.",
                max_tokens=max_tokens,
                temperature=temperature,
                messages=[{"role": "user", "content": prompt}]
            )
            return message
            
        except Exception as e:
            return self._handle_api_error(e, f"Claude API request ({self.model})")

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
                
                # Extract text from Claude's response format
                if hasattr(api_response, 'content') and api_response.content:
                    if hasattr(api_response.content[0], 'text'):
                        response_text = api_response.content[0].text.strip()
                    else:
                        if attempt < max_retries - 1:
                            self.logger.warning(f"No text content in Claude API response, retrying in {retry_delay}s...")
                            import time
                            time.sleep(retry_delay)
                            continue
                        raise ValueError("No text content in Claude API response")
                else:
                    if attempt < max_retries - 1:
                        self.logger.warning(f"Invalid response format from Claude API (attempt {attempt + 1}/{max_retries}), retrying in {retry_delay}s...")
                        import time
                        time.sleep(retry_delay)
                        continue
                    raise ValueError("Invalid response format from Claude API")
                
                if not response_text:
                    if attempt < max_retries - 1:
                        self.logger.warning(f"Empty response from Claude API (attempt {attempt + 1}/{max_retries}), retrying in {retry_delay}s...")
                        import time
                        time.sleep(retry_delay)
                        continue
                    raise ValueError("Empty response from Claude API")
                
                self.logger.info(f"{self.model} response: {response_text[:100]}...")
                return response_text
                
            except Exception as e:
                if attempt < max_retries - 1:
                    # For retryable errors, log warning and retry
                    if "Empty response" in str(e) or "Invalid response format" in str(e) or "No text content" in str(e):
                        self.logger.warning(f"Retryable error on attempt {attempt + 1}/{max_retries}: {str(e)}")
                        import time
                        time.sleep(retry_delay)
                        continue
                
                # Final attempt or non-retryable error
                error_info = self._handle_api_error(e, f"Claude response processing ({self.model})")
                raise RuntimeError(f"Failed to get response: {error_info['error_message']}")


if __name__ == "__main__":
    _cfg = get_claude()
    api_key = _cfg["api_key"]
    api_url = _cfg["api_url"]
    model = _cfg["model"]

    llm_api = LLMClaude(api_key, api_url, model)

    response = llm_api.get_response(pr.prompt_obj["BasicInformation"]["Seccion1"], max_tokens=1024)
    json_extract = LLMCommonTools.extract_json_from_brackets(response)

    biomass_data = json.loads(json_extract)

    for entry in biomass_data["Biomass"]:
        specie = entry["species"]
        common_name = entry["common_name"]
        raw_material = entry["raw_organic_material"]
        country = entry["main_country"]

        print(f"Species: {specie}")
        print(f"Common Name: {common_name}")
        print(f"Raw Organic Material: {raw_material}")
        print(f"Main Country: {country}")
        print("-" * 30)
        response = llm_api.get_response(pr.prompt_obj["BasicInformation"]["Seccion2"] % specie, max_tokens=1024)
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