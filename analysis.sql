-- Selection of all data from matches table
    SELECT * FROM matches;

-- Selection of all data from deliveries table
SELECT * FROM deliveries;

-- Total matches played per season
SELECT season, COUNT(*) AS total_matches
FROM matches
GROUP BY season
ORDER BY season;

-- Top 5 teams by total wins
SELECT winner, COUNT(*) AS wins
FROM matches
WHERE winner IS NOT NULL AND winner != ''
GROUP BY winner
ORDER BY wins DESC
LIMIT 5;

-- Matches won by toss decision (bat vs field)
SELECT toss_decision, COUNT(*) AS matches_won
FROM matches
WHERE winner = toss_winner
GROUP BY toss_decision;

-- Bat vs Field choice count per venue
SELECT venue,COUNT(*) AS total_matches,
    SUM(CASE WHEN toss_decision = 'bat' THEN 1 ELSE 0 END) AS chose_bat,
    SUM(CASE WHEN toss_decision = 'field' THEN 1 ELSE 0 END) AS chose_field
FROM matches
GROUP BY venue
ORDER BY total_matches DESC;

-- Which decision(Bat vs Field) actually won more matches per venue
SELECT venue,COUNT(*) AS total_matches,
    SUM(CASE WHEN toss_decision = 'bat' AND toss_winner = winner THEN 1 ELSE 0 END) AS bat_and_won,
    SUM(CASE WHEN toss_decision = 'field' AND toss_winner = winner THEN 1 ELSE 0 END) AS field_and_won,
    CASE 
        WHEN SUM(CASE WHEN toss_decision = 'bat' AND toss_winner = winner THEN 1 ELSE 0 END) >
             SUM(CASE WHEN toss_decision = 'field' AND toss_winner = winner THEN 1 ELSE 0 END)
        THEN 'Bat first wins more'
        ELSE 'Field first wins more'
    END AS better_decision
FROM matches
GROUP BY venue
ORDER BY total_matches DESC
LIMIT 10;

-- Player of the match leaderboard (top 15)
SELECT player_of_match, COUNT(*) AS awards
FROM matches
WHERE player_of_match IS NOT NULL
GROUP BY player_of_match
ORDER BY awards DESC
LIMIT 15;

-- Cities that hosted the most matches
SELECT city, COUNT(*) AS matches_hosted
FROM matches
WHERE city IS NOT NULL
GROUP BY city
ORDER BY matches_hosted DESC
LIMIT 10;

-- Top 10 batsmen by total runs (all seasons)
SELECT batter, SUM(batsman_runs) AS total_runs
FROM deliveries
GROUP BY batter
ORDER BY total_runs DESC
LIMIT 10;

-- Top 10 bowlers by total wickets
SELECT bowler, COUNT(*) AS wickets
FROM deliveries
WHERE dismissal_kind NOT IN ('run out', 'retired hurt', 'obstructing the field')
  AND dismissal_kind IS NOT NULL
  AND dismissal_kind != ''
GROUP BY bowler
ORDER BY wickets DESC
LIMIT 10;

-- Average runs per match per season (JOIN)
SELECT m.season,
       ROUND(SUM(d.total_runs) * 1.0 / COUNT(DISTINCT m.id), 2) AS avg_runs_per_match
FROM matches m
JOIN deliveries d ON m.id = d.match_id
GROUP BY m.season
ORDER BY m.season;

-- Strike rate of top 10 batsmen (min 500 balls faced)
SELECT batter,
       SUM(batsman_runs) AS runs,
       COUNT(*) AS balls_faced,
       ROUND(SUM(batsman_runs) * 100.0 / COUNT(*), 2) AS strike_rate
FROM deliveries
GROUP BY batter
HAVING balls_faced >= 500
ORDER BY strike_rate DESC
LIMIT 10;

-- Economy rate of top bowlers (min 200 balls bowled)
SELECT bowler,
       COUNT(*) AS balls,
       SUM(total_runs) AS runs_conceded,
       ROUND(SUM(total_runs) * 6.0 / COUNT(*), 2) AS economy
FROM deliveries
GROUP BY bowler
HAVING balls >= 200
ORDER BY economy ASC
LIMIT 10;

-- Win % when batting first vs chasing (by team)
SELECT team1 AS team,
       COUNT(*) AS total,
       SUM(CASE WHEN winner = team1 THEN 1 ELSE 0 END) AS wins,
       ROUND(SUM(CASE WHEN winner = team1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS win_pct
FROM matches
GROUP BY team1
ORDER BY win_pct DESC;

-- Most sixes hit by a batsman
SELECT batter, COUNT(*) AS sixes
FROM deliveries
WHERE batsman_runs = 6
GROUP BY batter
ORDER BY sixes DESC
LIMIT 10;

-- Head-to-head record: CSK vs MI
SELECT winner, COUNT(*) AS wins
FROM matches
WHERE (team1 = 'Chennai Super Kings' AND team2 = 'Mumbai Indians')
   OR (team1 = 'Mumbai Indians' AND team2 = 'Chennai Super Kings')
GROUP BY winner;

-- Venues with highest average match scores
SELECT m.venue,
       ROUND(SUM(d.total_runs) * 1.0 / COUNT(DISTINCT m.id), 1) AS avg_total_score
FROM matches m
JOIN deliveries d ON m.id = d.match_id
GROUP BY m.venue
HAVING count(*)>500
ORDER BY avg_total_score DESC
LIMIT 10;

-- Rank batsmen by runs within each season
SELECT season, batter, total_runs, season_rank
FROM (
    SELECT m.season, d.batter, SUM(d.batsman_runs) AS total_runs,
           RANK() OVER (PARTITION BY m.season ORDER BY SUM(d.batsman_runs) DESC) AS season_rank
    FROM deliveries d
    JOIN matches m ON d.match_id = m.id
    GROUP BY m.season, d.batter
)
WHERE season_rank <= 3
ORDER BY season, season_rank;