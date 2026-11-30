library(tidyverse)                                                                                                                                                                                                                                                                      
library(readxl)


# Source; Downloaded from https://www.who.int/data/sets/health-inequality-monitor-dataset#ncd
# Load the WHO NCD data set 
raw_data <- read_excel("who_ncd_data.xlsx", sheet = "Data")

# Preview and column, row count
print(paste("Total rows:", nrow(raw_data)))
print(paste("Columns:", paste(names(raw_data), collapse = ", ")))
head(raw_data)

# getting all diabetes and hypertension data 
disease_data <- raw_data %>%                                                                                                                                                                                                                                                            
  filter(grepl("Diabetes|Hypertension",                                                                                                                                                                                                                                                 
               indicator_name, ignore.case = TRUE))

print(paste("Filtered rows:", nrow(disease_data)))
print(table(disease_data$indicator_name))
print(paste("Countries:", n_distinct(disease_data$setting)))

# Preview
head(disease_data)
count(disease_data)
unique(disease_data$indicator_name)  

# longitudinal data check for one country 
afghanistan_data <- disease_data %>%                                                                                                                                                                                                                                                    
  filter(setting == "Afghanistan") 
unique(afghanistan_data$date) 


# country count check for prevalence, can comment later
disease_data %>%                                                                                                                                                                                                                                                                        
  filter(grepl("prevalence", indicator_name,                                                                                                                                                                                                                                            
               ignore.case = TRUE)) %>%                                                                                                                                                                                                                                                 
  group_by(indicator_name) %>%
  summarise(countries = n_distinct(setting)) %>%                                                                                                                                                                                                                                        
  print(n = 100)

## Data Changes for specific Tabs 

# For the map view we want the diabetes ./ hyperrension prevalene only

map_indicators <- disease_data %>%                                                                                                                                                                                                                                                      
  filter(grepl("prevalence", indicator_name, ignore.case = TRUE),
         grepl("age-standardized", indicator_name)) %>%  # all country data (192 is available only for age standardized 30 year+ prevalence)                                                                                                                                                                                                                                
  pull(indicator_name) %>%
  unique()

print(map_indicators)

# For the dimensional analysis (age, sex, employment, etc), we will still only
# use the user provided indicator, and additionally ask to select the dimension
# for comparison.

#narrowing down the data-set to only the disease indicators in consideration
#using the indicator abbreviation corresponding to the two disease prevalence
#choices
global_indicator_data<- disease_data |>
  filter(indicator_abbr %in% c("hypertension_std_3079","diabetes_std_30"))

#Pulling out choices for all the available dimensions that user can compare in hypertension data
dim_choices<- global_indicator_data |> pull(dimension) |> unique()
print(dim_choices)

#The only dimension for the global data is sex

#overall minimum/maximum prevalence across genders
print(min(global_indicator_data$ci_lb))
print(max(global_indicator_data$ci_ub))
#A minimum of 0 and maximum of 75 will be used for axis scaling 

