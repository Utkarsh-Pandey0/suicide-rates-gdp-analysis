# What changed from the original STATS 2430 submission

The original R Markdown file (April 2025) is kept unchanged in [`original/`](original/Final_STATS_2430.Rmd).
The corrected and extended analysis is [`analysis/suicide_rates_analysis.Rmd`](analysis/suicide_rates_analysis.Rmd).

## Corrections

| # | Issue in the original | Effect | Fix |
|---|---|---|---|
| 1 | `summary_data` used `mean(suicides_no)`, the average **number** of deaths per sex-age group, labelled as "suicides per 100k" | The Top 20 trend, PCA, map, animations and regression measured country **size**, not suicide **risk** (for example, the U.S. appeared as 3,197 when its rate was 13.3 per 100k) | Rate = total deaths / total population × 100,000 for each country-year |
| 2 | The gender chart and the "GDP vs suicide rate" chart also averaged `suicides_no` | Same as above | Pooled rates per 100k |
| 3 | No filter on year, although the report covers 1988–2010 | The analysis used 1985–2016, including the incomplete year 2016 | `filter(year >= 1988, year <= 2010)` |
| 4 | Age and gender comparisons used whatever countries reported in each year | Countries joining or leaving the data created artificial trends | Age chart uses countries present in both 1988 and 2010; gender chart uses the 36 countries present every year |
| 5 | Unweighted mean of group rates | A tiny age group counted as much as a large one | Deaths and populations summed before dividing |
| 6 | Map joined on country names that differ between sources | Russia, the U.S., South Korea, Czechia and Bosnia were silently dropped from the map | Name lookup table before the join |
| 7 | Hard-coded path `~/Desktop/STATS 2430 Assignments/master.csv` | Code only ran on one laptop | Data downloaded automatically and checked with a SHA-256 hash |
| 8 | Stray `geom_text_repel(...)` lines outside a plot, duplicate `write.csv` | Printed noise in the report | Removed |

## Insights that changed after the fix

| Original insight | Corrected finding |
|---|---|
| Russia, Japan and the U.S. have the highest rates | Former Soviet and Eastern European countries lead (Lithuania, Russia, Hungary, Belarus, Latvia); the U.S. ranks 38th |
| Japan's rate shows a consistent downward trend | Japan's rate **rose**, peaking in 2003 |
| The U.S. saw a notable increase | The U.S. rate stayed between 11.2 and 13.4 per 100k |
| GDP has a significant positive effect (p < 0.001) | With rates and country-clustered standard errors, GDP has **no clear effect** across countries |
| Male rates declined until about 2015, then rose sharply | Outside the 1988–2010 window; within it, male rates peaked in 1998 |

## Extensions

- **PCA on 13 variables** (12 sex-by-age suicide rates + log GDP) in place of a two-variable PCA, which only rotates the data.
- **Within-country (fixed-effects) regression** with standard errors clustered by country.
- **Age-standardised rates**, so that countries with older populations are compared fairly.
- **Unit tests** (`tests/testthat`) for the rate and age-standardisation functions, and a GitHub Actions workflow that re-runs the whole report.
