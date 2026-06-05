-- Drop the database if it already exists
DROP DATABASE IF EXISTS sql_workshop_cloud;

-- Create the database
CREATE DATABASE sql_workshop_cloud;

-- Use the database
USE sql_workshop_cloud;

-- Create the 'cities' table
CREATE TABLE cities (
    city_id INT AUTO_INCREMENT,             -- Automatically generated ID for each city
    city VARCHAR(255) NOT NULL,  
    country VARCHAR(255) NOT NULL,
    latitude FLOAT NOT NULL,
    longitude FLOAT NOT NULL,
    PRIMARY KEY (city_id)                   -- Primary key to uniquely identify each city
);

-- Create the 'population' table
CREATE TABLE population (
    city_id INT NOT NULL,
    population INT NOT NULL,                          -- Population
    timestamp_population DATETIME NOT NULL,               -- Year or full date
    PRIMARY KEY (city_id, timestamp_population),      -- Composite primary key
    FOREIGN KEY (city_id) REFERENCES cities(city_id)  -- Foreign key constraint
);

-- Create the 'weather' table
CREATE TABLE weather (
    city_id INT NOT NULL,
    forecast_time DATETIME NOT NULL,
    temperature FLOAT,
    forecast VARCHAR(255),
    rain_in_last_3h FLOAT,
    wind_speed FLOAT,
    data_retrieved_at DATETIME NOT NULL,

    PRIMARY KEY (city_id, forecast_time, data_retrieved_at),

    FOREIGN KEY (city_id)
        REFERENCES cities(city_id)
);

CREATE TABLE airports (
    icao VARCHAR(4) NOT NULL,
	iata VARCHAR(5),
    airport_name VARCHAR(255),
    longitude FLOAT,
    latitude FLOAT,
    PRIMARY KEY (icao)
);

CREATE TABLE cities_airports (
    city_id INT NOT NULL,
    icao VARCHAR(4) NOT NULL,
    PRIMARY KEY (city_id, icao),
    FOREIGN KEY (city_id) REFERENCES cities(city_id),
    FOREIGN KEY (icao) REFERENCES airports(icao)
);

CREATE TABLE flights (
    icao VARCHAR(4) NOT NULL,
    flight_number VARCHAR(15) NOT NULL,
    scheduled_arrival_time DATETIME NOT NULL,
    updated_arrival_time DATETIME,
    departure_airport VARCHAR(255),
    PRIMARY KEY (icao, flight_number, scheduled_arrival_time),
    FOREIGN KEY (icao) REFERENCES airports(icao)
);

SELECT * FROM cities;

SELECT * FROM population;

SELECT * FROM weather;

SELECT * FROM airports;

SELECT * FROM cities_airports;

SELECT * FROM flights;


USE travel_weather_analytics;

CREATE TABLE cities (
    city_id INT AUTO_INCREMENT,
    city_name VARCHAR(255) NOT NULL,
    country VARCHAR(255) NOT NULL,
    population INT,
    latitude DECIMAL(9,6),
    longitude DECIMAL(9,6),
    PRIMARY KEY (city_id),
    CONSTRAINT unique_city_country UNIQUE (city_name, country)
);

USE travel_weather_analytics;

SELECT * FROM cities;
USE sql_workshop_cloud;

SELECT 
    c.city, 
    w.temperature, 
    w.forecast, 
    w.wind_speed, 
    w.data_retrieved_at 
FROM weather w
JOIN cities c ON w.city_id = c.city_id
ORDER BY w.data_retrieved_at DESC;

USE sql_workshop_cloud;

SELECT city_id, city, latitude, longitude FROM cities;

USE sql_workshop_cloud;

-- 1. Insert the master airport records
INSERT IGNORE INTO airports (icao, iata, airport_name, latitude, longitude) VALUES
('EDDB', 'BER', 'Berlin Brandenburg Airport', 52.3667, 13.5033),
('LEBL', 'BCN', 'Barcelona–El Prat Airport', 41.2971, 2.0785),
('LFPG', 'CDG', 'Charles de Gaulle Airport', 49.0097, 2.5479);

-- 2. Link them to your cities in the bridge table
-- Assumes Berlin = city_id 1, Barcelona = city_id 2, Paris = city_id 3 based on your database screenshot
INSERT IGNORE INTO cities_airports (icao, city_id) VALUES
('EDDB', 1),
('LEBL', 2),
('LFPG', 3);

USE sql_workshop_cloud;

USE sql_workshop_cloud;

INSERT INTO airports (icao, iata, airport_name, latitude, longitude) 
VALUES
('EDDB', 'BER', 'Berlin Brandenburg Airport', 52.3667, 13.5033),
('LEBL', 'BCN', 'Barcelona–El Prat Airport', 41.2971, 2.0785),
('LFPG', 'CDG', 'Charles de Gaulle Airport', 49.0097, 2.5479);
DESCRIBE airports;

USE sql_workshop_cloud;

-- 1. Remove the major restricted hubs
DELETE FROM cities_airports WHERE icao IN ('EDDB', 'LEBL', 'LFPG');
DELETE FROM airports WHERE icao IN ('EDDB', 'LEBL', 'LFPG');

USE sql_workshop_cloud;

-- 1. Clear out previous test entries safely
TRUNCATE TABLE cities_airports;
DELETE FROM airports;

-- 2. Insert Düsseldorf, Frankfurt, and Cologne
INSERT INTO airports (icao, iata, airport_name, latitude, longitude) VALUES
('EDDL', 'DUS', 'Düsseldorf Airport', 51.2895, 6.7668),
('EDDF', 'FRA', 'Frankfurt Airport', 50.0333, 8.5705),
('EDDK', 'CGN', 'Cologne Bonn Airport', 50.8659, 7.1427);

-- 3. Link them to your city targets (assuming IDs 1, 2, and 3)
INSERT INTO cities_airports (icao, city_id) VALUES
('EDDL', 1),
('EDDF', 2),
('EDDK', 3);

USE sql_workshop_cloud;
USE sql_workshop_cloud;

SELECT * FROM flights;

USE sql_workshop_cloud;

-- 1. Temporarily drop foreign key checks to allow structural cleanup
SET FOREIGN_KEY_CHECKS = 0;

-- 2. Clear out the duplicate city blocks, keeping only IDs 1, 2, and 3
DELETE FROM cities WHERE city_id IN (4, 5, 6);

-- 3. Ensure any stray bridge rows point exclusively to the valid parent IDs
DELETE FROM cities_airports WHERE city_id IN (4, 5, 6);

-- 4. Turn data integrity safety rails back on
SET FOREIGN_KEY_CHECKS = 1;


