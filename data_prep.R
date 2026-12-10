# This script needs to be excluded from the shiny app deployment and needs to be executed once to prep the csv files
# The CSV files are what the app reads from, the original excel file is not deployed. 
library(tidyverse)
library(readxl)

# Source; Downloaded from https://www.who.int/data/sets/health-inequality-monitor-dataset#ncd
raw_data <- read_excel("who_ncd_data.xlsx", sheet = "Data")

# Disease data: diabetes and hypertension indicators
disease_data <- raw_data %>%
  filter(grepl("Diabetes|Hypertension", indicator_name, ignore.case = TRUE)) %>%
  select(indicator_name, indicator_abbr, setting, iso3, date,
         dimension, subgroup, estimate, se, ci_lb, ci_ub, setting_average)

# Risk factor data: age-standardized obesity, alcohol, tobacco
risk_factor_indicators <- c(
  "Obesity prevalence (age-standardized, 18+ years) (%)",
  "Prevalence of current alcohol drinking (age-standardized, 15+ years) (%)",
  "Prevalence of current tobacco use (age-standardized, 15+ years) (%)"
)

risk_factor_data <- raw_data %>%
  filter(indicator_name %in% risk_factor_indicators) %>%
  select(indicator_name, setting, setting_average) %>%
  distinct()

write_csv(disease_data, "disease_data.csv")
write_csv(risk_factor_data, "risk_factor_data.csv")
