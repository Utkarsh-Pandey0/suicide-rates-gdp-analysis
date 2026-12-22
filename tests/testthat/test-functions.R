source(test_path("..", "..", "R", "functions.R"))

test_that("crude rate pools deaths and population instead of averaging rates", {
  expect_equal(crude_rate(c(10, 30), c(1000, 1000000)), 40 / 1001000 * 1e5)
  # The naive mean of the two group rates would be wildly different:
  expect_false(isTRUE(all.equal(crude_rate(c(10, 30), c(1000, 1000000)),
                                mean(c(10 / 1000, 30 / 1000000)) * 1e5)))
})

test_that("standard population weights sum to one", {
  df <- tibble::tibble(age = factor(AGE_LEVELS, levels = AGE_LEVELS),
                       population = c(10, 20, 30, 40, 50, 50))
  std <- standard_population(df)
  expect_equal(sum(std$weight), 1)
  expect_equal(std$weight[1], 10 / 200)
})

test_that("age standardisation removes the effect of age structure", {
  # Two countries with IDENTICAL age-specific rates but very different age mixes
  ages <- factor(c("15-24 years", "75+ years"), levels = AGE_LEVELS)
  df <- tibble::tibble(
    country = rep(c("Young", "Old"), each = 2), year = 2000,
    age = rep(ages, 2),
    suicides = c(90, 10, 10, 90),            # 10 and 50 per 100k in each age group
    population = c(900000, 20000, 100000, 180000)
  )
  std <- tibble::tibble(age = ages, weight = c(0.5, 0.5))
  asr <- age_standardise(df, std, country)
  crude <- df %>% group_by(country) %>% summarise(r = crude_rate(suicides, population))
  expect_equal(asr$asr_100k[asr$country == "Young"], asr$asr_100k[asr$country == "Old"])
  expect_gt(crude$r[crude$country == "Old"], crude$r[crude$country == "Young"])
})
