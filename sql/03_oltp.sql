-- 03_oltp.sql
-- Final Project BI Minggu 15 | Kelompok 2 TI-3E
-- Urutan: 01_staging.sql -> 02_load_csv.sql -> 03_oltp.sql -> 04_etl5_dim_waktu_periode_moda.sql -> 05_etl4_dim_rute_moda_scd.sql -> 06_etl1_fact_perjalanan_moda.sql -> 07_etl2_fact_trip_lifecycle.sql -> 08_etl3_fact_performa_rute_harian.sql

-- 02_oltp.sql  (sumber OLTP, skema mengikuti dump db_oltp_transportasi)
USE db_oltp_transportasi;

CREATE TABLE oltp_moda_transportasi (
  moda_id varchar(20) NOT NULL,
  nama_moda varchar(50) NOT NULL,
  nama_operator varchar(100) NOT NULL,
  kapasitas_standar_penumpang int NOT NULL,
  updated_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (moda_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO oltp_moda_transportasi
  (moda_id, nama_moda, nama_operator, kapasitas_standar_penumpang) VALUES
 ('KRL',    'KRL Commuter Line', 'PT Kereta Commuter Indonesia',    1800),
 ('TJ',     'TransJakarta BRT',  'PT TransJakarta',                   85),
 ('MRT',    'MRT Jakarta',       'PT MRT Jakarta',                  1200),
 ('LRT',    'LRT Jabodebek',     'PT Kereta Api Indonesia',           700),
 ('WHOOSH', 'Whoosh KCIC',       'PT Kereta Cepat Indonesia China',   601);

-- nama_moda harus persis sama dengan transit_mode di CSV (dipakai sebagai kunci join)
-- kapasitas = kapasitas angkut resmi per rangkaian/bus, angka tetap, bukan dari CSV

CREATE TABLE oltp_periode_operasional (
  periode_id varchar(20) NOT NULL,
  nama_periode varchar(50) NOT NULL,
  rentang_jam varchar(30) NOT NULL,
  PRIMARY KEY (periode_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO oltp_periode_operasional VALUES
 ('MORNING',   'Morning Rush',      '06:00-09:00'),
 ('OFFPEAK',   'Off-Peak Regular',  '09:00-16:00'),
 ('EVENING',   'Evening Rush',      '16:00-19:00'),
 ('LATENIGHT', 'Late-Night Transit','19:00-06:00');
-- nama_periode = nilai peak_hour_category di CSV; rentang_jam pendekatan jam operasional

CREATE TABLE oltp_rute_koridor (
  rute_id varchar(20) NOT NULL,
  moda_id varchar(20) NOT NULL,
  kode_koridor varchar(50) NOT NULL,
  stasiun_asal varchar(100) NOT NULL,
  stasiun_tujuan varchar(100) NOT NULL,
  jarak_km decimal(8,2) NOT NULL,
  target_durasi_sla_menit int NOT NULL,
  nama_operator_pengelola varchar(100) NOT NULL,
  updated_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (rute_id),
  KEY fk_rute_moda (moda_id),
  CONSTRAINT fk_rute_moda FOREIGN KEY (moda_id)
    REFERENCES oltp_moda_transportasi (moda_id)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO oltp_rute_koridor
  (rute_id, moda_id, kode_koridor, stasiun_asal, stasiun_tujuan,
   jarak_km, target_durasi_sla_menit, nama_operator_pengelola)
SELECT CONCAT(m.moda_id, '-', LEFT(MD5(CONCAT(s.origin_station, '>', s.destination_station)), 8)),
       m.moda_id,
       CONCAT(LEFT(s.origin_station, 18), ' > ', LEFT(s.destination_station, 18)),
       s.origin_station, s.destination_station,
       ROUND(AVG(s.durasi_aktual) / 60 * v.kecepatan_kmh, 2),
       MIN(s.durasi_terjadwal),
       m.nama_operator
FROM (SELECT transit_mode, origin_station, destination_station,
             CAST(scheduled_duration_minutes AS UNSIGNED) AS durasi_terjadwal,
             CAST(actual_duration_minutes   AS UNSIGNED) AS durasi_aktual
      FROM stg_trip) s
JOIN oltp_moda_transportasi m ON m.nama_moda = s.transit_mode
JOIN (SELECT 'KRL' AS moda_id, 45 AS kecepatan_kmh
      UNION ALL SELECT 'TJ', 20  UNION ALL SELECT 'MRT', 38
      UNION ALL SELECT 'LRT', 35 UNION ALL SELECT 'WHOOSH', 180) v
  ON v.moda_id = m.moda_id
GROUP BY s.transit_mode, s.origin_station, s.destination_station,
         m.moda_id, m.nama_operator, v.kecepatan_kmh;
-- rute_id = kode moda + 8 karakter hash OD, stabil walau urutan CSV berubah
-- jarak_km TIDAK ada di CSV: diestimasi dari durasi aktual x kecepatan rata-rata moda
-- target_durasi_sla_menit = durasi terjadwal tercepat pada pasangan OD tersebut

CREATE TABLE oltp_log_perjalanan (
  trip_id varchar(30) NOT NULL,
  tanggal_operasi date NOT NULL,
  rute_id varchar(20) NOT NULL,
  periode_id varchar(20) NOT NULL,
  waktu_berangkat_terjadwal time NOT NULL,
  waktu_berangkat_aktual time NOT NULL,
  waktu_tiba_aktual time NOT NULL,
  durasi_terjadwal_menit int NOT NULL,
  durasi_aktual_menit int NOT NULL,
  menit_keterlambatan int NOT NULL,
  tingkat_okupansi_persen decimal(5,2) NOT NULL,
  status_insiden varchar(100) NOT NULL,
  PRIMARY KEY (trip_id),
  KEY fk_log_periode (periode_id),
  KEY idx_oltp_log_tanggal (tanggal_operasi),
  KEY idx_oltp_log_rute_periode (rute_id, periode_id),
  CONSTRAINT fk_log_periode FOREIGN KEY (periode_id)
    REFERENCES oltp_periode_operasional (periode_id)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_log_rute FOREIGN KEY (rute_id)
    REFERENCES oltp_rute_koridor (rute_id)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO oltp_log_perjalanan
SELECT s.trip_id,
       STR_TO_DATE(s.travel_date, '%Y-%m-%d'),
       CONCAT(m.moda_id, '-', LEFT(MD5(CONCAT(s.origin_station, '>', s.destination_station)), 8)),
       p.periode_id,
       SUBTIME(STR_TO_DATE(s.departure_time, '%H:%i'),
               SEC_TO_TIME(CAST(s.delay_minutes AS UNSIGNED) * 60)),
       STR_TO_DATE(s.departure_time, '%H:%i'),
       STR_TO_DATE(s.arrival_time,   '%H:%i'),
       CAST(s.scheduled_duration_minutes AS UNSIGNED),
       CAST(s.actual_duration_minutes    AS UNSIGNED),
       CAST(s.delay_minutes              AS UNSIGNED),
       CAST(s.passenger_load_factor_pct  AS DECIMAL(5,2)),
       s.primary_service_friction_driver
FROM stg_trip s
JOIN oltp_moda_transportasi     m ON m.nama_moda    = s.transit_mode
JOIN oltp_periode_operasional   p ON s.peak_hour_category LIKE CONCAT(p.nama_periode, '%');
-- waktu_berangkat_terjadwal = keberangkatan aktual dikurangi menit keterlambatan
-- status_insiden diambil apa adanya dari primary_service_friction_driver

SELECT 'moda' AS tabel, COUNT(*) AS baris FROM oltp_moda_transportasi
UNION ALL SELECT 'periode', COUNT(*) FROM oltp_periode_operasional
UNION ALL SELECT 'rute',    COUNT(*) FROM oltp_rute_koridor
UNION ALL SELECT 'log',     COUNT(*) FROM oltp_log_perjalanan;

-- target: 5 | 4 | 51 | 10000

SELECT MIN(tanggal_operasi), MAX(tanggal_operasi),
       COUNT(DISTINCT tanggal_operasi) FROM oltp_log_perjalanan;

-- 2026-01-05 | 2026-09-29 | 268

SELECT COUNT(*) FROM oltp_log_perjalanan
 WHERE rute_id IS NULL OR periode_id IS NULL
    OR waktu_berangkat_terjadwal IS NULL;          -- 0

SELECT ROUND(AVG(menit_keterlambatan), 2) FROM oltp_log_perjalanan;   -- 4.78

SELECT COUNT(*) FROM oltp_log_perjalanan WHERE waktu_tiba_aktual < waktu_berangkat_aktual;
-- 150 trip tiba lewat tengah malam
