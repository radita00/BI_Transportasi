-- 05_etl4_dim_rute_moda_scd.sql
-- Final Project BI Minggu 15 | Kelompok 2 TI-3E
-- Urutan: 01_staging.sql -> 02_load_csv.sql -> 03_oltp.sql -> 04_etl5_dim_waktu_periode_moda.sql -> 05_etl4_dim_rute_moda_scd.sql -> 06_etl1_fact_perjalanan_moda.sql -> 07_etl2_fact_trip_lifecycle.sql -> 08_etl3_fact_performa_rute_harian.sql

USE db_dw_transportasi;

CREATE TABLE dim_rute_moda (
  rute_key int NOT NULL AUTO_INCREMENT,
  rute_id varchar(20) NOT NULL,
  moda_key int NOT NULL,
  moda_id varchar(20) NOT NULL,
  nama_moda varchar(50) NOT NULL,
  kode_koridor varchar(50) NOT NULL,
  jarak_km decimal(8,2) NOT NULL,
  target_durasi_sla_menit int NOT NULL,
  nama_operator_pengelola varchar(100) NOT NULL,
  versi int NOT NULL DEFAULT 1,
  effective_date date NOT NULL,
  expired_date date DEFAULT NULL,
  is_current tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (rute_key),
  UNIQUE KEY uq_rute_versi (rute_id, effective_date),
  KEY idx_rute_scd_lookup (rute_id, is_current),
  KEY fk_dim_rute_moda (moda_key),
  CONSTRAINT fk_dim_rute_moda FOREIGN KEY (moda_key)
    REFERENCES dim_moda (moda_key) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

USE db_oltp_transportasi;

SELECT r.rute_id, r.moda_id, m.nama_moda, r.kode_koridor, r.jarak_km,
       r.target_durasi_sla_menit, r.nama_operator_pengelola
FROM oltp_rute_koridor r
JOIN oltp_moda_transportasi m ON m.moda_id = r.moda_id;

USE db_dw_transportasi;

-- 1) run pertama
SELECT COUNT(*), MIN(versi), MAX(versi) FROM dim_rute_moda;   -- 51 | 1 | 1

SELECT COUNT(*) FROM dim_rute_moda WHERE is_current = 0;      -- 0

USE db_oltp_transportasi;

-- 2) simulasi perubahan SLA pada satu rute
UPDATE oltp_rute_koridor SET target_durasi_sla_menit = target_durasi_sla_menit + 5
 WHERE rute_id = (SELECT MIN(rute_id) FROM (SELECT rute_id FROM oltp_rute_koridor) t);

USE db_dw_transportasi;

-- 3) jalankan transformation sekali lagi, lalu cek
SELECT COUNT(*) FROM dim_rute_moda;                            -- 52

SELECT rute_id, versi, target_durasi_sla_menit, effective_date, expired_date, is_current
FROM dim_rute_moda
WHERE rute_id = (SELECT MIN(rute_id) FROM (SELECT rute_id FROM oltp_rute_koridor) t)
ORDER BY versi;
-- versi 1: expired_date terisi, is_current 0 | versi 2: is_current 1
