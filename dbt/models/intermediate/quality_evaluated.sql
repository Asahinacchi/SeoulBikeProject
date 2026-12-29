{{ config(materialized='view') }}

WITH raw_data AS (

    SELECT *
    FROM {{ source('raw', 'seoul_bike') }}

),

keyed AS (

    SELECT
        *,
        COUNT(*) OVER (
            PARTITION BY "Date", "Hour"
        ) AS date_hour_count
    FROM raw_data

),

quality_flags AS (

    SELECT
        * EXCLUDE (date_hour_count),

        -- Q01: повторяющийся бизнес-ключ.
        COALESCE(
            date_hour_count > 1,
            FALSE
        ) AS q_unique_date_hour,

        -- Q02: отсутствие количества аренд.
        ("Rented Bike Count" IS NULL)
            AS q_required_rented_bike_count,

        -- Q03: недопустимый час.
        (
            "Hour" IS NULL
            OR "Hour" < 0
            OR "Hour" > 23
        ) AS q_hour_in_valid_range,

        -- Q04: отрицательное количество аренд.
        COALESCE(
            "Rented Bike Count" < 0,
            FALSE
        ) AS q_non_negative_rented_bike_count,

        -- Q05: влажность вне диапазона 0–100%.
        (
            "Humidity(%)" IS NULL
            OR "Humidity(%)" < 0
            OR "Humidity(%)" > 100
        ) AS q_humidity_in_valid_range,

        -- Q06: аренды при неработающей системе.
        COALESCE(
            "Functioning Day" = FALSE
            AND "Rented Bike Count" <> 0,
            FALSE
        ) AS q_closed_system_zero_rentals

    FROM keyed

)

SELECT *
FROM quality_flags
