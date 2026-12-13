WITH source AS (
    SELECT
        *
    FROM
        {{ source('pfr', 'coaches') }}
),
cleaned AS (
    SELECT
        cast(season AS INT) AS season,
        CASE role
            WHEN 'Coach' THEN 'head_coach'
            WHEN 'Offensive Coordinator' THEN 'offensive_coordinator'
            WHEN 'Defensive Coordinator' THEN 'defensive_coordinator'
        END AS role,
        trim(coach_name) AS coach_name,
        raw_text,
        source_file,
        ingested_at
    FROM
        source
)
SELECT
    *
FROM
    cleaned