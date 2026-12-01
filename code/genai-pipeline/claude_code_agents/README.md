# Claude Code layer for TransformarBioAI

Skills, review agents, deterministic checks and a safety hook that let
[Claude Code](https://docs.claude.com/en/docs/claude-code) run the pipeline,
**review its output the way a curator would need it reviewed**, and load the result
into a portal database as drafts — only after a person says yes.

```
/biomass-pipeline  (main conversation: orchestrates, asks the user)
   │
   ├─ python3 run_pipeline.py generate | split | convert      ← the tested Python code
   │
   ├─ quality-reviewer agent ── tools/check_portal_format.py  ← portal contract + judgement
   ├─ reference-checker agent ─ tools/check_references.py     ← CrossRef verification
   │
   └─ (user confirms) ── python3 run_pipeline.py upload       ← DRAFT records, guarded by hooks/guard.sh
```

## Install

```bash
./claude_code_agents/install.sh            # into this pipeline (creates .claude/)
./claude_code_agents/install.sh <dir>      # into another checkout; add --force to overwrite
pip install -r requirements.txt && cp .env.example .env   # then add your keys
claude                                     # accept the workspace trust prompt
> /biomass-pipeline Perplexity 1
```

The installer never writes `.env`, `CLAUDE.md` or `settings.local.json`, and keeps an
existing `.claude/settings.json` (merge the `PreToolUse` hook by hand in that case).

## Commands

| Command | What it does |
|---|---|
| `/biomass-pipeline [model] [n]` | Generate → split → convert → review, then offer the upload |
| `/biomass-generate [model] [n]` | Stage 1, with pre-flight and a cost warning for `OpenAI_O3` |
| `/biomass-split [in] [out]` | Stage 2 |
| `/biomass-convert [in] [out]` | Stage 3, followed by the quality review |
| `/biomass-validate [dir]` | Contract, content and reference review of converted files |
| `/biomass-upload [dir]` | Stage 4: target, dry run, explicit confirmation, upload as DRAFT. Never triggered automatically |

Models: `Perplexity` (default), `OpenAI_O3`, `ChatGPT4`, `ChatGPT35`, `Claude`.

## The checks

**`tools/check_portal_format.py`** validates converted opportunities against the
contract the portal itself enforced: the Joi schemas of its contribution form
(recovered frontend, `TransformationFormLogic.jsx`) and the catalogue sizes of its
database (`data/` of the archive). It reports `ERROR` for what the portal would not
accept — wrong types, over-long texts, answers other than `yes`/`no`/`idk`, ids out of
range, malformed evidence — and `WARN` for converter defaults presented as data
(all-year availability, biome 5, SDGs 12 and 13, location 1) and missing evidence.

**`tools/check_references.py`** looks every DOI up in CrossRef. If the evidence
declares authors (APA style, as the models write it), they must match the registered
ones; otherwise the registered title is compared with the description and doubtful
cases are left as `REVIEW` for the agent to judge. URLs without a DOI are requested.

Both use only the standard library and never modify files.

## What they found in the Phase 2 output

Run on the 41 opportunities of the production run of September 2025 (OpenAI o3):

- **41 of 41 break the portal contract.** In every record `common_names` and
  `developed_technologies` are text instead of lists and `waste_management` is a list
  instead of text; in most, `market_analysis` and `structure_costs_analysis` are
  objects, `max_value` is text and several descriptions exceed the form's limits. A
  curator could not have edited them in the portal without first fixing them.
- **No reference could be verified.** In a sample of 30 evidences with a DOI, 19 DOIs
  exist but belong to unrelated articles by other authors and 11 do not exist.
  Control: human-curated references from the published catalogue come out `OK` or
  `REVIEW`, never `MISMATCH`.
- **Every record carried the converter's default availability** ("365 days"); see the
  fix below.

## Differences from the original experiment

The first version of this folder (March 2026, never committed to the project
repository) made each agent re-implement a pipeline stage in natural language: the
analyser issued 17–18 `curl` calls per species, the converter carried "250 countries"
of mappings in its prompt, the uploader wrote SQL. That duplicated the Python code,
could drift from it, was expensive and was not reproducible. This version:

| Before | Now |
|---|---|
| Four agents emulating generate / split / convert / upload | The stages run `run_pipeline.py`, the code that was tested and evaluated |
| Orchestrator subagent asking the user for upload confirmation | Orchestration in the `/biomass-pipeline` skill, in the main conversation, where Claude can ask the user |
| Quality review checking a format the portal did not use (`unsure`, fixed currency) | Validation against the portal's own form contract and catalogues |
| No reference verification (the main failure found by the specialists) | `reference-checker` agent with CrossRef lookup |
| Hook blocking only `DROP`/`DELETE`; a `Stop` hook that called a model each turn | Hook that also blocks un-confirmed uploads and commands that would print secrets; no per-turn model hook |
| Real database user and institutional e-mail in the installer and docs | Placeholders; `.env` is never read into the conversation |
| `$schema` URL, `Read(*)` rule and manual install commands that did not work | Valid settings for current Claude Code; installer tested |

The pipeline's own converter received one fix with this work: `annual_availability`
is now the portal's 12-bit month field (January = most significant bit) built from the
months the models list, instead of a number of days. The other contract errors above
are reported, not silently repaired: fixing the converter's field types is the next
step for anyone who resumes the pipeline.
