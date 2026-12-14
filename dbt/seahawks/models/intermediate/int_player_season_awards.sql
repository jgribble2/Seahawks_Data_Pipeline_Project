WITH pfr_awards AS (
    SELECT pfr_player_id, season, awards FROM {{ ref('stg_pfr__passing') }}
    UNION
    SELECT pfr_player_id, season, awards FROM {{ ref('stg_pfr__rushing_and_receiving') }}
    UNION
    SELECT pfr_player_id, season, awards FROM {{ ref('stg_pfr__defense') }}
    UNION
    SELECT pfr_player_id, season, awards FROM {{ ref('stg_pfr__kicking') }}
    UNION
    SELECT pfr_player_id, season, awards FROM {{ ref('stg_pfr__punting') }}
    UNION
    SELECT pfr_player_id, season, awards FROM {{ ref('stg_pfr__returns') }}
),
player_season_awards AS (
    SELECT
        pfr_player_id,
        season,
        max(awards) AS awards
    FROM
        pfr_awards
    WHERE
        awards IS NOT NULL
    GROUP BY
        pfr_player_id,
        season
)
SELECT
    m.player_key,
    a.season,
    a.awards,
    a.awards LIKE '%PB%' AS is_pro_bowl,
    a.awards LIKE '%AP-1%' AS is_all_pro
FROM
    player_season_awards a
    INNER JOIN {{ ref('int_player_id_map') }} m
        ON a.pfr_player_id = m.pfr_player_id