-- Sample query for BRONZE -> SILVER -> GOLD

-- BRONZE LAYER
SELECT
*
FROM bronze.crm_sales_details
WHERE sls_ord_num IN (
'SO52187',		-- sls_price IS NULL
'SO58623',		-- sls_price <= 0
'SO61562',		-- sls_sales IS NULL
'SO61879',		-- sls_sales != sls_quantity * sls_price
'SO64340',		-- 0 sls_order_dt
'SO69215'		-- sls_sales <= 0, LEN(sls_order_dt) != 8
)
ORDER BY sls_ord_num, sls_prd_key;	-- For easier comparison across tables

-- SILVER LAYER
SELECT
*
FROM silver.crm_sales_details
WHERE sls_ord_num IN (
'SO52187',		-- sls_price IS NULL -> sls_price derived: sls_sales / sls_quantity
'SO58623',		-- sls_price <= 0 -> sls_price derived: sls_sales / sls_quantity
'SO61562',		-- sls_sales IS NULL -> sls_sales derived: sls_quantity * sls_price
'SO61879',		-- sls_sales != sls_quantity * sls_price -> sls_sales derived: sls_quantity * sls_price (Assumption: Quantity and Price are correct)
'SO64340',		-- 0 sls_order_dt -> sls_order_dt set to NULL
'SO69215'		-- sls_sales <= 0, LEN(sls_order_dt) != 8 -> sls_order_dt set to NULL, sls_sales derived: sls_quantity * sls_price
)
ORDER BY sls_ord_num, sls_prd_key;	-- For easier comparison across tables

   --GOLD LAYER
   
   SELECT
   *
   FROM gold.fact_sales
   WHERE order_number IN (
      'SO52187',		-- sls_price IS NULL
      'SO58623',		-- sls_price <= 0
      'SO61562',		-- sls_sales IS NULL
      'SO61879',		-- sls_sales != sls_quantity * sls_price
      'SO64340',		-- 0 sls_order_dt
      'SO69215'		    -- sls_sales <= 0, LEN(sls_order_dt) != 8
   )
   ORDER BY order_number, product_key;	-- For easier comparison across tables
