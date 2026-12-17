-- 1. Row counts and distinct primary keys in raw_listings
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT id) AS distinct_listing_ids,
    COUNT(*) - COUNT(DISTINCT id) AS duplicate_or_null_id_diff
FROM raw_listings;

-- 2. Null or empty check on key listing columns
SELECT
    SUM(CASE WHEN id IS NULL THEN 1 ELSE 0 END) AS null_ids,
    SUM(CASE WHEN name IS NULL OR TRIM(name) = '' THEN 1 ELSE 0 END) AS missing_names,
    SUM(CASE WHEN neighbourhood IS NULL OR TRIM(neighbourhood) = '' THEN 1 ELSE 0 END) AS missing_neighbourhood,
    SUM(CASE WHEN neighbourhood_group IS NULL OR TRIM(neighbourhood_group) = '' THEN 1 ELSE 0 END) AS missing_neighbourhood_group,
    SUM(CASE WHEN price IS NULL THEN 1 ELSE 0 END) AS null_prices,
    SUM(CASE WHEN last_review IS NULL OR TRIM(last_review) = '' THEN 1 ELSE 0 END) AS missing_last_review
FROM raw_listings;

-- 3. Inspect room_type distribution and price behavior (min, max, nulls)
SELECT
    room_type,
    COUNT(*) AS listing_count,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM raw_listings), 2) AS pct_of_listings,
    MIN(price) AS min_price,
    MAX(price) AS max_price,
    SUM(CASE WHEN price IS NULL OR price <= 0 THEN 1 ELSE 0 END) AS zero_or_null_price_count
FROM raw_listings
GROUP BY room_type
ORDER BY listing_count DESC;

-- 4. Check orphan reviews (reviews whose listing_id is not in raw_listings)
SELECT
    COUNT(*) AS total_reviews,
    COUNT(DISTINCT r.listing_id) AS distinct_reviewed_listings,
    SUM(CASE WHEN l.id IS NULL THEN 1 ELSE 0 END) AS orphan_review_rows
FROM raw_reviews r
LEFT JOIN raw_listings l
    ON r.listing_id = l.id;