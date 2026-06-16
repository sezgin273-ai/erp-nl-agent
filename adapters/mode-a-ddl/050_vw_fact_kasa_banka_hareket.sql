DROP VIEW IF EXISTS rpt.vw_fact_kasa_banka_hareket CASCADE;
CREATE VIEW rpt.vw_fact_kasa_banka_hareket AS
SELECT
  'KS-' || k.LOGICALREF::text            AS hareket_id,
  'kasa'                                 AS kaynak,
  k.CLIENTREF                            AS cari_id,
  k.KSREF                                AS hesap_kodu,
  k.DATE_                                AS tarih,
  CASE WHEN k.SIGN = 0 THEN 'giriş' ELSE 'çıkış' END AS yon,
  k.AMOUNT                               AS tutar,
  k.LINEEXP                              AS aciklama
FROM LG_001_01_KSLINES k
UNION ALL
SELECT
  'BN-' || b.LOGICALREF::text            AS hareket_id,
  'banka'                                AS kaynak,
  b.CLIENTREF                            AS cari_id,
  b.BANKACCREF                           AS hesap_kodu,
  b.DATE_                                AS tarih,
  CASE WHEN b.SIGN = 0 THEN 'giriş' ELSE 'çıkış' END AS yon,
  b.AMOUNT                               AS tutar,
  b.LINEEXP                              AS aciklama
FROM LG_001_01_BNFLINE b;
