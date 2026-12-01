# CLAUDE.md

## Development Commands

### Setup
```bash
pip install -r requirements.txt
cp .env.example .env  # Then edit with your API keys
```

### Complete Pipeline
```bash
# All stages via unified entry point
python3 run_pipeline.py all --model Perplexity --max-species 11

# Or individual stages
python3 run_pipeline.py generate --model Perplexity --max-species 11
python3 run_pipeline.py split output/analyses/ output/split/
python3 run_pipeline.py convert --input output/split/ --output output/converted/
python3 run_pipeline.py upload --directory output/converted/
```

### Direct script execution
```bash
python3 -m pipeline.biomass_generator --model Perplexity --max-species 11
python3 -m pipeline.split_biomass_by_product output/analyses/ output/split/
python3 -m pipeline.format_converter --input output/split/ --output output/converted/
python3 -m pipeline.orchestrate_json_upload --directory output/converted/
```

## Project Structure

```
TransformarBioAI/
├── run_pipeline.py          # Unified CLI entry point
├── config.py                # Configuration (.env loader)
├── llm/                     # LLM infrastructure (interface, providers, factory)
├── pipeline/                # Pipeline stages (generate, split, convert, upload)
├── controllers/             # Analysis controllers (6-stage orchestration)
├── prompts/                 # Prompt templates and response models
├── tools/                   # Utilities (PDF converter)
├── data/input/              # Input: biomass_db.xlsx
├── data/reference/          # Test/reference format files
├── docs/                    # Documentation, pipeline diagram
└── output/                  # All generated output (gitignored)
```

## Architecture

### Data Pipeline
```
data/input/biomass_db.xlsx --> Stage 1 (generate) --> Stage 2 (split) --> Stage 3 (convert) --> Stage 4 (upload) --> Transformar.bio Portal
```

### Packages

**llm/** - LLM provider implementations
- `LLMInterface.py` - Abstract base class (`get_response()`, JSON extraction)
- `LLMOpenAIGPT.py` / `LLMPerplexity.py` / `LLMClaude.py` / `LLMOllama.py` - Providers
- `llm_factory.py` - Factory pattern for provider-agnostic LLM creation
- `LLMCommonTools.py` - Shared logging and JSON utilities

**pipeline/** - The 4 pipeline stages
- `biomass_generator.py` - Stage 1: Reads Excel, runs batch LLM analysis per species
- `split_biomass_by_product.py` - Stage 2: Splits species into individual product files
- `format_converter.py` - Stage 3: AI <-> Bio format conversion with categorical mappings
- `orchestrate_json_upload.py` / `json_to_postgres.py` - Stage 4: PostgreSQL upload

**controllers/** - Analysis orchestration
- `improved_main_controller.py` - 6-stage single-species analysis (main workhorse)
- `biomass_orchestrator.py` - Refactored version with separated components
- `species_extractor.py` / `response_processor.py` / `output_generator.py` - Components

**prompts/** - Prompt templates
- `Prompts.py` - Base prompt templates + categorical data mappings
- `Prompts_fewshot.py` - Few-shot examples for enhanced LLM responses
- `Responses_Prompts.py` - Pydantic response structure models

**tools/** - Utilities
- `LLMResultsPDFConverter.py` - JSONL to professional PDF reports

## Key Import Patterns

```python
# LLM usage
from llm.llm_factory import LLMFactory
llm = LLMFactory.create_llm('perplexity', 'sonar')

# Controller usage
from controllers.improved_main_controller import ImprovedBiomassController

# Prompts
from prompts import Prompts_fewshot as pr
from prompts.Prompts import categorical_data
```

## Six-Stage Analysis Framework

1. **BasicInformation** (Seccion1-2) - Species ID, taxonomy, TRL
2. **TransformationProcess** (Seccion1-3) - Processing methods, products, patents
3. **Scalability** (Seccion1-5) - Technical/economic/logistical feasibility
4. **SustainableDevelopment** (Seccion1-2) - Environmental impact, SDGs
5. **MarketPotential** (Seccion1-3) - Market analysis, costs, investors
6. **OtherConsiderations** (Seccion1-2) - Regulatory, community, quality

## Environment Variables (.env)

```bash
# LLM API Keys (at least one required)
OPENAI_API_KEY=your_key
CLAUDE_API_KEY=your_key
PERPLEXITY_API_KEY=your_key

# Optional: API URL overrides (defaults shown)
OPENAI_API_URL=https://api.openai.com/v1/chat/completions
CLAUDE_API_URL=https://api.anthropic.com/v1/messages
PERPLEXITY_API_URL=https://api.perplexity.ai
OLLAMA_API_URL=http://localhost:11434

# PostgreSQL (required for Stage 4)
POSTGRES_HOST=localhost
POSTGRES_DATABASE=biomassdb
POSTGRES_USER=your_db_user
POSTGRES_PASSWORD=your_password
POSTGRES_PORT=5432
DEFAULT_USER_EMAIL=transformarai@example.invalid
DEFAULT_TRANSFORMATION_STATUS=DRAFT

# Optional: Logging configuration
LOG_LEVEL=INFO
LOG_FILE=logs/transformar.app.log
LOG_MAX_BYTES=2000000
LOG_BACKUP_COUNT=20
```

## Key Data Paths

| Path | Purpose |
|------|---------|
| `data/input/biomass_db.xlsx` | Master species database (Excel) |
| `data/reference/format_transformarAI/` | Sample AI format JSONL files |
| `data/reference/format_transformarBio/` | Sample Bio format JSON files |
| `data/reference/format_transformarBio_test/` | Test files for upload validation |
| `data/reference/transfomar_bio/` | Portal sample files |
| `data/reference/test_small/` | Small test set (3 JSON files) for quick validation |
| `output/analyses/` | Stage 1 output (gitignored) |
| `output/split/` | Stage 2 output (gitignored) |
| `output/converted/` | Stage 3 output (gitignored) |

## Format Conversion Mappings

- `BasicInformation` --> `basic_information`
- `TransformationProcess` --> `transformation_process`
- `Scalability` --> `scalability`
- `SustainableDevelopment` --> `sustainability`
- `MarketPotential` --> `market`
- `OtherConsiderations` --> `regulations`
- Country names --> IDs, TRL levels --> IDs, SDG goals --> IDs

## Important Warnings

- **OpenAI O3** is ~$5-10/species (32x GPT-4o). Test small first.
- **Perplexity Sonar** is recommended for development.
- **Never commit API keys** - use `.env` only.
- **Rate limits**: OpenAI 3,500 RPM, Perplexity 50 req/10s.
- **Backup database** before bulk uploads. Use DRAFT status for testing.
- All scripts must be run from the **project root directory**.
