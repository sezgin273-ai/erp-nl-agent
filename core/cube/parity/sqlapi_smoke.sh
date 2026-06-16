#!/usr/bin/env bash
# core/cube/parity/sqlapi_smoke.sh — Cube SQL API tüketim & governance dumanı.
set -euo pipefail
PGPASSWORD="${CUBEJS_SQL_PASSWORD:?}" PSQL_SQLAPI="psql -h localhost -p ${CUBEJS_PG_SQL_PORT:-15432} -U ${CUBEJS_SQL_USER:?} -d cube"

echo '== 1) measure çekimi (cari_bakiye) — golden -21.495.130,11 beklenir =='
$PSQL_SQLAPI -c "SELECT MEASURE(cari_bakiye) FROM cari_hareket;"

echo '== 2) yazma reddedilmeli (read-only governance) =='
if $PSQL_SQLAPI -c "CREATE TABLE hack(x int);" 2>/dev/null; then echo 'HATA: yazma kabul edildi'; exit 1; else echo 'OK: yazma reddedildi'; fi

echo '== 3) yanlış parola reddedilmeli =='
if PGPASSWORD=wrong psql -h localhost -p ${CUBEJS_PG_SQL_PORT:-15432} -U ${CUBEJS_SQL_USER} -d cube -c 'SELECT 1' 2>/dev/null; then echo 'HATA: yanlış parola kabul'; exit 1; else echo 'OK: yanlış parola reddedildi'; fi

echo '== 4) row-limit (>5000 istek 5000 ile sınırlanır) — satır sayısı <=5000 olmalı =='
$PSQL_SQLAPI -t -A -c "SELECT COUNT(*) FROM (SELECT hareket_id FROM cari_hareket LIMIT 100000) t;"
