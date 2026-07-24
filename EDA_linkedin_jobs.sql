USE Linkedin_jobs;

SELECT COUNT(*) AS total_rows FROM linkedin_jobs;

DESCRIBE linkedin_jobs;

SELECT employment_type, COUNT(*) AS cnt
FROM linkedin_jobs
GROUP BY employment_type
ORDER BY cnt DESC;

SELECT seniority_level, COUNT(*) AS cnt
FROM linkedin_jobs
GROUP BY seniority_level
ORDER BY cnt DESC;

SELECT industry, COUNT(*) AS cnt
FROM linkedin_jobs
GROUP BY industry
ORDER BY cnt DESC;

SELECT country, COUNT(*) AS cnt
FROM linkedin_jobs
GROUP BY country
ORDER BY cnt DESC;

SELECT 
    seniority_level,
    employment_type,
    COUNT(*) AS cnt
FROM linkedin_jobs
GROUP BY seniority_level, employment_type
ORDER BY seniority_level, cnt DESC;

SELECT 
    DATE_FORMAT(post_date, '%Y-%m') AS month,
    COUNT(*) AS cnt
FROM linkedin_jobs
GROUP BY DATE_FORMAT(post_date, '%Y-%m')
ORDER BY month;

SELECT 
    company_name,
    COUNT(*) AS cnt
FROM linkedin_jobs
GROUP BY company_name
ORDER BY cnt DESC
LIMIT 15;

SELECT 
    hiring_status,
    COUNT(*) AS cnt,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS pct_share
FROM linkedin_jobs
GROUP BY hiring_status
ORDER BY cnt DESC;

SELECT 
    location,
    COUNT(*) AS cnt
FROM linkedin_jobs
GROUP BY location
ORDER BY cnt DESC;

SELECT country, job_function, cnt, rnk
FROM (
    SELECT 
        country,
        job_function,
        COUNT(*) AS cnt,
        RANK() OVER (PARTITION BY country ORDER BY COUNT(*) DESC) AS rnk
    FROM linkedin_jobs
    GROUP BY country, job_function
) ranked
WHERE rnk <= 3
ORDER BY country, rnk;