USE Linkedin_jobs;

# Create the table structure to hold the job posting data
CREATE TABLE linkedin_jobs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    job_title VARCHAR(255),
    company_name VARCHAR(150),
    location VARCHAR(150),
    hiring_status VARCHAR(100),
    post_date DATETIME, 
    seniority_level VARCHAR(60),
    job_function VARCHAR(150),
    employment_type VARCHAR(100),
    industry VARCHAR(200)
) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

LOAD DATA LOCAL INFILE '/Users/suryadevrathjayakumar/Downloads/linkedin_job_posts_insights.csv'
INTO TABLE linkedin_jobs
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(job_title, company_name, location, hiring_status, post_date, seniority_level, job_function, employment_type, industry);

# to See column names, types, null
DESCRIBE Linkedin_jobs;

-- Peek at some rows
SELECT * FROM Linkedin_jobs LIMIT 10;

-- Row count
SELECT COUNT(*) FROM Linkedin_jobs;


SELECT
    SUM(TRIM(job_title) = '') AS job_title_blank,
    SUM(TRIM(company_name) = '') AS company_name_blank,
    SUM(TRIM(location) = '') AS location_blank,
    SUM(TRIM(hiring_status) = '') AS hiring_status_blank,
    SUM(TRIM(seniority_level) = '') AS seniority_level_blank,
    SUM(TRIM(job_function) = '') AS job_function_blank,
    SUM(TRIM(employment_type) = '') AS employment_type_blank,
    SUM(TRIM(industry) = '') AS industry_blank
FROM linkedin_jobs;

# Make a backup copy of the table before changing anything
CREATE TABLE linkedin_jobs_backup AS SELECT * FROM linkedin_jobs;

SET SQL_SAFE_UPDATES = 0;

# Converting all blank string values into proper NULLs
UPDATE linkedin_jobs
SET 
    job_title = NULLIF(TRIM(job_title), ''),
    company_name = NULLIF(TRIM(company_name), ''),
    location = NULLIF(TRIM(location), ''),
    hiring_status = NULLIF(TRIM(hiring_status), ''),
    seniority_level = NULLIF(TRIM(seniority_level), ''),
    job_function = NULLIF(TRIM(job_function), ''),
    employment_type = NULLIF(TRIM(employment_type), ''),
    industry = NULLIF(TRIM(industry), '');
    
# Find groups of duplicate job postings
SELECT job_title, company_name, location, post_date, COUNT(*) AS cnt
FROM linkedin_jobs
GROUP BY job_title, company_name, location, post_date
HAVING COUNT(*) > 1
ORDER BY cnt DESC;

SELECT COUNT(*) AS total_duplicate_groups,
       SUM(cnt) AS total_rows_in_duplicate_groups,
       SUM(cnt) - COUNT(*) AS extra_rows_to_remove
FROM (
    SELECT job_title, company_name, location, post_date, COUNT(*) AS cnt
    FROM linkedin_jobs
    GROUP BY job_title, company_name, location, post_date
    HAVING COUNT(*) > 1
) AS dup_groups;

SELECT *
FROM linkedin_jobs
WHERE job_title = 'DevOps Developer'
  AND company_name = 'IBM'
  AND location = 'Bengaluru East, Karnataka, India'
  AND post_date = '2023-04-09'
ORDER BY id
LIMIT 10;

SELECT COUNT(*) AS fully_garbled
FROM linkedin_jobs
WHERE job_title REGEXP '^[?\\s]+$';

SELECT id, job_title, company_name, location
FROM linkedin_jobs
WHERE job_title LIKE '%?%'
  AND job_title NOT REGEXP '^[?\\s]+$'
LIMIT 20;

SELECT COUNT(*) AS total_corrupted_rows
FROM linkedin_jobs
WHERE job_title LIKE '%?%';

SET SQL_SAFE_UPDATES = 0;

DELETE FROM linkedin_jobs
WHERE job_title LIKE '%?%';

SELECT COUNT(*) AS total_rows FROM linkedin_jobs;

SELECT job_title, company_name, location, post_date, COUNT(*) AS cnt
FROM linkedin_jobs
GROUP BY job_title, company_name, location, post_date
HAVING COUNT(*) > 1;

SELECT
    SUM(company_name IS NULL) AS company_name_nulls,
    SUM(location IS NULL) AS location_nulls,
    SUM(seniority_level IS NULL) AS seniority_level_nulls,
    SUM(job_function IS NULL) AS job_function_nulls,
    SUM(employment_type IS NULL) AS employment_type_nulls,
    SUM(industry IS NULL) AS industry_nulls,
    COUNT(*) AS total_rows
FROM linkedin_jobs;


UPDATE linkedin_jobs
SET 
    company_name = COALESCE(company_name, 'Not Specified'),
    location = COALESCE(location, 'Not Specified'),
    seniority_level = COALESCE(seniority_level, 'Not Specified'),
    job_function = COALESCE(job_function, 'Not Specified'),
    employment_type = COALESCE(employment_type, 'Not Specified'),
    industry = COALESCE(industry, 'Not Specified');

SELECT seniority_level, COUNT(*) AS cnt
FROM linkedin_jobs
GROUP BY seniority_level
ORDER BY cnt DESC;


SELECT seniority_level, HEX(LEFT(seniority_level, 3)) AS first_chars_hex, COUNT(*) AS cnt
FROM linkedin_jobs
WHERE seniority_level LIKE '% %' OR seniority_level REGEXP '^[[:space:]]'
GROUP BY seniority_level, HEX(LEFT(seniority_level, 3))
ORDER BY cnt DESC
LIMIT 10;

SELECT DISTINCT seniority_level,
       TRIM(REPLACE(REPLACE(REPLACE(seniority_level, '\n', ''), '\r', ''), '\t', '')) AS cleaned
FROM linkedin_jobs
WHERE seniority_level LIKE '%\n%' OR seniority_level LIKE '%\t%' OR seniority_level LIKE '%\r%';


UPDATE linkedin_jobs
SET 
    job_title = TRIM(REPLACE(REPLACE(REPLACE(job_title, '\n', ''), '\r', ''), '\t', '')),
    company_name = TRIM(REPLACE(REPLACE(REPLACE(company_name, '\n', ''), '\r', ''), '\t', '')),
    location = TRIM(REPLACE(REPLACE(REPLACE(location, '\n', ''), '\r', ''), '\t', '')),
    hiring_status = TRIM(REPLACE(REPLACE(REPLACE(hiring_status, '\n', ''), '\r', ''), '\t', '')),
    seniority_level = TRIM(REPLACE(REPLACE(REPLACE(seniority_level, '\n', ''), '\r', ''), '\t', '')),
    job_function = TRIM(REPLACE(REPLACE(REPLACE(job_function, '\n', ''), '\r', ''), '\t', '')),
    employment_type = TRIM(REPLACE(REPLACE(REPLACE(employment_type, '\n', ''), '\r', ''), '\t', '')),
    industry = TRIM(REPLACE(REPLACE(REPLACE(industry, '\n', ''), '\r', ''), '\t', ''));
    
UPDATE linkedin_jobs
SET 
    employment_type = seniority_level,
    seniority_level = 'Not Specified'
WHERE seniority_level IN ('Full-time', 'Part-time', 'Internship', 'Contract')
  AND employment_type = 'Not Specified';
  
  UPDATE linkedin_jobs
SET employment_type = TRIM(REPLACE(employment_type, 'Employment type', ''))
WHERE employment_type LIKE 'Employment type%';

SELECT seniority_level, COUNT(*) AS cnt
FROM linkedin_jobs
GROUP BY seniority_level
ORDER BY cnt DESC;

	SELECT employment_type, COUNT(*) AS cnt
FROM linkedin_jobs
GROUP BY employment_type
ORDER BY cnt DESC;

SELECT job_function, COUNT(*) AS cnt
FROM linkedin_jobs
GROUP BY job_function
ORDER BY cnt DESC;

SELECT industry, COUNT(*) AS cnt
FROM linkedin_jobs
GROUP BY industry
ORDER BY cnt DESC;

SELECT hiring_status, COUNT(*) AS cnt
FROM linkedin_jobs
GROUP BY hiring_status
ORDER BY cnt DESC;

UPDATE linkedin_jobs
SET hiring_status = TRIM(SUBSTRING_INDEX(hiring_status, '+', 1))
WHERE hiring_status LIKE '%+%';

SELECT hiring_status, COUNT(*) AS cnt
FROM linkedin_jobs
GROUP BY hiring_status
ORDER BY cnt DESC;

UPDATE linkedin_jobs
SET hiring_status = 'Not Specified'
WHERE hiring_status = 'Medical insurance';

SELECT location, COUNT(*) AS cnt
FROM linkedin_jobs
GROUP BY location
ORDER BY cnt DESC;

UPDATE linkedin_jobs
SET location = REPLACE(location, 'W�rttemberg', 'Württemberg')
WHERE location LIKE '%W�rttemberg%';

UPDATE linkedin_jobs
SET location = REPLACE(location, 'D�sseldorf', 'Düsseldorf')
WHERE location LIKE '%D�sseldorf%';

ALTER TABLE linkedin_jobs ADD COLUMN country VARCHAR(100);

UPDATE linkedin_jobs
SET country = TRIM(SUBSTRING_INDEX(location, ',', -1))
WHERE (LENGTH(location) - LENGTH(REPLACE(location, ',', ''))) = 2;

	SELECT country, COUNT(*) AS cnt
	FROM linkedin_jobs
	WHERE country IS NOT NULL
	GROUP BY country
	ORDER BY cnt DESC
	LIMIT 20;
    
SELECT location, COUNT(*) AS cnt
FROM linkedin_jobs
WHERE (LENGTH(location) - LENGTH(REPLACE(location, ',', ''))) = 1
  AND TRIM(SUBSTRING_INDEX(location, ',', -1)) REGEXP '^[A-Z]{2}$'
GROUP BY location
ORDER BY cnt DESC
LIMIT 20;

UPDATE linkedin_jobs
SET country = 'United States'
WHERE (LENGTH(location) - LENGTH(REPLACE(location, ',', ''))) = 1
  AND TRIM(SUBSTRING_INDEX(location, ',', -1)) REGEXP '^[A-Z]{2}$';
  
SELECT location, COUNT(*) AS cnt
FROM linkedin_jobs
WHERE (LENGTH(location) - LENGTH(REPLACE(location, ',', ''))) = 1
  AND country IS NULL
GROUP BY location
ORDER BY cnt DESC
LIMIT 20;

UPDATE linkedin_jobs
SET country = TRIM(SUBSTRING_INDEX(location, ',', -1))
WHERE (LENGTH(location) - LENGTH(REPLACE(location, ',', ''))) = 1
  AND country IS NULL;
  
SELECT location, COUNT(*) AS cnt
FROM linkedin_jobs
WHERE (LENGTH(location) - LENGTH(REPLACE(location, ',', ''))) = 0
GROUP BY location
ORDER BY cnt DESC;

UPDATE linkedin_jobs
SET country = location
WHERE (LENGTH(location) - LENGTH(REPLACE(location, ',', ''))) = 0
  AND location IN (
    'United States','India','Germany','United Kingdom','Australia','Spain',
    'Switzerland','China','Estonia','Czechia','Lithuania','Ukraine','Ireland',
    'Kosovo','Japan','Albania','Gibraltar','Portugal','Hong Kong SAR'
  );
  
UPDATE linkedin_jobs
SET country = CASE
    WHEN location IN (
        'New York City Metropolitan Area','San Francisco Bay Area','Los Angeles Metropolitan Area',
        'Washington DC-Baltimore Area','Dallas-Fort Worth Metroplex','Greater Chicago Area',
        'Greater Indianapolis','Greater Tampa Bay Area','Atlanta Metropolitan Area',
        'Greater Minneapolis-St. Paul Area','Greensboro--Winston-Salem--High Point Area',
        'Miami-Fort Lauderdale Area','Greater Philadelphia','Kansas City Metropolitan Area',
        'Cincinnati Metropolitan Area','Oklahoma City Metropolitan Area','Greater St. Louis',
        'Denver Metropolitan Area','Des Moines Metropolitan Area','San Diego Metropolitan Area',
        'Greater Boston','Salt Lake City Metropolitan Area','Raleigh-Durham-Chapel Hill Area',
        'Greater Evansville Area','Buffalo-Niagara Falls Area','Las Vegas Metropolitan Area',
        'Greater Sacramento','Greater Seattle Area','Louisville Metropolitan Area',
        'Greater Houston','Greater Phoenix Area','Quad Cities Metropolitan Area',
        'Greater Colorado Springs Area'
    ) THEN 'United States'
    WHEN location IN (
        'Mumbai Metropolitan Region','Greater Kolkata Area','Greater Bengaluru Area',
        'Pune/Pimpri-Chinchwad Area','Greater Delhi Area','Greater Hyderabad Area',
        'Greater Coimbatore Area','Greater Lucknow Area','Greater Vadodara Area','Greater Madurai Area'
    ) THEN 'India'
    WHEN location IN (
        'Greater Sydney Area','Greater Melbourne Area','Greater Perth Area','Greater Brisbane Area',
        'Wollongong Area','Greater Adelaide Area','Gold Coast'
    ) THEN 'Australia'
    WHEN location = 'Changzhou-Wuxi-Suzhou Metropolitan Area' THEN 'China'
    WHEN location IN ('Greater Leicester Area','Greater Stoke-on-Trent Area') THEN 'United Kingdom'
    WHEN location IN ('Frankfurt Rhine-Main Metropolitan Area','Greater Dusseldorf Area') THEN 'Germany'
    WHEN location IN ('Greater Zurich Area','Lausanne Metropolitan Area','Geneva Metropolitan Area') THEN 'Switzerland'
    WHEN location IN ('Greater Tokyo Area','Greater Nagoya') THEN 'Japan'
    WHEN location IN ('Greater Madrid Metropolitan Area','Greater Málaga Metropolitan Area') THEN 'Spain'
    WHEN location = 'Amsterdam Area' THEN 'Netherlands'
    ELSE country
END
WHERE (LENGTH(location) - LENGTH(REPLACE(location, ',', ''))) = 0
  AND country IS NULL;
  
UPDATE linkedin_jobs
SET country = 'Not Specified'
WHERE location = 'Not Specified';

UPDATE linkedin_jobs
SET country = 'Not Specified'
WHERE location = 'Brabantine City Row';

UPDATE linkedin_jobs
SET country = 'Not Specified'
WHERE location = 'Greater Portsmouth Area';

ALTER TABLE linkedin_jobs MODIFY COLUMN post_date DATE;

		