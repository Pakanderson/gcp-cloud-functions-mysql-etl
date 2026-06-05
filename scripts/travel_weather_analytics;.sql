-- 1. Create the database drawer if it doesn't already exist
CREATE DATABASE IF NOT EXISTS travel_weather_analytics;

USE travel_weather_analytics;

-- Master Table: Cities (The anchor for all relational lookups)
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

--  Dependent Table: Weather Metrics (Time-series log mapped to individual cities)
CREATE TABLE weather_logs (
    weather_id INT AUTO_INCREMENT,
    city_id INT,
    log_date DATETIME NOT NULL,
    temperature_celsius DECIMAL(4,1),
    humidity_percentage INT,
    weather_condition VARCHAR(100),
    wind_speed_kmh DECIMAL(5,2),
    PRIMARY KEY (weather_id),
    FOREIGN KEY (city_id) REFERENCES cities(city_id) ON DELETE CASCADE
);

-- Dependent Table: Airports (Infrastructure assets mapped to geographic regions)
CREATE TABLE airports (
    icao_code VARCHAR(4) NOT NULL, -- Unique 4-letter international airport code
    airport_name VARCHAR(255) NOT NULL,
    city_id INT,
    elevation_feet INT,
    PRIMARY KEY (icao_code),
    FOREIGN KEY (city_id) REFERENCES cities(city_id) ON DELETE SET NULL
);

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

