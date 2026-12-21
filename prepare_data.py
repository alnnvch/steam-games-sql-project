import pandas as pd

columns = [
    "AppID", "Name", "Release date", "Estimated owners", "Peak CCU",
    "Price", "Positive", "Negative", "Average playtime forever",
    "Developers", "Publishers", "Genres",
]

# 1. Load only the columns we need (skips the huge text fields)
df = pd.read_csv("games.csv", usecols=columns, encoding="utf-8", low_memory=False)
print("Rows and columns loaded:", df.shape)

# 2. Keep games with at least 10 reviews in total
df = df[(df["Positive"] + df["Negative"]) >= 10]
print("After review filter:", df.shape)

# 3. Convert release dates to MySQL format (YYYY-MM-DD)
dates = pd.to_datetime(df["Release date"], format="%b %d, %Y", errors="coerce")
print("Dates that could not be parsed:", dates.isna().sum())
df["Release date"] = dates.dt.strftime("%Y-%m-%d")

# 4. Save the result
df.to_csv("steam_games_trimmed.csv", index=False, encoding="utf-8")

print(df.shape)
print(df.head())
print("AppID unique:", df["AppID"].is_unique)