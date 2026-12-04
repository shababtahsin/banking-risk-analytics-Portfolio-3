# Banking Risk & Portfolio Analytics
### Integrated Business Intelligence Project | T-SQL · Python · Power BI

**Author:** Shah Tahsin

![SQL Server](https://img.shields.io/badge/SQL_Server-T--SQL-red)
![Python](https://img.shields.io/badge/Python-EDA-blue)
![Power BI](https://img.shields.io/badge/Power_BI-Business_Intelligence-yellow)
![DAX](https://img.shields.io/badge/DAX-Data_Analytics-orange)

---

## Table of Contents

1. Executive Summary
2. Business Problem
3. Business Objectives
4. Dataset Overview
5. Data Quality and Validation
6. Analytical Architecture
7. SQL Analysis
8. Python Exploratory Data Analysis
9. Power BI Data Modelling
10. Financial KPI Framework
11. Interactive Dashboard Showcase
12. Key Business Findings
13. Strategic Recommendations
14. Analytical Assumptions and Limitations
15. Repository Structure
16. Project Reproduction
17. Technical Competencies
18. Conclusion
19. Author

---

# 1. Executive Summary

This project develops an integrated banking portfolio analytics solution using Microsoft SQL Server, Python and Power BI.

The analysis examines lending exposure, deposit balances, customer segmentation, relationship duration, acquisition patterns and estimated processing fees across 3,000 banking records.

The objective is to transform transactional and customer-level financial data into actionable business intelligence that supports portfolio monitoring, customer relationship management and commercial decision-making.

## Portfolio at a Glance

| Key Performance Indicator | Result |
|---|---:|
| Total Client Records | 3,000 |
| Distinct Client IDs | 2,940 |
| Combined Loan Balance | $4.38 Billion |
| Combined Deposit Balance | $3.77 Billion |
| Bank Loans | $1.77 Billion |
| Business Lending | $2.60 Billion |
| Estimated Total Fees | $158.19 Million |
| Loan-to-Deposit Ratio | 1.16 |
| Average Bank Loan | $591,386 |
| Average Combined Loan Balance | $1,461,322 |
| Average Combined Deposit Balance | $1,255,445 |
| Average Estimated Fee per Record | $52,731 |
| Average Engagement Days | 4,156 |
| Total Credit Card Count | 4,391 |

The combined balance and fee calculations are based on documented analytical assumptions and should not be interpreted as audited financial statements.

---

# 2. Business Problem

Financial institutions must balance lending exposure, deposit funding, customer acquisition and commercial performance.

Without an integrated analytical framework, decision-makers may struggle to identify:

- Concentration of lending exposure across customer segments.
- Relationships between lending and deposit balances.
- Customer segments contributing the largest estimated fees.
- Patterns in customer acquisition and engagement.
- Records requiring further financial exposure investigation.
- Opportunities for customer relationship development.

This project addresses these challenges through a combination of database analysis, statistical exploration and interactive business intelligence.

The project provides descriptive portfolio analysis rather than a predictive credit scoring or probability-of-default model.

---

# 3. Business Objectives

## 3.1 Lending Portfolio Analysis

- Identify the largest components of combined lending exposure.
- Compare bank loans across customer segments.
- Examine the distribution and concentration of lending balances.

## 3.2 Deposit Portfolio Analysis

- Examine the composition of combined deposit balances.
- Identify significant deposit-holding customer segments.
- Investigate relationships between deposit products.

## 3.3 Financial Exposure Monitoring

- Identify records with above-average bank loans.
- Identify records where bank loans exceed bank deposits.
- Examine records combining low estimated income with above-average bank loans.
- Evaluate portfolio-level loan-to-deposit ratios.

## 3.4 Customer Growth and Engagement

- Analyse client records by joining year.
- Calculate cumulative client record growth.
- Compare acquisition cohorts across customer classifications.
- Examine relationship duration and engagement.

## 3.5 Commercial Performance

- Estimate processing fees using the documented fee-rate framework.
- Compare estimated fees across customer segments.
- Investigate commercial concentration and pricing patterns.

---

# 4. Dataset Overview

## 4.1 Dataset Characteristics

| Attribute | Description |
|---|---|
| Source | Banking.csv |
| Source Records | 3,000 |
| Original Columns | 25 |
| Distinct Client IDs | 2,940 |
| Repeated Client ID Groups | 59 |
| Joining Date Range | 1995–2021 |
| Minimum Age | 17 |
| Maximum Age | 85 |
| Missing Values | 0 |
| Exact Duplicate Rows | 0 |
| Analytical Grain | One source record |

## 4.2 Data Dictionary

| Column | Description |
|---|---|
| Client ID | Source client identifier |
| Name | Client name |
| Age | Recorded client age |
| Location ID | Location identifier |
| Joined Bank | Recorded joining date |
| Banking Contact | Banking contact |
| Nationality | Recorded nationality category |
| Occupation | Recorded occupation |
| Fee Structure | High, Mid or Low fee classification |
| Loyalty Classification | Customer loyalty tier |
| Estimated Income | Estimated client income |
| Superannuation Savings | Recorded superannuation balance |
| Amount of Credit Cards | Number of credit cards |
| Credit Card Balance | Recorded credit card balance |
| Bank Loans | Recorded bank loan balance |
| Bank Deposits | Recorded bank deposit balance |
| Checking Accounts | Recorded checking account balance |
| Saving Accounts | Recorded savings account balance |
| Foreign Currency Account | Foreign currency account balance |
| Business Lending | Recorded business lending balance |
| Properties Owned | Number of properties owned |
| Risk Weighting | Source risk weighting field |
| BRId | Banking relationship identifier |
| GenderId | Gender identifier |
| IAId | Source institution-related identifier |

---

# 5. Data Quality and Validation

## 5.1 Data Quality Assessment

The following checks were performed on the source dataset:

- Record count validation.
- Distinct Client ID validation.
- Exact duplicate detection.
- Repeated identifier detection.
- Missing value assessment.
- Data-type assessment.
- Numerical range assessment.
- Joining date validation.
- Financial component reconciliation.

## 5.2 Repeated Client Identifiers

The dataset contains 3,000 records but only 2,940 distinct Client IDs.

There are 59 Client ID groups containing repeated identifiers, resulting in 60 records beyond the distinct identifier count.

Repeated identifiers were retained because the source dataset does not establish that they represent erroneous or duplicated financial records.

A separate Record ID was introduced to provide a unique identifier for each source record.

Consequently:

- Client record counts refer to source rows.
- Distinct Client IDs refer to unique identifier values.
- Neither measure independently establishes the number of unique real-world individuals.

## 5.3 Row-Level Deposit Consistency Check

A row-level consistency check was conducted to investigate whether the Bank Deposits column could represent an aggregate containing other deposit components.

For every record:

Other Deposit Components = Saving Accounts + Checking Accounts + Foreign Currency Account

The resulting comparison was:

| Validation | Record Count |
|---|---:|
| Bank Deposits greater than or equal to Other Deposit Components | 1,537 |
| Bank Deposits less than Other Deposit Components | 1,463 |
| Total Records | 3,000 |

The results do not support a universal relationship in which Bank Deposits necessarily contains all three other deposit components.

However, this check does not establish that the components are entirely independent.

For analytical consistency, the project treats the four deposit categories as separate components when calculating combined deposit balances.

This assumption remains subject to confirmation through the original source data dictionary.

---

# 6. Analytical Architecture

The project integrates three complementary analytical technologies.

```mermaid
flowchart TD
    A[Banking CSV Dataset] --> B[Microsoft SQL Server]
    A --> C[Python EDA]
    A --> D[Power Query]

    B --> E[Data Profiling and SQL Analysis]
    C --> F[Statistical Exploration]
    D --> G[Power BI Data Model]

    G --> H[DAX Measures]
    H --> I[Interactive Dashboard]

    E --> J[Business Insights]
    F --> J
    I --> J

    J --> K[Management Recommendations]
```

| Technology | Analytical Function |
|---|---|
| Microsoft SQL Server | Data ingestion, profiling and structured analysis |
| T-SQL | Data transformation, aggregation and analytical queries |
| Python | Statistical exploration and financial validation |
| Pandas | Data manipulation and feature engineering |
| Matplotlib | Statistical visualisation |
| Seaborn | Distribution and correlation analysis |
| Power Query | Data preparation and transformation |
| DAX | Business metrics and time intelligence |
| Power BI | Interactive reporting and decision support |
| DAX Studio | Measure extraction and numerical validation |
| GitHub | Documentation and project presentation |

---

# 7. SQL Analysis

The SQL analytical component has been converted from MySQL to Microsoft SQL Server syntax.

The revised approach emphasises readable, modular and reproducible T-SQL.

## 7.1 SQL Analytical Workflow

| Section | Analytical Scope |
|---|---|
| Section 0 | Database Setup and Data Import |
| Section 1 | Data Quality and Profiling |
| Section 2 | Feature Engineering |
| Section 3 | Client Segmentation |
| Section 4 | Loan Portfolio Analysis |
| Section 5 | Deposit Portfolio Analysis |
| Section 6 | Financial Exposure Analysis |
| Section 7 | Growth and Joining-Cohort Analysis |
| Section 8 | Estimated Fee Analysis |
| Section 9 | Analytical Views |
| Section 10 | Executive Summary |

## 7.2 SQL Techniques

The analytical script incorporates:

- CREATE DATABASE and CREATE TABLE
- BULK INSERT
- Staging tables
- Data-type conversion
- NULL handling
- CASE statements
- Aggregate functions
- GROUP BY and HAVING
- Subqueries
- Window functions
- Analytical views
- Data validation queries

## 7.3 Example — Record Count Validation

```sql
SELECT
    COUNT(*) AS total_client_records,
    COUNT(DISTINCT client_id) AS distinct_client_ids
FROM dbo.banking;
```

Expected results:

| Metric | Result |
|---|---:|
| Total Client Records | 3,000 |
| Distinct Client IDs | 2,940 |

## 7.4 Example — Lending Portfolio Composition

```sql
SELECT
    SUM(bank_loans) AS total_bank_loans,
    SUM(business_lending) AS total_business_lending,
    SUM(credit_card_balance) AS total_credit_card_balance,

    SUM(
        bank_loans
        + business_lending
        + credit_card_balance
    ) AS total_combined_loan_balance

FROM dbo.banking;
```

## 7.5 Example — Above-Average Bank Loan Records

```sql
SELECT
    COUNT(*) AS above_average_loan_records

FROM dbo.banking

WHERE bank_loans > (
    SELECT AVG(bank_loans)
    FROM dbo.banking
);
```

This identifies records whose bank loan balance exceeds the portfolio average.

It is a descriptive exposure indicator, not a classification of default probability.

---

# 8. Python Exploratory Data Analysis

Python supports the statistical exploration and independent examination of financial metrics.

## 8.1 Python Analytical Workflow

1. Data loading and profiling.
2. Missing value and duplicate validation.
3. Feature engineering.
4. Categorical analysis.
5. Bivariate analysis.
6. Numerical distribution analysis.
7. Correlation and regression analysis.
8. Financial KPI validation.
9. Statistical findings and analytical limitations.

## 8.2 Feature Engineering

| Derived Feature | Analytical Purpose |
|---|---|
| Record ID | Unique source record identifier |
| Income Band | Income-based customer segmentation |
| Age Band | Demographic segmentation |
| Processing Fees | Assumed processing fee rate |
| Engagement Days | Recorded relationship duration |
| Engagement Timeframe | Tenure-based segmentation |
| Joining Year | Acquisition cohort analysis |
| Combined Loan Balance | Combined lending exposure |
| Combined Deposit Balance | Combined deposit exposure |
| Estimated Fees | Modelled processing fees |

## 8.3 Statistical Findings

| Statistical Metric | Result | Interpretation |
|---|---:|---|
| Bank Loan Skewness | 1.184 | Positively skewed lending distribution |
| Business Lending Skewness | 1.153 | Positively skewed commercial lending distribution |
| Bank Deposits vs Checking Accounts | r = 0.844 | Strong positive linear association |
| Business Lending vs Bank Loans | r = 0.417 | Moderate positive linear association |
| Checking vs Saving Accounts | r = 0.460 | Moderate positive linear association |
| Age vs Superannuation Savings | r = -0.024 | Negligible linear association |

These findings are descriptive.

Correlation does not establish causation, statistical independence or predictive capability.

## 8.4 Business Relevance

The positively skewed lending distributions indicate that larger balances contribute disproportionately to total portfolio exposure.

The relationship between bank deposits and checking balances warrants further investigation into product composition and customer usage patterns.

The negligible relationship between age and superannuation savings demonstrates why assumptions about financial behaviour must be tested against observed data.

---

# 9. Power BI Data Modelling

## 9.1 Data Preparation

Power Query was used to prepare the banking dataset for analytical reporting.

The preparation process includes:

- Column profiling.
- Data-type standardisation.
- Record identifier creation.
- Date conversion.
- Derived customer classifications.
- Engagement calculation.
- Financial measure alignment.

## 9.2 Data Model

The dashboard uses a banking data table and a dedicated date dimension.

```mermaid
flowchart LR
    A["Date Table<br/>Date — Unique Key"]
    B["Banking Table<br/>Record ID — Unique Record Key"]

    A -->|One-to-Many| B
```

The active relationship connects:

Date Table[Date] → Banking[Joined Bank]

This supports joining-date filtering and client record time intelligence.

The model retains its existing flat banking structure rather than claiming a complete enterprise star schema.

## 9.3 DAX Measure Framework

The DAX analytical framework includes:

- Base aggregation measures.
- Composite financial measures.
- Record count measures.
- Average balance measures.
- Portfolio exposure ratios.
- Estimated fee measures.
- Cumulative record measures.
- Year-over-year client record growth.

DAX Studio was used during dashboard correction to extract and inspect measure definitions and validate selected numerical results.

## 9.4 Example DAX Measures

### Total Client Records

```dax
Total Client Records =
COUNT(Banking[Record ID])
```

### Total Loan

```dax
Total Loan =
[Bank Loan Amount]
+ [Business Lending Amount]
+ [Credit Cards Balance]
```

### Total Deposit

```dax
Total Deposit =
[Total Bank Deposit]
+ [Total Saving Account]
+ [Total Checking Accounts]
+ [Foreign Currency Amount]
```

### Average Bank Loan

```dax
Avg Bank Loan =
DIVIDE(
    [Bank Loan Amount],
    [Total Client Records]
)
```

### Credit Card Exposure Percentage

```dax
Credit Card Exposure % =
DIVIDE(
    [Credit Cards Balance],
    [Total Loan]
)
```

### Estimated Total Fees

```dax
Estimated Total Fees =
SUMX(
    Banking,
    [Total Loan] * Banking[Processing fees]
)
```

The estimated fee calculation applies an assumed fee rate to the combined lending balance at record level.

It does not measure actual invoiced fees, realised revenue or net profitability.

---

# 10. Financial KPI Framework

## 10.1 Lending Composition

| Lending Component | Approximate Balance | Portfolio Share |
|---|---:|---:|
| Business Lending | $2.60B | 59.31% |
| Bank Loans | $1.77B | 40.47% |
| Credit Card Balances | $9.53M | 0.22% |
| Combined Lending | $4.38B | 100% |

## 10.2 Deposit Composition

| Deposit Component | Approximate Balance |
|---|---:|
| Bank Deposits | $2.01B |
| Checking Accounts | $963.28M |
| Saving Accounts | $698.73M |
| Foreign Currency Accounts | $89.65M |
| Combined Deposits | $3.77B |

## 10.3 Financial Exposure Indicators

| Indicator | Record Count | Portfolio Share |
|---|---:|---:|
| Above-Average Bank Loan | 1,205 | 40.17% |
| Bank Loan Exceeds Bank Deposit | 1,506 | 50.20% |
| Low Income and Above-Average Bank Loan | 269 | 8.97% |

These indicators identify records for further investigation.

They do not establish delinquency, insolvency, excessive leverage or probability of default.

## 10.4 Estimated Fee Structure

| Fee Classification | Assumed Rate |
|---|---:|
| High | 5% |
| Mid | 3% |
| Low | 1% |

Estimated fees are calculated by multiplying the combined lending balance by the applicable processing fee rate.

| Metric | Value |
|---|---:|
| Estimated Total Fees | $158.19M |
| Average Estimated Fee per Record | $52,731 |
| Estimated Fee-to-Loan Ratio | 3.61% |

No annual fee frequency is assumed.

---

# 11. Interactive Dashboard Showcase

The Power BI dashboard consists of nine analytical pages.

Each page addresses a specific business question and provides interactive visual exploration.

---

## 11.1 Page 1 — Home

![Home Dashboard](corrected_dashboard/01_home.png.png)

### Business Question

What are the principal characteristics of the banking portfolio and its customer segments?

### Statistical Representation

The home dashboard combines headline financial KPIs with categorical distributions across income, age, nationality, gender, loyalty classification and banking relationship.

Key observations:

- Total source records: 3,000.
- Personal banking represents 45.07% of records.
- Jade represents 44.37% of records.
- Middle-income records represent 50.57%.
- European nationality accounts for 1,309 records.
- The 61+ age group is the largest age band.

### Business Relevance

The dashboard establishes the demographic and commercial structure of the observed portfolio.

It allows stakeholders to identify the largest customer segments before investigating their financial contribution.

### Business Implications

Customer relationship strategies can be evaluated against segment size and observed financial balances rather than relying exclusively on aggregate portfolio figures.

---

## 11.2 Page 2 — Loan Analysis

![Loan Analysis Dashboard](corrected_dashboard/02_loan_analysis.png.png)

### Business Question

Where is lending exposure concentrated across products and customer segments?

### Statistical Representation

The dashboard compares lending balances across banking relationships, income bands, occupations, nationality categories and joining-year cohorts.

| Metric | Value |
|---|---:|
| Combined Loan Balance | $4.38B |
| Bank Loans | $1.77B |
| Business Lending | $2.60B |
| Credit Card Balance | $9.53M |
| Average Bank Loan | $591,386 |

Personal banking records account for approximately $814.22M in bank loans.

Business lending represents the largest combined lending component at 59.31%.

### Business Relevance

Lending concentration analysis helps identify the products and customer segments contributing most significantly to recorded financial exposure.

### Business Implications

The substantial contribution of business lending supports further investigation into commercial lending concentration, repayment performance and sector-level exposure.

Additional credit performance data would be necessary to assess actual lending risk.

---

## 11.3 Page 3 — Deposit Analysis

![Deposit Analysis Dashboard](corrected_dashboard/03_deposit_analysis.png.png)

### Business Question

Which customer segments and deposit products contribute most significantly to observed deposit balances?

### Statistical Representation

The dashboard compares deposit balances across banking relationships, nationality, gender, occupations and customer classifications.

| Deposit Category | Balance |
|---|---:|
| Bank Deposits | $2.01B |
| Checking Accounts | $963.28M |
| Saving Accounts | $698.73M |
| Foreign Currency Accounts | $89.65M |

Personal banking is the largest relationship segment by combined deposit balance.

European records contribute approximately $1.64B in combined deposits.

### Business Relevance

Deposit segmentation identifies the groups contributing most significantly to the observed deposit base.

### Business Implications

The institution could investigate retention strategies and deposit product usage across high-contribution customer segments.

The underlying deposit definitions must be confirmed before using combined balances for formal funding analysis.

---

## 11.4 Page 4 — Deposit Analysis 2

![Deposit Analysis 2 Dashboard](corrected_dashboard/04_deposit_analysis_2.png.png)

### Business Question

How do loyalty, age and relationship duration relate to deposit balances?

### Statistical Representation

This dashboard extends deposit analysis across loyalty classifications, age groups, engagement timeframes and joining-year cohorts.

| Loyalty Classification | Combined Deposit Balance |
|---|---:|
| Jade | $1.72B |
| Silver | $950.0M |
| Gold | $728.74M |
| Platinum | $365.72M |

Jade contributes the largest combined deposit balance.

### Business Relevance

The analysis connects financial balances with customer relationship characteristics.

It distinguishes the size of loyalty segments from the monetary balances associated with those segments.

### Business Implications

The concentration of deposit balances within Jade records supports further examination of retention, service requirements and relationship development opportunities.

Observed tenure and deposit associations should not be interpreted as proof that longer engagement causes higher balances.

---

## 11.5 Page 5 — Risk and Exposure Analysis

![Risk Analysis Dashboard](corrected_dashboard/05_risk_analysis.png.png)

### Business Question

Which records and customer segments warrant further financial exposure investigation?

### Statistical Representation

The dashboard examines exposure concentration, loan-to-deposit ratios, credit card balances and above-average lending indicators.

| Screening Indicator | Records |
|---|---:|
| Above-Average Bank Loan | 1,205 |
| Bank Loan Exceeds Bank Deposit | 1,506 |
| Low Income and Above-Average Bank Loan | 269 |

The combined loan-to-deposit ratio is approximately 1.16.

Credit card balances account for approximately 0.22% of combined lending.

### Business Relevance

These indicators provide a preliminary screening framework for identifying concentrations and balance relationships requiring closer examination.

### Business Implications

The 269 low-income, above-average-bank-loan records may warrant further affordability investigation.

Additional information would be required, including:

- Repayment history.
- Scheduled repayment obligations.
- Other liabilities.
- Verified income.
- Collateral values.
- Delinquency and default outcomes.

The dashboard is not a validated credit risk prediction model.

---

## 11.6 Page 6 — Growth Analysis

![Growth Analysis Dashboard](corrected_dashboard/06_growth_analysis.png.png)

### Business Question

How are client records distributed across joining years?

### Statistical Representation

The dashboard examines cumulative client records, joining-year record growth and average financial balances across acquisition cohorts.

| Joining Year | Client Records |
|---|---:|
| 2017 | 97 |
| 2018 | 119 |
| 2019 | 187 |
| 2020 | 248 |
| 2021 | 194 |

The 2020 cohort contains 248 records, representing a 32.62% increase relative to the 2019 cohort.

Cumulative client records reach 3,000 by the end of the observed joining period.

### Business Relevance

The dashboard identifies differences in recorded customer acquisition across joining-year cohorts.

### Business Implications

The increase in joining records during 2019 and 2020 warrants investigation into historical customer acquisition activity.

However, the dataset contains joining dates rather than a historical transaction or balance snapshot series.

Financial balances grouped by joining year describe acquisition cohorts, not historical balance growth.

The YoY card intentionally returns blank when no individual year is selected.

---

## 11.7 Page 7 — Growth Analysis 2

![Growth Analysis 2 Dashboard](corrected_dashboard/07_growth_analysis_2.png.png)

### Business Question

How do acquisition cohorts differ across customer income, age, loyalty and engagement classifications?

### Statistical Representation

The dashboard compares client record distributions across age bands, income classifications, engagement timeframes and loyalty tiers.

| Income Band | Records | Share |
|---|---:|---:|
| Low | 1,027 | 34.23% |
| Mid | 1,517 | 50.57% |
| High | 456 | 15.20% |

The middle-income segment represents the largest share of observed records.

Jade and Silver together account for 2,098 records.

### Business Relevance

Customer acquisition analysis becomes more informative when record counts are examined alongside demographic and relationship classifications.

### Business Implications

The institution could evaluate whether customer acquisition and relationship development strategies are appropriately aligned with the dominant income and loyalty segments.

Changes in segment composition should be investigated before attributing them to particular business initiatives.

---

## 11.8 Page 8 — Revenue and Profitability Analysis

![Revenue and Profitability Dashboard](corrected_dashboard/08_revenue_profitability.png.png)

### Business Question

Which customer segments contribute most significantly to estimated processing fees?

### Statistical Representation

The dashboard estimates fees across banking relationships, loyalty classifications, income bands, nationality categories and fee structures.

| Banking Relationship | Estimated Fees |
|---|---:|
| Personal | $72.60M |
| Premium | $34.42M |
| SME | $26.06M |
| Business | $25.12M |

Personal banking contributes the largest estimated fee total.

| Fee Structure | Estimated Fees |
|---|---:|
| High | $107.10M |
| Mid | $43.01M |
| Low | $8.08M |

High fee classification contributes approximately 67.70% of estimated total fees.

### Business Relevance

The analysis identifies the customer segments and fee classifications driving the modelled processing fee totals.

### Business Implications

The institution could investigate the relationship between customer pricing, product suitability and commercial contribution.

The findings do not establish actual profitability because operating expenses, funding costs, realised fees and credit losses are unavailable.

The dashboard's revenue and profitability page is therefore interpreted as an estimated fee analysis.

---

## 11.9 Page 9 — Executive Summary

![Executive Summary Dashboard](corrected_dashboard/09_summary.png.png)

### Business Question

What are the principal financial and customer-level indicators management should monitor?

### Statistical Representation

The summary dashboard consolidates the primary KPIs from the preceding analytical pages.

The lending portfolio composition chart uses three lending components:

- Business Lending: 59.31%.
- Bank Loans: 40.47%.
- Credit Card Balances: 0.22%.

The dashboard also presents:

- Total client records.
- Combined loan and deposit balances.
- Estimated total fees.
- Average engagement days.
- Credit card count.
- Foreign currency balances.
- Above-average loan record counts.
- Loyalty-based portfolio comparisons.

### Business Relevance

The summary page provides management with a consolidated overview without requiring separate examination of every analytical dashboard.

### Business Implications

Management can use the dashboard to prioritise investigation of lending concentration, deposit composition, customer relationships and commercial exposure indicators.

Year-based financial charts represent balances associated with joining-year cohorts rather than historical financial performance.

---

# 12. Key Business Findings

## 12.1 Business Lending Dominates Combined Exposure

Business lending contributes 59.31% of combined lending balances.

This makes it the largest recorded lending component.

Further commercial lending analysis should investigate concentration, repayment history and underlying borrower characteristics.

## 12.2 Personal Banking Is the Largest Relationship Segment

| Banking Relationship | Client Records |
|---|---:|
| Personal | 1,352 |
| Premium | 660 |
| Business | 495 |
| SME | 493 |

Personal banking contributes:

- Approximately 45.07% of client records.
- Approximately $1.99B in combined lending.
- Approximately $1.73B in combined deposits.
- Approximately $72.60M in estimated processing fees.

Its scale makes it an important segment for relationship management and portfolio monitoring.

## 12.3 Jade Is the Largest Loyalty Segment

Jade represents 1,331 records, approximately 44.37% of the dataset.

The segment contributes approximately:

- $1.98B in combined lending.
- $1.72B in combined deposits.
- $72.16M in estimated fees.

This indicates substantial recorded financial concentration within the Jade classification.

## 12.4 Lending Distributions Are Positively Skewed

Both bank loans and business lending exhibit positive skewness.

The mean is influenced by larger balances in the upper tail of each distribution.

Consequently, portfolio averages should be interpreted alongside medians, distributions and concentration measures.

## 12.5 Bank Deposits and Checking Accounts Are Strongly Associated

The Pearson correlation coefficient between bank deposits and checking balances is approximately 0.844.

This indicates strong positive linear association.

The relationship supports further investigation into product usage and source accounting definitions.

## 12.6 Estimated Fees Are Concentrated in High Fee Records

High fee classification contributes approximately $107.10M of the $158.19M estimated fee total.

This finding is partly driven by the assumptions embedded in the fee-rate calculation.

It does not establish that higher fees improve customer retention or actual profitability.

## 12.7 Joining-Year Records Increased in 2020

The 2020 joining cohort contains 248 records compared with 187 in 2019.

This represents a 32.62% increase.

The finding reflects the joining records contained in the dataset rather than a verified historical customer acquisition rate for the entire institution.

## 12.8 Age Does Not Establish Superannuation Balance Growth

The observed correlation between age and superannuation savings is approximately -0.024.

This indicates negligible linear association in the supplied dataset.

The finding demonstrates the importance of empirical validation rather than relying on expected demographic relationships.

---

# 13. Strategic Recommendations

| Priority | Recommendation | Business Purpose |
|---|---|---|
| High | Investigate commercial lending concentration | Improve exposure visibility |
| High | Obtain the original deposit data dictionary | Resolve potential balance overlap |
| High | Validate repeated Client IDs | Improve customer-level reporting |
| High | Investigate low-income, high-loan records | Support affordability assessment |
| Medium | Evaluate Jade and Personal customer relationships | Support retention and service strategies |
| Medium | Investigate estimated fee assumptions | Improve commercial measurement |
| Medium | Obtain historical financial snapshots | Enable genuine financial trend analysis |
| Medium | Introduce repayment and delinquency data | Support credit risk model development |
| Medium | Incorporate funding and operating costs | Enable actual profitability analysis |

## 13.1 Strengthen Lending Exposure Monitoring

Prioritise investigation of business lending because it represents the largest combined lending component.

Use additional borrower and repayment information before assigning formal credit risk classifications.

## 13.2 Improve Customer-Level Data Governance

Investigate repeated Client IDs and establish a reliable customer master identifier.

This would support accurate customer-level aggregation and reduce uncertainty in record-based financial reporting.

## 13.3 Validate Deposit Accounting Definitions

Obtain authoritative definitions for bank deposits, checking accounts, savings accounts and foreign currency accounts.

Confirm whether the categories are mutually exclusive before using combined balances for formal financial reporting.

## 13.4 Investigate Customer Relationship Opportunities

Evaluate the service requirements, product usage and retention characteristics of the Personal and Jade segments.

Recommendations should be based on customer needs and commercial suitability.

## 13.5 Improve Commercial Performance Measurement

Replace assumed processing fees with actual fee transaction data where available.

Include funding costs, servicing costs and credit losses before drawing conclusions about profitability.

## 13.6 Establish Historical Financial Reporting

Introduce dated balance snapshots or transactional data to support:

- Historical lending growth.
- Historical deposit growth.
- Genuine year-over-year financial comparisons.
- Customer retention and attrition analysis.
- Longitudinal portfolio monitoring.

---

# 14. Analytical Assumptions and Limitations

## 14.1 Record-Level Analytical Grain

The dataset contains 3,000 source records and 2,940 distinct Client IDs.

Repeated Client IDs are retained because their underlying meaning has not been established.

Record-level counts and averages must not automatically be interpreted as unique-customer statistics.

## 14.2 Combined Loan Balance

The project defines combined lending as:

Bank Loans + Business Lending + Credit Card Balance

This assumes that the three lending components are separate and non-overlapping.

## 14.3 Combined Deposit Balance

The project defines combined deposits as:

Bank Deposits + Saving Accounts + Checking Accounts + Foreign Currency Account

This is an analytical assumption rather than a verified accounting definition.

The row-level consistency check identified 1,463 records where the combined other deposit components exceed the Bank Deposits field.

This finding does not establish component independence.

## 14.4 Estimated Fees

Processing fee rates are assumed to be:

- High: 5%.
- Mid: 3%.
- Low: 1%.

The resulting estimates are not actual realised revenue.

No annual fee frequency or recurring revenue assumption is applied.

## 14.5 Engagement Reference Date

Engagement duration is calculated relative to:

31 December 2021

A fixed reference date ensures reproducibility across different execution dates.

## 14.6 Joining-Year Analysis

Joined Bank represents a recorded customer joining date.

It is not a financial reporting date.

Loan and deposit balances grouped by joining year describe acquisition cohorts rather than historical balance movements.

## 14.7 Financial Exposure Indicators

Above-average loans, bank loans exceeding bank deposits and low-income/high-loan combinations are descriptive screening indicators.

They do not establish probability of default.

## 14.8 Loan-to-Deposit Ratio

The combined loan-to-deposit ratio is calculated using the project's assumed balance definitions.

It should not be treated as an audited institution-wide liquidity or regulatory ratio.

## 14.9 Statistical Interpretation

Correlation and regression visualisations describe observed statistical relationships.

They do not establish causation.

Weak correlation does not establish statistical independence.

## 14.10 Demographic Analysis

Demographic segmentation describes the characteristics of the supplied dataset.

Nationality, gender and age distributions should not be interpreted as independent indicators of creditworthiness.

## 14.11 Source Data Dictionary

Banking relationship, gender and other identifier mappings follow the project's working definitions.

Their authoritative source definitions require confirmation.

## 14.12 Cross-Platform Reconciliation

Core financial figures and statistical findings have been independently recalculated against the supplied CSV.

Selected Power BI measures have been inspected and validated using DAX Studio.

Final end-to-end execution and reconciliation of the revised T-SQL script and restructured Python notebook remain outstanding.

---

# 15. Repository Structure

```text
banking-risk-analytics-Portfolio-3/
│
├── Banking.csv
├── README.md
├── LICENSE
│
├── corrected_dashboard/
│   ├── 01_home.png.png
│   ├── 02_loan_analysis.png.png
│   ├── 03_deposit_analysis.png.png
│   ├── 04_deposit_analysis_2.png.png
│   ├── 05_risk_analysis.png.png
│   ├── 06_growth_analysis.png.png
│   ├── 07_growth_analysis_2.png.png
│   ├── 08_revenue_profitability.png.png
│   └── 09_summary.png.png
│
├── powerbi/
│   └── Banking Analysis Dashboard Shabab new.pbix
│
├── python/
│   └── banking_eda.ipynb.ipynb
│
├── reports/
│   └── Banking_Analytics_Report.docx
│
└── sql/
    └── Banking_Complete_SQL_analysis.sql
```

## Project Files

| Component | Access |
|---|---|
| Source Dataset | [Banking.csv](Banking.csv) |
| SQL Analysis | [SQL Directory](sql/) |
| Python EDA | [Python Directory](python/) |
| Power BI Dashboard | [Power BI Directory](powerbi/) |
| Business Report | [Reports Directory](reports/) |
| Dashboard Screenshots | [Dashboard Gallery](corrected_dashboard/) |

---

# 16. Project Reproduction

## 16.1 SQL Server

1. Download the SQL script and Banking.csv.
2. Open Microsoft SQL Server Management Studio.
3. Confirm that the script uses T-SQL.
4. Update the BULK INSERT path to the local dataset location.
5. Create the project database.
6. Execute the database setup and data import section.
7. Validate that 3,000 records were imported.
8. Execute the analytical sections sequentially.
9. Reconcile the resulting KPIs against Power BI and Python.

The SQL Server service must have permission to access the specified CSV location.

## 16.2 Python

Install the required libraries:

```bash
pip install pandas numpy matplotlib seaborn jupyter
```

Open the notebook using Jupyter:

```bash
jupyter notebook
```

Update the dataset path if required.

Execute the notebook sequentially from data loading through statistical analysis and financial validation.

## 16.3 Power BI

1. Download the PBIX file.
2. Open it in Power BI Desktop.
3. Update the dataset source path if necessary.
4. Refresh the dataset.
5. Review the data model.
6. Inspect DAX measure definitions.
7. Explore the nine interactive dashboard pages.

## 16.4 Data Privacy

Before redistributing the source dataset, confirm that the names, client identifiers and banking contact fields are synthetic, anonymised or authorised for public distribution.

Financial datasets containing real personal information should not be published without appropriate permission and safeguards.

---

# 17. Technical Competencies Demonstrated

## SQL and Database Analytics

- Database creation and management.
- CSV ingestion and staging.
- Data quality assessment.
- Record-level data modelling.
- Data transformation.
- Conditional aggregation.
- Subqueries.
- Window functions.
- Analytical views.

## Python and Statistical Analysis

- Pandas data manipulation.
- Exploratory data analysis.
- Feature engineering.
- Univariate analysis.
- Bivariate analysis.
- Numerical distributions.
- Skewness analysis.
- Pearson correlation.
- Regression visualisation.
- Financial metric validation.

## Power BI and Business Intelligence

- Power Query.
- Data transformation.
- Date dimension modelling.
- DAX measure development.
- Financial KPI design.
- Time intelligence.
- Interactive visualisation.
- Dashboard design.
- DAX Studio auditing.

## Business and Commercial Analysis

- Portfolio segmentation.
- Financial exposure analysis.
- Lending concentration analysis.
- Deposit composition analysis.
- Customer relationship analysis.
- Acquisition cohort analysis.
- Estimated fee modelling.
- Business recommendation development.
- Stakeholder communication.
- Analytical governance.

---

# 18. Conclusion

This project demonstrates an integrated approach to banking portfolio analytics through SQL, Python and Power BI.

The analysis transforms a 3,000-record banking dataset into a structured business intelligence solution supporting the investigation of lending exposure, deposit composition, customer relationships, acquisition cohorts and estimated processing fees.

The dashboard enables stakeholders to examine the principal financial and demographic characteristics of the portfolio through nine interactive analytical pages.

A central component of the project is analytical integrity.

Data quality issues, repeated identifiers, composite balance assumptions, statistical limitations and estimated financial measures are explicitly documented rather than concealed or overstated.

The resulting framework demonstrates how technical analysis can be translated into business questions, measurable findings and practical management recommendations.

---

# 19. Author

## Shah Tahsin

Business & Data Analyst

### Areas of Interest

- Business Intelligence
- Commercial Analytics
- Banking and Financial Analytics
- SQL and Database Analytics
- Power BI and DAX
- Python and Statistical Analysis
- Business Performance Reporting
- Data-Driven Decision Support

**GitHub:** [shababtahsin](https://github.com/shababtahsin)

---

*Banking Risk & Portfolio Analytics — Portfolio Project 3*

*Microsoft SQL Server | Python | Power BI*
