# 🛒 Automated E-Commerce Profitability & Fulfillment Audit

An *end-to-end* analytics pipeline that audits e-commerce fulfillment operations in **Google BigQuery**, visualizes logistics bottlenecks in **Looker Studio**, and delivers actionable executive alerts via **Make** and **Gemini AI** whenever critical delivery delays or profitability drops occur.

🔗 **[View Interactive Looker Studio Dashboard](https://datastudio.google.com/reporting/3a95437e-d760-4b65-88d4-9ba53c06216e)**  

![Looker Studio Executive Summary](03_dashboard_assets/p01_report_lookerstudio.png)

![Looker Studio Operational Audit Log](03_dashboard_assets/p02_report_lookerstudio.png)

---

## 🎯 The Business Problem
In e-commerce operations, warehouse dispatch delays and late last-mile deliveries are often detected too late—after they have already spiked cancellation rates and burned ad spend on orders that fail to generate real margin. Operations and marketing teams commonly face:
- **Blind spots between fulfillment and finance:** Lack of visibility into how logistics bottlenecks erode **Net ROAS**.
- **Time-consuming manual reporting:** Weekly operational consolidation across spreadsheets that slows down decision-making.
- **No early-warning system:** Absence of automated alerts when dispatch lead times or late delivery rates exceed acceptable SLAs.

## 💡 Solution & Architecture
This project implements an automated workflow combining SQL data modeling, executive BI reporting, and generative AI:

1. **Data Modeling & Audit Logic (BigQuery):**
   - `ops_master_table.sql`: Creates the `ecommerce_ops_master_en` view consolidating monthly order volume, delivered/canceled orders, average warehouse dispatch days, total delivery days, late delivery rates, estimated gross revenue ($85 USD AOV assumption), ad spend ($22 USD CAC assumption), and **Adjusted Net ROAS**.
   - `executive_alerts.sql`: Creates the `vw_executive_alerts_en` view evaluating critical SLA thresholds (`>15%` late deliveries, `Net ROAS < 2.5x`, `>3.5 days` warehouse dispatch) to classify each period into standardized statuses (`CRITICAL: Logistics Collapse (>15% delays)`, `WARNING: Warehouse Bottleneck`, `OPTIMAL`).
2. **Executive Visualization (Looker Studio):** An interactive two-page dashboard tracking historical trends, late delivery thresholds, and financial performance:
   - **Page 1 — Executive Summary:** Top-level KPI scorecards (`113,389` total orders, `$9,637,470.00` est. gross revenue, `6.53%` late delivery rate, `3.61` adjusted net ROAS) and a monthly combo chart highlighting the 15% critical delay threshold.
   - **Page 2 — Monthly Audit & Alert Status Log:** Conditionally formatted table surfacing bottlenecks by dispatch time, late delivery rate, and net ROAS (e.g., March 2018 at `20.4%` late deliveries and `3.08` Net ROAS).
3. **Orchestration & Generative AI (Make + Gemini AI):** An automated scenario (`e-commerce_audit_alerts.blueprint.json`) that queries non-optimal periods from BigQuery, aggregates the critical rows via Text Aggregator, and uses **Gemini** (`gemini-3.5-flash-lite`) with `gemini_prompt.txt` to produce a concise 3-point executive briefing in clean HTML, delivered automatically via **Gmail**.

![Make Automation Workflow](02_make_automation/make_workflow.png)

![Gmail Executive Alert](02_make_automation/gmail_alert.png)

---

## 📊 Key Impact & Benefits
- **End-to-end automation** of SLA monitoring and executive report drafting.
- **Direct alignment between logistics and marketing:** Enables teams to throttle or pause paid media when warehouse capacity is saturated and net ROAS drops.
- **1-minute executive readability:** Leadership receives prioritized, actionable diagnostics straight in their inbox without manually cross-checking tables.

---

## 🛠️ Tech Stack
- **Data Warehouse & SQL:** Google BigQuery
- **Business Intelligence:** Looker Studio
- **Automation & Orchestration:** Make
- **Generative AI:** Google Gemini API (`gemini-3.5-flash-lite`)
- **Notifications:** Gmail

---

## Model Assumptions & Production Roadmap (v2)

### MVP Scope & Assumptions
* **Operational granularity (order items):** BigQuery modeling operates on the consolidated *order-item* dataset (`order_items`, ~113k delivered records) to reflect actual warehouse picking/packing workload per processed line item.
* **Controlled financial simulation:** To isolate the impact of logistics bottlenecks on paid media efficiency without price-mix noise, Adjusted Net ROAS uses fixed simulation parameters ($85 USD AOV, $22 USD CAC) and deducts late deliveries as a conservative proxy for return and churn risk.
* **Dashboard & alerting scope:** Top-level Looker Studio scorecards display unweighted monthly averages to give equal weight to each historical period, and the Make scenario serves as a proof of concept focused on the single most critical period detected.

### Production Roadmap (v2)
* **Order-level accounting model:** Add a deduplication CTE by `order_id` using actual `price` and `freight_value` columns alongside the full historical table of canceled/unavailable orders.
* **Multi-period Make orchestration:** Add a `totalRows > 0` filter and an `Iterator` module before the Text Aggregator to consolidate multiple critical periods into a single executive email.
* **Weighted KPIs & decoupled alerts:** Replace unweighted scorecard averages in Looker Studio with volume-weighted calculated fields and expose independent SQL alert flags so simultaneous bottlenecks (logistics + warehouse + ROAS) are never masked.

---

## 📂 Repository Structure
```text
01_e-commerce_profitability_audit/
├── README.md
├── 01_sql_queries/
│   ├── executive_alerts.sql                     # Business rules & standardized alert classification
│   └── ops_master_table.sql                     # Monthly KPIs & Adjusted Net ROAS modeling
├── 02_make_automation/
│   ├── e-commerce_audit_alerts.blueprint.json   # Sanitized, import-ready Make scenario blueprint
│   ├── gemini_prompt.txt                        # System instructions used for Gemini AI alerting
│   ├── gmail_alert.png                          # Sample Gemini-generated executive email alert
│   └── make_workflow.png                        # Make scenario architecture & successful run
└── 03_dashboard_assets/
    ├── dataset_ecommerce_cut.csv                # Sample dataset (first 100 rows) for schema reference
    ├── lookerstudio_report_link.txt             # Direct link to the Looker Studio report
    ├── p01_report_lookerstudio.png              # Looker Studio dashboard (Page 1)
    └── p02_report_lookerstudio.png              # Looker Studio dashboard (Page 2)
    ```