# Data Analytics Portfolio | Samyak Jain

I’m pursuing an MCA and building my skills as a data analyst. These six projects show how I use SQL, Python, Excel and Power BI to investigate business questions, check data quality and communicate findings.

## Projects

| Project | Focus | Tools | Link |
|---|---|---|---|
| 01 · Amazon SQL Analysis | E-commerce sales and order patterns | SQL | [View Amazon analysis](./01-Amazon-SQL-Analysis/) |
| 02 · Swiggy SQL Analytics | Food delivery orders and customer behaviour | SQL | [View Swiggy analysis](./02-Swiggy-SQL-Analytics/) |
| 03 · Tata Power EV Analytics | Electric vehicle trends and dashboard reporting | Excel | [View EV analysis](./03-Tata-Power-EV-Analytics/) |
| 04 · Apollo Hospital Appointment Analysis | Appointment no-shows, revenue and patient experience | Python, pandas, NumPy, Matplotlib, Seaborn | [View Apollo analysis](./04-Apollo-Hospital-Appointment-Analysis/) |
| 05 · Olympic Insights | Olympic performance and medal trends | Power BI | [View Olympic report](./05-Olympic-Insights-Power-BI/) |
| 06 · Goldman Sachs Loan Analytics Capstone | Loan performance, borrower risk and portfolio monitoring | SQL, Python, Power BI | [View capstone](./06-Goldman-Sachs-Loan-Analytics/) |

## Selected findings

### Apollo Hospital Appointment Analysis

Across 72,652 eligible appointments, the no-show rate was **15.94%**. It was **30.16%** for appointments without reminders and **11.41%** for those with SMS, WhatsApp and a call. I recommend testing the reminder strategy before attributing the difference to reminders alone.

### Goldman Sachs Loan Analytics Capstone

Of 270,299 loans in this case study, 94,224 had a recorded final outcome. Among those resolved loans, **18.96%** were charged off or in default. The rate was **31.43%** for 60-month loans and **15.02%** for 36-month loans. I recommend reviewing repayment term alongside credit grade and payment burden.

[Read the leadership report](./06-Goldman-Sachs-Loan-Analytics/Loan_Portfolio_Leadership_Report.pdf) · [View the Python analysis summary](./06-Goldman-Sachs-Loan-Analytics/Loan_EDA_Summary.pdf)

## Technical skills

- **SQL** — Joins, CTEs, subqueries, window functions and aggregations
- **Python** — Data preparation and exploratory analysis with pandas and NumPy, visualisation with Matplotlib and Seaborn
- **Excel** — Advanced formulas, PivotTables, Power Query and dashboards
- **Power BI** — Data modelling, DAX and interactive dashboards
- **Statistics** — Descriptive statistics, group comparisons and correlation analysis

## How I approach analysis

I check for missing values and duplicate records, define which rows belong in each metric and compare results across groups. I use charts and reports to explain the findings, identify limitations and recommend what to investigate next.

## Data availability

The loan capstone excludes large processed files and borrower-level CSVs. You can review the reports and Python code without those files. To rerun the full workflow, see the [capstone README](./06-Goldman-Sachs-Loan-Analytics/README.md) for the required datasets and setup instructions.
