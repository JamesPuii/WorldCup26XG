# World Cup 2026: Finishing Quality vs Outcomes

**Did finishing quality decide the 2026 World Cup, or did the teams who finished best simply go home earlier?**

Spain won the tournament while scoring fewer goals than their chances warranted. This analysis asks whether the teams who outperformed expected goals were genuinely better finishers or the beneficiaries of variance, and whether it changed any results.

**[View the interactive dashboard on Tableau Public](https://public.tableau.com/views/WorldCup2026xGvsPerformance/Dashboard1?:language=en-US&:sid=&:redirect=auth&:display_count=n&:origin=viz_share_link)**

---

## Findings

**Finishing overperformance was mostly noise.** Teams split across the four attack/defense quadrants at 15 / 14 / 10 / 9, close to the 12 / 12 / 12 / 12 you would expect by chance.

**Spain won on defense.** They finished 0.48 goals per match below expectation but conceded 0.56 per match below it, the best defensive overperformance of any semifinalist.

**England's edge was one match.** They led the tournament in attacking overperformance, but 56% of their total came from a single game, the third-place match against France. They were negative in three of eight matches.

**USA's edge was real but cancelled out.** The steadiest finishing profile in the field, with no single match above +0.98. They also conceded 0.40 per match above expectation, leaving a net edge of 0.15.

**Finishing rarely changed results.** Only 11 of 104 matches were won by the team creating fewer chances. In the 80 decisive matches, the side with better chances won 86% of the time, and no team won this way more than once.

The clearest exception: Norway eliminated Brazil in the Round of 16 on 1.05 expected goals against 2.61.

---

## Data

[FIFA World Cup 2026 Dataset](https://www.kaggle.com/datasets/mominullptr/fifa-world-cup-2026-dataset) (CC0). 104 matches, 48 teams, 11 relational tables.

**Version pinned: downloaded YYYY-MM-DD.** This dataset is revised periodically and tournament totals have changed between releases (goals moved 308 → 310 → 308 across three revisions). Raw CSVs are committed to this repo so results are reproducible.

A sample of match results was checked against independent sources before publication.

---

## Method

Four judgment calls shaped the numbers, each made before the analysis rather than after seeing results.

**Penalty shootouts excluded.** xG models do not assign values to shootout attempts, so counting shootout goals would manufacture overperformance in every match that went to penalties. Analysis covers regulation and extra time only. Penalty kicks awarded during play are included, as xG accounts for them.

**Adjusted for tournament-wide inflation.** The field collectively scored 11.5% more goals than expected (308 vs 276.3). Measuring teams against zero would label most of the tournament "lucky" for what is a property of the model, not the teams. Each team's expectation is scaled by the tournament ratio, computed from the data rather than hardcoded.

**Normalized per match.** Teams played between 3 and 8 matches. Raw totals reward survival, so all differentials are per match.

**Defensive sign inverted.** Conceding fewer goals than expected is good, so the defensive metric is expected minus actual. Positive means good on both axes.

Chart 2 displays six teams, selected as the two largest positive outliers, the largest negative outlier, the eventual winner, and two deep-run reference sides. All calculations run on the full 48-team field.

---

## Limitations

**The sample cannot prove skill versus variance.** With 3 to 8 matches per team, no team has enough games to establish a repeatable finishing edge. Language throughout is deliberately "consistent with" rather than "demonstrates."

**Top-of-table ordering is not meaningful.** USA and England differ by 0.013 goals per match, and their order flipped between two revisions of the same dataset.

**xG methodology is not documented** in the source data, so model-specific bias cannot be assessed. The 11.5% aggregate overperformance is larger than typical and may reflect the model rather than the finishing.

**Squad and referee fields were partly synthetic** in earlier dataset revisions and are not used here.

---

## Repo

```
sql/
  01_team_xg_differential.sql   Team-level attacking differential
  02_match_progression.sql      Per-match cumulative differential (window functions)
  03_attack_vs_defense.sql      Both-ends quadrant classification
  04_result_impact.sql          Matches won by the side creating fewer chances
data/
  raw/                          Source CSVs as downloaded
  01_team_xg_differential.csv   Query outputs feeding the dashboard
  02_match_progression.csv
  03_attack_vs_defense.csv
  04_result_impact.csv
```

Written in SQLite. Visualized in Tableau Public.

---

**James Puii** | [LinkedIn](https://linkedin.com/in/james-puii-md) | [Tableau Public](https://public.tableau.com/app/profile/james.puii)
