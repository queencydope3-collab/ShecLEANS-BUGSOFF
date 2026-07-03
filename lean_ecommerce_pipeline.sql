-- PostgreSQL 18 Analytical Data Transformation Pipeline
-- Purpose: Clean, normalize, and deduplicate raw e-commerce logging layers.

CREATE OR REPLACE VIEW stg_clean_ecommerce_events AS 
WITH normalized_data AS (
    SELECT
        event_id,
        session_id,
        -- 1. Strip trailing whitespaces and lowercase user emails
        TRIM(LOWER(user_identifier)) AS clean_user_email,
        
        -- 2. Safely parse multi-format timestamp text strings into datetime objects
        CASE 
            WHEN event_timestamp LIKE '%-%-%' AND length(event_timestamp) <= 16 
            THEN to_timestamp(event_timestamp, 'DD-MM-YYYY HH24:MI')
            ELSE event_timestamp::TIMESTAMP
        END AS event_at,
        
        -- 3. Standardize logging strings for clean indexing
        TRIM(UPPER(action_type)) AS standardized_action,
        
        -- 4. Strip currency symbols and catch invalid 'missing' placeholders
        CASE 
            WHEN item_price = 'missing' OR item_price = 'NULL' THEN NULL
            ELSE REPLACE(item_price, '$', '')::NUMERIC(10,2)
        END AS clean_price_usd,
        
        -- 5. Standardize structural categorical country codes
        UPPER(country_code) AS clean_country
    FROM raw_ecommerce_events
),
deduplicated_data AS (
    SELECT 
        *,
        -- 6. Flag accidental double-click transactions using a Window Function
        ROW_NUMBER() OVER(
            PARTITION BY session_id, clean_user_email, event_at, standardized_action, clean_price_usd 
            ORDER BY event_id
        ) AS transaction_rank
    FROM normalized_data
)
-- 7. Serve the polished, production-ready analytics model
SELECT 
    event_id,
    session_id,
    clean_user_email,
    event_at,
    standardized_action,
    clean_price_usd,
    clean_country
FROM deduplicated_data
WHERE transaction_rank = 1;
