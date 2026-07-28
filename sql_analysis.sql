-- ============================================================================
-- Spotify Tracks Dataset — SQL Business Analysis
-- Run against `spotify.db` (SQLite), built from the cleaned dataset.csv
-- Tables: tracks (113,999 rows), genre_summary (114 rows, pre-aggregated)
--
-- Note: this dataset has no date/timestamp columns (it's a snapshot of
-- current audio features + popularity), so date functions are not
-- demonstrated here — including fabricated dates would misrepresent the data.
-- ============================================================================


-- ============================================================================
-- SECTION 1: BASIC SELECT / WHERE / ORDER BY
-- ============================================================================

-- 1. All columns for the most popular track
SELECT * FROM tracks ORDER BY popularity DESC LIMIT 1;

-- 2. Track name, artist, popularity for explicit tracks only, most popular first
SELECT track_name, artists, popularity
FROM tracks
WHERE explicit = 1
ORDER BY popularity DESC
LIMIT 20;

-- 3. Tracks in the "acoustic" genre with high danceability
SELECT track_name, artists, danceability, popularity
FROM tracks
WHERE track_genre = 'acoustic' AND danceability > 0.7
ORDER BY danceability DESC;

-- 4. Tracks between 2 and 4 minutes long with popularity above 80
SELECT track_name, artists, duration_min, popularity
FROM tracks
WHERE duration_min BETWEEN 2 AND 4 AND popularity > 80
ORDER BY popularity DESC;

-- 5. Distinct genres in the dataset
SELECT DISTINCT track_genre FROM tracks ORDER BY track_genre;

-- 6. Tracks NOT in major mode (i.e. minor key) with high energy
SELECT track_name, artists, mode, energy
FROM tracks
WHERE mode = 0 AND energy > 0.85
ORDER BY energy DESC
LIMIT 15;


-- ============================================================================
-- SECTION 2: AGGREGATE FUNCTIONS / GROUP BY / HAVING
-- ============================================================================

-- 7. Average popularity, danceability, and energy per genre
SELECT track_genre,
       ROUND(AVG(popularity), 2)    AS avg_popularity,
       ROUND(AVG(danceability), 3)  AS avg_danceability,
       ROUND(AVG(energy), 3)        AS avg_energy,
       COUNT(*)                     AS track_count
FROM tracks
GROUP BY track_genre
ORDER BY avg_popularity DESC;

-- 8. Genres with average popularity above 45 (filtering on an aggregate → HAVING)
SELECT track_genre, ROUND(AVG(popularity), 2) AS avg_popularity
FROM tracks
GROUP BY track_genre
HAVING AVG(popularity) > 45
ORDER BY avg_popularity DESC;

-- 9. Genres with more than 50 explicit tracks
SELECT track_genre, SUM(explicit) AS explicit_count
FROM tracks
GROUP BY track_genre
HAVING SUM(explicit) > 50
ORDER BY explicit_count DESC;

-- 10. Min, max, avg track duration overall
SELECT MIN(duration_min) AS shortest, MAX(duration_min) AS longest,
       ROUND(AVG(duration_min), 2) AS avg_duration
FROM tracks;

-- 11. Number of tracks per popularity tier (using CASE, see Section 3), grouped
SELECT
    CASE
        WHEN popularity >= 70 THEN 'Hit'
        WHEN popularity >= 50 THEN 'Mid'
        WHEN popularity >= 20 THEN 'Low'
        ELSE 'Flop'
    END AS popularity_tier,
    COUNT(*) AS track_count
FROM tracks
GROUP BY popularity_tier
ORDER BY track_count DESC;

-- 12. Top 10 artists by track count, with average popularity
SELECT artists, COUNT(*) AS track_count, ROUND(AVG(popularity), 2) AS avg_popularity
FROM tracks
GROUP BY artists
ORDER BY track_count DESC
LIMIT 10;


-- ============================================================================
-- SECTION 3: CASE WHEN (business labeling logic)
-- ============================================================================

-- 13. Tag each track with a mood label based on valence
SELECT track_name, artists, valence,
       CASE
           WHEN valence >= 0.66 THEN 'Very Positive'
           WHEN valence >= 0.5  THEN 'Positive'
           WHEN valence >= 0.33 THEN 'Negative'
           ELSE 'Very Negative'
       END AS mood_label
FROM tracks
ORDER BY valence DESC
LIMIT 20;

-- 14. Classify tracks by tempo band for DJ/workout playlist tooling
SELECT track_name, tempo,
       CASE
           WHEN tempo = 0 THEN 'Unknown (detection failure)'
           WHEN tempo < 90 THEN 'Slow'
           WHEN tempo < 120 THEN 'Mid'
           WHEN tempo < 150 THEN 'Upbeat'
           ELSE 'Fast'
       END AS tempo_band
FROM tracks
ORDER BY tempo DESC
LIMIT 20;

-- 15. Compliance flag: explicit + high popularity = priority for clean-version production
SELECT track_name, artists, explicit, popularity,
       CASE
           WHEN explicit = 1 AND popularity >= 60 THEN 'Priority: needs clean version'
           WHEN explicit = 1 THEN 'Explicit, lower priority'
           ELSE 'No action needed'
       END AS compliance_flag
FROM tracks
WHERE explicit = 1
ORDER BY popularity DESC
LIMIT 20;


-- ============================================================================
-- SECTION 4: JOINS
-- (genre_summary is a genre-level aggregate table — used here to demonstrate
--  join types against the track-level table)
-- ============================================================================

-- 16. INNER JOIN — tracks with their genre-level average popularity for context
SELECT t.track_name, t.artists, t.popularity AS track_popularity,
       g.avg_popularity AS genre_avg_popularity
FROM tracks t
INNER JOIN genre_summary g ON t.track_genre = g.track_genre
WHERE t.popularity > g.avg_popularity + 30   -- tracks far above their genre's average
ORDER BY (t.popularity - g.avg_popularity) DESC
LIMIT 20;

-- 17. LEFT JOIN — every genre_summary row kept even if (hypothetically) no matching tracks existed
SELECT g.track_genre, g.n_tracks, COUNT(t.track_id) AS matched_tracks
FROM genre_summary g
LEFT JOIN tracks t ON g.track_genre = t.track_genre
GROUP BY g.track_genre
ORDER BY g.track_genre;

-- 18. RIGHT JOIN — every track kept, genre_summary info attached where available
SELECT t.track_name, t.track_genre, g.avg_popularity
FROM genre_summary g
RIGHT JOIN tracks t ON g.track_genre = t.track_genre
LIMIT 20;

-- 19. FULL OUTER JOIN — combine both tables fully (demonstrates unmatched-row handling)
SELECT t.track_name, t.track_genre AS track_genre_from_tracks,
       g.track_genre AS track_genre_from_summary, g.avg_popularity
FROM tracks t
FULL OUTER JOIN genre_summary g ON t.track_genre = g.track_genre
LIMIT 20;

-- 20. Self-JOIN — find pairs of different tracks by the same artist with a large popularity gap
SELECT a.track_name AS track_a, b.track_name AS track_b, a.artists,
       a.popularity AS pop_a, b.popularity AS pop_b,
       ABS(a.popularity - b.popularity) AS popularity_gap
FROM tracks a
JOIN tracks b ON a.artists = b.artists AND a.track_id < b.track_id
WHERE ABS(a.popularity - b.popularity) > 60
ORDER BY popularity_gap DESC
LIMIT 15;


-- ============================================================================
-- SECTION 5: SUBQUERIES
-- ============================================================================

-- 21. Tracks more popular than the overall average
SELECT track_name, artists, popularity
FROM tracks
WHERE popularity > (SELECT AVG(popularity) FROM tracks)
ORDER BY popularity DESC
LIMIT 20;

-- 22. Genres whose average danceability exceeds the overall average danceability
SELECT track_genre, avg_danceability
FROM genre_summary
WHERE avg_danceability > (SELECT AVG(danceability) FROM tracks)
ORDER BY avg_danceability DESC;

-- 23. Correlated subquery — each track's popularity rank position within its own genre
SELECT t.track_name, t.track_genre, t.popularity,
       (SELECT COUNT(*) FROM tracks t2
        WHERE t2.track_genre = t.track_genre AND t2.popularity > t.popularity) + 1
        AS rank_in_genre
FROM tracks t
WHERE t.track_genre = 'pop'
ORDER BY rank_in_genre
LIMIT 10;

-- 24. Tracks from the single most-represented artist (subquery in FROM/WHERE)
SELECT track_name, popularity
FROM tracks
WHERE artists = (
    SELECT artists FROM tracks
    GROUP BY artists
    ORDER BY COUNT(*) DESC
    LIMIT 1
)
ORDER BY popularity DESC;


-- ============================================================================
-- SECTION 6: COMMON TABLE EXPRESSIONS (CTEs)
-- ============================================================================

-- 25. CTE — genre popularity ranking, then filter to top 10 in a clean two-step query
WITH genre_rank AS (
    SELECT track_genre, AVG(popularity) AS avg_popularity
    FROM tracks
    GROUP BY track_genre
)
SELECT track_genre, ROUND(avg_popularity, 2) AS avg_popularity
FROM genre_rank
ORDER BY avg_popularity DESC
LIMIT 10;

-- 26. Multi-CTE — hits vs. flops feature comparison, computed via two CTEs then joined
WITH hits AS (
    SELECT AVG(danceability) AS d, AVG(energy) AS e, AVG(valence) AS v
    FROM tracks WHERE popularity >= 70
),
flops AS (
    SELECT AVG(danceability) AS d, AVG(energy) AS e, AVG(valence) AS v
    FROM tracks WHERE popularity <= 19
)
SELECT
    hits.d AS hit_danceability, flops.d AS flop_danceability,
    hits.e AS hit_energy, flops.e AS flop_energy,
    hits.v AS hit_valence, flops.v AS flop_valence
FROM hits, flops;

-- 27. CTE feeding a window function — top 3 most popular tracks per genre
WITH ranked AS (
    SELECT track_name, artists, track_genre, popularity,
           ROW_NUMBER() OVER (PARTITION BY track_genre ORDER BY popularity DESC) AS rn
    FROM tracks
)
SELECT track_genre, track_name, artists, popularity
FROM ranked
WHERE rn <= 3
ORDER BY track_genre, rn;


-- ============================================================================
-- SECTION 7: WINDOW / RANKING FUNCTIONS
-- ============================================================================

-- 28. RANK() — global popularity rank (ties share a rank)
SELECT track_name, artists, popularity,
       RANK() OVER (ORDER BY popularity DESC) AS popularity_rank
FROM tracks
ORDER BY popularity_rank
LIMIT 15;

-- 29. DENSE_RANK() — genre rank without gaps after ties
SELECT track_name, track_genre, popularity,
       DENSE_RANK() OVER (PARTITION BY track_genre ORDER BY popularity DESC) AS genre_dense_rank
FROM tracks
WHERE track_genre = 'k-pop'
ORDER BY genre_dense_rank
LIMIT 15;

-- 30. NTILE(4) — split all tracks into 4 popularity quartile buckets
SELECT track_name, popularity,
       NTILE(4) OVER (ORDER BY popularity) AS popularity_quartile
FROM tracks
ORDER BY popularity DESC
LIMIT 20;

-- 31. Running average popularity as tracks are ordered by danceability (illustrative window)
SELECT track_name, danceability, popularity,
       ROUND(AVG(popularity) OVER (
           ORDER BY danceability
           ROWS BETWEEN 500 PRECEDING AND CURRENT ROW
       ), 2) AS rolling_avg_popularity
FROM tracks
ORDER BY danceability
LIMIT 20;

-- 32. LAG/LEAD — compare each track's popularity to the next-most-danceable track
SELECT track_name, danceability, popularity,
       LAG(popularity) OVER (ORDER BY danceability) AS prev_track_popularity,
       LEAD(popularity) OVER (ORDER BY danceability) AS next_track_popularity
FROM tracks
ORDER BY danceability
LIMIT 20;

-- 33. Cumulative distribution — % of catalog at or below each popularity value
SELECT DISTINCT popularity,
       ROUND(CUME_DIST() OVER (ORDER BY popularity) * 100, 2) AS pct_at_or_below
FROM tracks
ORDER BY popularity
LIMIT 30;


-- ============================================================================
-- SECTION 8: VIEWS
-- ============================================================================

-- 34. A reusable view: "hit" tracks (popularity >= 70), for dashboard/report reuse
CREATE VIEW IF NOT EXISTS hit_tracks AS
SELECT track_id, track_name, artists, track_genre, popularity,
       danceability, energy, valence, duration_min
FROM tracks
WHERE popularity >= 70;

-- 35. Query against the view — genre breakdown of hits
SELECT track_genre, COUNT(*) AS hit_count
FROM hit_tracks
GROUP BY track_genre
ORDER BY hit_count DESC
LIMIT 15;

-- 36. A second view: genre-level "scorecard" combining popularity + style features
CREATE VIEW IF NOT EXISTS genre_scorecard AS
SELECT track_genre,
       ROUND(AVG(popularity), 1)     AS avg_popularity,
       ROUND(AVG(danceability), 2)   AS avg_danceability,
       ROUND(AVG(energy), 2)         AS avg_energy,
       ROUND(AVG(valence), 2)        AS avg_valence,
       ROUND(100.0 * SUM(explicit) / COUNT(*), 1) AS pct_explicit,
       COUNT(*)                      AS n_tracks
FROM tracks
GROUP BY track_genre;

-- 37. Query the scorecard view — genres with above-average popularity AND above-average danceability
SELECT * FROM genre_scorecard
WHERE avg_popularity > (SELECT AVG(avg_popularity) FROM genre_scorecard)
  AND avg_danceability > (SELECT AVG(avg_danceability) FROM genre_scorecard)
ORDER BY avg_popularity DESC;


-- ============================================================================
-- SECTION 9: COMBINED / MULTI-CONCEPT BUSINESS QUERIES
-- ============================================================================

-- 38. Top 5 tracks per genre cluster-like grouping, with quartile + rank combined
WITH scored AS (
    SELECT track_name, track_genre, popularity, danceability, energy,
           NTILE(4) OVER (ORDER BY popularity) AS quartile,
           RANK() OVER (PARTITION BY track_genre ORDER BY popularity DESC) AS genre_rank
    FROM tracks
)
SELECT track_name, track_genre, popularity, quartile
FROM scored
WHERE genre_rank = 1 AND quartile = 4
ORDER BY track_genre;

-- 39. Genres where the "hit rate" (share of tracks with popularity >= 70) exceeds 5%
SELECT track_genre,
       ROUND(100.0 * SUM(CASE WHEN popularity >= 70 THEN 1 ELSE 0 END) / COUNT(*), 2) AS hit_rate_pct,
       COUNT(*) AS n_tracks
FROM tracks
GROUP BY track_genre
HAVING hit_rate_pct > 5
ORDER BY hit_rate_pct DESC;

-- 40. Artists with at least 5 tracks, above-average popularity, ranked
WITH artist_stats AS (
    SELECT artists, COUNT(*) AS n_tracks, AVG(popularity) AS avg_popularity
    FROM tracks
    GROUP BY artists
    HAVING COUNT(*) >= 5
)
SELECT artists, n_tracks, ROUND(avg_popularity, 2) AS avg_popularity,
       RANK() OVER (ORDER BY avg_popularity DESC) AS popularity_rank
FROM artist_stats
ORDER BY popularity_rank
LIMIT 20;
