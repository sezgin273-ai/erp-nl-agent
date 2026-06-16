DROP VIEW IF EXISTS rpt.vw_fact_cek_senet CASCADE;
CREATE VIEW rpt.vw_fact_cek_senet AS
SELECT
  s.LOGICALREF                           AS cek_senet_id,
  s.CLIENTREF                            AS cari_id,
  CASE s.CSTYPE WHEN 1 THEN 'çek' WHEN 2 THEN 'senet' ELSE 'diger' END AS kiymet_tipi,
  CASE s.DOC_OUR WHEN 0 THEN 'müşteri' WHEN 1 THEN 'kendi' ELSE 'bilinmiyor' END AS yon,
  s.AMOUNT                               AS tutar,
  s.DUEDATE                              AS vade_tarihi,
  CASE s.CURRSTAT
    WHEN 1 THEN 'portföyde'
    WHEN 2 THEN 'tahsilde'
    WHEN 3 THEN 'tahsil_edildi'
    WHEN 4 THEN 'karşılıksız'
    WHEN 5 THEN 'ciro'
    ELSE 'diger'
  END                                    AS portfoy_durumu,
  s.BANKACCREF                           AS banka_hesap,
  (s.CANCELLED = 1)                      AS iptal_mi
FROM LG_001_01_CSCARD s;
