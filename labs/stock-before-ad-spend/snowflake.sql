-- Power Ladder | Synthetic inventory and campaign data
-- Select a writable, empty lab schema and a warehouse in Snowsight.
-- Run once in order. CREATE stops on name conflicts.
-- For a repeat demo, run the three numbered result queries only.
CREATE VIEW FILM_LOTS (LOT_ID, UNITS) AS
SELECT * FROM VALUES ('L1',400), ('L2',500), ('L3',100);

CREATE VIEW FILM_RESERVATIONS (ORDER_ID, LOT_ID, BOOKED) AS
SELECT * FROM VALUES ('O1','L1',250), ('O2','L1',150);

-- Two snapshots of the same lots. Only L3 changes after inspection.
CREATE VIEW FILM_LOT_STATUS AS
WITH reservations AS (
    SELECT LOT_ID, SUM(BOOKED) AS BOOKED
    FROM FILM_RESERVATIONS GROUP BY LOT_ID
), snapshots (SCENARIO) AS (
    SELECT * FROM VALUES ('1 Morning'), ('2 After inspection')
)
SELECT SCENARIO, l.LOT_ID, l.UNITS, COALESCE(r.BOOKED,0) AS RESERVED_UNITS,
       IFF(l.LOT_ID = 'L3' AND SCENARIO = '1 Morning','HOLD','PASS') AS QC
FROM FILM_LOTS l CROSS JOIN snapshots
LEFT JOIN reservations r ON l.LOT_ID = r.LOT_ID;

CREATE SEMANTIC VIEW FILM_SELLABLE_STOCK
    TABLES (stock AS FILM_LOT_STATUS PRIMARY KEY (SCENARIO, LOT_ID))
    DIMENSIONS (stock.snapshot AS stock.SCENARIO)
    METRICS (
        stock.on_hand AS SUM(stock.UNITS),
        stock.ready_units AS SUM(IFF(stock.QC='PASS',stock.UNITS-stock.RESERVED_UNITS,0))
    )
    COMMENT = 'One snapshot at a time. Sellable means passed inspection and unreserved.';

-- 1. Analyst traces reservations and quality checks to individual lots.
SELECT LOT_ID, UNITS, RESERVED_UNITS, QC
FROM FILM_LOT_STATUS WHERE SCENARIO='1 Morning' ORDER BY LOT_ID;

-- 2. Run the same governed metric for morning and afternoon.
CREATE VIEW FILM_CAMPAIGN_GAP AS
SELECT snapshot, on_hand, ready_units, 800 AS forecast_units,
       GREATEST(0, forecast_units-ready_units) AS shortage
FROM SEMANTIC_VIEW(FILM_SELLABLE_STOCK
    DIMENSIONS stock.snapshot
    METRICS stock.on_hand, stock.ready_units);

SELECT * FROM FILM_CAMPAIGN_GAP ORDER BY snapshot;

-- 3. CFO compares choices. Select '2 After inspection' to compare again.
SELECT p.play, IFF(p.play LIKE 'A%', forecast_units,
                   IFF(p.play LIKE 'B%',ready_units,0)) AS order_cap,
       IFF(p.play LIKE 'A%',shortage,0) AS extra_units_needed,
       p.opportunity, p.risk, p.approval_check
FROM FILM_CAMPAIGN_GAP
CROSS JOIN (SELECT * FROM VALUES
    ('A | Full launch','Reach forecast demand','Late orders and cash paid before collection','Confirm supplier ETA, deposit and ad budget'),
    ('B | Cap orders','Start with sellable stock','Lose sales above cap or double-book stock','Reserve campaign units and check ad margin'),
    ('C | Wait','Keep cash available','Customers may buy elsewhere','Set a review date with sales and finance')
) p(play, opportunity, risk, approval_check)
WHERE snapshot = '1 Morning'
ORDER BY p.play;
