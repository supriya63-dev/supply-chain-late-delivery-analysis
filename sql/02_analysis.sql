-- supply chain late delivery analysis
-- late = actual shipping days above scheduled days (is_late = 1)
-- is_canceled = 1 covers cancelled and suspected-fraud items, late % leaves them out

USE supply_chain;

-- 1. totals on all items (cancelled and fraud-flagged items included)
SELECT
    COUNT(DISTINCT order_id)                                    AS total_orders,
    ROUND(SUM(sales), 0)                                        AS total_sales,
    ROUND(SUM(order_profit_per_order), 0)                       AS total_profit,
    ROUND(100.0 * SUM(order_profit_per_order) / SUM(sales), 2)  AS profit_margin_pct
FROM supply_chain_data;

-- 2. late delivery % on non-cancelled items
SELECT COUNT(*)                                   AS non_cancelled_items,
       ROUND(100.0 * SUM(is_late) / COUNT(*), 1)  AS late_delivery_pct
FROM supply_chain_data
WHERE is_canceled = 0;

-- 3. average delay in days, late items only
SELECT ROUND(AVG(delay_days), 2) AS avg_delay_days,
       COUNT(*)                  AS late_items
FROM supply_chain_data
WHERE is_late = 1;

-- 4. what is inside the is_canceled flag?
SELECT order_status,
       COUNT(*) AS items,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM supply_chain_data), 2) AS pct_of_all_items
FROM supply_chain_data
WHERE is_canceled = 1
GROUP BY order_status;

-- 5. cancelled + fraud-flagged items as a share of all items
SELECT ROUND(100.0 * SUM(is_canceled) / COUNT(*), 2) AS cancelled_or_fraud_pct
FROM supply_chain_data;

-- 6. late % and scheduled vs actual days by shipping mode
SELECT
    shipping_mode,
    COUNT(*)                                                    AS active_items,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)          AS volume_share_pct,
    ROUND(100.0 * SUM(is_late) / COUNT(*), 1)                   AS late_pct,
    ROUND(AVG(days_scheduled), 2)                               AS avg_scheduled_days,
    ROUND(AVG(days_real), 2)                    AS avg_actual_days
FROM supply_chain_data
WHERE is_canceled = 0
GROUP BY shipping_mode
ORDER BY late_pct DESC;


-- 7. late % by month
SELECT YEAR(order_date)  AS yr,
       MONTH(order_date) AS mo,
       COUNT(DISTINCT order_id) AS orders,
       ROUND(SUM(sales), 0)     AS sales,
       ROUND(100.0 * SUM(CASE WHEN is_canceled = 0 THEN is_late ELSE NULL END) /
             SUM(CASE WHEN is_canceled = 0 THEN 1 ELSE NULL END), 1) AS late_pct
FROM supply_chain_data
GROUP BY YEAR(order_date), MONTH(order_date)
ORDER BY yr, mo;

-- 8. row counts and dates after loading
SELECT COUNT(*)            AS total_rows,
       COUNT(order_date)   AS has_order_date,
       COUNT(shipping_date) AS has_shipping_date
FROM supply_chain_data;

-- 9. are any late items also cancelled?
SELECT SUM(is_canceled = 1) AS cancelled_among_late
FROM supply_chain_data
WHERE is_late = 1;

-- 10. share of items with an open order status
SELECT ROUND(100.0 * SUM(order_status IN
       ('PENDING_PAYMENT','PROCESSING','PENDING','ON_HOLD','PAYMENT_REVIEW')) / COUNT(*), 1)
       AS open_status_pct
FROM supply_chain_data;

-- 11. does delay_days behave as assumed? first class should show min = max = 1
SELECT shipping_mode,
       MIN(delay_days) AS min_d,
       MAX(delay_days) AS max_d,
       ROUND(AVG(delay_days), 2) AS avg_d
FROM supply_chain_data
WHERE is_canceled = 0
GROUP BY shipping_mode;

-- 12. how many items fall on each delay day, by mode
SELECT shipping_mode, delay_days, COUNT(*) AS items
FROM supply_chain_data
WHERE is_canceled = 0
GROUP BY shipping_mode, delay_days
ORDER BY shipping_mode, delay_days;

-- scenario only, not a finding: a longer promise lowers late % by definition,
-- no parcel gets faster in the two queries below

-- 13. late % if first class promise +1 day and second class promise +2 days
SELECT
    ROUND(100.0 * SUM(
        CASE
            WHEN shipping_mode = 'First Class'  AND delay_days > 1 THEN 1
            WHEN shipping_mode = 'Second Class' AND delay_days > 2 THEN 1
            WHEN shipping_mode NOT IN ('First Class', 'Second Class') AND is_late = 1 THEN 1
            ELSE 0
        END
    ) / COUNT(*), 1) AS simulated_late_pct
FROM supply_chain_data
WHERE is_canceled = 0;

-- 14. late % for 0 to 4 extra promised days, by mode
SELECT
    s.shipping_mode,
    k.extra_days,
    ROUND(100.0 * SUM(CASE WHEN s.delay_days > k.extra_days THEN 1 ELSE 0 END) / COUNT(*), 1) AS simulated_late_pct
FROM supply_chain_data s
CROSS JOIN (
    SELECT 0 AS extra_days UNION ALL SELECT 1 UNION ALL SELECT 2
    UNION ALL SELECT 3 UNION ALL SELECT 4
) k
WHERE s.is_canceled = 0
GROUP BY s.shipping_mode, k.extra_days
ORDER BY s.shipping_mode, k.extra_days;