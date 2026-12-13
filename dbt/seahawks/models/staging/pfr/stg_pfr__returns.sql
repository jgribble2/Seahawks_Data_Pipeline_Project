WITH source AS (
    SELECT
        *
    FROM
        {{ source('pfr', 'returns') }}
),
cleaned AS (
    SELECT
        pfr_player_id,
        trim(regexp_replace(name_display, '[*+]', '')) AS player_name,
        cast(season AS INT) AS season,
        pos AS position,
        {{ to_number('age') }} AS age,
        {{ to_number('games') }} AS games_played,
        {{ to_number('punt_ret') }} AS punt_returns,
        {{ to_number('punt_ret_yds') }} AS punt_return_yards,
        {{ to_number('punt_ret_td') }} AS punt_return_tds,
        {{ to_number('punt_ret_long') }} AS longest_punt_return,
        {{ to_number('kick_ret') }} AS kick_returns,
        {{ to_number('kick_ret_yds') }} AS kick_return_yards,
        {{ to_number('kick_ret_td') }} AS kick_return_tds,
        {{ to_number('kick_ret_long') }} AS longest_kick_return,
        {{ to_number('all_purpose_yds') }} AS all_purpose_yards,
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