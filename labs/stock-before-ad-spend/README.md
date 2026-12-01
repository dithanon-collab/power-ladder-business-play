# Can we promise 800 units?

Marketing expects to sell 800 units. The warehouse counts 1,000 units on the shelf. Before signing the ad budget, I want to know how many of those units we can promise a new customer. Both exercises use fictional data.

## Start with the five-minute query

Open [stock.sql](stock.sql) in a Snowflake SQL worksheet, select a warehouse you can use and run the whole query. Or download the file and run `sqlite3 -header :memory: < stock.sql`. It reads example rows defined in the query itself.

| Lot | On hand | Reserved | Inspection | Ready to sell |
| --- | ---: | ---: | --- | ---: |
| L1 | 400 | 400 | Passed | 0 |
| L2 | 500 | 0 | Passed | 500 |
| L3 | 100 | 0 | On hold | 0 |

Two orders reserve 250 and 150 units from the same lot. We add those reservations by lot before joining them to inventory, so we count the 400 units on the shelf once. A unit is ready to sell when its lot has passed inspection and no customer has reserved it.

Read the output as **500 ready, 800 forecast, 300 short**. Change only the status of L3 from `HOLD` to `PASS` and run again. The warehouse still holds 1,000 units. The result becomes **600 ready, 800 forecast, 200 short**.

## Reproduce the screen demo in Snowflake

Open [snowflake.sql](snowflake.sql) in Snowsight. Choose a warehouse and an empty practice schema in which your role can create views and a semantic view. Run the script once from top to bottom. It creates four ordinary views and one semantic view in your selected schema. To replay, select and run only the three numbered result queries.

1. Inspect the morning lot records. Check that both reservations belong to L1 and L3 is on hold.
2. Read the campaign gap for each snapshot. The semantic view applies the same definition of ready units in both rows. Compare the rows individually. Adding them would count the same physical stock twice.
3. Compare the approval choices for the morning. Change the **last** query's snapshot filter to `'2 After inspection'` and rerun just that query to see the revised order caps.

| Business Play | Morning order cap | What I would check before signing |
| --- | ---: | --- |
| A · Open in full | 800 | Can the supplier deliver the missing 300 on time? Can we cover the deposit and advertising before customers pay? |
| B · Cap orders | 500 | Can sales reserve all 500 for this campaign, and does the margin cover the ad spend? |
| C · Wait | 0 | How much business might we lose while we wait? When will we review the decision? |

The ontology connects an order to a lot and its inspection result. The Snowflake semantic view gives analysts a reusable calculation. The Business Play gives the executive a choice. The SQL does not estimate margin, supplier dates or cash balances. Those are inputs the decision owner must confirm.

After a live run, check warehouse activity. If you started a dedicated lab warehouse, suspend it when all work has finished.
