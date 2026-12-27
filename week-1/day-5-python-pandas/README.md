# Day 5 — Python for Data — Pandas Baseline Analysis

**Datasets:** `../data/practice_nse500_companies_synthetic.csv` + `../data/Sample - Superstore.csv`

## Files
- `analysis_day5.ipynb` — Executed Jupyter notebook covering loading both CSVs, `.head()`, `.info()`, `.describe()`, `.value_counts()`, missing-value & duplicate checks, filtering with `.loc[]`, feature engineering (`ship_days`, `profit_margin_pct`, `pct_of_52w_high`), `.groupby()` aggregations, Matplotlib distributions, and CSV exports.
- `superstore_revenue_histograms.png` — 4-panel visual summary (Superstore sales histogram, revenue by region & category, NSE 500 market-cap histogram, monthly trend 2014–2017).
- `superstore_cleaned.csv`, `nse500_cleaned.csv`, `regional_category_summary.csv` — Exported cleaned datasets & KPI summary ready for downstream MLflow weeks.

## Viva Notes
- **DataFrame vs Python list:** A DataFrame is a 2D labeled, column-typed tabular structure powered by NumPy vectorized operations; a list is a 1D general-purpose sequence.
- **`.groupby()`:** Follows the split–apply–combine pattern to partition rows, compute aggregates/transforms, and recombine results.
- **`.loc` vs `.iloc`:** `.loc` selects by label/boolean mask (inclusive slice end); `.iloc` selects by integer position (exclusive slice end).
