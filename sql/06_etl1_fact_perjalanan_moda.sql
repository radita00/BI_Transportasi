-- 06_etl1_fact_perjalanan_moda.sql
-- Final Project BI Minggu 15 | Kelompok 2 TI-3E
-- Urutan: 01_staging.sql -> 02_load_csv.sql -> 03_oltp.sql -> 04_etl5_dim_waktu_periode_moda.sql -> 05_etl4_dim_rute_moda_scd.sql -> 06_etl1_fact_perjalanan_moda.sql -> 07_etl2_fact_trip_lifecycle.sql -> 08_etl3_fact_performa_rute_harian.sql

USE db_dw_transportasi;

CREATE TABLE fact_perjalanan_moda (
  trip_fact_id bigint NOT NULL AUTO_INCREMENT,
  trip_id varchar(30) NOT NULL,
  date_key int NOT NULL,
  rute_key int NOT NULL,
  periode_key int NOT NULL,
  menit_keterlambatan int NOT NULL,
  tingkat_okupansi_persen decimal(5,2) NOT NULL,
  is_on_time tinyint(1) NOT NULL,
  PRIMARY KEY (trip_fact_id),
  UNIQUE KEY uq_fpm_trip_id (trip_id),
  KEY fk_fpm_date (date_key),
  KEY fk_fpm_rute (rute_key),
  KEY fk_fpm_periode (periode_key),
  CONSTRAINT fk_fpm_date FOREIGN KEY (date_key)
    REFERENCES dim_waktu (date_key) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_fpm_rute FOREIGN KEY (rute_key)
    REFERENCES dim_rute_moda (rute_key) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_fpm_periode FOREIGN KEY (periode_key)
    REFERENCES dim_periode_operasional (periode_key) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

USE db_oltp_transportasi;

SELECT trip_id, tanggal_operasi, rute_id, periode_id,
       menit_keterlambatan, tingkat_okupansi_persen
FROM oltp_log_perjalanan;

USE db_dw_transportasi;

SELECT COUNT(*) AS total,
       SUM(is_on_time) AS tepat_waktu,
       ROUND(100*SUM(is_on_time)/COUNT(*),2) AS otp_persen
FROM fact_perjalanan_moda;      -- 10000 | 6338 | 63.38

SELECT COUNT(*) FROM fact_perjalanan_moda f
LEFT JOIN dim_waktu w ON w.date_key = f.date_key
WHERE w.date_key IS NULL;       -- 0 (tidak ada dimensi yatim)
