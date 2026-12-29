-- Power Ladder | Beauty retention | Fictional data only
-- Day 0 is the first website order for each member. All orders are for the same serum.
-- Change 60 to 70 in settings, then compare the three rows.
WITH settings AS (
    SELECT 95 AS as_of_day, 60 AS days_per_bottle, 30 AS grace_days
),
orders AS (
    SELECT 'M01' AS member_id, 'WEB' AS channel, 0 AS order_day, 1 AS bottles
    UNION ALL SELECT 'M02', 'WEB',  0, 2
    UNION ALL SELECT 'M03', 'WEB',  0, 1
    UNION ALL SELECT 'M03', 'LINE', 80, 1
),
first_orders AS (
    SELECT member_id, bottles
    FROM orders
    WHERE order_day = 0 AND channel = 'WEB'
),
observed AS (
    SELECT f.member_id, f.bottles,
           s.as_of_day - f.bottles * s.days_per_bottle AS days_since_expected_runout,
           s.grace_days,
           MAX(CASE WHEN o.channel = 'WEB' THEN o.order_day END) AS web_repeat_day,
           MAX(o.order_day) AS repeat_day,
           s.as_of_day
    FROM first_orders f
    CROSS JOIN settings s
    LEFT JOIN orders o ON o.member_id = f.member_id
                       AND o.order_day > 0 AND o.order_day <= s.as_of_day
    GROUP BY f.member_id, f.bottles, s.as_of_day, s.days_per_bottle, s.grace_days
)
SELECT member_id, bottles AS first_order_bottles,
       CASE WHEN web_repeat_day IS NULL THEN 'NO_WEB_REPEAT'
            ELSE 'REORDERED' END AS website_only,
       CASE WHEN repeat_day IS NOT NULL THEN 'REORDERED'
            WHEN days_since_expected_runout < 0 THEN 'STILL_IN_STOCK'
            WHEN days_since_expected_runout < grace_days THEN 'WITHIN_GRACE'
            ELSE 'REVIEW' END AS website_plus_line,
       CASE WHEN repeat_day IS NULL THEN days_since_expected_runout END AS days_past_runout,
       as_of_day - repeat_day AS days_since_repeat
FROM observed
ORDER BY member_id;
