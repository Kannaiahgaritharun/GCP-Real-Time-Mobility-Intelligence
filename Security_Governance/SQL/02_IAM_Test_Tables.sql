-- Synthetic data for IAM validation

CREATE OR REPLACE TABLE
`strong-pursuit-519305-r8.citypulse_raw.iam_test_raw`
AS
SELECT
    'T001' AS trip_id,
    'R001' AS rider_id,
    'Zone_A' AS service_zone,
    250.00 AS fare,
    'COMPLETED' AS trip_status;

CREATE OR REPLACE TABLE
`strong-pursuit-519305-r8.citypulse_mart.iam_test_mart`
AS
SELECT
    'Zone_A' AS service_zone,
    1 AS total_trips,
    250.00 AS total_revenue;

SELECT *
FROM
`strong-pursuit-519305-r8.citypulse_mart.iam_test_mart`;
