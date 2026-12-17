{{ config(tags=['staging']) }}

SELECT
    "Date" AS observation_date,
    "Rented Bike Count" AS rented_bike_count,
    "Hour" AS hour,

    "Temperature(°C)" AS temperature_c,
    "Humidity(%)" AS humidity_pct,
    "Wind speed (m/s)" AS wind_speed_m_s,
    "Visibility (10m)" AS visibility_10m,
    "Dew point temperature(°C)" AS dew_point_temperature_c,
    "Solar Radiation (MJ/m2)" AS solar_radiation_mj_m2,
    "Rainfall(mm)" AS rainfall_mm,
    "Snowfall (cm)" AS snowfall_cm,

    "Seasons" AS season,
    "Holiday" AS holiday,
    "Functioning Day" AS functioning_day,

    ingested_on,

    q_humidity_in_valid_range
        AS quality_flag_humidity_out_of_range

FROM {{ ref('quality_evaluated') }}

WHERE NOT (
    COALESCE(q_unique_date_hour, FALSE)
    OR COALESCE(q_required_rented_bike_count, FALSE)
    OR COALESCE(q_hour_in_valid_range, FALSE)
    OR COALESCE(q_non_negative_rented_bike_count, FALSE)
    OR COALESCE(q_closed_system_zero_rentals, FALSE)
)
