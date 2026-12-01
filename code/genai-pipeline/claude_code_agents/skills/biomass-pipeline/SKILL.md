---
name: biomass-pipeline
description: Run the whole TransformarBioAI pipeline — generate, split, convert, review — and offer to upload the results as drafts. Use when the user asks to run the pipeline end to end.
argument-hint: "[model] [max-species]"
allowed-tools: Bash(python3 *) Read Glob Agent AskUserQuestion
---

# Complete pipeline

Model `$0` (default `Perplexity`), maximum species `$1` (default `1`).

You orchestrate from the main conversation, so you can ask the user for decisions;
stages run the project's tested Python code, and judgement is delegated to the
reviewer agents.

1. **Generate** — follow the `biomass-generate` skill (pre-flight, cost warning for
   `OpenAI_O3`, then `python3 run_pipeline.py generate ...`). Stop on failure.
2. **Split** — `python3 run_pipeline.py split output/analyses output/split`.
3. **Convert** — `python3 run_pipeline.py convert --input output/split --output output/converted`.
4. **Review** — launch the **quality-reviewer** and **reference-checker** agents in
   parallel on `output/converted/`.
5. **Summary** — one table per opportunity: contract status, content observations,
   verified vs unverifiable references. Recommend which records are worth a curator's
   time and which should be discarded.
6. **Upload?** — ask the user whether to load them as drafts. Only on a yes, read
   `.claude/skills/biomass-upload/SKILL.md` and follow its steps (target, dry run,
   confirmation, upload). That skill cannot be triggered automatically on purpose.

If any stage fails, stop and report: never continue silently. Progress after each stage
in one line.
