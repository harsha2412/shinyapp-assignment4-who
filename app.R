library(shiny)                                                                                                                                                                                                                                                                          
library(tidyverse)                                                                                                                                                                                                                                                                      
library(readxl)                                                                                                                                                                                                                                                                         
library(DT)     
library(plotly) 

# input data load from the input data file
source("input_data.R")   

# ---- UI ----                              
ui <- navbarPage(                       
  "Diabetes and Hypertension Analysis from the WHO NCD dataset",
  # Map View 
  tabPanel("Map View",                                                                                                                                                                                                                                                                       
           fluidRow(   
             column(12,
                    h2("Overview"),
                    p("This app explores global diabetes and",
                      "hypertension prevalence data from the",
                      "WHO Health Inequality Monitor."),
                    p("Data covers 192 countries with",
                      "demographic breakdowns by Sex, Place",
                      "of residence, Education, and Employment."),
                    hr(),
                    h4("Global Prevalence"),
                    tableOutput("global_prevalence_table"),
                    hr()
             )
           ),
           sidebarLayout(
             sidebarPanel(
               selectInput("map_indicator", "Select Indicator:",
                           choices = map_indicators),
               helpText("Choropleth map of prevalence",
                        "by country")
             ),
             mainPanel(
               plotlyOutput("map_plot")
             )
           )
  ),
  
  # Tab 2: Global Comparison
    tabPanel("Global Analysis- Differences in Sex",
             fluidPage(   

                      titlePanel("Paired T-test on Global data"),
                      p("This tab runs a global comparative analysis for the", 
                        "disease indicator selected (Diabetes or Hypertension",
                        "prevalence) by sex (Male or Female)."),
                      p("The data was sourced from NCD-RisC and covers 192",
                        "countries. The hypertension prevalence was collected",
                        "for the year 2019, and the diabetes prevalence was",
                        "collected for the year 2022."),
                      p("This is an exploratory analysis with the aim of",
                      "assessing demographic differences in disease prevalence",
                      "on a global scale. In this analysis, each country will",
                      "serve as it's own 'pair' and all countries are weighted",
                      "equally and considered independent from one another.",
                      "The sample sizes for each country were not available,",
                      "but a future analysis with countries weighted by",
                      "population size will be considered for other disease indicators."
                        ),
                      hr(),
   
               radioButtons("dis_indicator", 
                           "Select Disease Indicator:",
                           choices = map_indicators,
                           inline=TRUE),
               
               hr(),
               
               h3("Prevalence Estimates by Sex"),
               
               p("Compare male and female prevalence estimates across countries ranked from highest to lowest average prevalence, with 95% confidence intervals."),
               
               
               plotlyOutput("prevalence_ci_plot"),
               
               hr(),
               fluidRow(
                 column(6,
                        actionButton("prev_countries", "Previous 20")
                 ),
                 column(6,
                        actionButton("next_countries", "Next 20"),
                        style = "text-align: right;"
                 )
               ),
               div(style="text-align:center;",textOutput("country_range")),
               
               hr(),
               
               numericInput("sig_level",
                            "Significance Level α (0.001 to 0.20)",
                            value=0.05,
                            min=0.001,
                            max=0.20,
                            step=0.01,
                            updateOn = "blur"),
               helpText("Paired t-test for significance comparing Male vs Female across all countries"),
               
               hr(),
               
               h3("Distribution of Within-Country Differences (Male-Female)"),
               plotlyOutput("difference_histogram"),
               
               hr(),
               
               fluidRow(
                 column(6,
                        h3("Paired T-Test Results"),
                        htmlOutput("tt_results"),
                        ),
                 column(6,
                        h3("Test Interpretation"),
                        textOutput("test_interpretation")
                        )
               ),
              
               
               hr()
               

             )
    )
           
 
  # Tab 3: Within-Country Z-Test
 
  # Tab 4: some other visualization since longitudinal data is not available for hypertension/diabetes

)



# ---- Server ----
server <- function(input, output, session) {
  indicators <- unique(disease_data$indicator_name)
  countries <- sort(unique(disease_data$setting))
  # Global prevalence summary table (Tab 1)
  output$global_prevalence_table <- renderTable({
    disease_data %>%
      filter(indicator_name %in% map_indicators) %>%
      select(indicator_name, setting_average) %>%
      distinct() %>%
      group_by(indicator_name) %>%
      summarise(
        `Mean Prevalence (%)` = round(mean( # simple mean right now, can replace wiht pop weighted
          setting_average, na.rm = TRUE), 2),
        `Countries` = n()
      ) %>%
      rename(Indicator = indicator_name)
  })
  
  # Tab 2 dropdowns or other elements 
  
  # Tab 3 dropdowns or other elements 
 
  

  
  # ---- Tab 1: Map ----
  output$map_plot <- renderPlotly({

  })
  
  output$map_description <- renderText({
    "Map Output"
  })
  
  # ---- Tab 2: Global paired t-test ----
 
  #creating reactive function to keep track of the page
  
  current_page <- reactiveVal(1)
  
  observeEvent(input$next_countries, {
    current_page(min(
      current_page() + 1,
      ceiling(nrow(country_ranking()) / 20)
    ))
  })
  
  observeEvent(input$prev_countries, {
    current_page(max(current_page() - 1, 1))
  })
  
  #creating a ranking variable for the country
  
  country_ranking <- reactive({
    
    global_indicator_data %>%
      filter(
        indicator_name == input$dis_indicator
      ) %>%
      group_by(setting) %>%
      filter(
        n_distinct(subgroup) == 2,
        all(!is.na(estimate))
      ) %>%
      summarise(
        avg_prevalence = mean(estimate),
        .groups = "drop"
      ) %>%
      arrange(desc(avg_prevalence)) %>%
      mutate(rank = row_number())
    
  })
  
  #resetting page when indicator is changed
  observeEvent(
    list(input$dis_indicator),
    {
      current_page(1)
    }
  )
  
  #constructing pravlanece plot
  output$prevalence_ci_plot <- renderPlotly({
    
    ranking <- country_ranking()
    
    req(nrow(ranking) > 0)
    
    # Determine which countries to display
    start <- (current_page() - 1) * 20 + 1
    end <- min(current_page() * 20, nrow(ranking))
    
    selected_countries <- ranking %>%
      slice(start:end)
    
    # Filter original data
    plot_data <- global_indicator_data %>%
      filter(
        indicator_name == input$dis_indicator,
        setting %in% selected_countries$setting
      ) %>%
      drop_na(estimate, ci_lb, ci_ub) %>%
      mutate(
        setting = factor(
          setting,
          levels = rev(selected_countries$setting)
        )
      )
     
    plot_ly(
      data = plot_data,
      x = ~estimate,
      y = ~setting,
      color = ~subgroup,
      type = "scatter",
      mode = "markers",
      error_x = list(
        type = "data",
        symmetric = FALSE,
        array = plot_data$ci_ub - plot_data$estimate,
        arrayminus = plot_data$estimate - plot_data$ci_lb,
        visible = TRUE
      )
    ) %>%
      layout(
        title = "Prevalence by Sex Across Countries",
        xaxis = list(title = "Prevalence (%)",
                     range = c(0, 75),
                     fixedrange = TRUE),
        yaxis = list(title = list(text="Country",standoff=25),
                     categoryorder = "array",
                     categoryarray = rev(selected_countries$setting))
      )
    
  })
  
  output$country_range <- renderText({
    
    ranking <- country_ranking()
    
    req(nrow(ranking) > 0)
    
    start <- (current_page() - 1) * 20 + 1
    end <- min(current_page() * 20, nrow(ranking))
    
    paste(
      "Showing countries",
      start, "-", end,
      "of", nrow(ranking)
    )
    
  })
  
  #t-test for paired data
  paired_data <- reactive({
    
    global_indicator_data %>%
      filter(
        indicator_name == input$dis_indicator
      ) %>%
      select(indicator_name, setting, subgroup, estimate) %>%
      pivot_wider(            #one row per country having both male and female estimates
        names_from = subgroup,
        values_from = estimate
      ) %>%
      drop_na(Male, Female) %>%
      mutate(difference = Male - Female)    #adding variable for difference in estimate
    
  })
  
  #plotting histogram of distribution of differences using Plotly for consistency
   output$difference_histogram <- renderPlotly({
    
    plot_data <- paired_data()
    
    plot_ly(
      data = plot_data,
      x = ~difference,
      type = "histogram",
      nbinsx = 20
    ) %>%
      layout(
        title = "Distribution of Male-Female Prevalence Differences",
        xaxis = list(title = "Difference in Prevalence (%)"),
        yaxis = list(title = "Number of Countries"),
        shapes = list(
          list(
            type = "line",
            x0 = 0,
            x1 = 0,
            y0 = 0,
            y1 = 1,
            yref = "paper",
            line = list(
              dash = "dash",
              color = "red"
            )
          )
        )
      )
    
  })
   
  #t-test
   t_test <- reactive({
     
     t_data <- paired_data()
     
     req(nrow(t_data) >= 2)
     
     t.test(
       t_data$Male,
       t_data$Female,
       paired = TRUE,
       alternative = "two.sided",
       conf.level = 1-input$sig_level
     )
     
   })
   
   output$tt_results <- renderUI({
     
     test <- t_test()
     
     results <- data.frame(
       Statistic = c(
         "Number of Countries",
         "Mean Difference (Male - Female)",
         "CI Lower",
         "CI Upper",
         "T-statistic",
         "Degrees of Freedom",
         "P-value"
       ),
       
       Value = c(
         test$parameter + 1,
         round(test$estimate, 2),
         round(test$conf.int[1], 2),
         round(test$conf.int[2], 2),
         round(test$statistic, 2),
         test$parameter,
         format.pval(test$p.value, digits = 2)
       )
     )
     
     HTML(knitr::kable(results, format = "html", align = "c"))
     
   })
  
   output$test_interpretation<-renderText({
     test<-t_test()
     if(test$p.value<=input$sig_level){
       paste(
         "The test performed resulted in an average difference (Male-Female) of ",
         round(test$estimate,2),
         "with a p-value of ",
         format.pval(test$p.value, digits = 2),
         "and confidence interval ",
         round(test$conf.int[1], 2), "to",
         round(test$conf.int[2], 2), ".",
         "Based on the significance level of ",
         input$sig_level,
         ", we can conclude that there is sufficient evidence ",
         "of a statistically significant difference in prevelence between sexes."
       )
     } else {
       paste(
         "The test performed resulted in an average difference (Male-Female) of ",
         round(test$estimate,2),
         "with the p-value of ",
         format.pval(test$p.value, digits = 2),
         "and confidence interval ",
         round(test$conf.int[1], 2), "to",
         round(test$conf.int[2], 2), ".",
         "Based on the significance level of ",
         input$sig_level,
         ", we can conclude that we do not have sufficient evidence ",
         "of a statistically significant difference in prevelence between sexes"
       )
     }
   })
}

shinyApp(ui = ui, server = server)