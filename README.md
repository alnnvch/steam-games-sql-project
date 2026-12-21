# Steam Games SQL Analysis
A MySQL project that is built on a real, messy dataset of Steam games. It takes a raw CSV to clean up, linked tables, then answers business style questions with queries, e.g. how free and paid games compare, which genres dominate.

## Data Source
Steam Games dataset on Kaggle maintained by Fronkon Games https://www.kaggle.com/datasets/fronkongames/steam-games-dataset. The data comes from Steam API and Steam Spy. Downloaded on 08/12/2026. The dataset is updated weakly, so a new download might give different numbers.

## What the project does
1. **Prepares the file with Python** (`prepare_data.py`). The original CSV has 154,221 games and 46 columns (526 MB). The script loads 12 columns, keeps games with at least 10 reviews (56,644 games), and converts release dates to MySQL format.
2. **Loads the data into a staging table** (`steam_raw`) with `LOAD DATA INFILE`.
3. **Cleans it with SQL** into a proper `games` table. The estimated owners column is text like `0 - 20000`, so it is split into numeric minimum, maximum and mean columns.
4. **Splits the genres.** Each game has all its genres in one comma-separated cell. A recursive CTE splits them into a `genres` table and a `game_genres` link table (a many-to-many relationship).

## Database Design
- `steam_raw`: the raw staging table, loaded straight from the CSV
- `games`: one row per game, with cleaned numeric columns
- `genres`: 28 labels, each with a `genre_type`
- `game_genres`: links each game to its genres

## How to Run
Requires MySQL 8.0 or later. Run the files in this order on a fresh database:

1. `schema.sql` creates the database and all tables.
2. Copy `steam_games_trimmed.csv` into MySQL's `Uploads` folder (the path in `secure_file_priv`; then run `load_data.sql`.
3. `clean_data_load.sql` fills `games`, `genres` and `game_genres`. It can be run multiple times safely.
4. `queries.sql` runs the analysis queries.

To rebuild the CSV from the original download, put `games.csv` in the same folder and run `prepare_data.py` (needs Python with pandas).


## Data Notes
- **Owner counts are ranges.** Steam Spy gives ranges like `20000 - 50000`, not exact numbers. The project uses the midpoint as an estimate, so rankings inside one range are approximate.
- **The genre field mixes different kinds of labels.** Steam lists real genres (Action, RPG), content labels (Nudity, Violent), software categories (Photo Editing, Utilities) and status labels (Free To Play, Early Access) together. All 28 are kept, and each is tagged with a `genre_type` so queries can filter to real genres. Free vs paid is based on price, not on the genre label.

## Example Queries

All queries are in `queries.sql`. Four of them are shown here.

### Free vs paid games
Compares the number of games, average owners and average rating using a `CASE` expression.

![Free vs paid](screenshots/q2-free-vs-paid.png)

Two types of games: paid and free and 3 columns that compare them, such as, games - number of games, avg_owners - average amount of owners and avg_rating - average rating per each type. There are much more paid games than free and they have a slightly higher average rating, but free games have more owners, even though the number of games is less.

### Genres by games and owners
Joins three tables and filters to real genres using `genre_type`.

![Genres](screenshots/q4-most-games-owners.png)

Query includes only actual genres and compares their amount of games and approximate number of owners per each genre. Indie is the most popular genre in terms of number of games and owners.

### Best rated games with at least 1,000 reviews
![Best rated](screenshots/q5-top-30.png)

Includes games that have only not less than 1,000 reviews (both positive and negative together) and the average rating per each game. Kabuto Park is on the top, with 1036 reviews and an average rating of 99,9%.

### Top 3 games by owners in each release year
Uses a CTE and a window function (`ROW_NUMBER() OVER (PARTITION BY ...)`).

![Top 3 per year](screenshots/q7-top3-by-year.png)

Shows top 3 games per year by number of owners. E.g. in 2018, Destiny 2 was top 1, Red Dead Redemption 2 was top 2 and Sekiro: Shadows Die Twice - GOTY Edition was top 3.


## Tools and Assistance

I wrote the database schema, the load file for clean data and the SQL queries myself. The data preparation script (`prepare_data.py`) and the `LOAD DATA` statement in `load_data.sql` were written with AI assistance, and I tested and adjusted them for this dataset. 

## What I learned

While doing this project, the hardest part was not the analysis, it was preparing the data. The original CSV file was 526 MB, too big to import directly. So I had to use Python with pandas to keep only the 12 columns I needed and over 56,000 games with at least 10 reviews. Inside MySQL I loaded the raw data and then cleaned it up using SQL. This let me get the numbers ready to properly analyse them, e.g. I split owners ranges (text like `0 - 20000`). A recursive CTE was used to split the genre lists into their own tables. Checking the data paid off, as I discovered that Steam stores content labels in the same field with genres, I fixed that too. All these issues taught me a few useful habits I can now use while working with any dataset. For example, loading raw data into a staging table first, and making the cleaning script safe to rerun again. 
