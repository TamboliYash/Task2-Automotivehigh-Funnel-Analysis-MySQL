# Automotivehigh – Funnel Analysis Using MySQL

## Project Overview
This project analyses the customer journey for a multi-brand automotive service centre using MySQL. It examines how customers move from initial enquiry to purchase and identifies conversion drop-offs across different stages.

## Objectives
- Analyse the customer enquiry-to-purchase funnel.
- Identify customer drop-offs at each stage.
- Compare conversion performance by region and customer type.
- Analyse monthly funnel and cohort trends.
- Perform database quality checks.
- Develop data-driven business recommendations.

## Tools & Technologies
- MySQL 8.0
- MySQL Workbench
- SQL

## Database Tables
- `customers`
- `vehicles`
- `enquiries`
- `funnel_events`
- `service_orders`

## Analysis Performed
1. Funnel analysis and stage-wise drop-offs.
2. Customer-type and regional segmentation.
3. Cross-segment conversion analysis.
4. Monthly cohort trend analysis.
5. Data quality validation.

## SQL Concepts Used
- SELECT, WHERE, GROUP BY, ORDER BY
- JOINs
- Common Table Expressions (CTEs)
- Aggregate functions
- CASE statements
- Window functions
- Data quality checks

## Project Structure

```text
Repository/
│
├── README.md
│
├── Automotivehigh_MySQL/
│   ├── 00_create_schema_mysql.sql
│   ├── 01_funnel_analysis_mysql.sql
│   ├── 02_segment_comparison_mysql.sql
│   ├── 03_cross_segment_mysql.sql
│   ├── 04_monthly_cohort_trend_mysql.sql
│   ├── 05_data_quality_checks_mysql.sql
│   │
│   ├── Documentation/
│   │   ├── 01_Overall_Funnel_Analysis.md
│   │   ├── 02_Segment_Comparison.md
│   │   ├── 03_Cross_Segment_Analysis.md
│   │   ├── 04_Monthly_Cohort_Analysis.md
│   │   ├── 05_Data_Quality_Analysis.md
│   │   └── Final_Business_Recommendations.md
│   │
│   └── Output/
│       ├── automotive_sql_results.pdf
│       └── automotivehigh_erd.png
│
└── Output/
    ├── 01_funnel_analysis_results.csv
    ├── 02_segment_comparison_results.csv
    ├── 03_cross_segment_results.csv
    ├── 04_monthly_cohort_results.csv
    └── 05_data_quality_results.csv
```

## Dataset Note
The dataset used in this project is synthetic and intended for learning and demonstration. The results should not be interpreted as actual Automotivehigh business performance.

## Key Deliverables
- SQL scripts for database creation and analysis.
- Database ER diagram.
- PDF containing SQL results.
- CSV exports of all five query result grids.
- Detailed query analysis documentation.
- Final business recommendations.

## Author
**Yash Tamboli**

B.Tech – Computer Science and Engineering
