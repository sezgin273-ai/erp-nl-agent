#!/usr/bin/env bash
# adapters/mode-a-ddl/apply_views.sh — rpt canonical view'larını sandbox DB'ye uygular.
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
cd "$REPO_ROOT"
PSQL="docker compose exec -T postgres psql -v ON_ERROR_STOP=1 -U ${PG_USER:-agent} -d sandbox"
for f in adapters/mode-a-ddl/001_create_rpt_schema.sql \
         adapters/mode-a-ddl/010_vw_dim_cari.sql adapters/mode-a-ddl/020_vw_fact_cari_hareket.sql \
         adapters/mode-a-ddl/030_vw_fact_fatura.sql adapters/mode-a-ddl/040_vw_fact_cek_senet.sql \
         adapters/mode-a-ddl/050_vw_fact_kasa_banka_hareket.sql; do
  echo "-> applying $(basename "$f")"
  $PSQL < "$f"
done
echo "canonical (mode-a) views applied to sandbox."
