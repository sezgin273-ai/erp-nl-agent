# Cube Semantic Layer — WP2.2

Cube, `rpt.*` canonical view'ların üstünde **measure** ve **dimension** tanımlar — doğruluğun sigortası katmanı. Ham SQL yerine yalnızca tanımlı metrikler sorgulanır; JOIN/işaret/rakam hataları compile-time'da yakalanır.

## View → Cube eşlemesi

| Cube | Kaynak | Açıklama |
|------|--------|----------|
| `cari_hareket` | `rpt.vw_fact_cari_hareket` | Bakiye, vadesi geçmiş, yaşlandırma |
| `fatura` | `rpt.vw_fact_fatura` | Fatura toplamları, ortalama iskonto oranı |
| `dim_cari` | `rpt.vw_dim_cari` | Cari boyutu |
| `dim_tarih` | Cube içi `generate_series` | Tarih boyutu (2024-01-01 .. 2027-12-31) |

Fact cube'larında `WHERE NOT iptal_mi` base SQL'de baked — tüm measure'lar iptal-hariç (golden ile birebir).

## ASOF sabiti

Vadesi geçmiş ve yaşlandırma hesapları **`DATE '2026-06-01'`** literal ile (`-- ASOF` yorumlu). `now()` / `CURRENT_DATE` kullanılmaz.

## Measure'lar

- **cari_bakiye** = SUM(borc) − SUM(alacak)
- **vadesi_gecmis_tutar** = SUM(borc) WHERE vade_tarihi < ASOF
- **yaslandirma_kovasi** = dimension + 4 explicit measure (0-30 / 31-60 / 61-90 / 90+)
- **ortalama_iskonto_oran** = SUM(iskonto_tutar) / SUM(brut_tutar) (ağırlıklı)

## Pre-aggregation (WP2.2)

Pre-aggregation, pahalı `SUM`/`JOIN` işlemlerini her istekte canlı OLTP'de koşmak yerine önceden hesaplayıp **Cube Store**'da saklar (Logo'daki gece çalışan `rpt_*` özet tablosu analojisi).

| Rollup | Cube | İçerik |
|--------|------|--------|
| `cari_bakiye_aylik` | `cari_hareket` | `toplam_borc`, `toplam_alacak` × cari × ay |
| `yaslandirma_rollup` | `cari_hareket` | `toplam_borc` × `yaslandirma_kovasi` × cari |
| `fatura_aylik` | `fatura` | 6 additive measure × fatura_tipi × cari × ay |

**Türetilmiş measure'lar rollup'ta yok:** `cari_bakiye` ve `ortalama_iskonto_oran` bileşenlerinden (`toplam_borc`/`toplam_alacak`, `toplam_iskonto`/`toplam_brut`) sorgu anında hesaplanır — yanlış ağırlıklı ortalama riski önlenir.

**Storage:** Cube Store ayrı servis (`cubejs/cubestore:v0.36.0`); kaynak `sandbox` DB'ye pre-agg **yazılmaz** (Bölüm 11.4).

**Refresh cadence:** Sandbox'ta `refresh_key.every: '1 day'`. Prod bakiye 15 dk cadence `.env` hook'ları ile sıkılaştırılabilir (`CUBE_CACHE_REFRESH_BAKIYE_MIN`).

**Rollup HIT doğrulama:**

```bash
curl -s "http://localhost:4000/cubejs-api/v1/load" \
  -H "Authorization: ${CUBEJS_API_SECRET}" \
  -G --data-urlencode 'query={"measures":["cari_hareket.cari_bakiye"]}' \
  --data-urlencode 'dryRun=true'
```

`usedPreAggregations` dolu ise sorgu rollup'tan servis edilir.

## SQL API governance (WP2.2)

Postgres protokol SQL API port **15432** (`CUBEJS_PG_SQL_PORT`):

- **Auth:** `checkSqlAuth` — env credential (`CUBEJS_SQL_USER` / `CUBEJS_SQL_PASSWORD`)
- **Read-only:** yalnız `SELECT` / `MEASURE`; DDL/DML reddedilir
- **Row-limit:** `queryRewrite` ile `CUBEJS_SQL_MAX_ROWS=5000` tavan
- **User-switch kapalı:** `canSwitchSqlUser: false`

```bash
psql -h localhost -p 15432 -U bi_readonly -d cube
./core/cube/parity/sqlapi_smoke.sh
```

## Parity gate

```bash
./core/cube/parity/run_parity.sh
./core/cube/parity/sqlapi_smoke.sh
```

Beklenen değerler: `parity/parity_raw.sql`, `parity/cube_parity.md`, `parity/preagg_parity.md`. Cube Playground: http://localhost:4000

## Dosya yapısı

```
core/cube/
├── cube.js              # scheduledRefreshTimer + SQL API governance
├── schema/
│   ├── cari_hareket.yml # + pre_aggregations
│   ├── fatura.yml       # + pre_aggregations
│   ├── dim_cari.yml
│   └── dim_tarih.yml
└── parity/
    ├── parity_raw.sql
    ├── cube_parity.md
    ├── preagg_parity.md
    ├── sqlapi_smoke.sh
    └── run_parity.sh
```
