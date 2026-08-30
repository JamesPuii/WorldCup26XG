WITH team_matches AS (
    SELECT home_team_id AS team_id, match_id,
           home_score AS goals_for, away_score AS goals_against,
           home_xg AS xg_for, away_xg AS xg_against
    FROM matches WHERE status = 'Completed'
    UNION ALL
    SELECT away_team_id AS team_id, match_id,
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
    t.confederation,
    tt.matches_played,
    ROUND((tt.goals_for - tt.xg_for * b.finishing_ratio)
          / tt.matches_played, 3)                          AS attack_diff,
    ROUND((tt.xg_against * b.finishing_ratio - tt.goals_against)
          / tt.matches_played, 3)                          AS defense_diff,
    ROUND(((tt.goals_for - tt.xg_for * b.finishing_ratio)
         + (tt.xg_against * b.finishing_ratio - tt.goals_against))
          / tt.matches_played, 3)                          AS total_diff,
    CASE
        WHEN tt.goals_for - tt.xg_for * b.finishing_ratio > 0
         AND tt.xg_against * b.finishing_ratio - tt.goals_against > 0
            THEN 'Overperformed both ends'
        WHEN tt.goals_for - tt.xg_for * b.finishing_ratio > 0
            THEN 'Attack only'
        WHEN tt.xg_against * b.finishing_ratio - tt.goals_against > 0
            THEN 'Defense only'
        ELSE 'Underperformed both ends'
    END                                                    AS quadrant
FROM team_totals tt
JOIN teams t ON t.team_id = tt.team_id
CROSS JOIN tournament_baseline b
ORDER BY total_diff DESC;