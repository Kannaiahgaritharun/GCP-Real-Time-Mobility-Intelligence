-- Generate 100,000 synthetic trip records

CREATE OR REPLACE TABLE
`strong-pursuit-519305-r8.citypulse_refined.cost_optimization_test`
PARTITION BY trip_date
CLUSTER BY service_zone, vehicle_id
AS
SELECT
    CONCAT('T', CAST(id AS STRING)) AS trip_id,
    DATE_SUB(
        CURRENT_DATE(),
        INTERVAL MOD(id, 30) DAY
    ) AS trip_date,
    CONCAT('Zone_', CAST(MOD(id, 10) AS STRING))
        AS service_zone,
    CONCAT('V', CAST(MOD(id, 500) AS STRING))
        AS vehicle_id,
    ROUND(100 + RAND() * 900, 2) AS fare
FROM UNNEST(GENERATE_ARRAY(1, 100000)) AS id;

-- Validate record count

SELECT COUNT(*) AS total_records
FROM
`strong-pursuit-519305-r8.citypulse_refined.cost_optimization_test`;

-- Query without partition filtering

SELECT
    service_zone,
    COUNT(*) AS total_trips,
    SUM(fare) AS total_revenue
FROM
`strong-pursuit-519305-r8.citypulse_refined.cost_optimization_test`
GROUP BY service_zone;

-- Optimized query with partition filtering

SELECT
    service_zone,
    COUNT(*) AS total_trips,
    SUM(fare) AS total_revenue
FROM
`strong-pursuit-519305-r8.citypulse_refined.cost_optimization_test`
WHERE trip_date = CURRENT_DATE()
GROUP BY service_zone;

-- Observed performance:
-- Before: 1.53 MB, 299 ms
-- After: 78.12 KB, 185 ms
-- Both queries reported 10 MB billed.
-- The filtered query covers fewer dates.
