-- =====================================================
-- ZIPPTO NIGHT OWL
-- FOOD DELIVERY BUSINESS ANALYSIS
-- SQL BUSINESS QUERIES
-- Database: SQLite
-- =====================================================

-- BUSINESS DEFINITIONS:
-- Night: 00:00 to 04:00 IST
-- Launch date: 2026-09-28
-- Analysis uses cleaned delivered orders.
-- Refunds are stored separately.
--
-- REQUIRED TABLES:
-- orders                 : cleaned delivered orders
-- refunds                : refund rows linked by order_id
-- stores                 : store_id, city, night_enabled
-- riders                 : rider_id, city
-- experiment_assignment  : customer_id, experiment_group
-- raw_orders             : original uncleaned order rows
-- cost_rider_by_hour     : hour, rider_cost_per_order


-- =====================================================
-- Q1. TOTAL DELIVERED ORDERS
-- =====================================================

SELECT
    COUNT(*) AS total_delivered_orders
FROM orders;


-- =====================================================
-- Q2. CITY-WISE NET GMV SINCE LAUNCH
-- Net GMV = GMV - Refunds
-- =====================================================

WITH refund_totals AS (
    SELECT
        order_id,
        SUM(ABS(refund_gmv)) AS total_refund
    FROM refunds
    GROUP BY order_id
)

SELECT
    LOWER(TRIM(o.city)) AS city,
    ROUND(
        SUM(o.gmv - COALESCE(r.total_refund, 0)), 2
    ) AS net_gmv
FROM orders o
LEFT JOIN refund_totals r
    ON o.order_id = r.order_id
WHERE datetime(o.created_at) >= '2026-09-28 00:00:00'
GROUP BY LOWER(TRIM(o.city))
ORDER BY net_gmv DESC;


-- =====================================================
-- Q3. NIGHT ORDER SHARE
-- =====================================================

SELECT
    ROUND(
        100.0 * SUM(
            CASE
                WHEN CAST(strftime('%H', created_at) AS INTEGER)
                     BETWEEN 0 AND 3 THEN 1
                ELSE 0
            END
        ) / COUNT(*), 2
    ) AS night_order_share_percentage
FROM orders
WHERE datetime(created_at) >= '2026-09-28 00:00:00';


-- =====================================================
-- Q4. NIGHT VS DAY AVERAGE ORDER VALUE
-- =====================================================

SELECT
    CASE
        WHEN CAST(strftime('%H', created_at) AS INTEGER)
             BETWEEN 0 AND 3 THEN 'Night'
        ELSE 'Day'
    END AS period,

    ROUND(AVG(gmv), 2) AS average_order_value

FROM orders
WHERE datetime(created_at) >= '2026-09-28 00:00:00'
GROUP BY period;


-- =====================================================
-- Q5. NIGHT VS DAY ON-TIME DELIVERY PERCENTAGE
-- =====================================================

SELECT
    CASE
        WHEN CAST(strftime('%H', created_at) AS INTEGER)
             BETWEEN 0 AND 3 THEN 'Night'
        ELSE 'Day'
    END AS period,

    ROUND(
        100.0 * SUM(
            CASE
                WHEN delivered_minutes <= promised_minutes
                THEN 1 ELSE 0
            END
        ) / COUNT(*), 2
    ) AS on_time_percentage

FROM orders
WHERE datetime(created_at) >= '2026-09-28 00:00:00'
  AND delivered_minutes IS NOT NULL
  AND promised_minutes IS NOT NULL
GROUP BY period;


-- =====================================================
-- Q6. NIGHT VS DAY CONTRIBUTION MARGIN PER ORDER
--
-- Net revenue = 22% of (GMV - discount) + delivery fee
-- Packaging = Rs. 7 per order
-- Night store cost = Rs. 2300 per enabled store-night
-- Rider costs are based on order hour.
-- Empty store-nights are included in fixed night costs.
-- =====================================================

WITH RECURSIVE calendar(night_date) AS (
    SELECT DATE('2026-09-28')

    UNION ALL

    SELECT DATE(night_date, '+1 day')
    FROM calendar
    WHERE night_date < (
        SELECT DATE(MAX(created_at))
        FROM orders
    )
),

night_store_cost AS (
    SELECT
        SUM(2300.0) AS total_night_store_cost
    FROM calendar c
    CROSS JOIN stores s
    WHERE LOWER(CAST(s.night_enabled AS TEXT))
          IN ('true', '1')
),

order_costs AS (
    SELECT
        CASE
            WHEN CAST(strftime('%H', o.created_at) AS INTEGER)
                 BETWEEN 0 AND 3 THEN 'Night'
            ELSE 'Day'
        END AS period,

        o.gmv,
        o.discount,
        o.delivery_fee,
        COALESCE(rc.rider_cost_per_order, 0) AS rider_cost

    FROM orders o
    LEFT JOIN cost_rider_by_hour rc
        ON CAST(strftime('%H', o.created_at) AS INTEGER) = rc.hour

    WHERE datetime(o.created_at) >= '2026-09-28 00:00:00'
),

margin_summary AS (
    SELECT
        period,
        COUNT(*) AS total_orders,

        SUM(
            0.22 * (gmv - discount)
            + delivery_fee
            - rider_cost
            - 7.0
        ) AS variable_contribution

    FROM order_costs
    GROUP BY period
)

SELECT
    m.period,
    m.total_orders,

    ROUND(
        (
            m.variable_contribution
            - CASE
                WHEN m.period = 'Night'
                THEN COALESCE(n.total_night_store_cost, 0)
                ELSE 0
              END
        ) / m.total_orders,
        2
    ) AS contribution_margin_per_order

FROM margin_summary m
CROSS JOIN night_store_cost n;


-- =====================================================
-- Q7. CITY WITH MOST NEGATIVE NIGHT CONTRIBUTION MARGIN
-- =====================================================

WITH RECURSIVE calendar(night_date) AS (
    SELECT DATE('2026-09-28')

    UNION ALL

    SELECT DATE(night_date, '+1 day')
    FROM calendar
    WHERE night_date < (
        SELECT DATE(MAX(created_at)) FROM orders
    )
),

city_store_cost AS (
    SELECT
        LOWER(TRIM(s.city)) AS city,
        COUNT(*) * 2300.0 AS total_store_cost
    FROM calendar c
    CROSS JOIN stores s
    WHERE LOWER(CAST(s.night_enabled AS TEXT))
          IN ('true', '1')
    GROUP BY LOWER(TRIM(s.city))
),

city_margin AS (
    SELECT
        LOWER(TRIM(o.city)) AS city,
        COUNT(*) AS night_orders,

        SUM(
            0.22 * (o.gmv - o.discount)
            + o.delivery_fee
            - COALESCE(rc.rider_cost_per_order, 0)
            - 7.0
        ) AS variable_margin

    FROM orders o
    LEFT JOIN cost_rider_by_hour rc
        ON CAST(strftime('%H', o.created_at) AS INTEGER) = rc.hour

    WHERE datetime(o.created_at) >= '2026-09-28 00:00:00'
      AND CAST(strftime('%H', o.created_at) AS INTEGER)
          BETWEEN 0 AND 3

    GROUP BY LOWER(TRIM(o.city))
)

SELECT
    m.city,
    ROUND(
        (m.variable_margin - COALESCE(s.total_store_cost, 0))
        / m.night_orders,
        2
    ) AS night_contribution_margin_per_order

FROM city_margin m
LEFT JOIN city_store_cost s
    ON m.city = s.city
ORDER BY night_contribution_margin_per_order ASC
LIMIT 1;


-- =====================================================
-- Q8. NIGHT CUSTOMER REPEAT RATE
-- =====================================================

WITH customer_night_orders AS (
    SELECT
        customer_id,
        COUNT(*) AS night_orders
    FROM orders
    WHERE datetime(created_at) >= '2026-09-28 00:00:00'
      AND CAST(strftime('%H', created_at) AS INTEGER)
          BETWEEN 0 AND 3
    GROUP BY customer_id
)

SELECT
    COUNT(*) AS night_customers,

    SUM(
        CASE WHEN night_orders >= 2 THEN 1 ELSE 0 END
    ) AS repeat_customers,

    ROUND(
        100.0 * SUM(
            CASE WHEN night_orders >= 2 THEN 1 ELSE 0 END
        ) / COUNT(*), 2
    ) AS night_repeat_rate_percentage

FROM customer_night_orders;


-- =====================================================
-- Q9. NIGHT VS DAY REFUND RATE
-- Refund rate = Refunded GMV / GMV * 100
-- =====================================================

WITH refund_totals AS (
    SELECT
        order_id,
        SUM(ABS(refund_gmv)) AS refund_amount
    FROM refunds
    GROUP BY order_id
)

SELECT
    CASE
        WHEN CAST(strftime('%H', o.created_at) AS INTEGER)
             BETWEEN 0 AND 3 THEN 'Night'
        ELSE 'Day'
    END AS period,

    ROUND(SUM(COALESCE(r.refund_amount, 0)), 2)
        AS refunded_gmv,

    ROUND(SUM(o.gmv), 2) AS total_gmv,

    ROUND(
        100.0 * SUM(COALESCE(r.refund_amount, 0))
        / NULLIF(SUM(o.gmv), 0), 2
    ) AS refund_rate_percentage

FROM orders o
LEFT JOIN refund_totals r
    ON o.order_id = r.order_id

WHERE datetime(o.created_at) >= '2026-09-28 00:00:00'
GROUP BY period;


-- =====================================================
-- Q10. DUPLICATE ORDER ROWS REMOVED
-- =====================================================

SELECT
    COUNT(*) - COUNT(DISTINCT order_id)
        AS duplicate_order_rows_removed
FROM raw_orders;


-- =====================================================
-- Q11. RAW ROWS WITH UTC TIMESTAMPS
-- =====================================================

SELECT
    COUNT(*) AS utc_timestamp_rows
FROM raw_orders
WHERE TRIM(created_at) LIKE '%Z';


-- =====================================================
-- Q12. FREE DELIVERY EXPERIMENT
-- NIGHT ORDERS PER ASSIGNED USER AND PERCENTAGE LIFT
-- =====================================================

WITH user_night_orders AS (
    SELECT
        customer_id,
        COUNT(*) AS night_orders
    FROM orders
    WHERE datetime(created_at) >= '2026-09-28 00:00:00'
      AND CAST(strftime('%H', created_at) AS INTEGER)
          BETWEEN 0 AND 3
    GROUP BY customer_id
),

experiment_results AS (
    SELECT
        e.experiment_group,
        COUNT(DISTINCT e.customer_id) AS assigned_users,
        SUM(COALESCE(n.night_orders, 0)) AS total_night_orders

    FROM experiment_assignment e
    LEFT JOIN user_night_orders n
        ON e.customer_id = n.customer_id

    GROUP BY e.experiment_group
),

group_rates AS (
    SELECT
        experiment_group,
        assigned_users,
        total_night_orders,

        1.0 * total_night_orders
        / NULLIF(assigned_users, 0) AS orders_per_assigned_user

    FROM experiment_results
)

SELECT
    experiment_group,
    assigned_users,
    total_night_orders,

    ROUND(orders_per_assigned_user, 4)
        AS night_orders_per_assigned_user,

    ROUND(
        100.0 * (
            MAX(CASE WHEN experiment_group = 'free_delivery'
                     THEN orders_per_assigned_user END)
            /
            NULLIF(
                MAX(CASE WHEN experiment_group = 'control'
                         THEN orders_per_assigned_user END),
                0
            ) - 1
        ), 2
    ) AS experiment_lift_percentage

FROM group_rates;