WITH seasons AS (
    SELECT
        player_key,
        min(season) AS first_season,
        max(season) AS last_season,
        count(*) AS seasons_with_seattle,
        sum(games_played) AS games_with_seattle
    FROM
        {{ ref('int_player_seasons_unioned') }}
    GROUP BY
        player_key
),
position_counts AS (
    SELECT
        player_key,
        position,
        count(*) AS seasons_at_position,
        max(season) AS last_season_at_position
    FROM
        {{ ref('int_player_seasons_unioned') }}
    WHERE
        position IS NOT NULL
    GROUP BY
        player_key,
        position
),
primary_position AS (
    SELECT
        player_key,
        position AS primary_position
    FROM
        (
            SELECT
                *,
                row_number() OVER (
                    PARTITION BY player_key
                    ORDER BY seasons_at_position DESC, last_season_at_position DESC
                ) AS position_rank
            FROM
                position_counts
        )
    WHERE
        position_rank = 1
)
SELECT
    m.player_key,
    m.player_name,
    p.primary_position,
    s.first_season,
    s.last_season,
    s.seasons_with_seattle,
    s.games_with_seattle,
    m.pfr_player_id,
    m.nflverse_player_id
FROM
    {{ ref('int_player_id_map') }} m
    INNER JOIN seasons s
        ON m.player_key = s.player_key
    LEFT JOIN primary_position p
        ON m.player_key = p.player_key