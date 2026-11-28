// ============================================================================
// Script Name : transformations.m
// Author      : Richard Edwards
// Description : Power Query M ingestion & enrichment queries connecting Power BI
//               to CommissioningDW Star Schema tables and JAG Endoscopy CSVs
//               via dynamic parameters (pSqlServerInstance, pDatabaseName, pJagDataFolder).
//
// Revision History:
// Version  Date         Author            Summary
// -------  -----------  ----------------  ------------------------------------
// 1.0      28-Nov-2026  Richard Edwards   Initial Star Schema & JAG Endoscopy Power Query M scripts
// ============================================================================

// --- 1. Dim_Provider_Site (Legacy & Post-2020 ANANA Hierarchy) ---
let
    Source = Sql.Database(pSqlServerInstance, pDatabaseName),
    dbo_Dim_Provider_Site = Source{[Schema="dbo",Item="Dim_Provider_Site"]}[Data],
    Add_Site_Display_Label = Table.AddColumn(
        dbo_Dim_Provider_Site,
        "Site_Display_Label",
        each [ODS_Site_Name] & " (" & [ODS_Site_Code] & ")",
        type text
    )
in
    Add_Site_Display_Label

// --- 2. Fact_Contract_Reconciliation (SUS vs SLAM) ---
let
    Source = Sql.Database(pSqlServerInstance, pDatabaseName),
    dbo_Fact_Contract_Reconciliation = Source{[Schema="dbo",Item="Fact_Contract_Reconciliation"]}[Data],
    Add_Period_Date = Table.AddColumn(
        dbo_Fact_Contract_Reconciliation,
        "Period_Date",
        each Date.FromText([Reporting_Period] & "-01"),
        type date
    ),
    Add_POD_Full_Name = Table.AddColumn(
        Add_Period_Date,
        "POD_Description",
        each if [Point_of_Delivery] = "EL" then "Elective Inpatient"
             else if [Point_of_Delivery] = "NEL" then "Non-Elective Emergency"
             else if [Point_of_Delivery] = "DC" then "Day Case"
             else if [Point_of_Delivery] = "OP" then "Outpatient"
             else "Other",
        type text
    )
in
    Add_POD_Full_Name

// --- 3. Fact_PassThrough_Exclusions (High-Cost Drugs & Medical Devices) ---
let
    Source = Sql.Database(pSqlServerInstance, pDatabaseName),
    dbo_Fact_PassThrough_Exclusions = Source{[Schema="dbo",Item="Fact_PassThrough_Exclusions"]}[Data],
    Add_Period_Date = Table.AddColumn(
        dbo_Fact_PassThrough_Exclusions,
        "Period_Date",
        each Date.FromText([Reporting_Period] & "-01"),
        type date
    )
in
    Add_Period_Date

// --- 4. JAG_Endoscopy_Quality (Combined Monthly JAG Extracts) ---
let
    Source = Folder.Files(pJagDataFolder),
    Filter_JAG_CSVs = Table.SelectRows(
        Source,
        each Text.StartsWith([Name], "JAG_Endoscopy_Extract_") and [Extension] = ".csv"
    ),
    Combine_Files = Table.Combine(
        Table.TransformColumns(
            Filter_JAG_CSVs,
            {"Content", each Table.PromoteHeaders(Csv.Document(_, [Delimiter=",", Encoding=65001, QuoteStyle=QuoteStyle.None]), [PromoteAllScalars=true])}
        )[Content]
    ),
    Typed_Columns = Table.TransformColumnTypes(
        Combine_Files,
        {
            {"Reporting_Period", type text},
            {"ODS_Provider_Code", type text},
            {"ODS_Site_Code", type text},
            {"Endoscopy_Unit_Name", type text},
            {"JAG_Accreditation_Status", type text},
            {"Total_GI_Procedures", Int64.Type},
            {"Diagnostic_Colonoscopy_Count", Int64.Type},
            {"Gastroscopy_OGD_Count", Int64.Type},
            {"Flexible_Sigmoidoscopy_Count", Int64.Type},
            {"Caecal_Intubation_Rate_Pct", type number},
            {"6_Week_Diagnostic_Wait_Breaches", Int64.Type},
            {"Extract_Date", type date}
        }
    )
in
    Typed_Columns
