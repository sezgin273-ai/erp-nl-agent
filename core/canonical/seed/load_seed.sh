#!/usr/bin/env bash
# core/canonical/seed/load_seed.sh — sandbox DB'ye seed yükler.
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"
cd "$REPO_ROOT"
PSQL="docker compose exec -T postgres psql -v ON_ERROR_STOP=1 -U ${PG_USER:-agent} -d sandbox"
for f in core/canonical/seed/out/00_schema_lg.sql core/canonical/seed/out/10_seed_clcard.sql core/canonical/seed/out/20_seed_clfline.sql \
         core/canonical/seed/out/30_seed_invoice.sql core/canonical/seed/out/40_seed_cscard.sql core/canonical/seed/out/50_seed_kslines.sql \
         core/canonical/seed/out/60_seed_bnfline.sql; do
  echo "-> loading $f"
  $PSQL < "$f"
done
echo "seed loaded into sandbox."
