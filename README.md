\# 57.3% of Orders Arrive Late — Why Carriers Aren't the Problem

!\[Python](https://shields.io)

!\[Pandas](https://shields.io)

!\[Matplotlib](https://shields.io)

!\[MySQL](https://shields.io)

!\[Power BI](https://shields.io)

!\[DAX](https://shields.io)



\*\*Python (`pandas`, `matplotlib`) · MySQL 8 · Power BI \& DAX\*\*  

\*End-to-end audit of 180,519 order items across 65,752 orders (\\$36.8M gross sales, Jan 2015 – Jan 2018)\*



\---



\## Why This Analysis Exists



Open almost any portfolio project on the DataCo Supply Chain dataset and you will see the same two things: bar charts reporting a \~55–57% late rate, or a machine learning model predicting the pre-built `Late\_delivery\_risk` column.



When I checked the raw shipping timestamps, both approaches fell apart:

1\. `Late\_delivery\_risk` is already derived from the outcome, and counting cancelled orders as "not late" skews the real delivery rate.

2\. \*\*The carriers aren't slow—the promised delivery schedules (SLAs) are broken.\*\*



Across all 5 global markets, late rates barely move (\*\*56.8% to 57.7%\*\*). Across 37 months of operations, they barely move (\*\*55.2% to 59.3%\*\*). What actually drives the 57.3% late rate is promising 1-day and 2-day delivery on shipping tiers that physically take 2 to 4 days to fulfill.



!\[Supply Chain Control Tower](dashboard/page1\_overview.png)



\---



\## Core Findings from the Data



\### 1. Eliminating Cancelled \& Fraud Noise (`4.30%` of Volume)

Out of `180,519` line items, \*\*`7,754` items never shipped\*\* (`3,692` CANCELED and `4,062` SUSPECTED\_FRAUD). Leaving them in the denominator artificially lowers the late rate to `54.8%`. Filtering strictly to the \*\*`172,765` active items\*\* reveals the true operational late rate: \*\*`57.3%` (`98,977` late items)\*\*, with an average delay of \*\*`1.62 days`\*\* when late.



\### 2. The SLA Mismatch Across Shipping Modes



| Shipping Mode | Active Items | Volume Share | Scheduled SLA | Avg Actual Transit | Delay Range | Late % | What Is Actually Happening |

|---|---:|---:|---:|---:|---:|---:|---|

| \*\*First Class\*\* | 26,513 | 15.3% | 1.00 day | 2.00 days | +1 to +1 day | \*\*100.0%\*\* | Every single item takes 2 days; 1-day SLA is impossible |

| \*\*Second Class\*\* | 33,806 | 19.6% | 2.00 days | 3.99 days | 0 to +4 days | \*\*79.8%\*\* | Moves at Standard Class speed (3.99d), promised in 2d |

| \*\*Same Day\*\* | 9,293 | 5.4% | 0.00 days | 0.48 days | 0 to +1 day | \*\*47.9%\*\* | Nearly half of orders miss the same-day dispatch cutoff |

| \*\*Standard Class\*\* | 103,153 | 59.7% | 4.00 days | 3.99 days | -2 to +2 days | \*\*39.8%\*\* | 4-day buffer matches actual fulfillment speed |



<table>

&#x20; <tr>

&#x20;   <td width="50%"><img src="charts/late\_by\_mode.png" alt="Late Delivery % by Shipping Mode" width="100%"/></td>

&#x20;   <td width="50%"><img src="charts/promised\_vs\_real.png" alt="Promised vs Real Delivery Days" width="100%"/></td>

&#x20; </tr>

</table>



\### 3. Geography \& Product Categories Don't Explain the Delays

\- \*\*5 Global Markets:\*\* Africa (`56.8%`), LATAM (`56.9%`), Pacific Asia (`57.4%`), USCA (`57.4%`), Europe (`57.7%`) — less than a \*\*1 percentage point\*\* spread globally.

\- \*\*Top 7 Regions:\*\* Spread stays tight between \*\*`56.3%` and `58.5%`\*\*.

\- \*\*Top 6 High-Volume Categories\*\* (\*Cleats, Men's Footwear, Women's Apparel, Indoor/Outdoor Games, Fishing, Water Sports\*): Late rates sit between \*\*`57.0%` and `57.7%`\*\*.



<table>

&#x20; <tr>

&#x20;   <td width="48%"><img src="charts/late\_share.png" alt="57% of Deliveries Arrive Late" width="100%"/></td>

&#x20;   <td width="52%"><img src="charts/late\_by\_market.png" alt="Late Delivery % by Market" width="100%"/></td>

&#x20; </tr>

</table>



\### 4. SQL What-If Simulation: Resetting the SLA Window

In `sql/02\_analysis.sql` (Queries 13 \& 14), I ran a `CROSS JOIN` sensitivity matrix testing `+0` to `+4` extra promised days per mode:

\- Resetting \*\*First Class\*\* from `1 → 2 days` (+1d) drops its late rate from \*\*`100.0% → 0.0%`\*\*.

\- Resetting \*\*Second Class\*\* from `2 → 4 days` (+2d) drops its late rate from \*\*`79.8% → 39.8%`\*\*.

\- Combined, aligning just those two checkout promises with actual transit speed cuts global late deliveries from \*\*`57.3%` down to `34.1%`\*\*. \*(Note: Changing an SLA fixes customer expectations and reduces support tickets—it does not speed up physical warehouses, and Second Class pricing would need review since it matches Standard Class transit time.)\*



\---



\## Profitability \& Regional Performance (Power BI)



To connect delivery performance with commercial impact, I built a 3-page interactive Power BI report (\[view static PDF](dashboard/supply\_chain\_dashboard.pdf) or download \[`supply\_chain\_dashboard.pbix`](dashboard/supply\_chain\_dashboard.pbix)):



\- \*\*Overall Financials (Gross Booked):\*\* \*\*`$36.78M`\*\* sales and \*\*`$3.97M`\*\* profit (\*\*`10.78%`\*\* profit margin) across `65,752` orders.

\- \*\*Market Concentration:\*\* \*\*Europe (`$1.19M` profit on `$10.9M` sales)\*\* and \*\*LATAM (`$1.12M` profit on `$10.3M` sales)\*\* generate \*\*58% of total company profit\*\*, followed by Pacific Asia (`$0.88M`), USCA (`$0.56M`), and Africa (`$0.23M`). Margins hold steady at \*\*`10.4%–11.0%`\*\* across every market.

\- \*\*Top Profit Categories:\*\* \*Fishing\* (`$756K`), \*Cleats\* (`$495K`), \*Camping \& Hiking\* (`$427K`), \*Cardio Equipment\* (`$383K`), \*Women's Apparel\* (`$350K`), and \*Water Sports\* (`$325K`).



!\[Delivery Performance Matrix](dashboard/page2\_delivery.png)

!\[Profitability Breakdown](dashboard/page3\_profit.png)



\---



\## Data Integrity Audit (Why You Shouldn't Treat This Like Live Carrier Logs)



Auditing the raw distributions in Python and MySQL exposed four synthetic artifacts in this public dataset that any production analyst would flag before presenting to leadership:



1\. \*\*Uniform Delay Distributions:\*\* In real logistics, transit delays follow a right-skewed distribution with a long tail. In this dataset, `Second Class` items across `0, 1, 2, 3, and 4` delay days are split almost dead-even: \*\*`6,819`, `6,759`, `6,759`, `6,772`, and `6,697` items\*\*. `Standard Class` is similarly flat across `-2` to `+2` days.

2\. \*\*Hardcoded Mode Schedules:\*\* `days\_scheduled` has zero variance within a shipping mode (`First Class` = always 1, `Second Class` = always 2, `Standard Class` = always 4, `Same Day` = always 0), regardless of origin-destination distance.

3\. \*\*Order Status vs. Shipping Timestamp Conflict:\*\* \*\*`51.9%` of all rows\*\* carry open/unpaid statuses (`PENDING\_PAYMENT`, `PROCESSING`, `PENDING`, `ON\_HOLD`, `PAYMENT\_REVIEW`), yet `100%` of all `180,519` rows contain a completed `shipping\_date`.

4\. \*\*Gross vs. Net Revenue Scope:\*\* Page 3 tracks gross booked sales (`$36.8M`) across all orders placed, whereas Pages 1–2 filter out the `4.3%` cancelled/fraud-flagged rows. In a production finance model, cancelled and fraud orders would be split out to report \*\*Net Recognized Revenue\*\* separately from \*\*Gross Bookings\*\*.



\---



\## Technical Pipeline \& Cross-Tool Reconciliation



Every headline KPI was independently verified across Python, MySQL 8, and Power BI DAX before publishing:

\- \*\*Order Count:\*\* `65,752` (`COUNT(DISTINCT order\_id)` / `DISTINCTCOUNT`) vs. `180,519` line items (`COUNT(\*)` / `COUNTROWS`).

\- \*\*Active Late Rate \& Delay:\*\* `57.3%` late across `172,765` active items; `1.62` average delay days.

\- \*\*Floating-Point Check:\*\* MySQL `DECIMAL(12,4)` sums gross sales to `$36,784,734` vs. pandas `float64` at `$36,784,735` (verified `$1` float-precision rounding delta).



\### Repository Layout



```text

supply-chain-late-delivery-analysis/

├── README.md

├── notebooks/

│   └── supply\_chain\_analysis.ipynb   # Cleaning, PII removal, feature engineering \& EDA plots

├── charts/                           # High-DPI matplotlib exports

│   ├── late\_share.png

│   ├── late\_by\_mode.png

│   ├── late\_by\_market.png

│   └── promised\_vs\_real.png

├── sql/

│   ├── 01\_create\_and\_load.sql        # Indexed MySQL 8 schema \& bulk CSV loader

│   └── 02\_analysis.sql               # 14 KPI, data-integrity \& SLA sensitivity queries

└── dashboard/

&#x20;   ├── supply\_chain\_dashboard.pbix   # Full Power BI model \& DAX measures

&#x20;   ├── supply\_chain\_dashboard.pdf    # Static 3-page PDF export

&#x20;   ├── page1\_overview.png

&#x20;   ├── page2\_delivery.png

&#x20;   └── page3\_profit.png

```



\---



\## How to Reproduce



1\. \*\*Dataset:\*\* Download `DataCoSupplyChainDataset.csv` from \[Kaggle (DataCo Smart Supply Chain for Big Data Analysis)](https://kaggle.com) \*(original dataset by Fabian Constante, Fernando Silva, and António Pereira, Mendeley Data V5)\* and place it in `data/` at the project root.

2\. \*\*Python:\*\* Run `notebooks/supply\_chain\_analysis.ipynb` (`pip install pandas matplotlib jupyter`) to strip PII/leakage columns, export `data/clean\_data.csv`, and save all 4 charts into `charts/`.

3\. \*\*MySQL 8:\*\* Update the local path in `sql/01\_create\_and\_load.sql`, run it to build and index `supply\_chain\_data`, then execute `sql/02\_analysis.sql`.

4\. \*\*Power BI:\*\* Open `dashboard/supply\_chain\_dashboard.pbix` in Power BI Desktop to inspect the DAX measures and slice across years, markets, regions, and shipping modes.

