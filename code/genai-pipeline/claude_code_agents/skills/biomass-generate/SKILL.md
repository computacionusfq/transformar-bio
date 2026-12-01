---
name: biomass-generate
description: Stage 1 of the TransformarBioAI pipeline — ask a language model to analyse biomass species from data/input/biomass_db.xlsx. Use when the user wants to generate analyses for species.
argument-hint: "[model: Perplexity|OpenAI_O3|ChatGPT4|ChatGPT35|Claude] [max-species]"
allowed-tools: Bash(python3 *) Bash(test *) Read Glob
---

# Stage 1 — generate analyses

Model: `$0` (default `Perplexity`). Maximum species: `$1` (default `1`).

1. **Pre-flight.** Check, without ever printing secret values:
   ```bash
   test -f data/input/biomass_db.xlsx && echo "input: ok" || echo "input: MISSING data/input/biomass_db.xlsx"
   python3 -c "from dotenv import dotenv_values as d; v=d('.env'); print({k: bool(v.get(k)) for k in ('PERPLEXITY_API_KEY','OPENAI_API_KEY','CLAUDE_API_KEY')})"
   ```
   Stop if the input or the key for the chosen model is missing, and say what to add.
2. **Cost.** If the model is `OpenAI_O3`, warn that it is far more expensive per species
   than Perplexity and ask the user to confirm before continuing. Start with 1 species
   unless the user asked for more.
3. **Run** from the project root:
   ```bash
   python3 run_pipeline.py generate --model <model> --max-species <n>
   ```
4. **Report** the species processed, the files written under `output/analyses/` and any
   entries with errors (count lines with `"error": true`).
