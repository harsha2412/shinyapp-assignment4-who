# shinyapp-assignment4-who
# Interactive Data Explorer for Diabetes and Hypertension

**Project:** Analyze the global and country based prevalence of hypertension and diabetes. 
Monitor\
**Application:** R Shiny\
**Contributors:** Harsha Helsing and Manya Gupta\
**Status:** Final project documentation\
**Repository:** \[https://github.com/harsha2412/shinyapp-assignment4-who\] \
**Live application:** \[https://harsha-helsing.shinyapps.io/shinyapp-assignment4-who/\]

## Project Purpose

The purpose of this project is to develop an interactive Shiny
application to explore global differences in diabetes and hypertension
prevalence and investigate health inequalities across demographic
groups. The focus is to compare disease prevalence across
countries and examine how estimates vary across available population
subgroups, including sex, education, employment, and place of residence.

During development, the application was expanded to include an
additional exploratory component examining country-level relationships
between diabetes and hypertension prevalence and selected risk factors:
obesity, alcohol use, and tobacco use. This extension broadens the
potential future use of the application beyond its original objectives.

## Data Source and Description

The project uses data from the [WHO NCD Health Inequality
Monitor](https://www.who.int/data/sets/health-inequality-monitor-dataset#ncd).
The full dataset was saved as who_ncd_data.xslx and is a long-format data table
with each row comprising of the estimate of one NCD indicator for a particular 
country and demographic subgroup (i.e. Afghanistan, hypertension prevalence (%),
sex, female) as well as it's standard error and 95% confidence intervals where 
available. 
The application focuses on diabetes and hypertension prevalence indicators and
includes country-level estimates and, where available, demographic
subgroup estimates for sex, education, employment, and place of residence.

The app's overview describes disease prevalence data across 192
countries. The global map and sex-comparison components use
age-standardized disease prevalence estimates for adults aged 30 years
and older. The hypertension data for the first two tabs is collected from 2019 
and diabetes data from 2022. The within-country component also uses additional 
disease indicator variants, allowing users to select age-standardized or
other available estimates where applicable.

The risk-factor component considers: - Obesity prevalence
(age-standardized, adults 18 years and older; 2024). - Current alcohol
drinking prevalence (age-standardized, adults 15 years and older;
2020). - Current tobacco use prevalence (age-standardized, adults 15
years and older; 2024).

**Data comparability note:** Disease and risk-factor indicators do not
all refer to the same years or age ranges. Data availability also varies
by country and demographic dimension. These differences should be
considered when interpreting comparisons.

The disease data were preprocessed from the WHO source workbook and
filtered to retain the indicators and variables used by the application.
The orignal dataset is `who_ncd_data.csv`.

## Application Features

The application is organized into four main components:

### 1. Map View

-   Select diabetes or hypertension.
-   Display country-level prevalence on an interactive choropleth map.
-   Choose one of three classification strategies: Natural Jenks, Equal
    Interval, or Quantile.
-   Hover over a country to view overall prevalence and male/female
    estimates with 95% confidence intervals.
-   View a ranked table of the top n countries by prevalence.

### 2. Global Analysis -- Prevalence Difference by Sex

-   Compare male and female prevalence estimates across countries using
    an interactive forest-style plot with 95% confidence intervals.
-   View countries ranked by average prevalence, with results displayed
    20 countries at a time.
-   Explore the distribution of prevalence estimates by sex using a
    histogram.
-   Run a paired t-test using all countries or a random sample of
    countries.
-   For the random-sample analysis, select the sample size and
    significance level; the sampled data can be downloaded as a CSV
    file.

### 3. Within-Country Test for Significance

-   Select a country, disease, and available demographic dimension.
-   Select the estimate type for sex comparisons when multiple types are
    available.
-   View subgroup prevalence estimates and 95% confidence intervals.
-   Run an independent two-group z-test.
-   For education comparisons with three available groups, select which
    two groups to compare after clicking **Run Analysis**.

### 4. Risk Factor Analysis

-   Select diabetes or hypertension and one of the available risk
    factors.
-   Explore the relationship between country-level disease and
    risk-factor prevalence using an interactive scatter plot and fitted
    linear trend line.
-   View Pearson correlation (linear association) and Spearman
    correlation (monotonic association), along with p-values and a brief
    interpretation.

## Statistical Methods

-   **Global sex comparison:** A paired t-test compares male and female
    estimates within each country. Each country is treated as one pair
    and countries are weighted equally.
-   **Random-sample comparison:** The same paired t-test is applied to a
    user-selected random sample of countries from 192 total countries, with the 
    confidence level determined by the selected significance level.
-   **Within-country comparison:** An independent two-group z-test
    compares two subgroup prevalence estimates for selected country. The 
    standard error of the difference is calculated from the two reported 
    standard errors under an independence assumption. The app reports the 
    estimate difference, standard error, z-statistic, p-value, and confidence
    interval.
-   **Risk-factor exploration:** Pearson and Spearman correlation tests
    summarize country-level associations between selected risk-factor
    and disease prevalence estimates.

These analyses are intended for exploratory use. Country-level
associations do not establish individual-level relationships or
causation. The z-test also relies on independence and large-sample
approximation assumptions; complex survey design and covariance between
estimates may not be fully reflected in the available standard errors.

## Repository Files

  -----------------------------------------------------------------------
  File                                Description
  ----------------------------------- -----------------------------------
  `app.R`                             Shiny user interface and
                                      server-side application logic.

  `input_data.R`                      Loads and filters the source data
                                      and creates the analysis-specific
                                      data objects and choices.

  `who_ncd_data.xlsx`                 Full WHO database for NCD inequality
                                      data and all disease indicators.

  `data_prep.R`                       Filters full WHO data by rows containing
                                      hypertension and diabetes disease 
                                      indicators and selected columns.
  
  `disease_data.csv`                  Disease prevalence subset of data created
                                      by data_prep.R and used by the map, global
                                      comparison, and within-country
                                      components.

  `risk_factor_data.csv`              Risk-factor prevalence subset of data 
                                      created by data_prep.R and used for the
                                      risk-factor analysis.
                                      
  -----------------------------------------------------------------------

## Instructions to Run the Application

1.  Clone or download the GitHub repository to your computer.

2.  Open the project folder in RStudio.

3.  Confirm that the required CSV files are located in the project
    directory alongside `app.R` and `input_data.R`.

4.  Install the required R packages if they are not already installed:

    ``` r
    install.packages(c(
      "shiny", "tidyverse", "DT", "plotly", "shinythemes",
      "shinyjs", "classInt", "knitr", "kableExtra"
    ))
    ```

5.  Open `app.R` in RStudio and run the application, or use:

    ``` r
    shiny::runApp()
    ```

6.  Use the navigation tabs and input controls to explore the different
    analyses. The application will update plots, tables, and statistical
    summaries based on the selected inputs.

## Version Control and Collaboration

The project is maintained in GitHub to support collaborative
development, track changes, and preserve the application code. The workflow for 
contributions was:

1.  shinyapp-assignment4-who repository was created on Github and "main" branch
    with overview and app skeleton (app.R) constructed. WHO dataset was uploaded 
    as a CSV file. (Harsha)
2.  Input_data.R created to process, filter and sort data for use in app.
3.  Separate branches were created for 4 tabs-\
      a. Tab 1- Branch feature_map_view (Harsha)\
      b. Tab 2- Branch dimension_analysis (Manya)\
      c. Tab 3- Branch z_test_within_country (Manya)\
      d. Tab 4- Branch new_branch_for_risk_factors (Harsha)\
4.  Each contributor pulled in changes from main and merged into feature branch, 
    committed changes and pushed to origin before submitted PR for contributor
    review. Once Tab 1 merge was completed, the process was repeated for Tab 2 
    addressing any merge conflicts, and so on for the rest.
5.  Branches "common_ui_fix" and "formatting_changes" were used to address
    concerns applied to the app as a whole such as header formatting and common
    input radio buttons.
6.  data_prep.R was created to address deployment issues arising from large data
    file size. 
7.  Word document report was created summarizing the purpose and functionality
    of the Shiny app for assignment submission (Manya + Harsha).
8.  README documentation was updated with the full app description and workflow
    (Manya).

## Summary and Future Development

The application provides a single interface for moving from global
comparisons to more focused demographic analyses. The map and ranked
table support exploration of cross-country prevalence patterns; the
global sex comparison summarizes differences between male and female
estimates across countries; and the within-country component allows
users to investigate subgroup differences where data are available. The
risk-factor component adds a broader exploratory perspective by
displaying country-level associations between disease prevalence and
obesity, alcohol use, and tobacco use.

Future improvements could include methods that account for population size or 
survey design when the necessary data are available.

