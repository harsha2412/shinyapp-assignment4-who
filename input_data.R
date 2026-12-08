library(tidyverse)

# Source; Downloaded from https://www.who.int/data/sets/health-inequality-monitor-dataset#ncd
# Pre-processed from who_ncd_data.xlsx via prep_data.R
disease_data <- read_csv("disease_data.csv", show_col_types = FALSE)

## Data Changes for specific Tabs 

# For the map view we want the diabetes ./ hyperrension prevalene only

map_indicators <- disease_data %>%                                                                                                                                                                                                                                                      
  filter(grepl("prevalence", indicator_name, ignore.case = TRUE),
         grepl("age-standardized", indicator_name)) %>%  # all country data (192 is available only for age standardized 30 year+ prevalence)                                                                                                                                                                                                                                
  pull(indicator_name) %>%
  unique()

print(map_indicators)

#Display labels for disease indicators
disease_labels <- setNames(c("Hypertension", "Diabetes"), map_indicators)

# Using the display labels for the indicator choices
map_indicator_choices <- setNames(map_indicators, disease_labels)

# For the dimensional analysis (age, sex, employment, etc), we will still only
# use the user provided indicator, and additionally ask to select the dimension
# for comparison.

#narrowing down the data-set to only the disease indicators in consideration
#using the indicator abbreviation corresponding to the two disease prevalence
#choices
global_indicator_data<- disease_data |>
  filter(indicator_abbr %in% c("hypertension_std_3079","diabetes_std_30"))

#Pulling out choices for all the available dimensions that user can compare in filtered data
dim_choices<- global_indicator_data |> pull(dimension) |> unique()
print(dim_choices)

#The only dimension for the global data is sex

#overall minimum/maximum prevalence across genders
print(min(global_indicator_data$ci_lb))
print(max(global_indicator_data$ci_ub))
#A minimum of 0 and maximum of 75 will be used for axis scaling

# Tab 3: Within country z-test
z_test_data<- disease_data |> 
  filter(indicator_abbr %in% c("hypertension_std_3079","hypertension_3069","diabetes_std_30","diabetes_1869")) |> 
  mutate(
    health_outcome = case_when(
      str_detect(indicator_abbr, "^hypertension") ~ "Hypertension",
      str_detect(indicator_abbr, "^diabetes") ~ "Diabetes"
    ),
    
    estimate_type = case_when(
      str_detect(indicator_abbr, "std") ~ "Age-standardized",
      TRUE ~ "Other estimate"
    )
  )


# Tab 4: Risk factor data for correlation with disease prevalence
risk_factor_indicators <- c(
  "Obesity prevalence (age-standardized, 18+ years) (%)",
  "Prevalence of current alcohol drinking (age-standardized, 15+ years) (%)",
  "Prevalence of current tobacco use (age-standardized, 15+ years) (%)"
)

risk_factor_data <- read_csv("risk_factor_data.csv", show_col_types = FALSE)

risk_factor_choices <- setNames(risk_factor_indicators, c("Obesity", "Alcohol", "Tobacco"))

