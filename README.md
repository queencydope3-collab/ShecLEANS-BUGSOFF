# ShecLEANS-BUGSOFF
A detailed clearing and optimization of messy real world data!
## Project Overview
This project builds an automated data pipeline view using PostgreSQL 18 to clean, normalize, and model raw, uncurated e-commerce tracking logs. It converts broken strings, multi-format timestamps, and duplicate event data into production-ready analytical layers.

## Core Technical Skills Showcased
* **Database Architecture**: PostgreSQL infrastructure mapping.
* **Data Transformation (ELT)**: Text trimming, formatting overrides, and null handling.
* **Analytical SQL**: Window functions (`ROW_NUMBER() OVER`) for downstream row deduplication.

## Data Schema Fixed By This Pipeline
1. **Irregular Spacing**: Trims trailing whitespaces from actions (e.g., `' PURCHASE '` becomes `'PURCHASE'`).
2. **Casing Issues**: Normalizes mixed-case emails and country codes to clean, lowercase standards.
3. **Broken Timestamps**: Converts unstructured date text layouts dynamically into uniform database timestamps.
4. **Invalid Placeholders**: Intercepts dummy text parameters like `'missing'` and maps them safely to genuine numeric `NULL` markers.
5. **Hard Duplicates**: Flags and discards accidental double-click user transaction events using chronological ranking.
