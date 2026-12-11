# Automotivehigh – Final Business Insights and Recommendations

## 1. Project Overview

This project analyses the sales funnel performance of Automotivehigh using MySQL. The analysis focuses on customer behaviour, regional performance, customer segmentation, monthly conversion trends and data quality.

The dataset contains 10,000 customers, 10,000 vehicles, 10,000 enquiries, 36,445 funnel events and 2,547 service orders.

Five SQL analyses were performed to identify business opportunities and areas requiring improvement.

## 2. Major Business Findings

### 2.1 Overall Funnel Analysis

- West Individual recorded the highest absolute appointment-booking drop-off, with 629 customers.
- Individual customers experienced considerable drop-offs at the paid-purchase stage.
- North Individual had the lowest quotation-to-purchase conversion rate at 48.35%.
- East Individual had the lowest overall enquiry-to-purchase conversion rate at 18.13%.
- South Fleet demonstrated strong progression through the earlier sales funnel stages.

### 2.2 Customer Segment Comparison

- Fleet customers achieved the highest conversion rate of 36.74%.
- Corporate customers achieved a conversion rate of 30.36%.
- Individual customers had the lowest conversion rate of 22.10%, despite generating the highest enquiry volume.

### 2.3 Regional Performance

- South achieved the highest regional conversion rate of 28.88%.
- West generated the highest number of enquiries and purchases.
- East recorded the lowest regional conversion rate of 20.27%.

### 2.4 Cross-Segment Analysis

- Best-performing combination: South Fleet, with 41.89% conversion.
- Lowest-performing combination: East Individual, with 18.13% conversion.
- The difference between these conversion rates was 23.76 percentage points.

### 2.5 Monthly Cohort Analysis

- West Corporate recorded the highest observed monthly segment conversion rate of 66.67% in October 2026.
- East Corporate recorded the lowest observed monthly segment conversion rate of 6.25% in September 2026.
- Fleet conversion performance varied across months and regions.
- The analysis covered January to November 2026.

### 2.6 Data Quality Analysis

All five specified validation checks passed:

- No purchase events without service orders.
- No service orders without paid purchase events.
- No enquiries missing enquiry events.
- No duplicate enquiry IDs.
- No duplicate customer IDs.

## 3. Business Recommendations

### Recommendation 1: Improve Individual Customer Conversion

Individual customers generate the largest enquiry volume but have a lower conversion rate. Automotivehigh should improve customer engagement, enquiry follow-ups and appointment-booking support.

### Recommendation 2: Improve East Region Performance

East recorded the lowest regional conversion rate. The company should investigate regional sales processes, customer requirements, pricing concerns and follow-up practices.

### Recommendation 3: Learn from Fleet Customers

Fleet customers achieved the highest overall customer-type conversion rate. Automotivehigh should examine successful Fleet sales practices and identify opportunities to apply them to other customer segments.

### Recommendation 4: Improve Appointment Booking

The West Individual segment recorded the largest appointment-booking drop-off. The company should investigate appointment availability, response times and customer follow-up effectiveness.

### Recommendation 5: Improve Quotation-to-Purchase Conversion

The company should follow up with customers after quotations are shared, understand purchase objections and provide appropriate assistance.

### Recommendation 6: Monitor Monthly Performance

Automotivehigh should regularly monitor regional and customer-type conversion rates to identify declining performance and improvement opportunities.

### Recommendation 7: Maintain Data Quality

Continue regular validation of customer, enquiry, purchase-event and service-order records. Additional checks should cover missing values, invalid dates and inconsistent categories.

## 4. Overall Conclusion

The Automotivehigh Funnel Analysis project identified important differences in sales conversion across customer types, geographical regions and monthly periods.

Fleet customers demonstrated stronger conversion performance, while Individual customers generated the highest enquiry volume but had comparatively lower conversion rates. South was the strongest region in terms of conversion, whereas East required further investigation.

The analysis also confirmed that all five specified data quality checks passed.

By improving Individual customer engagement, investigating regional performance gaps, strengthening quotation follow-ups and monitoring sales funnel performance, Automotivehigh can identify opportunities to improve its sales conversion process.

## 5. Tools and Technologies Used

- MySQL
- MySQL Workbench
- SQL
- Git and GitHub

**Project:** Automotivehigh Funnel Analysis using MySQL

**Analysis Period:** January–November 2026
