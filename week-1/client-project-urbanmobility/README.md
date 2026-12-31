# UrbanMobility Transit Analytics — Client Project (Week 1 Milestone)

**Milestone 1:** Stakeholder Brief + Data Inventory  
**Intern:** Praveen D (Data Analyst Intern, Cynaris Solutions)  
**Client:** Smart City Consulting (Bengaluru — Government contract, 2 metro cities)

## Files in This Folder
- `audit_data_pack.py` — Reproducible Python audit script that inspects all 8 portal data pack files (`p133_*` and `da_*`), validates referential integrity, flags data-quality anomalies, and produces `data_inventory_report.csv` and `urbanmobility_data_quality_summary.png`.
- `data_inventory_report.csv` — Machine-generated inventory of every file (row counts, columns, nulls, duplicates, unique keys, date range, reliability rating).
- `urbanmobility_data_quality_summary.png` — Visual overview of dataset sizes, hourly delay profile (`p133_segment_trips.csv`), and stop distribution by zone (`p133_stops.csv`).
- `UrbanMobility_Week1_Stakeholder_Brief_and_Data_Inventory.md` — Complete Markdown milestone report (brief restatement, 5 analytical questions, full data inventory & quality audit, 12-week acceptance-criteria roadmap).
- `UrbanMobility_Week1_Stakeholder_Brief_and_Data_Inventory.pdf` — Submission-ready PDF uploaded to `/candidate/client-project`.

> Note: Raw portal CSV packs are excluded from this public repository; download them directly from the Cynaris Solutions portal and run `python audit_data_pack.py --data-dir <folder>` to reproduce all outputs.
