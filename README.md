# LinkedIn 2023 Jobs Analysis

SQL-based data cleaning and exploratory analysis of a messy LinkedIn 2023 job postings dataset (12.7K+ rows), paired with a Power BI dashboard analyzing hiring trends by country, seniority level, and job function.

I picked this dataset specifically because it was messy — it needed real cleanup before any analysis could be trusted.

## Files
- `Data_cleaning_Linkedin_jobs.sql` — table creation, data load, and all cleaning logic
- `EDA_linkedin_jobs.sql` — exploratory queries used to build the Power BI dashboard

## Data Issues Found & Fixed

**Blank and missing values**
Checked every column for blank strings, converted them to proper `NULL`s, then backfilled missing `company_name`, `location`, `seniority_level`, `job_function`, `employment_type`, and `industry` values with `'Not Specified'` so downstream grouping wouldn't silently drop rows.

**Corrupted rows**
Found and removed rows where `job_title` was fully garbled (encoded as `?` characters) — these were unrecoverable and would have skewed job-function analysis.

**Duplicate postings**
Identified duplicate groups using `job_title + company_name + location + post_date` and quantified how many extra rows needed removal before counting totals.

**Hidden whitespace/line breaks**
Several fields had trailing `\n`, `\r`, and `\t` characters (invisible in normal views but breaking `GROUP BY` aggregations) — stripped from every text column.

**Mislabeled columns**
Discovered that some rows had employment type values (`Full-time`, `Part-time`, `Internship`, `Contract`) sitting in the `seniority_level` column while `employment_type` was blank — corrected by swapping the values back into the right column.

**Encoding issues**
Fixed mojibake character corruption in location names (e.g., `W�rttemberg` → `Württemberg`, `D�sseldorf` → `Düsseldorf`).

**Inconsistent `hiring_status` values**
Trimmed trailing `+` suffixes and reclassified stray values (e.g., a `'Medical insurance'` entry that didn't belong in this field) as `'Not Specified'`.

**Country extraction from free-text `location`**
`location` had 0, 1, or 2 comma-separated parts depending on the entry. Built logic to:
- Extract country directly when location had 2 commas
- Detect US states via 2-letter codes when location had 1 comma
- Map ~60 metro/region names (e.g., `Greater Bengaluru Area`, `San Francisco Bay Area`, `Greater Sydney Area`) to their correct country when location had 0 commas
- Handle remaining edge cases and flag unmappable entries as `'Not Specified'`

**Data type correction**
Converted `post_date` from `DATETIME` to `DATE` for cleaner time-based analysis.

## Dashboard
Built in Power BI using the cleaned dataset — covers job postings by country, seniority level breakdown, top job functions, and hiring status.

## Tools
MySQL, Power BI
