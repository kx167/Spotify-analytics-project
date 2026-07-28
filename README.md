# Spotify Tracks Data Analytics Project

A complete, business-driven data analytics project on Spotify's 114,000-track
dataset (114 genres) — cleaning, EDA (29 visualizations), statistical
analysis, predictive modeling, genre clustering, SQL analysis (40 queries),
and a Power BI dashboard design.

## Contents

| File | What it is |
|---|---|
| `spotify_analysis.ipynb` | Main deliverable — fully executed notebook: data understanding, cleaning, feature engineering, 29 EDA visualizations (each with a business Q&A framing), statistical tests, a popularity-prediction model, and genre clustering |
| `sql_analysis.sql` | 40 verified, executable SQL queries covering SELECT/WHERE, aggregates, GROUP BY/HAVING, CASE WHEN, all join types, subqueries, CTEs, window/ranking functions, and views |
| `business_insights.md` | 26 business insights (Finding → Meaning → Recommendation → Impact) |
| `powerbi_dashboard_guide.md` | Full Power BI dashboard design + exact DAX measures to build it |
| `documentation.md` | Full project write-up: business problem, objectives, methodology, cleaning process, limitations, future improvements |
| `requirements.txt` | Python dependencies to reproduce the notebook |

## Headline Findings
- **Genre is the #1 driver of popularity** — far more than any single audio feature.
- **Audio features alone are a weak popularity predictor** (Random Forest R² well under 0.5) — external factors (marketing, artist reach, playlist placement) likely matter more.
- **Danceability and valence map cleanly onto genre identity**, making them reliable signals for automated mood/style playlist curation.
- **114 genres collapse into ~5 musically coherent meta-clusters**, useful for simplified executive reporting.

## How to Run
```bash
pip install -r requirements.txt
jupyter notebook spotify_analysis.ipynb
```

For the SQL analysis, build the SQLite database from the same cleaned data
and run `sql_analysis.sql` against it (see `documentation.md` Section 5 for
the cleaning steps applied before loading).

## Dataset
Source: [Spotify Tracks Dataset on Kaggle](https://www.kaggle.com/) —
114,000 tracks × 21 columns. The raw CSV is not included in this repo (large
file); download from Kaggle and place as `dataset.csv` in the project root to reproduce.

## Author
Kishan — [github.com/kx167](https://github.com/kx167)
