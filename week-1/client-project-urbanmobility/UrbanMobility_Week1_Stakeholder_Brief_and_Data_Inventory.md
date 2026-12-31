# UrbanMobility Transit Analytics — Week 1 Milestone
## Stakeholder Brief Restatement, Analytical Questions & Data Inventory

**Prepared by:** Praveen D (Data Analyst Intern, Cynaris Solutions)  
**Client:** Smart City Consulting (Bengaluru — 60 employees, Government contract for 2 metro cities)  
**Programme Period:** 21 Dec 2026 – 21 Mar 2027 (12 Weeks)  
**Milestone Due:** Week 1 — *Stakeholder brief + data inventory*

---

## 1. Stakeholder Brief in My Own Words

UrbanMobility Transit Analytics is a public-transport analytics initiative commissioned by Smart City Consulting for two metro cities. Transport planners currently need a unified, evidence-based platform to understand **where passengers ride**, **when and why delays cluster**, and **how congestion propagates across the transit network**.

Rather than relying on isolated spreadsheets, this 12-week engagement will deliver:
1. A **graph-based route analysis** covering **30+ routes** (modeling stops as nodes and consecutive route segments as edges using NetworkX) to spot bottlenecks, high-centrality transfer hubs, and inefficient overlaps.
2. A **delay & congestion pattern analysis** featuring an hour-by-weekday delay heatmap to isolate recurring peak-hour pain points.
3. **Five concrete, data-backed route optimization recommendations** quantified against baseline ridership, delay, and congestion metrics.
4. A **live-updating dashboard** backed by an appendable CSV feed (`p133_segment_trips.csv`) so planners can monitor incoming trip batches automatically.
5. A **mock stakeholder presentation** translating technical metrics into operational decisions.

### Five Analytical Questions to Answer with Data
1. **Network Bottlenecks & Route Structure:** Which transit stops and inter-stop segments act as critical bottlenecks or high-betweenness transfer hubs across the 34-route network, and where do routes overlap excessively?
2. **Temporal Delay Patterns:** How do average delay (`delay_min`) and congestion (`congestion_index`) vary by `hour` and `weekday`, and which peak windows contribute the largest share of cumulative passenger delay?
3. **Ridership vs. Service Reliability:** Do high-boarding routes and hours suffer disproportionately worse delays, or are specific low-demand routes chronically underperforming?
4. **Zone-Level Equity & Coverage:** How balanced are stop coverage, route density, total boardings, and mean congestion across the 5 city zones (`North`, `South`, `East`, `West`, `Central`)?
5. **Actionable Optimization Impact:** Which 5 targeted interventions (e.g., frequency rebalancing, short-turning, express skipping, peak-window buffer adjustment, or transfer-hub decongestion) yield the strongest projected reduction in delay per boarding?

---

## 2. Complete Data Pack Inventory (8 Supplied Files)

All 8 files downloaded from the Cynaris Solutions portal were audited programmatically using `audit_data_pack.py`. No nulls or exact duplicate rows were detected in any file.

| File | Pack Group | Rows | Columns | Size | Nulls | Dupes | Primary Key (Unique) | Date Range | Reliability |
|---|---|---:|---:|---:|---:|---:|---|---|---|
| `p133_stops.csv` | Core (`p133`) | 90 | 5 | 3,286 B | 0 | 0 | `stop_id` (90) | N/A | **High** |
| `p133_routes.csv` | Core (`p133`) | 34 | 2 | 633 B | 0 | 0 | `route_id` (34) | N/A | **High** |
| `p133_route_stops.csv` | Core (`p133`) | 340 | 4 | 7,762 B | 0 | 0 | `route_id` (34) × `stop_sequence` | N/A | **High** |
| `p133_segment_trips.csv` | Core (`p133`) | 24,000 | 8 | 1,099,858 B | 0 | 0 | `trip_id` (24,000) | 2026-09-01 to 2026-11-30 | **High** |
| `p133_data_dictionary.md` | Docs (`p133`) | 51 lines | md | 1,528 B | 0 | 0 | N/A | N/A | **High (doc)** |
| `da_bus_routes.csv` | Legacy (`da_*`) | 20 | 8 | 1,297 B | 0 | 0 | `route_id` (20) | N/A | **Low (mismatch)** |
| `da_ridership_data.csv` | Supplement (`da_*`) | 3,600 | 10 | 159,457 B | 0 | 0 | `route_id` (20) × `date` | 2026-03-01 to 2026-08-27 | **Medium** |
| `da_journey_times.csv` | Supplement (`da_*`) | 3,600 | 10 | 186,832 B | 0 | 0 | `route_id` (20) × `trip_datetime` | 2026-03-01 to 2026-08-28 | **Medium** |

### Referential Integrity & Critical Data-Quality Findings
1. **Primary Core Pack (`p133_*`) is 100% clean & graph-ready:**
   - **0 orphan `route_id`s** in `p133_route_stops.csv` or `p133_segment_trips.csv`.
   - **0 orphan `stop_id`s** in `p133_route_stops.csv`.
   - Covers **34 routes** (exceeding the "30+ routes" acceptance criterion), exactly **10 stops per route**, **90 stops** balanced evenly across **5 zones** (`18` stops each in North, South, East, West, Central), geo-located around lat `18.450–18.582`, lon `73.800–73.920`.
   - `p133_segment_trips.csv` contains **24,000 trips** (Sep–Nov 2026) with mean delay **5.98 min** (range `0.0–24.1`), mean congestion index **1.61** (range `1.0–3.0`), mean boardings **40.8** (range `2–98`), and `0` negative delays.
2. **Schema Mismatch in `da_bus_routes.csv` (Flagged — Do NOT Join to `p133_*`):**
   - Uses 3-digit IDs (`R001–R020`) and inter-city freight/supply-chain columns (`supplier_id`, `source_city`, `destination_city`, `distance_km` `149–1,980 km`, `standard_transit_days`, `carrier_type` Road/Rail).
   - **0 key overlap** with `p133_routes.csv` (`RT0001–RT0034`) or `da_ridership_data.csv` (`R01–R20`). Recommend excluding from metro graph modeling and confirming with the client stakeholder whether it was attached in error.
3. **Time-Zone Offset in `da_journey_times.csv`:**
   - **3,600 / 3,600 rows (100%)** have `trip_datetime` hour **exactly +5 hours ahead** of `hour_of_day` (e.g., `2026-05-02 11:14` vs `hour_of_day = 6`), consistent with an unadjusted UTC/IST-style generation offset.
4. **Early-Arrival Clamping in `da_journey_times.csv`:**
   - **783 / 3,600 rows (21.8%)** have `actual_duration_min < scheduled_duration_min` (up to `-10 min` early), with `delay_min` clamped to `0`. This is valid for non-negative delay KPIs but must be documented so schedule-adherence analysts do not misread it as an arithmetic bug.
5. **Non-Overlapping IDs & Windows Between Packs:**
   - `da_ridership_data.csv` and `da_journey_times.csv` join cleanly to each other (`20/20` matching `R01–R20`, `0` scheduling mismatches where `completed + cancellations != scheduled`), covering **Mar–Aug 2026**. They can be used for supplementary historical context, **not** directly joined to `p133_*` (**Sep–Nov 2026**, `RT0001–RT0034`).

---

## 3. Mapping the 5 Acceptance Criteria to the 12-Week Roadmap

| # | Acceptance Criterion | Primary Data Source(s) | Target Weeks | Planned Deliverables & Verification |
|---|---|---|---|---|
| 1 | **Graph-based route analysis for 30+ routes** | `p133_stops.csv`, `p133_routes.csv`, `p133_route_stops.csv` (34 routes) | Weeks 4–6 | NetworkX directed weighted graph (edge weight = `km_from_previous`), degree/betweenness/closeness centrality, shortest-path & overlap analysis, hub map |
| 2 | **Delay pattern heatmap** | `p133_segment_trips.csv` (`weekday`, `hour`, `delay_min`, `congestion_index`) | Weeks 3–5 | Cleaned time features, hour × weekday delay & congestion heatmaps, route-level peak-hour outlier table, optional `da_journey_times` supplement |
| 3 | **5 optimization recommendations with data support** | Combined `p133_*` graph metrics + trip delay/boarding KPIs | Weeks 7–9 | 5 quantified recommendations (problem, root-cause metric, proposed action, expected delay/congestion impact, implementation priority) |
| 4 | **Dashboard updates from CSV feed** | `p133_segment_trips.csv` (appendable batch feed) | Weeks 8–10 | Live-refresh dashboard (Power BI / Looker Studio / Streamlit) reading structured CSV folder with automated KPI refresh & schema check |
| 5 | **Mock stakeholder presentation** | All Weeks 1–11 outputs | Weeks 11–12 | Executive slide deck, narrative walkthrough, QA checklist, final submission package (opens `15 Mar 2027`) |

---

## 4. Week 1 Checklist Status
- [x] Brief restated in own words + 5 analytical questions defined
- [x] All 8 supplied data pack files inventoried and quality-checked programmatically
- [x] Data anomalies (`da_bus_routes` schema mismatch, `+5h` offset, `delay_min` clamping, non-overlapping date windows) documented
- [x] All 5 acceptance criteria mapped to Weeks 1–12 roadmap
- [x] Reproducible Python audit script (`audit_data_pack.py`), inventory CSV, and summary visual generated
