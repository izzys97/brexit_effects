# The Impact of Brexit on London's GDP per Capita: A Synthetic Control Approach

## 1. Project Overview

This repository contains the R code, datasets and empirical outputs for an applied microeconomics research project investigating the impact of Brexit on London's GDP per capita.

The project employs the **Synthetic Control Method (SCM)** to estimate the causal effect of Brexit on London's economic performance.

The analysis constructs a synthetic version of London using a weighted combination of comparable geographical units. This synthetic control provides a counterfactual estimate of how London's GDP per capita might have evolved in the absence of Brexit.

By comparing London's observed GDP per capita with that of its synthetic counterpart, the project aims to estimate the economic impact associated with Brexit.

## 2. Research Question

**What has been the impact of Brexit on London's GDP per capita?**

The empirical analysis seeks to establish whether London's economic performance diverged from its estimated counterfactual trajectory following Brexit.

## 3. Empirical Methodology: Synthetic Control Method

The Synthetic Control Method is used to construct a comparison unit that approximates London's economic characteristics before the Brexit intervention.

The methodology involves:

1. Identifying London as the treated unit.
2. Selecting comparable geographical units to form a donor pool.
3. Using pre-intervention economic and demographic characteristics to determine the weights assigned to donor units.
4. Constructing synthetic London as a weighted combination of donor units.
5. Comparing observed London GDP per capita with synthetic London's estimated GDP per capita after the intervention.

The difference between the observed and synthetic outcomes provides an estimate of the treatment effect over time.

## 4. Data Sources

The project uses OECD data relating to:

- GDP and other economic indicators across Functional Urban Areas (FUAs).
- Population density.
- Age-band and demographic characteristics.

The datasets are used to construct the analytical dataset and identify suitable comparison units for the synthetic control.

## 5. Repository Structure

```text
brexit_effects/
│
├── R/
│   ├── analysis.R
│   └── data_preparation.R
│
├── data/
│   ├── OECD_age_bands.csv
│   ├── OECD_FUA_economic_indicators.csv
│   └── OECD_FUA_population_density.csv
│
├── outputs/
│   ├── oecd_fua_panel_data.csv
│   └── variable_key.csv
│
├── .gitignore
├── ECOM 185 - Applied Micro in R.Rproj
├── plot3.pdf
└── plot4.pdf
```

## 6. Code and Methodology

**`data_preparation.R`**

Processes and combines the original OECD datasets to create an analysis-ready dataset.

**`analysis.R`**

Contains the empirical analysis, including the synthetic control approach used to investigate the effect of Brexit on London's GDP per capita.

## 7. Outputs

The repository includes:

- `oecd_fua_panel_data.csv`: processed panel dataset.
- `variable_key.csv`: documentation of the variables used.
- `plot3.pdf` and `plot4.pdf`: graphical outputs from the empirical analysis.

## 8. Software Requirements

- R
- RStudio Desktop
- Git for version control

The required R packages should be installed before running the analysis.

## 9. Reproducing the Analysis

1. Clone or download this repository.
2. Open the `.Rproj` file in RStudio.
3. Install the required R packages.
4. Run `data_preparation.R` to prepare the analytical dataset.
5. Run `analysis.R` to conduct the synthetic control analysis and generate the empirical outputs.

## 10. Collaboration

This repository is maintained as part of the ECOM 185 Applied Microeconomics group research project.

GitHub is used for version control, research documentation and collaboration between group members.

## 11. Acknowledgements

The project uses data sourced from the OECD. Appropriate data citations and references should be included in the final research report.