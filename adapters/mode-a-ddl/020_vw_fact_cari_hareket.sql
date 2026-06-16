DROP VIEW IF EXISTS rpt.vw_fact_cari_hareket CASCADE;
CREATE VIEW rpt.vw_fact_cari_hareket AS
SELECT
  f.LOGICALREF                           AS hareket_id,
  f.CLIENTREF                            AS cari_id,
  f.DATE_                                AS tarih,
  CASE f.TRCODE
    WHEN 1  THEN 'nakit_tahsilat'
    WHEN 2  THEN 'nakit_odeme'
    WHEN 3  THEN 'borc_dekontu'
    WHEN 4  THEN 'alacak_dekontu'
    WHEN 7  THEN 'kur_farki_borc'
    WHEN 8  THEN 'kur_farki_alacak'
    WHEN 31 THEN 'cek_islem'
    WHEN 32 THEN 'senet_islem'
    ELSE 'diger'
  END                                    AS islem_tipi,
  CASE WHEN f.SIGN = 0 THEN f.AMOUNT ELSE 0 END AS borc,
  CASE WHEN f.SIGN = 1 THEN f.AMOUNT ELSE 0 END AS alacak,
  f.AMOUNT                               AS tutar,
  f.DUEDATE                              AS vade_tarihi,
  f.FICHENO                              AS fis_no,
  f.DOCODE                               AS belge_no,
  f.LINEEXP                              AS aciklama,
  (f.CANCELLED = 1)                      AS iptal_mi
FROM LG_001_01_CLFLINE f;
