DROP DATABASE IF EXISTS data_yellow_v2 CASCADE;
DROP DATABASE IF EXISTS data_yellow_v3 CASCADE;
DROP DATABASE IF EXISTS data_yellow_v4 CASCADE;

set hive.stats.autogather=false;
set hive.vectorized.execution.enabled=false;
set parquet.timestamp.skip.conversion=true;
set hive.parquet.timestamp.skip.conversion=true;

CREATE DATABASE IF NOT EXISTS data_yellow_v5;
USE data_yellow_v5;

CREATE EXTERNAL TABLE IF NOT EXISTS yellow_tripdata (
    VendorID              INT,
    tpep_pickup_datetime  BIGINT,
    tpep_dropoff_datetime BIGINT,
    passenger_count       FLOAT,
    trip_distance         DOUBLE,
    RatecodeID            FLOAT,
    store_and_fwd_flag    STRING,
    PULocationID          INT,
    DOLocationID          INT,
    payment_type          INT,
    fare_amount           DOUBLE,
    extra                 FLOAT,
    mta_tax               FLOAT,
    tip_amount            FLOAT,
    tolls_amount          FLOAT,
    improvement_surcharge FLOAT,
    total_amount          DOUBLE,
    congestion_surcharge  FLOAT,
    Airport_fee           FLOAT,
    cbd_congestion_fee    FLOAT
)
STORED AS PARQUET
LOCATION '/user/hadoop/nyc_data_raw/'
TBLPROPERTIES ("parquet.timestamp.skip.conversion"="true");

CREATE TABLE IF NOT EXISTS yellow_tripdata_part (
    tpep_pickup_datetime  BIGINT,
    tpep_dropoff_datetime BIGINT,
    passenger_count       FLOAT,
    trip_distance         DOUBLE,
    payment_type          INT,
    total_amount          DOUBLE
)
PARTITIONED BY (vendor_id INT)
STORED AS PARQUET
TBLPROPERTIES ("parquet.timestamp.skip.conversion"="true");

SET hive.exec.dynamic.partition = true;
SET hive.exec.dynamic.partition.mode = nonstrict;

INSERT OVERWRITE TABLE yellow_tripdata_part PARTITION (vendor_id)
SELECT
    tpep_pickup_datetime,
    tpep_dropoff_datetime,
    passenger_count,
    trip_distance,
    payment_type,
    total_amount,
    VendorID AS vendor_id
FROM yellow_tripdata;

SELECT 'Total de viajes' AS metrica, COUNT(1) AS valor
FROM yellow_tripdata_part;

SELECT 'Total recaudado ($)' AS metrica, SUM(total_amount) AS valor
FROM yellow_tripdata_part;

SELECT vendor_id, AVG(trip_distance) AS distancia_promedio
FROM yellow_tripdata_part
GROUP BY vendor_id;

SELECT payment_type, COUNT(1) AS cantidad_viajes
FROM yellow_tripdata_part
GROUP BY payment_type
ORDER BY cantidad_viajes DESC;

SELECT payment_type, AVG(passenger_count) AS pasajeros_promedio
FROM yellow_tripdata_part
GROUP BY payment_type;

SELECT vendor_id, trip_distance, total_amount
FROM yellow_tripdata_part
ORDER BY total_amount DESC
LIMIT 10;