### Exploratory Data Analysis - World Layoffs ###


# Table of Contents

-- 1. Company Layoff Metrics - Overall Company and Layoffs and Patterns
-- 2. Layoffs over Time
-- 3. Geographic Patterns - Layoffs by Country and Location
-- 4. Industry Insights - Layoffs by Industry
-- 5. Layoffs by Company Stage
-- 6. Estimated Workforce Size from Layoff Counts & Percentages
-- 7. Layoffs by Company
-- 8. Cumulative Totals and Additional Metrics
-- 9. Overall Insights


-- We're exploring the data set and finding trends, patterns and insights

SELECT *
FROM layoffs_staging2;


# total_laid_off refers to the total number of employees that were laid off by a company
# percentage_laid_off refers to the percentage of employees that were laid off at a company 


# Questions to Ask and Consider:

-- When did company layoffs peak?
-- Which industries were the most affected?
-- Which countries or regions had the greatest impact?
-- How did the layoffs impact compare with funds raised?
-- How severe were layoffs relative to company size?
-- Do funding and layoffs appear related?
-- Does company stage matter?
-- Are a few companies driving the totals?


-- Let's look at the number of layoffs!


## Company Layoff Metrics - Overall Company and Layoffs and Patterns ##


# Find the highest number of people laid off and the highest percentage of people laid off

SELECT MAX(total_laid_off), MAX(percentage_laid_off)
FROM layoffs_staging2;

SELECT company, MAX(total_laid_off), MAX(percentage_laid_off)
FROM layoffs_staging2
WHERE total_laid_off > 1000
GROUP BY company;

SELECT company, industry, MAX(total_laid_off), MAX(percentage_laid_off)
FROM layoffs_staging2
WHERE total_laid_off >= 10000
GROUP BY company, industry;

-- Key Findings: Intel had the highest number of total_laid_off at 22,000 employees and the highest percentage_laid_off is 100%


# Find the average number of layoffs and the average percentage of layoffs

SELECT AVG(total_laid_off) AS average_laid_off, 
AVG(percentage_laid_off) AS average_percentage_laid_off
FROM layoffs_staging2; 


# Find the median number of layoffs and the median percentage of layoffs

WITH ranked AS (
    SELECT
        total_laid_off,
        ROW_NUMBER() OVER (ORDER BY total_laid_off) AS rn,
        COUNT(*) OVER () AS n
    FROM layoffs
    WHERE total_laid_off IS NOT NULL
)
SELECT AVG(total_laid_off) AS median_laid_off
FROM ranked
WHERE rn IN (FLOOR((n + 1) / 2), FLOOR((n + 2) / 2));

WITH ranked AS (
    SELECT
        percentage_laid_off,
        ROW_NUMBER() OVER (ORDER BY percentage_laid_off) AS rn,
        COUNT(*) OVER () AS n
    FROM layoffs
    WHERE percentage_laid_off IS NOT NULL
)
SELECT AVG(percentage_laid_off) AS median_percentage_laid_off
FROM ranked
WHERE rn IN (FLOOR((n + 1) / 2), FLOOR((n + 2) / 2));


# Find the number of companies where the total_laid_off is greater than 10000 employees

SELECT * 
FROM layoffs_staging2
WHERE total_laid_off >= 10000
ORDER BY total_laid_off DESC;

-- Key Findings: Amazon, Google, Intel, Meta, Microsoft and Tesla had the highest total_laid_off greater than 10000 employees
-- Key Findings: Intel laid off the most employees at 22,000 in 2025
-- Key Findings: Intel has laid off employees consecutively for the past two years up until 2026
-- Key Findings: Meta and Tesla raised the most funds yet they both laid off over 10000 employees
-- Key Findings: Most of the layoffs were made in the Consumer, Hardware and Retail industries 


# Find the number of companies that laid off everyone and went out of business and order them by total_laid_off
# 1.0 represents 100, meaning 100% of the company was laid off. Everybody was laid off and an entire company went under.

SELECT *
FROM layoffs_staging2
WHERE percentage_laid_off = 1
ORDER BY total_laid_off DESC;



## Layoffs over Time ##


# Monthly and Yearly Layoffs #

# Find the earliest and latest dates for the layoffs

SELECT MIN(`date`), MAX(`date`)
FROM layoffs_staging2;


# Find the total layoffs per year

SELECT YEAR(`date`) AS `year`, SUM(total_laid_off) AS total_annual_layoffs
FROM layoffs_staging2
GROUP BY YEAR(`date`)
ORDER BY YEAR(`date`);

-- Key Findings: Layoffs peaked in 2023 having the highest number of layoffs recorded, making it the worst year for companies and employees
-- Key Findings: From 2021 to 2022, the number of total annual layoffs skyrocketed by over 950%
-- Key Findings: Total annual layoffs have dropped sharply by nearly 60% from 2023 up until this year

-- Insights: The increase in the number of total annual layoffs from 2021 to 2023 is likely due to the lifting of pandemic restrictions and the releasing of staff that were deemed unnecessary
-- Insights: The subsequent decrease in layoffs is likely due to the reorganization of the workforce and the hiring of new staff in multiple industries after restrictions were lifted


# Find the total layoffs per month

SELECT MONTH(`date`) AS `month`, SUM(total_laid_off) AS total_monthly_layoffs
FROM layoffs_staging2
GROUP BY MONTH(`date`)
ORDER BY MONTH(`date`);


# Find the total layoffs per month by year

SELECT YEAR(`date`) AS year, MONTH(`date`) AS month, COUNT(*) AS total_layoffs 
FROM layoffs_staging2 
GROUP BY year, month 
ORDER BY year, month;

-- Key Findings: The number of total layoffs started to increase in January 2022 and fluctuacted in size up until they started to rapidly decline in 2024


# Find the average layoffs per year

SELECT YEAR(`date`) AS `year`, AVG(total_laid_off) AS total_annual_layoffs
FROM layoffs_staging2
GROUP BY YEAR(`date`)
ORDER BY YEAR(`date`);


# Find the average layoffs per month

SELECT MONTH(`date`) AS `month`, AVG(total_laid_off) AS total_annual_layoffs
FROM layoffs_staging2
GROUP BY MONTH(`date`)
ORDER BY MONTH(`date`);


# Month-over-Month Percentage Change #

# Calculate the month-over-month percentage change in layoffs to highlight increases or decreases

WITH monthly_layoffs AS (
  SELECT
    DATE_FORMAT(`date`, '%Y-%m') AS MONTH,
    COUNT(*) AS layoffs
  FROM layoffs_staging2
  GROUP BY MONTH
)
SELECT MONTH,
  layoffs,
  LAG(layoffs) OVER (ORDER BY month) AS prior_month_layoffs,
  ROUND(
    100.0 * (layoffs - LAG(layoffs) OVER (ORDER BY MONTH))
    / NULLIF(LAG(layoffs) OVER (ORDER BY MONTH), 0), 2
  ) AS mom_change_pct
FROM monthly_layoffs
ORDER BY MONTH;

-- Key Findings: January 2021 had the highest recorded month-over-month percentage increase in layoffs of over 233%
-- Key Findings: August 2021 had the second highest recorded month-over-month percentage increase in layoffs of 200%
-- Key Findings: 2022 witnessed four month-over-month percentage increases in layoffs of over 100% between seasons


# Year-over-Year Percentage Change #

#  Calculate the year-over-year percentage change in layoffs to highlight increases or decreases

WITH yearly_layoffs AS (
  SELECT
    YEAR(`date`) AS year,
    COUNT(*) AS layoffs
  FROM layoffs_staging2
  GROUP BY YEAR(`date`)
),
yearly_layoffs_with_prior AS (
  SELECT
    year,
    layoffs,
    LAG(layoffs) OVER (ORDER BY year) AS prior_year_layoffs
  FROM yearly_layoffs
)
SELECT
  year,
  layoffs,
  prior_year_layoffs,
  ROUND(
    100.0 * (layoffs - prior_year_layoffs)
    / NULLIF(prior_year_layoffs, 0),
    2
  ) AS yoy_change_pct
FROM yearly_layoffs_with_prior
ORDER BY year;

-- Key Findings: 2021-2022 witnessed the highest recorded year-over-year percentage change increase in layoffs of over 2,500%


# Find the sum of the total number of layoffs by date

SELECT `date`, SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY `date`
ORDER BY 1 DESC;


# Find the sum of the total number of layoffs by year

SELECT YEAR(`date`), SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY YEAR(`date`)
ORDER BY 1 DESC;

-- Key Findings: Layoffs started at over 140,000 employees in 2020, but dropped sharply in 2021 and suddenly surged again in 2022, possibly due to lack of financial and economic activity because of pandemic restrictions
-- Key Findings: The highest number of layoffs occurred in 2023 and started to rapidly decline afterward, possibly due to the end of pandemic restrictions and after hiring resumed
-- Key Findings: Regarding the declines in sum of the total number of layoffs, numbers dropped by a Y-o-Y percent change of over 40% from 2023 to 2024
-- Key Findings: Sums in the total number of layoffs dropped by a Y-o-Y percent change of over 16% from 2024 to 2025 and by over 17% from 2025 to 2026

-- Insights: The data indicates that the changes in the number of monthly and yearly layoffs have been affected by a series of patterns.
-- Insights: These patterns may likely stem from economic cycles, seasonal employment, seasonal changes, and the pandemic itself
-- Insights: Pandemic restrictions affected financial and economic activity, which affected sales revenues, profits, profit margins, and ultimately employee retention rates



## Geographic Patterns - Layoffs by Country and Location ##


# Layoffs by Country #  

# Find out which countries had the highest sum of the total number of layoffs

SELECT country, SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY country
ORDER BY 2 DESC;

-- Key Findings: The United States, India, Germany, UK, Sweden, Canada, Israel, Brazil, Australia, China, Singapore, and Indonesia have suffered the most layoffs
-- Key Findings: Regionally, North America, Europe and Southeast Asia have experienced the highest number of company layoffs


# Layoffs by Overall Location #

# Find out which overall locations had the highest sum of the total number of layoffs

SELECT location, SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY location
ORDER BY 2 DESC;

-- Key Findings: The SF Bay Area, Seattle, Bengaluru, New York City and Sacramento had the highest number of layoffs by location


# Layoffs by U.S. Location #

# Find out which U.S. locations had the highest sum of the total number of layoffs

SELECT location, SUM(total_laid_off)
FROM layoffs_staging2
WHERE location NOT LIKE '%, Non-U.S.%' AND NOT 'Non-U.S.'
GROUP BY location
ORDER BY 2 DESC;

-- Key Findings: A large number of layoffs have occurred in major U.S. cities in the Southwest and along the West Coast
-- Key Findings: The largest concentration of layoffs occurred in the SF Bay Area and Seattle
-- Key Findings: Austin, Boston, Chicago, Los Angeles, New York City, Seattle, and the SF Bay Area suffered the most layoffs


# Find out which U.S. companies had the highest sum of the total number of layoffs by company, location, and industry

SELECT company, industry, country, location, SUM(total_laid_off)
FROM layoffs_staging2
WHERE country = 'United States'
GROUP BY company, location, industry
ORDER BY 1 DESC;

-- Key Findings: Meta, Microsoft, Intel, Salesforce, Tesla, Uber, Micron, and Intuit had the highest total number of layoffs


# Layoffs by Non-U.S. Location #

# Find out which Non-U.S. locations had the highest sum of the total number of layoffs

SELECT location, SUM(total_laid_off)
FROM layoffs_staging2
WHERE location LIKE '%, Non-U.S.%'
GROUP BY location
ORDER BY 2 DESC;

-- Key Findings: Most of the layoffs occurred in major cities in Canada, Israel, Brazil, and parts of Europe and Southeast Asia
-- Key Findings: The fewest layoffs occurred in major cities in Mexico, South America and parts of the Middle East


# Percentage of Total Layoffs by Country #

SELECT country, 
SUM(total_laid_off) AS Total_laid_off,
(SUM(total_laid_off) / (SELECT SUM(total_laid_off) FROM 
layoffs_staging2) * 100) AS Percentage_laid_off	
FROM layoffs_staging2
GROUP BY country;

-- Key Findings: 72% of all layoffs were made by companies in the United States
-- Key Findings: Nearly 8% of all layoffs were by companies in India, nearly 4% in Germany, nearly 3% in the UK, 2.5% in Sweden, and 2% in Canada


# Monthly and Yearly Layoff Patterns by Country #

# Monthly Layoff Patterns by Country

SELECT country,
DATE_FORMAT(date, '%Y-%m') AS month,
SUM(total_laid_off) AS total_laid_off
FROM layoffs_staging2
GROUP BY country, month
ORDER BY country, month;

-- Key Insights: The United States has had the highest number of monthly layoffs


# Yearly Layoff Patterns by Country

SELECT country,
YEAR(`date`) AS YEAR,
SUM(total_laid_off) AS total_laid_off
FROM layoffs_staging2
GROUP BY country, year
ORDER BY country, year;

-- Key Insights: The United States has had the highest number of yearly layoffs


# Comparisons of Layoffs across Industries by Country #

SELECT industry, country, SUM(total_laid_off) AS total_layoffs,
ROUND(SUM(total_laid_off) / NULLIF(COUNT(DISTINCT company), 0), 2) AS avg_layoffs_per_company
FROM layoffs_staging2    
GROUP BY industry, country
ORDER BY total_layoffs DESC;

-- Key Findings: The Consumer, Food, Finance, Hardware, Healthcare, Infrastructure, Other, Retail, Sales, and Transportation industries were the most affected
-- Key Findings: The rest of the industries were the least affected

-- Insights: North America, Europe, and Southeast Asia are the regions that are the most prone to layoffs and suffer from a greater degree of sector vulnerability than most other regions with a few exceptions
-- Insights: A large number of industries in these regions have proven to be vulnerable to systemic shocks and financial and economic fluctuations due to crises, economic cycles and seasonal employment
-- Insights: A large number of U.S. and Non-U.S. locations that were affected by company layoffs are major financial hubs
-- Insights: Companies in these regions may need to implement safeguards to prevent further layoffs from occuring and maintain employee retention rates without affecting company revenues and profitability



## Industry Insights - Layoffs by Industry ## 

# Let's look at the industries and the sum of the total number of layoffs per industry and group them by industry
# Find out which industries were impacted the most by layoffs, the average layoffs per company by industry, and the overall average amount of layoffs by industry


# Industry Breakdown and Sector Analysis #

# Overview of Sectors

-- 1. Overall totals by sector
SELECT
    industry,
    COUNT(*) AS layoff_events,
    COUNT(DISTINCT company) AS companies_affected,
    SUM(total_laid_off) AS total_laid_off,
    ROUND(AVG(percentage_laid_off) * 100, 2) AS avg_percent_laid_off
FROM layoffs_staging2
WHERE industry IS NOT NULL
GROUP BY industry
ORDER BY total_laid_off DESC;

-- 2. Top 10 sectors by total layoffs
SELECT
    industry,
    SUM(total_laid_off) AS total_laid_off
FROM layoffs_staging2
WHERE industry IS NOT NULL
GROUP BY industry
ORDER BY total_laid_off DESC
LIMIT 10;

-- 3. Sector layoffs by year
SELECT
    YEAR(`date`) AS layoff_year,
    industry,
    SUM(total_laid_off) AS total_laid_off
FROM layoffs_staging2
WHERE industry IS NOT NULL
  AND `date` IS NOT NULL
GROUP BY YEAR(`date`), industry
ORDER BY layoff_year, total_laid_off DESC;

-- 4. Sector layoffs by month
SELECT
    MONTH(`date`) AS layoff_month,
    industry,
    SUM(total_laid_off) AS total_laid_off
FROM layoffs_staging2
WHERE industry IS NOT NULL
  AND `date` IS NOT NULL
GROUP BY MONTH(`date`), industry
ORDER BY layoff_month, total_laid_off DESC;

-- 5. Largest single layoff event in each sector
WITH ranked_events AS (
    SELECT
        industry,
        company,
        `date`,
        total_laid_off,
        ROW_NUMBER() OVER (
            PARTITION BY industry
            ORDER BY total_laid_off DESC
        ) AS event_rank
    FROM layoffs_staging2
    WHERE industry IS NOT NULL
      AND total_laid_off IS NOT NULL
)
SELECT industry, company, `date`, total_laid_off
FROM ranked_events
WHERE event_rank = 1
ORDER BY total_laid_off DESC;

-- Key Findings: The Finance, Healthcare, Retail, Other, Consumer, Transportation, and Food industries all suffered the most layoff events
-- Key Findings: The Finance industry was the most heavily afflicted industry having nearly 350 companies that were affected by the layoffs
-- Key Findings: The Retail industry suffered the most amount of total layoffs at more than 210,000 employees
-- Key Findings: The Aerospace industry has the highest avg_percent_laid_off of more than 27% despite having some of the lowest amount of layoff events, total layoffs, and companies affected

    
# Sector-Specific Trends #

# Total Layoffs by Industry

SELECT industry, SUM(total_laid_off) AS total_layoff
FROM layoffs_staging2
GROUP BY industry
ORDER BY total_layoff DESC;

-- Key Findings: The Retail, Consumer, Transportation, Hardware, Finance, Food, Healthcare, Infrastructure, Sales, and Other industries have suffered the most total layoffs
-- Key Findings: A number of these affected industries are or may be critical to financial and economic stability and vitality


# Average Layoffs per Company by Industry

SELECT company, industry, AVG(total_laid_off) AS avg_layoffs
FROM world_layoffs.layoffs_staging2
GROUP BY company, industry;


# Find the average percentage_laid_off per industry

SELECT DISTINCT industry, AVG(percentage_laid_off) AS avg_industry_pct
FROM layoffs_staging2
GROUP BY industry
ORDER BY 2 ASC;


# Find the overall average percentage_laid_off by industry

SELECT AVG(industry_avg) AS overall_average
FROM (
    SELECT industry, AVG(percentage_laid_off) AS industry_avg
    FROM layoffs_staging2
    GROUP BY industry
) AS industry_averages;

-- Key Findings: The overall average percentage_laid_off for companies by industry is around 17.65%
-- Key Findings: Most of the other industries' average percentage_laid_off fell within a range of 14% to 20%
-- Key Findings: Seven industries (Aerospace, Food, Construction, Energy, Crypto, Healthcare, AI) had an average percentage_laid_off of over 20%
-- Key Findings: Five industries (Security, Data, Sales, Support, Hardware) had the lowest average percentage_laid_off

-- Insights: A number of the affected industries are or may be critical to financial and economic vitality and stability in times of crisis
-- Insights: Transportation, Finance, Food, Healthcare and Infrastructure industries are or may prove to be some of the most vulnerable and critical industries in the global economy
-- Insights: Companies may need to consider making more domestic investments and policy changes to prevent further layoffs from occuring or from reaching unsustainable levels that could affect their survivability



## Layoffs by Company Stage ##


# Find the sum of the total number of layoffs based on the stage of the company

SELECT stage, SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY stage
ORDER BY 1 DESC;

-- Key Findings: Most of the layoffs were made by Post-IPO companies, Unknown companies, and Acquired companies that were bought out through M&A
-- Key Findings: The highest number of layoffs were made by Post-IPO companies
-- Key Findings: The lowest number of layoffs were made by Subsidiaries, Seed companies, and Series I and Series J companies


# Find the highest number of people laid off and the highest percentage of people laid off based on the stage of the company

SELECT stage, MAX(total_laid_off), MAX(percentage_laid_off)
FROM layoffs_staging2
GROUP BY stage
ORDER BY 1 DESC;

-- Key Findings: Acquired companies laid off the most people at 960 employees and the highest percentage of people laid off is 100%


# Find the average number of people laid off and the average percentage of people laid off based on the stage of the company

SELECT stage, AVG(total_laid_off), AVG(percentage_laid_off)
FROM layoffs_staging2
GROUP BY stage
ORDER BY 1 DESC;

-- Key Findings: Post-IPO companies laid off the most people at roughly 493 employees, Seed companies had the highest average percentage of people laid off at 65%
-- Note: Averages are sensitive to outliers


# Find the median number of people laid off and the median percentage of people laid off based on the stage of the company

WITH layoffs_ranked AS (
    SELECT
        stage,
        total_laid_off,
        ROW_NUMBER() OVER (
            PARTITION BY stage
            ORDER BY total_laid_off
        ) AS rn,
        COUNT(*) OVER (
            PARTITION BY stage
        ) AS cnt
    FROM layoffs_staging2
    WHERE total_laid_off IS NOT NULL
),
layoffs_median AS (
    SELECT
        stage,
        AVG(total_laid_off) AS median_laid_off
    FROM layoffs_ranked
    WHERE rn IN (FLOOR((cnt + 1) / 2), FLOOR((cnt + 2) / 2))
    GROUP BY stage
),
percentages_ranked AS (
    SELECT
        stage,
        percentage_laid_off,
        ROW_NUMBER() OVER (
            PARTITION BY stage
            ORDER BY percentage_laid_off
        ) AS rn,
        COUNT(*) OVER (
            PARTITION BY stage
        ) AS cnt
    FROM layoffs_staging2
    WHERE percentage_laid_off IS NOT NULL
),
percentages_median AS (
    SELECT
        stage,
        AVG(percentage_laid_off) AS median_percentage_laid_off
    FROM percentages_ranked
    WHERE rn IN (FLOOR((cnt + 1) / 2), FLOOR((cnt + 2) / 2))
    GROUP BY stage
)
SELECT
    l.stage,
    l.median_laid_off,
    p.median_percentage_laid_off
FROM layoffs_median AS l
LEFT JOIN percentages_median AS p
    ON l.stage = p.stage
ORDER BY l.median_laid_off DESC;


## Estimated Workforce Size from Layoff Counts & Percentages ##

WITH company_estimates AS (
    SELECT
        company,
        total_laid_off,
        percentage_laid_off,
        total_laid_off / percentage_laid_off AS estimated_workforce
    FROM layoffs
    WHERE total_laid_off IS NOT NULL
      AND percentage_laid_off > 0
),
size_groups AS (
    SELECT
        company,
        percentage_laid_off,
        CASE
            WHEN estimated_workforce < 100 THEN 'Under 100'
            WHEN estimated_workforce < 1000 THEN '100–999'
            WHEN estimated_workforce < 10000 THEN '1,000–9,999'
            ELSE '10,000+'
        END AS size_group
    FROM company_estimates
),
ranked AS (
    SELECT
        size_group,
        percentage_laid_off,
        ROW_NUMBER() OVER (
            PARTITION BY size_group
            ORDER BY percentage_laid_off
        ) AS rn,
        COUNT(*) OVER (PARTITION BY size_group) AS n
    FROM size_groups)

SELECT
    size_group,
    COUNT(*) AS company_count,
    AVG(percentage_laid_off) AS average_percentage_laid_off,
    AVG(CASE
        WHEN rn IN (FLOOR((n + 1) / 2), FLOOR((n + 2) / 2))
        THEN percentage_laid_off
    END) AS median_percentage_laid_off
FROM ranked
GROUP BY size_group
ORDER BY MIN(
    CASE size_group
        WHEN 'Under 100' THEN 1
        WHEN '100–999' THEN 2
        WHEN '1,000–9,999' THEN 3
        ELSE 4
    END);

-- Note: This is a derived estimate and limitation, not a direct company-size measure


## Company Funding and Layoff Patterns ##


# Find the number of companies ordered by the amount of funds that were raised

SELECT company, MAX(funds_raised_millions) AS funds_raised_millions
FROM layoffs_staging2
GROUP BY company
ORDER BY funds_raised_millions DESC;

-- Key Findings: Netflix raised the most amount of funds at over $121 billion
-- Key Findings: Fourteen companies raised over $10 billion in funding


# Find the number of companies ordered by the amount of funds raised by industry and country

SELECT company, industry, country, MAX(funds_raised_millions) AS funds_raised_millions
FROM layoffs_staging2
GROUP BY company, industry, country
ORDER BY funds_raised_millions DESC; 


# Find the median funds raised

WITH ranked AS (
    SELECT
        funds_raised_millions,
        ROW_NUMBER() OVER (ORDER BY funds_raised_millions) AS rn,
        COUNT(*) OVER () AS n
    FROM layoffs_staging2
    WHERE funds_raised_millions IS NOT NULL
)
SELECT AVG(funds_raised_millions) AS median_funds_raised_millions
FROM ranked
WHERE rn IN (FLOOR((n + 1) / 2), FLOOR((n + 2) / 2));

-- Key Findings: The median funds raised for companies is $175.5 million 


# Find the median funds raised per industry

WITH ranked AS (
    SELECT
        industry,
        funds_raised_millions,
        ROW_NUMBER() OVER (
            PARTITION BY industry
            ORDER BY funds_raised_millions
        ) AS rn,
        COUNT(*) OVER (PARTITION BY industry) AS n
    FROM layoffs_staging2
    WHERE funds_raised_millions IS NOT NULL
      AND industry IS NOT NULL
)
SELECT
    industry,
    AVG(funds_raised_millions) AS median_funds_raised_millions
FROM ranked
WHERE rn IN (FLOOR((n + 1) / 2), FLOOR((n + 2) / 2))
GROUP BY industry
ORDER BY median_funds_raised_millions DESC;


# Find the average funds raised

SELECT AVG(funds_raised_millions) AS average_funds_raised_millions
FROM layoffs
WHERE funds_raised_millions IS NOT NULL;

-- Key Findings: The average funds raised for companies is approximately $910 million


# Find the average funds raised per industry

SELECT
    industry,
    AVG(funds_raised_millions) AS average_funds_raised_millions
FROM layoffs_staging2
WHERE funds_raised_millions IS NOT NULL
  AND industry IS NOT NULL
GROUP BY industry
ORDER BY average_funds_raised_millions DESC;

-- Key Findings: Seven industries had funds raised that were higher than the average
-- Key Findings: Three industries are or may be statistical outliers that are driving the average


# Find the number of companies that raised more than $1 billion in funding

SELECT COUNT(company)
FROM layoffs_staging2
WHERE funds_raised_millions > 1000
ORDER BY funds_raised_millions DESC;

-- Key Findings: Over 1000 companies had raised over $1 billion in funding


# Find the number of companies that raised more than $10 billion in funding

SELECT COUNT(company)
FROM layoffs_staging2
WHERE funds_raised_millions > 10000
ORDER BY funds_raised_millions DESC;

-- Key Findings: 120 companies had raised over $10 billion in funding


# Find the number of companies that laid off all of their employees

SELECT COUNT(company)
FROM layoffs_staging2
WHERE percentage_laid_off = 1
ORDER BY funds_raised_millions DESC;

-- Key Findings: There are over 570 companies that laid off 100% of their employees 


# Find the number of companies that laid off all of their employees and raised $1 billion or more in funding

SELECT *
FROM layoffs_staging2
WHERE percentage_laid_off = 1 AND funds_raised_millions >= 1000
ORDER BY funds_raised_millions DESC;

-- Key Findings: Nine companies that laid off 100% of their employees had raised $1 billion or more in funding
-- Key Findings: Most of the companies were either Post IPO, Series E, or Unknown
-- Key Findings: Two thirds of the companies are based in the United States
-- Key Findings: One third of the companies were in the Transportation industry


# Layoffs Impact compared to Funds Raised

SELECT 
	company, stage,
    MAX(funds_raised_millions) AS funds_raised_millions,
    SUM(total_laid_off) AS total_laid_off,
    MAX(percentage_laid_off) AS highest_reported_layoff_percentage
FROM layoffs_staging2
GROUP BY company, stage
ORDER BY 1 DESC;

WITH company_totals AS (
    SELECT
        company,
        MAX(funds_raised_millions) AS funds_raised_millions,
        SUM(total_laid_off) AS total_laid_off,
        AVG(percentage_laid_off) AS avg_percentage_laid_off
    FROM layoffs_staging2
    GROUP BY company
)
SELECT
    CASE
        WHEN funds_raised_millions < 10 THEN 'Under $10M'
        WHEN funds_raised_millions < 100 THEN '$10M–$99M'
        WHEN funds_raised_millions < 1000 THEN '$100M–$999M'
        ELSE '$1B or more'
    END AS funding_band,
    COUNT(*) AS companies,
    ROUND(AVG(total_laid_off), 1) AS avg_people_laid_off,
    ROUND(AVG(avg_percentage_laid_off) * 100, 1) AS avg_layoff_percentage
FROM company_totals
WHERE funds_raised_millions IS NOT NULL
GROUP BY funding_band
ORDER BY MIN(funds_raised_millions);



## Layoffs by Company ##

	# Total number of layoffs per company
	# Number of layoff events per company
	# Largest single layoff per company 
	# Average and median layoffs per event 
	# First and most recent layoff dates  
 
SELECT company, SUM(total_laid_off) AS total_people_laid_off, 
	COUNT(*) AS layoff_events,
	MAX(total_laid_off) AS largest_single_layoff,
	ROUND(AVG(total_laid_off), 1) AS avg_laid_off_per_event,
	MIN(`date`) AS first_layoff_date, 
	MAX(`date`) AS latest_layoff_date
	FROM layoffs_staging2
	WHERE total_laid_off IS NOT NULL
	GROUP BY company
	ORDER BY total_people_laid_off DESC
    LIMIT 20;


## Cumulative Totals and Additional Metrics ##


# Top Companies by Layoff Count #

# Let's look at the top companies and the sum of the total number of layoffs per company and group them by company
# Find the top companies by layoff count and find out which companies were impacted the most by layoffs

SELECT company, SUM(total_laid_off) AS total_comp_layoff
FROM layoffs_staging2
GROUP BY company
ORDER BY total_comp_layoff DESC;

-- Key Findings: Amazon, Intel, Meta, Microsoft, Cisco and Salesforce made the most layoffs


# Monthly Rolling Totals of Layoffs #

# Create a progression or rolling total of layoffs based on the month

SELECT SUBSTRING(`date`,1,7) AS `MONTH`, SUM(total_laid_off)
FROM layoffs_staging2
WHERE SUBSTRING(`date`,1,7) IS NOT NULL
GROUP BY `MONTH`
ORDER BY 1 DESC;

WITH Rolling_Total AS
(
SELECT SUBSTRING(`date`,1,7) AS `MONTH`, SUM(total_laid_off) AS total_off
FROM layoffs_staging2
WHERE SUBSTRING(`date`,1,7) IS NOT NULL
GROUP BY `MONTH`
ORDER BY 1 DESC
)
SELECT `MONTH`, total_off,
SUM(total_off) OVER(ORDER BY `MONTH`) AS rolling_total
FROM Rolling_Total;

-- Key Findings: Monthly layoffs started surging in 2022 and have been increasing sporadically since then depending on the industry due to economic cycles and seasonal employment patterns


# Yearly Rolling Totals of Layoffs #

# Create a progression or rolling total of layoffs based on the year

WITH Yearly_Totals AS (
    SELECT YEAR(date) AS year, SUM(total_laid_off) AS total_laid_off
    FROM world_layoffs.layoffs_staging2
    GROUP BY YEAR(date)
)
SELECT year, 
       total_laid_off, 
       SUM(total_laid_off) OVER (ORDER BY year) AS rolling_total
FROM Yearly_Totals
ORDER BY year;

-- Key Findings: The number of yearly total layoffs spiked by nearly 175% from 2021 to 2022
-- Key Findings: The number of yearly total layoffs went up by 90% from 2022 to 2023

-- Insights: The number of yearly total layoffs started declining after pandemic restrictions were limited and hiring resumed
-- Insights: There is a stark difference between the monthly and yearly rolling totals


# Find the number of company layoffs that were made per year

SELECT company, YEAR(`date`), SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY company, YEAR(`date`)
ORDER BY company ASC;


# Find the number of company layoffs that were made per month

SELECT company, MONTH(`date`), SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY company, MONTH(`date`)
ORDER BY company ASC;


# Rankings #

# Rank which years that the companies laid off the most employees

SELECT company, YEAR(`date`), SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY company, YEAR(`date`)
ORDER BY 3 DESC;

WITH Company_Year (company, years, total_laid_off) AS
(
SELECT company, YEAR(`date`), SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY company, YEAR(`date`)
), Company_Year_Rank AS
(SELECT *, 
DENSE_RANK() OVER(PARTITION BY years ORDER BY total_laid_off DESC) AS Ranking
FROM Company_Year
WHERE years IS NOT NULL
)
SELECT *
FROM Company_Year_Rank
WHERE Ranking <= 10;

-- Key Findings: Amazon, Cisco, Intel, Meta, and Microsoft have made massive layoffs almost consecutively since 2022-2023
-- Key Findings: Salesforce has made layoffs almost consecutively since 2020


# Rank which industries in which the companies laid off the most employees

SELECT industry, YEAR(`date`), SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY industry, YEAR(`date`)
ORDER BY 3 DESC;

WITH Industry_Year (industry, years, total_laid_off) AS
(
SELECT industry, YEAR(`date`), SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY industry, YEAR(`date`)
), Industry_Year_Rank AS
(SELECT *, 
DENSE_RANK() OVER(PARTITION BY years ORDER BY total_laid_off DESC) AS Ranking
FROM Industry_Year
WHERE years IS NOT NULL
)
SELECT *
FROM Industry_Year_Rank
WHERE Ranking <= 5;

-- Key Findings: The Food industry suffered from consecutive layoffs for at least three years from 2020 to 2023
-- Key Findings: The Retail industry started suffering from consecutive layoffs in 2022 and this trend is still ongoing
-- Key Findings: The Transportation industry has suffered from layoffs once every two years
-- Key Findings: The Consumer industry suffered from consecutive layoffs from 2021 to 2023 but then suddenly declined, started again in 2025, and spiked in 2026
-- Key Findings: The Other industry has been suffering from consecutive losses since 2023, but they've been rapidly declining overall since then


# Rank which countries in which the companies laid off the most employees

SELECT country, YEAR(`date`), SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY country, YEAR(`date`)
ORDER BY 3 DESC;

WITH Country_Year (country, years, total_laid_off) AS
(
SELECT country, YEAR(`date`), SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY country, YEAR(`date`)
), Country_Year_Rank AS
(SELECT *, 
DENSE_RANK() OVER(PARTITION BY years ORDER BY total_laid_off DESC) AS Ranking
FROM Country_Year
WHERE years IS NOT NULL
)
SELECT *
FROM Country_Year_Rank
WHERE Ranking <= 5;

-- Key Findings: The United States, Canada, the UK, Germany, Sweden, Australia, Israel, and India have ranked consecutively almost every year having some of the highest layoffs
-- Key Findings: The United States and India have experienced the highest number of layoffs
-- Key Findings: Canada ranked consecutively every year in the Top 5 until 2026, possibly due to geopolitical shifts and a change in domestic and foreign policies
-- Key Findings: Germany ranked consecutively in the Top 5 from 2021 to 2024


# Rank which locations in which the companies laid off the most employees

SELECT location, YEAR(`date`), SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY location, YEAR(`date`)
ORDER BY 3 DESC;

WITH Location_Year (location, years, total_laid_off) AS
(
SELECT location, YEAR(`date`), SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY location, YEAR(`date`)
), Location_Year_Rank AS
(SELECT *, 
DENSE_RANK() OVER(PARTITION BY years ORDER BY total_laid_off DESC) AS Ranking
FROM Location_Year
WHERE years IS NOT NULL
)
SELECT *
FROM Location_Year_Rank
WHERE Ranking <= 5;

-- Key Findings: The SF Bay Area, Seattle, New York City, and Bengaluru have been consecutively ranked almost every year
-- Key Findings: Seattle started ranking consecutively in 2021


# Rank which companies laid off the most employees based on the company stage

SELECT stage, YEAR(`date`), SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY stage, YEAR(`date`)
ORDER BY 3 DESC;

WITH Stage_Year (stage, years, total_laid_off) AS
(
SELECT stage, YEAR(`date`), SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY stage, YEAR(`date`)
), Stage_Year_Rank AS
(SELECT *, 
DENSE_RANK() OVER(PARTITION BY years ORDER BY total_laid_off DESC) AS Ranking
FROM Stage_Year
WHERE years IS NOT NULL
)
SELECT *
FROM Stage_Year_Rank
WHERE Ranking <= 5;

-- Key Findings: Post-IPO, Unknown, and Acquired companies have been ranked consecutively almost every year having the highest numbers of layoffs
-- Key Findings: Post-IPO layoffs spiked to an all-time high in 2023 and sharply declined afterwards


### Overall Insights ###

-- Q: When did company layoffs peak?
-- Q: Which industries were the most affected?
-- Q: Which countries or regions had the greatest impact?
-- Q: How did the layoffs impact compare with funds raised?
-- Q: Do higher-funded companies report more layoffs in absolute numbers or do they lay off a larger share of their workforce?
-- Q: How severe were layoffs relative to company size?
-- Q: Do funding and layoffs appear related?
-- Q: Does company stage matter?
-- Q: Are a few companies driving the totals?

-- Company layoffs peaked in 2023 at over 430,000 employees across all industries and started to rapidly decline afterwards

-- The Retail, Consumer, Other, Transportation, Hardware, Finance, Food, Healthcare, Infrastructure and Sales industries were the most affected 

-- The United States, India, Germany, UK, Sweden, Canada, Israel, Brazil, Australia, China, Singapore, and Indonesia had the greatest impact on layoffs

-- The layoffs impact varied with the funds raised depending on the stage of the company, the amount of funds raised, and other contributing factors

-- Higher-funded companies tend to lay off a larger share of their workforce because they raise large amounts of money to use it as a financial or resource buffer, a means for company size or growth, or due to overall conditions and company pressures

-- After comparing funds raised with total_laid_off and lay off percentages, there appears to be a pattern where companies that raised over $1 billion in funding tend to lay off a higher overall total but a lower overall percentage of their workforce 
-- There is another pattern where companies that raised between $100 million and $1 billion varied in overall total layoffs and layoff percentages
-- The last pattern that was discovered is that companies that raised less than $100 million in funding may tend to be more unstable and unpredictable
-- Companies that raised less than $100 million in funding may tend to have higher layoff percentages due to having a lower amount of capital to sustain financial and economic downturns, changes in overall conditons, investment slowdowns, having high cash needs, and high cash burn rates

-- The severity of layoffs compared to company size were very peculiar. Seed companies and Series A, B, C, and D companies suffered the most in terms of total layoffs and the highest percentage of layoffs

-- There seems to be a small correlation between funding and layoffs in terms of company stage and funds raised that may determine the size and the severity of company layoffs
-- This correlation may be affected by a series of factors including company size, financial stability, external and internal pressures

-- Company stage does seem to matter when it comes to layoffs. Smaller startup companies like Seed, Unknown, and Series A, B, C, and D companies may have a higher layoff percentage rate but lower total layoffs.
-- Series E, F, G, H, I, and J companies and Post-IPO companies tend to have higher total layoffs and lower layoff percentages due to company size, financial and economic pressures, external and internal pressures, operational viability, and maintaining profitability 

-- There are a few companies in the Retail, Consumer, Hardware, Transportation, and Other industries that are driving the total number of layoffs.
-- The companies that are driving the total layoffs include Amazon, Google, Intel, Meta, Microsoft, and Tesla 