# Query 05: Data Quality Analysis

## Objective
To validate the consistency and reliability of the Automotivehigh dataset by checking for missing relationships, unmatched purchase records and duplicate identifiers.

## 1. Data Quality Check Results

| Validation Check | Result | Status |
|---|---:|---|
| Purchase events without service orders | 0 | Passed |
| Service orders without paid purchase events | 0 | Passed |
| Enquiries missing enquiry events | 0 | Passed |
| Duplicate enquiry IDs | 0 | Passed |
| Duplicate customer IDs | 0 | Passed |

## 2. Key Findings

### Purchase Event Validation
No purchase events were found without corresponding service orders.

### Service Order Validation
No service orders were found without corresponding paid purchase events.

### Enquiry Event Validation
All enquiries had corresponding enquiry events.

### Duplicate Identifier Validation
No duplicate enquiry IDs or customer IDs were detected in the checks performed.

## 3. Business Recommendations

1. Continue performing regular data validation checks.
2. Maintain unique identifiers for customers and enquiries.
3. Validate relationships between purchase events and service orders.
4. Monitor missing or unmatched records during future data imports.
5. Extend validation to other fields such as missing values, invalid dates and inconsistent categories.

## Conclusion

The Automotivehigh dataset passed all five specified data quality checks. No unmatched purchase records, missing enquiry events or duplicate customer and enquiry identifiers were detected. These results indicate consistency in the areas tested, although additional validation may be required to assess overall dataset quality.
