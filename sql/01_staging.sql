-- 01_staging.sql
-- Final Project BI Minggu 15 | Kelompok 2 TI-3E
-- Urutan: 01_staging.sql -> 02_load_csv.sql -> 03_oltp.sql -> 04_etl5_dim_waktu_periode_moda.sql -> 05_etl4_dim_rute_moda_scd.sql -> 06_etl1_fact_perjalanan_moda.sql -> 07_etl2_fact_trip_lifecycle.sql -> 08_etl3_fact_performa_rute_harian.sql

-- 01_staging.sql  (jalankan di MySQL Workbench)
DROP DATABASE IF EXISTS db_oltp_transportasi;
CREATE DATABASE db_oltp_transportasi
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE DATABASE IF NOT EXISTS db_dw_transportasi
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE db_oltp_transportasi;

CREATE TABLE stg_trip (
  trip_id VARCHAR(20), transit_mode VARCHAR(50), origin_station VARCHAR(60),
  destination_station VARCHAR(60), travel_date VARCHAR(20), departure_time VARCHAR(10),
  arrival_time VARCHAR(10), scheduled_duration_minutes VARCHAR(10),
  actual_duration_minutes VARCHAR(10), delay_minutes VARCHAR(10),
  ticket_fare_idr VARCHAR(15), passenger_load_factor_pct VARCHAR(10),
  payment_method VARCHAR(50), feeder_connection_used VARCHAR(60),
  passenger_segment VARCHAR(60), peak_hour_category VARCHAR(60),
  transit_efficiency_index VARCHAR(10), crowding_discomfort_score VARCHAR(10),
  fare_to_speed_ratio VARCHAR(10), carbon_emission_savings_kg VARCHAR(10),
  first_last_mile_friction_index VARCHAR(10), service_reliability_tier VARCHAR(60),
  transit_satisfaction_class VARCHAR(50), primary_service_friction_driver VARCHAR(60),
  cot_transit_logistics_rationale TEXT, confidence_score VARCHAR(10)
);
