WITH source AS (
    SELECT
        *
    FROM
        {{ source('nflverse', 'schedules') }}
),
cleaned AS (
    SELECT
        game_id,
        season,
        game_type,
        week,
        cast(gameday AS DATE) AS game_date,
        home_team,
        home_score,
        away_team,
        away_score,
        overtime,
        home_coach,
        away_coach,
        stadium,
        ingested_at
    FROM
        source
    WHERE
        home_team = 'SEA'
        OR away_team = 'SEA'
)
SELECT
    *
FROM
    cleaned