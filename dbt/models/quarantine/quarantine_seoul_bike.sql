{{ config(
    materialized='external',
    format='parquet',
    tags=['quarantine']
) }}

SELECT
    "Date",
    "Rented Bike Count",
    "Hour",
    "Temperature(°C)",
    "Humidity(%)",
    "Wind speed (m/s)",
    "Visibility (10m)",
    "Dew point temperature(°C)",
    "Solar Radiation (MJ/m2)",
    "Rainfall(mm)",
    "Snowfall (cm)",
    "Seasons",
    "Holiday",
    "Functioning Day",
    ingested_on,

    concat_ws('; ',
        CASE WHEN q_unique_date_hour
            THEN 'unique_date_hour' END,
        CASE WHEN q_required_rented_bike_count
            THEN 'required_rented_bike_count' END,
        CASE WHEN q_hour_in_valid_range
            THEN 'hour_in_valid_range' END,
        CASE WHEN q_non_negative_rented_bike_count
            THEN 'non_negative_rented_bike_count' END,
        CASE WHEN q_closed_system_zero_rentals
            THEN 'closed_system_zero_rentals' END
    ) AS quality_rule_ids,

    concat_ws('; ',
        CASE WHEN q_unique_date_hour
            THEN 'Повторяющийся ключ Date + Hour' END,
        CASE WHEN q_required_rented_bike_count
            THEN 'Отсутствует количество аренд' END,
        CASE WHEN q_hour_in_valid_range
            THEN 'Час вне диапазона 0–23 или отсутствует' END,
        CASE WHEN q_non_negative_rented_bike_count
            THEN 'Отрицательное количество аренд' END,
        CASE WHEN q_closed_system_zero_rentals
            THEN 'Количество аренд при неработающей системе' END
    ) AS quarantine_reason

FROM {{ ref('quality_evaluated') }}

WHERE
    COALESCE(q_unique_date_hour, FALSE)
    OR COALESCE(q_required_rented_bike_count, FALSE)
    OR COALESCE(q_hour_in_valid_range, FALSE)
    OR COALESCE(q_non_negative_rented_bike_count, FALSE)
    OR COALESCE(q_closed_system_zero_rentals, FALSE)
