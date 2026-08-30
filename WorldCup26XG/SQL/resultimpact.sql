WITH match_result AS (
    SELECT
        m.match_id, m.date, s.stage_name, s.is_knockout, m.result_type,
        ht.team_name AS home_team,
        at.team_name AS away_team,
        m.home_score, m.away_score, m.home_xg, m.away_xg,
        CASE WHEN m.home_score > m.away_score THEN ht.team_name
             WHEN m.away_score > m.home_score THEN at.team_name
             ELSE NULL END                        AS scoreline_winner,
        CASE WHEN m.home_xg > m.away_xg THEN ht.team_name
             ELSE at.team_name END                AS xg_favourite,
        ROUND(ABS(m.home_xg - m.away_xg), 2)      AS xg_gap
    FROM matches m
    JOIN teams ht ON ht.team_id = m.home_team_id
    JOIN teams at ON at.team_id = m.away_team_id
    JOIN tournament_stages s ON s.stage_id = m.stage_id
    WHERE m.status = 'Completed'
),

classified AS (
    SELECT *,
        CASE
            WHEN scoreline_winner IS NULL        THEN 'Draw'
            WHEN scoreline_winner = xg_favourite THEN 'Better chances won'
            ELSE 'Fewer chances won'
        END AS outcome_type
    FROM match_result
)

SELECT
    match_id, date, stage_name, is_knockout, result_type,
    home_team, away_team, home_score, away_score,
    ROUND(home_xg,2) AS home_xg, ROUND(away_xg,2) AS away_xg,
    scoreline_winner, xg_favourite, xg_gap, outcome_type,
    CASE WHEN outcome_type = 'Fewer chances won' THEN scoreline_winner END AS beneficiary
FROM classified
ORDER BY match_id;