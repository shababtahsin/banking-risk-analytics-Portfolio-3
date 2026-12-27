-- ============================================================
-- BANKING RISK ANALYTICS - FULL SQL SCRIPT PORT 3
-- Author:   Shah Tahsin
-- Database: Microsoft SQL Server (T-SQL)
-- Data:     Banking.csv (3,000 records)
-- ============================================================
-- SECTION 0  - Database Setup and Data Import
-- SECTION 1  - Data Quality and Profiling
-- SECTION 2  - Data Cleaning and Transformation
-- SECTION 3  - Customer Segmentation
-- SECTION 4  - Loan Portfolio Analysis
-- SECTION 5  - Deposit Portfolio Analysis
-- SECTION 6  - Financial Exposure Analysis
-- SECTION 7  - Customer Growth Analysis
-- SECTION 8  - Estimated Fee Analysis
-- SECTION 9  - Views
-- SECTION 10 - Stored Procedures
-- SECTION 11 - Conclusions
-- ============================================================
-- ASSUMPTIONS
-- 1. Fee rates (High 5%, Mid 3%, Low 1%) are my assumptions, not real bank fees.
-- 2. Engagement days are counted up to 31 December 2021, the last joining date in the data.
-- 3. The exposure flags are descriptive. They do not predict loan default.
-- ============================================================


-- ============================================================
-- SECTION 0 - DATABASE SETUP AND DATA IMPORT
-- ============================================================

-- 0.1 Create the database
IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = 'banking_case')
    CREATE DATABASE banking_case;
GO
USE banking_case;
GO

-- 0.2 Drop the old tables so the script can be run again
IF OBJECT_ID('dbo.banking_raw', 'U') IS NOT NULL DROP TABLE dbo.banking_raw;
IF OBJECT_ID('dbo.banking', 'U') IS NOT NULL DROP TABLE dbo.banking;
GO

-- 0.3 Create the raw table
-- Every column is text here.
-- Why: the dates are dd-mm-yyyy, so I load them as text first and convert them after.
CREATE TABLE dbo.banking_raw (
    client_id                VARCHAR(100),
    name                     VARCHAR(100),
    age                      VARCHAR(100),
    location_id              VARCHAR(100),
    joined_bank              VARCHAR(100),
    banking_contact          VARCHAR(100),
    nationality              VARCHAR(100),
    occupation               VARCHAR(100),
    fee_structure            VARCHAR(100),
    loyalty_classification   VARCHAR(100),
    estimated_income         VARCHAR(100),
    superannuation_savings   VARCHAR(100),
    amount_of_credit_cards   VARCHAR(100),
    credit_card_balance      VARCHAR(100),
    bank_loans               VARCHAR(100),
    bank_deposits            VARCHAR(100),
    checking_accounts        VARCHAR(100),
    saving_accounts          VARCHAR(100),
    foreign_currency_account VARCHAR(100),
    business_lending         VARCHAR(100),
    properties_owned         VARCHAR(100),
    risk_weighting           VARCHAR(100),
    br_id                    VARCHAR(100),
    gender_id                VARCHAR(100),
    ia_id                    VARCHAR(100)
);
GO

-- 0.4 Load the CSV file
-- Change the file path if Banking.csv is saved somewhere else.
-- If you get "Access is denied", copy Banking.csv to C:\SQLData and use that path.
-- If 0.6 fails on ia_id, change ROWTERMINATOR to '0x0d0a' (Windows line endings).
BULK INSERT dbo.banking_raw
FROM 'D:\Institute of Data.Data Analyst\Data analytics\01.FINAL PROJECTS\portfolio_3_github\01.github_new_P3\Banking.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0a',
    CODEPAGE = '65001'
);
GO

-- 0.5 Create the main table with the correct data types
-- Why record_id: 59 client IDs repeat, so client_id cannot be the primary key.
CREATE TABLE dbo.banking (
    record_id                INT NOT NULL IDENTITY(1,1),
    client_id                VARCHAR(20) NOT NULL,
    name                     VARCHAR(100),
    age                      INT,
    location_id              INT,
    joined_bank              DATE,
    banking_contact          VARCHAR(100),
    nationality              VARCHAR(50),
    occupation               VARCHAR(100),
    fee_structure            VARCHAR(10),
    loyalty_classification   VARCHAR(20),
    estimated_income         DECIMAL(15,2),
    superannuation_savings   DECIMAL(15,2),
    amount_of_credit_cards   INT,
    credit_card_balance      DECIMAL(15,2),
    bank_loans               DECIMAL(15,2),
    bank_deposits            DECIMAL(15,2),
    checking_accounts        DECIMAL(15,2),
    saving_accounts          DECIMAL(15,2),
    foreign_currency_account DECIMAL(15,2),
    business_lending         DECIMAL(15,2),
    properties_owned         INT,
    risk_weighting           INT,
    br_id                    INT,
    gender_id                INT,
    ia_id                    INT,
    PRIMARY KEY (record_id)
);
GO

-- 0.6 Move the data from the raw table to the main table
-- SQL Server converts the numbers by itself. The date needs style 105 (dd-mm-yyyy).
INSERT INTO dbo.banking (
    client_id, name, age, location_id, joined_bank, banking_contact,
    nationality, occupation, fee_structure, loyalty_classification,
    estimated_income, superannuation_savings, amount_of_credit_cards,
    credit_card_balance, bank_loans, bank_deposits, checking_accounts,
    saving_accounts, foreign_currency_account, business_lending,
    properties_owned, risk_weighting, br_id, gender_id, ia_id
)
SELECT
    client_id, name, age, location_id, CONVERT(DATE, joined_bank, 105), banking_contact,
    nationality, occupation, fee_structure, loyalty_classification,
    estimated_income, superannuation_savings, amount_of_credit_cards,
    credit_card_balance, bank_loans, bank_deposits, checking_accounts,
    saving_accounts, foreign_currency_account, business_lending,
    properties_owned, risk_weighting, br_id, gender_id, ia_id
FROM dbo.banking_raw;
GO

-- 0.7 Check the import
-- Result: 3,000 rows
SELECT COUNT(*) AS total_records
FROM dbo.banking;

SELECT TOP 5 *
FROM dbo.banking
ORDER BY record_id;


-- ============================================================
-- SECTION 1 - DATA QUALITY AND PROFILING
-- ============================================================
-- I only look at the data here. Nothing is changed until Section 2.

-- 1.1 Compare total records with distinct client IDs
-- Result: 3,000 records but only 2,940 distinct client IDs
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT client_id) AS distinct_client_ids
FROM dbo.banking;

-- 1.2 Find the client IDs that repeat
-- Result: 59 client IDs repeat
SELECT client_id, COUNT(*) AS occurrences
FROM dbo.banking
GROUP BY client_id
HAVING COUNT(*) > 1
ORDER BY occurrences DESC, client_id;

-- 1.3 Look at the repeated records
-- Result: 119 records. The names are different under the same ID.
SELECT record_id, client_id, name, age, joined_bank, bank_loans
FROM dbo.banking
WHERE client_id IN (
    SELECT client_id
    FROM dbo.banking
    GROUP BY client_id
    HAVING COUNT(*) > 1
)
ORDER BY client_id, record_id;

-- 1.4 Look for nulls and blanks in the text columns
-- Result: 0 rows
SELECT *
FROM dbo.banking
WHERE name IS NULL OR name = ''
   OR nationality IS NULL OR nationality = ''
   OR occupation IS NULL OR occupation = ''
   OR fee_structure IS NULL OR fee_structure = ''
   OR loyalty_classification IS NULL OR loyalty_classification = '';

-- 1.5 Look for nulls in the number and date columns
-- Result: 0 rows
SELECT *
FROM dbo.banking
WHERE age IS NULL
   OR joined_bank IS NULL
   OR estimated_income IS NULL
   OR credit_card_balance IS NULL
   OR bank_loans IS NULL
   OR business_lending IS NULL
   OR bank_deposits IS NULL
   OR checking_accounts IS NULL
   OR saving_accounts IS NULL
   OR foreign_currency_account IS NULL
   OR br_id IS NULL
   OR gender_id IS NULL;

-- 1.6 Check the categories for spelling variations
-- Result: all values are valid
SELECT nationality, COUNT(*) AS total_records
FROM dbo.banking
GROUP BY nationality
ORDER BY total_records DESC;

SELECT fee_structure, COUNT(*) AS total_records
FROM dbo.banking
GROUP BY fee_structure
ORDER BY total_records DESC;

SELECT loyalty_classification, COUNT(*) AS total_records
FROM dbo.banking
GROUP BY loyalty_classification
ORDER BY total_records DESC;

SELECT br_id, gender_id, COUNT(*) AS total_records
FROM dbo.banking
GROUP BY br_id, gender_id
ORDER BY br_id, gender_id;

-- 1.7 Check the smallest and largest values
-- Result: ages run from 17 to 85, joining dates from 1995-01-03 to 2021-12-31
SELECT
    MIN(age) AS min_age,
    MAX(age) AS max_age,
    MIN(estimated_income) AS min_income,
    MAX(estimated_income) AS max_income,
    MIN(bank_loans) AS min_bank_loan,
    MAX(bank_loans) AS max_bank_loan,
    MIN(bank_deposits) AS min_bank_deposit,
    MAX(bank_deposits) AS max_bank_deposit,
    MIN(joined_bank) AS first_joining_date,
    MAX(joined_bank) AS last_joining_date
FROM dbo.banking;

-- 1.8 Count the records where the client is under 18
-- Result: 39 records, all aged 17
-- Why I kept them: I cannot prove the age is wrong, so I report it and do not delete it.
SELECT COUNT(*) AS under_18_records, SUM(bank_loans) AS under_18_bank_loans
FROM dbo.banking
WHERE age < 18;


-- ============================================================
-- SECTION 2 - DATA CLEANING AND TRANSFORMATION
-- ============================================================

-- ------------------------------------------------------------
-- PART A - CLEANING
-- ------------------------------------------------------------

-- 2.1 Drop the old tables so this section can be run again
IF OBJECT_ID('dbo.banking_staging', 'U') IS NOT NULL DROP TABLE dbo.banking_staging;
IF OBJECT_ID('dbo.banking_clean', 'U') IS NOT NULL DROP TABLE dbo.banking_clean;
GO

-- 2.2 Create a staging table
-- Why: I clean the copy, so the original data stays safe if something goes wrong.
SELECT *
INTO dbo.banking_staging
FROM dbo.banking;
GO

-- 2.3 Check for real duplicates (same person entered twice)
-- Result: 0 rows, so nothing is deleted
-- Why I kept the repeated IDs: same ID but different people means a bad ID, not a duplicate record.
WITH duplicate_cte AS
(
    SELECT record_id, client_id, name, age, joined_bank, bank_loans, bank_deposits,
        ROW_NUMBER() OVER (
            PARTITION BY client_id, name, age, joined_bank, bank_loans, bank_deposits
            ORDER BY record_id
        ) AS row_num
    FROM dbo.banking_staging
)
SELECT *
FROM duplicate_cte
WHERE row_num > 1;

-- 2.4 Remove extra spaces from the text columns
-- This file has none, but it protects the script if a new file is loaded.
UPDATE dbo.banking_staging
SET client_id = TRIM(client_id),
    name = TRIM(name),
    banking_contact = TRIM(banking_contact),
    nationality = TRIM(nationality),
    occupation = TRIM(occupation),
    fee_structure = TRIM(fee_structure),
    loyalty_classification = TRIM(loyalty_classification);
GO

-- 2.5 Turn blanks into nulls
-- Why: a blank looks like a real value, but a null clearly means the value is missing.
UPDATE dbo.banking_staging
SET name = NULLIF(name, ''),
    banking_contact = NULLIF(banking_contact, ''),
    nationality = NULLIF(nationality, ''),
    occupation = NULLIF(occupation, ''),
    fee_structure = NULLIF(fee_structure, ''),
    loyalty_classification = NULLIF(loyalty_classification, '');
GO

-- ------------------------------------------------------------
-- PART B - LOAD THE CLEANED DATA INTO A NEW TABLE
-- ------------------------------------------------------------

-- 2.6 Create the new table from the cleaned staging table
-- Why: the original, the staging copy and the final clean data each have their own table.
SELECT *
INTO dbo.banking_clean
FROM dbo.banking_staging;
GO

-- 2.7 Check that every record moved across
-- Result: 3,000 records in all three tables, and the money totals match
SELECT 'Original' AS label, COUNT(*) AS total_records,
    SUM(bank_loans) AS total_bank_loans, SUM(bank_deposits) AS total_bank_deposits
FROM dbo.banking
UNION ALL
SELECT 'Staging' AS label, COUNT(*) AS total_records,
    SUM(bank_loans) AS total_bank_loans, SUM(bank_deposits) AS total_bank_deposits
FROM dbo.banking_staging
UNION ALL
SELECT 'Clean' AS label, COUNT(*) AS total_records,
    SUM(bank_loans) AS total_bank_loans, SUM(bank_deposits) AS total_bank_deposits
FROM dbo.banking_clean;

-- ------------------------------------------------------------
-- PART C - TRANSFORMATION (ADD NEW COLUMNS TO THE CLEAN TABLE)
-- ------------------------------------------------------------
-- Why: I add each new column once here, so I do not repeat the same CASE in every query.

-- 2.8 Add the empty columns
ALTER TABLE dbo.banking_clean ADD
    banking_relationship VARCHAR(20),
    gender               VARCHAR(10),
    income_band          VARCHAR(10),
    age_band             VARCHAR(10),
    joining_year         INT,
    engagement_days      INT,
    engagement_timeframe VARCHAR(20),
    fee_rate             DECIMAL(4,2),
    total_loan           DECIMAL(15,2),
    total_deposit        DECIMAL(15,2),
    estimated_fee        DECIMAL(18,4),
    above_avg_loan       INT,
    loan_over_deposit    INT,
    low_income_high_loan INT;
GO

-- 2.9 Turn the ID numbers into names
UPDATE dbo.banking_clean
SET banking_relationship = CASE
        WHEN br_id = 1 THEN 'Premium'
        WHEN br_id = 2 THEN 'Business'
        WHEN br_id = 3 THEN 'Personal'
        WHEN br_id = 4 THEN 'SME'
    END,
    gender = CASE
        WHEN gender_id = 1 THEN 'Male'
        WHEN gender_id = 2 THEN 'Female'
    END;
GO

-- 2.10 Income band and age band
UPDATE dbo.banking_clean
SET income_band = CASE
        WHEN estimated_income < 100000 THEN 'Low'
        WHEN estimated_income < 300000 THEN 'Mid'
        ELSE 'High'
    END,
    age_band = CASE
        WHEN age <= 30 THEN '17-30'
        WHEN age <= 45 THEN '31-45'
        WHEN age <= 60 THEN '46-60'
        ELSE '61+'
    END;
GO

-- 2.11 Joining year and engagement days
-- Why a fixed date: with today's date the answer would change every day.
UPDATE dbo.banking_clean
SET joining_year = YEAR(joined_bank),
    engagement_days = DATEDIFF(day, joined_bank, '2021-12-31');
GO

UPDATE dbo.banking_clean
SET engagement_timeframe = CASE
        WHEN engagement_days < 365 THEN 'Less than 1 Year'
        WHEN engagement_days < 1825 THEN '1-5 Years'
        WHEN engagement_days < 3650 THEN '5-10 Years'
        ELSE '10+ Years'
    END;
GO

-- 2.12 Total loan, total deposit and fee rate
UPDATE dbo.banking_clean
SET total_loan = bank_loans + business_lending + credit_card_balance,
    total_deposit = bank_deposits + saving_accounts + checking_accounts + foreign_currency_account,
    fee_rate = CASE
        WHEN fee_structure = 'High' THEN 0.05
        WHEN fee_structure = 'Mid' THEN 0.03
        ELSE 0.01
    END;
GO

-- 2.13 Estimated fee
UPDATE dbo.banking_clean
SET estimated_fee = total_loan * fee_rate;
GO

-- 2.14 Exposure flags (1 = yes, 0 = no)
-- Why 1 and 0: I can count the flagged records later with a simple SUM.
UPDATE dbo.banking_clean
SET above_avg_loan = CASE
        WHEN bank_loans > (SELECT AVG(bank_loans) FROM dbo.banking_clean) THEN 1
        ELSE 0
    END,
    loan_over_deposit = CASE
        WHEN bank_loans > bank_deposits THEN 1
        ELSE 0
    END;
GO

UPDATE dbo.banking_clean
SET low_income_high_loan = CASE
        WHEN income_band = 'Low' AND above_avg_loan = 1 THEN 1
        ELSE 0
    END;
GO

-- ------------------------------------------------------------
-- PART D - FINAL CHECK
-- ------------------------------------------------------------

-- 2.15 Check that no new column has a null
-- Result: 0 rows
SELECT *
FROM dbo.banking_clean
WHERE banking_relationship IS NULL
   OR gender IS NULL
   OR income_band IS NULL
   OR age_band IS NULL
   OR engagement_timeframe IS NULL
   OR total_loan IS NULL
   OR total_deposit IS NULL
   OR estimated_fee IS NULL;

-- 2.16 Look at the finished table
SELECT TOP 10 record_id, banking_relationship, gender, income_band, age_band,
    engagement_days, engagement_timeframe, total_loan, total_deposit, fee_rate, estimated_fee
FROM dbo.banking_clean
ORDER BY record_id;


-- ============================================================
-- SECTION 3 - CUSTOMER SEGMENTATION
-- ============================================================

-- 3.1 Portfolio overview
-- Result: $4.38B in loans, $3.77B in deposits, 4,156 average engagement days
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT client_id) AS distinct_client_ids,
    SUM(total_loan) AS total_loan,
    SUM(total_deposit) AS total_deposit,
    CAST(AVG(estimated_income) AS DECIMAL(15,2)) AS avg_income,
    CAST(AVG(engagement_days * 1.0) AS DECIMAL(10,0)) AS avg_engagement_days
FROM dbo.banking_clean;

-- 3.2 Records by banking relationship
-- Result: Personal is the largest group with 1,352 records (45.07%)
SELECT
    banking_relationship,
    COUNT(*) AS total_records,
    CAST(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM dbo.banking_clean) AS DECIMAL(5,2)) AS pct_of_total,
    CAST(AVG(estimated_income) AS DECIMAL(15,2)) AS avg_income,
    CAST(AVG(bank_loans) AS DECIMAL(15,2)) AS avg_bank_loan,
    CAST(AVG(bank_deposits) AS DECIMAL(15,2)) AS avg_bank_deposit
FROM dbo.banking_clean
GROUP BY banking_relationship
ORDER BY total_records DESC;

-- 3.3 Records by loyalty classification
-- Result: Jade is the largest group with 1,331 records (44.37%)
SELECT
    loyalty_classification,
    COUNT(*) AS total_records,
    CAST(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM dbo.banking_clean) AS DECIMAL(5,2)) AS pct_of_total,
    CAST(AVG(estimated_income) AS DECIMAL(15,2)) AS avg_income
FROM dbo.banking_clean
GROUP BY loyalty_classification
ORDER BY total_records DESC;

-- 3.4 Records by nationality
SELECT
    nationality,
    COUNT(*) AS total_records,
    CAST(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM dbo.banking_clean) AS DECIMAL(5,2)) AS pct_of_total,
    CAST(AVG(estimated_income) AS DECIMAL(15,2)) AS avg_income
FROM dbo.banking_clean
GROUP BY nationality
ORDER BY total_records DESC;

-- 3.5 Records by gender
SELECT
    gender,
    COUNT(*) AS total_records,
    CAST(AVG(estimated_income) AS DECIMAL(15,2)) AS avg_income,
    SUM(total_loan) AS total_loan,
    SUM(total_deposit) AS total_deposit
FROM dbo.banking_clean
GROUP BY gender
ORDER BY total_records DESC;

-- 3.6 Records by income band
-- Result: Low 1,027, Mid 1,517, High 456
-- Ordering by the lowest income keeps the bands as Low, Mid, High.
SELECT
    income_band,
    COUNT(*) AS total_records,
    CAST(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM dbo.banking_clean) AS DECIMAL(5,2)) AS pct_of_total,
    CAST(AVG(estimated_income) AS DECIMAL(15,2)) AS avg_income
FROM dbo.banking_clean
GROUP BY income_band
ORDER BY MIN(estimated_income);

-- 3.7 Records by age band
SELECT
    age_band,
    COUNT(*) AS total_records,
    CAST(AVG(estimated_income) AS DECIMAL(15,2)) AS avg_income,
    CAST(AVG(superannuation_savings) AS DECIMAL(15,2)) AS avg_superannuation
FROM dbo.banking_clean
GROUP BY age_band
ORDER BY age_band;

-- 3.8 Records by engagement timeframe
SELECT
    engagement_timeframe,
    COUNT(*) AS total_records,
    CAST(AVG(engagement_days * 1.0) AS DECIMAL(10,0)) AS avg_engagement_days
FROM dbo.banking_clean
GROUP BY engagement_timeframe
ORDER BY MIN(engagement_days);

-- 3.9 Top 10 occupations by number of records
SELECT TOP 10
    occupation,
    COUNT(*) AS total_records,
    CAST(AVG(estimated_income) AS DECIMAL(15,2)) AS avg_income
FROM dbo.banking_clean
GROUP BY occupation
ORDER BY total_records DESC, occupation;


-- ============================================================
-- SECTION 4 - LOAN PORTFOLIO ANALYSIS
-- ============================================================

-- 4.1 What makes up the total lending
-- Result: Business Lending 59.31%, Bank Loans 40.47%, Credit Cards 0.22%
SELECT 'Business Lending' AS loan_type, SUM(business_lending) AS balance,
    CAST(SUM(business_lending) * 100.0 / SUM(total_loan) AS DECIMAL(5,2)) AS pct_of_total
FROM dbo.banking_clean
UNION ALL
SELECT 'Bank Loans' AS loan_type, SUM(bank_loans) AS balance,
    CAST(SUM(bank_loans) * 100.0 / SUM(total_loan) AS DECIMAL(5,2)) AS pct_of_total
FROM dbo.banking_clean
UNION ALL
SELECT 'Credit Cards' AS loan_type, SUM(credit_card_balance) AS balance,
    CAST(SUM(credit_card_balance) * 100.0 / SUM(total_loan) AS DECIMAL(5,2)) AS pct_of_total
FROM dbo.banking_clean
ORDER BY balance DESC;

-- 4.2 Lending by banking relationship
SELECT
    banking_relationship,
    COUNT(*) AS total_records,
    SUM(bank_loans) AS total_bank_loans,
    SUM(business_lending) AS total_business_lending,
    SUM(credit_card_balance) AS total_credit_cards,
    SUM(total_loan) AS total_loan,
    CAST(AVG(total_loan) AS DECIMAL(15,2)) AS avg_total_loan
FROM dbo.banking_clean
GROUP BY banking_relationship
ORDER BY total_loan DESC;

-- 4.3 Bank loans by nationality
SELECT
    nationality,
    COUNT(*) AS total_records,
    SUM(bank_loans) AS total_bank_loans,
    CAST(AVG(bank_loans) AS DECIMAL(15,2)) AS avg_bank_loan,
    CAST(SUM(bank_loans) * 100.0 / (SELECT SUM(bank_loans) FROM dbo.banking_clean) AS DECIMAL(5,2)) AS pct_of_bank_loans
FROM dbo.banking_clean
GROUP BY nationality
ORDER BY total_bank_loans DESC;

-- 4.4 Lending by income band
SELECT
    income_band,
    COUNT(*) AS total_records,
    SUM(bank_loans) AS total_bank_loans,
    CAST(AVG(bank_loans) AS DECIMAL(15,2)) AS avg_bank_loan,
    SUM(business_lending) AS total_business_lending
FROM dbo.banking_clean
GROUP BY income_band
ORDER BY MIN(estimated_income);

-- 4.5 Lending by fee structure
SELECT
    fee_structure,
    COUNT(*) AS total_records,
    SUM(bank_loans) AS total_bank_loans,
    CAST(AVG(bank_loans) AS DECIMAL(15,2)) AS avg_bank_loan,
    SUM(total_loan) AS total_loan
FROM dbo.banking_clean
GROUP BY fee_structure
ORDER BY total_loan DESC;

-- 4.6 Top 10 occupations by bank loans
SELECT TOP 10
    occupation,
    COUNT(*) AS total_records,
    SUM(bank_loans) AS total_bank_loans,
    CAST(AVG(bank_loans) AS DECIMAL(15,2)) AS avg_bank_loan
FROM dbo.banking_clean
GROUP BY occupation
ORDER BY total_bank_loans DESC;

-- 4.7 The 3 largest total loans in each banking relationship
WITH loan_rank_cte AS
(
    SELECT record_id, name, banking_relationship, total_loan,
        DENSE_RANK() OVER (PARTITION BY banking_relationship ORDER BY total_loan DESC) AS ranking
    FROM dbo.banking_clean
)
SELECT *
FROM loan_rank_cte
WHERE ranking <= 3
ORDER BY banking_relationship, ranking;


-- ============================================================
-- SECTION 5 - DEPOSIT PORTFOLIO ANALYSIS
-- ============================================================

-- 5.1 What makes up the total deposits
SELECT
    SUM(bank_deposits) AS total_bank_deposits,
    SUM(saving_accounts) AS total_savings,
    SUM(checking_accounts) AS total_checking,
    SUM(foreign_currency_account) AS total_foreign_currency,
    SUM(total_deposit) AS total_deposit
FROM dbo.banking_clean;

-- 5.2 Deposits by banking relationship
SELECT
    banking_relationship,
    COUNT(*) AS total_records,
    SUM(bank_deposits) AS total_bank_deposits,
    SUM(saving_accounts) AS total_savings,
    SUM(checking_accounts) AS total_checking,
    SUM(foreign_currency_account) AS total_foreign_currency,
    SUM(total_deposit) AS total_deposit
FROM dbo.banking_clean
GROUP BY banking_relationship
ORDER BY total_deposit DESC;

-- 5.3 Deposits by nationality
SELECT
    nationality,
    COUNT(*) AS total_records,
    SUM(total_deposit) AS total_deposit,
    CAST(AVG(total_deposit) AS DECIMAL(15,2)) AS avg_deposit,
    CAST(SUM(total_deposit) * 100.0 / (SELECT SUM(total_deposit) FROM dbo.banking_clean) AS DECIMAL(5,2)) AS pct_of_deposits
FROM dbo.banking_clean
GROUP BY nationality
ORDER BY total_deposit DESC;

-- 5.4 Deposits by gender
SELECT
    gender,
    COUNT(*) AS total_records,
    SUM(total_deposit) AS total_deposit,
    CAST(AVG(total_deposit) AS DECIMAL(15,2)) AS avg_deposit
FROM dbo.banking_clean
GROUP BY gender
ORDER BY total_deposit DESC;

-- 5.5 Deposits by income band
SELECT
    income_band,
    COUNT(*) AS total_records,
    SUM(total_deposit) AS total_deposit,
    CAST(AVG(total_deposit) AS DECIMAL(15,2)) AS avg_deposit
FROM dbo.banking_clean
GROUP BY income_band
ORDER BY MIN(estimated_income);

-- 5.6 Deposits by loyalty classification
-- Result: Jade holds the most deposits, $1.72B
SELECT
    loyalty_classification,
    COUNT(*) AS total_records,
    SUM(total_deposit) AS total_deposit,
    CAST(AVG(total_deposit) AS DECIMAL(15,2)) AS avg_deposit
FROM dbo.banking_clean
GROUP BY loyalty_classification
ORDER BY total_deposit DESC;

-- 5.7 Deposits by loyalty classification and banking relationship
SELECT
    loyalty_classification,
    banking_relationship,
    COUNT(*) AS total_records,
    SUM(total_deposit) AS total_deposit
FROM dbo.banking_clean
GROUP BY loyalty_classification, banking_relationship
ORDER BY loyalty_classification, total_deposit DESC;

-- 5.8 Top 10 occupations by deposits
SELECT TOP 10
    occupation,
    COUNT(*) AS total_records,
    SUM(total_deposit) AS total_deposit,
    CAST(AVG(total_deposit) AS DECIMAL(15,2)) AS avg_deposit
FROM dbo.banking_clean
GROUP BY occupation
ORDER BY total_deposit DESC;


-- ============================================================
-- SECTION 6 - FINANCIAL EXPOSURE ANALYSIS
-- ============================================================

-- 6.1 Exposure overview
-- Result: 1,205 above-average loans, 1,506 loans over deposits, 269 low income with a high loan
-- Result: loan to deposit ratio is 1.16, so the bank lends more than it holds in deposits
SELECT
    COUNT(*) AS total_records,
    SUM(above_avg_loan) AS above_avg_loan_records,
    SUM(loan_over_deposit) AS loan_over_deposit_records,
    SUM(low_income_high_loan) AS low_income_high_loan_records,
    CAST(SUM(total_loan) / NULLIF(SUM(total_deposit), 0) AS DECIMAL(6,2)) AS loan_to_deposit_ratio
FROM dbo.banking_clean;

-- 6.2 Loan to deposit ratio by banking relationship
SELECT
    banking_relationship,
    COUNT(*) AS total_records,
    SUM(total_loan) AS total_loan,
    SUM(total_deposit) AS total_deposit,
    CAST(SUM(total_loan) / NULLIF(SUM(total_deposit), 0) AS DECIMAL(6,2)) AS loan_to_deposit_ratio
FROM dbo.banking_clean
GROUP BY banking_relationship
ORDER BY loan_to_deposit_ratio DESC;

-- 6.3 Bank loan concentration by nationality and income band
SELECT
    nationality,
    income_band,
    COUNT(*) AS total_records,
    SUM(bank_loans) AS total_bank_loans,
    CAST(SUM(bank_loans) * 100.0 / (SELECT SUM(bank_loans) FROM dbo.banking_clean) AS DECIMAL(5,2)) AS pct_of_bank_loans
FROM dbo.banking_clean
GROUP BY nationality, income_band
ORDER BY pct_of_bank_loans DESC;

-- 6.4 Low income records with an above-average bank loan, by nationality
SELECT
    nationality,
    COUNT(*) AS total_records,
    CAST(AVG(estimated_income) AS DECIMAL(15,2)) AS avg_income,
    CAST(AVG(bank_loans) AS DECIMAL(15,2)) AS avg_bank_loan,
    SUM(bank_loans) AS total_bank_loans
FROM dbo.banking_clean
WHERE low_income_high_loan = 1
GROUP BY nationality
ORDER BY total_records DESC;

-- 6.5 Exposure by engagement timeframe
SELECT
    engagement_timeframe,
    COUNT(*) AS total_records,
    SUM(above_avg_loan) AS above_avg_loan_records,
    CAST(SUM(above_avg_loan) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS pct_above_avg,
    CAST(AVG(bank_loans) AS DECIMAL(15,2)) AS avg_bank_loan
FROM dbo.banking_clean
GROUP BY engagement_timeframe
ORDER BY MIN(engagement_days);

-- 6.6 Exposure by age band
SELECT
    age_band,
    COUNT(*) AS total_records,
    SUM(loan_over_deposit) AS loan_over_deposit_records,
    CAST(SUM(loan_over_deposit) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS pct_loan_over_deposit,
    CAST(AVG(bank_loans) AS DECIMAL(15,2)) AS avg_bank_loan,
    CAST(AVG(bank_deposits) AS DECIMAL(15,2)) AS avg_bank_deposit
FROM dbo.banking_clean
GROUP BY age_band
ORDER BY age_band;

-- 6.7 Credit card balance by banking relationship
SELECT
    banking_relationship,
    COUNT(*) AS total_records,
    SUM(credit_card_balance) AS total_credit_cards,
    CAST(AVG(credit_card_balance) AS DECIMAL(15,2)) AS avg_credit_card,
    CAST(SUM(credit_card_balance) * 100.0 / (SELECT SUM(credit_card_balance) FROM dbo.banking_clean) AS DECIMAL(5,2)) AS pct_of_credit_cards
FROM dbo.banking_clean
GROUP BY banking_relationship
ORDER BY total_credit_cards DESC;


-- ============================================================
-- SECTION 7 - CUSTOMER GROWTH ANALYSIS
-- ============================================================
-- Balances grouped by joining year show the clients who joined that year.
-- They are not the bank's balance in that year.
-- The data has no records for 1997 and 1998, so 1999 is compared with 1996 in 7.3 and 7.4.

-- 7.1 New records by joining year
SELECT
    joining_year,
    COUNT(*) AS new_records,
    SUM(total_loan) AS total_loan,
    SUM(total_deposit) AS total_deposit
FROM dbo.banking_clean
GROUP BY joining_year
ORDER BY joining_year;

-- 7.2 Rolling total of records
WITH yearly_cte AS
(
    SELECT joining_year, COUNT(*) AS new_records
    FROM dbo.banking_clean
    GROUP BY joining_year
)
SELECT joining_year, new_records,
    SUM(new_records) OVER (ORDER BY joining_year) AS rolling_total
FROM yearly_cte
ORDER BY joining_year;

-- 7.3 Growth in new records compared with the previous joining year
-- Result: 187 in 2019 to 248 in 2020, up 32.62%
WITH yearly_cte AS
(
    SELECT joining_year, COUNT(*) AS new_records
    FROM dbo.banking_clean
    GROUP BY joining_year
),
previous_cte AS
(
    SELECT joining_year, new_records,
        LAG(new_records) OVER (ORDER BY joining_year) AS previous_year
    FROM yearly_cte
)
SELECT joining_year, new_records, previous_year,
    CAST((new_records - previous_year) * 100.0 / previous_year AS DECIMAL(6,2)) AS growth_pct
FROM previous_cte
ORDER BY joining_year;

-- 7.4 Bank loans held by each joining year, compared with the previous joining year
WITH yearly_cte AS
(
    SELECT joining_year, SUM(bank_loans) AS total_bank_loans
    FROM dbo.banking_clean
    GROUP BY joining_year
),
previous_cte AS
(
    SELECT joining_year, total_bank_loans,
        LAG(total_bank_loans) OVER (ORDER BY joining_year) AS previous_year
    FROM yearly_cte
)
SELECT joining_year, total_bank_loans, previous_year,
    CAST((total_bank_loans - previous_year) * 100.0 / previous_year AS DECIMAL(6,2)) AS difference_pct
FROM previous_cte
ORDER BY joining_year;

-- 7.5 New records by joining year and nationality
SELECT joining_year, nationality, COUNT(*) AS new_records
FROM dbo.banking_clean
GROUP BY joining_year, nationality
ORDER BY joining_year, new_records DESC;

-- 7.6 New records by joining year and loyalty classification
SELECT joining_year, loyalty_classification, COUNT(*) AS new_records
FROM dbo.banking_clean
GROUP BY joining_year, loyalty_classification
ORDER BY joining_year, new_records DESC;


-- ============================================================
-- SECTION 8 - ESTIMATED FEE ANALYSIS
-- ============================================================
-- These are estimates from my assumed fee rates. They are not actual revenue or profit.

-- 8.1 Estimated fee overview
-- Result: total $158.19M, average $52,731 per record, 3.61% of lending
SELECT
    CAST(SUM(estimated_fee) AS DECIMAL(18,2)) AS estimated_total_fees,
    CAST(AVG(estimated_fee) AS DECIMAL(15,2)) AS avg_estimated_fee,
    CAST(SUM(estimated_fee) * 100.0 / NULLIF(SUM(total_loan), 0) AS DECIMAL(5,2)) AS fee_to_loan_pct
FROM dbo.banking_clean;

-- 8.2 Estimated fees by fee structure
SELECT
    fee_structure,
    COUNT(*) AS total_records,
    CAST(SUM(estimated_fee) AS DECIMAL(18,2)) AS estimated_fees,
    CAST(SUM(estimated_fee) * 100.0 / (SELECT SUM(estimated_fee) FROM dbo.banking_clean) AS DECIMAL(5,2)) AS pct_of_fees
FROM dbo.banking_clean
GROUP BY fee_structure
ORDER BY estimated_fees DESC;

-- 8.3 Estimated fees by banking relationship and loyalty classification
SELECT
    banking_relationship,
    loyalty_classification,
    COUNT(*) AS total_records,
    CAST(SUM(estimated_fee) AS DECIMAL(18,2)) AS estimated_fees,
    CAST(AVG(estimated_fee) AS DECIMAL(15,2)) AS avg_estimated_fee
FROM dbo.banking_clean
GROUP BY banking_relationship, loyalty_classification
ORDER BY estimated_fees DESC;

-- 8.4 Estimated fees by income band and fee structure
SELECT
    income_band,
    fee_structure,
    COUNT(*) AS total_records,
    CAST(SUM(estimated_fee) AS DECIMAL(18,2)) AS estimated_fees
FROM dbo.banking_clean
GROUP BY income_band, fee_structure
ORDER BY MIN(estimated_income);

-- 8.5 Average estimated fee by loyalty classification and income band
SELECT
    loyalty_classification,
    income_band,
    COUNT(*) AS total_records,
    CAST(AVG(estimated_fee) AS DECIMAL(15,2)) AS avg_estimated_fee
FROM dbo.banking_clean
GROUP BY loyalty_classification, income_band
ORDER BY avg_estimated_fee DESC;

-- 8.6 Estimated fees by nationality
SELECT
    nationality,
    COUNT(*) AS total_records,
    CAST(SUM(estimated_fee) AS DECIMAL(18,2)) AS estimated_fees,
    CAST(SUM(estimated_fee) * 100.0 / (SELECT SUM(estimated_fee) FROM dbo.banking_clean) AS DECIMAL(5,2)) AS pct_of_fees
FROM dbo.banking_clean
GROUP BY nationality
ORDER BY estimated_fees DESC;

-- 8.7 Estimated fees by joining year and fee structure
SELECT
    joining_year,
    fee_structure,
    CAST(SUM(estimated_fee) AS DECIMAL(18,2)) AS estimated_fees
FROM dbo.banking_clean
GROUP BY joining_year, fee_structure
ORDER BY joining_year, estimated_fees DESC;


-- ============================================================
-- SECTION 9 - VIEWS
-- ============================================================
-- Why views: they save a query under a name, so Power BI and the stored procedures can reuse it.

-- 9.1 Master view with every column
IF OBJECT_ID('dbo.vw_banking_master', 'V') IS NOT NULL
    DROP VIEW dbo.vw_banking_master;
GO
CREATE VIEW dbo.vw_banking_master AS
SELECT
    record_id, client_id, name, age, age_band, gender, nationality, occupation,
    joined_bank, joining_year, engagement_days, engagement_timeframe,
    banking_relationship, loyalty_classification, fee_structure, fee_rate,
    estimated_income, income_band, superannuation_savings,
    amount_of_credit_cards, credit_card_balance, bank_loans, business_lending, total_loan,
    bank_deposits, saving_accounts, checking_accounts, foreign_currency_account, total_deposit,
    estimated_fee, properties_owned, risk_weighting, ia_id
FROM dbo.banking_clean;
GO

-- 9.2 Exposure view
IF OBJECT_ID('dbo.vw_risk_summary', 'V') IS NOT NULL
    DROP VIEW dbo.vw_risk_summary;
GO
CREATE VIEW dbo.vw_risk_summary AS
SELECT
    record_id, client_id, nationality, banking_relationship, income_band,
    bank_loans, bank_deposits, total_loan, total_deposit,
    above_avg_loan, loan_over_deposit, low_income_high_loan
FROM dbo.banking_clean;
GO

-- 9.3 Estimated fee view
IF OBJECT_ID('dbo.vw_estimated_fees', 'V') IS NOT NULL
    DROP VIEW dbo.vw_estimated_fees;
GO
CREATE VIEW dbo.vw_estimated_fees AS
SELECT
    record_id, client_id, nationality, banking_relationship, loyalty_classification,
    income_band, joining_year, fee_structure, fee_rate, total_loan, estimated_fee
FROM dbo.banking_clean;
GO

-- 9.4 Portfolio summary view (all the main numbers in one row)
IF OBJECT_ID('dbo.vw_portfolio_summary', 'V') IS NOT NULL
    DROP VIEW dbo.vw_portfolio_summary;
GO
CREATE VIEW dbo.vw_portfolio_summary AS
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT client_id) AS distinct_client_ids,
    SUM(total_loan) AS total_loan,
    SUM(total_deposit) AS total_deposit,
    CAST(SUM(total_loan) / NULLIF(SUM(total_deposit), 0) AS DECIMAL(6,2)) AS loan_to_deposit_ratio,
    CAST(AVG(bank_loans) AS DECIMAL(15,2)) AS avg_bank_loan,
    CAST(SUM(estimated_fee) AS DECIMAL(18,2)) AS estimated_total_fees,
    SUM(above_avg_loan) AS above_avg_loan_records,
    SUM(loan_over_deposit) AS loan_over_deposit_records,
    SUM(low_income_high_loan) AS low_income_high_loan_records
FROM dbo.banking_clean;
GO

-- 9.5 Segment summary view (one row for each banking relationship)
IF OBJECT_ID('dbo.vw_segment_summary', 'V') IS NOT NULL
    DROP VIEW dbo.vw_segment_summary;
GO
CREATE VIEW dbo.vw_segment_summary AS
SELECT
    banking_relationship,
    COUNT(*) AS total_records,
    SUM(total_loan) AS total_loan,
    CAST(SUM(total_loan) * 100.0 / (SELECT SUM(total_loan) FROM dbo.banking_clean) AS DECIMAL(5,2)) AS pct_of_lending,
    SUM(total_deposit) AS total_deposit,
    CAST(SUM(total_loan) / NULLIF(SUM(total_deposit), 0) AS DECIMAL(6,2)) AS loan_to_deposit_ratio,
    CAST(SUM(estimated_fee) AS DECIMAL(18,2)) AS estimated_fees,
    SUM(low_income_high_loan) AS low_income_high_loan_records
FROM dbo.banking_clean
GROUP BY banking_relationship;
GO

-- 9.6 Income summary view (one row for each income band)
-- loan_to_income shows how many times bigger the average bank loan is than the average income.
IF OBJECT_ID('dbo.vw_income_summary', 'V') IS NOT NULL
    DROP VIEW dbo.vw_income_summary;
GO
CREATE VIEW dbo.vw_income_summary AS
SELECT
    income_band,
    COUNT(*) AS total_records,
    CAST(AVG(estimated_income) AS DECIMAL(15,2)) AS avg_income,
    CAST(AVG(bank_loans) AS DECIMAL(15,2)) AS avg_bank_loan,
    CAST(AVG(bank_loans) / NULLIF(AVG(estimated_income), 0) AS DECIMAL(6,2)) AS loan_to_income,
    SUM(low_income_high_loan) AS low_income_high_loan_records
FROM dbo.banking_clean
GROUP BY income_band;
GO

-- 9.7 Check that the detail views have all the records
-- Result: 3,000 in each
SELECT 'vw_banking_master' AS view_name, COUNT(*) AS total_records FROM dbo.vw_banking_master
UNION ALL
SELECT 'vw_risk_summary' AS view_name, COUNT(*) AS total_records FROM dbo.vw_risk_summary
UNION ALL
SELECT 'vw_estimated_fees' AS view_name, COUNT(*) AS total_records FROM dbo.vw_estimated_fees;
GO


-- ============================================================
-- SECTION 10 - STORED PROCEDURES
-- ============================================================
-- Why stored procedures: the report is saved in the database, so anyone can run it with one line.

-- 10.1 Project summary report
-- It reads the three summary views and shows them together.
IF OBJECT_ID('dbo.GetProjectSummary', 'P') IS NOT NULL
    DROP PROCEDURE dbo.GetProjectSummary;
GO
CREATE PROCEDURE dbo.GetProjectSummary AS
BEGIN
    -- Query 1: the main numbers
    SELECT *
    FROM dbo.vw_portfolio_summary;

    -- Query 2: each banking relationship
    SELECT *
    FROM dbo.vw_segment_summary
    ORDER BY total_loan DESC;

    -- Query 3: each income band
    SELECT *
    FROM dbo.vw_income_summary
    ORDER BY avg_income;
END
GO

-- 10.2 Report for one banking relationship
-- The parameter lets you choose the relationship. If you leave it out, it uses Personal.
IF OBJECT_ID('dbo.GetSegmentReport', 'P') IS NOT NULL
    DROP PROCEDURE dbo.GetSegmentReport;
GO
CREATE PROCEDURE dbo.GetSegmentReport @banking_relationship VARCHAR(20) = 'Personal' AS
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.banking_clean WHERE banking_relationship = @banking_relationship)
    BEGIN
        -- Query 1: the numbers for each income band
        SELECT
            banking_relationship,
            income_band,
            COUNT(*) AS total_records,
            SUM(total_loan) AS total_loan,
            SUM(total_deposit) AS total_deposit,
            CAST(SUM(estimated_fee) AS DECIMAL(18,2)) AS estimated_fees,
            SUM(loan_over_deposit) AS loan_over_deposit_records
        FROM dbo.banking_clean
        WHERE banking_relationship = @banking_relationship
        GROUP BY banking_relationship, income_band
        ORDER BY MIN(estimated_income);

        -- Query 2: the 10 largest bank loans held by low income clients, to review first
        SELECT TOP 10
            record_id, client_id, name, estimated_income, bank_loans, bank_deposits
        FROM dbo.banking_clean
        WHERE banking_relationship = @banking_relationship
          AND low_income_high_loan = 1
        ORDER BY bank_loans DESC;
    END
    ELSE
    BEGIN
        PRINT('Relationship not found. Use Premium, Business, Personal or SME.');
    END
END
GO

-- 10.3 Run the segment report
EXEC dbo.GetSegmentReport;
EXEC dbo.GetSegmentReport @banking_relationship = 'Premium';
GO


-- ============================================================
-- SECTION 11 - CONCLUSIONS
-- ============================================================

-- 11.1 Run the project summary
-- The conclusions below come from this report and from Sections 1 to 8.
EXEC dbo.GetProjectSummary;
GO

-- 11.2 How much bank lending sits with the low income, high loan records
-- Result: 269 records hold $244.6M, which is 13.79% of all bank loans
SELECT
    COUNT(*) AS total_records,
    SUM(bank_loans) AS total_bank_loans,
    CAST(SUM(bank_loans) * 100.0 / (SELECT SUM(bank_loans) FROM dbo.banking_clean) AS DECIMAL(5,2)) AS pct_of_bank_loans
FROM dbo.banking_clean
WHERE low_income_high_loan = 1;

-- ------------------------------------------------------------
-- 11.3 WHAT I FOUND
-- ------------------------------------------------------------
-- 1. The bank lends more than it holds in deposits.
--    Lending is $4.38B and deposits are $3.77B, a ratio of 1.16.
--    Every banking relationship is above 1, from 1.15 (Personal) to 1.19 (Premium).
--
-- 2. Business lending is the largest exposure.
--    It is 59.31% of all lending. Credit cards are only 0.22%.
--
-- 3. Personal is the most important segment.
--    It has 45.07% of the records and 45.39% of the lending.
--
-- 4. Low income clients carry the heaviest bank loans for what they earn.
--    Their average bank loan is 6.75 times their average income.
--    It is 3.41 times for Mid income and 2.24 times for High income.
--
-- 5. 269 records should be reviewed first.
--    They have a low income and an above-average bank loan, worth $244.6M together.
--
-- 6. Age does not separate the exposure much.
--    Bank loans are bigger than bank deposits for 48.52% to 52.19% of records in every age band.
--
-- 7. New records peaked in 2020 and then fell.
--    There were 248 in 2020 and 194 in 2021, down 21.77%.

-- ------------------------------------------------------------
-- 11.4 WHAT I RECOMMEND
-- ------------------------------------------------------------
-- 1. Check affordability for the 269 low income, high loan records first.
-- 2. Monitor business lending closely, because it is more than half of all lending.
-- 3. Grow deposits, starting with Premium, which has the highest loan to deposit ratio.
-- 4. Fix the 59 repeated client IDs, because different people share the same ID.
-- 5. Check the 39 records aged 17, because they hold $21.9M in bank loans.

-- ------------------------------------------------------------
-- 11.5 WHAT THIS DATA CANNOT TELL US
-- ------------------------------------------------------------
-- 1. There is no default or repayment data, so I cannot say who will fail to pay.
-- 2. There is only one balance for each record, so I cannot show how balances changed over time.
-- 3. The fees use my assumed rates, so they are not real revenue.

-- ============================================================
-- END OF SCRIPT
-- ============================================================
