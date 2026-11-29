# The Look E-Commerce Analytics

**Sales Performance · Customer Behavior · Product Profitability · Retention**

An end-to-end data analytics capstone exploring a fictitious global multi-brand apparel retailer. The project connects data quality checks, SQL analysis and interactive Power BI reporting to business recommendations.

**Data coverage:** January 2019 – May 9, 2024  
**Tools:** Python (pandas, NumPy, Matplotlib, Seaborn), SQL Server, Power BI (Power Query, DAX), Excel and Canva.

[Presentation (PDF)](presentation/the_look_ecommerce_analysis.pdf) · [Python Notebook (Kaggle)](https://www.kaggle.com/code/chungoclinhdan/the-look-ecommerce) · [SQL Analysis](sql/the_look_sql_validation_analysis.sql) · [Power BI Report (.pbix)](power-bi/the_look_analytics_dashboard.pbix)

## 1. Business context & objective

The Look experienced strong buyer-led sales growth, while average order value remained broadly stable and repeat purchasing presented an opportunity for improvement.

**Business question:** Given buyer-led growth and limited second-order conversion, which customer segments, product categories and markets should The Look prioritize in Jun–Dec 2024 to improve repeat purchasing and estimated product gross profit?

The objective is to support customer retention, profit-aware product decisions and geographic prioritization. Recommendations are proposed actions, not implemented interventions or measured business impact.


### Business Problem Tree

The business challenge is structured around three in-scope areas:

- Customer retention challenges
- Product value and profitability
- Market concentration and growth

Other potential factors, including marketing efficiency,
website experience and fulfillment, are outside the analytical scope.

![Business Problem Tree](docs/business_problem_tree.png)

[View Business Problem Framing & Analysis Plan (PDF)](docs/business_problem_framing.pdf)


## 2. Key findings

| Historical sales KPIs | Value | Customer and growth KPIs | Value |
|---|---:|---|---:|
| GMV | $8.1M | Purchasing customers | 66.2K |
| Estimated gross profit | $4.2M | 2024 YTD GMV YoY | +172% |
| Gross margin | 51.9% | 180-day second-purchase conversion | 13.2% |
| Eligible orders | 93.7K | Inactive repeat buyers (>180 days) | 50.3% |

*Historical totals cover Jan 2019–May 9, 2024. YTD compares Jan 1–May 9 in both years. The 180-day rate uses only buyers with at least 180 days of observable follow-up (6,289 / 47,482).* 

- **Growth:** Long-term GMV growth was primarily buyer-led, while AOV remained broadly stable.
- **Markets:** China, the US and Brazil account for approximately 71% of historical GMV. Buyer-level metrics are broadly similar in major markets.
- **Products:** Outerwear & Coats, Jeans and Sweaters account for approximately 32% of GMV. Category roles differ in volume, order value and gross profitability.
- **Retention:** The top five RFM segments contribute approximately 86% of GMV but differ in purchase recency. Among observed second purchases within 180 days, 45.5% occur after day 90.

## 3. Dataset & analytical scope

Source: the fictitious The Look e-commerce dataset snapshot used in the [Kaggle notebook](https://www.kaggle.com/code/chungoclinhdan/the-look-ecommerce).

| Table | Grain | Analytical use |
|---|---|---|
| `users` | One user | Geography and demographics |
| `products` | One product record | Category, brand, cost and catalog price |
| `orders` | One order | Order date, status and customer purchase history |
| `order_items` | One order item | Item-level sales and product mix |

The source contains 124,814 orders and 180,862 order-item records. Core sales metrics include Complete, Processing and Shipped orders; Cancelled and Returned orders are excluded. Returns are assessed separately. 

## 4. Analytical workflow

| Stage | Work performed | Evidence |
|---|---|---|
| Data understanding & preprocessing | Schema, keys, missing values, timestamp parsing, category standardization | [Notebook](notebooks/the_look_data_preprocessing_eda.ipynb) · [Excel documentation](docs/the_look_data_dictionary_preprocessing.xlsx) |
| Cross-table validation & EDA | Referential integrity, order/item consistency, price checks, catalog margin, sales-based price tiers and customer spending distributions | [Notebook](notebooks/the_look_data_preprocessing_eda.ipynb) |
| SQL analysis | Post-import validation, transaction dataset, percentile-rank RFM scoring, quarterly cohorts, second-purchase windows and KPI validation | [SQL script](sql/the_look_sql_validation_analysis.sql) · [RFM mapping](sql/the_look_rfm_segment_mapping.csv) |
| BI reporting & QA | DAX measures, slicers, drill-downs, bookmark switches and dedicated reconciliation tables | [Power BI report](power-bi/the_look_analytics_dashboard.pbix) |
| Business communication | Executive summary, category and customer analysis, strategic recommendations | [40-slide presentation](presentation/the_look_ecommerce_analysis.pdf) |


## 5. Power BI Report Previews

The report consists of four interactive pages (1920 × 1080 canvas), featuring dynamic DAX measures, slicers, drill-downs and bookmark-based navigation.

The screenshots below include full-page overviews and selected alternative views to demonstrate the report's interactive capabilities.

[Download the Power BI Report (.pbix)](power-bi/the_look_analytics_dashboard.pbix)

### Page 1 — Sales Performance

GMV and estimated gross profit trends, seasonality, quarterly YoY growth, and growth drivers based on customer count, purchase frequency and AOV.

Prior-year comparisons and growth drivers require a supported single-year selection.

**All-Period Overview — Seasonality View**

![Sales performance overview](power-bi/screenshots/01_sales_performance.png)

**Alternative View — Monthly Performance Trend**

The Trend bookmark displays monthly GMV and estimated gross profit across the historical period.

*Note: May 2024 includes data through May 9 only and is not directly comparable with full months.*

![Monthly performance trend](power-bi/screenshots/01a_monthly_performance_trend.png)

**2024 YTD — GMV Growth Drivers**

This selected-year view demonstrates dynamic YoY calculations for Jan 1–May 9 in both 2024 and 2023.

![2024 YTD growth drivers](power-bi/screenshots/01b_sales_growth_drivers_2024_ytd.png)


### Page 2 — Country & Customer Performance

Market contribution, buyer scale, customer type mix, GMV per buyer and demographic spending patterns. Includes country-to-state drill-down.

![Country and customer performance](power-bi/screenshots/02_country_customer_performance.png)


### Page 3 — Product Performance

Category Pareto analysis by orders or GMV, brand-to-product drill-down, customer spending-tier mix and category AOV versus gross margin.

**Overview — Top Categories by Orders**

![Product performance](power-bi/screenshots/03_product_performance.png)

**Alternative View — Top Categories by GMV**

The Top GMV bookmark ranks categories by sales value and shows their cumulative contribution to total GMV, complementing the order-volume analysis.

![Category Pareto by GMV](power-bi/screenshots/03a_category_pareto_top_gmv.png)


### Page 4 — Customer Retention & Repurchase

RFM segment landscape, recency mix, cumulative second-purchase conversion and repeat-buyer inactivity.

**Overview — Top 5 RFM Segments by GMV**

![Customer retention and repurchase](power-bi/screenshots/04_customer_retention_repurchase.png)

**Alternative View — Bottom 6 RFM Segments by GMV**

The Bottom 6 bookmark displays purchase recency distributions across lower-GMV segments, supporting lifecycle-based customer prioritization.

![Bottom 6 RFM recency mix](power-bi/screenshots/04a_rfm_bottom6_recency_mix.png)


**Power BI features demonstrated:**

- Dynamic DAX measures and comparable-period YoY calculations
- Bookmark-based switching between analytical views
- Interactive slicers and filter-reset functionality
- Country-to-state and brand-to-product drill-down
- Filter-responsive rankings and RFM segment views


## 6. Methodology & validation

- GMV = sum of eligible item sale prices; Estimated gross profit = sum of eligible item sale prices less product cost. Gross margin = estimated gross profit / GMV.
- GMV = purchasing customers × purchase frequency × AOV. AOV = GMV / distinct eligible orders; ASP = GMV / eligible units.
- Price tiers for Jeans and Outerwear & Coats use category-specific sales-weighted P25, P75 and P95 thresholds. Tier shares are based on eligible units within each category and buyer gender.
- RFM uses percentile ranks for recency, frequency and monetary value at the May 9, 2024 snapshot. The supplied mapping contains 125 unique score combinations across 11 segment labels.
- Cohorts use the first valid order quarter; partial Q2 2024 is excluded from full-quarter comparisons. The 180-day repurchase denominator requires complete follow-up.
- Python checks primary keys, foreign keys, order/item statuses and item counts; SQL checks imported data and analytical metrics. Power BI includes dedicated QA reference tables for YTD, quarterly YoY, gender ASP and price tiers.

## 7. Strategic recommendations

| Priority | Proposed action | Evaluation metric |
|---|---|---|
| Early retention | Test time-based follow-up to encourage a second purchase | 180-day second-purchase conversion (mature cohorts) |
| Product and basket value | Test complementary recommendations and profit-aware assortment initiatives | Estimated gross profit per order, AOV, gross margin |
| Lifecycle engagement | Test targeted engagement and win-back campaigns based on recency, frequency and historical spend | Repeat purchase and reactivation rates |
| Geographic prioritization | Focus on core markets and validate selected expansion opportunities before scaling | Incremental gross profit and buyer-level performance |

These are proposed tests; incremental campaign effects cannot be established from the historical descriptive data alone.

## 8. Limitations

- **Fictitious historical dataset:** Results are specific to the supplied snapshot and should not be generalized to a real retailer without validation.
- **Profit proxy:** Estimated gross profit excludes shipping, marketing and overhead costs. Processing and Shipped orders are eligible under the project definition; GMV is not recognized net revenue.
- **Time coverage:** May 2024 is partial; recent customers may not have sufficient follow-up. Use comparable periods and mature cohorts.
- **Data quality:** The notebook documents 35,440 item-level shipment chronology flags. Order-level timestamps are used for time, cohort and recency analyses rather than item-level shipment lead times.
- **Gender and assortment:** Buyer gender and product department align in eligible transactions; independent gender effects cannot be isolated.
- **Scope and causality:** Website events, campaign costs, inventory and fulfillment analysis are outside scope. The study does not establish CAC, ROAS, causal marketing lift or predicted lifetime value.
- **Reproduction:** Raw/cleaned CSVs and SQL database setup are not bundled; the notebook and mapping support recreation, but local connections and imports must be configured.



## 9. Repository Structure

```text
.
├── README.md
├── docs/
│   ├── business_problem_framing.pdf
│   ├── business_problem_tree.png
│   └── the_look_data_dictionary_preprocessing.xlsx
├── notebooks/
│   └── the_look_data_preprocessing_eda.ipynb
├── sql/
│   ├── the_look_sql_validation_analysis.sql
│   └── the_look_rfm_segment_mapping.csv
├── power-bi/
│   ├── the_look_analytics_dashboard.pbix
│   └── screenshots/
│       ├── 01_sales_performance.png
│       ├── 01a_monthly_performance_trend.png
│       ├── 01b_sales_growth_drivers_2024_ytd.png
│       ├── 02_country_customer_performance.png
│       ├── 03_product_performance.png
│       ├── 03a_category_pareto_top_gmv.png
│       ├── 04_customer_retention_repurchase.png
│       └── 04a_rfm_bottom6_recency_mix.png
└── presentation/
    └── the_look_ecommerce_analysis.pdf
```

## 10. How to review or reproduce

**Quick review:** Read the presentation and explore the PBIX (Power BI Desktop). View the notebook and SQL script for methodology and validation logic.

**Reproduction:**

1. Obtain the four CSV source files referenced in the Kaggle notebook and adjust file paths if running locally.
2. Run the notebook through Part E to export the four `TLEcom_*_cleaned.csv` tables. Use the same dataset snapshot.
3. Import the cleaned tables into SQL Server with appropriate column types; load `the_look_rfm_segment_mapping.csv` as the mapping table with `Segment` and `Scores` columns.
4. Adjust the database/schema references, including `TheHauData_Track1.dbo.Case_study_Dim_ranking_RFM`, to match the local environment. Run the SQL validation and analysis sections.
5. Open the PBIX in a compatible version of Power BI Desktop. Use the saved report data for review; to refresh, configure the local SQL Server/data source connections and verify relationships, filters and measures against the QA outputs.

This repository documents an analytical capstone, not an automated one-click deployment.
