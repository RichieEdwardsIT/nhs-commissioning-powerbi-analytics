# Power BI Star Schema & Semantic Model Architecture

**Author:** Richard Edwards  
**Last Revised:** 28-Nov-2026  
**Database Source:** `CommissioningDW` (SQL Server) & JAG Endoscopy Extracts

---

## 1. Power Query Connection Parameters
Configure these three Power BI parameters (`Manage Parameters`) so the `.pbix` report switches seamlessly between local development and production servers without hardcoding paths:
* **`pSqlServerInstance`:** `localhost`
* **`pDatabaseName`:** `CommissioningDW`
* **`pJagDataFolder`:** `C:\dev\nhs-commissioning-data-ingest\data`

---

## 2. Star Schema Relationships
* **`Dim_Provider_Site[Site_Key]` (1) → `Fact_Contract_Reconciliation[Site_Key]` (*)** (Single-direction filter)
* **`Dim_Provider_Site[Site_Key]` (1) → `Fact_PassThrough_Exclusions[Site_Key]` (*)** (Single-direction filter)
* **`Dim_Provider_Site[ODS_Site_Code]` (1) → `JAG_Endoscopy_Quality[ODS_Site_Code]` (*)** (Single-direction filter)
* **`Dim_HRG[HRG_Key]` (1) → `Fact_Contract_Reconciliation[HRG_Key]` (*)** (Single-direction filter)
* **`Dim_Calendar[Date]` (1) → `Fact_Contract_Reconciliation[Period_Date]` (*)** (Single-direction filter)
* **`Dim_Calendar[Date]` (1) → `Fact_PassThrough_Exclusions[Period_Date]` (*)** (Single-direction filter)

---

## 3. Drill-Down Hierarchies
* **Organisation & Site Hierarchy (`Dim_Provider_Site`):** `ODS_Provider_Name` → `ODS_Site_Name` (Supports clean roll-up across both legacy 3-character NHS Trusts and post-2020 5-character random **ANANA** sites via explicit parent-child mapping).
* **NHS Financial Calendar (`Dim_Calendar`):** `NHS_Financial_Year` (`2026/27`) → `MonthName` (`Sep 2026`, `Oct 2026`).

---

## 4. Recommended Report Pages
1. **Executive Commissioning Overview:** KPI cards for `Total SUS Validated Spend (£)`, `Total Pass-Through Exclusions (£)`, and `Total Commissioned Contract Position (£)`, plus monthly trend lines.
2. **SLAM Contract Challenge & Variance:** Breakdown of `TARIFF_DISPUTE` and `MISSING_IN_SUS` claims by Provider, Site, and HRG4+ chapter, with a Legacy vs. ANANA ODS slicer and `Total Contract Challenge Recovery (£)` tracker.
3. **Pass-Through Exclusions (Drugs & Devices):** Spend analysis comparing `High-Cost Drugs Spend (£)` vs. `Medical Devices Spend (£)` across oncology, rheumatology, and implantable cardiology/orthopaedic pathways.
4. **JAG Endoscopy Diagnostic & Quality Assurance:** Tracks `Total JAG GI Procedures`, `JAG 6-Week Breach Rate (%)`, and `Average Caecal Intubation Rate (%)` across accredited endoscopy units.
