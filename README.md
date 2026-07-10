# Anime Rating Predictor — Data Pipeline

Part 1 of 2 of the Anime Rating Predictor project. This repo contains the R data pipeline that cleans a raw MyAnimeList dataset and trains a linear regression model whose coefficients power the Java prediction API.

**Part 2 (Spring Boot API):** [anime-predictor-api](https://github.com/ozzy2657/anime-predictor-api)

---

## What This Does

Raw anime data from Kaggle is messy — missing ratings, text where numbers should be, genres crammed into a single comma-separated column. This pipeline fixes all of that and extracts statistical insights that the Java API uses to predict ratings.

**Pipeline steps:**

1. Load raw `anime.csv` from the MyAnimeList Kaggle dataset (~12,000 rows)
2. Drop rows with missing ratings, episodes, members, genre, or type
3. Convert episodes, rating, and members to numeric types
4. Convert anime type to a factor (TV, Movie, OVA, ONA, Special, Music)
5. One-hot encode the genre column — splits comma-separated genres like `"Action, Adventure, Fantasy"` into individual TRUE/FALSE columns for each genre
6. Train a multivariate linear regression model using `lm(rating ~ .)`
7. Export `cleaned_anime.csv` for the Java API to consume

---

## Key Findings from the Model

Running `summary(model)` revealed which features actually predict anime ratings:

| Feature | Effect | Significance |
|---|---|---|
| `members` | +0.0000045 per member | ★★★ strongest predictor |
| `Josei` genre | +0.566 | ★★★ |
| `Dementia` genre | −1.027 | ★★★ largest negative |
| `Mystery` genre | +0.386 | ★★★ |
| `Shounen` genre | +0.378 | ★★★ |
| `typeTV` | +0.222 vs baseline | ★★★ |
| `typeONA` | −0.580 vs baseline | ★★★ |

Model R²: `0.37` — genre, type, episodes, and member count explain 37% of rating variance.

---

## Visualizations

Three ggplot2 charts produced during EDA:

- **Popularity vs Rating** — scatter plot of members vs rating with smoothed trend line
- **Type vs Rating** — boxplot showing rating distribution by anime type (TV, Movie, OVA etc)
- **Episode Count vs Rating** — scatter with log-scaled x-axis to handle skewed episode counts

---

## Tech Stack

| Tool | Purpose |
|---|---|
| R | Data cleaning, feature engineering, modeling |
| dplyr | Data manipulation and filtering |
| ggplot2 | Exploratory data visualizations |
| stringr | Genre string splitting and detection |
| Base R `lm()` | Linear regression model training |

---

## Dataset

**Source:** [MyAnimeList Dataset — Kaggle](https://www.kaggle.com/datasets/CooperUnion/anime-recommendations-database)

- ~12,000 anime titles
- Columns used: `genre`, `type`, `episodes`, `rating`, `members`
- Rows after cleaning: ~11,800

---

## Architecture

This repo is one half of a polyglot ML pipeline:

```
R (this repo)                    Java (anime-predictor-api)
─────────────────                ──────────────────────────
Load raw CSV         →           
Clean + engineer     →           
Train lm() model     →           Extract coefficients
Export cleaned CSV   ──────────► Load CSV into memory
                                 Apply regression formula
                                 Serve predictions via REST API
```

R does what R is best at — statistical modeling and data wrangling. Java does what Java is best at — building production-ready APIs. Each language handles its own responsibility.

---

## How to Run

**Requirements:** R 4.x, RStudio

```r
# Install dependencies
install.packages(c("dplyr", "ggplot2", "stringr"))

# Run the pipeline
source("anime Filter.R")
```

Output: `cleaned_anime.csv` in the working directory.
