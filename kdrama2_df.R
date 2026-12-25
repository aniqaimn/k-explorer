library(tidyverse) # dplyr, purrr
library(tibble)

# make a new data frame for the summary of each drama
recommendation_summary <- read_csv("reviews.csv") %>%
  group_by(title) %>%
  summarise(
    avg_story_score = mean(story_score, na.rm = TRUE),
    avg_acting_score = mean(acting_cast_score, na.rm = TRUE),
    avg_music_score = mean(music_score, na.rm = TRUE),
    avg_rewatch_value = mean(rewatch_value_score, na.rm = TRUE),
    avg_overall_score = mean(overall_score, na.rm = TRUE),
    # combined all of the reviews
    review_texts = list(review_text),
    n_reviews = n(),
    .groups = "drop"
  )

# make a name_id to merge both
kdrama_dataset <- kdrama_dataset %>%
  mutate(title_clean = str_to_lower(title) %>%
           str_replace_all("[^a-z0-9]", ""))

recommendation_summary <- recommendation_summary %>%
  mutate(title_clean = str_to_lower(title) %>%
           str_replace_all("[^a-z0-9]", ""))

# since bravomylife only has m-to-m relationship, sso we instead overwite the 
# clean_title
kdrama_dataset <- kdrama_dataset %>%
  mutate(
    title_clean = case_when(
      title_clean == "bravomylife" & year == 2017 ~ "bravomylife17",
      title_clean == "bravomylife" & year == 2022 ~ "bravomylife22",
      TRUE ~ title_clean
    )
  )

recommendation_summary <- recommendation_summary %>%
  mutate(
    title_clean = case_when(
      title == "Bravo My Life" ~ "bravomylife17",
      title == "Bravo, My Life" ~ "bravomylife22",
      TRUE ~ title_clean
    )
  )

