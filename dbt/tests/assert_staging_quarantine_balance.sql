WITH counts AS (
    SELECT
        (SELECT COUNT(*)
         FROM {{ source('raw', 'seoul_bike') }}) AS raw_count,

        (SELECT COUNT(*)
         FROM {{ ref('stg_seoul_bike') }}) AS staging_count,

        (SELECT COUNT(*)
         FROM {{ ref('quarantine_seoul_bike') }}) AS quarantine_count
)

SELECT *
FROM counts
WHERE raw_count <> staging_count + quarantine_count