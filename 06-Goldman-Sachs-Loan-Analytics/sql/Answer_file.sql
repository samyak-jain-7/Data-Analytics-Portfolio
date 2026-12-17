-- SELECT * FROM loan_count_by_year;
-- SELECT * FROM loan_with_region;
## Cleaning
# removing months from term
-- START TRANSACTION;
-- SET SQL_SAFE_UPDATES = 0;
-- ALTER TABLE loan ADD COLUMN term_months INT;
-- UPDATE loan SET term_months = CAST(TRIM(REPLACE(term, 'months', '')) AS UNSIGNED);
-- SELECT term, term_months, COUNT(*)
-- FROM loan
-- GROUP BY term, term_months;
-- COMMIT;

# Changing types in loan table
--  START TRANSACTION;
-- SET SQL_SAFE_UPDATES = 0;
-- ALTER TABLE loan ADD COLUMN loan_type VARCHAR(20);
-- UPDATE loan SET loan_type = CASE 
-- WHEN UPPER(type) = 'INDIVIDUAL' THEN 'Individual'
-- WHEN UPPER(type) IN ('JOINT APP' , 'JOINT') THEN 'Joint'
-- WHEN UPPER(type) = 'DIRECT_PAY' THEN 'Direct Pay'
-- ELSE 'Unknown' END;
-- COMMIT;

# changed data type of issue_year to int
-- ALTER TABLE loan MODIFY COLUMN  issue_year INT;
-- DESCRIBE loan;
-- SELECT issue_year, COUNT(*) FROM loan GROUP BY issue_year ORDER BY issue_year;

# changed issue_d format
-- ALTER TABLE loan ADD COLUMN issue_dt DATE;
-- START TRANSACTION;
-- SET SQL_SAFE_UPDATES = 0;
-- UPDATE loan SET issue_dt = STR_TO_DATE(CONCAT('01-', issue_d), '%d-%b-%y');
-- COMMIT;


## Q1. Customer demographics by region. For each region, return the number of unique customers, their average annual income, 
## and the share of their loans graded A–B (prime) and E–G (sub-prime). Rank the regions by prime share. 
-- SELECT SR.region, COUNT(DISTINCT C.customer_id) AS Unique_Cx_Count, ROUND(AVG(C.annual_inc),0) Avg_annual_income, 
-- ROUND(SUM(CASE WHEN grade IN ('A', 'B') THEN 1 ELSE 0 END) * 100 / COUNT(*),2) AS Prime,
-- ROUND(SUM(CASE WHEN grade IN ('E', 'F', 'G') THEN 1 ELSE 0 END) * 100 / COUNT(*),2) AS Sub_Prime, 
-- RANK() OVER(ORDER BY ROUND(SUM(CASE WHEN grade IN ('A', 'B') THEN 1 ELSE 0 END) * 100 / COUNT(*),2) DESC) AS Ranking
-- FROM  loan AS L
-- JOIN customer AS C ON L.customer_id = C.customer_id
-- JOIN state_region AS SR ON L.state = SR.state
-- GROUP BY SR.region

## Q2.Portfolio health. Return the count and percentage of loans in each loan_status.  
-- SELECT loan_status, COUNT(*) AS loan_count, ROUND(COUNT(*) * 100/SUM(COUNT(*)) OVER(),2) AS PCT
-- FROM loan
-- GROUP BY loan_status;
##  Part B: Then calculate the bad-loan rate on all loans and on resolved loans, and explain in one line why the two numbers differ.
-- SELECT
--     SUM(loan_status IN ('Charged Off', 'Default'))               AS bad_loans,
--     SUM(loan_status IN ('Fully Paid', 'Charged Off', 'Default')) AS resolved_loans,
--     COUNT(*)                                                     AS all_loans,
--     ROUND(SUM(loan_status IN ('Charged Off', 'Default')) * 100 / COUNT(*), 2)
--         AS bad_rate_all_loans,
--     ROUND(SUM(loan_status IN ('Charged Off', 'Default')) * 100
--           / SUM(loan_status IN ('Fully Paid', 'Charged Off', 'Default')), 2)
--         AS bad_rate_resolved
-- FROM loan;

## Q3. High-risk loan identification. Flag each loan as High, Medium or Low risk using a CASE rule that combines grade (E–G), income (bottom income band) and loan size (above $20,000) or PTI (above 15%). 
## Return the count, total funded amount and actual bad-loan rate for each flag, to show whether the rule really separates risk. 
-- WITH A  AS (SELECT CASE 
-- WHEN L.grade IN ('E', 'F', 'G') AND C.annual_inc < 45000 AND (L.loan_amount > 20000 OR L.installment * 12 / C.annual_inc > 0.15) THEN 'High'
-- WHEN (L.grade IN ('E', 'F', 'G') AND C.annual_inc < 45000) OR (L.grade IN ('E', 'F', 'G') AND (L.loan_amount > 20000 OR L.installment * 12 / C.annual_inc > 0.15)) OR
-- (C.annual_inc < 45000 AND (L.loan_amount > 20000 OR L.installment * 12 / C.annual_inc > 0.15)) THEN 'Medium'
-- ELSE 'Low' END Risk_List, L.funded_amount, L.loan_status
-- FROM loan AS L
-- JOIN Customer AS C ON C.customer_id = L.customer_id
-- )
-- SELECT Risk_List, COUNT(*) AS loan_count, SUM(funded_amount) AS total_funded, 
-- ROUND(SUM(loan_status IN ('Charged Off', 'Default')) * 100 / SUM(loan_status IN ('Fully Paid', 'Charged Off', 'Default')),2) AS bad_loan_rate
-- FROM A 
-- GROUP BY Risk_List
-- ORDER BY FIELD(Risk_List, 'High', 'Medium', 'Low')

## Q4. Loan performance by state. Among states with at least 500 loans, find the 5 with the lowest bad-loan rate and the 5 with the highest. 
## Compare their average loan amount and average interest rate, and say whether riskier states are being charged more. 
-- WITH A  AS (SELECT state, COUNT(customer_id) AS Total_loans, SUM(loan_status IN ('Charged Off', 'Default')) Total_Bad_Loans, 
-- ROUND(SUM(loan_status IN ('Charged Off', 'Default'))*100/ SUM(loan_status IN ('Fully Paid', 'Charged Off', 'Default')),2) AS Bad_Loan_Rate,
-- ROUND(AVG(loan_amount),2) AVG_loan_amt, ROUND(Avg(int_rate) * 100,2) AS AVG_int
-- FROM loan
-- GROUP BY state
-- HAVING  COUNT(customer_id) >= 500
-- ),
-- B AS (SELECT *, RANK() OVER(ORDER BY Bad_Loan_Rate DESC) AS High, RANK() OVER(ORDER BY Bad_Loan_Rate ASC) AS Low
-- FROM A)
-- SELECT CASE WHEN low <= 5 THEN 'Lowest 5' ELSE 'Highest 5' END Grp,
-- state, Total_loans, Total_Bad_Loans, Bad_Loan_Rate, AVG_loan_amt, AVG_int
-- FROM B
-- WHERE low <=5 or high <=5

## Q5. Yearly loan growth. Return total loans and total funded amount per issue year, with year-over-year growth % from a window function (LAG). 
-- WITH A AS (SELECT issue_year, COUNT(customer_id) AS total_loans, SUM(funded_amount) Total_loan_amt
-- FROM loan
-- GROUP BY issue_year 
-- )
-- SELECT *, LAG(Total_loan_amt) OVER( ORDER BY issue_year) AS prev_year_amt, 
-- ROUND((Total_loan_amt - LAG(Total_loan_amt) OVER( ORDER BY issue_year)) * 100 / LAG(Total_loan_amt) OVER( ORDER BY issue_year),2) AS grth_pct
-- FROM A
-- ORDER BY issue_year ASC;
## Part B: Then find the loan purposes with the fastest growth in funded amount between 2015 and 2019. 
-- WITH A AS (SELECT purpose, SUM(CASE WHEN issue_year = 2015 THEN funded_amount else 0 END) as funded_amount_in_2015, 
-- SUM(CASE WHEN issue_year = 2019 THEN funded_amount else 0 END) as funded_amount_in_2019,
-- ROUND((SUM(CASE WHEN issue_year = 2019 THEN funded_amount else 0 END) - SUM(CASE WHEN issue_year = 2015 THEN funded_amount else 0 END)) *100 / SUM(CASE WHEN issue_year = 2015 THEN funded_amount else 0 END),2) AS grth_pct
-- FROM loan
-- GROUP BY purpose), 
-- B AS(SELECT *, DENSE_RANK() OVER(ORDER BY grth_pct DESC) AS RN
-- FROM A)
-- SELECT purpose, funded_amount_in_2015, funded_amount_in_2019, grth_pct
-- FROM B
-- WHERE RN <= 5;

## Q6. Borrower profile and repayment. Since each customer has only one loan, profile borrowers instead: by home_ownership and by verification_status, return loan count, average loan amount, repayment rate and bad-loan rate. 
## Explain why verified-income borrowers show a higher bad-loan rate than unverified ones. 
### By home ownership
-- SELECT C.home_ownership,  COUNT(L.customer_id) AS Total_loans, ROUND(AVG(L.funded_amount),2) AS Avg_loan_amt, 
-- ROUND(SUM(L.loan_status IN ('Charged Off', 'Default'))*100/ SUM(L.loan_status IN ('Fully Paid', 'Charged Off', 'Default')),2) AS Bad_Loan_Rate,
-- ROUND(SUM(L.loan_status = 'Fully Paid') * 100/SUM(L.loan_status IN ('Fully Paid', 'Charged Off', 'Default')),2) AS Repayment_rate
-- FROM customer AS C
-- JOIN loan AS L ON L.customer_id = C.customer_id
-- GROUP BY C.home_ownership
-- ORDER BY Total_loans DESC;
### By verification status
-- SELECT C.verification_status,  COUNT(L.customer_id) AS Total_loans, ROUND(AVG(L.funded_amount),2) AS Avg_loan_amt, 
-- ROUND(SUM(L.loan_status IN ('Charged Off', 'Default'))*100/ SUM(L.loan_status IN ('Fully Paid', 'Charged Off', 'Default')),2) AS Bad_Loan_Rate,
-- ROUND(SUM(L.loan_status = 'Fully Paid') * 100/SUM(L.loan_status IN ('Fully Paid', 'Charged Off', 'Default')),2) AS Repayment_rate
-- FROM customer AS C
-- JOIN loan AS L ON L.customer_id = C.customer_id
-- GROUP BY C.verification_status
-- ORDER BY Total_loans DESC;

## Q7. Interest rate analysis. Calculate the average interest rate by grade, by purpose and by region. 
## Then put average interest rate next to bad-loan rate for each grade, and say whether pricing rises in line with risk. 
### Region
-- SELECT SR.region,  ROUND(AVG(L.int_rate * 100),2) AS Avg_int_rate
-- FROM loan AS L
-- JOIN state_region AS SR ON SR.state = L.state
-- GROUP BY SR.region
-- ORDER BY Avg_int_rate DESC ;
### purpose
-- SELECT purpose,  ROUND(AVG(int_rate * 100),2) AS Avg_int_rate
-- FROM loan
-- GROUP BY purpose
-- ORDER BY Avg_int_rate DESC ; 
### Grade
-- SELECT grade, ROUND(AVG(int_rate * 100),2) AS Avg_int_rate,  
-- ROUND(SUM(loan_status IN ('Charged Off', 'Default'))*100/ SUM(loan_status IN ('Fully Paid', 'Charged Off', 'Default')),2) AS Bad_Loan_Rate
-- FROM loan
-- GROUP BY grade
-- ORDER BY grade ; 

## Q8. Loan purpose trends. Rank loan purposes by number of loans and by funded amount, with each purpose's bad-loan rate and share of total principal lost. 
## Name the purposes Goldman Sachs should grow and the ones it should tighten. 
-- SELECT purpose, COUNT(customer_id) AS Total_loans, SUM(funded_amount) AS Total_funded_amount,
-- ROUND(SUM(funded_amount) * 100 / SUM(SUM(funded_amount)) OVER(),2) AS share_of_funded_amount,
-- ROUND(SUM(loan_status IN ('Charged Off', 'Default'))*100/ SUM(loan_status IN ('Fully Paid', 'Charged Off', 'Default')),2) AS Bad_Loan_Rate,
-- ROUND(SUM(CASE WHEN loan_status IN ('Charged Off', 'Default') THEN funded_amount ELSE 0 END) * 100/ SUM(SUM(CASE WHEN loan_status IN ('Charged Off', 'Default') THEN funded_amount ELSE 0 END)) OVER(),2) AS principal_share_lost_PCT,
-- RANK() OVER(ORDER BY COUNT(customer_id) DESC) AS rank_by_count, RANK() OVER (ORDER BY SUM(funded_amount) DESC) AS rank_by_amount
-- FROM loan
-- GROUP BY purpose
-- ORDER BY rank_by_count;

## Q9. Income vs default. Group borrowers into the five income bands and return, for each band, loan count, average loan amount, average interest rate, average PTI and bad-loan rate. 
## Describe how risk changes as income rises. 
-- SELECT CASE
-- WHEN C.annual_inc < 45000  THEN '1. Under 45K'
-- WHEN C.annual_inc < 60000  THEN '2. 45K-60K'
-- WHEN C.annual_inc < 75000  THEN '3. 60K-75K'
-- WHEN C.annual_inc < 100000 THEN '4. 75K-100K'
-- ELSE  '5. 100K+'  END  AS Band_tier, 
-- COUNT(L.customer_id) AS Total_loans, ROUND(AVG(L.funded_amount),2) AS Avg_loan_amount, ROUND(AVG(L.int_rate *100),2) AS Avg_int_rate,
-- ROUND(AVG((L.installment * 12 / C.annual_inc) * 100),2) AS Avg_PTI, 
-- ROUND(SUM(L.loan_status IN ('Charged Off', 'Default'))*100/ SUM(L.loan_status IN ('Fully Paid', 'Charged Off', 'Default')),2) AS Bad_Loan_Rate
-- FROM customer AS C
-- JOIN loan AS L ON L.customer_id = C.customer_id
-- GROUP BY Band_tier
-- ORDER BY Band_tier;

## Q10. Delinquent loan monitoring. List every currently delinquent loan (In Grace Period, Late 16–30, Late 31–120), with customer_id, state, grade, loan amount, installment, PTI and status. 
## Rank them within each state by severity (Late 31–120 first) and then by funded amount (DENSE_RANK), and return the top 10 per state plus the total amount at risk by status. 
-- WITH A AS (SELECT L.customer_id, L.state, L.grade, L.funded_amount, L.installment, ROUND((L.installment * 12 / C.annual_inc) * 100,2) AS PTI, L.loan_status,
-- CASE WHEN L.loan_status = 'Late (31-120 days)' THEN 1
-- WHEN L.loan_status = 'Late (16-30 days)' THEN 2
-- ELSE 3 END AS severity
-- FROM loan AS L
-- JOIN customer AS C ON C.customer_id = L.customer_id
-- WHERE L.loan_status IN ('In Grace Period', 'Late (16-30 days)', 'Late (31-120 days)')),
-- B AS (SELECT *, DENSE_RANK() OVER(PARTITION BY state ORDER BY severity, funded_amount DESC) AS state_rank
-- FROM A)
-- SELECT customer_id, state, grade, funded_amount, installment, PTI, loan_status, state_rank
-- FROM B
-- WHERE state_rank <= 10
-- ORDER BY state, state_rank;
## amount at risk by status
-- SELECT loan_status,
--        COUNT(*)           AS delinquent_loans,
--        SUM(funded_amount) AS amount_at_risk
-- FROM loan
-- WHERE loan_status IN ('In Grace Period', 'Late (16-30 days)', 'Late (31-120 days)')
-- GROUP BY loan_status
-- ORDER BY amount_at_risk DESC;




