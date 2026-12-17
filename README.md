# Amsterdam Airbnb SQL Analytics & Data Pipeline

End-to-end local data engineering and SQL analytics project built with **Python** and **SQLite 3.45**, transforming raw [Inside Airbnb](http://insideairbnb.com/) data for **Amsterdam** (`10,612` listings and `571,927` reviews) into a clean analytical model with documented data quality rules and business insights.

---

## Project Architecture

text
data/ (listings.csv, reviews.csv.gz)
|
v  [load_to_sqlite.py]
airbnb.db (Raw Layer: raw_listings, raw_reviews)
|
v  [sql/01_data_audit.sql]
Data Quality Audit (grain, referential integrity, nulls, price anomalies)
|
v  [sql/02_cleaning_and_modeling.sql]
Modeled Layer (clean_listings, listing_review_stats)
|
v  [sql/03_business_analysis.sql]
Business Insights (pricing, neighbourhood supply, host segmentation, window rankings)

### Repository Structure
* `load_to_sqlite.py` - Automated ingestion script supporting both `.csv` and `.csv.gz` files into SQLite.
* `run_sql.py` - Lightweight CLI runner to execute `.sql` transformation scripts against `airbnb.db`.
* `sql/01_data_audit.sql` - Pre-cleaning diagnostic queries checking primary key uniqueness, missing values, price distributions, and orphan reviews.
* `sql/02_cleaning_and_modeling.sql` - Creates standardized analytical tables (`clean_listings` and `listing_review_stats`) using CTEs, explicit type casting, and null-handling flags.
* `sql/03_business_analysis.sql` - Analytical queries leveraging CTEs, `JOIN`s, conditional aggregations, and window functions (`RANK() OVER`).

---

## Data Quality Audit & Modeling Decisions

Before building metrics, `01_data_audit.sql` identified key structural characteristics of the Amsterdam extract:

* **Grain & Primary Key Integrity:** `10,612` rows and `10,612` distinct `id` values (`0` duplicates or null IDs).
* **Referential Integrity:** All `571,927` review rows across `9,610` reviewed listings match valid `listing_id` records in `raw_listings` (`0` orphan reviews).
* **100% Null `neighbourhood_group`:** Entirely unpopulated for Amsterdam; excluded from downstream analytical tables rather than imputed.
* **Missing Prices (`43.1%` of listings):** `4,573` listings have `NULL` prices (concentrated heavily in `Entire home/apt`, where only `50.4%` report a valid nightly rate). Modeled with an explicit `has_valid_price` flag and `NULL` standardization for `price <= 0` so average price metrics are never distorted by zero-values.

---

## Key Business Findings (Amsterdam)

### 1. Supply & Pricing by Room Type
| Room Type | Total Listings | Priced Listings | Valid Price % | Avg Nightly Price (EUR) | Avg Availability (Days/Yr) |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **Entire home/apt** | 8,579 | 4,320 | 50.4% | 401.23 | 81.5 |
| **Private room** | 1,987 | 1,674 | 84.2% | 205.38 | 141.3 |
| **Hotel room** | 24 | 23 | 95.8% | 226.74 | 272.3 |
| **Shared room** | 22 | 22 | 100.0% | 93.23 | 321.8 |

* **Takeaway:** Entire homes dominate total supply (`80.8%`) and command nearly double the average nightly rate of private rooms (`401.23` vs. `205.38`), while showing much tighter annual availability (`81.5` vs. `141.3` days/year).

### 2. Top Neighbourhoods by Priced Volume
* **De Baarsjes - Oud-West** leads in active priced supply (`965` listings, avg `366.65`/night), followed by **Centrum-West** (`853` listings, `389.55`/night) and **Centrum-Oost** (`672` listings, `347.54`/night).
* Among top-10 volume neighbourhoods, **De Pijp - Rivierenbuurt** (`394.90`) and **Zuid** (`389.89`) post the highest average nightly rates.

### 3. Host Concentration (Casual vs. Commercial Operators)
| Host Segment | Hosts | Total Listings | Share of Supply | Avg Nightly Price (EUR) |
| :--- | :---: | :---: | :---: | :---: |
| **1 listing (Casual)** | 8,627 | 8,627 | 81.3% | 376.12 |
| **2-5 listings (Small Portfolio)** | 535 | 1,341 | 12.6% | 279.59 |
| **6+ listings (Commercial Operator)** | 69 | 644 | 6.1% | 245.62 |

* **Takeaway:** `81.3%` of Amsterdam's supply is operated by single-listing hosts charging higher average rates (`376.12`), whereas multi-listing commercial operators (`6+` listings) represent `6.1%` of supply with lower average rates (`245.62`), driven largely by hostels and boutique hotels.

### 4. Category Misclassification Spotted via Window Functions
* Ranking top-reviewed listings per `room_type` (`RANK() OVER (PARTITION BY room_type ...)`) surfaced commercial hotel rooms listed under `Private room` (e.g., *Citiez Hotel Amsterdam* with `5,732` reviews) and a two-bedroom condo listed under `Hotel room` - highlighting why cross-checking text attributes against category labels is essential before reporting.

---

## How to Reproduce

1. **Download Amsterdam data** (`listings.csv` and `reviews.csv.gz`) from [Inside Airbnb](http://insideairbnb.com/get-the-data/) and place both files inside `data/`.
2. **Load raw tables into SQLite:**
bash
python load_to_sqlite.py



3. **Build clean & modeled tables:**
bash
python run_sql.py sql/02_cleaning_and_modeling.sql



4. **Run audit or business analysis queries** (`sql/01_data_audit.sql` and `sql/03_business_analysis.sql`) against `airbnb.db`.
