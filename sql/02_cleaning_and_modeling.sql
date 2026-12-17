-- Clean and model listings into an analytics-ready table
DROP TABLE IF EXISTS clean_listings;

CREATE TABLE clean_listings AS
WITH standardized AS (
    SELECT
        CAST(id AS INTEGER) AS listing_id,
        TRIM(name) AS listing_name,
        CAST(host_id AS INTEGER) AS host_id,
        TRIM(COALESCE(host_name, 'Unknown')) AS host_name,
        TRIM(neighbourhood) AS neighbourhood,
        CAST(latitude AS REAL) AS latitude,
        CAST(longitude AS REAL) AS longitude,
        TRIM(room_type) AS room_type,
        CASE
            WHEN price IS NULL OR price <= 0 THEN NULL
            ELSE CAST(price AS REAL)
        END AS nightly_price,
        CASE
            WHEN price IS NULL OR price <= 0 THEN 0
            ELSE 1
        END AS has_valid_price,
        CAST(minimum_nights AS INTEGER) AS minimum_nights,
        CAST(number_of_reviews AS INTEGER) AS number_of_reviews,
        NULLIF(TRIM(last_review), '') AS last_review_date,
        COALESCE(CAST(reviews_per_month AS REAL), 0.0) AS reviews_per_month,
        CAST(calculated_host_listings_count AS INTEGER) AS host_listings_count,
        CAST(availability_365 AS INTEGER) AS availability_365,
        CAST(number_of_reviews_ltm AS INTEGER) AS reviews_last_12m
    FROM raw_listings
)
SELECT *
FROM standardized;

-- Aggregate review activity per listing from raw_reviews
DROP TABLE IF EXISTS listing_review_stats;

CREATE TABLE listing_review_stats AS
SELECT
    CAST(listing_id AS INTEGER) AS listing_id,
    COUNT(*) AS total_review_rows,
    MIN(date) AS first_review_date,
    MAX(date) AS latest_review_date
FROM raw_reviews
GROUP BY CAST(listing_id AS INTEGER);