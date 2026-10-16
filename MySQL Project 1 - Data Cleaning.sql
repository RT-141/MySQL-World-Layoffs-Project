### Data Cleaning - World Layoffs ###


-- Create a new database, import the dataset, create a new table


SELECT *
FROM layoffs;


-- Data Cleaning Steps:

-- 1. Remove any duplicates in the dataset
-- 2. Standardize the data by correcting spelling and grammar issues
-- 3. Fill in or remove any null values or blank values
-- 4. Remove any columns and rows that aren't necessary


ALTER TABLE layoffs
RENAME COLUMN funds_raised TO funds_raised_millions;


SELECT *
FROM layoffs;


-- Create a new staging area table to transfer all of the raw data to it and start cleaning the data!
-- We NEED to have the raw data available! Don't change the raw data!

CREATE TABLE layoffs_staging
LIKE layoffs;

SELECT *
FROM layoffs_staging;

INSERT layoffs_staging
SELECT *
FROM layoffs;

ALTER TABLE layoffs_staging
RENAME COLUMN funds_raised TO funds_raised_millions;


-- 1. Find and Remove any Duplicates

SELECT *
FROM layoffs_staging;

-- There are no unique identifiers in the data table
-- Select all of the data and create and assign a row number to each row of data in the layoffs_staging table to find and delete any duplicates!
-- This query selects all of the data and assigns a row number to each row of data in the layoffs_staging table, partitions everything by the given columns

SELECT *,
ROW_NUMBER() OVER(PARTITION BY company, industry, total_laid_off, percentage_laid_off, `date`) AS row_num
FROM layoffs_staging;


-- Create a CTE to find and delete any duplicates in the columns 
-- If a row number has a number greater than 1, there are duplicates in the data set!

WITH duplicate_CTE AS
(
SELECT *,
ROW_NUMBER() OVER(PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, `date`, stage, 
country, funds_raised_millions) AS row_num
FROM layoffs_staging
)
SELECT *
FROM duplicate_CTE
WHERE row_num > 1;

SELECT *
FROM layoffs_staging
WHERE company = 'Casper';


WITH duplicate_CTE AS
(
SELECT *,
ROW_NUMBER() OVER(PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, `date`, stage, 
country, funds_raised_millions) AS row_num
FROM layoffs_staging
)
DELETE
FROM duplicate_CTE
WHERE row_num > 1;

-- You can't update a CTE!
-- Create a second staging table to delete the duplicate values where the row number is greater than 1
-- Add the row number to the second staging table

CREATE TABLE `layoffs_staging2` (
`company` text,
`location`text,
`industry`text,
`total_laid_off` INT,
`percentage_laid_off` text,
`date` text,
`stage`text,
`country` text,
`funds_raised_millions` int,
row_num INT
);

INSERT INTO `layoffs_staging2`
(`company`, 
`location`,
`industry`,
`total_laid_off`,
`percentage_laid_off`,
`date`,
`stage`,
`country`,
`funds_raised_millions`,
`row_num`)

SELECT *,
ROW_NUMBER() OVER (PARTITION BY company, location, industry, total_laid_off,percentage_laid_off,`date`, stage, 
country, funds_raised_millions
) AS row_num
FROM world_layoffs.layoffs_staging;

SELECT *
FROM layoffs_staging2;


SET SQL_SAFE_UPDATES = 0;


ALTER TABLE layoffs_staging2
DROP COLUMN `source`;


-- Find and delete any duplicates in the dataset!

SELECT *
FROM layoffs_staging2
WHERE row_num > 1;

DELETE
FROM layoffs_staging2
WHERE row_num > 1;

SELECT *
FROM layoffs_staging2;



-- 2. Standardizing the Data


-- Trim any whitespace in the data table

SELECT company, TRIM(company)
FROM layoffs_staging2;


-- Update the table!

UPDATE layoffs_staging2
SET company = TRIM(company);


-- Standardize the data by industry
-- Group all of the similar industries together to avoid having unique rows in the EDA project 

SELECT industry
FROM layoffs_staging2;

SELECT DISTINCT industry
FROM layoffs_staging2;

SELECT DISTINCT industry
FROM layoffs_staging2
ORDER BY 1;

SELECT *
FROM layoffs_staging2
WHERE industry LIKE 'Crypto%';

# Update the table!

UPDATE layoffs_staging2
SET industry = 'Crypto'
WHERE industry LIKE 'Crypto%';


-- Get rid of any whitespace and grammar errors 

SELECT country
FROM layoffs_staging2;

SELECT DISTINCT country, TRIM(TRAILING '.' FROM country)
FROM layoffs_staging2
WHERE country like 'United States%'
ORDER BY 1;

# Update the table!

UPDATE layoffs_staging2
SET country = TRIM(TRAILING '.' FROM country)
WHERE country LIKE 'United States%';

SELECT DISTINCT country 
FROM layoffs_staging2;


-- Change the date column to a 'date' data type in order to do time series EDAs or visualizations

-- A time series in SQL is a sequence of data points that are indexed or listed in chronological order, which are used for metrics 
-- Time series data refers to all of the data or data points that collected or recorded at a specific time interval

SELECT `date`
FROM layoffs_staging2;

SELECT `date`,
str_to_date(`date`, '%m/%d/%Y')
FROM layoffs_staging2;

# Update the table!

UPDATE layoffs_staging2
SET `date` = str_to_date(`date`, '%m/%d/%Y');

ALTER TABLE layoffs_staging2
MODIFY COLUMN `date` DATE;

SELECT *
FROM layoffs_staging2;



-- 3. Fill or Remove any Null Values or blank values

SELECT *
FROM layoffs_staging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;

UPDATE layoffs_staging2
SET industry = NULL
WHERE industry = '';

SELECT DISTINCT industry
FROM layoffs_staging2
WHERE industry IS NULL
OR industry = '';

SELECT *
FROM layoffs_staging2
WHERE company = 'Airbnb';

SELECT *
FROM layoffs_staging2 t1
JOIN layoffs_staging2 t2 
	ON t1.company = t2.company
    AND t1.location = t2.location
WHERE (t1.industry IS NULL OR t1.industry = '')
AND t2.industry IS NOT NULL;

UPDATE layoffs_staging2 t1
JOIN layoffs_staging2 t2
	ON t1.company = t2.company
SET t1.industry = t2.industry
WHERE (t1.industry IS NULL OR t1.industry = '')
AND t2.industry IS NOT NULL;

UPDATE layoffs_staging2 t1
JOIN layoffs_staging2 t2
	ON t1.company = t2.company
SET t1.industry = t2. industry    
WHERE t1.industry IS NULL
AND t2.industry IS NOT NULL;  

SELECT *
FROM layoffs_staging2;


-- 4. Remove any Columns and Rows

SELECT *
FROM layoffs_staging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;

DELETE 
FROM layoffs_staging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;

SELECT *
FROM layoffs_staging2;

ALTER TABLE layoffs_staging2
DROP COLUMN row_num;