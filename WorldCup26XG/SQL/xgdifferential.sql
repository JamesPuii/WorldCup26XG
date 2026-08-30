WITH team_matches AS (
    SELECT home_team_id AS team_id, match_id, stage_id, result_type,
           home_score AS goals_for, away_score AS goals_against,
           home_xg AS xg_for, away_xg AS xg_against
    FROM matches WHERE status = 'Completed'
    UNION ALL
    SELECT away_team_id AS team_id, match_id, stage_id, result_type,
           away_score AS goals_for, home_score AS goals_against,
           away_xg AS xg_for, home_xg AS xg_against
    FROM matches WHERE status = 'Completed'
),

tournament_baseline AS (
    SELECT SUM(goals_for) * 1.0 / SUM(xg_for) AS finishing_ratio
    FROM team_matches
),

team_totals AS (
    SELECT team_id,
           COUNT(*)           AS matches_played,
           SUM(goals_for)     AS goals_for,
           SUM(xg_for)        AS xg_for,
           SUM(goals_against) AS goals_against,
           SUM(xg_against)    AS xg_against
    FROM team_matches
    GROUP BY team_id
)

SELECT
    t.team_name,
    tt.matches_played,
    tt.goals_for,
    ROUND(tt.xg_for, 2)                                   AS xg_for,
    ROUND(tt.xg_for * b.finishing_ratio, 2)               AS xg_for_adj,
    ROUND((tt.goals_for - tt.xg_for * b.finishing_ratio)
          / tt.matches_played, 3)                         AS att_diff_per_match,
    ROUND((tt.xg_against * b.finishing_ratio - tt.goals_against)
          / tt.matches_played, 3)                         AS def_diff_per_match
FROM team_totals tt
JOIN teams t ON t.team_id = tt.team_id
CROSS JOIN tournament_baseline b
ORDER BY att_diff_per_match DESC;