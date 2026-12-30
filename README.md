# GCP Real-Time Mobility Intelligence & BigQuery Analytics Platform

## 1. Project Overview

The **GCP Real-Time Mobility Intelligence & BigQuery Analytics Platform** is a cloud-based data engineering project designed to process, manage, and analyze mobility and ride-hailing data.

The project focuses on building a data platform that can handle trip information, GPS events, vehicle details, driver information, payments, and real-time trip lifecycle events.

The solution demonstrates how Google Cloud Platform (GCP) and BigQuery can support data ingestion, data warehousing, event processing, data quality, security, and analytical reporting.

## 2. Project Objectives

- Build a structured cloud data engineering architecture.
- Ingest mobility and transportation datasets.
- Organize data into Raw, Refined, and Mart layers.
- Process and analyze trip lifecycle events.
- Handle duplicate, late-arriving, and invalid events.
- Design efficient BigQuery tables using partitioning and clustering.
- Implement data quality and reconciliation checks.
- Apply security and governance principles.
- Generate useful mobility and operational insights.

## 3. Technology Stack

| Technology | Purpose |
|---|---|
| Google Cloud Platform (GCP) | Cloud data engineering environment |
| Google BigQuery | Data warehouse and SQL analytics |
| SQL | Data transformation and lifecycle processing |
| Google Cloud Storage | Cloud storage architecture |
| Git and GitHub | Version control and team collaboration |
| CSV and JSON | Source data formats |

## 4. Overall Architecture

The project follows a layered data engineering architecture.

**Data Sources → Raw Layer → Refined Layer → Mart Layer → Analytics**

### Raw Layer
- Stores source mobility datasets.
- Maintains original records for processing.
- Includes trip, driver, vehicle, GPS, payment, incident, and streaming event data.

### Refined Layer
- Performs data cleaning and validation.
- Handles duplicate records.
- Processes trip lifecycle events.
- Maintains ingestion metadata and processing audit information.

### Mart Layer
- Provides structured, analytics-ready datasets.
- Supports reporting and business intelligence queries.
- Organizes processed information for mobility analysis.

## 5. Team Contributions

The project was developed collaboratively, with different team members handling different engineering responsibilities.

| Workstream | Contribution |
|---|---|
| Architecture and system design | Overall cloud architecture and data flow design |
| Data ingestion and processing | Source data handling and processing workflows |
| Data quality and reconciliation | Validation, error identification, and reconciliation |
| Security and governance | Access control, data protection, and governance design |
| BigQuery warehouse design | Raw, Refined, and Mart warehouse architecture |
| Event and trip lifecycle processing | Event ordering, trip-state reconstruction, and operational metrics |
| Analytics and reporting | Analytical datasets and mobility insights |

Individual contributions are organized in their respective project folders and supporting evidence.

## 6. Mission C – BigQuery Warehouse Design

**Individual contribution: Mission C**

Designed and implemented the BigQuery warehouse structure.

### Key implementations

- Created Raw, Refined, and Mart datasets.
- Loaded source datasets into BigQuery.
- Created refined trip tables with ingestion metadata.
- Implemented partitioning using booking dates.
- Applied clustering using vehicle and pickup-zone fields.
- Performed data profiling and duplicate checks.
- Implemented deduplication using `ROW_NUMBER()`.
- Created rejected-events and processing-run audit tables.
- Designed an incremental update and deduplication workflow.

### Data profiling results

| Metric | Result |
|---|---:|
| Total trips | 25,000 |
| Unique trip IDs | 25,000 |
| Duplicate trip IDs | 0 |
| Missing trip IDs | 0 |
| Negative fares | 0 |

### Warehouse design

- **Grain:** One record per trip.
- **Business key:** `trip_id`.
- **Partitioning:** Booking date.
- **Clustering:** `vehicle_id`, `pickup_zone`.

## 7. Mission D – Event and Trip Lifecycle Processing

**Individual contribution: Mission D**

Implemented SQL-based trip lifecycle reconstruction using streaming event data.

### Supported event types

- BOOKED
- DRIVER_ASSIGNED
- ARRIVED
- STARTED
- COMPLETED
- CANCELLED

### Key implementations

- Reconstructed the latest trip state using SQL window functions.
- Used event timestamps and source sequence numbers for deterministic ordering.
- Prevented older events from replacing newer trip states.
- Created trip lifecycle and trip metrics tables.
- Calculated trip duration and booking-to-driver-arrival wait time.
- Identified cancellation stages.
- Calculated sample-window vehicle utilization.
- Flagged invalid trip sequences.
- Generated five-minute service-zone demand aggregations.
- Demonstrated late-event correction through a controlled backfill.

### Lifecycle validation results

| Trip ID | Final State |
|---|---|
| TRIP00001 | COMPLETED |
| TRIP00002 | CANCELLED |
| TRIP00003 | COMPLETED |
| TRIP00004 | CANCELLED |
| TRIP00005 | COMPLETED |

The controlled stale-event test confirmed that an older event did not overwrite the latest completed trip state.

## 8. Data Quality and Validation

The project includes data quality and validation practices such as:

- Duplicate identification.
- Missing-value checks.
- Invalid fare checks.
- Trip ID validation.
- Event ordering validation.
- Invalid lifecycle sequence detection.
- Processing audit records.
- Controlled late-event correction.

## 9. Security and Governance

The project includes a security and governance workstream covering access management and data protection principles.

Key design considerations include:

- Role-based access control.
- Separation of ingestion, transformation, and analytics responsibilities.
- Restricted access to sensitive attributes.
- Controlled access to analytical datasets.
- Data governance and responsible data handling.

Refer to the `Security_Governance/` directory for the team's supporting implementation and documentation.

## 10. Repository Structure

```text
GCP-Real-Time-Mobility-Intelligence/
│
├── Architecture/
│
├── Security_Governance/
│
├── Mission_C_SQL/
│   └── mission_c_warehouse_design.sql
│
├── Mission_D_SQL/
│   └── mission_d_event_lifecycle.sql
│
├── GCP_Evidence/
│   └── Mission C Big Query Warehouse Design.pdf
│
└── PAYMENT RECONCILIATION & DATA QUALITY AND BIGQUERY ANALYTICS.pdf
```

## 11. Implementation Limitations

The project was developed using the available GCP BigQuery Sandbox environment.

Some advanced operations, including actual BigQuery DML-based MERGE execution, were restricted by the Sandbox environment.

Where cloud execution was restricted, controlled SQL-based rebuild and simulation approaches were used to demonstrate the intended processing logic.

The late-event correction and backfill demonstrate the processing approach; they should not be interpreted as a continuously deployed production streaming service.

## 12. Learning Outcomes

Through this project, the team gained practical experience in:

- Google Cloud data engineering concepts.
- BigQuery warehouse architecture.
- SQL-based data transformation.
- Data partitioning and clustering.
- Data quality and reconciliation.
- Event-driven data processing.
- Trip lifecycle reconstruction.
- Window functions and deterministic ordering.
- Security and governance principles.
- GitHub collaboration and project documentation.

## 13. Conclusion

The GCP Real-Time Mobility Intelligence project demonstrates an end-to-end approach to designing a mobility data engineering platform using Google Cloud and BigQuery.

By combining cloud data architecture, data quality, warehouse design, lifecycle processing, security, and analytics, the project provides a practical foundation for understanding how mobility data can be processed and transformed into meaningful operational insights.

---

**Project Type:** Team Data Engineering Hackathon Project  
**Cloud Platform:** Google Cloud Platform  
**Data Warehouse:** Google BigQuery  
**Version Control:** GitHub
