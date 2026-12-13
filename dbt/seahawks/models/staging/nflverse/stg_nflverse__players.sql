WITH source AS (
    SELECT
        *
    FROM
        {{ source('nflverse', 'players') }}
),
cleaned AS (
    SELECT
        gsis_id AS player_id,
        display_name AS player_name,
        first_name,
        last_name,
        position,
        position_group,
        cast(birth_date AS DATE) AS birth_date,
        pfr_id AS pfr_player_id,
        espn_id,
        ingested_at
    FROM
        source
)
SELECT
    *
FROM
    cleaned