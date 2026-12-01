# TransformarBioAI - Environment Setup Guide

## Quick Start

### 1. Virtual Environment Setup (First Time Only)

```bash
# Create virtual environment
python3 -m venv venv

# Activate environment
source venv/bin/activate

# Install dependencies
pip install -r requirements.txt

# Install additional Excel support
pip install openpyxl xlrd
```

### 2. Daily Usage

```bash
# Activate environment (run this each time you start working)
source venv/bin/activate
```

### 3. Test the Setup

```bash
# Quick test with one species
python3 run_pipeline.py generate --model Perplexity --max-species 1
```

## Environment Configuration

### Required Files
- `.env` - Contains API keys (copy from `.env.example`)
- `data/input/biomass_db.xlsx` - Excel database with species data

### API Keys Setup
Copy `.env.example` to `.env` and add your API keys:
```bash
cp .env.example .env
# Edit .env with your actual API keys
```

## Usage Examples

### Unified Pipeline Entry Point

```bash
# Run all 4 stages at once
python3 run_pipeline.py all --model Perplexity --max-species 3

# Or run each stage individually
python3 run_pipeline.py generate --model Perplexity --max-species 5
python3 run_pipeline.py split output/analyses/ output/split/
python3 run_pipeline.py convert --input output/split/ --output output/converted/
python3 run_pipeline.py upload --directory output/converted/

# Direct script execution
python3 -m pipeline.biomass_generator --model Perplexity --max-species 5

# Get help
python3 run_pipeline.py --help
```

## Available LLM Models

- **Perplexity** (Sonar) - Fast, good quality, recommended for testing
- **OpenAI** (GPT-3.5, GPT-4o, O1, O3) - O3 is expensive (~$5-10/species)
- **Claude** (Claude 3.5 Sonnet) - Alternative high-quality option
- **Ollama** (Llama, Mixtral, Qwen) - Local models, no API key needed

## Database Structure

The `data/input/biomass_db.xlsx` file should contain:
- **species** - Scientific name (e.g., "Myrciaria dubia")
- **common_name** - Common name (e.g., "Camu-camu")
- **raw_organic_material** - Material type (e.g., "Fruit pulp")
- **main_country** - Primary location (e.g., "Peru")
- **trl_eu_0** - Technology Readiness Level (e.g., "TRL-5")

## Output Structure

```
output/
├── analyses/                # Stage 1: LLM analysis per species
│   ├── species_Myrciaria_dubia/
│   │   ├── Responses_Model_TIMESTAMP.csv
│   │   └── Responses_Model_TIMESTAMP.jsonl
│   └── species_Theobroma_grandiflorum/
│       └── ...
├── split/                   # Stage 2: Individual product files
└── converted/               # Stage 3: Portal-ready JSON files
```

## Troubleshooting

### Common Issues

1. **Module not found errors**
   ```bash
   # Make sure virtual environment is activated
   source venv/bin/activate
   ```

2. **API key errors**
   ```bash
   # Check your .env file has the correct API keys
   cat .env
   ```

3. **Excel file not found**
   ```bash
   # Check the database exists
   ls -la data/input/biomass_db.xlsx
   ```

### Performance Tips

- Use **Perplexity** for development and testing (fastest)
- Use **GPT-4o** for production runs (good balance)
- Use **O3** only for critical analyses (expensive)
- Process in small batches first to test (--max-species 3)
- Monitor API usage and costs

### Memory Management

- For large databases, use smaller batch sizes: `--batch-size 3`
- Process limited species first: `--max-species 20`
- Monitor system resources during processing

## Development

### Adding New Features

1. Activate environment: `source venv/bin/activate`
2. Make changes to code
3. Test: `python3 run_pipeline.py generate --max-species 1`
4. Update this documentation as needed

### Dependencies

To add new dependencies:
```bash
source venv/bin/activate
pip install new-package
pip freeze > requirements.txt
```

## Support

- Check `CLAUDE.md` for project-specific documentation
- Review logs in output directories for detailed error information
- Use `--help` flags for command-line help