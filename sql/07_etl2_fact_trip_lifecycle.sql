-- 07_etl2_fact_trip_lifecycle.sql
-- Final Project BI Minggu 15 | Kelompok 2 TI-3E
-- Urutan: 01_staging.sql -> 02_load_csv.sql -> 03_oltp.sql -> 04_etl5_dim_waktu_periode_moda.sql -> 05_etl4_dim_rute_moda_scd.sql -> 06_etl1_fact_perjalanan_moda.sql -> 07_etl2_fact_trip_lifecycle.sql -> 08_etl3_fact_performa_rute_harian.sql

USE db_dw_transportasi;

CREATE TABLE fact_trip_lifecycle (
  lifecycle_id bigint NOT NULL AUTO_INCREMENT,
  trip_id varchar(30) NOT NULL,
  terjadwal_date_key int NOT NULL,
  berangkat_date_key int NOT NULL,
  tiba_date_key int NOT NULL,
  rute_key int NOT NULL,
  delay_keberangkatan_menit int NOT NULL,
  durasi_perjalanan_menit int NOT NULL,
  total_delay_menit int NOT NULL,
  PRIMARY KEY (lifecycle_id),
  UNIQUE KEY uq_ftl_trip_id (trip_id),
  KEY fk_ftl_terjadwal_date (terjadwal_date_key),
  KEY fk_ftl_berangkat_date (berangkat_date_key),
  KEY fk_ftl_tiba_date (tiba_date_key),
  KEY fk_ftl_rute (rute_key),
  CONSTRAINT fk_ftl_terjadwal_date FOREIGN KEY (terjadwal_date_key)
    REFERENCES dim_waktu (date_key) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_ftl_berangkat_date FOREIGN KEY (berangkat_date_key)
    REFERENCES dim_waktu (date_key) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_ftl_tiba_date FOREIGN KEY (tiba_date_key)
    REFERENCES dim_waktu (date_key) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_ftl_rute FOREIGN KEY (rute_key)
    REFERENCES dim_rute_moda (rute_key) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

USE db_oltp_transportasi;

SELECT trip_id, rute_id,
       tanggal_operasi AS tgl_terjadwal,
       tanggal_operasi AS tgl_berangkat,
       DATE_ADD(tanggal_operasi,
         INTERVAL (waktu_tiba_aktual < waktu_berangkat_aktual) DAY) AS tgl_tiba,
       menit_keterlambatan, durasi_aktual_menit
FROM oltp_log_perjalanan;

USE db_dw_transportasi;

SELECT COUNT(*) FROM fact_trip_lifecycle;                        -- 10000

SELECT COUNT(*) FROM fact_trip_lifecycle
 WHERE tiba_date_key < berangkat_date_key;                      -- 0

SELECT COUNT(*) FROM fact_trip_lifecycle
 WHERE tiba_date_key > berangkat_date_key;                      -- 150 (tiba lewat tengah malam)

SELECT ROUND(AVG(total_delay_menit),2) FROM fact_trip_lifecycle; -- 4.78

SELECT COUNT(*) FROM fact_trip_lifecycle
 WHERE total_delay_menit > 5;                                   -- 3662
