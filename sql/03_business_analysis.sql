-- 1. Pricing & Supply Overview by Room Type (excluding missing/zero prices from averages)
SELECT
    room_type,
    COUNT(*) AS total_listings,
    SUM(has_valid_price) AS listings_with_price,
    ROUND(100.0 * SUM(has_valid_price) / COUNT(*), 1) AS pct_with_valid_price,
    ROUND(AVG(nightly_price), 2) AS avg_nightly_price,
    MIN(nightly_price) AS min_nightly_price,
    MAX(nightly_price) AS max_nightly_price,
    ROUND(AVG(availability_365), 1) AS avg_availability_days
FROM clean_listings
GROUP BY room_type
ORDER BY total_listings DESC;

-- 2. Top 10 Neighbourhoods by Volume and Revenue Potential (minimum 30 priced listings)
SELECT
    neighbourhood,
    COUNT(*) AS total_listings,
    SUM(has_valid_price) AS priced_listings,
    ROUND(AVG(nightly_price), 2) AS avg_nightly_price,
    ROUND(AVG(reviews_last_12m), 1) AS avg_reviews_ltm,
    ROUND(AVG(nightly_price * (365 - availability_365)), 0) AS est_gross_annual_value
FROM clean_listings
WHERE has_valid_price = 1
GROUP BY neighbourhood
HAVING COUNT(*) >= 30
ORDER BY priced_listings DESC
LIMIT 10;

-- 3. Multi-Listing Hosts (Commercial Operators vs. Casual Hosts)
WITH host_summary AS (
    SELECT
        host_id,
        MAX(host_name) AS host_name,
        COUNT(*) AS active_listings_in_db,
        SUM(has_valid_price) AS priced_listings,
        ROUND(AVG(nightly_price), 2) AS avg_nightly_price,
        SUM(reviews_last_12m) AS total_reviews_ltm
    FROM clean_listings
    GROUP BY host_id
)
SELECT
    CASE
        WHEN active_listings_in_db = 1 THEN '1 listing (Casual)'
        WHEN active_listings_in_db BETWEEN 2 AND 5 THEN '2-5 listings (Small Portfolio)'
        ELSE '6+ listings (Commercial Operator)'
    END AS host_segment,
    COUNT(*) AS host_count,
    SUM(active_listings_in_db) AS total_listings,
    ROUND(100.0 * SUM(active_listings_in_db) / (SELECT COUNT(*) FROM clean_listings), 1) AS share_of_supply_pct,
    ROUND(AVG(avg_nightly_price), 2) AS segment_avg_price
FROM host_summary
GROUP BY host_segment
ORDER BY total_listings DESC;

-- 4. Top 3 Highest-Reviewed Listings per Room Type (JOIN + Window Function)
WITH ranked_listings AS (
    SELECT
        c.room_type,
        c.neighbourhood,
        c.listing_id,
        c.listing_name,
        c.nightly_price,
        r.total_review_rows,
        r.latest_review_date,
        RANK() OVER (
            PARTITION BY c.room_type
            ORDER BY r.total_review_rows DESC, c.reviews_last_12m DESC
        ) AS rank_in_room_type
    FROM clean_listings c
    INNER JOIN listing_review_stats r
        ON c.listing_id = r.listing_id
)
SELECT
    room_type,
    rank_in_room_type,
    neighbourhood,
    listing_id,
    listing_name,
    nightly_price,
    total_review_rows,
    latest_review_date
FROM ranked_listings
WHERE rank_in_room_type <= 3
ORDER BY room_type, rank_in_room_type;