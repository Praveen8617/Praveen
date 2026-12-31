"""
Week 1 — Day 1: Load Practice Project Datasets (NSE 500 + Superstore) into SQLite.

Creates `week-1/data/week1_analytics.db`, loads both source CSVs verbatim into
`nse500_companies` and `superstore_orders`, builds normalized dimension tables for
Day 2–4 JOIN/CTE analysis, verifies row counts against the source CSVs, and saves
a visual verification chart (`db_loaded_verification.png`).
"""

from pathlib import Path
import sqlite3
import pandas as pd
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

SCRIPT_DIR = Path(__file__).resolve().parent
WEEK1_DIR = SCRIPT_DIR.parent
DATA_DIR = WEEK1_DIR / "data"
DB_PATH = DATA_DIR / "week1_analytics.db"
NSE_CSV = DATA_DIR / "practice_nse500_companies_synthetic.csv"
SUPERSTORE_CSV = DATA_DIR / "Sample - Superstore.csv"


def normalize_col(name: str) -> str:
    return (
        name.strip()
        .lower()
        .replace(" ", "_")
        .replace("-", "_")
    )


def build_database() -> dict[str, tuple[int, int]]:
    if not NSE_CSV.exists() or not SUPERSTORE_CSV.exists():
        raise FileNotFoundError(
            f"Expected source CSVs in {DATA_DIR}:\n  - {NSE_CSV.name}\n  - {SUPERSTORE_CSV.name}"
        )

    # Load source CSVs
    nse = pd.read_csv(NSE_CSV)
    nse.columns = [normalize_col(c) for c in nse.columns]

    ss = pd.read_csv(SUPERSTORE_CSV, encoding="latin1")
    ss.columns = [normalize_col(c) for c in ss.columns]
    # Convert M/D/YYYY dates to ISO YYYY-MM-DD for proper SQL sorting & date math
    ss["order_date"] = pd.to_datetime(ss["order_date"]).dt.strftime("%Y-%m-%d")
    ss["ship_date"] = pd.to_datetime(ss["ship_date"]).dt.strftime("%Y-%m-%d")
    ss["postal_code"] = ss["postal_code"].astype(str).str.zfill(5)

    # Normalized dimensions (Superstore)
    # Note: In canonical Superstore, a small number of product_ids map to >1 product_name.
    # Keeping the first canonical name per product_id prevents JOIN fan-out (tested in Day 2).
    dim_products = (
        ss.sort_values("order_date")
        .drop_duplicates(subset=["product_id"], keep="first")[
            ["product_id", "category", "sub_category", "product_name"]
        ]
        .reset_index(drop=True)
    )

    dim_customers = (
        ss.sort_values("order_date")
        .drop_duplicates(subset=["customer_id"], keep="first")[
            ["customer_id", "customer_name", "segment"]
        ]
        .reset_index(drop=True)
    )

    # 4 active Superstore regions + 1 planned expansion region (no orders yet)
    # so LEFT / RIGHT / FULL OUTER JOIN examples cleanly illustrate unmatched records
    # without altering the 9,994 real transactions in superstore_orders.
    dim_regions = pd.DataFrame(
        [
            {"region": "West", "region_manager": "Anna Andreadi", "market_status": "Active"},
            {"region": "East", "region_manager": "Chuck Magee", "market_status": "Active"},
            {"region": "Central", "region_manager": "Kelly Williams", "market_status": "Active"},
            {"region": "South", "region_manager": "Cassandra Brandow", "market_status": "Active"},
            {"region": "Canada", "region_manager": "TBD (Expansion)", "market_status": "Planned"},
        ]
    )

    all_dates = pd.date_range(ss["order_date"].min(), ss["ship_date"].max(), freq="D")
    dim_dates = pd.DataFrame(
        {
            "date_key": all_dates.strftime("%Y-%m-%d"),
            "year": all_dates.year,
            "quarter": "Q" + all_dates.quarter.astype(str),
            "month": all_dates.month,
            "month_name": all_dates.strftime("%b"),
            "year_month": all_dates.strftime("%Y-%m"),
            "day_of_week": all_dates.strftime("%a"),
            "is_weekend": (all_dates.dayofweek >= 5).astype(int),
        }
    )

    # Industry reference dimension for NSE 500 (10 actual + 1 watchlist sector)
    industry_meta = {
        "IT": ("Services", 28.0),
        "Banking": ("Financials", 16.0),
        "FMCG": ("Consumer", 42.0),
        "Pharma": ("Healthcare", 30.0),
        "Auto": ("Manufacturing", 22.0),
        "Energy": ("Infrastructure", 14.0),
        "Metals": ("Commodities", 12.0),
        "Cement": ("Infrastructure", 26.0),
        "Telecom": ("Services", 32.0),
        "Chemicals": ("Manufacturing", 27.0),
    }
    dim_industries = pd.DataFrame(
        [
            {"industry": k, "sector_group": v[0], "benchmark_pe": v[1], "coverage_status": "Active"}
            for k, v in industry_meta.items()
        ]
        + [
            {
                "industry": "Renewable Energy",
                "sector_group": "Infrastructure",
                "benchmark_pe": 35.0,
                "coverage_status": "Watchlist",
            }
        ]
    )

    # Build SQLite database
    if DB_PATH.exists():
        DB_PATH.unlink()

    with sqlite3.connect(DB_PATH) as conn:
        nse.to_sql("nse500_companies", conn, index=False, if_exists="replace")
        ss.to_sql("superstore_orders", conn, index=False, if_exists="replace")
        dim_products.to_sql("dim_products", conn, index=False, if_exists="replace")
        dim_customers.to_sql("dim_customers", conn, index=False, if_exists="replace")
        dim_regions.to_sql("dim_regions", conn, index=False, if_exists="replace")
        dim_dates.to_sql("dim_dates", conn, index=False, if_exists="replace")
        dim_industries.to_sql("dim_industries", conn, index=False, if_exists="replace")

        # Indexes for clean query performance
        conn.execute("CREATE UNIQUE INDEX idx_nse_symbol ON nse500_companies(symbol)")
        conn.execute("CREATE UNIQUE INDEX idx_ss_row_id ON superstore_orders(row_id)")
        conn.execute("CREATE INDEX idx_ss_product ON superstore_orders(product_id)")
        conn.execute("CREATE INDEX idx_ss_region ON superstore_orders(region)")
        conn.execute("CREATE INDEX idx_ss_order_date ON superstore_orders(order_date)")
        conn.execute("CREATE UNIQUE INDEX idx_dim_prod ON dim_products(product_id)")
        conn.execute("CREATE UNIQUE INDEX idx_dim_cust ON dim_customers(customer_id)")
        conn.execute("CREATE UNIQUE INDEX idx_dim_reg ON dim_regions(region)")
        conn.execute("CREATE UNIQUE INDEX idx_dim_date ON dim_dates(date_key)")
        conn.execute("CREATE UNIQUE INDEX idx_dim_ind ON dim_industries(industry)")

        expected = {
            "nse500_companies": len(nse),
            "superstore_orders": len(ss),
            "dim_products": len(dim_products),
            "dim_customers": len(dim_customers),
            "dim_regions": len(dim_regions),
            "dim_dates": len(dim_dates),
            "dim_industries": len(dim_industries),
        }

        results = {}
        print("=== SQLite Load Verification (week1_analytics.db) ===")
        for table, exp in expected.items():
            actual = conn.execute(f"SELECT COUNT(*) FROM {table}").fetchone()[0]
            status = "MATCH" if actual == exp else "MISMATCH"
            print(f"  {table:<22} source={exp:<6} sqlite={actual:<6} [{status}]")
            assert actual == exp, f"Row count mismatch on {table}: {actual} != {exp}"
            results[table] = (exp, actual)

    raw_dup_prod = ss.groupby("product_id")["product_name"].nunique()
    fanout_ids = int((raw_dup_prod > 1).sum())
    print(f"\nNote: {fanout_ids} Superstore product_ids map to >1 product_name in raw CSV.")
    print("dim_products deduplicates on product_id to avoid JOIN fan-out in Day 2.")
    print(f"Database saved to: {DB_PATH} ({DB_PATH.stat().st_size:,} bytes)")
    return results


def render_verification_image(results: dict[str, tuple[int, int]]) -> None:
    """Create a clean visual snapshot of loaded SQLite tables & sample SELECT * output."""
    with sqlite3.connect(DB_PATH) as conn:
        nse_head = pd.read_sql_query("SELECT symbol, company_name, industry, market_cap_cr, pe_ratio, roe_pct FROM nse500_companies LIMIT 5", conn)
        ss_head = pd.read_sql_query("SELECT row_id, order_id, order_date, region, category, sales, profit FROM superstore_orders LIMIT 5", conn)

    fig = plt.figure(figsize=(13, 8.5), facecolor="#f8fafc")
    fig.suptitle("SQLite Verification — week1_analytics.db (NSE 500 + Superstore Loaded)", fontsize=15, fontweight="bold", color="#0f172a", y=0.96)
    fig.text(0.5, 0.922, f"Database: {DB_PATH.name} ({DB_PATH.stat().st_size/1024:.1f} KB) | SQLite {sqlite3.sqlite_version} | All 7 table row counts match source CSVs", ha="center", fontsize=10, color="#475569")

    # Top panel: table row counts
    ax0 = fig.add_axes([0.05, 0.62, 0.90, 0.26])
    ax0.axis("off")
    ax0.set_title("1. Table Row Count Verification", loc="left", fontsize=11, fontweight="bold", color="#1e293b", pad=6)
    rows = [[t, f"{exp:,}", f"{act:,}", "MATCH ✓"] for t, (exp, act) in results.items()]
    tbl0 = ax0.table(cellText=rows, colLabels=["Table Name", "Source Rows", "SQLite Rows", "Status"], loc="center", cellLoc="left", colWidths=[0.36, 0.2, 0.2, 0.2])
    tbl0.auto_set_font_size(False)
    tbl0.set_fontsize(9.5)
    tbl0.scale(1, 1.35)
    for (r, c), cell in tbl0.get_celld().items():
        if r == 0:
            cell.set_facecolor("#1e3a8a")
            cell.set_text_props(color="white", fontweight="bold")
        else:
            cell.set_facecolor("#ecfdf5" if c == 3 else ("#ffffff" if r % 2 == 1 else "#f1f5f9"))
            if c == 3:
                cell.set_text_props(color="#047857", fontweight="bold")
        cell.set_edgecolor("#cbd5e1")

    # Middle panel: NSE 500 preview
    ax1 = fig.add_axes([0.05, 0.32, 0.90, 0.24])
    ax1.axis("off")
    ax1.set_title("2. SELECT * FROM nse500_companies LIMIT 5  (500 rows total)", loc="left", fontsize=11, fontweight="bold", color="#1e293b", pad=6)
    tbl1 = ax1.table(cellText=nse_head.values, colLabels=list(nse_head.columns), loc="center", cellLoc="left")
    tbl1.auto_set_font_size(False)
    tbl1.set_fontsize(8.5)
    tbl1.scale(1, 1.35)
    for (r, c), cell in tbl1.get_celld().items():
        if r == 0:
            cell.set_facecolor("#0f766e")
            cell.set_text_props(color="white", fontweight="bold")
        else:
            cell.set_facecolor("#ffffff" if r % 2 == 1 else "#f1f5f9")
        cell.set_edgecolor("#cbd5e1")

    # Bottom panel: Superstore preview
    ax2 = fig.add_axes([0.05, 0.04, 0.90, 0.24])
    ax2.axis("off")
    ax2.set_title("3. SELECT * FROM superstore_orders LIMIT 5  (9,994 rows total)", loc="left", fontsize=11, fontweight="bold", color="#1e293b", pad=6)
    tbl2 = ax2.table(cellText=ss_head.values, colLabels=list(ss_head.columns), loc="center", cellLoc="left")
    tbl2.auto_set_font_size(False)
    tbl2.set_fontsize(8.5)
    tbl2.scale(1, 1.35)
    for (r, c), cell in tbl2.get_celld().items():
        if r == 0:
            cell.set_facecolor("#7c2d12")
            cell.set_text_props(color="white", fontweight="bold")
        else:
            cell.set_facecolor("#ffffff" if r % 2 == 1 else "#f1f5f9")
        cell.set_edgecolor("#cbd5e1")

    out_path = SCRIPT_DIR / "db_loaded_verification.png"
    fig.savefig(out_path, dpi=150, bbox_inches="tight")
    plt.close(fig)
    print(f"Saved verification image: {out_path}")


if __name__ == "__main__":
    counts = build_database()
    render_verification_image(counts)
