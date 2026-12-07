# NHS Commissioning Power BI Analytics & Semantic Model

**Author:** Richard Edwards  
**Repository:** `nhs-commissioning-powerbi-analytics`  
**Stack:** Power BI Desktop, Power Query (M), DAX, SQL Server (`CommissioningDW`)

---

## 1. Overview
This repository provides the **Business Intelligence semantic layer, DAX measure library, and Star Schema documentation** for an NHS Integrated Care Board (ICB) commissioning analytics suite. It connects directly to the `CommissioningDW` Star Schema populated by [
nhs-commissioning-etl-warehouse](https://github.com/RichieEdwardsIT/nhs-commissioning-etl-warehouse) alongside monthly JAG Endoscopy quality extracts from [
nhs-commissioning-data-ingest](https://github.com/RichieEdwardsIT/nhs-commissioning-data-ingest).

---

## 2. Analytical Capabilities & KPIs
* **SUS vs. SLAM Financial Reconciliation:** Tracks `Total SUS Validated Spend (£)`, `Total SLAM Claimed Spend (£)`, `Net Financial Variance (£)`, and `Reconciliation Match Rate (%)`.
* **Contract Challenge & Recovery:** Isolates `SLAM Over-Billing Dispute (£)` (`TARIFF_DISPUTE`) and `Missing in SUS Freeze (£)` (`MISSING_IN_SUS`) into `Total Contract Challenge Recovery (£)`.
* **Pass-Through Exclusions & Overall Position:** Combines `High-Cost Drugs Spend (£)` and `Medical Devices Spend (£)` with validated SUS activity for `Total Commissioned Contract Position (£)`.
* **JAG Endoscopy Quality Monitoring:** Tracks `Total JAG GI Procedures`, `JAG 6-Week Breach Rate (%)`, and `Average Caecal Intubation Rate (%)` across accredited endoscopy units.
* **NHS Financial Calendar & ANANA Drill-Down:** Supports April–March NHS Financial Year reporting (`2026/27`) and seamless drill-down across both pre-2020 legacy Trusts and post-2020 random **ANANA** provider sites.

---

## 3. Repository Structure
```text
nhs-commissioning-powerbi-analytics/
├── power_query/
│   └── transformations.m           # Parameterized M ingestion queries (SQL DW + JAG CSVs)
├── dax/
│   ├── calendar.dax                # April-March NHS Financial Year Date Dimension
│   └── measures.dax                # Core financial, variance, pass-through & JAG KPIs
├── docs/
│   └── data_model_architecture.md  # Star Schema relationships, hierarchies & page layout
└── README.md
```

---

## 4. Power BI Desktop Setup
1. Open **Power BI Desktop** and configure three parameters under **Transform Data → Manage Parameters**:
   * `pSqlServerInstance`: `localhost`
   * `pDatabaseName`: `CommissioningDW`
   * `pJagDataFolder`: `C:\dev\nhs-commissioning-data-ingest\data`
2. Load the four queries from `power_query/transformations.m` via **Blank Query → Advanced Editor**.
3. Create the `Dim_Calendar` calculated table using `dax/calendar.dax` and add the measures from `dax/measures.dax`.
4. Configure the Star Schema relationships and report visuals outlined in `docs/data_model_architecture.md`.
