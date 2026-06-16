# Cube Parity — WP2.1 Golden Numbers

ASOF sabiti: `DATE '2026-06-01'`. Tüm beklenen değerler `parity_raw.sql` ile `rpt.*` view'larından üretilir (iptal hariç).

## Measure → Cube sorgusu → beklenen

| Measure | Cube Playground (REST) | Beklenen |
|---------|------------------------|----------|
| `cari_bakiye` | `{"measures":["cari_hareket.cari_bakiye"]}` | **−21.495.130,11** |
| `vadesi_gecmis_tutar` | `{"measures":["cari_hareket.vadesi_gecmis_tutar"]}` | **64.570.911,20** |
| `yaslandirma_kovasi` (kırılım) | `{"measures":["cari_hareket.vadesi_gecmis_tutar"],"dimensions":["cari_hareket.yaslandirma_kovasi"]}` | 4 kova toplamı = **64.570.911,20** |
| `yaslandirma_0_30` | `{"measures":["cari_hareket.yaslandirma_0_30"]}` | **5.420.074,09** |
| `yaslandirma_31_60` | `{"measures":["cari_hareket.yaslandirma_31_60"]}` | **7.399.584,94** |
| `yaslandirma_61_90` | `{"measures":["cari_hareket.yaslandirma_61_90"]}` | **7.113.603,30** |
| `yaslandirma_90_plus` | `{"measures":["cari_hareket.yaslandirma_90_plus"]}` | **44.637.648,87** |
| `ortalama_iskonto_oran` | `{"measures":["fatura.ortalama_iskonto_oran"]}` | **0.09770592931800824696** (SUM iskonto / SUM brut) |
| Top-5 cari bakiye | `{"measures":["cari_hareket.cari_bakiye"],"dimensions":["dim_cari.cari_kodu","dim_cari.cari_unvan"],"order":{"cari_hareket.cari_bakiye":"desc"},"limit":5}` | golden_numbers.md top-5 |
| Fatura sanity | `{"measures":["fatura.toplam_net","fatura.toplam_kdv","fatura.toplam_genel"]}` | 32.900.277,40 / 6.580.055,38 / 39.480.332,78 |

## Invariant

```
yaslandirma_0_30 + yaslandirma_31_60 + yaslandirma_61_90 + yaslandirma_90_plus = vadesi_gecmis_tutar = 64.570.911,20
```

`vadesi_gelmemis` kovası `vadesi_gecmis_tutar` measure'ına dahil değildir (vade >= ASOF).

## REST API örneği

```bash
curl -s "http://localhost:4000/cubejs-api/v1/load" \
  -H "Authorization: ${CUBEJS_API_SECRET}" \
  -G --data-urlencode 'query={"measures":["cari_hareket.cari_bakiye"]}'
```

## Koşum

```bash
./core/cube/parity/run_parity.sh
```

Ham SQL çıktısını Cube Playground veya REST ile karşılaştırın.
