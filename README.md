# Banking Risk & Portfolio Analytics

**Author:** Shah Tahsin

**Tools:** Microsoft SQL Server (T-SQL) | Power BI | Python | DAX

---

## 1. Project Overview

This project analyses a banking portfolio to help management understand lending exposure, deposit balances, customer growth and potential financial risks.

Using SQL, Python and Power BI, 3,000 banking records were transformed into an interactive nine-page business intelligence dashboard.

### Business Questions

- Where is the bank's lending exposure concentrated?
- Which customer segments hold the largest deposits?
- Which records require further financial risk investigation?
- How has customer acquisition changed over time?
- Which customer segments generate the highest estimated fees?

---

## 2. Key Performance Indicators

| Metric | Result |
|---|---:|
| Total Client Records | 3,000 |
| Distinct Client IDs | 2,940 |
| Total Lending Balance | $4.38B |
| Total Deposit Balance | $3.77B |
| Business Lending | $2.60B |
| Bank Loans | $1.77B |
| Estimated Total Fees | $158.19M |
| Loan-to-Deposit Ratio | 1.16 |
| Average Bank Loan | $591,386 |
| Average Engagement Days | 4,156 |

Combined balances and estimated fees are based on the analytical assumptions documented below.

---

## 3. SQL Analysis

Microsoft SQL Server was used for data preparation, exploration and banking portfolio analysis.

### SQL Workflow

| Section | Analysis |
|---|---|
| 0 | Database Setup and Data Import |
| 1 | Data Quality and Profiling |
| 2 | Data Cleaning and Transformation |
| 3 | Customer Segmentation |
| 4 | Loan Portfolio Analysis |
| 5 | Deposit Portfolio Analysis |
| 6 | Financial Exposure Analysis |
| 7 | Customer Growth Analysis |
| 8 | Estimated Fee Analysis |
| 9 | Views |
| 10 | Stored Procedures |
| 11 | Conclusions |

### SQL Techniques

- BULK INSERT and staging tables
- Data cleaning and type conversion
- CASE statements
- Aggregate functions
- GROUP BY and HAVING
- Subqueries and CTEs
- Window functions (ROW_NUMBER, DENSE_RANK, LAG and rolling totals)
- Views
- Stored procedures

### Example 1 — Data Validation

```sql
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT client_id) AS distinct_client_ids
FROM dbo.banking;
```

The dataset contains 3,000 records and 2,940 distinct Client IDs.

A separate Record ID was introduced to uniquely identify each row.

### Example 2 — Lending Portfolio

```sql
SELECT
    SUM(bank_loans) AS total_bank_loans,
    SUM(business_lending) AS total_business_lending,
    SUM(credit_card_balance) AS total_credit_card_balance,
    SUM(
        bank_loans
        + business_lending
        + credit_card_balance
    ) AS total_loan_balance
FROM dbo.banking;
```

### Example 3 — Above-Average Bank Loans

```sql
SELECT
    COUNT(*) AS above_average_loan_records
FROM dbo.banking
WHERE bank_loans > (
    SELECT AVG(bank_loans)
    FROM dbo.banking
);
```

This identifies 1,205 records with bank loans above the portfolio average for further investigation.

### Example 4 — Bank Loans Compared with Income

```sql
SELECT
    income_band,
    CAST(AVG(estimated_income) AS DECIMAL(15,2)) AS avg_income,
    CAST(AVG(bank_loans) AS DECIMAL(15,2)) AS avg_bank_loan,
    CAST(AVG(bank_loans) / NULLIF(AVG(estimated_income), 0) AS DECIMAL(6,2)) AS loan_to_income
FROM dbo.banking_clean
GROUP BY income_band
ORDER BY avg_income;
```

| Income Band | Average Income | Average Bank Loan | Loan to Income |
|---|---:|---:|---:|
| Low | $64,689 | $436,410 | 6.75 times |
| Mid | $182,132 | $621,286 | 3.41 times |
| High | $375,405 | $840,951 | 2.24 times |

Low income clients carry the largest bank loans compared with what they earn.

[View SQL Script](sql/p3_Banking_Complete_SQL_analysis.sql)

---

## 4. Power BI and DAX

Power BI was used to develop an interactive dashboard covering lending, deposits, customer segmentation, financial exposure and estimated fees.

### Data Model

- Banking data table
- Dedicated Date Table
- One-to-many relationship using joining dates
- Power Query for data preparation
- DAX for financial KPIs and time intelligence
- DAX Studio for measure inspection and validation

### Key DAX Measures

**Total Client Records**

```dax
Total Client Records =
COUNT(Banking[Record ID])
```

**Total Loan**

```dax
Total Loan =
[Bank Loan Amount]
+ [Business Lending Amount]
+ [Credit Cards Balance]
```

**Total Deposit**

```dax
Total Deposit =
[Total Bank Deposit]
+ [Total Saving Account]
+ [Total Checking Accounts]
+ [Foreign Currency Amount]
```

**Average Bank Loan**

```dax
Avg Bank Loan =
DIVIDE(
    [Bank Loan Amount],
    [Total Client Records]
)
```

**Credit Card Exposure**

```dax
Credit Card Exposure % =
DIVIDE(
    [Credit Cards Balance],
    [Total Loan]
)
```

**Estimated Total Fees**

```dax
Estimated Total Fees =
SUMX(
    Banking,
    [Total Loan] * Banking[Processing fees]
)
```

[View Power BI Project](powerbi/)

---

## 5. Power BI Dashboard

### 5.1 Home — Portfolio Overview

![Home Dashboard](corrected_dashboard/01_home.png.png)

Provides an overview of the banking portfolio, including customer demographics, income groups, loyalty classifications and financial KPIs.

**Business Insight:** Personal banking and middle-income records represent the largest segments, making them important areas for customer relationship management.

---

### 5.2 Loan Analysis

![Loan Analysis](corrected_dashboard/02_loan_analysis.png.png)

Examines lending balances across banking relationships, income groups, occupations and nationalities.

**Business Insight:** Business lending accounts for 59.31% of combined lending exposure, making commercial lending the largest area for further exposure monitoring.

---

### 5.3 Deposit Analysis

![Deposit Analysis](corrected_dashboard/03_deposit_analysis.png.png)

Examines bank deposits, savings accounts, checking accounts and foreign currency balances across customer segments.

**Business Insight:** Understanding deposit concentration helps management identify important customer segments and investigate deposit retention opportunities.

---

### 5.4 Deposit Analysis — Extended

![Deposit Analysis 2](corrected_dashboard/04_deposit_analysis_2.png.png)

Explores deposit balances by loyalty classification, age and customer engagement.

**Business Insight:** Jade is the largest loyalty segment by combined deposit balance, making it an important group for relationship management.

---

### 5.5 Risk and Exposure Analysis

![Risk Analysis](corrected_dashboard/05_risk_analysis.png.png)

Identifies financial exposure indicators requiring further investigation.

| Exposure Indicator | Records |
|---|---:|
| Above-Average Bank Loans | 1,205 |
| Bank Loans Exceeding Bank Deposits | 1,506 |
| Low Income and Above-Average Bank Loans | 269 |

**Business Insight:** These records provide a starting point for further affordability and lending exposure assessments.

These indicators do not predict loan defaults.

**Note:** The headline cards compare each loan with the average for the whole portfolio. The engagement and nationality charts compare each loan with the average of its own group, so their totals differ slightly from the cards (1,208 against 1,205, and 270 against 269).

---

### 5.6 Growth Analysis

![Growth Analysis](corrected_dashboard/06_growth_analysis.png.png)

Displays cumulative client records, joining-year growth and average financial balances across acquisition cohorts.

**Business Insight:** The number of joining records increased from 187 in 2019 to 248 in 2020, an increase of 32.62%.

Financial balances grouped by joining year represent customer cohorts, not historical balance growth.

---

### 5.7 Growth Analysis — Extended

![Growth Analysis 2](corrected_dashboard/07_growth_analysis_2.png.png)

Examines customer acquisition and engagement across income, age and loyalty classifications.

| Income Group | Records |
|---|---:|
| Low | 1,027 |
| Middle | 1,517 |
| High | 456 |

**Business Insight:** Middle-income records account for approximately 50.6% of the portfolio.

---

### 5.8 Revenue and Profitability Analysis

![Revenue Analysis](corrected_dashboard/08_revenue_profitability.png.png)

Examines estimated processing fees across banking relationships, income groups and fee classifications.

| Metric | Result |
|---|---:|
| Estimated Total Fees | $158.19M |
| Average Estimated Fee per Record | $52,731 |
| Estimated Fee-to-Loan Ratio | 3.61% |

**Business Insight:** Fee classification and lending balances help identify segments with the largest estimated commercial contribution.

Estimated fees are not actual revenue or net profit.

---

### 5.9 Executive Summary

![Executive Summary](corrected_dashboard/09_summary.png.png)

Consolidates the most important financial and customer metrics into a management dashboard.

| Lending Component | Portfolio Share |
|---|---:|
| Business Lending | 59.31% |
| Bank Loans | 40.47% |
| Credit Card Balances | 0.22% |

**Business Insight:** Management can monitor lending concentration, deposit balances, customer engagement and estimated fees from a single page.

---

## 6. Python Exploratory Data Analysis

Python was used to support SQL and Power BI through statistical exploration.

### Analysis Performed

- Data type and missing value checks
- Income band creation
- Customer segmentation
- Distribution analysis
- Correlation analysis
- Regression visualisations

### Key Findings

- Bank loan and business lending distributions are positively skewed.
- Bank deposits and checking accounts have a strong positive correlation.
- Age and superannuation savings show negligible linear correlation.
- Larger lending balances contribute disproportionately to total exposure.

[View Python Notebook](python/)

---

## 7. Business Recommendations

| Finding | Recommendation |
|---|---|
| Business lending dominates exposure | Investigate commercial lending concentration and repayment performance. |
| 269 records have low income and above-average bank loans, worth $244.6M | Conduct affordability assessments on these records first. |
| Lending is higher than deposits in every banking relationship | Grow deposits, starting with Premium, which has the highest ratio (1.19). |
| Personal and Jade are major customer segments | Investigate retention and relationship development opportunities. |
| Estimated fees vary across segments | Review actual fee income and product suitability. |
| 59 Client IDs are shared by different people | Improve customer identification and data governance. |
| 39 records show an age of 17 and hold $21.9M in bank loans | Check that these ages are correct. |
| Historical financial snapshots are unavailable | Collect dated balance data for genuine financial growth analysis. |

### Data Quality and Assumptions

- The dataset contains 3,000 records and 2,940 distinct Client IDs.
- There are 59 repeated Client IDs across 119 records. The names differ under the same ID, so the records were kept.
- There are no joining dates in 1997 or 1998.
- Combined lending assumes that bank loans, business lending and credit card balances are separate.
- Combined deposits assume that bank deposits, savings, checking and foreign currency balances are separate.
- A row-level deposit comparison was performed, but it does not conclusively establish whether deposit components overlap.
- Processing fee rates of 1%, 3% and 5% are analytical assumptions.
- Engagement days are calculated as of 31 December 2021.
- Joining dates represent customer acquisition cohorts, not historical financial reporting dates.
- Exposure indicators are descriptive and do not predict default.

The SQL script runs from start to finish in SQL Server. Core figures were also recalculated against the source dataset.

---

## 8. Conclusion

This project demonstrates how SQL, Python and Power BI can transform banking data into practical business intelligence.

The analysis provides management with greater visibility into:

- Lending exposure
- Deposit concentration
- Customer segmentation
- Customer acquisition
- Financial exposure indicators
- Estimated commercial performance

The resulting dashboard supports informed business decisions while documenting the limitations of the available data.

---

## Project Files

| Component | Link |
|---|---|
| Dataset | [Banking.csv](Banking.csv) |
| SQL Analysis | [SQL Script](sql/p3_Banking_Complete_SQL_analysis.sql) |
| Python Analysis | [Python Notebook](python/) |
| Power BI | [Dashboard](powerbi/) |
| Business Report | [Word Report](reports/Banking_Analytics_Report.docx) |
| Screenshots | [Dashboard Gallery](corrected_dashboard/) |

---

**Shah Tahsin**

Business & Data Analyst

[GitHub Profile](https://github.com/shababtahsin)
