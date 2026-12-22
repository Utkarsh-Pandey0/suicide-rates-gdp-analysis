Socioeconomic Impact on Suicide Rates - A Global Perspective
================
Utkarsh Pandey
Originally submitted for STATS 2430 (April 2025); corrected and extended
December 2026

- [Introduction](#introduction)
- [Dataset Description](#dataset-description)
  - [Key Variables](#key-variables)
  - [Limitations](#limitations)
- [Data](#data)
- [Summary Table](#summary-table)
- [Summaries for analysis](#summaries-for-analysis)
  - [1. Suicide rates by age group, 1988 vs
    2010](#1-suicide-rates-by-age-group-1988-vs-2010)
    - [Insight](#insight)
  - [2. Gender difference in the Suicide
    Rates](#2-gender-difference-in-the-suicide-rates)
    - [Insight](#insight-1)
  - [3. Time Trend (Suicide Rate over
    Years)](#3-time-trend-suicide-rate-over-years)
    - [Insight](#insight-2)
    - [Russian Federation](#russian-federation)
    - [Japan](#japan)
    - [Republic of Korea](#republic-of-korea)
    - [United States](#united-states)
  - [4. Top 20 countries by GDP per capita in both 1988 and
    2010](#4-top-20-countries-by-gdp-per-capita-in-both-1988-and-2010)
    - [Insight](#insight-3)
- [Analysis](#analysis)
  - [Research Questions](#research-questions)
  - [1. GDP per capita and suicide rates for the top 20 GDP countries in
    1988 and
    2010](#1-gdp-per-capita-and-suicide-rates-for-the-top-20-gdp-countries-in-1988-and-2010)
    - [Insight](#insight-4)
  - [2. PCA for Dimensionality
    Reduction](#2-pca-for-dimensionality-reduction)
    - [Insight](#insight-5)
  - [3. Map Visualization](#3-map-visualization)
    - [Insight](#insight-6)
  - [4. Animated Simulations of
    Countries](#4-animated-simulations-of-countries)
    - [Insight](#insight-7)
  - [5. Regression Model Over Time](#5-regression-model-over-time)
    - [Insight](#insight-8)
  - [6. Extension: does age structure change the
    picture?](#6-extension-does-age-structure-change-the-picture)
- [Final Results and Views](#final-results-and-views)
  - [1. GDP and Living Standards](#1-gdp-and-living-standards)
    - [Primary Research Question](#primary-research-question)
    - [Evidence from Regression](#evidence-from-regression)
    - [Implication](#implication)
  - [Caveats and Future Directions](#caveats-and-future-directions)
    - [Data Limitations](#data-limitations)
    - [Recommendation for Further
      Research](#recommendation-for-further-research)
- [References](#references)
  - [Solo Project](#solo-project)

> **Content note:** this project analyses suicide statistics. If you or
> someone you know is struggling, in Canada you can call or text
> **9-8-8** (Suicide Crisis Helpline) at any time.

# Introduction

Over the past few decades, suicide has emerged as a major public health
concern worldwide. Despite growing awareness and the implementation of
mental health initiatives, suicide remains one of the leading causes of
death globally. With data spanning more than two decades, from 1988 to
2010, this project seeks to understand the complex factors influencing
suicide rates, including economic indicators like GDP per capita, as
well as demographic variables such as gender and age.

One of the central motivations behind this research is the widespread
assumption that higher economic prosperity leads to better mental
well-being. Gross Domestic Product (GDP) per capita is often used as a
proxy for a country’s standard of living and quality of life. However,
**does a higher GDP truly equate to happier, healthier citizens? Or does
it mask underlying social and mental health issues that can lead to
increased suicide rates?**

This project was chosen to investigate this very paradox. By analyzing
global suicide data alongside GDP statistics, the aim is to **uncover
whether economic growth correlates with lower suicide rates, or if the
relationship is more nuanced**. Furthermore, the study looks at how
suicide rates vary across genders and age groups, offering a more
complete view of the populations most affected.

# Dataset Description

We utilized a dataset from
[Kaggle](https://www.kaggle.com/datasets/russellyates88/suicide-rates-overview-1985-to-2016),
which combines suicide statistics (WHO) and economic indicators (World
Bank, UNDP) from 1985 to 2016. For this project, we focus on **data from
1988 to 2010**, the years most consistently covered across countries.

### Key Variables

- `country` – Country name
- `year` – Observation year
- `sex` – Gender (male/female)
- `age` – Age group (5-14, 15-24, 25-34, 35-54, 55-74, 75+ years)
- `suicides_no` – Number of suicides
- `population` – Population size
- `suicides/100k pop` – Suicide rate per 100,000 people
- `gdp_for_year` – Total GDP (\$)
- `gdp_per_capita` – GDP per person (\$)
- `generation` – Generation group (e.g., Boomers, Gen X)

### Limitations

- **Data Accuracy and Reliability:** Suicide data can be underreported
  due to social stigma or variations in reporting standards across
  countries. GDP data might not accurately reflect the actual economic
  conditions in certain regions, especially in informal sectors.
- **Omitted Variable Bias:** Factors other than GDP, such as cultural
  norms, access to mental health services, social support systems, and
  political stability, can significantly influence suicide rates.
- **Ecological Fallacy:** Drawing conclusions about individuals based
  solely on aggregate country-level data can be misleading.

# Data

``` r
data_raw <- read_csv(get_data("../data/master.csv"), show_col_types = FALSE)

colnames(data_raw) <- colnames(data_raw) %>%
  str_replace_all(" ", "_") %>%
  str_replace_all("\\(\\$\\)", "") %>%
  str_replace_all("_$", "")

data_clean <- data_raw %>%
  rename(
    HDI = "HDI_for_year",
    gdp_pcap = "gdp_per_capita",
    suicides_rate = "suicides/100k_pop"
  ) %>%
  filter(year >= 1988, year <= 2010,          # the study window
         !is.na(gdp_pcap), !is.na(suicides_rate)) %>%
  mutate(age = factor(age, levels = AGE_LEVELS))

c(rows = nrow(data_clean), countries = n_distinct(data_clean$country),
  first_year = min(data_clean$year), last_year = max(data_clean$year))
```

    ##       rows  countries first_year  last_year 
    ##      21216         97       1988       2010

`HDI` is missing for 80% of rows, so it is not used in the analysis.

# Summary Table

The dataset has one row per country, year, sex and age group. To get
**one suicide rate per country-year**, the deaths and the population are
**added up first and then divided**. Averaging the 12 group rates would
give a tiny age group the same weight as a large one, and averaging
`suicides_no` would measure the *number* of deaths (which mostly
reflects how big a country is), not the *risk* of suicide.

``` r
summary_data <- data_clean %>%
  group_by(country, year) %>%
  summarise(
    suicides = sum(suicides_no),
    population = sum(population),
    suicides_per_100k = suicides / population * 1e5,
    gdp_pcap = first(gdp_pcap),
    .groups = "drop"
  )

write_csv(summary_data, "../results/summary_by_country.csv")
head(summary_data)
```

    ## # A tibble: 6 x 6
    ##   country  year suicides population suicides_per_100k gdp_pcap
    ##   <chr>   <dbl>    <dbl>      <dbl>             <dbl>    <dbl>
    ## 1 Albania  1988       63    2764300              2.28      769
    ## 2 Albania  1989       68    2803100              2.43      833
    ## 3 Albania  1992       47    2822500              1.67      251
    ## 4 Albania  1993       73    2807300              2.60      437
    ## 5 Albania  1994       50    2849300              1.75      697
    ## 6 Albania  1995       88    2903400              3.03      835

# Summaries for analysis

## 1. Suicide rates by age group, 1988 vs 2010

To compare like with like, only the 48 countries that reported in
**both** years are used.

``` r
both_years <- intersect(unique(data_clean$country[data_clean$year == 1988]),
                        unique(data_clean$country[data_clean$year == 2010]))

summary_age <- data_clean %>%
  filter(year %in% c(1988, 2010), country %in% both_years) %>%
  group_by(age, year) %>%
  summarise(suicides_per_100k = sum(suicides_no) / sum(population) * 1e5, .groups = "drop")

ggplot(summary_age, aes(x = age, y = suicides_per_100k, fill = factor(year))) +
  geom_col(position = "dodge") +
  geom_text(aes(label = round(suicides_per_100k, 1)), position = position_dodge(0.9),
            vjust = -0.3, size = 3.2) +
  scale_fill_manual(values = c("1988" = "#2a6f97", "2010" = "#e07a5f")) +
  labs(title = "Suicide Rates per 100K by Age Group (1988 vs 2010)",
       subtitle = paste(length(both_years), "countries reporting in both years"),
       x = "Age Group", y = "Suicides per 100K", fill = "Year")
```

![](figures/age-1988-2010-1.png)<!-- -->

### Insight

- **Risk rises with age.** In both years the oldest group had the
  highest rate: 30.4 per 100K for people aged 75+ in 1988.
- **The largest decline was among the oldest.** The 75+ rate fell from
  30.4 to 20, and the 55–74 rate from 18.3 to 16.6, suggesting possible
  improvements in elderly care or social support systems.
- **Younger adults did not share in the decline.** The 15–24 rate rose
  slightly (7.8 to 8.5) and 35–54 also rose (14.5 to 15.2).
- **Children (5–14) stayed very low**, under 1 per 100K in both years.

## 2. Gender difference in the Suicide Rates

Countries join and leave the dataset over time, which can create fake
trends. This chart uses the 36 countries that reported in **every** year
from 1988 to 2010.

``` r
gender_trends <- data_clean %>%
  filter(country %in% balanced) %>%
  group_by(year, sex) %>%
  summarise(suicides_per_100k = sum(suicides_no) / sum(population) * 1e5, .groups = "drop")

ggplot(gender_trends, aes(x = year, y = suicides_per_100k, color = sex)) +
  geom_line(linewidth = 1) +
  geom_point(size = 2) +
  scale_color_manual(values = c(female = "#e07a5f", male = "#2a6f97")) +
  expand_limits(y = 0) +
  labs(title = "Trends in Suicide Rates by Gender (1988-2010)",
       subtitle = paste(length(balanced), "countries with complete data"),
       x = "Year", y = "Suicides per 100K", color = "Gender")
```

![](figures/gender-trend-1.png)<!-- -->

### Insight

- **Men’s suicide rates were about three times women’s** throughout the
  period (a ratio of 2.8 in 1988 and 3.2 in 2010).
- **Male rates rose slightly**, from 17.1 per 100K in 1988 to a peak of
  19.5 in 1998 (the year of the Asian financial crisis), and were 18.6
  in 2010.
- **Female rates edged down**, from 6.2 to 5.8.
- The gender gap was **widest around 2001**. The persistent gap suggests
  men may need more targeted mental health support.

## 3. Time Trend (Suicide Rate over Years)

``` r
top_20_countries <- summary_data %>%
  group_by(country) %>%
  summarise(avg_suicide_rate = mean(suicides_per_100k), years = n()) %>%
  filter(years >= 10) %>%                      # enough years to show a trend
  slice_max(order_by = avg_suicide_rate, n = 20)

top_20_data <- summary_data %>% filter(country %in% top_20_countries$country)

highlight <- c("Lithuania", "Russian Federation", "Hungary", "Japan", "Republic of Korea", "Finland")
labels_data <- top_20_data %>%
  filter(country %in% highlight) %>%
  group_by(country) %>% filter(year == max(year)) %>% ungroup()

ggplot(top_20_data, aes(x = year, y = suicides_per_100k, group = country)) +
  geom_line(color = "grey75") +
  geom_line(data = filter(top_20_data, country %in% highlight), aes(color = country), linewidth = 1) +
  geom_text_repel(data = labels_data, aes(label = country, color = country),
                  size = 3.3, nudge_x = 1.5, direction = "y", hjust = 0, segment.color = "grey70") +
  scale_x_continuous(limits = c(1988, 2014), breaks = seq(1990, 2010, 5)) +
  labs(title = "Top 20 Countries by Average Suicide Rate (1988-2010)",
       subtitle = "Grey lines: the other top-20 countries",
       x = "Year", y = "Suicide Rate per 100K") +
  theme(legend.position = "none")
```

![](figures/top20-trend-1.png)<!-- -->

### Insight

- **Former Soviet and Eastern European countries dominate the top of the
  list:** Lithuania, Russian Federation, Hungary, Belarus, Latvia.

### Russian Federation

- Rose sharply after the collapse of the Soviet Union to a peak of
  **44.4 per 100K in 1994**, then fell to 24.7 by 2010.

### Japan

- Did **not** decline: the rate rose from 19.7 in 1988 to a peak of 26.5
  in 2003, during the economic stagnation, and was still 24.3 in 2010.

### Republic of Korea

- The most dramatic change in the data: the rate **quadrupled**, from
  7.6 in 1988 to 32.7 in 2010, during a period of rapid economic growth.

### United States

- The U.S. rate stayed **between 11.2 and 13.4 per 100K** (average 12.5)
  and ranks 38th of the countries with at least 10 years of data. It is
  *not* among the highest-rate countries once rates are used instead of
  raw counts.

## 4. Top 20 countries by GDP per capita in both 1988 and 2010

``` r
top_gdp_1988 <- summary_data %>% filter(year == 1988) %>% slice_max(gdp_pcap, n = 20)
top_gdp_2010 <- summary_data %>% filter(year == 2010) %>% slice_max(gdp_pcap, n = 20)

plot_1988 <- ggplot(top_gdp_1988, aes(x = reorder(country, gdp_pcap), y = gdp_pcap)) +
  geom_col(fill = "#2a6f97") + coord_flip() +
  scale_y_continuous(labels = scales::dollar) +
  labs(title = "Top 20 GDP per Capita (1988)", x = NULL, y = "GDP per Capita (USD)")

plot_2010 <- ggplot(top_gdp_2010, aes(x = reorder(country, gdp_pcap), y = gdp_pcap)) +
  geom_col(fill = "#e07a5f") + coord_flip() +
  scale_y_continuous(labels = scales::dollar) +
  labs(title = "Top 20 GDP per Capita (2010)", x = NULL, y = "GDP per Capita (USD)")

grid.arrange(plot_1988, plot_2010, ncol = 2)
```

![](figures/top20-gdp-1.png)<!-- -->

### Insight

1.  **Consistent Leaders:** Luxembourg ranked first in both years.
2.  **Emerging Economies:** Qatar and Singapore entered the top 20 by
    2010; neither was there in 1988.
3.  **Declines in Rank:** Japan fell from 2nd in 1988 to a much lower
    position in 2010.
4.  **Stability of Established Economies:** the United States, Canada
    and several Western European nations stayed in the top 20.
5.  **Rising GDP per Capita:** nominal GDP per capita rose substantially
    for these countries (values are in current U.S. dollars, so part of
    the rise is inflation).

# Analysis

## Research Questions

1.  **Primary Question:** Does a high GDP per capita correlate with
    better living standards, as measured by suicide rates, or is it just
    a myth?
2.  **Secondary Question:** How strong is the relationship between GDP
    per capita and suicide rates? Does a higher GDP lead to lower
    suicide rates? What does the regression analysis reveal?

## 1. GDP per capita and suicide rates for the top 20 GDP countries in 1988 and 2010

``` r
plot_reg <- function(df, yr, col) {
  r <- cor(df$gdp_pcap, df$suicides_per_100k)
  ggplot(df, aes(x = gdp_pcap, y = suicides_per_100k)) +
    geom_smooth(method = "lm", se = TRUE, color = "grey40", fill = "grey85") +
    geom_point(color = col, size = 3) +
    geom_text_repel(aes(label = country), size = 2.8, max.overlaps = 20, segment.color = "grey75") +
    scale_x_continuous(labels = scales::dollar) +
    labs(title = paste0("GDP vs Suicide Rate (", yr, ")"),
         subtitle = paste0("Top 20 GDP countries, r = ", round(r, 2)),
         x = "GDP per Capita", y = "Suicides per 100K")
}
grid.arrange(plot_reg(top_gdp_1988, 1988, "#2a6f97"), plot_reg(top_gdp_2010, 2010, "#e07a5f"), ncol = 2)
```

![](figures/gdp-vs-rate-top20-1.png)<!-- -->

### Insight

- Among the richest countries the relationship is **weak in both years**
  (r = 0.54 in 1988 and r = -0.35 in 2010). Twenty points is also too
  few to separate a weak trend from noise.
- Rich countries differ widely: in 2010, **Japan** had the highest rate
  in this group (24.3 per 100K), while **Qatar** had the lowest (2.8).

## 2. PCA for Dimensionality Reduction

With only two variables, a PCA simply rotates the data. To find real
structure, each country is described by **13 variables**: its suicide
rate in each of the 12 sex-by-age groups (averaged over 1988–2010) plus
its log GDP per capita. Rates are log-transformed (`log1p`) so a few
very high values do not dominate.

``` r
pca_data <- data_clean %>%
  group_by(country, sex, age) %>%
  summarise(rate = sum(suicides_no) / sum(population) * 1e5, .groups = "drop") %>%
  mutate(group = paste(sex, str_remove(age, " years"), sep = "_")) %>%
  select(country, group, rate) %>%
  pivot_wider(names_from = group, values_from = rate) %>%
  inner_join(summary_data %>% group_by(country) %>%
               summarise(log_gdp = log10(mean(gdp_pcap)), years = n()), by = "country") %>%
  filter(years >= 10) %>%
  drop_na()

pca_input <- pca_data %>% select(-country, -years) %>%
  mutate(across(-log_gdp, log1p))
pca_result <- prcomp(pca_input, scale. = TRUE)
summary(pca_result)$importance[, 1:3]
```

    ##                             PC1      PC2       PC3
    ## Standard deviation     2.956667 1.369261 0.9180478
    ## Proportion of Variance 0.672450 0.144220 0.0648300
    ## Cumulative Proportion  0.672450 0.816670 0.8815100

``` r
scores <- as_tibble(pca_result$x[, 1:2]) %>% mutate(country = pca_data$country)
label_these <- scores %>% filter(abs(PC1) > 3 | abs(PC2) > 1.8 |
  country %in% c("United States", "Japan", "Republic of Korea", "Luxembourg", "Canada"))
var_pct <- round(100 * summary(pca_result)$importance[2, 1:2])

ggplot(scores, aes(PC1, PC2)) +
  geom_hline(yintercept = 0, color = "grey85") + geom_vline(xintercept = 0, color = "grey85") +
  geom_point(color = "#2a6f97", alpha = 0.7, size = 2.5) +
  geom_text_repel(data = label_these, aes(label = country), size = 3, max.overlaps = 30) +
  labs(title = "Countries by Suicide Profile (PCA)",
       x = paste0("PC1 (", var_pct[1], "%): overall suicide level"),
       y = paste0("PC2 (", var_pct[2], "%)"))
```

![](figures/pca-1.png)<!-- -->

``` r
round(pca_result$rotation[, 1:2], 2)
```

    ##               PC1   PC2
    ## female_5-14  0.17  0.51
    ## female_15-24 0.27  0.28
    ## female_25-34 0.31  0.01
    ## female_35-54 0.32 -0.19
    ## female_55-74 0.30 -0.19
    ## female_75+   0.28 -0.22
    ## male_5-14    0.22  0.38
    ## male_15-24   0.31  0.14
    ## male_25-34   0.32  0.04
    ## male_35-54   0.32 -0.03
    ## male_55-74   0.32 -0.08
    ## male_75+     0.28 -0.22
    ## log_gdp      0.06 -0.56

### Insight

- **PC1 explains 67% of the variation** and loads on every sex-age group
  in the same direction: it is a single “overall suicide level”
  dimension. Countries with high rates in one group tend to have high
  rates in all of them.
- **PC2 (14%) describes *who* is affected.** Countries high on PC2 (for
  example Guyana, Suriname and Kiribati) have relatively more suicide
  among children and young people; countries low on PC2 (for example
  France, Switzerland and Denmark) have relatively more among older
  people.
- **Wealth lines up with PC2, not PC1.** Log GDP loads 0.06 on PC1 but
  -0.56 on PC2: richer countries do not have more or less suicide
  overall, but their suicides are concentrated in older age groups.
- Countries far to the right (for example Lithuania, Russian Federation,
  Kazakhstan) have high suicide rates across all groups.

## 3. Map Visualization

``` r
name_fix <- c("Russian Federation" = "Russia", "Republic of Korea" = "South Korea",
              "United States" = "United States of America", "Czech Republic" = "Czechia",
              "Bosnia and Herzegovina" = "Bosnia and Herz.")
country_avg <- summary_data %>%
  group_by(country) %>%
  summarise(avg_suicide_rate = mean(suicides_per_100k)) %>%
  mutate(name = recode(country, !!!name_fix))

world <- sf::st_as_sf(rnaturalearthdata::countries110)
world_data <- left_join(world, country_avg, by = "name")

ggplot(world_data) +
  geom_sf(aes(fill = avg_suicide_rate), color = "white", linewidth = 0.1) +
  scale_fill_viridis_c(option = "plasma", na.value = "grey90", name = "Suicides\nper 100K") +
  labs(title = "Average Suicide Rate by Country (1988-2010)",
       subtitle = "Grey: no data in this dataset (small island states are too small to show)") +
  theme_void()
```

![](figures/map-1.png)<!-- -->

### Insight

- **Highest rates (orange):** Russia, Kazakhstan and the Baltic states,
  followed by Belarus, Ukraine, Hungary, Japan and Sri Lanka.
- **Moderate rates (purple):** North America, Australia and most of
  Western Europe.
- **Lowest rates (dark blue):** much of Latin America, South Africa and
  the Gulf states.
- **Large gaps in coverage:** most of Africa, the Middle East, South
  Asia and China are missing (grey), so the dataset tells us little
  about lower-income countries.

## 4. Animated Simulations of Countries

``` r
selected_countries <- c("Japan", "United States", "Republic of Korea", "Russian Federation")
filtered_summary <- summary_data %>% filter(country %in% selected_countries)

animated_plot_main <- ggplot(filtered_summary,
    aes(x = gdp_pcap, y = suicides_per_100k, color = country, size = suicides_per_100k)) +
  geom_point(alpha = 0.8) +
  scale_size(range = c(4, 10), guide = "none") +
  scale_x_continuous(labels = scales::dollar) +
  labs(title = "Year: {frame_time}", x = "GDP per Capita", y = "Suicides per 100K", color = "Country") +
  theme_minimal(base_size = 14) +
  transition_time(as.integer(year)) +
  shadow_wake(wake_length = 0.15, alpha = FALSE) +
  ease_aes("linear")

renderer <- if (requireNamespace("gifski", quietly = TRUE)) gifski_renderer() else magick_renderer()
anim_save("figures/suicide_gdp_selected.gif",
          animate(animated_plot_main, nframes = 69, fps = 5, width = 800, height = 550, renderer = renderer))
```

![](figures/suicide_gdp_selected.gif)

### Insight

- **Republic of Korea** climbs up and to the right: GDP per capita grew
  and the suicide rate rose with it. In 1998, during the Asian financial
  crisis, GDP fell sharply and the rate jumped.
- **Russian Federation** jumps upward in the early 1990s, during the
  economic collapse after the Soviet Union, then drifts down as GDP
  recovers.
- **Japan** moves right until 1995, back left as the yen weakened, and
  jumps up in 1998.
- **United States** moves right (GDP grows) while the rate stays flat.

Four countries, four different patterns: the link between GDP and
suicide is **not the same everywhere**.

## 5. Regression Model Over Time

The original model regressed suicide numbers on GDP. Here three models
use the **rate per 100K** as the outcome:

1.  **Pooled:** rate on GDP per capita (in \$10,000s) and year, as in
    the original design.
2.  **Log GDP:** a 10× change in GDP is more comparable across rich and
    poor countries than a fixed dollar change.
3.  **Within-country (fixed effects):** compares each country only with
    itself over time, which removes stable differences such as culture
    and reporting practices, and adds a separate effect for each year to
    absorb global shocks.

Standard errors are clustered by country, because the 23 years from one
country are not independent observations.

``` r
reg_data <- summary_data %>% mutate(gdp_10k = gdp_pcap / 1e4, log10_gdp = log10(gdp_pcap))

m1 <- lm(suicides_per_100k ~ gdp_10k + year, data = reg_data)
m2 <- lm(suicides_per_100k ~ log10_gdp + year, data = reg_data)
m3 <- lm(suicides_per_100k ~ log10_gdp + factor(country) + factor(year), data = reg_data)

tidy_row <- function(model, term, label) {
  ct <- coeftest(model, vcov = vcovCL(model, cluster = ~country))
  ci <- coefci(model, vcov. = vcovCL(model, cluster = ~country))
  tibble(Model = label, Term = term,
         Estimate = ct[term, 1], `95% CI` = sprintf("[%.2f, %.2f]", ci[term, 1], ci[term, 2]),
         `p value` = signif(ct[term, 4], 2), `R²` = round(summary(model)$r.squared, 3))
}
results <- bind_rows(
  tidy_row(m1, "gdp_10k", "1. Pooled: per $10k GDP"),
  tidy_row(m2, "log10_gdp", "2. Pooled: per 10x GDP"),
  tidy_row(m3, "log10_gdp", "3. Within-country: per 10x GDP")
) %>% mutate(Estimate = round(Estimate, 2))
write_csv(results, "../results/regression_results.csv")
knitr::kable(results)
```

| Model                           | Term      | Estimate | 95% CI          | p value |    R² |
|:--------------------------------|:----------|---------:|:----------------|--------:|------:|
| 1\. Pooled: per \$10k GDP       | gdp_10k   |     0.37 | \[-0.42, 1.17\] |    0.36 | 0.005 |
| 2\. Pooled: per 10x GDP         | log10_gdp |     1.21 | \[-1.63, 4.04\] |    0.40 | 0.006 |
| 3\. Within-country: per 10x GDP | log10_gdp |    -3.46 | \[-7.84, 0.92\] |    0.12 | 0.899 |

### Insight

- **Across countries, GDP explains almost nothing.** In the pooled
  models R² is 0.005, and the GDP effect is small with a confidence
  interval that includes zero once the clustering of years within
  countries is accounted for.
- **Within countries, growth is linked to a small and uncertain
  decline.** The fixed-effects model estimates that a 10× rise in GDP
  per capita goes with a change of -3.5 suicides per 100K, but the 95%
  confidence interval \[-7.84, 0.92\] includes zero, so the data cannot
  rule out no effect.
- **Which country it is matters far more than how rich it is:** country
  and year effects together explain R² = 0.9 of the variation, while GDP
  alone explains under 1%.
- GDP and year alone are therefore insufficient predictors of suicide
  rates. Unmeasured factors such as depression prevalence, unemployment,
  alcohol use, access to mental health care and social support systems
  likely play a larger role.

## 6. Extension: does age structure change the picture?

Richer countries tend to have older populations, and older people have
higher suicide rates (Section 1). A crude rate can therefore look higher
in a rich country simply because its population is older.
**Age-standardised rates** remove that effect by applying every
country’s age-specific rates to the same standard population.

``` r
std <- standard_population(data_clean %>% rename(suicides = suicides_no, gdp_per_capita = gdp_pcap))
panel <- country_year_panel(data_clean %>% rename(suicides = suicides_no, gdp_per_capita = gdp_pcap), std)

country_means <- panel %>% group_by(country) %>%
  summarise(crude = mean(crude_100k), asr = mean(asr_100k), log10_gdp = mean(log10_gdp))
c(crude_vs_gdp = round(cor(country_means$crude, country_means$log10_gdp, method = "spearman"), 2),
  age_standardised_vs_gdp = round(cor(country_means$asr, country_means$log10_gdp, method = "spearman"), 2))
```

    ##            crude_vs_gdp age_standardised_vs_gdp 
    ##                    0.13                    0.08

The Spearman correlation between GDP and the suicide rate is **0.13**
with crude rates and **0.08** with age-standardised rates. Both are
weak, and the link shrinks further once age structure is removed: part
of the small positive association comes from richer countries having
older populations.

# Final Results and Views

## 1. GDP and Living Standards

### Primary Research Question

- **A higher GDP per capita does not automatically mean lower suicide
  rates.** Across countries the relationship is weak, and the richest
  countries range from low-rate (for example Luxembourg) to high-rate
  (for example Japan).

### Evidence from Regression

- Once suicide **rates** (not counts) are used and repeated years per
  country are accounted for, GDP explains very little of the variation
  in suicide rates. Country-specific factors explain most of it.

### Implication

- Economic prosperity alone is not a reliable proxy for mental
  well-being. The **Republic of Korea** is the clearest example: rapid
  economic growth coincided with a fourfold rise in suicide. **Russia**
  and other post-Soviet states show the opposite risk: economic collapse
  in the early 1990s coincided with the highest rates in the dataset.
- **Eastern Europe and the former Soviet Union** carry the highest
  rates, which points to the role of economic transition, alcohol use
  and social disruption rather than income level alone.

## Caveats and Future Directions

### Data Limitations

- The dataset **underrepresents developing countries**: most of Africa,
  South Asia and China are missing. This limited coverage might skew the
  overall interpretation.
- **Ecological fallacy:** country-level patterns cannot tell us about
  individual risk.
- GDP is in **current U.S. dollars**, not adjusted for inflation or
  purchasing power.

### Recommendation for Further Research

- Add other country-level predictors (unemployment, alcohol consumption,
  health spending) and use inflation-adjusted, purchasing-power GDP.
- Use WHO mortality data with wider country coverage.

# References

- Dataset: Rusty (2018). *Suicide Rates Overview 1985 to 2016*. Kaggle.
  <https://www.kaggle.com/datasets/russellyates88/suicide-rates-overview-1985-to-2016>
- United Nations Development Program. (2018). Human development index
  (HDI). <http://hdr.undp.org/en/indicators/137506>
- World Bank. (2018). World development indicators: GDP (current US\$)
  by country: 1985 to 2016.
  <http://databank.worldbank.org/data/source/world-development-indicators>
- \[Szamil\]. (2017). Suicide in the Twenty-First Century \[dataset\].
  <https://www.kaggle.com/szamil/suicide-in-the-twenty-first-century/notebook>
- World Health Organization. (2018). Suicide prevention.
  <http://www.who.int/mental_health/suicide-prevention/en/>

## Solo Project

Everything done by me. The corrections and extensions made in December
2026 are listed in [CHANGES.md](../CHANGES.md).
