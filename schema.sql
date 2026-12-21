DROP DATABASE IF EXISTS games_steam;
CREATE DATABASE games_steam CHARACTER SET utf8mb4;
USE games_steam;

CREATE TABLE steam_raw (
    app_id INT PRIMARY KEY,
    name VARCHAR(300),
    release_date DATE,
    estimated_owners VARCHAR(50),
    peak_ccu INT,
    price DECIMAL(8,2),
    positive INT,
    negative INT,
    avg_playtime INT,
    developers VARCHAR(1000),
    publishers VARCHAR(1000),
    genres VARCHAR(500)
);

CREATE TABLE games (
    app_id INT PRIMARY KEY,
    name VARCHAR(300),
    release_date DATE, 
    release_year INT, 
    owners_min INT,
    owners_max INT,
    owners_mean INT, 
    peak_ccu INT,
    price DECIMAL(8,2),
    positive INT,
    negative INT,
    avg_playtime INT,
    developers VARCHAR(1000),
    publishers VARCHAR(1000)
);

CREATE TABLE genres(
    genre_id INT AUTO_INCREMENT PRIMARY KEY,
    genre_name VARCHAR(50) UNIQUE NOT NULL,
    genre_type VARCHAR(20) NOT NULL DEFAULT 'genre'
);

CREATE TABLE game_genres(
    app_id INT NOT NULL,
    genre_id INT NOT NULL,
    PRIMARY KEY (app_id, genre_id),
    FOREIGN KEY (app_id) REFERENCES games(app_id),
    FOREIGN KEY (genre_id) REFERENCES genres(genre_id)
);