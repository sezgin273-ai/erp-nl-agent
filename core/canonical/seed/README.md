# Canonical Seed — WP1.1 Sentetik Finans/Cari

Deterministik (seed=42) sentetik LG_ kaynak tabloları; Postgres `sandbox` DB'ye yüklenir. Veri **tamamen sahte** — gerçek VKN/firma yok.

## Determinizm

- `random.seed(42)` + `Faker("tr_TR")` + `Faker.seed(42)`
- `ASOF_DATE = 2026-06-01` sabiti (tarih-göreli hesaplar; `now()`/`CURRENT_DATE` yasak)
- İki kez `python generate_seed.py` → `git diff` boş (byte-identical)

## Çalıştırma

```bash
cd core/canonical/seed
pip install -r requirements.txt
python generate_seed.py
bash load_seed.sh          # docker compose postgres ayaktayken
docker compose exec -T postgres psql -U agent -d sandbox -f - < verify.sql
# verify.sql çıktısını golden_numbers.md ile karşılaştır
```

Windows: `load_seed.sh` için Git Bash veya WSL kullanın.

## LG_ → Canonical eşleme

| LG_ tablo | Canonical varlık |
|-----------|------------------|
| `LG_001_CLCARD` | `dim_cari` |
| `LG_001_01_CLFLINE` | `fact_cari_hareket` |
| `LG_001_01_INVOICE` | `fact_fatura` |
| `LG_001_01_CSCARD` | `fact_cek_senet` |
| `LG_001_01_KSLINES` + `LG_001_01_BNFLINE` | `fact_kasa_banka_hareket` |

## Veri hacmi

| Tablo | Satır |
|-------|-------|
| LG_001_CLCARD | 50 |
| LG_001_01_CLFLINE | 1500 |
| LG_001_01_INVOICE | 300 |
| LG_001_01_CSCARD | 100 |
| LG_001_01_KSLINES | 200 |
| LG_001_01_BNFLINE | 200 |

## Notlar

- Yalnızca `sandbox` DB'ye yazılır; `agent` DB ve Cube/agent dosyalarına dokunulmaz.
- Canonical view'lar WP1.2'de yazılır; bu WP ham veri + golden numbers parity tabanı sağlar.
- Çoklu dönem (`LG_001_02_*`) bu WP'de yok; tek dönem `01`.
