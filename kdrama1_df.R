library(jsonlite)
library(tidyverse) # dplyr, purrr
library(tibble)

# import from json file to df
kdrama_raw <- fromJSON("kdrama.json", flatten = TRUE)

# only the drama part
kdrama_dataset <- kdrama_raw$dramas %>%
  # converting the vector in tibble
  enframe(name = "slug_title", value = "info") %>%
  mutate(
    # pullout the metadata part into new column
    metadata = map(info, "metadata"),
    # pullout the description in to new column
    description = map_chr(info, "description", .default = NA_character_)
  ) %>%
  # remove info
  select(-info) %>%
  # expand the metadata childeren into each column
  unnest_wider(metadata) %>%
  # turn the episode and year to numeric so that we can analyse
  mutate(
    year = map_dbl(year,
                   \(x) if (length(x) == 0) NA_real_ 
                   else as.numeric(x[1])
    ),
    episodes = map_dbl(episodes,
                       \(x) if (length(x) == 0) NA_real_ 
                       else as.numeric(x[1])
    ),
    runtime_per_episode = map_chr(runtime_per_episode,
                                  \(x) if (length(x) == 0) NA_character_ 
                                  else as.character(x[1])
    )
  ) %>%
  # since these columns has inconsistent value
  mutate(
    genres = map(genres, \(x) {
      if (is.null(x)) return(NA_character_)
      if (length(x) == 1) return(str_trim(x))
      str_trim(x)
    }),
    # use str_trim to remove whitespace
    streaming_platforms = map(streaming_platforms, \(x) {
      if (is.null(x) || length(x) == 0) return(NA_character_)
      str_trim(x)
    })
  ) %>%
  mutate(
    # only take the wikipedia_url only in the source_info
    wikipedia_url = map_chr(`_source_info`, \(x){
      if (is.null(x)) NA_character_ 
      else x$wikipedia_url
      })
  ) %>%
  select(-`_source_info`,-completion_status) %>%
  # extract the runtime, to take the average only
  mutate(
    runtime_mean = map_dbl(runtime_per_episode, \(x) {
      # if the existing data alr NA
      if (is.na(x)) return(NA_real_)
      
      # extract all numbers *(xx,xx)
      nums <- str_extract_all(x, "\\d+")[[1]] %>% as.numeric()
      
      if (length(nums) == 0) {
        return(NA_real_)
      } else if (length(nums) == 1) {
        return(nums)
      } else {
        return(mean(nums))
      }
      
    })
  ) %>%
  # need to drop it since most data are missing
  select(-content_rating, -viewer_ratings)
  



