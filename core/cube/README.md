# Cube Semantic Layer — WP2.1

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

## Pre-aggregation

WP2.2'ye bırakıldı. `cube.js` içinde `scheduledRefreshTimer: false`.

## Parity gate

```bash
./core/cube/parity/run_parity.sh
```

Beklenen değerler: `parity/parity_raw.sql` + `parity/cube_parity.md`. Cube Playground: http://localhost:4000

## SQL API (WP2.2)

SQL API portu (`CUBEJS_PG_SQL_PORT=15432`) ve compose publish WP2.2'de sıkılaştırılacak. Bu WP'de birincil doğrulama Playground REST ile yapılır.

## Dosya yapısı

```
core/cube/
├── cube.js              # scheduledRefreshTimer: false
├── schema/
│   ├── cari_hareket.yml
│   ├── fatura.yml
│   ├── dim_cari.yml
│   └── dim_tarih.yml
└── parity/
    ├── parity_raw.sql
    ├── cube_parity.md
    └── run_parity.sh
```
