SELECT
    d.player_key,
    d.player_name,
    d.primary_position,
    d.first_season,
    d.last_season,
    d.seasons_with_seattle,
    d.games_with_seattle,
    sum(f.completions) AS completions,
    sum(f.attempts) AS attempts,
    sum(f.passing_yards) AS passing_yards,
    sum(f.passing_tds) AS passing_tds,
    sum(f.interceptions) AS interceptions,
    sum(f.carries) AS carries,
    sum(f.rushing_yards) AS rushing_yards,
    sum(f.rushing_tds) AS rushing_tds,
    sum(f.receptions) AS receptions,
    sum(f.receiving_yards) AS receiving_yards,
    sum(f.receiving_tds) AS receiving_tds,
    sum(f.def_sacks) AS def_sacks,
    sum(f.def_interceptions) AS def_interceptions,
    sum(f.def_tackles_solo) AS def_tackles_solo,
    sum(f.def_fumbles_forced) AS def_fumbles_forced,
    sum(f.fg_made) AS fg_made,
    sum(f.fg_att) AS fg_att,
    sum(CASE WHEN f.is_pro_bowl THEN 1 ELSE 0 END) AS pro_bowls,
    sum(CASE WHEN f.is_all_pro THEN 1 ELSE 0 END) AS all_pros
FROM
    {{ ref('dim_players') }} d
    INNER JOIN {{ ref('fct_player_seasons') }} f
        ON d.player_key = f.player_key
GROUP BY
    d.player_key,
    d.player_name,
    d.primary_position,
    d.first_season,
    d.last_season,
    d.seasons_with_seattle,
    d.games_with_seattle