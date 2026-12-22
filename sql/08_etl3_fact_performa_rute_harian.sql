-- 08_etl3_fact_performa_rute_harian.sql
-- Final Project BI Minggu 15 | Kelompok 2 TI-3E
-- Urutan: 01_staging.sql -> 02_load_csv.sql -> 03_oltp.sql -> 04_etl5_dim_waktu_periode_moda.sql -> 05_etl4_dim_rute_moda_scd.sql -> 06_etl1_fact_perjalanan_moda.sql -> 07_etl2_fact_trip_lifecycle.sql -> 08_etl3_fact_performa_rute_harian.sql

USE db_dw_transportasi;

CREATE TABLE fact_performa_rute_harian (
  snapshot_id bigint NOT NULL AUTO_INCREMENT,
  date_key int NOT NULL,
  rute_key int NOT NULL,
  total_trip_harian int NOT NULL,
  rata_rata_delay_menit decimal(8,2) NOT NULL,
  rata_rata_okupansi_persen decimal(5,2) NOT NULL,
  PRIMARY KEY (snapshot_id),
  UNIQUE KEY uq_fprh_grain (date_key, rute_key),
  KEY fk_fprh_rute (rute_key),
  CONSTRAINT fk_fprh_date FOREIGN KEY (date_key)
    REFERENCES dim_waktu (date_key) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_fprh_rute FOREIGN KEY (rute_key)
    REFERENCES dim_rute_moda (rute_key) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

SELECT COUNT(*) FROM fact_performa_rute_harian;          -- 6894

SELECT SUM(total_trip_harian) FROM fact_performa_rute_harian;  -- 10000

SELECT ROUND(SUM(total_trip_harian * rata_rata_delay_menit)
             / SUM(total_trip_harian), 2) FROM fact_performa_rute_harian;  -- 4.78

SELECT date_key, rute_key, COUNT(*) FROM fact_performa_rute_harian
 GROUP BY date_key, rute_key HAVING COUNT(*) > 1;         -- 0 baris
