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