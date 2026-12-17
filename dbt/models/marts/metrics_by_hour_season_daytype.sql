{{ config(tags=['mart']) }}

SELECT
    season,
    day_type,
    hour,

    COUNT(*) AS observation_count,

    COUNT(*) FILTER (
        WHERE functioning_day = TRUE
    ) AS operating_observation_count,

    SUM(rented_bike_count) FILTER (
        WHERE functioning_day = TRUE
    ) AS operating_rentals_total,

    ROUND(
        AVG(rented_bike_count) FILTER (
            WHERE functioning_day = TRUE
        ),
        2
    ) AS avg_rentals_operating

FROM {{ ref('hourly_demand') }}

GROUP BY
    season,
    day_type,
    hour