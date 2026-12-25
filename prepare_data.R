# Builds the dataset that the Shiny app reads.
# Run this from the project root whenever the raw data or cleaning scripts change.

source("kdrama1_df.R") # creates kdrama_dataset from kdrama.json
source("kdrama2_df.R") # creates recommendation_summary from reviews.csv

kdrama_final <- left_join(
  kdrama_dataset,
  # the app only uses the average scores, so leave out the full review texts
  recommendation_summary %>% select(-title, -review_texts),
  by = "title_clean"
)

saveRDS(kdrama_final, "K-Explorer/kdrama_final.rds")
