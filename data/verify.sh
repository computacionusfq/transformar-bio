#!/usr/bin/env bash
# Verifies the anonymized database backup in this folder:
#
#   1. integrity     the files match SHA256SUMS
#   2. restoration   transformar-bio.sql restores cleanly into an empty database
#   3. row counts    every table has the rows listed in row-counts.csv
#   4. dictionary    every table, view, column and function carries a description
#   5. anonymity     no e-mail address outside example.invalid, no gravatar links
#
# Usage: bash data/verify.sh
# Needs PostgreSQL 14+ client tools and a server reachable through the usual
# PG* environment variables (PGHOST, PGUSER, PGPASSWORD…). It creates a temporary
# database and drops it at the end. The CI workflow .github/workflows/data.yml runs it.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"
DB="verify_transformar_$$"
trap 'dropdb --if-exists "$DB" >/dev/null 2>&1 || true' EXIT
fail() { echo "✗ $*" >&2; exit 1; }

if command -v sha256sum >/dev/null; then sha256sum --quiet -c SHA256SUMS; else shasum -a 256 --quiet -c SHA256SUMS; fi \
  || fail "the files do not match SHA256SUMS"
echo "✓ integrity: $(wc -l < SHA256SUMS | tr -d ' ') files match SHA256SUMS"

createdb "$DB"
psql -X -q -v ON_ERROR_STOP=1 -d "$DB" -f transformar-bio.sql > /dev/null || fail "transformar-bio.sql does not restore cleanly"
echo "✓ restoration: transformar-bio.sql restores into an empty database without errors"

restored="$(tail -n +2 row-counts.csv | cut -d, -f1 | while read -r t; do
  psql -X -At -F, -d "$DB" -c "select '$t', count(*) from public.\"$t\""; done)"
expected="$(tail -n +2 row-counts.csv)"
[ "$restored" = "$expected" ] || { diff <(echo "$expected") <(echo "$restored") >&2; fail "row counts differ from row-counts.csv"; }
tables_db="$(psql -X -At -d "$DB" -c "select count(*) from pg_tables where schemaname = 'public'")"
[ "$tables_db" = "$(tail -n +2 row-counts.csv | wc -l | tr -d ' ')" ] || fail "row-counts.csv does not list every table"
echo "✓ row counts: $tables_db tables, $(echo "$expected" | awk -F, '{s+=$2} END {print s}') rows, as in row-counts.csv"

missing="$(psql -X -At -d "$DB" <<'SQL'
select 'relation ' || c.relname from pg_class c join pg_namespace n on n.oid = c.relnamespace
 where n.nspname = 'public' and c.relkind in ('r', 'v') and obj_description(c.oid, 'pg_class') is null
union all
select 'column ' || c.relname || '.' || a.attname from pg_class c join pg_namespace n on n.oid = c.relnamespace
  join pg_attribute a on a.attrelid = c.oid and a.attnum > 0 and not a.attisdropped
 where n.nspname = 'public' and c.relkind in ('r', 'v') and col_description(c.oid, a.attnum) is null
union all
select 'function ' || p.proname from pg_proc p join pg_namespace n on n.oid = p.pronamespace
 where n.nspname = 'public' and obj_description(p.oid, 'pg_proc') is null
order by 1;
SQL
)"
[ -z "$missing" ] || { echo "$missing" | sed 's/^/    /' >&2; fail "$(echo "$missing" | wc -l | tr -d ' ') objects lack a description"; }
described="$(psql -X -At -d "$DB" -c "select (select count(*) from pg_class c join pg_namespace n on n.oid = c.relnamespace where n.nspname = 'public' and c.relkind in ('r','v')) || ' tables and views, ' || (select count(*) from pg_attribute a join pg_class c on c.oid = a.attrelid join pg_namespace n on n.oid = c.relnamespace where n.nspname = 'public' and c.relkind in ('r','v') and a.attnum > 0 and not a.attisdropped) || ' columns, ' || (select count(*) from pg_proc p join pg_namespace n on n.oid = p.pronamespace where n.nspname = 'public') || ' functions'")"
for name in $(psql -X -At -d "$DB" -c "select relname from pg_class c join pg_namespace n on n.oid = c.relnamespace where n.nspname = 'public' and c.relkind in ('r','v')"); do
  grep -q "\`$name\`" data-dictionary.md || fail "data-dictionary.md does not document $name"
done
echo "✓ dictionary: $described, all described in the database and in data-dictionary.md"

emails="$(grep -ohE '[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,}' transformar-bio.sql schema.sql data-dictionary.md \
  | grep -viE '@example\.invalid$' | sort -u || true)"
[ -z "$emails" ] || fail "$(echo "$emails" | wc -l | tr -d ' ') e-mail addresses outside example.invalid"
! grep -qi 'gravatar\.com' transformar-bio.sql || fail "gravatar links (derived from e-mail addresses)"
echo "✓ anonymity: no e-mail addresses outside example.invalid, no gravatar links"
