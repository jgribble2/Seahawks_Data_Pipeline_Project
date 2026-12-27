WITH player_games AS (
    SELECT
        player_id,
        season,
        week,
        season_type,
        opponent_team,
        completions,
        attempts,
        passing_yards,
        passing_tds,
        interceptions,
        carries,
        rushing_yards,
        rushing_tds,
        receptions,
        receiving_yards,
        receiving_tds,
        def_sacks,
        def_interceptions,
        def_tackles_solo,
        def_fumbles_forced,
        fg_made,
        fg_att
    FROM
        {{ ref('stg_nflverse__player_games') }}
    WHERE
        team = 'SEA'
),
games AS (
    SELECT
        game_id,
        season,
        week,
        game_date,
        home_team,
        away_team,
        home_score,
        away_score
    FROM
        {{ ref('stg_nflverse__games') }}
    WHERE
        home_team = 'SEA'
        OR away_team = 'SEA'
),
cleaned AS (
    SELECT
        coalesce(m.player_key, pg.player_id) AS player_key,
        g.game_id,
        pg.season,
        pg.week,
        pg.season_type,
        g.game_date,
        pg.opponent_team AS opponent,
        CASE WHEN g.home_team = 'SEA' THEN 'Home' ELSE 'Away' END AS home_away,
        CASE WHEN g.home_team = 'SEA' THEN g.home_score ELSE g.away_score END AS seahawks_score,
        CASE WHEN g.home_team = 'SEA' THEN g.away_score ELSE g.home_score END AS opponent_score,
        CASE
            WHEN g.home_score IS NULL THEN NULL
            WHEN g.home_score = g.away_score THEN 'T'
            WHEN (g.home_team = 'SEA' AND g.home_score > g.away_score)
                OR (g.away_team = 'SEA' AND g.away_score > g.home_score) THEN 'W'
            ELSE 'L'
        END AS result,
        pg.completions,
        pg.attempts,
        pg.passing_yards,
        pg.passing_tds,
        pg.interceptions,
        pg.carries,
        pg.rushing_yards,
        pg.rushing_tds,
        pg.receptions,
        pg.receiving_yards,
        pg.receiving_tds,
        pg.def_sacks,
        pg.def_interceptions,
        pg.def_tackles_solo,
        pg.def_fumbles_forced,
        pg.fg_made,
        pg.fg_att,
        current_timestamp() AS dbt_built_at
    FROM
        player_games pg
        LEFT JOIN games g
            ON pg.season = g.season
            AND pg.week = g.week
        LEFT JOIN {{ ref('int_player_id_map') }} m
            ON pg.player_id = m.nflverse_player_id
)
SELECT
    *
FROM
    cleaned;