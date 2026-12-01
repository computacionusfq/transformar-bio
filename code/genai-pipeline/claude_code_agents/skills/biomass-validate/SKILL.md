---
name: biomass-validate
description: Review converted opportunities — portal contract, content coherence and references. Use when the user asks to validate or review pipeline outputs.
argument-hint: "[directory]"
allowed-tools: Bash(python3 *) Read Glob Agent
---

# Review outputs

Folder: `$0` (default `output/converted/`).

Launch the **quality-reviewer** and **reference-checker** agents on the folder, in
parallel. Then give the user one combined table — one row per opportunity with
contract status, content observations and verified/unverified references — followed by
what must be fixed before a curator sees each record. Never present a record as ready
to publish: publication is a curator's decision.
