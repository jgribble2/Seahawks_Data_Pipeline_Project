WITH source AS (
    SELECT
        *
    FROM
        {{ source('nflverse', 'player_stats') }}
),
cleaned AS (
    SELECT
        player_id,
        player_display_name AS player_name,
        position,
        position_group,
        season,
        week,
        season_type,
        game_id,
        team,
        opponent_team,
        completions,
        attempts,
        passing_yards,
        passing_tds,
        passing_interceptions AS interceptions,
        sacks_suffered AS times_sacked,
        sack_yards_lost,
        carries,
        rushing_yards,
        rushing_tds,
        rushing_fumbles,
        receptions,
        targets,
        receiving_yards,
        receiving_tds,
        def_tackles_solo,
        def_tackles_with_assist,
        def_sacks,
        def_interceptions,
        def_pass_defended,
        def_fumbles_forced,
        fg_made,
        fg_att,
        pat_made,
        pat_att,
        ingested_at
    FROM
        source
    WHERE
        (team = 'SEA' OR opponent_team = 'SEA')
        AND player_id IS NOT NULL
)
SELECT
    *
FROM
    cleaned