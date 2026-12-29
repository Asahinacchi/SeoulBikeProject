{{ config(tags=['mart']) }}

WITH aggregated AS (
    SELECT
        hour,
        COUNT(*) AS observation_count,

        COUNT(*) FILTER (
            WHERE functioning_day = TRUE
        ) AS operating_observation_count,

        SUM(rented_bike_count) AS total_rentals,

        SUM(rented_bike_count) FILTER (
            WHERE functioning_day = TRUE
        ) AS operating_rentals_total,

        AVG(rented_bike_count) FILTER (
            WHERE functioning_day = TRUE
        ) AS avg_rentals_operating

    FROM {{ ref('hourly_demand') }}
    GROUP BY hour
)

SELECT
    *,
    100.0 * operating_rentals_total
    / NULLIF(SUM(operating_rentals_total) OVER (), 0)
        AS share_of_total_rentals_pct
FROM aggregated
