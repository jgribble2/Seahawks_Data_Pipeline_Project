WITH source AS (
    SELECT
        *
    FROM
        {{ source('pfr', 'rushing_and_receiving') }}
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
        {{ to_number('rush_att') }} AS carries,
        {{ to_number('rush_yds') }} AS rushing_yards,
        {{ to_number('rush_td') }} AS rushing_tds,
        {{ to_number('rush_first_down') }} AS rushing_first_downs,
        {{ to_number('rush_long') }} AS longest_rush,
        {{ to_number('targets') }} AS targets,
        {{ to_number('rec') }} AS receptions,
        {{ to_number('rec_yds') }} AS receiving_yards,
        {{ to_number('rec_td') }} AS receiving_tds,
        {{ to_number('rec_first_down') }} AS receiving_first_downs,
        {{ to_number('rec_long') }} AS longest_reception,
        {{ to_number('touches') }} AS touches,
        {{ to_number('yds_from_scrimmage') }} AS yards_from_scrimmage,
        {{ to_number('rush_receive_td') }} AS scrimmage_tds,
        {{ to_number('fumbles') }} AS fumbles,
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