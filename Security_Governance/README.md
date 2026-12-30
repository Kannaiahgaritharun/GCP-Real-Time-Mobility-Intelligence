# CityPulse Mobility Analytics

## Security, Governance and Cost Optimization

### Contributor
Gorlamandala Nanda Sai

### Implementation
- Google Cloud project configuration
- IAM service accounts and role assignments
- BigQuery Raw, Refined and Mart datasets
- Service account impersonation
- Unauthorized read and write access testing
- Sensitive rider ID hashing
- BigQuery query optimization
- Environment variable credential management

### Performance Results
- Before optimization: 1.53 MB processed
- After optimization: 78.12 KB processed
- Execution time before: 299 ms
- Execution time after: 185 ms
- Bytes billed: 10 MB for both queries

### Limitation
Google Secret Manager requires active billing.
Environment variables were demonstrated as an alternative.
