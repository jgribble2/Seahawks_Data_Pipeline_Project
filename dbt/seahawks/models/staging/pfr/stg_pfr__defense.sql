WITH source AS (
    SELECT
        *
    FROM
        {{ source('pfr', 'defense') }}
),
cleaned AS (
    SELECT
        pfr_player_id,
        trim(regexp_replace(name_display, '[*+]', '')) AS player_name,
        cast(season AS INT) AS season,
        pos AS position,
        {{ to_number('age') }} AS age,
        {{ to_number('games') }} AS games_played,
        {{ to_number('games_started') }} AS games_started,
        {{ to_number('sacks', 'decimal(4,1)') }} AS sacks,
        {{ to_number('tackles_combined') }} AS tackles_combined,
        {{ to_number('tackles_solo') }} AS tackles_solo,
        {{ to_number('tackles_assists') }} AS tackles_assists,
        {{ to_number('tackles_loss') }} AS tackles_for_loss,
        {{ to_number('def_int') }} AS interceptions,
        {{ to_number('def_int_yds') }} AS interception_yards,
        {{ to_number('def_int_td') }} AS interception_tds,
        {{ to_number('def_int_long') }} AS longest_interception,
        {{ to_number('pass_defended') }} AS passes_defended,
        {{ to_number('fumbles_forced') }} AS fumbles_forced,
        {{ to_number('fumbles_rec') }} AS fumbles_recovered,
        {{ to_number('fumbles_rec_yds') }} AS fumble_return_yards,
        {{ to_number('fumbles_rec_td') }} AS fumble_return_tds,
        {{ to_number('safety_md') }} AS safeties,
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