-- Power Ladder CEO lab. All stock and orders below are fictional.
-- Try changing only the quality status of L3 from HOLD to PASS.
WITH lots(lot_id, units, quality_status) AS (
    SELECT 'L1', 400, 'PASS' UNION ALL
    SELECT 'L2', 500, 'PASS' UNION ALL
    SELECT 'L3', 100, 'HOLD'
),
reservations(order_id, lot_id, units) AS (
    SELECT 'O1', 'L1', 250 UNION ALL
    SELECT 'O2', 'L1', 150
),
reserved_by_lot AS (
    SELECT lot_id, SUM(units) AS reserved
    FROM reservations
    GROUP BY lot_id
),
stock AS (
    SELECT SUM(CASE WHEN l.quality_status = 'PASS'
                    THEN l.units - COALESCE(r.reserved, 0)
                    ELSE 0 END) AS ready_units
    FROM lots l
    LEFT JOIN reserved_by_lot r ON r.lot_id = l.lot_id
),
campaign AS (
    SELECT 800 AS target_units
)
SELECT ready_units, target_units,
       CASE WHEN target_units > ready_units
            THEN target_units - ready_units ELSE 0 END AS missing_units
FROM stock CROSS JOIN campaign;
