WITH pfr_players AS (
    SELECT pfr_player_id, player_name FROM {{ ref('stg_pfr__passing') }}
    UNION
    SELECT pfr_player_id, player_name FROM {{ ref('stg_pfr__rushing_and_receiving') }}
    UNION
    SELECT pfr_player_id, player_name FROM {{ ref('stg_pfr__defense') }}
    UNION
    SELECT pfr_player_id, player_name FROM {{ ref('stg_pfr__kicking') }}
    UNION
    SELECT pfr_player_id, player_name FROM {{ ref('stg_pfr__punting') }}
    UNION
    SELECT pfr_player_id, player_name FROM {{ ref('stg_pfr__returns') }}
),
pfr_players_distinct AS (
    SELECT
        pfr_player_id,
        max(player_name) AS player_name
    FROM
        pfr_players
    GROUP BY
        pfr_player_id
),
nflverse_seahawks AS (
    SELECT
        player_id,
        max(player_name) AS player_name
    FROM
        {{ ref('stg_nflverse__player_games') }}
    WHERE
        team = 'SEA'
    GROUP BY
        player_id
),
crosswalk AS (
    SELECT
        player_id,
        pfr_player_id
    FROM
        {{ ref('stg_nflverse__players') }}
    WHERE
        pfr_player_id IS NOT NULL
),
pfr_linked AS (
    SELECT
        p.pfr_player_id,
        p.player_name,
        c.player_id AS nflverse_player_id
    FROM
        pfr_players_distinct p
        LEFT JOIN crosswalk c
            ON p.pfr_player_id = c.pfr_player_id
),
combined AS (
    SELECT
        coalesce(l.nflverse_player_id, n.player_id) AS nflverse_player_id,
        coalesce(l.pfr_player_id, c.pfr_player_id) AS pfr_player_id,
        coalesce(n.player_name, l.player_name) AS player_name
    FROM
        pfr_linked l
        FULL OUTER JOIN nflverse_seahawks n
            ON l.nflverse_player_id = n.player_id
        LEFT JOIN crosswalk c
            ON n.player_id = c.player_id
)
SELECT
    coalesce(pfr_player_id, nflverse_player_id) AS player_key,
    pfr_player_id,
    nflverse_player_id,
    player_name
FROM
    combined