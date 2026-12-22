-- 04_etl5_dim_waktu_periode_moda.sql
-- Final Project BI Minggu 15 | Kelompok 2 TI-3E
-- Urutan: 01_staging.sql -> 02_load_csv.sql -> 03_oltp.sql -> 04_etl5_dim_waktu_periode_moda.sql -> 05_etl4_dim_rute_moda_scd.sql -> 06_etl1_fact_perjalanan_moda.sql -> 07_etl2_fact_trip_lifecycle.sql -> 08_etl3_fact_performa_rute_harian.sql

USE db_dw_transportasi;

CREATE TABLE dim_waktu (
  date_key int NOT NULL,
  tanggal_lengkap date NOT NULL,
  nama_hari varchar(15) NOT NULL,
  is_weekend tinyint(1) NOT NULL,
  minggu_ke tinyint NOT NULL,
  bulan tinyint NOT NULL,
  kuartal tinyint NOT NULL,
  tahun smallint NOT NULL,
  PRIMARY KEY (date_key),
  UNIQUE KEY uq_tanggal_lengkap (tanggal_lengkap)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE dim_periode_operasional (
  periode_key int NOT NULL AUTO_INCREMENT,
  periode_id varchar(20) NOT NULL,
  nama_periode varchar(50) NOT NULL,
  rentang_jam varchar(30) NOT NULL,
  PRIMARY KEY (periode_key),
  UNIQUE KEY uq_periode_id (periode_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE dim_moda (
  moda_key int NOT NULL AUTO_INCREMENT,
  moda_id varchar(20) NOT NULL,
  nama_moda varchar(50) NOT NULL,
  nama_operator varchar(100) NOT NULL,
  kapasitas_standar_penumpang int NOT NULL,
  PRIMARY KEY (moda_key),
  UNIQUE KEY uq_moda_id (moda_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

USE db_oltp_transportasi;

SELECT DISTINCT tanggal FROM (
  SELECT tanggal_operasi AS tanggal FROM oltp_log_perjalanan
  UNION
  SELECT DATE_ADD(tanggal_operasi, INTERVAL 1 DAY) FROM oltp_log_perjalanan
   WHERE waktu_tiba_aktual < waktu_berangkat_aktual
) d ORDER BY tanggal;

USE db_dw_transportasi;

SELECT COUNT(*) FROM dim_waktu;                       -- 268

SELECT MIN(date_key), MAX(date_key) FROM dim_waktu;  -- 20260105 | 20260929

SELECT COUNT(*) FROM dim_periode_operasional;         -- 4

SELECT * FROM dim_periode_operasional;                -- MORNING, OFFPEAK, EVENING, LATENIGHT

SELECT COUNT(*) FROM dim_moda;                        -- 5

SELECT moda_key, moda_id, nama_moda FROM dim_moda;    -- KRL, LRT, MRT, TJ, WHOOSH
