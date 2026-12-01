# TransformarBioAI

> **Archived copy (Transformar.bio closure, 2026).** This is the Phase 2 pipeline as it
> stood at the end of the project, without git history, generated outputs or
> credentials, plus one fix (the month field of `annual_availability`) and a rebuilt
> Claude Code layer in [`claude_code_agents/`](claude_code_agents/). The portal it uploaded to no longer exists: to test the upload stage,
> restore the anonymized database in [`../../data/`](../../data/) and use
> `upload --dry-run`. Provenance and what was removed: [`../README.md`](../README.md).

Production pipeline that uses LLMs to analyze biomass species and publish structured transformation opportunities on the [Transformar.bio](https://transformar.bio) portal.

```
Excel Database --> LLM Analysis --> Product Splitting --> Format Conversion --> PostgreSQL --> Portal
```

![Pipeline Diagram](docs/pipeline_diagram.svg)

## Pipeline Overview

| Stage | Script | Input | Output |
|-------|--------|-------|--------|
| 1. Generate | `pipeline/biomass_generator.py` | `data/input/biomass_db.xlsx` | JSONL analysis per species |
| 2. Split | `pipeline/split_biomass_by_product.py` | JSONL directories | Individual product JSONL files |
| 3. Convert | `pipeline/format_converter.py` | Product JSONL files | Portal-ready JSON files |
| 4. Upload | `pipeline/orchestrate_json_upload.py` | JSON files | PostgreSQL records |

## Quick Start

### 1. Setup

```bash
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt

cp .env.example .env
# Edit .env with your API keys and database credentials
```

### 2. Run the Complete Pipeline

Using the unified entry point:

```bash
# Run all 4 stages at once
python3 run_pipeline.py all --model Perplexity --max-species 3

# Or run each stage individually:
python3 run_pipeline.py generate --model Perplexity --max-species 11
python3 run_pipeline.py split output/analyses/ output/split/
python3 run_pipeline.py convert --input output/split/ --output output/converted/
python3 run_pipeline.py upload --directory output/converted/
```

Or call the pipeline scripts directly:

```bash
python3 -m pipeline.biomass_generator --model Perplexity --max-species 11
python3 -m pipeline.split_biomass_by_product output/analyses/ output/split/
python3 -m pipeline.format_converter --input output/split/ --output output/converted/
python3 -m pipeline.orchestrate_json_upload --directory output/converted/
```

## Project Structure

```
TransformarBioAI/
├── run_pipeline.py              # Unified CLI entry point
├── config.py                    # Configuration (.env loader)
│
├── llm/                         # LLM infrastructure
│   ├── LLMInterface.py          #   Abstract base class
│   ├── LLMOpenAIGPT.py          #   OpenAI (GPT-3.5, GPT-4o, O1, O3)
│   ├── LLMPerplexity.py         #   Perplexity Sonar
│   ├── LLMClaude.py             #   Anthropic Claude
│   ├── LLMOllama.py             #   Ollama local models
│   ├── llm_factory.py           #   Factory pattern
│   └── LLMCommonTools.py        #   Shared utilities
│
├── pipeline/                    # Pipeline stages
│   ├── biomass_generator.py     #   Stage 1: Excel --> LLM analysis
│   ├── split_biomass_by_product.py  # Stage 2: Split by products
│   ├── format_converter.py      #   Stage 3: AI --> Bio format
│   ├── orchestrate_json_upload.py   # Stage 4: Upload orchestrator
│   └── json_to_postgres.py      #   Stage 4: Direct DB uploader
│
├── controllers/                 # Analysis controllers
│   ├── improved_main_controller.py  # 6-stage single-species controller
│   ├── biomass_orchestrator.py  #   Refactored orchestrator
│   ├── species_extractor.py     #   Species data extraction
│   ├── response_processor.py    #   LLM response processing
│   └── output_generator.py      #   CSV/JSONL output generation
│
├── prompts/                     # Prompt templates
│   ├── Prompts.py               #   Base prompts + categorical data
│   ├── Prompts_fewshot.py       #   Few-shot examples
│   └── Responses_Prompts.py     #   Pydantic response models
│
├── tools/                       # Utilities
│   └── LLMResultsPDFConverter.py    # JSONL --> PDF reports
│
├── data/
│   ├── input/                   # Input data
│   │   └── biomass_db.xlsx      #   Master species database
│   └── reference/               # Test/reference data
│       ├── format_transformarAI/    # Sample AI format files
│       ├── format_transformarBio/   # Sample Bio format files
│       ├── format_transformarBio_test/ # Test upload files
│       ├── transfomar_bio/      #   Portal samples
│       └── test_small/          #   Small test set (3 files)
│
├── docs/                        # Documentation
│   ├── pipeline_diagram.svg
│   ├── SETUP.md
│   ├── MIGRATION_GUIDE.md
│   └── CLEANUP_PLAN.md
│
├── output/                      # Generated output (gitignored)
├── .env.example
├── requirements.txt
├── CLAUDE.md
└── README.md
```

## Supported LLM Providers

| Provider | Models | Notes |
|----------|--------|-------|
| Perplexity | Sonar | Recommended default, cost-effective |
| OpenAI | GPT-3.5, GPT-4o, O1, O3 | O3 is expensive (~$5-10/species) |
| Claude | Claude 3.5 Sonnet | Alternative high-quality option |
| Ollama | Llama, Mixtral, Qwen | Local models, no API key needed |

## Configuration

Edit `.env` with your credentials:

```bash
# LLM API Keys (at least one required)
OPENAI_API_KEY=your_key_here
PERPLEXITY_API_KEY=your_key_here
CLAUDE_API_KEY=your_key_here

# PostgreSQL (required for Stage 4)
POSTGRES_HOST=localhost
POSTGRES_DATABASE=biomassdb
POSTGRES_USER=your_db_user
POSTGRES_PASSWORD=your_password
POSTGRES_PORT=5432
DEFAULT_USER_EMAIL=transformarai@example.invalid
DEFAULT_TRANSFORMATION_STATUS=DRAFT
```

## Six-Stage Analysis Framework

Each species is evaluated across six categories:

1. **BasicInformation** - Species identification, taxonomy, TRL assessment
2. **TransformationProcess** - Processing methods, resulting products, patents
3. **Scalability** - Technical feasibility, economics, logistics, equipment
4. **SustainableDevelopment** - Environmental impact, SDG contributions
5. **MarketPotential** - Market analysis, cost structure, investors
6. **OtherConsiderations** - Regulatory requirements, community involvement

## Programmatic Usage

```python
from llm.llm_factory import LLMFactory

# Create LLM instance
llm = LLMFactory.create_llm("perplexity", "sonar")
response = llm.get_response("Your prompt", max_tokens=150)

# Single-species analysis
from controllers.improved_main_controller import ImprovedBiomassController
controller = ImprovedBiomassController(model_name="Perplexity")
controller.run_analysis()
```

## License

Funded by the Inter-American Development Bank (BID), built by USFQ.

## Contact

- Portal: https://transformar.bio
- Email: transformarai@example.invalid
