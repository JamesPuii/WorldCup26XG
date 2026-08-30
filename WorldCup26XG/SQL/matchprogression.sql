WITH team_matches AS (
    SELECT home_team_id AS team_id, match_id, date, stage_id, result_type,
           away_team_id AS opponent_id,
           home_score AS goals_for, home_xg AS xg_for
    FROM matches WHERE status = 'Completed'
    UNION ALL
    SELECT away_team_id AS team_id, match_id, date, stage_id, result_type,
           home_team_id AS opponent_id,
           away_score AS goals_for, away_xg AS xg_for
    FROM matches WHERE status = 'Completed'
),

tournament_baseline AS (
    SELECT SUM(goals_for) * 1.0 / SUM(xg_for) AS finishing_ratio
    FROM team_matches
),

per_match AS (
    SELECT tm.team_id, tm.match_id, tm.date, tm.goals_for, tm.xg_for,
           tm.goals_for - tm.xg_for * b.finishing_ratio AS match_diff
    FROM team_matches tm
    CROSS JOIN tournament_baseline b
)

SELECT
    t.team_name,
    o.team_name AS opponent,
    s.stage_name,
    pm.date,
    ROW_NUMBER() OVER (PARTITION BY pm.team_id ORDER BY pm.date)  AS match_no,
    pm.goals_for,
    ROUND(pm.xg_for, 2)                                           AS xg_for,
    ROUND(pm.match_diff, 3)                                       AS match_diff,
    ROUND(SUM(pm.match_diff) OVER (PARTITION BY pm.team_id
                                   ORDER BY pm.date
                                   ROWS BETWEEN UNBOUNDED PRECEDING
                                            AND CURRENT ROW), 3)  AS cumulative_diff,
    COUNT(*) OVER (PARTITION BY pm.team_id)                       AS matches_played
FROM per_match pm
JOIN team_matches tm ON tm.team_id = pm.team_id AND tm.match_id = pm.match_id
JOIN teams t ON t.team_id = pm.team_id
JOIN teams o ON o.team_id = tm.opponent_id
JOIN tournament_stages s ON s.stage_id = tm.stage_id
ORDER BY t.team_name, match_no;