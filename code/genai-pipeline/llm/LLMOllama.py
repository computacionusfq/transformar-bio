from httpx import stream

from llm import LLMInterface
import requests
import json
from config import get_ollama_llama, get_ollama_mixtral, get_ollama_qwen
#import Prompts as pr
from prompts import Prompts_fewshot as pr
from llm import LLMCommonTools
from prompts.Prompts import prompt_obj


class LLMOllama(LLMInterface.LLMInterface):
    def _send_request(self, prompt: str, max_tokens: int = 4096, temperature: float = 0.7, response_format: str = None, timeout: int = 240):
        try:
            self._validate_parameters(prompt, max_tokens, temperature, timeout)
            
            data = {
                "model": self.model,
                "prompt": prompt,
                "stream": False,
                "format": "json",
                "context": [],
                "options": {
                    "temperature": temperature,
                    "num_predict": max_tokens
                }
            }
            
            response = requests.post(self.api_url, json=data, timeout=timeout)
            response.raise_for_status()  # Raises exception for bad status codes
            
            # Process Ollama's streaming-like response format
            str_response = response.content.decode('utf-8').replace('\n', ',').rstrip(',')
            response_data = f"[{str_response}]"
            return response_data
            
        except requests.exceptions.RequestException as e:
            return self._handle_api_error(e, f"Ollama API request ({self.model})")
        except Exception as e:
            return self._handle_api_error(e, f"Ollama request processing ({self.model})")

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
                
                # Process the raw api_response
                try:
                    response_obj = json.loads(api_response)
                except json.JSONDecodeError as e:
                    if attempt < max_retries - 1:
                        self.logger.warning(f"Failed to parse JSON from Ollama API (attempt {attempt + 1}/{max_retries}), retrying in {retry_delay}s...")
                        import time
                        time.sleep(retry_delay)
                        continue
                    raise e
                
                processed_response = ''
                
                for response_chunk in response_obj:
                    if not isinstance(response_chunk, dict):
                        continue
                        
                    if response_chunk.get("done") is False:
                        processed_response += response_chunk.get("response", "")
                    else:
                        processed_response += response_chunk.get("response", "")
                        break
                
                if not processed_response:
                    if attempt < max_retries - 1:
                        self.logger.warning(f"Empty response from Ollama API (attempt {attempt + 1}/{max_retries}), retrying in {retry_delay}s...")
                        import time
                        time.sleep(retry_delay)
                        continue
                    raise ValueError("Empty response from Ollama API")
                
                self.logger.info(f"{self.model} response: {processed_response[:100]}...")
                return processed_response
                
            except json.JSONDecodeError as e:
                if attempt < max_retries - 1:
                    self.logger.warning(f"JSON parsing error on attempt {attempt + 1}/{max_retries}: {str(e)}")
                    import time
                    time.sleep(retry_delay)
                    continue
                error_info = self._handle_api_error(e, f"Ollama JSON parsing ({self.model})")
                raise RuntimeError(f"Failed to parse response: {error_info['error_message']}")
            except Exception as e:
                if attempt < max_retries - 1:
                    # For retryable errors, log warning and retry
                    if "Empty response" in str(e) or "Failed to parse JSON" in str(e):
                        self.logger.warning(f"Retryable error on attempt {attempt + 1}/{max_retries}: {str(e)}")
                        import time
                        time.sleep(retry_delay)
                        continue
                
                # Final attempt or non-retryable error
                error_info = self._handle_api_error(e, f"Ollama response processing ({self.model})")
                raise RuntimeError(f"Failed to get response: {error_info['error_message']}")

if __name__ == "__main__":
    # Change to get_ollama_llama() or get_ollama_qwen() as needed
    _cfg = get_ollama_mixtral()
    api_key = _cfg["api_key"]
    api_url = _cfg["api_url"]
    model = _cfg["model"]

    llm_api = LLMOllama(api_key, api_url, model)

    response = llm_api.get_response(pr.prompt_obj["BasicInformation"]["Seccion1"], max_tokens=50)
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