WITH mart AS (
    SELECT *
    FROM {{ ref('hourly_demand') }}
),

invalid_rows AS (
    SELECT
        'null_observation_date' AS failure_reason,
        CAST(hour AS VARCHAR) AS record_key
    FROM mart
    WHERE observation_date IS NULL

    UNION ALL

    SELECT
        'hour_out_of_range',
        CAST(hour AS VARCHAR)
    FROM mart
    WHERE hour IS NULL OR hour < 0 OR hour > 23

    UNION ALL

    SELECT
        'invalid_day_type',
        CAST(day_type AS VARCHAR)
    FROM mart
    WHERE day_type IS NULL
       OR day_type NOT IN ('Weekday', 'Weekend')

    UNION ALL

    SELECT
        'duplicate_date_hour',
        CAST(observation_date AS VARCHAR)
            || ' / '
            || CAST(hour AS VARCHAR)
    FROM mart
    GROUP BY observation_date, hour
    HAVING COUNT(*) > 1
)

SELECT *
FROM invalid_rows