WITH source AS (
    SELECT
        *
    FROM
        {{ source('pfr', 'kicking') }}
),
cleaned AS (
    SELECT
        pfr_player_id,
        trim(regexp_replace(name_display, '[*+]', '')) AS player_name,
        cast(season AS INT) AS season,
        pos AS position,
        {{ to_number('age') }} AS age,
        {{ to_number('games') }} AS games_played,
        {{ to_number('fgm') }} AS fg_made,
        {{ to_number('fga') }} AS fg_att,
        {{ to_number('fg_long') }} AS longest_fg,
        {{ to_number('fgm1') }} AS fg_made_0_19,
        {{ to_number('fga1') }} AS fg_att_0_19,
        {{ to_number('fgm2') }} AS fg_made_20_29,
        {{ to_number('fga2') }} AS fg_att_20_29,
        {{ to_number('fgm3') }} AS fg_made_30_39,
        {{ to_number('fga3') }} AS fg_att_30_39,
        {{ to_number('fgm4') }} AS fg_made_40_49,
        {{ to_number('fga4') }} AS fg_att_40_49,
        {{ to_number('fgm5') }} AS fg_made_50_plus,
        {{ to_number('fga5') }} AS fg_att_50_plus,
        {{ to_number('xpm') }} AS pat_made,
        {{ to_number('xpa') }} AS pat_att,
        {{ to_number('kickoff') }} AS kickoffs,
        {{ to_number('kickoff_yds') }} AS kickoff_yards,
        {{ to_number('kickoff_tb') }} AS kickoff_touchbacks,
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