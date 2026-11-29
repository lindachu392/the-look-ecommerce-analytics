/*==========================================================
  POST-IMPORT DATA VALIDATION
  Database: "TheLookEcommerce."
  Purpose: Validate Python-cleaned data imported into SQL
==========================================================*/
-- ========================================================
-- 1. DATABASE & TABLE ROW COUNT VALIDATION
-- ========================================================
SELECT DB_NAME() AS Current_Database;

SELECT 'Users' AS Table_Name,
       COUNT(*) AS Actual_Rows,
       100000 AS Expected_Rows,
       CASE WHEN COUNT(*) = 100000 THEN 'PASS' ELSE 'REVIEW' END AS Result
FROM   dbo.TLEcom_users_cleaned
UNION ALL
SELECT 'Products',
       COUNT(*),
       29120,
       CASE WHEN COUNT(*) = 29120 THEN 'PASS' ELSE 'REVIEW' END
FROM   dbo.TLEcom_products_cleaned
UNION ALL
SELECT 'Orders',
       COUNT(*),
       124814,
       CASE WHEN COUNT(*) = 124814 THEN 'PASS' ELSE 'REVIEW' END
FROM   dbo.TLEcom_orders_cleaned
UNION ALL
SELECT 'Order Items',
       COUNT(*),
       180862,
       CASE WHEN COUNT(*) = 180862 THEN 'PASS' ELSE 'REVIEW' END
FROM   dbo.TLEcom_order_items_cleaned;

-- ========================================================
-- 2. PRIMARY KEY UNIQUENESS & NULL VALIDATION
-- ========================================================
SELECT 'Users' AS Table_Name,
       COUNT(*) AS Total_Rows,
       COUNT(DISTINCT id) AS Unique_IDs,
       COUNT(*) - COUNT(id) AS Missing_PK,
       COUNT(id) - COUNT(DISTINCT id) AS Duplicate_PK
FROM   dbo.TLEcom_users_cleaned
UNION ALL
SELECT 'Products',
       COUNT(*),
       COUNT(DISTINCT id),
       COUNT(*) - COUNT(id),
       COUNT(id) - COUNT(DISTINCT id)
FROM   dbo.TLEcom_products_cleaned
UNION ALL
SELECT 'Orders',
       COUNT(*),
       COUNT(DISTINCT order_id),
       COUNT(*) - COUNT(order_id),
       COUNT(order_id) - COUNT(DISTINCT order_id)
FROM   dbo.TLEcom_orders_cleaned
UNION ALL
SELECT 'Order Items',
       COUNT(*),
       COUNT(DISTINCT id),
       COUNT(*) - COUNT(id),
       COUNT(id) - COUNT(DISTINCT id)
FROM   dbo.TLEcom_order_items_cleaned;

-- ========================================================
-- 3. MISSING VALUE PRESERVATION
-- ========================================================
-- 3.1 Orders & Order Items: Lifecycle Timestamps
SELECT 'Orders' AS Table_Name,
       SUM(CASE WHEN created_at IS NULL THEN 1 ELSE 0 END) AS Missing_Created,
       SUM(CASE WHEN shipped_at IS NULL THEN 1 ELSE 0 END) AS Missing_Shipped,
       SUM(CASE WHEN delivered_at IS NULL THEN 1 ELSE 0 END) AS Missing_Delivered,
       SUM(CASE WHEN returned_at IS NULL THEN 1 ELSE 0 END) AS Missing_Returned
FROM   dbo.TLEcom_orders_cleaned
UNION ALL
SELECT 'Order Items',
       SUM(CASE WHEN created_at IS NULL THEN 1 ELSE 0 END),
       SUM(CASE WHEN shipped_at IS NULL THEN 1 ELSE 0 END),
       SUM(CASE WHEN delivered_at IS NULL THEN 1 ELSE 0 END),
       SUM(CASE WHEN returned_at IS NULL THEN 1 ELSE 0 END)
FROM   dbo.TLEcom_order_items_cleaned;

-- 3.2 Users: Missing City & Country Standardization
SELECT SUM(CASE WHEN city = 'Unknown' THEN 1 ELSE 0 END) AS Unknown_Cities,
       SUM(CASE WHEN country IN (N'Brasil', N'España', N'Deutschland') THEN 1 ELSE 0 END) AS Unstandardized_Countries
FROM   dbo.TLEcom_users_cleaned;

-- 3.3 Products: Missing Name & Brand
SELECT SUM(CASE WHEN name = 'Unknown' THEN 1 ELSE 0 END) AS Unknown_Names,
       SUM(CASE WHEN brand = 'Unknown' THEN 1 ELSE 0 END) AS Unknown_Brands
FROM   dbo.TLEcom_products_cleaned;

-- ========================================================
-- 4. FOREIGN KEY / REFERENTIAL INTEGRITY VALIDATION
-- ========================================================
SELECT 'Order Items -> Orders' AS Relationship,
       COUNT(*) AS Unmatched_Records
FROM   dbo.TLEcom_order_items_cleaned AS oi
       LEFT OUTER JOIN
       dbo.TLEcom_orders_cleaned AS o
       ON oi.order_id = o.order_id
WHERE  o.order_id IS NULL
UNION ALL
SELECT 'Order Items -> Products',
       COUNT(*)
FROM   dbo.TLEcom_order_items_cleaned AS oi
       LEFT OUTER JOIN
       dbo.TLEcom_products_cleaned AS p
       ON oi.product_id = p.id
WHERE  p.id IS NULL
UNION ALL
SELECT 'Order Items -> Users',
       COUNT(*)
FROM   dbo.TLEcom_order_items_cleaned AS oi
       LEFT OUTER JOIN
       dbo.TLEcom_users_cleaned AS u
       ON oi.user_id = u.id
WHERE  u.id IS NULL
UNION ALL
SELECT 'Orders -> Users',
       COUNT(*)
FROM   dbo.TLEcom_orders_cleaned AS o
       LEFT OUTER JOIN
       dbo.TLEcom_users_cleaned AS u
       ON o.user_id = u.id
WHERE  u.id IS NULL;

-- ========================================================
-- 5. DATA TYPES & DATETIME VERIFICATION
-- ========================================================
SELECT   TABLE_NAME,
         COLUMN_NAME,
         DATA_TYPE,
         DATETIME_PRECISION,
         IS_NULLABLE
FROM     INFORMATION_SCHEMA.COLUMNS
WHERE    TABLE_NAME IN ('TLEcom_users_cleaned', 'TLEcom_products_cleaned', 'TLEcom_orders_cleaned', 'TLEcom_order_items_cleaned')
         AND COLUMN_NAME IN ('created_at', 'shipped_at', 'delivered_at', 'returned_at')
ORDER BY TABLE_NAME, ORDINAL_POSITION;

-- ========================================================
-- 6. DATE COVERAGE & KNOWN DATA QUALITY LIMITATION
-- ========================================================
-- 6.1 Order-Level Date Coverage
SELECT MIN(created_at) AS Earliest_Order_Date,
       MAX(created_at) AS Latest_Order_Date
FROM   dbo.TLEcom_orders_cleaned;

-- 6.2 Known Item-Level Chronology Flags
SELECT COUNT(*) AS Total_Item_Records,
       SUM(CASE WHEN shipped_at < created_at THEN 1 ELSE 0 END) AS Shipped_Before_Created
FROM   dbo.TLEcom_order_items_cleaned;

-- ========================================================
-- END OF POST-IMPORT DATA VALIDATION
-- ========================================================
/*==========================================================
  POWER BI DATA PREPARATION & ANALYTICAL VALIDATION
  Purpose: Build analytical datasets for Power BI and run supporting customer, retention, and sales KPI checks. 
==========================================================*/
-- ========================================================
-- 1.1. POWER BI TRANSACTION-LEVEL DATASET 
--Purpose: Join order items to orders, products and users to assemble item-level transaction, product and buyer attributes 
-- ========================================================
SELECT t2.created_at AS order_date,
       --------User information
       t1.[user_id] AS user_id,
       t4.age,
       t4.gender,
       t4.city,
       t4.[state],
       t4.country AS country,
       --------Order information
       t1.order_id AS order_id,
       t1.id AS item_id,
       t2.[status],
       --------Product information
       t3.category,
       t3.name,
       t3.brand,
       t3.retail_price,
       t3.cost
FROM   TLEcom_order_items_cleaned AS t1
       INNER JOIN
       TLEcom_orders_cleaned AS t2
       ON t1.order_id = t2.order_id
       INNER JOIN
       TLEcom_products_cleaned AS t3
       ON t1.product_id = t3.id
       INNER JOIN
       TLEcom_users_cleaned AS t4
       ON t4.id = t2.[user_id]
WHERE  t1.[status] <> 'Cancelled';

-- ========================================================
-- 1.2. RFM CUSTOMER SEGMENTATION
--Purpose:  Summarize each buyer's last purchase date, distinct order frequency and item-level monetary value; 
--          derive percentile-based R/F/M scores and map composite scores to segment labels using the RFM ranking lookup table.
-- ========================================================
WITH   base
AS     (SELECT   t1.[user_id],
                 MAX(t2.created_at) AS latest_pur_date,
                 COUNT(DISTINCT t1.order_id) AS Frequency,
                 SUM(sale_price) AS Monetary
        FROM     TLEcom_order_items_cleaned AS t1
                 INNER JOIN
                 TLEcom_orders_cleaned AS t2
                 ON t1.order_id = t2.order_id
        WHERE    t2.[status] <> 'Cancelled'
                 AND t2.[status] <> 'Returned'
        GROUP BY t1.[user_id]),
       RFM_base
AS     (SELECT [user_id],
               Frequency,
               Monetary,
               DATEDIFF(DAY, latest_pur_date, (SELECT MAX(created_at)
                                               FROM   TLEcom_orders_cleaned
                                               WHERE  [status] <> 'Cancelled'
                                                      AND [status] <> 'Returned')) AS Recency
        FROM   base),
       Ranking_RFM
AS     (SELECT *,
               PERCENT_RANK() OVER (ORDER BY Recency DESC) AS Recency_pct,
               PERCENT_RANK() OVER (ORDER BY Frequency) AS Frequency_pct,
               PERCENT_RANK() OVER (ORDER BY Monetary) AS Monetary_pct
        FROM   RFM_base),
       RFM_score
AS     (SELECT [user_id],
               Recency,
               CASE WHEN Recency_pct <= 0.2 THEN 1 WHEN Recency_pct <= 0.4 THEN 2 WHEN Recency_pct <= 0.6 THEN 3 WHEN Recency_pct <= 0.8 THEN 4 ELSE 5 END AS Recency_score,
               Frequency,
               CASE WHEN Frequency_pct <= 0.2 THEN 1 WHEN Frequency_pct <= 0.4 THEN 2 WHEN Frequency_pct <= 0.6 THEN 3 WHEN Frequency_pct <= 0.8 THEN 4 ELSE 5 END AS Frequency_score,
               Monetary,
               CASE WHEN Monetary_pct <= 0.2 THEN 1 WHEN Monetary_pct <= 0.4 THEN 2 WHEN Monetary_pct <= 0.6 THEN 3 WHEN Monetary_pct <= 0.8 THEN 4 ELSE 5 END AS Monetary_score
        FROM   Ranking_RFM),
       RFM_remark
AS     (SELECT *,
               CONCAT(Recency_score, Frequency_score, Monetary_score) AS RFM_score
        FROM   RFM_score)
SELECT t1.*,
       t2.*
FROM   RFM_remark AS t1
       LEFT OUTER JOIN
       TheHauData_Track1.dbo.Case_study_Dim_ranking_RFM AS t2
       ON t1.RFM_score = t2.Scores;

-- ========================================================
-- 1.3. 180-DAY SECOND-PURCHASE ELIGIBILITY & CONVERSION 
--Purpose: Sequence each buyer's valid orders, identify their
--          first and second purchases, and flag whether they had
--          180 days of follow-up and repurchased within 180 days.
-- ========================================================
WITH   ValidOrders
AS     (SELECT   o.user_id,
                 o.order_id,
                 MIN(o.created_at) AS order_date
        FROM     dbo.TLEcom_orders_cleaned AS o
                 INNER JOIN
                 dbo.TLEcom_order_items_cleaned AS oi
                 ON o.order_id = oi.order_id
        WHERE    o.status IN ('Complete', 'Shipped', 'Processing')
                 AND o.created_at >= '2019-01-01'
                 AND o.created_at < '2024-05-10'
                 AND o.user_id IS NOT NULL
        GROUP BY o.user_id, o.order_id),
       OrderSequence
AS     (SELECT user_id,
               order_id,
               order_date,
               ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY order_date, order_id) AS order_no
        FROM   ValidOrders),
       FirstTwo
AS     (SELECT   user_id,
                 MAX(CASE WHEN order_no = 1 THEN CAST (order_date AS DATE) END) AS first_valid_order_date,
                 MAX(CASE WHEN order_no = 2 THEN CAST (order_date AS DATE) END) AS second_valid_order_date
        FROM     OrderSequence
        WHERE    order_no <= 2
        GROUP BY user_id)
SELECT user_id,
       first_valid_order_date,
       second_valid_order_date,
       CASE WHEN DATEDIFF(DAY, first_valid_order_date, '2024-05-09') >= 180 THEN 1 ELSE 0 END AS eligible_180,
       CASE WHEN DATEDIFF(DAY, first_valid_order_date, '2024-05-09') >= 180
                 AND second_valid_order_date IS NOT NULL
                 AND DATEDIFF(DAY, first_valid_order_date, second_valid_order_date) BETWEEN 0 AND 180 THEN 1 ELSE 0 END AS converted_180
FROM   FirstTwo;

-- ========================================================
-- 2. QUARTERLY CUSTOMER COHORT RETENTION
--Purpose:  Assign buyers to their first valid-order quarter,
--          aggregate activity in subsequent calendar quarters,
--          and calculate the active-buyer share of cohort size
-- ========================================================
WITH     User_Cohort
AS       (-- Step 1: Identify 1st purchase quarter for each user 
          SELECT   user_id,
                   CAST (DATEADD(quarter, DATEDIFF(quarter, 0, MIN(created_at)), 0) AS DATE) AS cohort_quarter
          FROM     TLEcom_orders_cleaned
          WHERE    status NOT IN ('Cancelled', 'Returned')
          GROUP BY user_id),
         User_Activities
AS       (-- Step 2: Calculate GMV & Orders each users,broken down by the quarter in which the transactions occurred.
          SELECT   t1.user_id,
                   CAST (DATEADD(quarter, DATEDIFF(quarter, 0, t2.created_at), 0) AS DATE) AS activity_quarter,
                   SUM(t1.sale_price) AS GMV,
                   COUNT(DISTINCT t2.order_id) AS Orders
          FROM     TLEcom_order_items_cleaned AS t1
                   INNER JOIN
                   TLEcom_orders_cleaned AS t2
                   ON t1.order_id = t2.order_id
          WHERE    t2.status NOT IN ('Cancelled', 'Returned')
          GROUP BY t1.user_id, CAST (DATEADD(quarter, DATEDIFF(quarter, 0, t2.created_at), 0) AS DATE)),
         Raw_Data_For_Cohort
AS       (-- Step 3: Join Cohort (first quarter) with Activity (transaction quarter) to calculate the number of quarters that have elapsed.
          SELECT uc.cohort_quarter,
                 ua.activity_quarter,
                 DATEDIFF(quarter, uc.cohort_quarter, ua.activity_quarter) AS quarters_since_base,
                 ua.user_id,
                 ua.GMV,
                 ua.Orders
          FROM   User_Cohort AS uc
                 INNER JOIN
                 User_Activities AS ua
                 ON uc.user_id = ua.user_id),
         Cohort_Result
AS       (-- Step 4: Group by cohort and quarterly intervals to count user retention
          SELECT   cohort_quarter,
                   quarters_since_base,
                   COUNT(DISTINCT user_id) AS Customers,
                   SUM(Orders) AS Orders,
                   SUM(GMV) AS GMV
          FROM     Raw_Data_For_Cohort
          GROUP BY cohort_quarter, quarters_since_base)
SELECT   -- Step 5: Calculate the Retention Rate by dividing the number of customers by the number of customers at the base point (quarters_since_base = 0).
         t1.cohort_quarter,
         t1.quarters_since_base,
         t1.Customers,
         t1.Orders,
         t1.GMV,
         t2.Customers AS base_customers,
         CAST (t1.Customers * 1.0 / t2.Customers AS DECIMAL (10, 4)) AS retention_rate
FROM     Cohort_Result AS t1
         LEFT OUTER JOIN
         (SELECT cohort_quarter,
                 Customers
          FROM   Cohort_Result
          WHERE  quarters_since_base = 0) AS t2
         ON t1.cohort_quarter = t2.cohort_quarter
ORDER BY t1.cohort_quarter, t1.quarters_since_base;


GO
-- ========================================================
-- 3. CUMULATIVE SECOND-PURCHASE CONVERSION (30/60/90/180 DAYS)
-- Purpose: Measure how quickly eligible first-time buyers place
--          their second valid order within fixed follow-up windows.
-- ========================================================
DECLARE @SnapshotDate AS DATE = '2024-05-09';

DECLARE @Cutoff AS DATE = DATEADD(DAY, 1, @SnapshotDate);

WITH     ValidOrders
AS       (SELECT   oi.user_id,
                   oi.order_id,
                   MIN(o.created_at) AS order_date
          FROM     TLEcom_order_items_cleaned AS oi
                   INNER JOIN
                   TLEcom_orders_cleaned AS o
                   ON oi.order_id = o.order_id
          WHERE    o.status NOT IN ('Cancelled', 'Returned')
                   AND o.created_at >= '2019-01-01'
                   AND o.created_at < @Cutoff
                   AND oi.user_id IS NOT NULL
          GROUP BY oi.user_id, oi.order_id),
         OrderSequence
AS       (SELECT user_id,
                 order_id,
                 order_date,
                 ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY order_date, order_id) AS order_no
          FROM   ValidOrders),
         FirstSecond
AS       (SELECT   user_id,
                   MAX(CASE WHEN order_no = 1 THEN order_date END) AS first_order_date,
                   MAX(CASE WHEN order_no = 2 THEN order_date END) AS second_order_date
          FROM     OrderSequence
          WHERE    order_no <= 2
          GROUP BY user_id),
         CustomerTimeline
AS       (SELECT user_id,
                 CAST (first_order_date AS DATE) AS first_date,
                 CAST (second_order_date AS DATE) AS second_date,
                 CASE WHEN second_order_date IS NOT NULL THEN DATEDIFF(DAY, CAST (first_order_date AS DATE), CAST (second_order_date AS DATE)) END AS days_to_second
          FROM   FirstSecond),
         MaturedCustomers
AS       (SELECT *
          FROM   CustomerTimeline
          WHERE  DATEDIFF(DAY, first_date, @SnapshotDate) >= 180)
SELECT   w.days_window AS Days_After_First_Order,
         COUNT(*) AS Eligible_Customers,
         SUM(CASE WHEN days_to_second <= w.days_window THEN 1 ELSE 0 END) AS Second_Purchase_Customers,
         CAST (100.0 * SUM(CASE WHEN days_to_second <= w.days_window THEN 1 ELSE 0 END) / NULLIF (COUNT(*), 0) AS DECIMAL (6, 2)) AS Second_Purchase_Rate_Pct
FROM     MaturedCustomers
         CROSS JOIN (VALUES (30), (60), (90), (180)) AS w(days_window)
GROUP BY w.days_window
ORDER BY w.days_window;


GO
-- ========================================================
-- 4. SECOND-PURCHASE CONVERSION BY FIRST-ORDER CATEGORY
-- Purpose: Compare cumulative second-purchase conversion across
--          categories purchased in a buyer's first valid order. 
-- Result: Observed conversion rates are broadly similar across reviewed categories. 
-- ========================================================
DECLARE @SnapshotDate AS DATE = '2024-05-09';

DECLARE @Cutoff AS DATE = DATEADD(DAY, 1, @SnapshotDate);

WITH     ValidItems
AS       (SELECT oi.user_id,
                 oi.order_id,
                 oi.product_id,
                 o.created_at AS order_date
          FROM   TLEcom_order_items_cleaned AS oi
                 INNER JOIN
                 TLEcom_orders_cleaned AS o
                 ON oi.order_id = o.order_id
          WHERE  o.status NOT IN ('Cancelled', 'Returned')
                 AND o.created_at >= '2019-01-01'
                 AND o.created_at < @Cutoff
                 AND oi.user_id IS NOT NULL),
         ValidOrders
AS       (SELECT   user_id,
                   order_id,
                   MIN(order_date) AS order_date
          FROM     ValidItems
          GROUP BY user_id, order_id),
         OrderSequence
AS       (SELECT user_id,
                 order_id,
                 order_date,
                 ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY order_date, order_id) AS order_no
          FROM   ValidOrders),
         FirstTwo
AS       (SELECT   user_id,
                   MAX(CASE WHEN order_no = 1 THEN order_id END) AS first_order_id,
                   MAX(CASE WHEN order_no = 1 THEN order_date END) AS first_date,
                   MAX(CASE WHEN order_no = 2 THEN order_date END) AS second_date
          FROM     OrderSequence
          WHERE    order_no <= 2
          GROUP BY user_id),
         FirstOrderCategories
AS       (SELECT DISTINCT f.user_id,
                          p.category
          FROM   FirstTwo AS f
                 INNER JOIN
                 ValidItems AS vi
                 ON vi.user_id = f.user_id
                    AND vi.order_id = f.first_order_id
                 INNER JOIN
                 dbo.TLEcom_products_cleaned AS p
                 ON p.id = vi.product_id
          WHERE  p.category IS NOT NULL),
         EligibleCustomers
AS       (SELECT f.user_id,
                 f.first_date,
                 f.second_date,
                 c.category
          FROM   FirstTwo AS f
                 INNER JOIN
                 FirstOrderCategories AS c
                 ON f.user_id = c.user_id
          WHERE  DATEDIFF(DAY, CAST (f.first_date AS DATE), @SnapshotDate) >= 180)
SELECT   e.category AS First_Order_Category,
         w.days_window AS Days_After_First_Order,
         COUNT(*) AS Eligible_Customers,
         SUM(CASE WHEN e.second_date IS NOT NULL
                       AND DATEDIFF(DAY, CAST (e.first_date AS DATE), CAST (e.second_date AS DATE)) <= w.days_window THEN 1 ELSE 0 END) AS Second_Purchase_Customers,
         CAST (100.0 * SUM(CASE WHEN e.second_date IS NOT NULL
                                     AND DATEDIFF(DAY, CAST (e.first_date AS DATE), CAST (e.second_date AS DATE)) <= w.days_window THEN 1 ELSE 0 END) / NULLIF (COUNT(*), 0) AS DECIMAL (6, 2)) AS Second_Purchase_Rate_Pct
FROM     EligibleCustomers AS e
         CROSS JOIN (VALUES (30), (60), (90), (180)) AS w(days_window)
GROUP BY e.category, w.days_window
ORDER BY e.category, w.days_window;

-- ============================================================
-- 5. SALES PERFORMANCE | FULL YEAR & 2024 YTD (1-Jan -> 9-May) VALIDATION
-- Purpose: Independently validate Power BI sales KPIs and their
--          prior-year comparisons using SQL Server source tables.
-- ============================================================
WITH     Base
AS       (SELECT o.created_at AS order_date,
                 o.order_id,
                 o.user_id,
                 oi.sale_price,
                 p.cost
          FROM   dbo.TLEcom_orders_cleaned AS o
                 INNER JOIN
                 dbo.TLEcom_order_items_cleaned AS oi
                 ON o.order_id = oi.order_id
                 INNER JOIN
                 dbo.TLEcom_products_cleaned AS p
                 ON oi.product_id = p.id
                 INNER JOIN
                 dbo.TLEcom_users_cleaned AS u
                 ON o.user_id = u.id
          WHERE  o.status IN ('Complete', 'Shipped', 'Processing')),
-- DEFINE CURRENT & PRIOR PERIODS
         Periods
AS       (SELECT y.Report_Year,
                 DATEFROMPARTS(y.Report_Year, 1, 1) AS CY_Start,
                 CASE WHEN y.Report_Year = 2024 THEN CAST ('2024-05-10' AS DATE) ELSE DATEFROMPARTS(y.Report_Year + 1, 1, 1) END AS CY_End_Exclusive,
                 DATEFROMPARTS(y.Report_Year - 1, 1, 1) AS PY_Start,
                 CASE WHEN y.Report_Year = 2024 THEN CAST ('2023-05-10' AS DATE) ELSE DATEFROMPARTS(y.Report_Year, 1, 1) END AS PY_End_Exclusive
          FROM   (VALUES (2019), (2020), (2021), (2022), (2023), (2024)) AS y(Report_Year)),
--CALCULATE CURRENT & PRIOR METRICS
         Comparison
AS       (SELECT p.Report_Year,
                 cy.Orders AS CY_Orders,
                 py.Orders AS PY_Orders,
                 cy.Customers AS CY_Customers,
                 py.Customers AS PY_Customers,
                 cy.GMV AS CY_GMV,
                 py.GMV AS PY_GMV,
                 cy.Profit AS CY_Profit,
                 py.Profit AS PY_Profit
          FROM   Periods AS p
                 CROSS APPLY (SELECT COUNT(DISTINCT b.order_id) AS Orders,
                                     COUNT(DISTINCT b.user_id) AS Customers,
                                     SUM(b.sale_price) AS GMV,
                                     SUM(b.sale_price - b.cost) AS Profit
                              FROM   Base AS b
                              WHERE  b.order_date >= p.CY_Start
                                     AND b.order_date < p.CY_End_Exclusive) AS cy
                 CROSS APPLY (SELECT COUNT(DISTINCT b.order_id) AS Orders,
                                     COUNT(DISTINCT b.user_id) AS Customers,
                                     SUM(b.sale_price) AS GMV,
                                     SUM(b.sale_price - b.cost) AS Profit
                              FROM   Base AS b
                              WHERE  b.order_date >= p.PY_Start
                                     AND b.order_date < p.PY_End_Exclusive) AS py)
SELECT   --FINAL RESULTS
         Report_Year,
         CAST (CY_GMV AS DECIMAL (19, 2)) AS GMV,
         CAST (PY_GMV AS DECIMAL (19, 2)) AS PY_GMV,
         CAST (100.0 * (CY_GMV - PY_GMV) / NULLIF (PY_GMV, 0) AS DECIMAL (10, 2)) AS GMV_YoY_Pct,
         CAST (CY_Profit AS DECIMAL (19, 2)) AS Profit,
         CAST (PY_Profit AS DECIMAL (19, 2)) AS PY_Profit,
         CAST (100.0 * (CY_Profit - PY_Profit) / NULLIF (PY_Profit, 0) AS DECIMAL (10, 2)) AS Profit_YoY_Pct,
         CY_Orders AS Orders,
         CASE WHEN Report_Year = 2019 THEN NULL ELSE PY_Orders END AS PY_Orders,
         CAST (100.0 * (CY_Orders - PY_Orders) / NULLIF (PY_Orders, 0) AS DECIMAL (10, 2)) AS Orders_YoY_Pct,
         CY_Customers AS Customers,
         CASE WHEN Report_Year = 2019 THEN NULL ELSE PY_Customers END AS PY_Customers,
         CAST (100.0 * (CY_Customers - PY_Customers) / NULLIF (PY_Customers, 0) AS DECIMAL (10, 2)) AS Customers_YoY_Pct,
         CAST (100.0 * CY_Profit / NULLIF (CY_GMV, 0) AS DECIMAL (10, 2)) AS Profit_Margin_Pct,
         CAST (100.0 * PY_Profit / NULLIF (PY_GMV, 0) AS DECIMAL (10, 2)) AS PY_Profit_Margin_Pct,
         CAST (100.0 * (CY_Profit / NULLIF (CY_GMV, 0) - PY_Profit / NULLIF (PY_GMV, 0)) AS DECIMAL (10, 2)) AS Margin_Delta_pp
FROM     Comparison
ORDER BY Report_Year;