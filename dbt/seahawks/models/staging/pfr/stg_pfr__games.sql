WITH source AS (
    SELECT
        *
    FROM
        {{ source('pfr', 'games') }}
),
cleaned AS (
    SELECT
        cast(season AS INT) AS season,
        week_num AS week_label,
        {{ to_number('week_num') }} AS week,
        {{ to_number('week_num') }} IS NULL AS is_playoff,
        game_date AS game_date_text,
        game_day_of_week,
        opp AS opponent,
        CASE
            WHEN game_location = '@' THEN 'away'
            WHEN game_location = 'N' THEN 'neutral'
            ELSE 'home'
        END AS home_away,
        game_outcome AS result,
        overtime = 'OT' AS is_overtime,
        team_record,
        {{ to_number('pts_off') }} AS points_for,
        {{ to_number('pts_def') }} AS points_against,
        {{ to_number('first_down_off') }} AS first_downs_for,
        {{ to_number('yards_off') }} AS yards_for,
        {{ to_number('pass_yds_off') }} AS passing_yards_for,
        {{ to_number('rush_yds_off') }} AS rushing_yards_for,
        {{ to_number('to_off') }} AS turnovers_committed,
        {{ to_number('first_down_def') }} AS first_downs_allowed,
        {{ to_number('yards_def') }} AS yards_allowed,
        {{ to_number('pass_yds_def') }} AS passing_yards_allowed,
        {{ to_number('rush_yds_def') }} AS rushing_yards_allowed,
        {{ to_number('to_def') }} AS takeaways,
        source_file,
        ingested_at
    FROM
        source
    WHERE
        opp IS NOT NULL
        AND opp NOT LIKE '%Bye%'
)
SELECT
    *
FROM
    cleaned