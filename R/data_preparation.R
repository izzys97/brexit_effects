# Brexit Impact on London Analysis ----------------------------------
# Author: Isabella Sachs
# Date: 18/07/2025

## Purpose ----------------------------------------------------------
# Preparing OECD data for synthetic control analysis to test the impact of Brexit on London

# Load libraries --------------------
library(readr) #to read csv files
library(dplyr) #for data manipulation
library(tidyr) #for pivoting data
library(stringr) #to detect patterns

# Import data ---------------------------
# Economic indicators from OECD data explorer at FUA level
# see here for all FUA level data sets: https://data-explorer.oecd.org/?fs[0]=Topic%2C1%7CRegional%252C%20rural%20and%20urban%20development%23GEO%23%7CCities%20and%20functional%20urban%20areas%23GEO_URB%23&pg=20&fc=Measure&bp=true&snb=28&isAvailabilityDisabled=false
oecd_economic_indicators <- read_csv("data/OECD_FUA_economic_indicators.csv")%>%
  # select only necessary variables
  select(REF_AREA, `Reference area`, MEASURE, Measure, UNIT_MEASURE, `Unit of measure`,
         TIME_PERIOD, OBS_VALUE)

# Create a table of just the economic indicators
lookup_ei <- oecd_economic_indicators %>%
  select(MEASURE, Measure, UNIT_MEASURE, `Unit of measure`)%>%
  distinct()

# Control variables for the FUAs
# Population and density from OECD at FUA level
oecd_pop_density <- read_csv("data/OECD_FUA_population_density.csv")%>%
  select(REF_AREA, `Reference area`, MEASURE, Measure, UNIT_MEASURE, `Unit of measure`,
         TIME_PERIOD, OBS_VALUE)
# create a table of just pop/density indicators
lookup_pd <- oecd_pop_density %>%
  select(MEASURE, Measure, UNIT_MEASURE, `Unit of measure`)%>%
  distinct()

# Distribution of age from OECD at FUA level
oecd_age_band <- read_csv("data/OECD_age_bands.csv")%>%
  select(REF_AREA, `Reference area`, UNIT_MEASURE = AGE, `Unit of measure` = Age,
         TIME_PERIOD, OBS_VALUE)
# create a table of just ages
lookup_age <- oecd_age_band %>%
  select(UNIT_MEASURE, `Unit of measure`)%>%
  distinct()

# Join all lookups together to make a key of the indicators
variable_key <- bind_rows(
  lookup_ei,
  lookup_pd,
  lookup_age
)

# Create PANEL data ---------------------------------------------------
## Remove NAs and create complete data -----------------------------------
# Because we have a significant data set it feels reasonable to filter out any FUAs and years
# that do not contain all observations across these economic indicators.
oecd_economic_indicators_filtered <- oecd_economic_indicators %>%
  select(-MEASURE, -Measure, -`Unit of measure`)%>%
  pivot_wider(names_from = UNIT_MEASURE,
              values_from = OBS_VALUE) %>%
  group_by(REF_AREA, `Reference area`)%>%
  arrange(TIME_PERIOD, .by_group = TRUE)%>%
  mutate(PROD_GRWTH = 
           log(USD_PPP_WR) - lag(log(USD_PPP_WR)))%>%
  ungroup()%>%
  na.omit()%>%
  filter(USD_PPP > 100000)%>% # too many cities so let's remove those with very low GDP outputs as these
  # will be too different to London.
  filter(!str_detect(REF_AREA, "^USA") & !str_detect(REF_AREA, "^KOR"))%>% # Let's remove US and Korean cities from sample, they are too different.
  filter(TIME_PERIOD %in% c(2010:2020)) #chosen this time period as London has a complete data set for these years
# and this will include French and German cities that are more widely known to have similar cities to UK cities.
# this will improve the pool of cities most similar to London.
  
# Identify any cities that don't have this complete time period to remove
missing_years_df <- oecd_economic_indicators_filtered %>%
  group_by(REF_AREA, `Reference area`) %>%
  summarise(years_present = list(unique(TIME_PERIOD))) %>%
  rowwise() %>%
  mutate(missing_years = list(setdiff(c(2010:2020), years_present))) %>%
  filter(length(missing_years) > 0)

oecd_economic_indicators_filtered2 <- oecd_economic_indicators_filtered %>%
  filter(!REF_AREA %in% missing_years_df$REF_AREA)

# 27 cities with a large enough time series (some are UK so will be omitted from synthetic control)

## Format other data -------------------------------------
# Now get other data in the same format and then join them up
oecd_pop_density_pivoted <- oecd_pop_density %>%
  select(-MEASURE, -Measure, -`Unit of measure`)%>%
  pivot_wider(names_from = UNIT_MEASURE,
              values_from = OBS_VALUE)%>%
  filter(TIME_PERIOD %in% c(2010:2020))%>%
  select(-M2_PS)

oecd_age_band_pivoted <- oecd_age_band %>%
  select(-`Unit of measure`)%>%
  pivot_wider(names_from = UNIT_MEASURE,
              values_from = OBS_VALUE)%>%
  filter(TIME_PERIOD %in% c(2010:2020))
# no NAs in this data frame.

# We don't want to remove all NAs as we don't want to shrink the data set further so we will found out which
# years and cities are missing and treat these manually in the synthetic control.
## Create a function to check for NAs ---------------------------------
check_nas <- function(df, unit_measure){
  df %>%
    filter(is.na({{unit_measure}}))
}

# Uncomment code below if updating the data and running code again.
#View(check_nas(oecd_pop_density_pivoted, PS_KM2)%>%
#       distinct(`Reference area`, TIME_PERIOD))
# In 2015 only Luxembourg and Zielona Góra have NAs
# In 2010 44 countries do not have observations
#View(check_nas(oecd_pop_density_pivoted, KM2)%>%
#       distinct(TIME_PERIOD))
# a lot of NAs across time can just use one time period as this isn't expected to change
# choose a year in analysis.R
#View(check_nas(oecd_pop_density_pivoted, M2_PS)%>%
#       distinct(TIME_PERIOD))
# similar to above conclusion - and PS_KM is a very similar metric so remove this one.
# the above code will no longer run as M2_PS has been removed as a variable

## Join as panel data ------------------------------------
oecd_panel_data <- oecd_economic_indicators_filtered2 %>%
  left_join(oecd_pop_density_pivoted)%>%
  left_join(oecd_age_band_pivoted)%>%
  # add a dummy variable to show the units that received treatment, i.e. if the FUA experienced
  # Brexit then assign 1, otherwise assign 0.
  mutate(dummy = if_else(
    str_detect(REF_AREA, "^UK"),
    1,
    0
  ))%>%
#  calculate total employment percentage out of working age
  mutate(EMP_PCT = PS / Y15T64,
         Y15T64_PCT = Y15T64/`_T`,
         Y_LT15_PCT = Y_LT15/`_T`,
         Y_GE65_PCT = Y_GE65/`_T`)

# Output data ----------------------------
# Write the data into an output folder, so it's ready to use for analysis.
write_csv(oecd_panel_data, "outputs/oecd_fua_panel_data.csv")
write_csv(variable_key, "outputs/variable_key.csv")

