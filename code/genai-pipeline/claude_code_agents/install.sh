#!/usr/bin/env bash
# Installs the TransformarBioAI Claude Code layer (skills, review agents, tools,
# safety hook, settings) into a project's .claude/ folder.
#
#   ./claude_code_agents/install.sh            # into the pipeline itself (parent folder)
#   ./claude_code_agents/install.sh <dir>      # into another checkout of the pipeline
#   ./claude_code_agents/install.sh <dir> --force   # overwrite agents, skills, tools, hook
#
# Never writes .env, CLAUDE.md or settings.local.json. An existing
# .claude/settings.json is left untouched: merge the hook by hand (see README).
set -euo pipefail
SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET="${1:-$(dirname "$SRC")}"
FORCE="${2:-}"
[ -f "$TARGET/run_pipeline.py" ] || { echo "✗ $TARGET does not look like the TransformarBioAI pipeline (no run_pipeline.py)" >&2; exit 1; }
C="$TARGET/.claude"
mkdir -p "$C/agents" "$C/skills" "$C/tools" "$C/hooks"

copy() {  # copy unless present (or --force)
  if [ -e "$2" ] && [ "$FORCE" != "--force" ]; then echo "  = $(basename "$2") (kept; --force to overwrite)"; else cp "$1" "$2"; echo "  + ${2#$TARGET/}"; fi
}
for f in "$SRC"/agents/*.md; do copy "$f" "$C/agents/$(basename "$f")"; done
for d in "$SRC"/skills/*/; do n="$(basename "$d")"; mkdir -p "$C/skills/$n"; copy "$d/SKILL.md" "$C/skills/$n/SKILL.md"; done
for f in "$SRC"/tools/*.py; do copy "$f" "$C/tools/$(basename "$f")"; done
copy "$SRC/hooks/guard.sh" "$C/hooks/guard.sh"; chmod +x "$C/hooks/guard.sh"
if [ -e "$C/settings.json" ]; then
  echo "  = settings.json exists — add the PreToolUse hook from $SRC/settings.json by hand"
else
  cp "$SRC/settings.json" "$C/settings.json"; echo "  + .claude/settings.json"
fi
mkdir -p "$TARGET/output/analyses" "$TARGET/output/split" "$TARGET/output/converted"
cat <<MSG

✓ Installed in $C
Next:
  1. pip install -r requirements.txt   (and: cp .env.example .env, then add your keys)
  2. Open Claude Code in $TARGET and accept the workspace trust prompt
  3. /biomass-pipeline Perplexity 1
MSG
