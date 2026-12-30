-- Rider ID pseudonymization using SHA256

CREATE OR REPLACE VIEW
`strong-pursuit-519305-r8.citypulse_mart.secure_trip_analytics`
AS
SELECT
    trip_id,
    TO_HEX(SHA256(CAST(rider_id AS STRING)))
        AS masked_rider_id,
    fare,
    trip_status
FROM
`strong-pursuit-519305-r8.citypulse_raw.iam_test_raw`;

SELECT *
FROM
`strong-pursuit-519305-r8.citypulse_mart.secure_trip_analytics`;
