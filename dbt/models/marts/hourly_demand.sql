{{ config(tags=['mart']) }}

SELECT
    observation_date,
    hour,
    rented_bike_count,

    season,
    holiday,
    functioning_day,

    CAST(
        EXTRACT(ISODOW FROM observation_date)
        AS INTEGER
    ) AS iso_weekday,

    strftime(observation_date, '%A') AS day_of_week,

    CASE
        WHEN EXTRACT(ISODOW FROM observation_date) IN (6, 7)
            THEN 'Weekend'
        ELSE 'Weekday'
    END AS day_type,

    temperature_c,
    humidity_pct,
    wind_speed_m_s,
    visibility_10m,
    dew_point_temperature_c,
    solar_radiation_mj_m2,
    rainfall_mm,
    snowfall_cm,

    quality_flag_humidity_out_of_range,

    CAST(ingested_on AS DATE) AS source_ingested_on

FROM {{ ref('stg_seoul_bike') }}
