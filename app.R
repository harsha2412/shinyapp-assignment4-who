library(shiny)                                                                                                                                                                                                                                                                          
library(DT)     
library(plotly) 
library(shinythemes)
library(shinyjs) #for disabling buttons
library(classInt) # for natural jenks  classification strtagy for the maps display 
# input data load from the input data file
source("input_data.R")   


# Component 1: UI
# To Do: Read Me and the app design doc
ui <- navbarPage(theme= shinytheme("cosmo"), #feel free to change theme
  "Diabetes and Hypertension Analysis from the WHO NCD dataset",
  id="nav",
  header = fluidRow(
    column(12,
           h2("Overview"),
           p(HTML("This app explores global diabetes and hypertension prevalence data using the WHO Non Communicable Dataset on health inequality. Source: <a href='https://www.who.int/data/sets/health-inequality-monitor-dataset#ncd' target='_blank'>WHO NCD Health Inequality Monitor</a>")),
           p("Data covers 192 countries with demographic breakdowns by Sex, Place of residence, Education, and Employment."),
           p("The disease prevalence data is age-standardized and includes adults aged 30+ years.",
             "Hypertension data is from 2019 and diabetes data is from 2022."),
           p("We also study risk factors such as Obesity, Alcohol use and Tobacco use for these two diseases.",
             "The risk factor prevalence data is age-standardized but includes adults aged 15+ years.",
             "Obesity and tobacco data are from 2024, and alcohol data is from 2020."),
           p(HTML("<i><b> Note: The disease and risk factor data are from different years and are not for the exact same age ranges, which is a limitation of the cross-indicator analysis.</i></b>")),
           h4("Global Prevalence Summary"),
           tableOutput("global_prevalence_table"),
           hr(),
          HTML("<div style='margin-top: 15px;'></div>"),
           h2("Disease Specific Analysis"),
           conditionalPanel(
             condition= "input.nav !== 'Within-Country Test for significance'",
             radioButtons("disease_indicator",
                        "Select Disease:",
                        choices = map_indicator_choices,
                        inline = TRUE)),
           style = "padding: 10px 25px;"
    )
  ),
  # ----Tab 1: Map View----
  # To Dos: 
  # 1. Add descriptions on prevalence
  # 2. Add description for each classification method and commentary on which one is better and why is this important: done
  # 3 Fix the size of the map: done
  # 4. Move the table to the right and a sorted country list: done
  tabPanel("Map View",
           fluidRow(
             column(12,
                    h3("Inter Country Prevalence Comparison"),
                    p("This tab compares disease prevalence across 192 countries using a choropleth heat map with configurable classification strategies and a ranked table of the highest prevalence countries.")
             )
           ),
           hr(),
           tabsetPanel(
             tabPanel("Heat Map",
                      h4("About the Heat Map"),
                      p("The heat map below visualizes disease prevalence using a 5-class color scheme. Select a classification strategy from the sidebar to change how countries are grouped into color categories."),
                      sidebarLayout(
                        sidebarPanel(
                          selectInput("map_class_method",
                                      "Classification Strategy for the Choropleth Maps:",
                                      choices = c("Natural Jenks",
                                                  "Equal Interval",
                                                  "Quantile")),
                          hr(),
                          h5("About Classification (number of classes= 5)"),
                          p(strong("Equal Interval:"),
                            "This is a fixed width interval classification strategy where we divide the observed values into n equal classes such that the width of the interval in each class is equal. These intervals are created by dividing the range of the entire data by the number of classes. This method is useful when comparing maps across different indicators/diseases as the colors would mean the same thing. We can force the intervals to be exactly the same for this"),
                          p(strong("Quantile:"),
                            "This is a quantile based classification strategy where each interval has about the same number of units (countries here). These intervals are created by sorting the values for each country and segmenting by number of countries/ classes, we use the quantile function in the code directly. This strategy is useful when we are interested in the top x% or relative ranking across countries."),
                          p(strong("Natural Jenks:"),
                            "This is a clustering based segmentation approach which aims to reduce the variance within the intervals and increase the disparity across different intervals. This ensures that we dont have large jumps within the same interval or color group. We use the classInt library to do the clustering optimally. This is the best strategy when analysing stand alone geo data. "),
                          width = 3
                        ),
                        mainPanel(
                          h4("Prevalence Heat Map across Countries"),
                          plotlyOutput("map_plot", height = "600px"),
                          p(HTML("<i>Hover for details, scroll to zoom</i>"),
                            style = "text-align:center; color:grey;"),
                          width = 9
                        )
                      )
             ),
             tabPanel("Top Countries by Prevalence",
                      sidebarLayout(
                        sidebarPanel(
                          numericInput("top_n", "Top N Countries:",
                                       value = 10, min = 1,
                                       max = 192, step = 1),
                          width = 3
                        ),
                        mainPanel(
                          h4("Top Countries by Prevalence"),
                          div(DT::dataTableOutput("top_countries_table"),
                              style = "margin: 0 auto;"),
                          width = 9
                        )
                      )
             )
           )
  ),
  
  # ----Tab 2: Global Comparison----
    tabPanel("Global Analysis- Prevalence Difference by Sex",
             useShinyjs(),
             fluidRow(
               column(12,
                      h3("Paired T-test on Global data"),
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
               )
             ),
             tabsetPanel(
                   tabPanel("Plot of Prevalence- all countries",
                            h3("Prevalence Estimates by Sex"),
                            p("Comparing male and female prevalence estimates across countries ranked from highest to lowest average prevalence, with 95% confidence intervals."),
                            plotlyOutput("prevalence_ci_plot", height = "700px"),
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
                            hr()
                            #add download button
                   ),
                   
                   tabPanel("Distribution of prevalence by sex",
                            h3("Histogram of all Male and Female prevalence (%)"),
                            sliderInput("bins","Number of bins:",min=5,max=30,value=20),
                            plotlyOutput("difference_histogram"),
                            hr()
                   ),
                   
                   tabPanel("Paired t-test: Global",
                            h3("Paired t-test: Global"),
                            
                            p("The following t-test was conducted using all 192 countries, where each country contributes one paired observation (male and female prevalence). Each country was weighted equally and the significance level was set to 0.05"),
                            fluidRow(
                              column(6,
                                     p(" "),
                                     h4("Paired T-Test Results"),
                                     htmlOutput("tt_results")
                              ),
                              column(6,
                                     p(" "),
                                     h4("Test Interpretation"),
                                     textOutput("test_interpretation")
                              )
                            ),
                            
                            
                            hr()
                            ),
                   
                   tabPanel("Paired t-test: Random sample",
                            h3("Paired t-test for Random Sample"),
                            p("Conduct a paired t-test using a random sample of n countries (taken from the total 192 countries) and significance level α"),
                            
                            fluidRow(
                              column(4,
                                     numericInput("sample_size",
                                                  "Select Sample Size (n):",
                                                  value = 30,
                                                  min = 2,
                                                  max = 192,
                                                  step = 1
                                     ),
                                     
                                     numericInput("sig_level",
                                                  "Significance Level (α) (0.001 to 0.20)",
                                                  value=0.05,
                                                  min=0.001,
                                                  max=0.20,
                                                  step=0.01
                                     ),
                                     
                                     actionButton(
                                       "run_sample",
                                       "Draw Random Sample and Run T-Test",
                                       icon = icon("shuffle")
                                     )
                              ),
                              column(8,
                                     h4("Paired T-Test Results"),
                                     
                                     htmlOutput("tt_sample_results"),
                                     
                                     hr(),
                                     
                                     h4("Test Interpretation"),
                                     
                                     textOutput("tt_sample_interpretation"),
                                     
                                     hr(),
                                     
                                     disabled(downloadButton("download_sample_data","Download CSV of sample data")),
                                     
                                     hr()
                              )
                            )
                        )
                   )
        ),

 
  # ----Tab 3: Within-Country Z-Test----
  
  tabPanel("Within-Country Test for significance",
        
   fluidRow(
     column(12,
     h3("Within country Z-testing"),
     p("These analyses examine differences in the prevalence of diabetes and hypertension across demographic subgroups within a selected country. Users can compare reported prevalence estimates between groups defined by sex, education, employment status, and place of residence. Where data are available for two subgroups, a two-sample z-test is used to assess whether the observed difference in prevalence is statistically significant. Confidence intervals are displayed to illustrate the precision and uncertainty surrounding each estimate"),
      p(strong("Demographic Categories:")),
     tags$ul(
       tags$li("Sex: Compares prevalence between individuals who self-report as male and female."),
       tags$li("Education: Compares prevalence across levels of educational attainment, generally ranging from less than primary education to secondary or higher education."),
       tags$li("Employment: Compares prevalence between employed and unemployed individuals."),
       tags$li("Place of Residence: Compares prevalence between individuals living in urban and rural areas."),
     ),
     p(strong("Understanding the Prevalence Estimates")),
     p("The estimates represent the reported prevalence of diabetes or hypertension within each demographic subgroup. Depending on the indicator and available data, estimates may be age-standardized or crude (non-age-standardized)."),
     tags$ul(
       tags$li("Age-standardized prevalence: Adjusted to a standard age distribution to account for differences in population age structures, allowing more meaningful comparisons across populations."),
       tags$li("Non-age-standardized (crude) prevalence: Represents the observed prevalence in the surveyed population without adjustment for age distribution.")
     ),
     p("The availability of age-standardized estimates varies by indicator, country, and demographic category. Therefore, the type of estimate provided depends on the underlying WHO dataset and should be considered when interpreting comparisons.")
     )
   ),
     sidebarLayout(
       sidebarPanel(
         
         selectInput(
             "z_setting",
             label= tagList(
               "Select Country:",
               helpText("Start typing to search from list",
                        style = "font-weight: normal; margin-top: 2px; margin-bottom: 4px;")
             ),
             choices = c("",sort(unique(z_test_data$setting))),
             selected = "",
             selectize = TRUE
           ),
           
           selectInput(
             "z_indicator",
             "Select Health Indicator:",
             choices = c("","Hypertension","Diabetes"),
             selected=""
           ),
           
           uiOutput("dimension_ui"),
           
           uiOutput("estimate_ui"),
           
           br(),
           
           actionButton(
             "run_analysis",
             "Run Analysis",
             icon = icon("play"),
             class = "btn-primary"
           ),
         
          helpText("Select your country, indicator, and comparison
          demographic before running the analysis.")
       ),
         
  
       
       mainPanel(
         tabsetPanel(
           tabPanel("Bar Chart",
           plotlyOutput("z_plot"
                      )
           ),
           tabPanel("Z-test score for significance",
                    h4("Independent Z-Test"),
                    conditionalPanel(
                      condition = "output.show_panel == true",
                      uiOutput("education_comparison_ui")
                      ),
                    
                    fluidRow(
                      column(6,
                             uiOutput("z_test_table")
                             ),
                      column(6,
                             h4("Test interpretation"),
                             textOutput("z_test_interpretation")
                             )
                    ),
                    hr(),
                    h4("About this statistical test"),
                    p("An independent two-group z-test is used to compare prevalence estimates between the selected groups. The test uses the standard errors provided in the WHO dataset to calculate the standard error of the difference."),
                    p("The analysis assumes that:"),
                    tags$ul(
                      tags$li("The two groups are independent"),
                      tags$li("The sample sizes are sufficiently large for a normal approximation."),
                      tags$li("The reported standard errors appropriately represent the uncertainty in each prevalence estimate."),
                      ),
                    p("The test uses a two-sided significance level of 0.05 by default. Results should be interpreted as approximate comparisons because the underlying survey sampling design and potential covariance between estimates may not be fully accounted for.")
                    
           )      
         )
       )
     )

      
  ),

  # Tab 4: Risk Factor Correlation Analysis
  tabPanel("Risk Factor Analysis",
           sidebarLayout(
             sidebarPanel(width = 3,
                          h3("Risk Factor Correlation"),
                          p("This tab explores the relationship between known NCD risk factors such as obesity, alcohol use and tobacco use and the  disease prevalence for diabetes and hypertension across countries. Select a risk factor below to view the correlation results."),
                          p("Each point on the scatter plot represents one country. The x-axis shows the risk factor prevalence and the y-axis shows the disease prevalence, both using age-standardized country-level estimates."),
                          p(HTML("<i><b>Note: The risk factor prevalence in the dataset is for ages 15+, while the disease prevalence is for ages 30+ years. Additionally the prevalence data for risk factors and diseases was collected across different years therefore the data is not perfectly aligned but these plots and tests still highlight some correlation between the risk and the disease indicator.</b></i>")),
                          hr(),
                          selectInput("risk_factor",
                                      "Select Risk Factor:",
                                      choices = risk_factor_choices)
             ),
             mainPanel(width = 9,
                       fluidRow(
                         column(7,
                                plotlyOutput("risk_scatter_plot", height = "500px")
                         ),
                         column(5, style = "padding-top: 80px;",
                                h4("Correlation Results"),
                                htmlOutput("correlation_results")
                         )
                       ),
                       hr(),
                       fluidRow(
                         column(12,
                                h4("Interpretation"),
                                htmlOutput("correlation_interpretation")
                         )
                       )
             )
           )
  )

)

# ----Functions----

#creating function to check the available dimension for selected country and indicator, and that there are
#at least 2 available subgroups for the dimensions

available_dimensions <- function(country, indicator) {
  
  z_test_data %>%
    filter(
      setting == country,
      health_outcome== indicator,
      !is.na(estimate)
    ) %>%
    group_by(dimension) %>%
    summarise(
      n_subgroups= n_distinct(subgroup),
      .groups="drop"
    ) %>%
    filter(n_subgroups >= 2) %>%
    pull(dimension)
}

#creating function for pulling estimate types in cases where more than one exist (sex)
available_estimates <- function(country, indicator) {
  
  z_test_data %>%
    filter(
      setting == country,
      health_outcome == indicator,
      dimension == "Sex",
      !is.na(estimate)
    ) %>%
    distinct(estimate_type) %>%
    pull(estimate_type)
}

#function for conducting z test
independent_z_test <- function(data, alpha = 0.05) {
  
  # Require exactly two groups
  validate(
    need(nrow(data) == 2, "Exactly two groups are required."),
    need(all(!is.na(data$estimate)), "Missing prevalence estimates."),
    need(all(!is.na(data$se)), "Missing standard errors."),
    need(all(data$se > 0), "Standard errors must be positive.")
  )
  
  # Extract estimates and standard errors
  estimate1 <- data$estimate[1]
  estimate2 <- data$estimate[2]
  
  se1 <- data$se[1]
  se2 <- data$se[2]
  
  # Difference and standard error of difference
  difference <- estimate1 - estimate2
  se_difference <- sqrt(se1^2 + se2^2)
  
  # Z statistic and two-sided p-value
  z_stat <- difference / se_difference
  p_value <- 2 * pnorm(-abs(z_stat))
  
  z_critical <- qnorm(1 - alpha / 2)
  
  # Confidence interval for the difference
  ci_lower <- difference - z_critical * se_difference
  ci_upper <- difference + z_critical * se_difference
  
  data.frame(
    Group_1 = data$subgroup[1],
    Estimate_1= estimate1,
    Group_2 = data$subgroup[2],
    Estimate_2= estimate2,
    Difference = difference,
    SE_difference = se_difference,
    Z_statistic = z_stat,
    P_value = p_value,
    CI_lower = ci_lower,
    CI_upper = ci_upper
  )
}


# ----Component 2: Server----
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
    req(input$disease_indicator)
    map_data <- disease_data %>%
      filter(indicator_name == input$disease_indicator) %>%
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
    # na.omit/ na.rm are not needed for this dataset, added as a precaution here. 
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
  
  # Top N countries table
  output$top_countries_table <- DT::renderDataTable({
    md <- map_reactive()
    md %>%
      arrange(desc(setting_average)) %>%
      head(input$top_n) %>%
      mutate(
        `Male (95% CI)` = paste0(
          round(male_est, 1), "% (",
          round(male_ci_lb, 1), "% - ",
          round(male_ci_ub, 1), "%)"),
        `Female (95% CI)` = paste0(
          round(female_est, 1), "% (",
          round(female_ci_lb, 1), "% - ",
          round(female_ci_ub, 1), "%)")
      ) %>%
      mutate(Rank = row_number()) %>%
      select(Rank,
             Country = setting,
             `Prevalence (%)` = setting_average,
             `Male (95% CI)`,
             `Female (95% CI)`) %>%
      mutate(`Prevalence (%)` = round(
        `Prevalence (%)`, 1))
  }, options = list(pageLength = 192, dom = 't',
     scrollY = "400px", scrollCollapse = TRUE),
     rownames = FALSE)

  output$map_plot <- renderPlotly({
    md <- map_reactive()
    # Create discrete color palette for 5 classes
    class_levels <- levels(md$class)
    colors <- c("#edf8fb", "#b3cde3", "#8c96c6",
                "#8856a7", "#810f7c")
    md$class_num <- as.numeric(md$class)
    
    md$hover_text <- paste0(
      "<b>", md$setting, "</b><br>",
      "Prevalence: ", round(md$setting_average, 1),
      "%<br>",
      "Male: ", round(md$male_est, 1), "% (",
      round(md$male_ci_lb, 1), "% - ",
      round(md$male_ci_ub, 1), "%)<br>",
      "Female: ", round(md$female_est, 1), "% (",
      round(md$female_ci_lb, 1), "% - ",
      round(md$female_ci_ub, 1), "%)"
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
          len = 0.6,
          x = 0,
          xanchor = "left"
        )
      ) %>%
      layout(
        title = FALSE,
        margin = list(l = 0, r = 0, t = 40, b = 0),
        height = 500,
        geo = list(
          showframe = FALSE,
          showcoastlines = TRUE,
          showocean = TRUE,
          oceancolor = "#d9d9d9",
          bgcolor = "white",
          projection = list(type = "equirectangular"), #options: equirectangular, orthographic, natural earth, robinson 
          lataxis = list(range = c(-60, 85)),
          lonaxis = list(range = c(-180, 180))
        )      
        )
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
      indicator_name == input$disease_indicator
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
  list(input$disease_indicator),
  {
    current_page(1)
  }
)

#constructing prevalence plot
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
      indicator_name == input$disease_indicator,
      setting %in% selected_countries$setting
    ) %>%
    drop_na(estimate, ci_lb, ci_ub) %>%  #not necessary for this data but just in case
    mutate(
      setting = factor(
        setting,
        levels = rev(selected_countries$setting)
      ),
      setting_num= as.numeric(setting),
      
      #seperate the two positions
      y_pos= case_when(
        subgroup== "Female" ~ setting_num +0.1,
        subgroup== "Male" ~ setting_num -0.1
      ),
      
      #add hover information
      tooltip= paste0(
        "Country: ", setting,
        "<br>Sex: ", subgroup,
        "<br>Prevalence: ", round(estimate, 2), "%",
        "<br>95% CI: ", round(ci_lb, 2),
        " - ", round(ci_ub, 2), "%"
      )
    )
  
  p<- ggplot(plot_data,
             aes(x=estimate,
                 y=y_pos,
                 color=subgroup,
                 text= tooltip)
  )+
    geom_hline(
      yintercept = seq(
        0.5,
        length(selected_countries$setting) + 0.5,
        by = 1
      ),
      color = "gray85",
      linewidth = 0.2
    ) +
    
    #confidence intervals
    geom_segment(
      aes(
        x=ci_lb,
        xend=ci_ub,
        y=y_pos,
        yend=y_pos
      ),
      linewidth = 0.75
    )+
    
    #prevalence estimates
    geom_point(size=1.25)+
    
    #country labels
    scale_y_continuous(
      breaks= seq_along(rev(selected_countries$setting)),
      labels= rev(selected_countries$setting)
    )+
    
    # Sex colors
    scale_color_manual(
      values = c(
        "Female" = "#65BFA5",
        "Male" = "#8299C3"
      )
    ) +
    
    # Prevalence axis
    scale_x_continuous(
      limits = c(0, 75),
      breaks = seq(0, 75, 5)
    ) +
    
    labs(
      title = "Prevalence by Sex Across Countries",
      x = "Prevalence (%)",
      y = "Country",
      color = "Sex"
    ) +
    
    theme_minimal() +
    
    theme(
      legend.position = "right",
      axis.text.y = element_text(size = 10),
      plot.title = element_text(hjust = 0.5),
      
      panel.grid.major.y = element_blank(),
      panel.grid.minor.y = element_blank()
    )
  ggplotly(p, tooltip = "text") |> 
    layout(
      margin = list(l = 250),
      yaxis = list(
        automargin = FALSE,
        title = list(
          text = "Country",
          standoff = 40
        )
      )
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
      indicator_name == input$disease_indicator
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
  
  plot_data <- global_indicator_data %>%
    filter(
      indicator_name == input$disease_indicator
    ) %>%
    drop_na(estimate) 
  
  bin_size<- (max(plot_data$estimate)-min(plot_data$estimate))/input$bins
  
  plot_ly(
    data = plot_data,
    x = ~estimate,
    color= ~subgroup,
    type = "histogram",
    xbins= list(
      start=min(plot_data$estimate),
      end=max(plot_data$estimate),
      size=bin_size
    ),
    alpha= 0.6
  ) %>%
    layout(
      title = "Histogram of Global prevalence by Sex",
      barmode="overlay",
      yaxis = list(title = "Number of Countries"),
      xaxis = list(title = "Prevalence (%)",
                   range=c(0,max(plot_data$estimate)))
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
    conf.level = 0.95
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
  if(test$p.value<=0.05){
    paste(
      "The test performed resulted in an average difference (Male-Female) of ",
      round(test$estimate,2),
      "with a p-value of ",
      format.pval(test$p.value, digits = 2),
      "and confidence interval ",
      round(test$conf.int[1], 2), "to",
      round(test$conf.int[2], 2), ".",
      "Based on the significance level of 0.05",
      ", we can conclude that there is sufficient evidence ",
      "of a statistically significant difference in prevalence between sexes."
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
      "Based on the significance level of 0.05",
      ", we can conclude that we do not have sufficient evidence ",
      "of a statistically significant difference in prevalence between sexes."
    )
  }
})

#user selected sample t-test


#sampling n observations once button is selected
sampled_data <- eventReactive(input$run_sample, {
  
  dat <- paired_data()
  
  validate(
    need(input$sample_size >=2, "Entered sample size is too small, at least 2 pairs are needed."),
    need(input$sample_size <= nrow(dat),
         "Sample size exceeds available countries (192).")
  )
  
  
  list(
    data= dat %>%
      slice_sample(n = input$sample_size), #randomly sample n rows from all paired data
    alpha= input$sig_level #storing user input significance level as alpha
  )
  
})

#running t-test

t_sample_test <- reactive({
  
  t_data <- sampled_data()
  
  t.test(
    t_data$data$Male,  #we used $ twice as data is stored in a list within the sampled_data() reactive element
    t_data$data$Female,
    paired = TRUE,
    alternative = "two.sided",
    conf.level = 1-t_data$alpha
  )
  
})

output$tt_sample_results <- renderUI({
  
  test <- t_sample_test()
  t_data <- sampled_data()
  
  results <- data.frame(
    Statistic = c(
      "Number of Countries",
      "Significance level",
      "Mean Difference (Male - Female)",
      "CI Lower",
      "CI Upper",
      "T-statistic",
      "Degrees of Freedom",
      "P-value"
    ),
    
    Value = c(
      test$parameter + 1,
      t_data$alpha,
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

output$tt_sample_interpretation<-renderText({
  
  test<-t_sample_test()
  t_data<- sampled_data()
  
  if(test$p.value<=t_data$alpha){
    paste(
      "The paired t-test performed on random sample n=",
      test$parameter+1,
      " countries resulted in an average difference (Male-Female) of ",
      round(test$estimate,2),
      "with a p-value of ",
      format.pval(test$p.value, digits = 2),
      "and confidence interval ",
      round(test$conf.int[1], 2), "to",
      round(test$conf.int[2], 2), ".",
      "Based on the significance level of ",
      t_data$alpha,
      ", we can conclude that there is sufficient evidence ",
      "of a statistically significant difference in prevalence between sexes."
    )
  } else {
    paste(
      "The paired t-test performed on random sample n=",
      test$parameter+1,
      " countries resulted in an average difference (Male-Female) of ",
      round(test$estimate,2),
      "with the p-value of ",
      format.pval(test$p.value, digits = 2),
      "and confidence interval ",
      round(test$conf.int[1], 2), "to",
      round(test$conf.int[2], 2), ".",
      "Based on the significance level of ",
      t_data$alpha,
      ", we can conclude that we do not have sufficient evidence ",
      "of a statistically significant difference in prevalence between sexes."
    )
  }
})

observe({
  if (isTruthy(sampled_data())){
    enable("download_sample_data")
  } else {
    disable("download_sample_data")
  }
})

output$download_sample_data<-downloadHandler(
  filename=function(){
    paste0("data-sampled.csv")
  },
  content=function(file){
    req(sampled_data())    #keeping as safeguard
    write.csv(sampled_data(),file,row.names=FALSE)
  }
)


# ---- Tab 3: Within country test ----
output$dimension_ui <- renderUI({
  
  req(input$z_setting, input$z_indicator)
  
  dimensions <- available_dimensions(
    input$z_setting,
    input$z_indicator
  )
  
  selectInput(
    "z_dimension",
    "Select Demographic Variable:",
    choices = dimensions
  )
  
})

output$estimate_ui<- renderUI({
  
  req(input$z_setting,input$z_indicator,input$z_dimension)
  
  if (input$z_dimension == "Sex"){
    estimates<- available_estimates(
      input$z_setting,
      input$z_indicator
    )
    selectInput(
      "estimate_type",
      "Select Estimate Type:",
      choices= estimates
    )
  } else {
    return(NULL)
  }
  
})

z_selected_data <- eventReactive(input$run_analysis, {
  
  req(input$z_setting,input$z_indicator,input$z_dimension)
  
  dat <- z_test_data %>%
    filter(
      setting == input$z_setting,
      health_outcome == input$z_indicator,
      dimension == input$z_dimension
    )
  
  if (input$z_dimension == "Sex") {
    
    req(input$estimate_type)
    
    dat <- dat %>%
      filter(estimate_type == input$estimate_type)
  }
  dat <- dat %>% mutate(
    tooltip= paste0(
      "Country: ", setting,
      "<br>Subgroup: ", subgroup,
      "<br>Prevalence: ", round(estimate, 2), "%",
      "<br>95% CI: ", round(ci_lb, 2),
      " - ", round(ci_ub, 2), "%"
    )
  )
  
  dat

},ignoreInit = TRUE)

output$z_plot <- renderPlotly({
  
  dat <- z_selected_data()
  
  req(nrow(dat) > 0)
  
  p<- ggplot(dat, aes(x = subgroup, y = estimate, text=tooltip)) +
    geom_col(
      aes(fill = subgroup),
      width = 0.65
    ) +
    geom_errorbar(
      aes(ymin = ci_lb, ymax = ci_ub),
      width = 0.2,
      linewidth=0.7
    ) +
    scale_fill_manual(values = c("#b3cde3", "#8856a7", "#810f7c")) +
    scale_y_continuous(
      limits = c(0, 100),
      breaks = seq(0, 100, 10)
    )+
    labs(
      x = unique(dat$dimension),
      y = "Prevalence (%)"
    ) +
    theme_minimal()+
    theme(
      plot.title = element_text(
        face = "bold",
        size = 14
      ),
      axis.text.x = element_text(
        size = 11
      ),
      legend.position = "none"
    )
  ggplotly(p, tooltip = "text", width=1000, height = 700) %>%
    layout(
      title = list(
        text = paste0(
          "Plot of ", unique(dat$indicator_name),
          " by ", unique(dat$dimension),
          "<br><br><sup>",
          unique(dat$setting), " - ", unique(dat$date),
          "</sup>"
        ),
        x = 0.5,
        xanchor = "center",
        font = list(size = 18)
      ),
      autosize= TRUE,
      margin = list(l = 120, r = 40, t = 100, b = 80)
    )
})

show_panel <- reactiveVal(FALSE)

# Show panel only when the button is clicked AND category is Education
observeEvent(input$run_analysis, {
  show_panel(input$z_dimension == "Education (3 groups)")
})

# Hide panel whenever any of the three inputs changes
observeEvent(
  list(input$z_setting, input$z_indicator, input$z_dimension),
  {
    show_panel(FALSE)
  },
  ignoreInit = TRUE
)

# Adding to the UI as conditional element
output$show_panel <- reactive({
  show_panel() && input$z_dimension == "Education (3 groups)"
})

outputOptions(output, "show_panel", suspendWhenHidden = FALSE)

output$education_comparison_ui <- renderUI({
  
  req(input$z_setting, input$z_indicator, input$z_dimension)
  
  if (input$z_dimension == "Education (3 groups)") {
    
    # Get available education subgroups
    education_groups <- z_selected_data() %>%
      pull(subgroup) %>%
      unique() %>%
      sort()
    
    tagList(
      selectInput(
        "education_group1",
        "Select first education group:",
        choices = education_groups
      ),
      
      selectInput(
        "education_group2",
        "Select second education group:",
        choices = education_groups,
        selected = education_groups[2]
      )
    )
  } else {
    return (NULL)
  }
})

z_test_results <- reactive({
  dat <- z_selected_data()
  req(input$z_setting, input$z_indicator, input$z_dimension)
  
  if (input$z_dimension == "Education (3 groups)") {
    
    req(input$education_group1, input$education_group2)
    
    validate(
      need(
        input$education_group1 != input$education_group2,
        "Please select two different education groups."
      )
    )
    
    #only pick rows that have the two groups selected
    dat <- dat %>%
      filter(
        subgroup %in% c(
          input$education_group1,
          input$education_group2
        )
      )
  }
  
  validate(
    need(nrow(dat) == 2, "Exactly two groups are required.")
  )
  
  independent_z_test(
    data = dat,
    alpha = 0.05
  )
})

output$z_test_table <- renderUI({
  result <- z_test_results()
  
  result %>%
    select(
      Group_1,
      Estimate_1,
      Group_2,
      Estimate_2,
      Difference,
      SE_difference,
      Z_statistic,
      P_value,
      CI_lower,
      CI_upper
    ) %>%
    mutate(across(where(is.numeric), ~ round(.x, 4))) %>%
    mutate(across(everything(), as.character)) %>%
    pivot_longer(
      cols = everything(),
      names_to = "Statistic",
      values_to = "Result"
    ) %>%
    mutate(
      Statistic = recode(
        Statistic,
        Group_1 = "Group 1",
        Estimate_1= "Prevalence 1 (%)",
        Group_2 = "Group 2",
        Estimate_2= "Prevalence 2 (%)",
        Difference = "Difference (Group 1-Group 2)",
        SE_difference = "Standard Error of difference",
        Z_statistic = "Z Statistic",
        P_value = "P-value",
        CI_lower = "95% CI (Lower)",
        CI_upper = "95% CI (Upper)"
      )
    ) %>%
    knitr::kable(
      format = "html",
      col.names = c("Statistic", "Result"),
      caption = "Independent Z-Test for two groups"
    ) %>%
    kableExtra::kable_styling(
      bootstrap_options = c("striped", "hover", "condensed"),
      full_width = FALSE,
      position = "center"
    )%>%
    
    #as.character() %>%
    HTML()
})

output$z_test_interpretation <- renderText({
  result <- z_test_results()
  
  if (result$P_value < 0.05) {
    paste(
      "The test performed resulted in an average difference ",
      "in prevalence between ",
      result$Group_1, " and ", result$Group_2, "of",
      round(result$Difference,2),
      "with a p-value of ",
      round(result$P_value, digits = 2),
      "and confidence interval ",
      round(result$CI_lower, 2), "to",
      round(result$CI_upper, 2), ".",
      "Based on the significance level of 0.05",
      ", we can conclude that there is sufficient evidence ",
      "of a statistically significant difference in prevalence."
    )
  } else {
    paste(
      "The test performed resulted in an average difference ",
      "in prevalence between groups ",
      result$Group_1, " - ", result$Group_2, "of",
      round(result$Difference,2),
      "with a p-value of ",
      round(result$P_value, digits = 2),
      "and confidence interval ",
      round(result$CI_lower, 2), "to",
      round(result$CI_upper, 2), ".",
      "Based on the significance level of 0.05",
      ", we can conclude that we not have sufficient evidence ",
      "of a statistically significant difference in prevalence."
    )
  }
})


  # ---- Tab 4: Risk Factor Correlation ----

  scatter_data <- reactive({
    req(input$disease_indicator, input$risk_factor)

    disease <- disease_data %>%
      filter(indicator_name == input$disease_indicator) %>%
      select(setting, setting_average) %>%
      distinct() %>%
      rename(disease_prev = setting_average)

    risk <- risk_factor_data %>%
      filter(indicator_name == input$risk_factor) %>%
      rename(risk_prev = setting_average)

    inner_join(disease, risk, by = "setting")
  })

  output$risk_scatter_plot <- renderPlotly({
    dat <- scatter_data()
    req(nrow(dat) > 0)

    risk_label <- names(risk_factor_choices)[risk_factor_choices == input$risk_factor]
    disease_label <- disease_labels[input$disease_indicator]

    p <- ggplot(dat, aes(x = risk_prev, y = disease_prev)) +
      geom_point(aes(text = paste0("Country: ", setting,
                                    "<br>", risk_label, ": ", round(risk_prev, 1), "%",
                                    "<br>", disease_label, ": ", round(disease_prev, 1), "%")),
                 color = "#65BFA5") +
      geom_smooth(method = "lm", formula = y ~ x, se = FALSE, color = "#8299C3", alpha = 0.5, linetype = "dashed") +
      labs(x = paste0(risk_label, " Prevalence (%)"),
           y = paste0(disease_label, " Prevalence (%)"),
           title = paste0(risk_label, " vs ", disease_label, " Prevalence")) +
      theme_minimal()

    ggplotly(p, tooltip = "text")
  })

  # computing both Spearman's and Pearson's coefficient, to check for linear and non linear relationships
  cor_tests <- reactive({
    dat <- scatter_data()
    list(
      spearman = cor.test(dat$risk_prev, dat$disease_prev, method = "spearman"),
      pearson = cor.test(dat$risk_prev, dat$disease_prev, method = "pearson"),
      n = nrow(dat)
    )
  })

  output$correlation_results <- renderUI({
    tests <- cor_tests()

    row_headings <- c("Number of Countries",
                   "Spearman rho", "Spearman p-value",
                   "Pearson r", "Pearson p-value")
    row_values <- c(tests$n,
                round(tests$spearman$estimate, 2), round(tests$spearman$p.value, 4),
                round(tests$pearson$estimate, 2), round(tests$pearson$p.value, 4))

    rows <- paste0(
      '<tr><td style="text-align:right; padding:6px 25px 6px 0;">', row_headings,
      '</td><td style="text-align:left; padding:6px 0 6px 25px;">', row_values,
      '</td></tr>', collapse = ""
    )
    HTML(paste0(
      '<table style="border-collapse:separate; border-spacing:0;">',
      '<tr><th style="text-align:right; padding:6px 25px 6px 0;"> Metric Name </th>',
      '<th style="text-align:left; padding:6px 0 6px 25px;">Value</th></tr>',
      rows, '</table>'
    ))
  })

  output$correlation_interpretation <- renderUI({
    tests <- cor_tests()
    risk_label <- names(risk_factor_choices)[risk_factor_choices == input$risk_factor]
    disease_label <- disease_labels[input$disease_indicator]

    rho <- round(tests$spearman$estimate, 2)
    direction <- if (rho > 0) "positive" else "negative"
    # adding thresholds to interpret the results of the correlation dataset
    strength <- if (abs(rho) >= 0.6) "strong"
                else if (abs(rho) >= 0.4) "moderate"
                else if (abs(rho) >= 0.2) "weak"
                else "very weak"
    # using a 5% significance level for the test
    sig <- if (tests$spearman$p.value < 0.05) "statistically significant" else "not statistically significant"

    # Specific interpretations per combination based on the Spearman Test
    if (risk_label == "Obesity" && disease_label == "Diabetes") {
      context <- "Obesity is a well-established risk factor for type 2 diabetes. Higher body fat increases insulin resistance, which is consistent with the observed correlation from both the correlation coefficients."
    } else if (risk_label == "Obesity" && disease_label == "Hypertension") {
      context <- "The observed correlation aligns with the known relationship between higher body fat and high blood pressure."
    } else if (risk_label == "Alcohol" && disease_label == "Diabetes") {
      context <- "The relationship between alcohol and diabetes is complex and country level data demontsrates that to some extent The relationship appears flat for low to medium alcohol prevalence but turns negative for higher alcohol prevalence which may be be a result of confounding factors. Alcohol prevalence is high in developed countries like Italy, Sweden, New zealand which likely have better health care and lifestyle which explains the lower incidence of Diabetes."
    } else if (risk_label == "Alcohol" && disease_label == "Hypertension") {
      context <- "Heavy alcohol consumption is known to raise blood pressure and the plot demonstrates that to some degree. But the relationship turns to a negative correlation for high alcohol prevalence countries indicating presence of confounders such as better lifestyle and healthcare in developed countries. "
    } else if (risk_label == "Tobacco" && disease_label == "Diabetes") {
      context <- "The country level plot does not indicate that tobacco consumption is associated with higher Diabetes risk. This is a surprising result becauase smoking is an established risk factor for diabetes. This shows the limitation of country level aggregates along with the age and temporal mislaigment in the data."
    } else if (risk_label == "Tobacco" && disease_label == "Hypertension") {
      context <- "This is also a surprising result because smoking is an establsihed risk factor for hyperfactor indicating presence of confounders. Tobacco use includes use of smokeless tobacco products so may be dominated by those products."
    } else {
      context <- ""
    }

    HTML(paste0(
      "<p>The Spearman correlation between ", risk_label, " and ", disease_label,
      " prevalence is <b>", rho, "</b>, indicating a <b>", strength, " ", direction,
      "</b> monotonic relationship. This result is <b>", sig, " </b> (significance level = 5%) . </p> ",
      "<p>", context, "</p>"
    ))
  })


}

shinyApp(ui = ui, server = server)
