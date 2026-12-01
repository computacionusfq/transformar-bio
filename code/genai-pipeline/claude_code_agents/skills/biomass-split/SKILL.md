---
name: biomass-split
description: Stage 2 of the TransformarBioAI pipeline — split each species analysis into one file per product (one opportunity each). Use after biomass-generate.
argument-hint: "[input-dir] [output-dir]"
allowed-tools: Bash(python3 *) Read Glob
---

# Stage 2 — one opportunity per product

Input `$0` (default `output/analyses/`), output `$1` (default `output/split/`).

```bash
python3 run_pipeline.py split <input> <output>
```

Report how many products were found per species and list the files written. If a
species produced no product, say so: it usually means its analysis has errors.
