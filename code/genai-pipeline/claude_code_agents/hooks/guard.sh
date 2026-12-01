#!/usr/bin/env bash
# PreToolUse guard for Bash commands in the TransformarBioAI pipeline.
#   1. No destructive SQL (DROP, TRUNCATE, DELETE FROM, ALTER ... DROP).
#   2. No real upload without the confirmation marker the biomass-upload skill
#      adds after the user says yes; dry runs always pass.
#   3. No printing of secrets: .env contents, API keys, database password.
# Exit code 2 blocks the command and shows the reason to Claude.
set -u
CMD="$(python3 -c 'import json,sys; print(json.load(sys.stdin).get("tool_input",{}).get("command",""))' 2>/dev/null)"
[ -z "$CMD" ] && exit 0

block() { echo "BLOCKED by .claude/hooks/guard.sh: $1" >&2; exit 2; }

if printf '%s' "$CMD" | grep -qiE '(DROP[[:space:]]+(TABLE|DATABASE|SCHEMA)|TRUNCATE[[:space:]]|DELETE[[:space:]]+FROM|ALTER[[:space:]]+TABLE[^;]*DROP)'; then
  block "destructive SQL is not allowed in this project. Uploads only insert DRAFT records."
fi

if printf '%s' "$CMD" | grep -qE 'run_pipeline\.py[[:space:]]+upload|orchestrate_json_upload|json_to_postgres'; then
  if ! printf '%s' "$CMD" | grep -qE -- '--dry-run' && ! printf '%s' "$CMD" | grep -qE '(^|[[:space:];&])BIOMASS_UPLOAD_CONFIRMED=1[[:space:]]'; then
    block "uploads need a --dry-run first and the user's explicit confirmation (see the biomass-upload skill)."
  fi
fi

if printf '%s' "$CMD" | grep -qE '(cat|less|more|head|tail|bat|strings|grep|awk|sed)[^|;&]*(^|[[:space:]/])\.env([[:space:]]|$)' \
   || printf '%s' "$CMD" | grep -qE '(echo|printf)[^|;&]*\$\{?[A-Z_]*(API_KEY|PASSWORD|SECRET|TOKEN)' \
   || printf '%s' "$CMD" | grep -qE '(^|[;&|[:space:]])(env|printenv|set)[[:space:]]*($|[;&|])'; then
  block "this command could print secrets. Check whether a variable is set without showing it, e.g. python3 -c \"from dotenv import dotenv_values as d; print(bool(d('.env').get('OPENAI_API_KEY')))\""
fi

exit 0
