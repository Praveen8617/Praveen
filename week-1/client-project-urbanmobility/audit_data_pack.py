"""
Client Project — UrbanMobility Transit Analytics (Week 1 Milestone)
Reproducible data inventory & quality audit across all 8 supplied data pack files.

Usage:
    python audit_data_pack.py --data-dir <path_to_downloaded_portal_files>
"""

from pathlib import Path
import argparse
import pandas as pd
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

SCRIPT_DIR = Path(__file__).resolve().parent
EXPECTED_FILES = [
    "p133_stops.csv",
    "p133_routes.csv",
    "p133_route_stops.csv",
    "p133_segment_trips.csv",
    "p133_data_dictionary.md",
    "da_bus_routes.csv",
    "da_ridership_data.csv",
    "da_journey_times.csv",
]

ROLE_NOTES = {
    "p133_stops.csv": ("Core (p133)", "Primary stop master (90 stops, 5 zones, lat/lon in Pune region)"),
    "p133_routes.csv": ("Core (p133)", "Primary route master (34 routes — meets 30+ routes criterion)"),
    "p133_route_stops.csv": ("Core (p133)", "Ordered stop sequences per route (edges for NetworkX graph)"),
    "p133_segment_trips.csv": ("Core (p133)", "Trip-level delay, congestion & boardings (Sep–Nov 2026)"),
    "p133_data_dictionary.md": ("Docs (p133)", "Schema reference & brief-question mapping for p133 pack"),
    "da_bus_routes.csv": ("Legacy/Misc (da_*)", "Schema mismatch: inter-city freight fields (supplier_id, R001–R020)"),
    "da_ridership_data.csv": ("Supplement (da_*)", "Daily route KPIs (R01–R20, Mar–Aug 2026); joins to da_journey_times"),
    "da_journey_times.csv": ("Supplement (da_*)", "Trip durations/delays (R01–R20, Mar–Aug 2026); +5h hour_of_day offset"),
}


def run_audit(data_dir: Path) -> pd.DataFrame:
    rows = []
    dfs = {}

    for fname in EXPECTED_FILES:
        fpath = data_dir / fname
        group, notes = ROLE_NOTES[fname]
        if not fpath.exists():
            raise FileNotFoundError(f"Missing expected file: {fpath}")
        if fname.endswith(".md"):
            text = fpath.read_text(encoding="utf-8")
            rows.append({
                "file_name": fname,
                "pack_group": group,
                "size_bytes": fpath.stat().st_size,
                "rows": len(text.splitlines()),
                "columns": "markdown",
                "null_cells": 0,
                "duplicate_rows": 0,
                "key_column": "N/A",
                "date_range": "N/A",
                "reliability": "High (reference doc)",
                "notes": notes,
            })
            continue

        df = pd.read_csv(fpath)
        dfs[fname] = df
        null_cells = int(df.isna().sum().sum())
        dupes = int(df.duplicated().sum())
        key_col = "route_id" if "route_id" in df.columns else ("stop_id" if "stop_id" in df.columns else df.columns[0])

        date_range = "N/A"
        for dc in ["trip_date", "date", "trip_datetime"]:
            if dc in df.columns:
                dt = pd.to_datetime(df[dc])
                date_range = f"{dt.min().date()} to {dt.max().date()}"
                break

        reliability = "High"
        if fname == "da_bus_routes.csv":
            reliability = "Low (schema mismatch)"
        elif fname == "da_journey_times.csv":
            reliability = "Medium (offset & clamp)"
        elif fname == "da_ridership_data.csv":
            reliability = "Medium (separate IDs/dates)"

        rows.append({
            "file_name": fname,
            "pack_group": group,
            "size_bytes": fpath.stat().st_size,
            "rows": len(df),
            "columns": df.shape[1],
            "null_cells": null_cells,
            "duplicate_rows": dupes,
            "key_column": f"{key_col} ({df[key_col].nunique()} unique)",
            "date_range": date_range,
            "reliability": reliability,
            "notes": notes,
        })

    inv_df = pd.DataFrame(rows)
    out_csv = SCRIPT_DIR / "data_inventory_report.csv"
    inv_df.to_csv(out_csv, index=False)
    print(f"Saved inventory CSV: {out_csv}")

    # Relational & anomaly verification
    stops = dfs["p133_stops.csv"]
    routes = dfs["p133_routes.csv"]
    rs = dfs["p133_route_stops.csv"]
    trips = dfs["p133_segment_trips.csv"]
    bus = dfs["da_bus_routes.csv"]
    rider = dfs["da_ridership_data.csv"]
    jt = dfs["da_journey_times.csv"]

    dt_jt = pd.to_datetime(jt["trip_datetime"])
    hour_offset_rows = int((((dt_jt.dt.hour - jt["hour_of_day"]) % 24) == 5).sum())
    clamped_early_rows = int(((jt["actual_duration_min"] - jt["scheduled_duration_min"]) != jt["delay_min"]).sum())

    print("\n=== Key Findings ===")
    print(f"p133 orphan route_ids in route_stops:   {len(set(rs['route_id']) - set(routes['route_id']))}")
    print(f"p133 orphan stop_ids in route_stops:    {len(set(rs['stop_id']) - set(stops['stop_id']))}")
    print(f"p133 orphan route_ids in segment_trips: {len(set(trips['route_id']) - set(routes['route_id']))}")
    print(f"p133 mean delay_min / congestion / boardings: {trips['delay_min'].mean():.2f} min / {trips['congestion_index'].mean():.2f} / {trips['boardings'].mean():.1f}")
    print(f"Overlap p133 vs da_bus_routes:          {len(set(routes['route_id']) & set(bus['route_id']))}")
    print(f"Overlap da_bus_routes vs da_ridership:  {len(set(bus['route_id']) & set(rider['route_id']))}")
    print(f"Overlap da_ridership vs da_journey:     {len(set(rider['route_id']) & set(jt['route_id']))}")
    print(f"da_journey_times +5h hour offset rows:  {hour_offset_rows} / {len(jt)}")
    print(f"da_journey_times early-arrival clamped: {clamped_early_rows} / {len(jt)}")

    # Generate summary visual
    fig, axes = plt.subplots(1, 3, figsize=(15, 4.8), facecolor="#f8fafc")
    fig.suptitle("UrbanMobility Transit Analytics — Week 1 Data Pack Quality & Baseline Overview", fontsize=13.5, fontweight="bold", y=1.01)

    # 1. Row counts by dataset (log scale)
    csv_inv = inv_df[inv_df["file_name"].str.endswith(".csv")].copy()
    colors = ["#0f766e" if "Core" in g else ("#dc2626" if "Legacy" in g else "#d97706") for g in csv_inv["pack_group"]]
    axes[0].barh(csv_inv["file_name"], csv_inv["rows"], color=colors, edgecolor="white")
    axes[0].set_xscale("log")
    axes[0].set_title("Record Count per CSV (log scale)")
    axes[0].set_xlabel("Rows")
    axes[0].invert_yaxis()
    axes[0].grid(axis="x", alpha=0.25)

    # 2. p133 average delay by hour (preview for Week 5 heatmap)
    hr_delay = trips.groupby("hour")["delay_min"].mean()
    axes[1].bar(hr_delay.index.astype(str), hr_delay.values, color="#2563eb", edgecolor="white")
    axes[1].set_title("p133 Avg Delay by Hour (min, 24k trips)")
    axes[1].set_xlabel("Hour of Day")
    axes[1].set_ylabel("Mean Delay (min)")
    axes[1].grid(axis="y", alpha=0.25)

    # 3. p133 stops by zone
    zc = stops["zone"].value_counts()
    axes[2].bar(zc.index, zc.values, color="#4f46e5", edgecolor="white")
    axes[2].set_title("p133 Transit Stops by Zone (90 stops)")
    axes[2].set_xlabel("City Zone")
    axes[2].set_ylabel("Number of Stops")
    axes[2].set_ylim(0, 24)
    axes[2].grid(axis="y", alpha=0.25)

    # Legend note
    fig.text(0.5, -0.05, "Color key (left): Teal = Core p133 relational pack (recommended primary) | Amber = Supplementary da_* (Mar–Aug 2026) | Red = Schema-mismatched da_bus_routes.csv", ha="center", fontsize=9, color="#475569")

    plt.tight_layout()
    chart_path = SCRIPT_DIR / "urbanmobility_data_quality_summary.png"
    fig.savefig(chart_path, dpi=150, bbox_inches="tight")
    plt.close(fig)
    print(f"Saved summary chart: {chart_path}")
    return inv_df


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "--data-dir",
        type=Path,
        default=Path(r"C:\Users\pd992\.gemini\antigravity\scratch\week1_data\client_project"),
    )
    args = parser.parse_args()
    run_audit(args.data_dir)
