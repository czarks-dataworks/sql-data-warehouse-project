# SQL Data Warehouse Project

### Table of Contents

&emsp; 📌 [Overview](#-overview) \
&emsp; 🛠️ [Skills Demonstrated](#️-skills-demonstrated) \
&emsp; 🎯 [Project Brief](#-project-brief) \
&emsp; 🏗️ [Data Architecture & Data Flow](#️-data-architecture--data-flow) \
&emsp; 📐 [Data Modeling (Star schema)](#-data-modeling-star-schema) \
&emsp; 💻 [Output Examples](#-output-examples) \
&emsp; 🛡️ [Data Quality & Validation](#️-data-quality--validation) \
&emsp; ⚙️ [Repository & Setup Guide](#️-repository--setup-guide) \
&emsp; ✨ [Credits & Revisions](#-credits--revisions) \
&emsp; 📜 [License](#-license) \
&emsp; 👩🏻‍💻 [About Me](#about-me) 

💡 **Tip:** On the GitHub repository page, you can use the **Outline** button (☰) at the top right of this README to jump to any section.

## 📌 Overview

**What is a data warehouse?** It is a central repository where a company brings together data from its different business systems. The data is cleaned, standardized, integrated, and organized, then made accessible for analysis. By making harmonized, cross-functional data available in one place, the warehouse enables organizations to answer questions no single system can and gives authorized users the same trusted numbers to base decisions on.

This project is an end-to-end data warehouse built using **Microsoft SQL Server (T-SQL)** that loads, processes, and consolidates customer, product, and sales data from two source systems into a single analytical model ready for business intelligence (BI) reporting. It covers three areas:

- **Data architecture:** A three-layer design based on the Medallion pattern (Bronze, Silver, Gold).
- **ELT pipelines:** Bulk-loading CSV source files into SQL Server and transforming the data, layer by layer.
- **Data modeling:** A star schema of fact and dimension views built for reporting.

This project sits upstream of my **[SQL Data Analytics Project](https://github.com/czarks-dataworks/sql-data-analytics-project "Go to GitHub repository (czarks-dataworks)")** and my **[Power BI Analytics Project](https://github.com/czarks-dataworks/power-bi-analytics-project "Go to GitHub repository (czarks-dataworks)")**, which both use its Gold layer, and follows the guided **[SQL Data Warehouse Project by Data With Baraa](https://github.com/DataWithBaraa/sql-data-warehouse-project "Go to GitHub repository")**. See [Credits & Revisions](#-credits--revisions) for my improvements to the original project and [Data Quality & Validation](#️-data-quality--validation) for my observations on the source data.

> 💡 In data engineering, **upstream** refers to the sources and processes that produce or provide data, while **downstream** refers to the systems and processes that consume data after it has been processed. Upstream → Closer to the data origin. Downstream → Closer to the final consumer.

## 🛠️ Skills Demonstrated

T-SQL · Stored Procedures · Bulk Insert · Window Functions · Data Profiling and Cleansing · Data Aggregation and Enrichment · Data Integration · Dimensional Modeling (Star Schema) · ELT Pipeline Design · Data Quality Validation

## 🎯 Project Brief

**Objective**

Develop a modern data warehouse using SQL Server to consolidate sales data, enabling analytical reporting and informed decision-making.

**Specifications**

- **Data sources:** Import data from two source systems (CRM and ERP) provided as CSV files.
- **Data quality:** Cleanse and resolve data quality issues prior to analysis.
- **Integration:** Combine both sources into a single, user-friendly data model designed for analytical queries.
- **Scope:** Focus on the latest dataset only; historization of data is not required.
- **Documentation:** Provide clear documentation of the data model to support both business stakeholders and analytics teams.

**Inputs**

1. Files from the CRM system: `cust_info.csv`, `prd_info.csv`, and `sales_details.csv`
2. Files from the ERP system: `CUST_AZ12.csv`, `LOC_A101.csv`, and `PX_CAT_G1V2.csv`

**Deliverables**

1. [`init_database.sql`](scripts/init_database.sql "Open script in repository") - Creates the `DataWarehouse` database and the three database schemas: `bronze`, `silver`, and `gold`. Each schema corresponds to a logical layer of the architecture.

   > 💡 ***Database schema*** **versus** ***Data modeling schema.*** Both terms use the word *schema*, but they operate at different levels and solve different problems. A **database schema** is a container or logical "namespace" inside a database that groups objects (tables, views, stored procedures, among others) and helps manage access control. It lets you separate objects and avoid naming conflicts. For example, "bronze.dim_customers", "silver.dim_customers", and "gold.dim_customers" can exist inside the same database because each sits in its own schema: bronze, silver, and gold. On the other hand, a **data modeling schema** (e.g., the star schema in this project) defines how analytical tables relate to one another. The star schema organizes reference or attribute tables (a.k.a. *dimension tables*) around a table that stores events or transactions (a.k.a. *fact tables*).

2. [`ddl_bronze.sql`](scripts/bronze/ddl_bronze.sql) - Creates the empty tables in the Bronze layer based on inspection of the source files. Column names and data types are defined.
3. [`proc_load_bronze.sql`](scripts/bronze/proc_load_bronze.sql) - Stored procedure that loads data as-is from the six CSV files into the `bronze` schema.

   > 💡 A **stored procedure** in SQL is a saved set of instructions that lives inside the database itself and runs on command, much like a saved macro in a spreadsheet or a preset button on a coffee machine. Instead of typing out a multi-step list of commands every time you need a task done, you save that sequence once under a name and trigger it whenever needed.

4. [`ddl_silver.sql`](scripts/silver/ddl_silver.sql) - Creates the empty tables in the Silver layer based on inspection of the data in bronze. Data types are redefined when needed.
5. [`proc_load_silver.sql`](scripts/silver/proc_load_silver.sql) - Stored procedure that transforms and loads data from the `bronze` schema into the `silver` schema.
6. [`ddl_gold.sql`](scripts/gold/ddl_gold.sql) - Creates the views in the Gold layer following the star schema.

## 🏗️ Data Architecture & Data Flow

> 💡 **Data architecture** defines how data is collected, moved, transformed, organized, and consumed across systems to support reliable analysis and decision-making. Establishing it early, i.e., during requirements and design before building pipelines, prevents data silos, aligns business definitions, and supports scalability, governance, and security as needs evolve. This foundation prepares the data for downstream reporting, ad-hoc querying, and analytics workloads.

[![Medallion architecture (high level): CRM and ERP CSV sources flow through Bronze (raw), Silver (cleaned), and Gold (star schema views) to BI, ad-hoc SQL queries, and ML for business users](docs/01_data_architecture.png)](docs/01_data_architecture.png "View image file in this repository")

*Source: Data With Baraa*

The architecture follows the **Medallion pattern**. Data is extracted from **Customer Relationship Management (CRM)** and **Enterprise Resource Planning (ERP)** systems as CSV files and moves through three layers:

| Layer | Schema | Purpose | Transformations |
|-------|--------|---------|-----------------|
| **Bronze (Raw)** | `bronze` | Staging tables that mirror the source schemas, loaded with `BULK INSERT` (truncate and load) | None; original formats are preserved |
| **Silver (Cleaned & Standardized)** | `silver` | Cleansed, transformed, and standardized data | Deduplication, trimming, data standardization, handling missing values, enforcing business rules |
| **Gold (Analytical)** | `gold` | Business-ready star schema exposed as views, optimized for BI reporting | Joins across CRM and ERP, surrogate key generation, business logic |

### Data Flow & Integration

The diagram below shows how source tables flow from Bronze to Gold and how CRM and ERP data are joined at the Gold layer.

![Data flow diagram: six CRM and ERP tables load one-to-one from Bronze to Silver, then combine into the Gold views fact_sales, dim_customers, and dim_products](docs/04_data_flow.png)

### Data Lineage
Column-level lineage for every Gold column (Gold → Silver → Bronze → source CSV), with transformation rules, data types and the script each rule comes from. Every rule was checked against the Bronze, Silver and Gold scripts. See [Gold column lineage file](docs/10_gold_column_lineage.xlsx) in `docs/`.

### Data Lineage

> 💡 **What is data lineage?** It is the "family tree" of a value. Lineage shows where each piece of data came from, and what was done to it along the way. If a report shows a customer's country as "Germany", lineage tells you the source file it came from and the cleaning applied (the raw code `DE` was converted to the full name).

This project moves data through three stages: raw (Bronze), cleaned (Silver) and business-ready (Gold). Lineage lets anyone trace a Gold figure back to its source. It also shows what would be affected if a source file changes, and why a value may differ from the original file.

The [lineage file](docs/10_gold_column_lineage.xlsx) covers every column in the three Gold tables (`dim_customers`, `dim_products`, `fact_sales`). Each row follows one column back through Silver and Bronze to its source CSV file, and shows:

- **Where it came from:** source table, column and file
- **What was done to it:** the cleaning or business rule, and the layer where it happens
- **Data types:** at each stage
- **Where to find it in the code:** the script that applies each rule

## 📐 Data Modeling (Star Schema)

The Gold layer is modeled as a **star schema** for fast analytical queries and straightforward integration with BI tools.

- **Dimensions**
  - `gold.dim_customers`: Unified view of customer profiles and demographics, combining CRM and ERP data.
  - `gold.dim_products`: Catalog of products, categories, subcategories, and cost.
- **Facts**
  - `gold.fact_sales`: Transaction-level sales events capturing sales amounts, quantities, and foreign keys to the dimensions.

> 💡 Other data modeling schemas exist, such as the **snowflake schema**, which splits dimensions into smaller related tables, and the **galaxy schema**, which links several fact tables through shared dimensions. This project uses a star schema because its simple structure is easy for both business users and analysts to understand, and it needs fewer joins, so queries run faster. It is also the structure that BI tools like Power BI work best with, which makes the Gold layer ready for dashboards without further reshaping.

## 💻 Output Examples

🔔 **Reminder:** The SQL queries below can only run after the **[full setup](#️-repository--setup-guide)** is completed correctly.

This section presents how **sales data** is transformed layer by layer as it goes through the `bronze` → `silver` → `gold` database schemas. The tables (in the `bronze` and `silver` schemas) and view (in the `gold` schema) that are queried below correspond to the sales-related objects illustrated in the [Data Flow & Integration](#data-flow--integration) diagram.

1. **BRONZE LAYER**
   
   Execute the following query in the `DataWarehouse` database:

   ```sql
   -- BRONZE LAYER

   SELECT
   *
   FROM bronze.crm_sales_details
   WHERE sls_ord_num IN (
      'SO52187',		-- sls_price IS NULL
      'SO58623',		-- sls_price <= 0
      'SO61562',		-- sls_sales IS NULL
      'SO61879',		-- sls_sales != sls_quantity * sls_price
      'SO64340',		-- sls_order_dt = 0
      'SO69215'		-- sls_sales <= 0, LEN(sls_order_dt) != 8
   )
   ORDER BY sls_ord_num, sls_prd_key;	-- For easier comparison across tables
   ```
   Taken together, the six `sls_ord_num` values (i.e., order numbers) selected for the above query cover all of the data quality issues found in the CRM sales details table. Each order number is an example of one type of issue (SO69215 combines two), and other records with the same issue are transformed the same way, so these six orders are enough to illustrate the transformation of data through each of the three layers. The comments beside each order number describe the issue (or "finding") for that order at this point in the project. The actual values can be seen in the screenshot of results below.

   Results:

   ![](docs/07_bronze_crm_sales_details_selected.png)
   
   The table has nine columns with abbreviated names, all copied as-is from the source files. The product key (`sls_prd_key`) and customer ID (`sls_cust_id`) contain the actual identifiers used in the source systems (i.e., natural keys), not keys generated by the data warehouse. Dates are stored as integers, mostly in YYYYMMDD format. The following table shows what each column name stands for.

   | Column | Meaning |
   |:---|:---|
   | `sls_ord_num` | order number |
   | `sls_prd_key` | product key |
   | `sls_cust_id` | customer ID |
   | `sls_order_dt` | order date |
   | `sls_ship_dt` | ship date |
   | `sls_due_dt` | due date |
   | `sls_sales` | sales amount |
   | `sls_quantity` | quantity |
   | `sls_price` | price |

   Relevant scripts:
   - Creation of Bronze tables: [`ddl_bronze.sql`](scripts/bronze/ddl_bronze.sql)
   - Loading of CRM and ERP files to Bronze tables: [`proc_load_bronze.sql`](scripts/bronze/proc_load_bronze.sql)

2. **SILVER LAYER**

   Execute the following query in the `DataWarehouse` database:

   ```sql
   -- SILVER LAYER

   SELECT
   *
   FROM silver.crm_sales_details
   WHERE sls_ord_num IN (
      'SO52187',		-- sls_price derived: sls_sales / sls_quantity
      'SO58623',		-- sls_price derived: sls_sales / sls_quantity
      'SO61562',		-- sls_sales derived: sls_quantity * sls_price
      'SO61879',		-- sls_sales derived: sls_quantity * sls_price (Assumption: Quantity and Price are correct)
      'SO64340',		-- sls_order_dt: set to NULL
      'SO69215'		-- sls_order_dt: set to NULL, sls_sales derived: sls_quantity * sls_price
   )
   ORDER BY sls_ord_num, sls_prd_key;	-- For easier comparison across tables
   ```
   
   Results:
   
   ![](docs/08_silver_crm_sales_details_selected.png)

   In the Silver layer, each of the findings in the Bronze layer is addressed by transforming the data in accordance with business rules and logic. The comments in the query state the transformations made for each type of finding represented by the preceding order number. Moreover, a `dwh_create_date` column is added, which is a timestamp of when each row was loaded from the Bronze layer into the Silver layer. Column names are preserved. Dates have been converted from integers to the `DATE` data type. The formats of `sls_ord_num`, `sls_prd_key`, and `sls_cust_id` remain unchanged.

   Relevant scripts:
   - Creation of Silver tables: [`ddl_silver.sql`](scripts/silver/ddl_silver.sql)
   - Loading of data from Bronze tables to Silver tables: [`proc_load_silver.sql`](scripts/silver/proc_load_silver.sql)

3. **GOLD LAYER**

   Execute the following query in the `DataWarehouse` database:

   ```sql
   -- GOLD LAYER

   SELECT
   *
   FROM gold.fact_sales
   WHERE order_number IN (
      'SO52187',		-- same as Silver
      'SO58623',		-- same as Silver
      'SO61562',		-- same as Silver
      'SO61879',		-- same as Silver
      'SO64340',		-- same as Silver
      'SO69215'		-- same as Silver
   )
   ORDER BY order_number, product_key;	-- For easier comparison across tables
   ```

   Results:

   ![](docs/09_gold_fact_sales_selected.png)

   The Gold layer does not change any values. The cleaned data from the Silver layer is carried over as-is, and each order number shows the same values as in the Silver layer. What changes is the structure and presentation of the data, so that it is ready for reporting and analysis:

   - **Business-friendly column names:** The abbreviated Silver names are replaced with descriptive ones (e.g., `sls_ord_num` → `order_number`, `sls_sales` → `sales_amount`).
   - **Surrogate keys:** The source `sls_prd_key` and `sls_cust_id` are joined to `gold.dim_products` and `gold.dim_customers`, and replaced with warehouse-generated surrogate keys, `product_key` and `customer_key`. This is what connects the fact table to its dimensions in the star schema.
   - **Technical column dropped:** `dwh_create_date` is excluded, because it records when a row was loaded and has no analytical value for sales reporting.
   - **View instead of table:** `gold.fact_sales` is a view over the Silver tables, so no data is duplicated or stored separately.

   The order numbers, findings, and transformations are laid out in the following table, while the final values in the Gold layer can be seen in the results screenshot above.

   | Order Number | Comment | Finding(s) | Transformation (Silver Layer) |
   |:---|:---|:---|:---|
   | SO52187 | *sls_price IS NULL* | **Sales price** is expected to contain a positive value, but instead is NULL. | **Sales price** derived as sales amount divided by quantity. |
   | SO58623 | *sls_price <= 0* | **Sales price** is zero or negative. | **Sales price** derived as sales amount divided by quantity. |
   | SO61562 | *sls_sales IS NULL* | **Sales amount** is NULL. | **Sales amount** derived as quantity multiplied by price. |
   | SO61879 | *sls_sales != sls_quantity * sls_price* | **Sales amount**, expected to be equal to the number of units sold (quantity) multiplied by the price per unit, does not conform to that formula. | **Sales amount** derived as quantity multiplied by price, assuming that quantity and price are correct. |
   | SO64340 | *sls_order_dt = 0* | **Order date** is set to zero instead of an integer in YYYYMMDD format. | **Order date** set to NULL. |
   | SO69215 | *sls_sales <= 0, LEN(sls_order_dt) != 8* | Two findings: (1) **sales amount** is negative, and (2) **order date** is an integer that is not convertible to a valid date. In the Bronze layer, most of the dates are expressed as integers following the date format YYYYMMDD. This order number has two rows with order date values that do not follow that format. | (1) **Sales amount** derived as quantity multiplied by price. (2) **Order date** set to NULL. |

   Relevant script:
   - Creation of Gold views: [`ddl_gold.sql`](scripts/gold/ddl_gold.sql)

<p align="right"><a href="#sql-data-warehouse-project">↑ Back to top</a></p>

## 🛡️ Data Quality & Validation

SQL validation scripts in the [`tests/`](tests/) folder are run after the Silver load and Gold view creation. They check for:

- Primary key uniqueness and nullability (`IS NULL` checks, `GROUP BY ... HAVING COUNT(*) > 1`)
- Out-of-range numeric values and date anomalies
- Unwanted spaces and inconsistent values in text fields
- Foreign key referential integrity between facts and dimensions

### Data Source Limitations

**Product version dates are unreliable in the source.** In source file `prd_info.csv`, 200 of 397 rows have end dates (2007–2008) earlier than both their start dates and the first recorded sale (December 2010). The Silver layer keeps start dates and rebuilds the invalid end dates from the next version's start, as taught in the course. Tested against sales, start dates are also inaccurate: 119 of 130 sold products have orders before their earliest recorded start date, typically by about 6 months. Sales data is unaffected. The columns `start_date` and `cost` in the table `gold.dim_products` describe the current product version and should not be used for time-based analysis (e.g., product age, launch dates, historical margins).

### Issues Found and Resolved

**Bronze → Silver** (`silver.load_silver`)

| Issue | Table | Resolution |
|-------|-------|------------|
| Duplicate and `NULL` customer IDs | `crm_cust_info` | Dropped `NULL` IDs; kept the most recent record per customer (`ROW_NUMBER()` by `cst_create_date DESC`) |
| Unwanted spaces in names | `crm_cust_info` | Applied `TRIM()` to first and last names |
| Coded marital status and gender (`S`/`M`, `F`/`M`) | `crm_cust_info` | Mapped to `Single`/`Married` and `Female`/`Male`; anything else becomes `n/a` |
| Category ID and product key combined in one column | `crm_prd_info` | Split into `cat_id` (first 5 characters, `-` replaced with `_`) and `prd_key` |
| Missing product cost | `crm_prd_info` | Replaced `NULL` with `0` |
| Coded product line (`M`, `R`, `S`, `T`) | `crm_prd_info` | Mapped to `Mountain`, `Road`, `Other Sales`, `Touring`; anything else becomes `n/a` |
| End date earlier than start date | `crm_prd_info` | Derived end date as one day before the next start date for the same product (`LEAD`) |
| Date/time stored where only a date is needed | `crm_prd_info` | Cast `DATETIME` to `DATE` |
| Dates stored as integers (`YYYYMMDD`); `0` and malformed values | `crm_sales_details` | Set invalid values (`0` or not 8 digits) to `NULL`; cast the rest to `DATE` |
| Sales amount missing, non-positive, or not equal to quantity × price | `crm_sales_details` | Recalculated as `quantity × ABS(price)` |
| Price missing or non-positive | `crm_sales_details` | Derived as `sales ÷ quantity` (`NULLIF` guards against division by zero) |
| `NAS` prefix on customer IDs | `erp_cust_az12` | Removed the prefix so IDs match the CRM customer key |
| Birthdates in the future | `erp_cust_az12` | Set to `NULL` |
| Inconsistent gender values (`F`, `M`, full words, blanks) | `erp_cust_az12` | Standardized to `Female`/`Male`; anything else becomes `n/a` |
| Hyphens in customer IDs | `erp_loc_a101` | Removed so IDs match the CRM customer key |
| Country codes, stray spaces, blank or `NULL` values | `erp_loc_a101` | Trimmed; `DE` → `Germany`, `US`/`USA` → `United States`; blank/`NULL` → `n/a` |
| Category ID that doesn't match the product table (`CO_PD`) | `erp_px_cat_g1v2` | Corrected to `CO_PE` so it joins to `crm_prd_info` |

**Silver → Gold** (views)

| Issue | View | Resolution |
|-------|------|------------|
| Customer attributes spread across three sources | `dim_customers` | Joined CRM customers with ERP birthdate/gender and ERP country on the customer key |
| Gender conflict between CRM and ERP | `dim_customers` | CRM is the master; ERP is used only when CRM is `n/a` |
| No stable key for the dimension | `dim_customers`, `dim_products` | Generated surrogate keys with `ROW_NUMBER()` |
| Historical product records | `dim_products` | Kept only current records (`prd_end_dt IS NULL`) |
| Category details held in a separate ERP table | `dim_products` | Joined on category ID to add category, subcategory, and maintenance |
| Fact table referencing source IDs instead of dimension keys | `fact_sales` | Looked up `product_key` and `customer_key` from the dimensions |

## ⚙️ Repository & Setup Guide

### Repository Structure

```
sql-data-warehouse-project/
├── datasets/                    # Source data files (CSVs)
├── docs/                        # Diagrams, data catalog, naming conventions, and other documentation
├── scripts/
│   ├── init_database.sql        # Database creation and schema initialization
│   ├── bronze/                  # DDL and ingestion scripts for the raw layer
│   │   ├── ddl_bronze.sql
│   │   └── proc_load_bronze.sql
│   ├── silver/                  # Transformation and data quality scripts
│   │   ├── ddl_silver.sql
│   │   └── proc_load_silver.sql
│   └── gold/                    # Dimensional model views
│       └── ddl_gold.sql
├── tests/                       # Data quality validation scripts
├── .gitignore
├── LICENSE
└── README.md
```

Further documentation and ERDs are in the [`docs/`](docs/) folder.

### Prerequisites

Make sure the following are installed and working on your computer:

- **Database:** [SQL Server 2022 Express](https://www.microsoft.com/en-us/sql-server/sql-server-downloads "Go to download page") (or later versions)
- **Client tool:** [SQL Server Management Studio (SSMS)](https://learn.microsoft.com/en-us/sql/ssms/download-sql-server-management-studio-ssms "Go to download page")
- **Optional:** [draw.io](https://www.drawio.com/ "Go to download page"), to view or edit the architecture diagrams

### Step-by-Step Setup

1. **Clone the repository:**
   ```
   git clone https://github.com/czarks-dataworks/sql-data-warehouse-project.git
   cd sql-data-warehouse-project
   ```
2. **Initialize the database and schemas:** Open SSMS, connect to your SQL Server, and run `scripts/init_database.sql` to create the database and the `bronze`, `silver`, and `gold` schemas.

   > ⚠️ **Warning:** This script drops and recreates the database if it already exists. Do not run it against a database you want to keep.

3. **Deploy the Bronze layer:**

   - Run `scripts/bronze/ddl_bronze.sql` to create the staging tables.
   - Update the CSV file paths in `scripts/bronze/proc_load_bronze.sql` to match the location of the `datasets/` folder on your machine. `BULK INSERT` requires absolute paths, and the files must be readable by SQL Server.
   - Run `scripts/bronze/proc_load_bronze.sql` to create the load procedure.
   - Run the procedure:

     ```sql
     EXEC bronze.load_bronze;
     ```

4. **Transform to the Silver layer:**

   - Run `scripts/silver/ddl_silver.sql` to create the cleaned table structures.
   - Run `scripts/silver/proc_load_silver.sql` to create the procedure that transforms and standardizes Bronze data.
   - Run the procedure:

     ```sql
     EXEC silver.load_silver;
     ```

5. **Build the Gold layer:**

   - Run `scripts/gold/ddl_gold.sql` to create the star schema views (`gold.dim_customers`, `gold.dim_products`, and `gold.fact_sales`).
   - Verify the output:

     ```sql
     SELECT TOP 10 * FROM gold.dim_customers;
     SELECT TOP 10 * FROM gold.dim_products;
     SELECT TOP 10 * FROM gold.fact_sales;
     ```

## ✨ Credits & Revisions

[![Built with Data With Baraa](https://img.shields.io/badge/Built_with-Data_With_Baraa-F5B301?style=for-the-badge)](https://github.com/DataWithBaraa/sql-data-warehouse-project)

This project follows the guided [SQL Data Warehouse Project](https://github.com/DataWithBaraa/sql-data-warehouse-project) from the [Data With Baraa SQL course](https://www.youtube.com/watch?v=9GVqKuTVANE "Go to guided project on YouTube"), which provides the datasets and the overall design.

The course presumes consultation with source data experts to define data transformation rules, particularly in the Silver layer. As this was a learning exercise, I followed the rules given in the course and applied my own business logic where they were silent.

Revisions were made in the scripts and diagrams to address typos and a few minor issues. Comments in the scripts were added or modified for specificity and clarity.

A major correction was made in the [Silver layer stored procedure (table 6 of 6)](scripts/silver/proc_load_silver.sql) that was not covered by the guided project: one ID in the ERP category table differed by one letter from its CRM equivalent. It was transformed using CASE-WHEN (`'CO_PD'` -> `'CO_PE'`).

**Added beyond the course:** The guided project does not include data lineage. I created the [column-level lineage file](docs/10_gold_column_lineage.xlsx) myself to document every Gold column, from its source CSV through Bronze and Silver. It records each rule as implemented in the scripts, including the `CO_PD` correction above, and was checked against the scripts and the source files.

Unless otherwise stated, all images are my own. This README is also written in my own words, especially catering to non-technical readers, with AI assistance for drafting and checking some of the documentation.

## 📜 License

This project is licensed under the [MIT License](LICENSE). The original copyright notice from the source project is retained alongside mine.

<a id="about-me"></a>
## 👩🏻‍💻 About Me

I am **Czarks**, an analytics professional with over a decade of experience in banking and government, turning messy data into decisions people trust. I am exploring **analytics engineering** and expanding my toolkit to include modern data tools.

- **GitHub:** [@czarks-dataworks](https://github.com/czarks-dataworks)
- **LinkedIn:** [Czarina Besares](https://www.linkedin.com/in/czarinabesares/)

Feel free to connect, or drop a star ⭐ if you found this project helpful.

<p align="right"><a href="#sql-data-warehouse-project">↑ Back to top</a></p>