# Serverless Aviation ETL Pipeline: Architectural Deep Dive

This documentation provides a comprehensive technical overview of the automated, cloud-native Extract, Transform, Load (ETL) pipeline designed to ingest, process, and analyze real-time aviation dynamics for regional transport hubs in Germany.

## 🏢 System Architecture Blueprint

The pipeline is built entirely on Google Cloud Platform (GCP) using a decoupled, serverless microservices model designed for high availability, zero continuous compute costs, and automated execution.

[Cloud Scheduler] (Daily Cron Trigger)
│
▼ (Secure HTTP POST)
[Cloud Functions] (Stateless Python 3.10 Container)
│
├───► [Extraction Layer] ──► AerodataBox API / BeautifulSoup Web Scraping
│                                  │
│                                  ▼ (Raw JSON / Unstructured HTML)
├───► [Transformation Layer] ─► Pandas Data Engine (Deduplication & Casting)
│                                  │
│                                  ▼ (Cleaned DataFrames)
└───► [Loading Layer] ───────► SQLAlchemy Connection Pool
│
▼ (Secure TCP Stream)
[Cloud SQL] (Hosted MySQL 8.0 Instance)
│
▼ (Live Logical Connection)
[Tableau Dashboard]


### Infrastructure Components & Execution Flow

1. **Orchestration Layer (Google Cloud Scheduler):** Functions as a serverless cron daemon. Configured with the cron expression `0 8 * * *`, it dispatches an authenticated HTTP POST request daily at 08:00 AM to trigger the compute layer.
2. **Compute Layer (Google Cloud Functions):** A stateless execution environment that spins up an on-demand container running Python 3.10. It isolates external API authentication tokens via secure local runtime environment variables (`SQL_PASSWORD`).
3. **Data Processing Engine (Pandas & SQLAlchemy):** Parses multi-layered nested JSON payloads from the AerodataBox API, flattens relational dimensions, standardizes data types, and streams data into the warehouse.
4. **Storage Layer (Google Cloud SQL):** A fully managed relational MySQL 8.0 database instance executing a highly normalized schema with strict constraint enforcement.

---

## 🧬 Relational Schema & Data Integrity

To minimize storage inflation, maximize query execution speeds, and optimize downstream BI data source performance, the database employs a **Junction/Bridge Table Pattern** to handle many-to-many relationships between municipal data and aviation hubs.

### Normalized Layout

* **`cities` Table:** Master dimensional metadata populated via web scraping (BeautifulSoup), storing static municipality markers (`city_id`, `population`, `latitude`, `longitude`).
* **`airports` Table:** Infrastructure metadata tracking unique international keys (`icao`, `iata`, `airport_name`).
* **`cities_airports` Table:** The structural junction bridge resolving many-to-many relationships using matching composite foreign keys.
* **`flights` Table:** The high-volume transactional ledger tracking active inbound operational traffic (`flight_number`, `scheduled_arrival_time`, `status`).

### Idempotency and Deduplication Engineering
To ensure the pipeline is completely **idempotent** (safe to run multiple times within the same interval without corrupting, duplicating, or bloating records), data validation is handled across two layers:
1. **In-Memory Filtering:** Pandas applies a strict `.drop_duplicates(subset=['flight_number', 'scheduled_arrival_time'])` rule on current ingestion batches.
2. **Database Engine Safeguards:** The `flights` table enforces data integrity at the physical storage engine layer by binding the data layout to a **Composite Primary Key** over `(flight_number, scheduled_arrival_time)`.

---

## 🛡️ Defensive Engineering: Mock Fallback Framework

A major constraint encountered during development involves third-party data access tier limits. The standard API basic subscription tier restricts live arrivals data extraction on dominant transit hubs (e.g., Frankfurt and Düsseldorf), returning empty data payloads (`[]`).

To prevent silent fatal failures or pipeline crashes, the application integrates an automated **Defensive Architecture Pattern**:

```python
if not flights_data:
    print("💡 Target hubs restricted on basic tier. Activating mock framework.")
    flights_data = generate_mock_data(icao_list)
    data_source = "Mock Framework"
else:
    data_source = "Live AerodataBox API"
Graceful Degradation: When an empty data state is intercepted, the pipeline diverts the workflow into an integrated synthesis module that generates structurally identical, non-empty datasets for the blocked hubs.

Data Lineage Auditing: Every record is injected with a metadata origin tag indicating whether the data point came from the Live API or the Mock Framework. This allows for explicit logging trails while keeping table connections, relational keys, and the downstream Tableau visualizations fully active and testable.

📊 Business Intelligence & Analytical Output
The storage cluster connects directly to Tableau Desktop/Cloud over an encrypted database driver link. By utilizing Tableau’s logical modeling layer (Noodles), the normalized tables are tracked seamlessly without introducing physical join row-duplication.

The final operational dashboard surfaces core metrics including:

Hourly Traffic Density Distributions: Pinpointing operational peak arrival waves across hubs to assist with regional transit and logistics planning.

Cross-Hub Volume Ingestion Metrics: Interactive, filterable visualizations displaying route networks, origin hub counts, and structural municipal comparisons.


### 🔗 Linking the Files Together
To make your repository highly navigable, add a link at the bottom of your main **`README.md`** file so users can easily click through to your deep dive:

```markdown
---
## 📖 Detailed Documentation
For an in-depth review of the system architecture, database normalization layouts, and defensive mock engineering patterns, please read our [Detailed Project Overview](docs/project_overview.md).