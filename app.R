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
    "Map output will appear here."
  })
  
  
}

shinyApp(ui = ui, server = server)