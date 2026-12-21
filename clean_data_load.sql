USE games_steam;

-- reset, so it's safe to rerun the file
SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE game_genres;
TRUNCATE TABLE genres;
TRUNCATE TABLE games;
SET FOREIGN_KEY_CHECKS = 1;
DROP TEMPORARY TABLE IF EXISTS game_genre_pairs;


INSERT INTO games (app_id, name, release_date, release_year, owners_min,
                   owners_max, owners_mean, peak_ccu, price, positive,
                   negative, avg_playtime, developers, publishers)
WITH owners_slice AS (
    SELECT app_id, name, release_date, peak_ccu, price, positive, negative, avg_playtime, developers, publishers,
    CAST(SUBSTRING_INDEX(estimated_owners, " - ", 1) AS UNSIGNED) AS owners_min,
CAST(SUBSTRING_INDEX(estimated_owners, " - ", -1) AS UNSIGNED) AS owners_max
FROM steam_raw
)
SELECT app_id, name, release_date, YEAR(release_date), owners_min, owners_max, (owners_min + owners_max) / 2 AS owners_mean, peak_ccu,
price, positive, negative, avg_playtime, developers, publishers
FROM owners_slice;

CREATE TEMPORARY TABLE game_genre_pairs AS
WITH RECURSIVE nums AS (
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1 FROM nums WHERE n < 16
)
SELECT DISTINCT
s.app_id,
TRIM(SUBSTRING_INDEX(SUBSTRING_INDEX(s.genres, ',', nums.n), ',', -1)) AS genre
FROM steam_raw AS s
INNER JOIN nums
ON nums.n <=  LENGTH(s.genres) - LENGTH(REPLACE(s.genres, ',', '')) + 1
WHERE s.genres IS NOT NULL AND s.genres <> ''
ORDER BY genre;


INSERT INTO genres (genre_name)
SELECT DISTINCT genre
FROM game_genre_pairs
ORDER BY genre;


INSERT INTO game_genres(app_id, genre_id)
SELECT p.app_id, g.genre_id 
FROM game_genre_pairs AS p
INNER JOIN genres AS g
ON p.genre = g.genre_name;

UPDATE genres
SET genre_type = 'content label'
WHERE genre_name IN ('Gore', 'Nudity', 'Sexual Content', 'Violent');

UPDATE genres
SET genre_type = 'non-game'
WHERE genre_name IN ('Accounting', 'Animation & Modeling', 'Audio Production', 'Design & Illustration', 'Education', 'Game Development', 'Movie',
'Photo Editing', 'Software Training', 'Utilities', 'Video Production', 'Web Publishing');

UPDATE genres
SET genre_type = 'status'
WHERE genre_name IN ('Early Access', 'Free To Play');


DROP TEMPORARY TABLE game_genre_pairs;

COMMIT;