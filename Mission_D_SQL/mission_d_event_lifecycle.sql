-- ============================================================
-- MISSION D: EVENT AND TRIP LIFECYCLE PROCESSING
-- Project: Real-Time Mobility Intelligence
-- Platform: Google BigQuery
-- ============================================================

-- 1. RECONSTRUCT LATEST TRIP STATE
CREATE OR REPLACE TABLE
`just-aloe-513205-h8.refined.trip_lifecycle` AS
SELECT
    trip_id,
    event_id AS latest_event_id,
    event_type AS current_trip_state,
    event_timestamp AS state_updated_at,
    source_sequence,
    vehicle_id,
    service_zone
FROM `just-aloe-513205-h8.raw.stream_events`
QUALIFY ROW_NUMBER() OVER (
    PARTITION BY trip_id
    ORDER BY event_timestamp DESC,
             source_sequence DESC,
             event_id DESC
) = 1;


-- 2. CHECK OUT-OF-ORDER SOURCE SEQUENCES
SELECT *
FROM (
    SELECT
        *,
        LAG(source_sequence) OVER (
            PARTITION BY trip_id
            ORDER BY event_timestamp, event_id
        ) AS previous_sequence
    FROM `just-aloe-513205-h8.raw.stream_events`
)
WHERE previous_sequence IS NOT NULL
  AND source_sequence < previous_sequence;


-- 3. CONTROLLED STALE EVENT TEST
-- The test event has an older event timestamp but a
-- higher source sequence than the original events.
CREATE OR REPLACE TABLE
`just-aloe-513205-h8.refined.stream_events_test` AS
SELECT *
FROM `just-aloe-513205-h8.raw.stream_events`

UNION ALL

SELECT
    'ZONE_A' AS service_zone,
    'VEH001' AS vehicle_id,
    TIMESTAMP('2026-12-30 08:09:00+00') AS event_timestamp,
    6 AS source_sequence,
    'ARRIVED' AS event_type,
    'TRIP00001' AS trip_id,
    'EVT_TEST_LATE' AS event_id;


CREATE OR REPLACE TABLE
`just-aloe-513205-h8.refined.trip_lifecycle_test` AS
SELECT
    trip_id,
    event_id AS latest_event_id,
    event_type AS current_trip_state,
    event_timestamp AS state_updated_at,
    source_sequence
FROM `just-aloe-513205-h8.refined.stream_events_test`
QUALIFY ROW_NUMBER() OVER (
    PARTITION BY trip_id
    ORDER BY event_timestamp DESC,
             source_sequence DESC,
             event_id DESC
) = 1;


-- 4. TRIP METRICS AND CANCELLATION STAGE
CREATE OR REPLACE TABLE
`just-aloe-513205-h8.refined.trip_metrics` AS
WITH event_summary AS (
    SELECT
        trip_id,
        MAX(IF(event_type = 'BOOKED',
            event_timestamp, NULL)) AS booked_at,
        MAX(IF(event_type = 'DRIVER_ASSIGNED',
            event_timestamp, NULL)) AS driver_assigned_at,
        MAX(IF(event_type = 'ARRIVED',
            event_timestamp, NULL)) AS arrived_at,
        MAX(IF(event_type = 'STARTED',
            event_timestamp, NULL)) AS started_at,
        MAX(IF(event_type = 'COMPLETED',
            event_timestamp, NULL)) AS completed_at,
        MAX(IF(event_type = 'CANCELLED',
            event_timestamp, NULL)) AS cancelled_at,
        MAX(vehicle_id) AS vehicle_id,
        MAX(service_zone) AS service_zone
    FROM `just-aloe-513205-h8.raw.stream_events`
    GROUP BY trip_id
)
SELECT
    *,
    TIMESTAMP_DIFF(
        completed_at, started_at, MINUTE
    ) AS trip_duration_minutes,
    TIMESTAMP_DIFF(
        arrived_at, booked_at, MINUTE
    ) AS pickup_wait_minutes,
    CASE
        WHEN cancelled_at IS NULL THEN 'Not Cancelled'
        WHEN driver_assigned_at IS NULL
            THEN 'Before Driver Assignment'
        WHEN arrived_at IS NULL
            THEN 'After Driver Assignment'
        ELSE 'After Driver Arrival'
    END AS cancellation_stage
FROM event_summary;


-- 5. VEHICLE UTILISATION
CREATE OR REPLACE TABLE
`just-aloe-513205-h8.refined.vehicle_utilization` AS
WITH observation AS (
    SELECT
        TIMESTAMP_DIFF(
            MAX(event_timestamp),
            MIN(event_timestamp),
            MINUTE
        ) AS observation_minutes
    FROM `just-aloe-513205-h8.raw.stream_events`
),
vehicle_usage AS (
    SELECT
        vehicle_id,
        SUM(
            IF(
                completed_at IS NOT NULL
                AND started_at IS NOT NULL,
                TIMESTAMP_DIFF(
                    completed_at, started_at, MINUTE
                ),
                0
            )
        ) AS occupied_minutes
    FROM `just-aloe-513205-h8.refined.trip_metrics`
    WHERE vehicle_id IS NOT NULL
    GROUP BY vehicle_id
)
SELECT
    v.vehicle_id,
    v.occupied_minutes,
    o.observation_minutes,
    ROUND(
        SAFE_DIVIDE(
            v.occupied_minutes,
            o.observation_minutes
        ) * 100,
        2
    ) AS utilization_percentage
FROM vehicle_usage v
CROSS JOIN observation o;


-- 6. FLAG IMPOSSIBLE COMPLETION SEQUENCES
CREATE OR REPLACE TABLE
`just-aloe-513205-h8.refined.invalid_trip_events` AS
SELECT
    c.trip_id,
    c.event_id,
    c.event_type,
    c.event_timestamp,
    'COMPLETED without a previous STARTED event'
        AS rejection_reason,
    CURRENT_TIMESTAMP() AS flagged_at
FROM `just-aloe-513205-h8.raw.stream_events` c
WHERE c.event_type = 'COMPLETED'
AND NOT EXISTS (
    SELECT 1
    FROM `just-aloe-513205-h8.raw.stream_events` s
    WHERE s.trip_id = c.trip_id
      AND s.event_type = 'STARTED'
      AND (
          s.event_timestamp < c.event_timestamp
          OR (
              s.event_timestamp = c.event_timestamp
              AND s.source_sequence < c.source_sequence
          )
      )
);


-- 7. EVENT-TIME DEMAND BY ZONE AND FIVE-MINUTE INTERVAL
CREATE OR REPLACE TABLE
`just-aloe-513205-h8.refined.zone_demand_5min` AS
SELECT
    service_zone,
    TIMESTAMP_SECONDS(
        DIV(UNIX_SECONDS(event_timestamp), 300) * 300
    ) AS interval_start,
    COUNT(DISTINCT trip_id) AS trip_demand,
    COUNT(*) AS booking_events
FROM `just-aloe-513205-h8.raw.stream_events`
WHERE event_type = 'BOOKED'
GROUP BY service_zone, interval_start;


-- 8. CONTROLLED LATE-EVENT BACKFILL
CREATE OR REPLACE TABLE
`just-aloe-513205-h8.refined.trip_lifecycle_backfill` AS
SELECT
    trip_id,
    event_id AS latest_event_id,
    event_type AS current_trip_state,
    event_timestamp AS state_updated_at,
    source_sequence
FROM `just-aloe-513205-h8.refined.stream_events_test`
QUALIFY ROW_NUMBER() OVER (
    PARTITION BY trip_id
    ORDER BY event_timestamp DESC,
             source_sequence DESC,
             event_id DESC
) = 1;


-- NOTES:
-- Trip state is selected by event timestamp, then source
-- sequence and event ID for deterministic tie-breaking.
--
-- The late-event test and backfill use controlled sample
-- data. They are table-rebuild simulations, not a deployed
-- streaming MERGE implementation.
--
-- Vehicle utilisation is calculated over the sample
-- observation window, not a full operational fleet period.
--
-- pickup_wait_minutes represents booking-to-arrival time.
