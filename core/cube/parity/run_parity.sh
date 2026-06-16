#!/usr/bin/env bash
# core/cube/parity/run_parity.sh — ham SQL (expected) tarafını çalıştırır; çıktıyı cube_parity.md beklenenleriyle elle/otomatik karşılaştır.
set -euo pipefail
PSQL="docker compose exec -T postgres psql -v ON_ERROR_STOP=1 -U ${PG_USER:-agent} -d sandbox"
echo '== parity_raw.sql (rpt view expected) =='
$PSQL < "$(dirname "$0")/parity_raw.sql"
echo
echo '== Cube tarafı: Playground (REST) veya SQL API (psql -p 15432) ile aynı measure'\''ları çek ve karşılaştır =='
