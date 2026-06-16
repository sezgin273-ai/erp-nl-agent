DROP VIEW IF EXISTS rpt.vw_dim_cari CASCADE;
CREATE VIEW rpt.vw_dim_cari AS
SELECT
  c.LOGICALREF                           AS cari_id,
  c.CODE                                 AS cari_kodu,
  c.DEFINITION_                          AS cari_unvan,
  CASE c.CARDTYPE
    WHEN 1 THEN 'alıcı'
    WHEN 2 THEN 'satıcı'
    WHEN 3 THEN 'alıcı_satıcı'
    ELSE 'bilinmiyor'
  END                                    AS cari_tipi,
  COALESCE(NULLIF(c.TAXNR, ''), c.TCKNO) AS vergi_no,
  c.TAXOFFICE                            AS vergi_dairesi,
  c.CITY                                 AS sehir,
  c.COUNTRY                              AS ulke,
  COALESCE(c.RISKLIMIT, c.CREDITLIMIT)   AS risk_limiti,
  c.CLORDER                              AS grup_kodu,
  (c.ACTIVE = 0)                         AS aktif_mi
FROM LG_001_CLCARD c;
