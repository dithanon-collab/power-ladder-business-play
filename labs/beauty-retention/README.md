# ใครควรได้คูปองเซรั่ม? · Who needs a refill?

[ดูเรื่องภาษาไทย](https://play.powerladder.tech/beauty/story?lang=th) · [Read in English](https://play.powerladder.tech/beauty/story?lang=en) · [beauty.sql](./beauty.sql)

## ลองใน Snowflake

ผ่านไป 95 วัน ลูกค้า 3 คนยังไม่กลับมาซื้อบนเว็บ ถ้าคิดจำนวนขวดและรวมยอด LINE ด้วย ทีมควรทบทวนรายชื่อกี่คนก่อนใช้งบ?

1. เปิด [beauty.sql](./beauty.sql) แล้วคัดลอก SQL ทั้งไฟล์ เปิดไฟล์ SQL ใหม่ใน [Snowsight Workspaces](https://docs.snowflake.com/en/user-guide/ui-snowsight/workspaces) ของคุณ
2. เลือก warehouse ที่มีสิทธิ์ใช้งาน วางคำสั่งแล้วกด Run หนึ่งครั้ง การใช้ warehouse อาจมีค่าใช้จ่ายตามบัญชี
3. เทียบผลกับตารางด้านล่าง ลองเปลี่ยน `60 AS days_per_bottle` เป็น `70 AS days_per_bottle` แล้วรันอีกครั้ง คนแรกจะอยู่ในช่วงรออีก 5 วัน

ใช้ข้อมูลสมมติในคำสั่งเดียว อ่านเฉพาะค่าที่ใส่ไว้ในตัวอย่าง ไม่มีการสร้างตาราง นำเข้า Ontology หรือส่งข้อความถึงลูกค้า

| รหัสสมมติ / ID | เว็บ / Website | เว็บและ LINE / Combined | เหตุผล ณ วันที่ 95 / Day 95 |
| --- | --- | --- | --- |
| M01 | NO_WEB_REPEAT | REVIEW | 1 ขวด หมดมา 35 วัน เลยเกณฑ์ 5 วัน · 5 days past the review threshold |
| M02 | NO_WEB_REPEAT | STILL_IN_STOCK | 2 ขวด น่าจะเหลืออีก 25 วัน · 25 days of supply left |
| M03 | NO_WEB_REPEAT | REORDERED | เลขสมาชิกเดียวกันซื้อซ้ำทาง LINE วันที่ 80 · Reordered 15 days ago |

คิดจากเซรั่มตัวเดียวกัน เริ่มใช้วันแรกทีละขวด ขวดละ 60 วัน รออีก 30 วันหลังคาดว่าหมด แล้วจึงทบทวนรายชื่อ ลูกค้าอาจใช้ช้ากว่าที่คิด ควรตรวจสิทธิ์การติดต่อและเทียบกำไรหลังหักส่วนลดกับกลุ่มที่ไม่ได้คูปองก่อนขยายผล

## Run in your own Snowflake account

All three customers look inactive on the website. How many still need review once you count bottles and match LINE purchases by fictional member ID?

1. Copy the entire [SQL file](./beauty.sql) into a new SQL file in [Snowsight Workspaces](https://docs.snowflake.com/en/user-guide/ui-snowsight/workspaces).
2. Select an authorized [warehouse](https://docs.snowflake.com/en/user-guide/warehouses-overview) and run the single query. Compute charges may apply. It reads only fictional rows defined in the query and creates no tables, imports no definitions and contacts nobody.
3. Compare your three rows with the table above. Change `days_per_bottle` from 60 to 70 and rerun. M01 should now show `WITHIN_GRACE`, five days before review.

Every order is for the same serum. Start on day zero and use one bottle at a time. A repeat purchase takes priority. Otherwise, review at expected runout plus 30 days. Negative `days_past_runout` means supply remains. A review is a prompt to check assumptions and consent. Test the impact on profit against a holdout group before expanding a coupon offer.

[กำหนดเกณฑ์ของทีม](https://play.powerladder.tech/beauty?lang=th) · [Define your team's retention rules](https://play.powerladder.tech/beauty?lang=en)
