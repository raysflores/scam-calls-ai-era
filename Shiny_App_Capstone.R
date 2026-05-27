# load libraries
library(shiny)
library(ggplot2)
library(maps)
library(dplyr)
library(plotly)


# Define UI
ui <- fluidPage(
  
  titlePanel("AI Scam Calls Dashboard"),
  
  tabsetPanel(
    
    # ---------------- MAP TAB ----------------
    tabPanel(
      "Fraud Map",
      
      sidebarLayout(
        sidebarPanel(
          selectInput(
            "category",
            "Select Theft Category:",
            choices = NULL
          )
        ),
        
        mainPanel(
          plotlyOutput("us_map_plot")
        )
      )
    ),
    
    # ---------------- TREND TAB ----------------
    tabPanel(
      "Trend Analysis",
      
      sidebarLayout(
        sidebarPanel(
          checkboxGroupInput(
            "metrics",
            "Select Metrics:",
            choices = c(
              "Total Reports",
              "Robo Call Proportion"
            ),
            selected = c("Total Reports", "Robo Call Proportion")
          )
        ),
        
        mainPanel(
          plotlyOutput("trend_plot")
        )
      )
    )
  )
)

# Define Server
server <- function(input, output, session) {

  data <- reactive({
    
    State_CSN <- read.csv("State_CSN.csv")
    State_CSN <- State_CSN[0:11] # no extra blank columns
    
    names(State_CSN) <- c("year", "fraud_ranking", "state", 
                          "category", "reports", "overall_reports",
                          "reports_per_100k", "total_dnc",
                          "live_caller", "robo_call", "not_reported")
    
    State_CSN <- State_CSN %>%
      filter(!grepl("Advance Payments for Credit Services", category))
    
    State_CSN$state <- tolower(State_CSN$state)
    
    # convert to numeric
    State_CSN$reports <- as.numeric(gsub(",", "", State_CSN$reports))
    State_CSN$robo_call <- as.numeric(gsub(",", "", State_CSN$robo_call))
    State_CSN$total_dnc <- as.numeric(gsub(",", "", State_CSN$total_dnc))
    
    # clean category names
    State_CSN <- State_CSN %>%
      mutate(
        category_clean = case_when(
          category %in% c(
            "Credit Bureaus and Information Furnishers",
            "Credit Bureaus, Information Furnishers and Report Users"
          ) ~ "Credit Bureau and Information Furnishers",
          TRUE ~ category
        )
      )
    
    State_CSN
  })
  
  observe({
    updateSelectInput(session, "category",
                      choices = sort(unique(data()$category_clean))
    )
  })
  
  filtered_data <- reactive({
    
    req(input$category)
    
    data() %>%
      filter(category_clean == input$category) %>%
      group_by(state) %>%
      summarise(reports = sum(reports, na.rm = TRUE), .groups = "drop")
  })
  
  map_data_reactive <- reactive({
    
    us_map <- map_data("state")
    
    us_map %>%
      left_join(filtered_data(), by = c("region" = "state"))
  })
  
  robocall_year <- reactive({
    
    df <- data()
    
    # collapse duplicates (one row per state-year)
    collapsed <- df %>%
      group_by(state, year) %>%
      summarise(
        total_robo = first(robo_call),
        total_calls = first(total_dnc),
        reports = sum(reports, na.rm = TRUE),
        .groups = "drop"
      )
  
    
    # aggregate to year level
    collapsed %>%
      group_by(year) %>%
      summarise(
        total_reports = sum(reports, na.rm = TRUE),
        total_robo = sum(total_robo, na.rm = TRUE),
        total_calls = sum(total_calls, na.rm = TRUE),
        prop_robo = total_robo / total_dnc,
        .groups = "drop"
      ) %>%
      mutate(prop_robo = total_robo / total_calls)
  })
  
  year_summary <- reactive({
    
    reports_df <- data() %>%
      group_by(year) %>%
      summarise(
        reports = sum(reports, na.rm = TRUE),
        .groups = "drop"
      )
    
    robo_df <- robocall_year()
    
    left_join(reports_df, robo_df, by = "year")
  })
  
  trend_data <- reactive({
    
    df <- data()
    
    df %>%
      group_by(year) %>%
      summarise(
        total_reports = sum(reports, na.rm = TRUE),
        total_robo = sum(robo_call, na.rm = TRUE),
        total_dnc = sum(total_dnc, na.rm = TRUE),
        prop_robo = total_robo / total_dnc,
        
        .groups = "drop"
      )
  })
  
  # Update sliderInput dynamically based on selected variable
  output$dynamic_slider <- renderUI({
    selected_var <- input$variable
    var_range <- range(map_data_reactive()[[selected_var]], na.rm = TRUE)
    
    # Determine the label for the slider based on the selected variable
    slider_label <- "Number of Reports:"
    
    sliderInput(
      "color_limits",
      slider_label,
      min = floor(var_range[1]),
      max = ceiling(var_range[2]),
      value = c(floor(var_range[1]), ceiling(var_range[2]))  # Full range
    )
  })
  
  # Render plot with hover text
  output$us_map_plot <- renderPlotly({
    
    gg <- ggplot(map_data_reactive(), aes(
      long, lat, group = group,
      fill = reports,
      text = paste(
        "State:", tools::toTitleCase(region),
        "<br>Category:", input$category,
        "<br>Reports:", scales::comma(ifelse(is.na(reports), 0, reports))
      )
    )) +
      geom_polygon(color = "white") +
      scale_fill_viridis_c(
        option = "viridis",
        direction = -1,  # darker = higher values
        na.value = "gray90",
        labels = scales::label_number(accuracy = 1)
      ) +
      theme_minimal() +
      labs(
        title = paste("Reports by State:", input$category),
        fill = "# Reports"
      ) +
      theme(
        axis.text = element_blank(),
        axis.title = element_blank(),
        axis.ticks = element_blank(),
        panel.grid = element_blank()
      )
    
    ggplotly(gg, tooltip = "text")
  })
  
  output$trend_plot <- renderPlotly({
    
    df <- trend_data()
    
    gg <- ggplot(df, aes(x = year))
    
    # -------------------------
    # TOTAL REPORTS
    # -------------------------
    if ("Total Reports" %in% input$metrics) {
      
      gg <- gg +
        geom_line(aes(y = total_reports, color = "Total Reports"), size = 1.2) +
        geom_point(aes(y = total_reports, color = "Total Reports"))
    }
    
    # -------------------------
    # ROBO PROPORTION
    # -------------------------
    if ("Robo Call Proportion" %in% input$metrics) {
      
      gg <- gg +
        geom_line(aes(y = prop_robo * max(total_reports), color = "Robo Call Proportion"), size = 1.2) +
        geom_point(aes(y = prop_robo * max(total_reports), color = "Robo Call Proportion")) 
    }
    
    # -------------------------
    # STYLE
    # -------------------------
    gg <- gg +
      scale_color_manual(values = c(
        "Total Reports" = "steelblue",
        "Robo Call Proportion" = "darkgreen"
      )) +
      labs(
        title = "Fraud Trends Over Time",
        x = "Year",
        y = "Scaled Value",
        color = "Metric"
      ) +
      theme_minimal()
    
    ggplotly(gg)
  })
}

# Run the app
shinyApp(ui = ui, server = server)

