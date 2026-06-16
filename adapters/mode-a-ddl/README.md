# Mod A — Canonical View DDL (`rpt` schema)

Mod A, Logo ham tablolarını (`public` schema) okuyup **canonical sözleşmeyi** ayrı bir `rpt` schema altında view olarak sunar. Ham tablolara yazılmaz; yalnızca `sandbox` DB'de `rpt` schema oluşturulur.

## Neden ayrı schema?

- Canonical sözleşme (`vw_dim_cari`, `vw_fact_*`) ham Logo tablo adlarından namespace olarak izole edilir.
- Cube ve agent her firmada sabit kolon/isim sözleşmesini görür; Logo şeması değişirse yalnızca bu view katmanı güncellenir.
- Gerçek firmada `rpt` schema migration ile deploy edilir; OLTP şeması kirlenmez.

## Çalıştırma

WP1.1 seed yüklendikten sonra (bkz. `core/canonical/seed/load_seed.sh`):

```bash
cd adapters/mode-a-ddl
bash apply_views.sh
docker compose exec -T postgres psql -U agent -d sandbox -f - < parity_check.sql
```

Çıktıyı `core/canonical/seed/golden_numbers.md` ile karşılaştırın — tüm toplamlar kuruş hassasiyetinde birebir olmalı.

## View eşlemesi

| View | Canonical varlık | Kaynak tablo(lar) |
|------|------------------|-------------------|
| `rpt.vw_dim_cari` | dim_cari | `LG_001_CLCARD` |
| `rpt.vw_fact_cari_hareket` | fact_cari_hareket | `LG_001_01_CLFLINE` |
| `rpt.vw_fact_fatura` | fact_fatura | `LG_001_01_INVOICE` |
| `rpt.vw_fact_cek_senet` | fact_cek_senet | `LG_001_01_CSCARD` |
| `rpt.vw_fact_kasa_banka_hareket` | fact_kasa_banka_hareket | `LG_001_01_KSLINES` ∪ `LG_001_01_BNFLINE` |

## Tasarım notları

- **Saf projeksiyon:** View'larda `GROUP BY`/aggregate yok; türetme yalnızca satır-içi (`CASE`, aritmetik). Hesaplanmış metrikler (cari_bakiye, yaşlandırma) WP2.x Cube katmanında.
- **`iptal_mi`:** View tüm satırları döndürür; iptal filtresi tüketim tarafında `WHERE NOT iptal_mi` ile uygulanır.
- **ASOF_DATE:** Parity ve Cube sorgularında `DATE '2026-06-01'` sabit referans tarihi kullanılır; view'larda gömülü değildir.
- **Tek dönem:** Bu WP yalnızca dönem `01` tablolarını kapsar. Çoklu dönem (`LG_001_02_*`) ileride `UNION ALL` ile eklenecek.

## Dosya sırası

Numerik önek ile idempotent re-apply:

1. `001_create_rpt_schema.sql`
2. `010_vw_dim_cari.sql` … `050_vw_fact_kasa_banka_hareket.sql`

Her view dosyası `DROP VIEW IF EXISTS … CASCADE` ile başlar.
