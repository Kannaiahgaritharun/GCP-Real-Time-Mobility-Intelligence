-- ============================================================
-- MISSION C: BIGQUERY WAREHOUSE DESIGN
-- Project: Real-Time Mobility Intelligence
-- Platform: Google BigQuery
-- ============================================================

-- 1. DATASET STRUCTURE
-- Datasets raw, refined and mart were created in BigQuery.

-- 2. LOAD TRIP DATA WITH INGESTION METADATA
CREATE OR REPLACE TABLE
`just-aloe-513205-h8.refined.trips`
PARTITION BY DATE(booking_time)
CLUSTER BY vehicle_id, pickup_zone
AS
SELECT
    *,
    CURRENT_TIMESTAMP() AS ingestion_timestamp,
    'trips.csv' AS source_file,
    'batch_001' AS batch_id
FROM `just-aloe-513205-h8.raw.trips`;


-- 3. DATA QUALITY AND PROFILING
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT trip_id) AS unique_trip_ids,
    COUNT(*) - COUNT(DISTINCT trip_id) AS duplicate_records,
    COUNTIF(trip_id IS NULL) AS missing_trip_ids,
    COUNTIF(booking_time IS NULL) AS missing_booking_times,
    COUNTIF(trip_fare IS NULL) AS missing_fares,
    COUNTIF(trip_fare < 0) AS negative_fares
FROM `just-aloe-513205-h8.raw.trips`;


-- 4. DEDUPLICATION USING ROW_NUMBER
SELECT *
FROM (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY trip_id
            ORDER BY booking_time DESC
        ) AS row_num
    FROM `just-aloe-513205-h8.raw.trips`
)
WHERE row_num = 1;


-- 5. INCREMENTAL UPDATE SIMULATION
-- Actual MERGE was restricted by the BigQuery Sandbox.
-- The following demonstrates a deduplicated table rebuild.

CREATE OR REPLACE TABLE
`just-aloe-513205-h8.refined.trip_updates` AS
SELECT *
FROM `just-aloe-513205-h8.raw.trips`
WHERE trip_id IN (
    SELECT trip_id
    FROM `just-aloe-513205-h8.raw.trips`
    ORDER BY trip_id
    LIMIT 100
);

CREATE OR REPLACE TABLE
`just-aloe-513205-h8.refined.trips_updated`
PARTITION BY DATE(booking_time)
CLUSTER BY vehicle_id, pickup_zone
AS
SELECT * EXCEPT(row_num)
FROM (
    SELECT
        t.*,
        ROW_NUMBER() OVER (
            PARTITION BY trip_id
            ORDER BY booking_time DESC
        ) AS row_num
    FROM (
        SELECT * FROM `just-aloe-513205-h8.raw.trips`
        UNION ALL
        SELECT * FROM `just-aloe-513205-h8.refined.trip_updates`
    ) AS t
)
WHERE row_num = 1;


-- 6. REJECTED RECORDS TABLE
CREATE OR REPLACE TABLE
`just-aloe-513205-h8.refined.rejected_events` AS
SELECT
    *,
    CASE
        WHEN trip_id IS NULL THEN 'Missing trip ID'
        WHEN booking_time IS NULL THEN 'Missing booking time'
        WHEN trip_fare < 0 THEN 'Negative trip fare'
    END AS rejection_reason,
    CURRENT_TIMESTAMP() AS rejected_at
FROM `just-aloe-513205-h8.raw.trips`
WHERE
    trip_id IS NULL
    OR booking_time IS NULL
    OR trip_fare < 0;


-- 7. PROCESSING RUN AUDIT TABLE
CREATE OR REPLACE TABLE
`just-aloe-513205-h8.refined.processing_run_audit` AS
SELECT
    'RUN_001' AS run_id,
    'Mobility Data Pipeline' AS pipeline_name,
    'raw.trips' AS source_table,
    'refined.trips' AS target_table,
    'SUCCESS' AS run_status,
    COUNT(*) AS records_processed,
    CURRENT_TIMESTAMP() AS execution_timestamp,
    'Initial trip data processing' AS remarks
FROM `just-aloe-513205-h8.raw.trips`;


-- 8. WAREHOUSE DESIGN DOCUMENTATION
-- raw.trips:
-- Grain: One source record per trip.
-- Business key: trip_id.
--
-- refined.trips:
-- Grain: One processed record per trip.
-- Business key: trip_id.
-- Partition: DATE(booking_time).
-- Clustering: vehicle_id, pickup_zone.
--
-- refined.trip_updates:
-- Grain: One incoming trip update.
-- Business key: trip_id.
--
-- refined.trips_updated:
-- Grain: One deduplicated record per trip.
-- Business key: trip_id.
--
-- refined.rejected_events:
-- Grain: One rejected source trip record.
-- Business key: trip_id.
--
-- refined.processing_run_audit:
-- Grain: One record per pipeline execution.
-- Business key: run_id.
--
-- Note: The upsert is simulated using UNION ALL and
-- ROW_NUMBER. An actual MERGE was blocked by Sandbox
-- billing restrictions.
