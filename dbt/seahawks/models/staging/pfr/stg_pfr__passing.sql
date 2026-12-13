WITH source AS (
    SELECT
        *
    FROM
        {{ source('pfr', 'passing') }}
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
        qb_rec AS qb_record,
        {{ to_number('pass_cmp') }} AS completions,
        {{ to_number('pass_att') }} AS attempts,
        {{ to_number('pass_yds') }} AS passing_yards,
        {{ to_number('pass_td') }} AS passing_tds,
        {{ to_number('pass_int') }} AS interceptions,
        {{ to_number('pass_first_down') }} AS passing_first_downs,
        {{ to_number('pass_long') }} AS longest_pass,
        {{ to_number('pass_rating', 'decimal(5,1)') }} AS passer_rating,
        {{ to_number('pass_sacked') }} AS times_sacked,
        {{ to_number('pass_sacked_yds') }} AS sack_yards_lost,
        {{ to_number('comebacks') }} AS fourth_quarter_comebacks,
        {{ to_number('gwd') }} AS game_winning_drives,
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