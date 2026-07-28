# Power BI Dashboard — Implementation Guide

A live `.pbix` file can't be generated in this environment (Power BI Desktop
isn't available here), so this is a complete build guide: load the same
`dataset.csv`, follow the steps below, and you'll get the dashboard described.

## 1. Data Load & Model
1. **Get Data → Text/CSV** → load `dataset.csv`.
2. In Power Query, replicate the cleaning done in the notebook:
   - Remove the `Column1`/index column.
   - Remove rows where `artists`, `album_name`, or `track_name` are null (3 rows).
   - Change `explicit` and `mode` to Whole Number.
   - Add a custom column `duration_min = [duration_ms] / 60000`.
   - Add a custom column `popularity_tier` via conditional column:
     `>=70 → "Hit"`, `>=50 → "Mid"`, `>=20 → "Low"`, else `"Flop"`.
3. Load to the model as a single table, `Tracks`.

## 2. DAX Measures
```dax
Total Tracks = COUNTROWS(Tracks)

Avg Popularity = AVERAGE(Tracks[popularity])

% Explicit =
DIVIDE(
    CALCULATE(COUNTROWS(Tracks), Tracks[explicit] = 1),
    [Total Tracks]
)

Hit Rate =
DIVIDE(
    CALCULATE(COUNTROWS(Tracks), Tracks[popularity] >= 70),
    [Total Tracks]
)

Avg Danceability = AVERAGE(Tracks[danceability])
Avg Energy = AVERAGE(Tracks[energy])
Avg Valence = AVERAGE(Tracks[valence])

Genre Rank =
RANKX(
    ALL(Tracks[track_genre]),
    CALCULATE(AVERAGE(Tracks[popularity]))
)
```

## 3. Page Layout — "Executive Overview"
- **Top row — KPI Cards:** Total Tracks · Avg Popularity · % Explicit · Hit Rate
  (use the four measures above, formatted as Card visuals with the Spotify
  green `#1DB954` accent).
- **Left — Genre Bar Chart:** Top 15 genres by `Avg Popularity` (horizontal bar),
  with a drill-down to track-level table on click.
- **Center — Mood Quadrant Scatter:** X = `Avg Valence`, Y = `Avg Energy`,
  size = `Total Tracks`, one point per genre — mirrors the notebook's mood-quadrant analysis.
- **Right — Popularity Tier Donut:** share of catalog in Hit/Mid/Low/Flop tiers.
- **Bottom — Track Table:** sortable table of track_name, artists, track_genre,
  popularity, danceability, energy — filtered by whatever's selected above.

## 4. Slicers (top of page, applied to the whole page)
- `track_genre` (dropdown, searchable — 114 values)
- `explicit` (toggle: All / Explicit only / Clean only)
- `popularity_tier` (multi-select: Hit / Mid / Low / Flop)

## 5. Interactivity
- **Drill-down:** Genre bar chart → clicking a genre filters the track table
  and updates all KPI cards to that genre's subset.
- **Tooltips:** On the mood-quadrant scatter, show a tooltip page with the
  genre's avg. danceability, avg. energy, avg. valence, and track count.
- **Navigation buttons:** Add a second page ("Artist Explorer") with a bar
  chart of top artists by track count and by avg. popularity (as built in
  the notebook's Section 3.19), and a button on the Overview page linking to it.

## 6. Color Theme
- Primary accent: Spotify green `#1DB954`
- Background/text: Spotify black `#191414` / white
- Use a sequential green palette for "more popular = darker green" on the
  genre bar chart and mood-quadrant bubble sizes, for visual consistency
  with the notebook's chart styling.

## 7. Executive Summary Text Box
Include a static text box on the Overview page with the headline finding from
the analysis, e.g.:

> "Genre is the strongest driver of track popularity — far more than any
> single audio feature. Audio-feature-only models explain only a modest share
> of popularity variance, meaning marketing, artist reach, and playlist
> placement likely matter more than production style."
