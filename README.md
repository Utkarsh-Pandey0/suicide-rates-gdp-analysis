# Does a Higher GDP Mean Lower Suicide Rates? A Global Analysis in R

[![Render report](https://github.com/Utkarsh-Pandey0/suicide-rates-gdp-analysis/actions/workflows/render.yml/badge.svg)](https://github.com/Utkarsh-Pandey0/suicide-rates-gdp-analysis/actions/workflows/render.yml)

An R analysis of suicide rates in 97 countries from 1988 to 2010, testing whether economic prosperity (GDP per capita) goes with better mental health outcomes. It started as my final project for **STATS 2430: Data Visualization** at Dalhousie University. I later found and corrected a calculation error and extended the statistics. [CHANGES.md](CHANGES.md) documents every change.

**[Read the full report →](analysis/suicide_rates_analysis.md)**

> **Content note:** this project analyses suicide statistics. If you or someone you know is struggling, in Canada you can call or text **9-8-8** at any time.

![Top 20 countries by suicide rate](analysis/figures/top20-trend-1.png)

## Key findings

- **GDP explains almost nothing.** Across 1,768 country-years, GDP per capita explains under 1% of the variation in suicide rates. Country and year effects explain about 90%.
- **Within a country, growth has no clear effect.** A fixed-effects model gives a small, uncertain decline (−3.5 per 100k for a 10× rise in GDP, 95% CI −7.8 to 0.9).
- **Former Soviet and Eastern European countries have the highest rates.** Lithuania averaged 43 per 100k and Russia peaked at 44 in 1994, after the Soviet collapse.
- **South Korea's rate quadrupled** from 7.6 to 32.7 per 100k during rapid economic growth, with a jump during the 1998 Asian financial crisis.
- **Men's rates are about 3× women's.** Rates rise with age, but the largest decline from 1988 to 2010 was among people aged 75 and over (30.4 to 20.0 per 100k).
- **Wealth relates to *who* dies by suicide, not *how many*.** In a PCA of 12 sex-by-age rates, richer countries have suicide concentrated in older age groups.

![Suicide rate vs GDP for four countries over time](analysis/figures/suicide_gdp_selected.gif)

## Methods

| Step | Method |
|---|---|
| Rates | Deaths ÷ population × 100,000, pooled across sex and age groups (never averaging counts or rates) |
| Fair comparisons | Fixed country sets for trends; age-standardised rates using a common standard population |
| Dimensionality reduction | PCA on 12 sex-by-age rates (log-transformed) + log GDP per capita |
| Regression | Pooled OLS and two-way fixed effects (country + year), standard errors clustered by country (`sandwich`, `lmtest`) |
| Visualization | `ggplot2`, `ggrepel`, `sf` choropleth map, `gganimate` animation |
| Reproducibility | Data downloaded and checked by SHA-256; unit tests (`testthat`); GitHub Actions re-renders the report on every change |

## Project structure

```
suicide-rates-gdp-analysis/
├── analysis/
│   ├── suicide_rates_analysis.Rmd   # the analysis (source)
│   ├── suicide_rates_analysis.md    # rendered report, readable on GitHub
│   └── figures/                     # charts and the animation
├── R/functions.R                    # rate and age-standardisation helpers
├── tests/testthat/                  # unit tests for those helpers
├── results/                         # summary_by_country.csv, regression_results.csv
├── original/                        # the original course submission, unchanged
├── CHANGES.md                       # every correction and extension
└── .github/workflows/render.yml     # re-renders the report automatically
```

## Reproduce it

```r
# R 4.2+; install packages once
install.packages(c("rmarkdown", "dplyr", "tidyr", "readr", "stringr", "ggplot2", "ggrepel",
                   "gridExtra", "gganimate", "gifski", "sandwich", "lmtest", "scales",
                   "sf", "rnaturalearthdata", "testthat"))
testthat::test_dir("tests/testthat")
rmarkdown::render("analysis/suicide_rates_analysis.Rmd")   # downloads the data on first run
```

## Data

[Suicide Rates Overview 1985 to 2016](https://www.kaggle.com/datasets/russellyates88/suicide-rates-overview-1985-to-2016) (Kaggle), compiled from WHO suicide statistics, World Bank GDP and UNDP HDI data. It has 27,820 rows and 12 columns. The raw file is not stored in this repository.

**Limitations:** country-level data cannot describe individual risk (ecological fallacy), suicides are under-reported in some countries, GDP is in current U.S. dollars, and most of Africa, South Asia and China are missing from the data.

## Skills demonstrated

R (tidyverse, ggplot2, gganimate, sf) · rate calculation and age standardisation · PCA · panel regression with fixed effects and clustered standard errors · finding and correcting an analysis error · reproducible reporting with R Markdown, unit tests and CI
