# Query guide and business answers

1. `01_funnel_analysis.sql`: Groups by both region and customer type. Counts leads reaching each sequential stage. It uses `LAG()` to get the previous-stage volume, computes `drop_off_count`, stage conversion and conversion relative to enquiries. Business answer: where do leads stop progressing, and do drop-offs vary by geography/customer type?

2. `02_segment_comparison.sql`: Uses joins already consolidated in `v_enquiry_funnel`, CTEs and `RANK()` to compare region and customer type separately. It reports enquiries, appointments, check-ins, inspections, quotes, purchases, stage conversion rates, total paid revenue, average order value and average days to paid purchase. Business answer: which segments convert best and contribute the most revenue?

3. `03_cross_segment.sql`: Combines region and customer type to identify interactions hidden by single-dimension rollups. Business answer: is a customer type performing differently in a particular region?

4. `04_monthly_cohort_trend.sql`: Groups by enquiry month, region and customer type; `LAG()` compares conversion with the prior observed month. Business answer: are segment-level enquiry cohorts improving or declining over time?

5. `05_data_quality_checks.sql`: Checks missing enquiry events, paid orders without purchase events, purchase events without orders and duplicate keys. Business answer: can management trust the event trail used for the funnel?
