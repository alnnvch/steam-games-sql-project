USE games_steam;


-- Question 1: How many games were released each year?

SELECT release_year, COUNT(*) as 'games released'
FROM games
GROUP BY release_year
ORDER BY release_year ASC;

-- Question 2: free vs paid games? Comparing number of games, average rating, average owners

SELECT CASE WHEN price = 0 THEN 'Free' ELSE 'Paid' END AS type,
COUNT(*) AS games,
ROUND(AVG(owners_mean)) AS avg_owners,
ROUND(AVG(positive/(positive + negative)) * 100, 1) AS avg_rating
FROM games
GROUP BY type;

-- Question 3: top 10 games with the most owners

SELECT name, release_year, owners_mean
FROM games
ORDER BY owners_mean DESC
LIMIT 10;

-- Question 4: which genres have the most games and the most owners?

SELECT g.genre_name, COUNT(*) as games, SUM(j.owners_mean) AS 'total owners'
FROM genres AS g
INNER JOIN game_genres as gg
ON g.genre_id = gg.genre_id
INNER JOIN games as j
ON gg.app_id = j.app_id
WHERE g.genre_type = 'genre'
GROUP BY g.genre_name
ORDER BY games DESC;

-- Question 5: what are the best (top 30) rated games with at least 1000 reviews?

SELECT name, positive + negative AS reviews, ROUND(positive/(positive + negative) * 100, 1) AS avg_rating
FROM games
WHERE positive + negative >= 1000
ORDER BY avg_rating DESC, reviews DESC
LIMIT 30;

-- Question 6: which publishers have the most total owners?

SELECT publishers, SUM(owners_mean) as total_owners, COUNT(*) AS games
FROM games
WHERE publishers IS NOT NULL and publishers <> ''
GROUP BY publishers
ORDER BY total_owners DESC
LIMIT 30;

-- Question 7: top 3 games by owners in each release year

WITH ranked_games AS (
    SELECT name, release_year, owners_mean,
    ROW_NUMBER() OVER (PARTITION BY release_year ORDER BY owners_mean DESC, positive DESC) AS rank_in_year
    FROM games
    WHERE release_year >= 2010
)
SELECT name, release_year, rank_in_year, owners_mean
FROM ranked_games
WHERE rank_in_year <= 3
ORDER BY release_year ASC, rank_in_year ASC;