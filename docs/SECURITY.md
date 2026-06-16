# Güvenlik ve Veri Egemenliği

Projelendirme Bölüm 7 ve 12.7 özetleri. Uygulama detayları ilgili WP'lerde kodlanır.

## Veritabanı erişimi

- Logo MSSQL bağlantısı **yalnızca read-only** kullanıcı (`MSSQL_USER_RO`) ile yapılır.
- Sorgularda `WITH (NOLOCK)` kullanımı üretim ERP'ye yazma riskini ortadan kaldırır.
- `SQL_QUERY_TIMEOUT_SEC` ve `SQL_ROW_LIMIT` ile kaynak tüketimi sınırlandırılır.

## Secret yönetimi

- Gerçek parola, API anahtarı ve token **asla repoya girmez**.
- `.env` gitignore'da; şablon `.env.example` placeholder (`changeme`) değerler içerir.
- Üretim secret'ları host veya vault secret store üzerinde tutulur.

## Sorgu güvenliği

- `sql_execute` yalnızca whitelist'lenmiş view/tablolara izin verir (canonical + rpt).
- Agent doğrudan ham ERP tablolarına yazamaz; adapter katmanı sınır çizer.

## Audit ve izlenebilirlik

- Her kullanıcı sorusu ve tool çağrısı Postgres audit DB'ye (`AUDIT_DB_URL`) loglanır.
- Rate limit: `BACKEND_RATE_LIMIT_PER_MIN` (varsayılan 60/dk).

## Kalite kapısı (eval)

- `eval/golden/` altındaki golden-query seti regresyon için zorunlu referanstır.
- `eval/harness/` parity-gate: beklenen Cube/SQL sonucu ile agent çıktısı karşılaştırılır; CI'da koşulacak (WP7.x).

## KVKK ve veri egemenliği

- Müşteri ERP verisi firma dışına çıkmaz; bulut LLM API yalnızca sentetik test ortamında.
- On-prem appliance modeli veri işleme lokasyonunu müşteri kontrolünde tutar.

## Bağımlılık ve lisans

- Observability varsayılanı Superset (Apache-2.0); alternatif Metabase lisansı ayrı değerlendirilir.
- Üçüncü parti paket güvenlik taraması CI aşamasında eklenecek (WP7.2).
