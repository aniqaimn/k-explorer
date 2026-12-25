library(shiny)
library(tidyverse)
library(DT) # interactive table
library(patchwork) # for multi panel
library(plotly) # interactive plot
library(readr)

### DATA LOADING ###

# built by prepare_data.R in the project root
kdrama_final <- readRDS("kdrama_final.rds")

# helper function

# to condense all of the genre into one particular theme
recode_genre <- function(x) {
  case_when(
    x %in% c("Sci-fi", "Science fiction", "Science Fiction", "Military sci-fi") ~ "Sci-Fi",
    x %in% c("Coming-of-age", "Coming of age") ~ "Coming of Age",
    x %in% c("Comedy drama", "Black comedy", "Romantic comedy", "Sitcom") ~ "Comedy",
    x %in% c("Political drama", "Political thriller") ~ "Political",
    x %in% c("Psychological drama", "Psychological thriller") ~ "Psychological",
    x %in% c("Family drama") ~ "Family",
    x %in% c("Medical drama") ~ "Medical",
    x %in% c("Legal drama") ~ "Legal",
    x %in% c("Sports drama") ~ "Sports",
    x %in% c("War drama") ~ "War",
    x %in% c("Crime drama", "Police procedural", "Noir") ~ "Crime",
    x %in% c("Period drama", "Historical") ~ "Historical",
    x %in% c("Romantic thriller") ~ "Thriller",
    TRUE ~ x
  )
}

# helper code

# new df for genre list rows
kdrama_genres_long <- kdrama_final %>%
  # only take title, genres, and its id
  select(title_clean, title, genres) %>%
  unnest_longer(genres) %>%
  mutate(
    genres = str_squish(genres),
    genre_group = recode_genre(genres)
  )

#list of all genres
all_genres <- kdrama_genres_long %>%
  distinct(genre_group) %>%
  arrange(genre_group) %>%
  pull(genre_group)

#list of all years in kdrama list
all_years <- kdrama_final %>%
  # filter year that has na
  filter(!is.na(year)) %>%
  distinct(year) %>%
  arrange(year) %>%
  pull(year) 

#list of all episodes in kdrama list
all_episodes <- kdrama_final %>%
  # filter year that has na
  filter(!is.na(episodes)) %>%
  distinct(episodes) %>%
  arrange(episodes) %>%
  pull(episodes) 

### END OF DATA LOADING ###
ui <- fluidPage(
  
  # HTML script implementation - inject JS into the page
  # used when user click the wachlist and watched button
  # and when the user click the title
  tags$script(HTML("
    $(document).on('click', '.watchlist', function() {
      Shiny.setInputValue('add_watchlist', $(this).data('id'), {priority: 'event'});
    });
    
    $(document).on('click', '.watched', function() {
      Shiny.setInputValue('add_watched', $(this).data('id'), {priority: 'event'});
    });
    
    $(document).on('click', '.drama_title', function() {
      Shiny.setInputValue('show_drama_detail', $(this).data('id'), {priority: 'event'});
    });
  ")), 
  # note: we use `$(this).data('id')` since we passed 
  #`data-id="', title_clean,` in server
  
  fluidRow(
    column(
      width = 8,
      h2("K-Explorer 🎬")
    ),
    br(),
    fluidRow(
      column(1, strong("Username:")),
      column(3, textInput("username", NULL, ""))
    )
  ),
  
  tabsetPanel(
    # --- TAB 1: Recommendation ---
    tabPanel(
      "Recommendation",
      br(),
      fluidRow(
        column( # has 12 width in total (8/12 =0.667)e
          width = 8, offset = 2,
          fluidRow(
            # 1st column:4
            column(
              width = 3,
              wellPanel(
                h4("Preferences"),
                selectInput("genre", "Genre:",
                            choices = c("All", all_genres), 
                            selected = "All"),
                sliderInput("year", "Year range:",
                            min = min(all_years),
                            max = max(all_years),
                            value = c(min(all_years), max(all_years))
                ),
                sliderInput("episodes", "Max Episodes:",
                            min = min(all_episodes),
                            max = max(all_episodes),
                            value = max(all_episodes)
                ),
                selectInput(
                  "sort_by",
                  "Sort recommendations by:",
                  choices = c(
                    "Overall score" = "avg_overall_score",
                    "Year" = "year",
                    "Episodes" = "episodes",
                    "Runtime" = "runtime_mean"
                  ),
                  selected = "avg_overall_score"
                ),
                
                radioButtons(
                  "sort_order",
                  "Order:",
                  choices = c("Descending" = "desc", "Ascending" = "asc"),
                  selected = "desc",
                  inline = TRUE
                ),
              )
            ),
            # 2nd column: 8
            column(
              width = 9,
              uiOutput("recommendation_main_ui") # use DT feature, based o ui
            )
          )
        )
      )
    ),
              
    # --- TAB 2: Statistics ---
    tabPanel(
      "Statistics",
      br(),
      # title
      fluidRow(
        column(
          width = 10, offset = 1,
          h3("K-Drama Trends")
        )
      ),
      # top global control
      fluidRow(
        column(
          width = 10, offset = 1,
          wellPanel(
            sliderInput(
              "stats_year",
              "Year range:",
              min = min(kdrama_final$year, na.rm = TRUE),
              max = max(kdrama_final$year, na.rm = TRUE),
              value = c(
                min(kdrama_final$year, na.rm = TRUE),
                max(kdrama_final$year, na.rm = TRUE)
              )
            )
          )
        )
      ),
      
      br(),
      
      # plots row
      fluidRow(
        column(
          width = 12,
          wellPanel(
          plotlyOutput("multi_panel_plot", height = "300px")
          )
        )
      ),
      
      br(),
      
      # controls under only the relevant plots
      fluidRow(
        
        column(
          width = 3
          # empty under year plot
        ),
        
        column(
          width = 3,
          sliderInput(
            "top_n_genres",
            "Top N genres:",
            min = 5, max = 20, value = 10
          )
          
        ),
        
        column(
          width = 3,
          checkboxInput(
            "remove_outliers",
            "Remove extreme outliers",
            value = TRUE
          )
        ),
        
        column(
          width = 3
          # empty under runtime plot
        )
      )
    ),
    
    # --- TAB 3: Profile ---
    tabPanel(
      "User Profile",
      fluidRow(
        br(),
        column(
          width = 6,
          wellPanel(
            h3("Your Watchlist"),
            DTOutput("watchlist_table")
            )
        ),
        column(
          width = 6,
          wellPanel(
            h3("Watched Dramas"),
            DTOutput("watched_table")
          )
        )
      )
    )
  )
)


server <- function(input, output, session) {
  
  # current database that will store the data
  if (file.exists("user_drama_status.csv")) {
    user_drama_status <- read_csv("user_drama_status.csv", show_col_types = FALSE)
  } else { # the default one of the csv doesnt exist
    user_drama_status <- tibble(
      username = character(),
      title_clean = character(),
      status = character()
    )
  }
  # clickable title purposes
  selected_drama <- reactiveVal(NULL)
  detail_page <- reactiveVal("info")
  description_page <- reactiveVal(1) # for pagination
  
  # when title is clicked
  observeEvent(input$show_drama_detail, {
    selected_drama(input$show_drama_detail)
    detail_page("info")
  })
  
  # when full description is clicked
  observeEvent(input$go_description, {
    detail_page("description")
    description_page(1)
  })
  
  # when baxk to info is clicked
  observeEvent(input$back_to_info, {
    detail_page("info")
  })
  
  # when back to rec or table is clicked
  observeEvent(input$back_to_table, {
    selected_drama(NULL)
  })
  
  # reactive copy of the user table
  # this is the full user-status table that can be updated live
  user_status <- reactiveVal(user_drama_status)
  
  # data that will be used based on the current user
  user_data <- reactiveValues(
    watched = character(),
    wishlist = character()
  )
  
  # load the selected username into user data
  observeEvent(input$username, { # happen when user put their name
    # if username box is empty, reset current session profile
    if (is.null(input$username) || trimws(input$username) == "") {
      user_data$watched <- character()
      user_data$wishlist <- character()
      return()
    }
    
    user_rows <- user_status() %>%   # use the live updated user table
      filter(username == input$username)
    
    user_data$watched <- user_rows %>%
      filter(status == "watched") %>%
      pull(title_clean)
    
    user_data$wishlist <- user_rows %>%
      filter(status == "watchlist") %>%
      pull(title_clean)
  }, ignoreInit = FALSE)
  
  # another observae event for the desc pagination
  observeEvent(input$next_desc, {
    req(selected_drama())
    
    drama <- kdrama_final %>%
      filter(title_clean == selected_drama()) %>%
      slice(1)
    
    sections <- split_description_sections(drama$description)
    
    if (description_page() < length(sections)) {
      description_page(description_page() + 1)
    }
  })
  
  observeEvent(input$prev_desc, {
    if (description_page() > 1) {
      description_page(description_page() - 1)
    }
  })
  
  ## TAB 1 -RECOMMENDARIOT ##3
  
  # filtered reactive function
  filtered_kdrama <- reactive({
    data <- kdrama_final
    
    if (input$genre != "All") {
      matching_titles <- kdrama_genres_long %>%
        filter(genre_group == input$genre) %>%
        distinct(title_clean)
      # use existing final-kdrama
      data <- data %>%
        semi_join(matching_titles, by = "title_clean")
    }
    data %>%
      filter(
        year >= input$year[1],
        year <= input$year[2],
        episodes <= input$episodes
      )
  })
  
  # recommended reactive function table
  recommended_kdrama <- reactive({
    data <- filtered_kdrama()
    
    # sort by average score
    if (input$sort_by == "avg_overall_score") {
      if (input$sort_order == "desc") {
        data <- data %>%
          arrange(is.na(avg_overall_score), desc(avg_overall_score), desc(year))
      } else {
        data <- data %>%
          arrange(is.na(avg_overall_score), avg_overall_score, desc(year))
      }
    # sort by year
    } else if (input$sort_by == "year") {
      if (input$sort_order == "desc") {
        data <- data %>%
          arrange(desc(year), is.na(avg_overall_score), desc(avg_overall_score))
      } else {
        data <- data %>%
          arrange(year, is.na(avg_overall_score), desc(avg_overall_score))
      }
    # sort by episodes
    } else if (input$sort_by == "episodes") {
      if (input$sort_order == "desc") {
        data <- data %>%
          arrange(desc(episodes), is.na(avg_overall_score), desc(avg_overall_score))
      } else {
        data <- data %>%
          arrange(episodes, is.na(avg_overall_score), desc(avg_overall_score))
      }
    # sort by runtime
    } else if (input$sort_by == "runtime_mean") {
      if (input$sort_order == "desc") {
        data <- data %>%
          arrange(desc(runtime_mean), is.na(avg_overall_score), desc(avg_overall_score))
      } else {
        data <- data %>%
          arrange(runtime_mean, is.na(avg_overall_score), desc(avg_overall_score))
      }
    }
    # showed data that has not yet been in the list
    data %>%
      filter(
        !(title_clean %in% c(user_data$wishlist, user_data$watched))
      )
  })
  
  ## TAB 2 - Statistic
  stats_data <- reactive({
    kdrama_final %>%
      filter(
        year >= input$stats_year[1],
        year <= input$stats_year[2]
      )
  })
  
  stats_genres <- reactive({
    kdrama_genres_long %>%
      semi_join(stats_data() %>% select(title_clean), by = "title_clean")
  })
  
  ## SYNC DATA -- observe event from buttonclick
  # req username first before save the data, otherwise it wont work
  
  ### WATCH LIST
  observeEvent(input$add_watchlist, {
    if (is.null(input$username) || trimws(input$username) == "") {
      showNotification("Please enter a username first before adding to watchlist.", type = "error")
      return()
    }
    
    # update live wishlist for the current session
    user_data$wishlist <- unique(c(user_data$wishlist, input$add_watchlist))
    
    # get current full user table
    current_status <- user_status()
    
    # check if this exact row already exists
    already_exists <- current_status %>%
      filter(
        username == input$username,
        title_clean == input$add_watchlist,
        status == "watchlist"
      ) %>%
      nrow() > 0
    
    # if not exist, append new row
    if (!already_exists) {
      updated_status <- bind_rows(
        current_status,
        tibble(
          username = input$username,
          title_clean = input$add_watchlist,
          status = "watchlist"
        )
      )
    
      user_status(updated_status)
      # write to the database
      write_csv(updated_status, "user_drama_status.csv")
  }
    
    showNotification("Added to watchlist", type = "message")
    showNotification("Removed from recommendations", type = "warning")
  })
  
  ## WATCHED LIST
  observeEvent(input$add_watched, {
    if (is.null(input$username) || trimws(input$username) == "") {
      showNotification("Please enter a username first before adding to watched list.", type = "error")
      return()
    }
    
    # update live watched list for the current session
    user_data$watched <- unique(c(user_data$watched, input$add_watched))
    
    # if marked as watched, remove it from wishlist too
    user_data$wishlist <- setdiff(user_data$wishlist, input$add_watched)
    
    # get current full user table
    current_status <- user_status()
    
    # remove the same drama from watchlist for this user
    current_status <- current_status %>%
      filter(!(username == input$username &
                 title_clean == input$add_watched &
                 status == "watchlist"))
    
    # check if watched row already exists
    already_exists <- current_status %>%
      filter(
        username == input$username,
        title_clean == input$add_watched,
        status == "watched"
      ) %>%
      nrow() > 0
    
    # if not exist, append new watched row
    if (!already_exists) {
      current_status <- bind_rows(
        current_status,
        tibble(
          username = input$username,
          title_clean = input$add_watched,
          status = "watched"
        )
      )
   
    user_status(current_status)
    write_csv(current_status, "user_drama_status.csv")
    }
    
    showNotification("Added to watched list", type = "message")
    showNotification("Removed from recommendations", type = "warning")
  })
  
  # connect to both variable user using the live updated user_data
  watchlist_data <- reactive({
    # cater the profile tab when the username back to 0
    if (length(user_data$wishlist) == 0) {
      return(kdrama_final %>% slice(0))
    }
    
    kdrama_final %>%
      filter(title_clean %in% user_data$wishlist)
  })
  
  watched_data <- reactive({
    # cater the profile tab when the username back to 0
    if (length(user_data$watched) == 0) {
      return(kdrama_final %>% slice(0))
    }
    
    kdrama_final %>%
      filter(title_clean %in% user_data$watched)
  })
  
  ## OUTPUT ##
  # Tab 1 - new added: recommendation - user bttn that link to profile
  output$recommend_table <- renderDT({ # use DT instead of Table
    # after being filtered, show these 4 columns so far (add more
    recommended_kdrama() %>%
    mutate( # make two button and have it as a part of data
      title_link = paste0(
        '<a href="#" class="drama_title" data-id="', title_clean, '">', title, '</a>'
      ),
      watchlist_btn = paste0(
        '<button class="btn btn-warning btn-sm watchlist" data-id="', title_clean, '">⭐</button>'
      ),
      watched_btn = paste0(
        '<button class="btn btn-success btn-sm watched" data-id="', title_clean, '">✔</button>'
      )
    )%>%
    mutate( # nsmall = # of dp, since it is dbl, we want to remove the dp
      Title = title_link,
      Year = ifelse(is.na(year), NA, 
                    format(round(year, 0), nsmall = 0)),
      Episodes = ifelse(is.na(episodes), NA, 
                        format(round(episodes, 0), nsmall = 0)),
      Runtime = ifelse(is.na(runtime_mean), NA, 
                            format(round(runtime_mean, 1), nsmall = 0)),
      Score = ifelse(is.na(avg_overall_score), 
                                 NA, format(round(avg_overall_score, 2), nsmall = 2)),
      Watchlist = watchlist_btn,
      Watched = watched_btn
    ) %>%
    select(Title, Year, Episodes, Runtime, Score, Watchlist, Watched) %>%
    datatable(
      escape = FALSE,  # IMPORTANT for buttons
      selection = "none",
      options = list(pageLength = 8)
    )
  })
  
  # Tab 2 - 4 Interactive Plots
  output$multi_panel_plot <- renderPlotly({
    
    # 1. Dramas per year
    p1 <- stats_data() %>%
      count(year) %>%
      ggplot(aes(x = year, y = n)) +
      geom_line(color = "#2C7FB8", linewidth = 1) +
      geom_point(color = "#08519C", size = 2) +
      labs(
        x = "Year",
        y = "Count"
      ) +
      theme_minimal()
    
    # 2. Top genres
    genre_df <- stats_genres() %>%
      count(genre_group, sort = TRUE) %>%
      slice_head(n = input$top_n_genres)
    
    p2 <- genre_df %>% # reorder based on n
      ggplot(aes(x = reorder(genre_group, n), y = n, fill = genre_group)) +
      geom_col(show.legend = FALSE) +
      coord_flip() +
      labs(
        x = "Genre",
        y = "Count"
      ) +
      scale_fill_brewer(palette = "Set3") +
      theme_minimal()
    
    # 3. Episode distribution
    p3 <- stats_data() %>%
      {
        if (input$remove_outliers) { # remove extreme value, hard cutoff
          filter(., episodes <= 100) # since the original is really high skewd
        } else {
        .
        }
      } %>%
      filter(!is.na(episodes)) %>%
      ggplot(aes(x = episodes)) +
      geom_histogram(binwidth = 5, fill = "#31A354", color = "black") +
      labs(
        x = "Episodes",
        y = "Count"
      ) +
      theme_minimal()
    
    # 4. Runtime distribution
    p4 <- stats_data() %>%
      filter(!is.na(runtime_mean)) %>%
      ggplot(aes(x = runtime_mean)) +
      geom_histogram(binwidth = 5, fill = "#756BB1", color = "black") +
      labs(
        x = "Average Runtime (minutes)",
        y = "Count"
      ) +
      theme_minimal()
    
    # convert each ggplot -> interactive plotly
    g1 <- ggplotly(p1)
    g2 <- ggplotly(p2)
    g3 <- ggplotly(p3)
    g4 <- ggplotly(p4)
    
    # combine into one interactive multipanel figure
    subplot(
      g1, g2, g3, g4,
      nrows = 1, # all in one row 
      margin = 0.03,
      titleX = TRUE,
      titleY = TRUE
    ) %>%
    layout( # put the title to each sub figures
      annotations = list(
        list(x = 0.02, y = 1.08, text = "Dramas Released per Year", showarrow = FALSE, xref = "paper", yref = "paper"),
        list(x = 0.36, y = 1.08, text = "Top Genres", showarrow = FALSE, xref = "paper", yref = "paper"),
        list(x = 0.62, y = 1.08, text = "Episode Distribution", showarrow = FALSE, xref = "paper", yref = "paper"),
        list(x = 0.92, y = 1.08, text = "Runtime Distribution", showarrow = FALSE, xref = "paper", yref = "paper")
      )
    )
  })
  
  # Tab 3
  # render both tables for watcxhlist and watched drama
  output$watchlist_table <- renderDT({
  watchlist_data() %>%
    mutate(
      Title = title,
      Year = ifelse(is.na(year), NA, format(round(year, 0), nsmall = 0)),
      Episodes = ifelse(is.na(episodes), NA, format(round(episodes, 0), nsmall = 0)),
      Runtime = ifelse(is.na(runtime_mean), NA, format(round(runtime_mean, 1), nsmall = 0)),
      Score = ifelse(is.na(avg_overall_score), NA, format(round(avg_overall_score, 2), nsmall = 2))
    ) %>%
    select(Title, Year, Episodes, Runtime, Score) %>%
    datatable(rownames = FALSE)
})

  output$watched_table <- renderDT({
    watched_data() %>%
      mutate(
        Title = title,
        Year = ifelse(is.na(year), NA, format(round(year, 0), nsmall = 0)),
        Episodes = ifelse(is.na(episodes), NA, format(round(episodes, 0), nsmall = 0)),
        Runtime = ifelse(is.na(runtime_mean), NA, format(round(runtime_mean, 1), nsmall = 0)),
        Score = ifelse(is.na(avg_overall_score), NA, format(round(avg_overall_score, 2), nsmall = 2))
      ) %>%
      select(Title, Year, Episodes, Runtime, Score) %>%
      datatable(rownames = FALSE)
  })
  
  #clicking ⭐ updates user_data and user_status()
  #clicking ✔ updates user_data and user_status()
  
  ## DRAMA DETAIL
  output$recommendation_main_ui <- renderUI({
    if (is.null(selected_drama())) {
      tagList( # the default one
        DTOutput("recommend_table")
      )
    } else if (detail_page() == "info") {
      tagList( # if we are in the bacis info page
        actionButton("back_to_table", "← Back to recommendations"),
        br(), br(),
        uiOutput("drama_info_ui")
      )
    } else { # when we are in the deeper description
      tagList( 
        actionButton("back_to_table", "← Back to recommendations"),
        actionButton("back_to_info", "← Back to info"),
        br(), br(),
        uiOutput("drama_description_ui")
      )
    }
  })
  
  ## DRAMA INFO DETAIL
  
  output$drama_info_ui <- renderUI({
    req(selected_drama())
    # process cleaning the data in the dataset
    drama <- kdrama_final %>%
      filter(title_clean == selected_drama()) %>%
      slice(1)
    
    show_field <- function(label, value) {
      if (length(value) == 0 || is.na(value) || value == "" || identical(value, "NA")) return(NULL)
      tags$p(tags$strong(paste0(label, ": ")), as.character(value))
    }
    
    genres_text <- if (!is.null(drama$genres[[1]]) && length(drama$genres[[1]]) > 0) {
      paste(drama$genres[[1]], collapse = ", ")
    } else NULL
    
    platforms_text <- if (!is.null(drama$streaming_platforms[[1]]) && length(drama$streaming_platforms[[1]]) > 0) {
      paste(drama$streaming_platforms[[1]], collapse = ", ")
    } else NULL
    
    fluidRow(
      column(
        width = 12,
        wellPanel(
          h2(drama$title),
        if (!is.na(drama$poster_url) && drama$poster_url != "") {
          tags$img(src = drama$poster_url, style = "max-height:200px; margin-bottom:20px;")
        }) # set the height so that the page is not scrollable
      ),
      
      column( # shows all the details
        width = 7,
        show_field("Original Title", drama$original_title),
        show_field("Year", round(drama$year, 0)),
        show_field("Episodes", round(drama$episodes, 0)),
        show_field("Runtime per Episode", drama$runtime_per_episode),
        show_field("Average Runtime", round(drama$runtime_mean, 1)),
        show_field("Network", drama$network),
        show_field("Streaming Platforms", platforms_text),
        show_field("Genres", genres_text),
        show_field("Format", drama$format),
        show_field("Number of Reviews", drama$n_reviews),
        
        if (!is.na(drama$wikipedia_url) && drama$wikipedia_url != "") {
          tags$p( # the safe way to open wout stuck the browser
            tags$strong("Wikipedia: "),
            tags$a(
              href = drama$wikipedia_url,
              target = "_blank",
              rel = "noopener noreferrer",
              "Open in new tab"
            )
          )
        },
        # go to the darama description
        actionButton("go_description", "View Full Description")
      ),
      
      column(
        width = 5,
        h4("Score Summary"),
        plotOutput("drama_score_plot", height = "300px")
      )
    )
  })
  
  ## DESCRIPTION PAGE
  # change the description to htm format since it alsready in that shpe
  clean_description_html <- function(x) {
    if (is.na(x) || x == "") return("<p>No description available.</p>")
    
    x %>%
      # headings
      str_replace_all("^#\\s+(.*)$", "<h3>\\1</h3>") %>%
      str_replace_all("^##\\s+(.*)$", "<h4>\\1</h4>") %>%
      
      # bold text
      str_replace_all("\\*\\*(.*?)\\*\\*", "<strong>\\1</strong>") %>%
      
      # bullet points
      str_replace_all("^\\*\\s+", "• ") %>%
      
      # line breaks
      str_replace_all("\n", "<br/>")
  }
  
  output$drama_description_ui <- renderUI({
    req(selected_drama())
    
    drama <- kdrama_final %>%
      filter(title_clean == selected_drama()) %>%
      slice(1)
    
    sections <- split_description_sections(drama$description)
    page <- min(description_page(), length(sections))
    sec <- sections[[page]]
    
    tagList(
      tags$p(
        tags$strong(paste("Section", page, "of", length(sections)))
      ),
      # each section has its onw main title
      h3(sec$title),
      div(
        style = "background-color:#f8f8f8; padding:15px; border-radius:8px;",
        HTML(clean_description_html(sec$body))
      ),
      br(),
      # button features if the desc has more than 1 page
      fluidRow(
        column(
          width = 6,
          if (page > 1) actionButton("prev_desc", "← Previous")
        ),
        column(
          width = 6,
          style = "text-align:right;",
          if (page < length(sections)) actionButton("next_desc", "Next →")
        )
      )
    )
  })
  
  ## SCORE PLOT DETAIL IF NOT NA
  output$drama_score_plot <- renderPlot({
    req(selected_drama())
    
    drama <- kdrama_final %>%
      filter(title_clean == selected_drama()) %>%
      slice(1)
    
    # make a df for the 5 scores
    score_df <- tibble(
      metric = c("Story", "Acting", "Music", "Rewatch", "Overall"),
      score = c(
        round(drama$avg_story_score,2),
        round(drama$avg_acting_score,2),
        round(drama$avg_music_score,2),
        round(drama$avg_rewatch_value,2),
        round(drama$avg_overall_score,2)
      )
    ) %>%
      filter(!is.na(score))
    # make a score visualisation for 5 score
    ggplot(score_df, aes(x = reorder(metric, score), y = score, fill = metric)) +
      geom_col(show.legend = FALSE) +
      coord_flip() +
      labs(
        x = NULL,
        y = "Score"
      ) +
      ylim(0, 10) +
      theme_minimal()
  })
  
  ## PAGE DESCRIPTION 
  # helper function
  split_description_sections <- function(x) {
    if (is.na(x) || x == "") {
      return(list(list(title = "Description", body = "No description available.")))
    }
    
    parts <- strsplit(x, "##\\s+")[[1]]
    parts <- parts[nzchar(trimws(parts))]
    
    sections <- lapply(parts, function(part) {
      lines <- strsplit(part, "\n")[[1]]
      lines <- lines[nzchar(trimws(lines))]
      
      if (length(lines) == 0) {
        return(list(title = "Description", body = ""))
      }
      
      title <- trimws(lines[1])
      body <- paste(lines[-1], collapse = "\n")
      
      list(title = title, body = body)
    })
    
    sections
  }
}

shinyApp(ui = ui, server = server)
