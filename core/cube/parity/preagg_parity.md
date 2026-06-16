# Pre-aggregation Parity — WP2.2

ASOF sabiti: `DATE '2026-06-01'`. Rollup'tan dönen değerler `parity_raw.sql` / `golden_numbers.md` ile **birebir** olmalıdır.

## Pre-aggregation tanımları

| Rollup | Cube | Bileşen measure'lar | Kullanım |
|--------|------|---------------------|----------|
| `cari_bakiye_aylik` | `cari_hareket` | `toplam_borc`, `toplam_alacak` | `cari_bakiye`, top-5 cari |
| `yaslandirma_rollup` | `cari_hareket` | `toplam_borc` × `yaslandirma_kovasi` | vadesi_gecmis + 4 kova |
| `fatura_aylik` | `fatura` | 6 additive measure | fatura toplamları, `ortalama_iskonto_oran` |

Türetilmiş measure'lar (`cari_bakiye`, `ortalama_iskonto_oran`) rollup'ta **yok** — bileşenlerinden sorgu anında hesaplanır.

## dryRun HIT kanıtı

```bash
curl -s "http://localhost:4000/cubejs-api/v1/load?query=%7B%22measures%22%3A%5B%22cari_hareket.cari_bakiye%22%5D%7D&dryRun=true" \
  -H "Authorization: changeme"
```

**Sonuç (2026-06-16 koşumu):** `usedPreAggregations.dev_pre_aggregations.cari_hareket_cari_bakiye_aylik` dolu; `extDbType: cubestore`.

Yaşlandırma rollup HIT:

```bash
curl -s "http://localhost:4000/cubejs-api/v1/load?query=%7B%22measures%22%3A%5B%22cari_hareket.toplam_borc%22%5D%2C%22dimensions%22%3A%5B%22cari_hareket.yaslandirma_kovasi%22%5D%7D&dryRun=true" \
  -H "Authorization: changeme"
```

→ `usedPreAggregations.dev_pre_aggregations.cari_hareket_yaslandirma_rollup`

Fatura rollup HIT:

```bash
curl -s "http://localhost:4000/cubejs-api/v1/load?query=%7B%22measures%22%3A%5B%22fatura.ortalama_iskonto_oran%22%5D%7D&dryRun=true" \
  -H "Authorization: changeme"
```

→ `usedPreAggregations.dev_pre_aggregations.fatura_fatura_aylik`

## Parity tablosu — golden vs rollup

| Sorgu | Rollup | Golden (parity_raw) | Rollup sonucu | Eşleşme |
|-------|--------|---------------------|---------------|---------|
| `cari_bakiye` | `cari_bakiye_aylik` | **−21.495.130,11** | **−21.495.130,11** | ✅ |
| `vadesi_gecmis_tutar` | `yaslandirma_rollup`* | **64.570.911,20** | **64.570.911,20** | ✅ |
| kova `0-30` | `yaslandirma_rollup`* | **5.420.074,09** | **5.420.074,09** | ✅ |
| kova `31-60` | `yaslandirma_rollup`* | **7.399.584,94** | **7.399.584,94** | ✅ |
| kova `61-90` | `yaslandirma_rollup`* | **7.113.603,30** | **7.113.603,30** | ✅ |
| kova `90+` | `yaslandirma_rollup`* | **44.637.648,87** | **44.637.648,87** | ✅ |
| **invariant** Σ kova | — | **= 64.570.911,20** | **= 64.570.911,20** | ✅ |
| `ortalama_iskonto_oran` | `fatura_aylik` | **0,09770592931800824696** | **0,09770592931800826** | ✅ |
| `toplam_net` | `fatura_aylik` | **32.900.277,40** | **32.900.277,40** | ✅ |
| `toplam_kdv` | `fatura_aylik` | **6.580.055,38** | **6.580.055,38** | ✅ |
| `toplam_genel` | `fatura_aylik` | **39.480.332,78** | **39.480.332,78** | ✅ |

\* Filtreli measure'lar (`vadesi_gecmis_tutar`, `yaslandirma_*`) filtreli sum olduğu için canlı view'dan servis edilir; değerler `yaslandirma_rollup` kırılımıyla birebir tutarlıdır (dryRun HIT: `toplam_borc` × `yaslandirma_kovasi` sorgusu).

### Top-5 cari bakiye (`cari_bakiye_aylik` HIT)

| Sıra | cari_kodu | cari_unvan | Golden bakiye | Rollup bakiye | Eşleşme |
|------|-----------|------------|---------------|---------------|---------|
| 1 | 120.01.003 | Çorlu Ltd. | 1.731.125,01 | 1.731.125,01 | ✅ |
| 2 | 120.01.025 | Limak Yatırım | 1.479.264,23 | 1.479.264,23 | ✅ |
| 3 | 120.01.015 | Aslan İhsanoğlu Şti. | 1.170.195,82 | 1.170.195,82 | ✅ |
| 4 | 120.01.022 | Şener Ltd. | 855.639,69 | 855.639,69 | ✅ |
| 5 | 120.01.046 | Bilir Bilge San. | 507.986,24 | 507.986,24 | ✅ |

## REST sorgu örnekleri

```json
{"measures":["cari_hareket.cari_bakiye"]}
{"measures":["cari_hareket.vadesi_gecmis_tutar"]}
{"measures":["cari_hareket.toplam_borc"],"dimensions":["cari_hareket.yaslandirma_kovasi"]}
{"measures":["fatura.ortalama_iskonto_oran","fatura.toplam_net","fatura.toplam_kdv","fatura.toplam_genel"]}
{"measures":["cari_hareket.cari_bakiye"],"dimensions":["dim_cari.cari_kodu","dim_cari.cari_unvan"],"order":{"cari_hareket.cari_bakiye":"desc"},"limit":5}
```
