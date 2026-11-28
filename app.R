library(shiny)                                                                                                                                                                                                                                                                          
library(DT)     
library(plotly) 
library(classInt) # for natural jenks  classification strtagy for the maps display 
# input data load from the input data file
source("input_data.R")   


# Component 1: UI
# To Do: Read Me and the app design doc
ui <- navbarPage(                       
  "Diabetes and Hypertension Analysis from the WHO NCD dataset",
  # Map View 
  # To Dos: 
  # 1. Add descriptions on prevalence
  # 2. Add description for each classification method and commentary on which one is better and why is this important 
  # 3 Fix the size of the map 
  # 4. Move the table to the right and a sorted country list. 
  tabPanel("Map View",                                                                                                                                                                                                                                                                       
           fluidRow(   
             column(12,
                    h2("Overview"),
                    p("This app explores global diabetes and",
                      "hypertension prevalence data usin the",
                      "WHO Non Communicable Dataset on health inequality. Source: https://www.who.int/data/sets/health-inequality-monitor-dataset#ncd "),
                    p("Data covers 192 countries with",
                      "demographic breakdowns by Sex, Place",
                      "of residence, Education, and Employment."),
                    hr(),
                    h4("Global Prevalence Summary for both diseases"),
                    tableOutput("global_prevalence_table"),
                    hr()
             )
           ),
           sidebarLayout(
             sidebarPanel(
               selectInput("map_indicator", "Select Disease:",
                           choices = map_indicators),
               selectInput("map_class_method", "Select Classification Strategy:",
                           choices = c("Equal Interval",
                                       "Quantile",
                                       "Natural Jenks")),
               helpText("Choropleth map of prevalence by country"), 
               width=3
             ),
             mainPanel(
               plotlyOutput("map_plot", height = "600px"),
               tags$p(tags$em("Drag to rotate, scroll to zoom"),
                      style = "text-align:center; color:grey;"),
               width = 9
             )
           )
  ),
  
  # Tab 2: Global Comparison

  
  # Tab 3: Within-Country Z-Test
 
  # Tab 4: some other visualization since longitudinal data is not available for hypertension/diabetes

)



# Component 2: Server
server <- function(input, output, session) {
  indicators <- unique(disease_data$indicator_name)
  countries <- sort(unique(disease_data$setting)) # not used curently
  # Global prevalence summary table (Tab 1)
  output$global_prevalence_table <- renderTable({
    disease_data %>%
      filter(indicator_name %in% map_indicators) %>%
      select(indicator_name, setting,  setting_average) %>% # setting average is the country level val;ue without the dimensional split
      distinct() %>%
      group_by(indicator_name) %>%
      summarise(
        `Mean Prevalence (%)` = round(mean(setting_average, na.rm = TRUE), 2),
        `Countries` = n()
      ) %>%
      rename("Disease Indicator" = indicator_name) # changing the display name to Disease Indicator
  })
  
  # Tab 2 dropdowns or other elements 
  
  # Tab 3 dropdowns or other elements 
 
  

  
  # ---- Tab 1: Map ----
  map_reactive <- reactive({
    req(input$map_indicator)
    map_data <- disease_data %>%
      filter(indicator_name == input$map_indicator) %>%
      group_by(indicator_name, setting, iso3) %>%
      summarise(
        setting_average = first(setting_average),
        male_est = estimate[subgroup == "Male"],
        male_ci_lb = ci_lb[subgroup == "Male"],
        male_ci_ub = ci_ub[subgroup == "Male"],
        female_est = estimate[subgroup == "Female"],
        female_ci_lb = ci_lb[subgroup == "Female"],
        female_ci_ub = ci_ub[subgroup == "Female"],
        .groups = "drop"
      )
    
    # Compute breaks based on selected method
    values <- map_data$setting_average
    method <- input$map_class_method
    
    if (method == "Equal Interval") {
      breaks <- as.numeric(seq(min(values, na.rm = TRUE),
                  max(values, na.rm = TRUE),
                  length.out = 6))
    } else if (method == "Quantile") {
      breaks <- as.numeric(quantile(values,
                       probs = seq(0, 1, 0.2),
                       na.rm = TRUE))
    } else {
      breaks <- as.numeric(classInt::classIntervals(
        na.omit(values), n = 5, style = "jenks")$brks)
    }
    labels <- paste0(
      round(breaks[-length(breaks)]), "-",
      round(breaks[-1]), "%"
    )
    
    map_data$class <- cut(values, breaks = breaks,
                          include.lowest = TRUE,
                          labels = labels,
                          dig.lab = 4)
    map_data
  })
  
  output$map_plot <- renderPlotly({
    md <- map_reactive()
    
    # Create discrete color palette for 5 classes
    class_levels <- levels(md$class)
    colors <- c("#FFFFB2", "#FECC5C", "#FD8D3C",
                "#F03B20", "#BD0026")
    md$class_num <- as.numeric(md$class)
    
    md$hover_text <- paste0(
      "<b>", md$setting, "</b><br>",
      "Prevalence: ", round(md$setting_average, 1),
      "%<br>",
      "Male: ", round(md$male_est, 1), "% (",
      round(md$male_ci_lb, 1), "-",
      round(md$male_ci_ub, 1), ")<br>",
      "Female: ", round(md$female_est, 1), "% (",
      round(md$female_ci_lb, 1), "-",
      round(md$female_ci_ub, 1), ")"
    )
    
    # Build a discrete legend instead of the continuous one
    n <- length(class_levels)
    colorscale <- list()
    for (i in seq_len(n)) {
      low <- (i - 1) / n
      high <- i / n
      colorscale[[length(colorscale) + 1]] <-
        list(low, colors[i])
      colorscale[[length(colorscale) + 1]] <-
        list(high, colors[i])
    }

    plot_geo(md) %>%
      add_trace(
        locations = ~iso3,
        z = ~class_num,
        zauto = FALSE,
        zmin = 0.5,
        zmax = n + 0.5,
        colorscale = colorscale,
        text = ~hover_text,
        hoverinfo = "text",
        marker = list(line = list(
          color = "grey", width = 0.5)),
        colorbar = list(
          title = "Prevalence (%)",
          tickvals = seq_len(n),
          ticktext = class_levels,
          len = 0.6
        )
      ) %>%
      layout(
        title = list(text = input$map_indicator,
                     font = list(size = 16)),
        margin = list(l = 0, r = 0, t = 40, b = 0),
        height = 1000,
        geo = list(
          showframe = FALSE,
          showcoastlines = TRUE,
          showocean = TRUE,
          oceancolor = "lightblue",
          bgcolor = "white",
          projection = list(type = "equirectangular"), #options: equirectangular, orthographic, natural earth, robinson 
          lataxis = list(range = c(-60, 85)),
          lonaxis = list(range = c(-180, 180))
        )      
        )
  })
  
}

shinyApp(ui = ui, server = server)