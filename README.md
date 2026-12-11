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

This project sits upstream of my **[SQL Data Analytics Project](https://github.com/czarks-dataworks/sql-data-analytics-project "Go to GitHub repository (czarks-dataworks)")** and follows the guided **[SQL Data Warehouse Project by Data With Baraa](https://github.com/DataWithBaraa/sql-data-warehouse-project "Go to GitHub repository")**. See [Credits & Revisions](#-credits--revisions) for my improvements to the original project and [Data Quality & Validation](#️-data-quality--validation) for my observations on the source data.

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

## 📐 Data Modeling (Star Schema)

The Gold layer is modeled as a **star schema** for fast analytical queries and straightforward integration with BI tools.

- **Dimensions**
  - `gold.dim_customers`: Unified view of customer profiles and demographics, combining CRM and ERP data.
  - `gold.dim_products`: Catalog of products, categories, subcategories, and cost.
- **Facts**
  - `gold.fact_sales`: Transaction-level sales events capturing sales amounts, quantities, and foreign keys to the dimensions.

> 💡 Other data modeling schemas exist, such as the **snowflake schema**, which splits dimensions into smaller related tables, and the **galaxy schema**, which links several fact tables through shared dimensions. This project uses a star schema because its simple structure is easy for both business users and analysts to understand, and it needs fewer joins, so queries run faster. It is also the structure that BI tools like Power BI work best with, which makes the Gold layer ready for dashboards without further reshaping.

## 💻 Output Examples

**Query:**

```sql
-- Example: total sales by product category
SELECT
    p.category,
    SUM(f.sales_amount) AS total_sales
FROM gold.fact_sales f
LEFT JOIN gold.dim_products p
    ON f.product_key = p.product_key
GROUP BY p.category
ORDER BY total_sales DESC;
```
**Result:**

| category    | total_sales |
|-------------|-------------|
| Bikes       |  28,316,272 |
| Accessories |     700,262 |
| Clothing    |     339,716 |

<p align="right"><a href="#sql-data-warehouse-project">↑ Back to top</a></p>

## 🛡️ Data Quality & Validation

SQL validation scripts in the [`tests/`](tests/) folder are run after the Silver and Gold loads. They check for:

- Primary key uniqueness and nullability (`IS NULL` checks, `GROUP BY ... HAVING COUNT(*) > 1`)
- Out-of-range numeric values and date anomalies
- Unwanted spaces and inconsistent values in text fields
- Foreign key referential integrity between facts and dimensions

**Sample issues found and resolved**

| Issue | Where | Resolution |
|-------|-------|------------|
| Duplicate customer IDs | CRM customer table | Kept the most recent record per customer |
| Invalid or out-of-range dates | CRM product table, ERP customer table | Applied the data handling rules specified in the course; business logic was applied to values that the rules did not cover |
| Inconsistent gender and country values | CRM and ERP customer tables | Standardized to full, consistent values |
| Inconsistent sales amount, quantity, and price | CRM sales table | Recomputed sales or price per row from the other fields, following the business rules |

## ⚙️ Repository & Setup Guide

### Repository Structure

```
sql-data-warehouse-project/
├── datasets/                    # Source data files (CSVs)
├── docs/                        # Requirements, ERDs, diagrams, and other documentation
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
   - Run `scripts/bronze/proc_load_bronze.sql` to create the load procedure.
   - Update the CSV file paths in `proc_load_bronze.sql` to match the location of the `datasets/` folder on your machine. `BULK INSERT` requires absolute paths, and the file must be readable by SQL Server.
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

The course presumes consultation with source data experts to define data transformation rules, particularly in the `silver layer`. As this was a learning exercise, I followed the rules given in the course and applied my own business logic where they were silent.

Revisions were made in the scripts and diagrams to address typos and a few minor issues. Comments in the scripts were added or modified for specificity and clarity.

A major correction was made in the [silver layer stored procedure (table 6 of 6)](scripts/silver/proc_load_silver.sql) that was not covered by the guided project: one id in the ERP product table differed by one letter from its CRM equivalent. It was transformed using CASE-WHEN (`'CO_PD'` -> `'CO_PE'`).

## 📜 License

This project is licensed under the [MIT License](LICENSE). The original copyright notice from the source project is retained alongside mine.

<a id="about-me"></a>
## 👩🏻‍💻 About Me

I am **Czarks**, an analytics professional with over a decade of experience in banking and government, turning messy data into decisions people trust. I am exploring **analytics engineering** and expanding my toolkit to include modern data tools.

- **GitHub:** [@czarks-dataworks](https://github.com/czarks-dataworks)
- **LinkedIn:** [Czarina Besares](https://www.linkedin.com/in/czarinabesares/)

Feel free to connect, or drop a star ⭐ if you found this project helpful.

<p align="right"><a href="#sql-data-warehouse-project">↑ Back to top</a></p>