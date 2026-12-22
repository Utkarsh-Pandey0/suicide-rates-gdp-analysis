# Helper functions used by the analysis scripts. Each one is covered by tests in tests/testthat.

suppressPackageStartupMessages({
  library(dplyr)
  library(readr)
  library(tidyr)
})

AGE_LEVELS <- c("5-14 years", "15-24 years", "25-34 years",
                "35-54 years", "55-74 years", "75+ years")

DATA_URL <- paste0(
  "https://raw.githubusercontent.com/chengetanaim/suicide_rates_overview/",
  "fdc1aa9293c41e93e01231854f527f129b53034a/data/master.csv"
)
DATA_SHA256 <- "3aa6eb44397e337eca634beea89ddeb8ed3be7952848f1cd29cb0237411a3755"

#' Download the Kaggle "Suicide Rates Overview 1985 to 2016" file once and
#' check it is byte-for-byte the expected version.
get_data <- function(path = "data/master.csv") {
  if (!file.exists(path)) {
    dir.create(dirname(path), showWarnings = FALSE, recursive = TRUE)
    utils::download.file(DATA_URL, path, mode = "wb", quiet = TRUE)
  }
  sha <- tryCatch(digest_sha256(path), error = function(e) NA_character_)
  if (!is.na(sha) && sha != DATA_SHA256) {
    warning("data/master.csv does not match the expected checksum; results may differ.")
  }
  path
}

digest_sha256 <- function(path) {
  out <- system2("sha256sum", shQuote(path), stdout = TRUE)
  strsplit(out, " ")[[1]][1]
}

#' Crude rate per 100,000: total deaths divided by total population.
#' (Averaging the per-group rates instead would weight a group of 1,000 people
#' the same as a group of 1,000,000.)
crude_rate <- function(deaths, population) {
  sum(deaths) / sum(population) * 1e5
}

#' Standard population: each age group's share of all person-years in the data.
standard_population <- function(df) {
  df %>%
    group_by(age) %>%
    summarise(pop = sum(population), .groups = "drop") %>%
    mutate(weight = pop / sum(pop)) %>%
    select(age, weight)
}

#' Direct age standardisation: weight each age-specific rate by the standard
#' population, so countries with older or younger populations become comparable.
age_standardise <- function(df, std, ...) {
  df %>%
    group_by(..., age) %>%
    summarise(rate = sum(suicides) / sum(population) * 1e5, .groups = "drop") %>%
    inner_join(std, by = "age") %>%
    group_by(...) %>%
    summarise(
      asr_100k = sum(rate * weight) / sum(weight),
      n_age_groups = n(),
      .groups = "drop"
    )
}

#' One row per country-year: crude rate, age-standardised rate (both sexes) and GDP.
country_year_panel <- function(df, std) {
  crude <- df %>%
    group_by(country, year) %>%
    summarise(
      suicides = sum(suicides),
      population = sum(population),
      crude_100k = crude_rate(suicides, population),
      gdp_per_capita = first(gdp_per_capita),
      .groups = "drop"
    )
  asr <- age_standardise(df, std, country, year)
  crude %>%
    inner_join(asr, by = c("country", "year")) %>%
    filter(n_age_groups == length(AGE_LEVELS)) %>%
    mutate(log10_gdp = log10(gdp_per_capita))
}
