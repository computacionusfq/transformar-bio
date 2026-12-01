---
name: biomass-convert
description: Stage 3 of the TransformarBioAI pipeline — convert product files to the portal format, then review them. Use after biomass-split.
argument-hint: "[input-dir] [output-dir]"
allowed-tools: Bash(python3 *) Read Glob Agent
---

# Stage 3 — portal format

Input `$0` (default `output/split/`), output `$1` (default `output/converted/`).

1. Convert (needs the OpenAI key: an auxiliary model maps free text to the portal's
   catalogues):
   ```bash
   python3 run_pipeline.py convert --input <input> --output <output>
   ```
2. Delegate to the **quality-reviewer** agent on the output folder and relay its
   summary: how many files are ready for curation, need fixes or should be rejected.
