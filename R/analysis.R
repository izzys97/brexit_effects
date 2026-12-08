# Brexit Impact on London Analysis ----------------------------------
# Author: Isabella Sachs
# Date: 18/07/2025

## Purpose ----------------------------------------------------------
# Conducting synthetic control analysis to test the impact of Brexit on London

# Load libraries --------------------
library(readr) #to read csv files
library(dplyr) #for data manipulation
library(tidyr) #for pivoting data
library(Synth) #for synthetic control functions
library(ggplot2) #for graphs

# Import panel data ---------------------
panel_data <- read_csv("outputs/oecd_fua_panel_data.csv")
variable_key <- read_csv("outputs/variable_key.csv")
# Discover where there are NAs for each metric

# Graphs ----------------------------------
# Let's compare London's total GDP to a known similar city
ggplot(panel_data %>% filter(REF_AREA %in% c("UK001F", "FR001F")),
       mapping = aes(x = TIME_PERIOD, y = USD_PPP, group = `Reference area`, color = `Reference area`))+
         geom_line()+
  scale_x_continuous(breaks = seq(min(panel_data$TIME_PERIOD), max(panel_data$TIME_PERIOD), by = 1))+
  ylab("GDP in US dollars PPP (millions)") +
  xlab("Year")+
  theme(legend.title = element_blank())


# Create numeric unit IDs
panel_data <- panel_data %>%
  mutate(REF_AREA = as.numeric(factor(REF_AREA))+0)%>%
  rename(unit_id = REF_AREA,
         unit_name = `Reference area`,
         Total_pop = `_T`,
         year = TIME_PERIOD)%>%
  as.data.frame()

panel_data[is.na(panel_data)] <- 0

# Synthetic Control Analysis --------------------------
# First create a list of FUA IDs for those that are not London or other UK FUAs.
control_fuas <- panel_data %>%
  filter(dummy == 0)%>% # these are FUAs that have not been treated (not exited the EU)
  distinct(unit_id)

# Let's prepare our data to allow calculations of weightings on the correct variables at the
# correct times.
dataprep.out <- dataprep(
  foo = panel_data, # choosing data set
  predictors = c( # choosing our economic indicators and age bands.
    #"PT_NAT",      
    "USD_PPP_PS",  
    #"USD_PPP",     
    "EMP_PCT",          
    "USD_PPP_WR",
    "PROD_GRWTH",
    "Y15T64_PCT",      
    #"Total_pop",          
    "Y_GE65_PCT",      
    #"Y_LT15_PCT",
    "PS_KM2"
  ),
  predictors.op =  "mean", # select mean
  time.predictors.prior = 2010:2015, # select pre treatment years - these are the years before the Brexit vote
  #special.predictors = list( # special.predictors allows us to only include variables that have a value
    # i.e. we can remove any years for specific metrics instead of needing to remove all metrics in a year
    # where one metric is not available.
   # list("KM2", 2015,  "mean")
  #),
  dependent =  "USD_PPP_PS",
  unit.variable =  "unit_id",
  unit.names.variable =  "unit_name",
  time.variable =  "year",
  treatment.identifier = 24, # ID for London
  controls.identifier = as.vector(control_fuas$unit_id), # Other IDs excluding London and UK cities
  time.optimize.ssr = 2010:2015,
  time.plot = 2010:2020
)

## Run synthetic control -------------------------
synth.out = synth(data.prep.obj = dataprep.out, method = "BFGS")
# in synth we use the optimiser method BFGS - possible to use different methods.
# different weights and different outcomes.

## ---- rcode105
synth.tables = synth.tab(dataprep.res = dataprep.out,
                         synth.res = synth.out)
names(synth.tables)

## ---- rcode106
synth.tables$tab.pred # same as before compare control to treated to sample mean

## ---- rcode107
synth.tables$tab.w # can see the weights here (the numbers zoom in)

## ---- rcode108
pdf("plot3.pdf",width=5,height=5)
path.plot(
  synth.res = synth.out,
  dataprep.res = dataprep.out,
  Ylab = "GDP USD PPP per capita in millions",
  Xlab = "year",
  abline(v = 2016, col = "red", lty = 2),
  Legend = c("London",
             "Synthetic London"),
  Legend.position = "bottomright"
)
dev.off()

## ---- rcode109
pdf("plot4.pdf",width=5,height=5)
gaps.plot(
  synth.res = synth.out,
  dataprep.res = dataprep.out,
  Ylab =  "gap in GDP USD PPP per capita in millions",
  Xlab =  "year",
  abline(v = 2016, col = "red", lty = 2)
)
dev.off()

