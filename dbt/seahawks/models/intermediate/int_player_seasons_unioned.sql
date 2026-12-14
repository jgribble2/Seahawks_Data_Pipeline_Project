WITH pfr_keys AS (
    SELECT
        pfr_player_id,
        season
    FROM (
        SELECT pfr_player_id, season FROM {{ ref('stg_pfr__passing') }}
        UNION
        SELECT pfr_player_id, season FROM {{ ref('stg_pfr__rushing_and_receiving') }}
        UNION
        SELECT pfr_player_id, season FROM {{ ref('stg_pfr__defense') }}
        UNION
        SELECT pfr_player_id, season FROM {{ ref('stg_pfr__kicking') }}
    )
    WHERE
        SEASON <= 1998

),
pfr_seasons AS (
    SELECT
        m.player_key,
        m.player_name,
        k.season,
        'pfr' AS source,
        coalesce(p.position, r.position, d.position, kk.position) AS position,
        greatest(p.games_played, r.games_played, d.games_played, kk.games_played) AS games_played,
        p.completions,
        p.attempts,
        p.passing_yards,
        p.passing_tds,
        p.interceptions,
        p.times_sacked,
        r.carries,
        r.rushing_yards,
        r.rushing_tds,
        r.targets,
        r.receptions,
        r.receiving_yards,
        r.receiving_tds,
        d.sacks AS def_sacks,
        d.interceptions AS def_interceptions,
        d.tackles_solo AS def_tackles_solo,
        d.tackles_assists AS def_tackles_assists,
        d.passes_defended AS def_passes_defended,
        d.fumbles_forced AS def_fumbles_forced,
        kk.fg_made,
        kk.fg_att,
        kk.pat_made,
        kk.pat_att
    FROM
        pfr_keys k
        LEFT JOIN {{ ref('stg_pfr__passing') }} p
            ON k.pfr_player_id = p.pfr_player_id AND k.season = p.season
        LEFT JOIN {{ ref('stg_pfr__rushing_and_receiving') }} r
            ON k.pfr_player_id = r.pfr_player_id AND k.season = r.season
        LEFT JOIN {{ ref('stg_pfr__defense') }} d
            ON k.pfr_player_id = d.pfr_player_id AND k.season = d.season
        LEFT JOIN {{ ref('stg_pfr__kicking') }} kk
            ON k.pfr_player_id = kk.pfr_player_id AND k.season = kk.season
        LEFT JOIN {{ ref('int_player_id_map') }} m
            ON k.pfr_player_id = m.pfr_player_id
),
nflverse_seasons AS (
    SELECT
        m.player_key,
        m.player_name,
        g.season,
        'nflverse' AS source,
        max(g.position) AS position,
        count(DISTINCT g.game_id) AS games_played,
        sum(g.completions) AS completions,
        sum(g.attempts) AS attempts,
        sum(g.passing_yards) AS passing_yards,
        sum(g.passing_tds) AS passing_tds,
        sum(g.interceptions) AS interceptions,
        sum(g.times_sacked) AS times_sacked,
        sum(g.carries) AS carries,
        sum(g.rushing_yards) AS rushing_yards,
        sum(g.rushing_tds) AS rushing_tds,
        sum(g.targets) AS targets,
        sum(g.receptions) AS receptions,
        sum(g.receiving_yards) AS receiving_yards,
        sum(g.receiving_tds) AS receiving_tds,
        sum(g.def_sacks) AS def_sacks,
        sum(g.def_interceptions) AS def_interceptions,
        sum(g.def_tackles_solo) AS def_tackles_solo,
        sum(g.def_tackles_with_assist) AS def_tackles_assists,
        sum(g.def_pass_defended) AS def_passes_defended,
        sum(g.def_fumbles_forced) AS def_fumbles_forced,
        sum(g.fg_made) AS fg_made,
        sum(g.fg_att) AS fg_att,
        sum(g.pat_made) AS pat_made,
        sum(g.pat_att) AS pat_att
    FROM
        {{ ref('stg_nflverse__player_games') }} g
        LEFT JOIN {{ ref('int_player_id_map') }} m
            ON g.player_id = m.nflverse_player_id
    WHERE
        g.team = 'SEA'
        AND g.season_type = 'REG'
    GROUP BY
        m.player_key,
        m.player_name,
        g.season
)
SELECT
    *
FROM
    pfr_seasons
UNION ALL
SELECT
    *
FROM
    nflverse_seasons