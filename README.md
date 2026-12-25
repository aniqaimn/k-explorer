# K-Explorer 🎬

**[Try the live app](https://01a2aec4-69fb-c242-e633-dcf78102643c.share.connect.posit.cloud/)**

An interactive R Shiny app for exploring Korean dramas and finding the next one to watch. It covers more than 1,700 dramas from 1975 to 2025, with average review scores for 700 of them.

I built this as my final project for COMPFOR 133.

![Recommendation tab with genre, year and episode filters beside a ranked table of dramas](screenshots/recommendations.png)

## Features

**Recommendation**
- Filter by genre, year range and maximum number of episodes
- Sort by overall score, year, episodes or runtime
- Click a title to see its details, score breakdown and full description
- Mark a drama ⭐ (watchlist) or ✔ (watched), and it no longer appears in your recommendations

**Statistics**
- Interactive charts of dramas per year, top genres, episode counts and runtimes
- Adjust the year range and the number of genres shown

**User Profile**
- See your watchlist and watched dramas by entering your username

![Statistics tab with four charts: dramas per year, top genres, episodes and runtime](screenshots/statistics.png)

## Run it locally

You need [R](https://cran.r-project.org/), and [RStudio](https://posit.co/download/rstudio-desktop/) is recommended.

1. Clone this repository and open `project.Rproj` in RStudio.
2. Install the packages:

   ```r
   install.packages(c("shiny", "tidyverse", "DT", "patchwork", "plotly", "jsonlite"))
   ```

3. Start the app:

   ```r
   shiny::runApp("K-Explorer")
   ```

The cleaned dataset is included, so there is nothing else to prepare. To rebuild it from the raw data, run `source("prepare_data.R")` from the project root.

## How it works

1. `kdrama1_df.R` flattens the nested drama JSON into a table, cleans the genres and platforms, and works out the average runtime.
2. `kdrama2_df.R` averages the review scores for each drama and creates a cleaned title for matching the two datasets.
3. `prepare_data.R` runs both scripts, joins the results and saves `K-Explorer/kdrama_final.rds`.
4. `K-Explorer/app.R` loads that file and runs the app. It also groups similar genres, such as "Romantic comedy" and "Sitcom" under "Comedy".

Recommendations come from filtering and sorting on your preferences, not from a machine learning model.

## Project structure

```
├── K-Explorer/
│   ├── app.R               # Shiny app
│   ├── kdrama_final.rds    # cleaned dataset used by the app
│   └── manifest.json       # R packages needed for hosting
├── prepare_data.R          # builds kdrama_final.rds
├── kdrama1_df.R            # cleans the drama data
├── kdrama2_df.R            # summarizes the reviews
├── kdrama.json             # raw drama data
├── reviews.csv             # raw reviews (10,625 rows)
├── korean_drama.csv        # extra dataset, not used by the app
├── K-Explorer.Rmd          # notebook with data checks
└── K-Explorer - Aniq Aiman.pdf   # project proposal
```

## Known limitations

- Usernames have no password, so anyone who enters the same name sees the same lists.
- Watchlists are saved to a CSV file beside the app. On a hosted version they may be cleared when the app restarts.
- Datasets are matched by title, so different dramas that share a title (such as the two called *Crazy Love*) also share scores and a details page.
- Dramas without reviews have no score and appear last when sorting by score.

## Data

Drama information comes from Wikipedia, in JSON format. Review scores come from a separate dataset of user reviews. The data belongs to its original sources and is used here for a class project.

## Built with

R, Shiny, tidyverse, ggplot2, Plotly, DT

## Author

Aniq Aiman
