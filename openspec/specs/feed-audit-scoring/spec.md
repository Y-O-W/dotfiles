# feed-audit-scoring Specification

## Purpose

Sets how the findings of a feed audit are matched to Merchant Center issue reports by product id.

## Requirements

### Requirement: Product ids are matched whole
Scoring SHALL treat each audited product id as one value, whatever spaces, commas or quotes it
contains.

#### Scenario: Ids with spaces, commas and quotes
- **WHEN** the audit and a report both list `AB 123`, `CD,4` and `12"`
- **THEN** all three count as audited products and none as missing from the audit
