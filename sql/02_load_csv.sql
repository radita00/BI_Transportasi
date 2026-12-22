-- 02_load_csv.sql
-- Final Project BI Minggu 15 | Kelompok 2 TI-3E
-- Urutan: 01_staging.sql -> 02_load_csv.sql -> 03_oltp.sql -> 04_etl5_dim_waktu_periode_moda.sql -> 05_etl4_dim_rute_moda_scd.sql -> 06_etl1_fact_perjalanan_moda.sql -> 07_etl2_fact_trip_lifecycle.sql -> 08_etl3_fact_performa_rute_harian.sql

SET GLOBAL local_infile = 1;
USE db_oltp_transportasi;

LOAD DATA LOCAL INFILE
 'D:/BI/data/indonesia_transportasi_publik_whoosh_krl_enriched.csv'
INTO TABLE stg_trip
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES;

SELECT COUNT(*) AS baris, COUNT(DISTINCT trip_id) AS trip_unik FROM stg_trip;
-- harus 10000 dan 10000
