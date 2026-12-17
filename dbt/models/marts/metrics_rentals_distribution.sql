{{ config(tags=['mart']) }}

SELECT *
FROM {{ ref('hourly_demand') }}
WHERE functioning_day = TRUE