WITH source AS (
    SELECT
        *
    FROM
        {{ source('pfr', 'punting') }}
),
cleaned AS (
    SELECT
        pfr_player_id,
        trim(regexp_replace(name_display, '[*+]', '')) AS player_name,
        cast(season AS INT) AS season,
        pos AS position,
        {{ to_number('age') }} AS age,
        {{ to_number('games') }} AS games_played,
        {{ to_number('punt') }} AS punts,
        {{ to_number('punt_yds') }} AS punt_yards,
        {{ to_number('punt_long') }} AS longest_punt,
        {{ to_number('punt_net_yds') }} AS punt_net_yards,
        {{ to_number('punt_in_20') }} AS punts_inside_20,
        {{ to_number('punt_tb') }} AS punt_touchbacks,
        {{ to_number('punt_blocked') }} AS punts_blocked,
        {{ to_number('punt_ret_yds_opp') }} AS opponent_return_yards,
        awards,
        source_file,
        ingested_at
    FROM
        source
    WHERE
        name_display IS NOT NULL
        AND name_display NOT LIKE '%Total%'
)
SELECT
    *
FROM
    cleaned