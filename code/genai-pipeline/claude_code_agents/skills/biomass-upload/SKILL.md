---
name: biomass-upload
description: Stage 4 of the TransformarBioAI pipeline — load converted opportunities into a portal database as DRAFTS for curation. Always dry-runs first and asks for explicit confirmation.
argument-hint: "[directory]"
allowed-tools: Bash(python3 *) Read Glob AskUserQuestion
disable-model-invocation: true
---

# Stage 4 — upload as drafts

Folder: `$0` (default `output/converted/`). This writes to a database: follow every step.

1. **Target.** Show which database will receive the drafts — host and database name
   only, never the password:
   ```bash
   python3 -c "from dotenv import dotenv_values as d; v=d('.env'); print(v.get('POSTGRES_HOST'), v.get('POSTGRES_DATABASE'), 'status:', v.get('DEFAULT_TRANSFORMATION_STATUS','DRAFT'))"
   ```
   The original portal no longer exists. For tests, restore the anonymized copy from
   the archive repository (`data/transformar-bio.sql`) in a local PostgreSQL and point
   `.env` to it.
2. **Dry run** — validates without writing:
   ```bash
   python3 run_pipeline.py upload --directory <folder> --dry-run
   ```
3. **Ask** the user with AskUserQuestion, showing the number of files, the target and the
   status (DRAFT). If the quality or reference review found errors, say so in the
   question. Continue only on an explicit yes.
4. **Upload.** The safety hook only lets the real upload through with the confirmation
   marker:
   ```bash
   BIOMASS_UPLOAD_CONFIRMED=1 python3 run_pipeline.py upload --directory <folder>
   ```
5. **Report** the records created. They are drafts: a curator must review each one in
   the portal before anything is published.
