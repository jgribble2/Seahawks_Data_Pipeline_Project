WITH source AS (
    SELECT
        *
    FROM
        {{ source('nflverse', 'team_stats') }}
),
cleaned AS (
    SELECT
        season,
        week,
        season_type,
        team,
        opponent_team,
        completions,
        attempts,
        passing_yards,
        passing_tds,
        passing_interceptions AS interceptions,
        sacks_suffered AS times_sacked,
        carries,
        rushing_yards,
        rushing_tds,
        def_sacks,
        def_interceptions,
        ingested_at
    FROM
        source
    WHERE
        team = 'SEA'
        OR opponent_team = 'SEA'
)
SELECT
    *
FROM
    cleaned