# Spotify Tracks Analytics — Project Documentation

## 1. Project Overview
A full-cycle data analytics project on Spotify's public tracks dataset —
114,000 tracks spanning 114 genres, each described by 15 audio features
(danceability, energy, valence, tempo, etc.) plus a 0–100 popularity score.
The project moves from raw data to cleaned data, to exploratory analysis, to
statistical testing, to predictive modeling and genre clustering, ending in a
consolidated set of business recommendations.

## 2. Business Problem
A music streaming platform (or a label's A&R/content team) needs to answer:
*What actually drives a track's popularity, and how should that inform
content acquisition, playlist curation, and marketing investment?*
Without this analysis, content and marketing decisions rely on intuition
rather than evidence from the platform's own catalog.

## 3. Objectives
1. Understand the structure and quality of the raw dataset.
2. Clean the data and engineer business-relevant features.
3. Explore popularity, genre, mood, and production-style patterns.
4. Quantify statistically whether observed differences (e.g. explicit vs.
   non-explicit) are meaningful.
5. Test whether popularity can be predicted from audio features alone, and
   whether genres can be usefully grouped into meta-clusters.
6. Translate every finding into a concrete, actionable business recommendation.

## 4. Dataset Description
- **Source:** Spotify Tracks Dataset (Kaggle), `dataset.csv`
- **Size:** 114,000 rows × 21 columns (114 genres × 1,000 tracks each)
- **Key columns:** `popularity`, `duration_ms`, `explicit`, `danceability`,
  `energy`, `key`, `loudness`, `mode`, `speechiness`, `acousticness`,
  `instrumentalness`, `liveness`, `valence`, `tempo`, `time_signature`,
  `track_genre`
- **Known data characteristic:** ~24,000 `track_id` values appear more than
  once because Spotify tags the same physical track under multiple genres.
  This is expected behavior in the source data, not a duplication error, and
  was preserved rather than removed.

## 5. Methodology
1. **Data Cleaning** — dropped 3 rows with missing core identifiers (0.003%
   of data), fixed data types (`explicit`/`mode` to integer), flagged (not
   removed) 0-BPM tempo readings as sensor/detection failures.
2. **Feature Engineering** — added `duration_min`, `popularity_tier`
   (Flop/Low/Mid/Hit), `mood` (from valence), and `loudness_norm` (rescaled
   to 0–1 for comparability with other audio features).
3. **EDA** — 29 visualizations across histograms, bar/box/violin charts, a
   correlation heatmap, hexbin density plots (for the 114K-row scatter
   relationships), a treemap, a bubble chart, a pairplot, a joint plot, a
   strip plot, and a cumulative-distribution area chart — each tied to an
   explicit business question.
4. **Statistical Analysis** — correlation/covariance, percentiles and
   z-score outlier detection, a Welch's t-test (explicit vs. non-explicit
   popularity), and a 95% confidence interval on mean popularity.
5. **Advanced Analytics** — a Random Forest regressor predicting popularity
   from audio features (with feature importances), and K-Means clustering
   of genre-level audio profiles (visualized via PCA) to find meta-genre groupings.
6. **SQL Analysis** — 40 business-focused queries against a SQLite copy of
   the cleaned data, covering SELECT/WHERE/ORDER BY, aggregates,
   GROUP BY/HAVING, CASE WHEN, all join types (INNER/LEFT/RIGHT/FULL/self),
   subqueries (including correlated), CTEs, window/ranking functions
   (ROW_NUMBER, RANK, DENSE_RANK, NTILE, LAG/LEAD, CUME_DIST), and views.
   All 40 queries were executed and verified error-free against the actual
   dataset. (Note: this dataset has no date/timestamp fields, so date
   functions are not included — fabricating dates would misrepresent the data.)
7. **Dashboard Design** — a Power BI dashboard design and DAX-measure guide
   (see `powerbi_dashboard_guide.md`), since building a live `.pbix` file
   isn't possible in this environment.

## 6. Data Cleaning Process (Summary)
| Step | Action | Rationale |
|---|---|---|
| Drop index column | Removed `Unnamed: 0` | Pure row index, no analytical value |
| Drop incomplete rows | Removed 3 rows missing artist/album/track name | Negligible volume (0.003%), unusable for identification |
| Fix dtypes | `explicit`, `mode` cast to int | Enables numeric aggregation (SUM, AVG) |
| Flag invalid tempo | `tempo_valid` boolean added, 0-BPM rows excluded only from tempo-specific charts | Preserves the row's other feature data while preventing a known sensor-failure artifact from distorting tempo analysis |
| Preserve genre-tag duplicates | `track_id` duplicates kept | Reflects real Spotify multi-genre tagging; removing them would understate genre-level counts |

## 7. Exploratory Data Analysis (Summary)
See `spotify_analysis.ipynb`, Section 3, for the full set of 29 visualizations,
each with an explicit Business Question → Observation → Insight →
Recommendation structure. Headline findings are consolidated in Section 9 below.

## 8. SQL Analysis (Summary)
See `sql_analysis.sql` for all 40 queries, organized into 9 sections (basic
querying, aggregates, CASE logic, joins, subqueries, CTEs, window functions,
views, and combined business queries). Each query is commented with what
business question it answers.

## 9. Key Insights
See `business_insights.md` for the full 26-row insights table (finding →
business meaning → recommendation → expected impact). Headline takeaways:
- **Genre dominates popularity** far more than any single audio feature.
- **Audio features alone are a weak popularity predictor** (Random Forest
  R² well under 0.5) — non-audio factors (artist reach, marketing, playlist
  placement) almost certainly matter more.
- **Danceability and valence map cleanly onto genre identity**, making them
  reliable, automatable signals for mood/style-based playlist curation —
  just not for popularity forecasting.
- **114 genres collapse into ~5 musically coherent meta-clusters**, useful
  for simplifying executive-level reporting.

## 10. Dashboard Overview
See `powerbi_dashboard_guide.md` for the full design: KPI cards (total
tracks, avg. popularity, % explicit, hit rate), genre-level drill-down
visuals, a mood-quadrant scatter, and slicers for genre/explicit/popularity
tier — plus the exact DAX measures needed to build it in Power BI.

## 11. Recommendations
1. Shift promotion budget toward the mid-tier (popularity 20–49) rather than
   spreading it evenly across the whole catalog.
2. Use genre — not audio features — as the primary lens for A&R and content
   investment decisions.
3. Automate mood/style playlist seeding using genre-level valence and
   danceability averages.
4. Treat any future "popularity predictor" tool as needing external
   (non-audio) data to be viable.
5. Adopt the 5-cluster meta-genre grouping for simplified, executive-facing reporting.

## 12. Limitations
- No artist-metadata, timestamp, or marketing/placement data is present in
  this dataset — several open questions (e.g. does playlist placement matter
  more than genre?) cannot be answered without joining external data.
- Popularity is a single snapshot, not a time series — no trend or lifecycle
  analysis was possible.
- The regression model uses lightly-tuned hyperparameters; further tuning
  could modestly change the exact R² but is very unlikely to overturn the
  core "audio features are a weak predictor" conclusion.

## 13. Future Improvements
- Join artist-level metadata (follower counts, verified status) to test its
  explanatory power against audio features.
- Introduce a time dimension if release-date/streaming-history data becomes available.
- Try gradient-boosted trees (XGBoost/LightGBM) with proper hyperparameter tuning.
- Validate the 5-cluster genre grouping against Spotify's own published
  genre-family taxonomy.
