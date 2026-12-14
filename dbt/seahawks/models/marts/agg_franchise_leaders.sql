WITH careers AS (
    SELECT
        player_key,
        player_name,
        primary_position,
        first_season,
        last_season,
        cast(passing_yards AS DOUBLE) AS passing_yards,
        cast(passing_tds AS DOUBLE) AS passing_tds,
        cast(rushing_yards AS DOUBLE) AS rushing_yards,
        cast(rushing_tds AS DOUBLE) AS rushing_tds,
        cast(receptions AS DOUBLE) AS receptions,
        cast(receiving_yards AS DOUBLE) AS receiving_yards,
        cast(receiving_tds AS DOUBLE) AS receiving_tds,
        cast(def_sacks AS DOUBLE) AS def_sacks,
        cast(def_interceptions AS DOUBLE) AS def_interceptions,
        cast(fg_made AS DOUBLE) AS fg_made,
        cast(pro_bowls AS DOUBLE) AS pro_bowls,
        cast(all_pros AS DOUBLE) AS all_pros
    FROM
        {{ ref('agg_player_careers') }}
),
unpivoted AS (
    SELECT
        *
    FROM
        careers
        UNPIVOT (
            stat_value FOR stat_name IN (
                passing_yards,
                passing_tds,
                rushing_yards,
                rushing_tds,
                receptions,
                receiving_yards,
                receiving_tds,
                def_sacks,
                def_interceptions,
                fg_made,
                pro_bowls,
                all_pros
            )
        )
),
ranked AS (
    SELECT
        stat_name,
        rank() OVER (PARTITION BY stat_name ORDER BY stat_value DESC) AS franchise_rank,
        player_key,
        player_name,
        primary_position,
        first_season,
        last_season,
        stat_value
    FROM
        unpivoted
    WHERE
        stat_value > 0
)
SELECT
    *
FROM
    ranked
WHERE
    franchise_rank <= 25