# Research question 3: Mind-body exercise and sleep

[← Back to README](../README.md) · [← Previous](rq2-blood-pressure.md) · [Next →](annex.md)

> The code on this page uses the packages and the `wquantile()` helper loaded in the
> [Setup](../README.md#setup) section of the README.

Among U.S. adults do those whose main exercises include mind-body practices (yoga or tai chi) report a different sleep duration than those whose main exercises are other kinds of exercise or no exercise at all, within the same age and sex groups?


``` r
# Mind-body practices, matched by exact level name.
# (A text search for "tai" would also match "Mountain climbing" and "Stair climbing".)
mindbody_levels <- c("Yoga", "Tai Chi", "Pilates")

rq3 <- brfss2013 %>%
  filter(!is.na(sleptim1), sleptim1 <= 24, !is.na(exerany2),
         !is.na(X_ageg5yr), !is.na(sex), !is.na(X_llcpwt)) %>%
  mutate(
    mindbody = case_when(
      exerany2 == "No" ~ "No exercise",
      exract11 %in% mindbody_levels | exract21 %in% mindbody_levels ~ "Mind-body",
      !is.na(exract11) ~ "Other exercise"),   # exercisers who named no activity are dropped
    mindbody  = factor(mindbody, levels = c("Mind-body", "Other exercise", "No exercise")),
    sleep_cat = cut(sleptim1, breaks = c(-Inf, 6, Inf),
                    labels = c("Short (6 h or less)", "7 h or more")),
    # Levels 1-5 of X_ageg5yr are 18-44, 6-9 are 45-64, 10-13 are 65 or older
    age_band  = cut(as.integer(X_ageg5yr), breaks = c(0, 5, 9, 13),
                    labels = c("18-44", "45-64", "65+"))) %>%
  filter(!is.na(mindbody)) %>%
  select(mindbody, sleptim1, sleep_cat, X_ageg5yr, age_band, sex,
         X_educag, X_incomg, X_bmi5cat, X_llcpwt, exract11, exract21)

rq3 %>% count(mindbody)
```

```
##         mindbody      n
## 1      Mind-body   9374
## 2 Other exercise 315522
## 3    No exercise 121378
```


``` r
rq3 %>%
  group_by(mindbody) %>%
  summarise(n            = n(),
            mean_sleep   = weighted.mean(sleptim1, X_llcpwt),
            pct_short    = 100 * weighted.mean(sleptim1 <= 6, X_llcpwt),
            pct_female   = 100 * weighted.mean(sex == "Female", X_llcpwt),
            pct_60plus   = 100 * weighted.mean(as.integer(X_ageg5yr) >= 9, X_llcpwt),
            pct_college  = 100 * weighted.mean(X_educag == "Graduated from college or technical school", X_llcpwt, na.rm = TRUE),
            pct_income50 = 100 * weighted.mean(X_incomg == "$50,000 or more", X_llcpwt, na.rm = TRUE),
            pct_obese    = 100 * weighted.mean(X_bmi5cat == "Obese", X_llcpwt, na.rm = TRUE)) %>%
  knitr::kable(digits = c(0, 0, 2, 1, 1, 1, 1, 1, 1),
    caption = "Table 3.1: Sleep and profile of each exercise group (all ages, both sexes)",
    col.names = c("Group", "n", "Mean sleep", "% short",
                  "% female", "% aged 60+", "% college graduate", "% income $50k+", "% obese"))
```



**Table 3.1: Sleep and profile of each exercise group (all ages, both sexes)**

|Group          |      n| Mean sleep| % short| % female| % aged 60+| % college graduate| % income $50k+| % obese|
|:--------------|------:|----------:|-------:|--------:|----------:|------------------:|--------------:|-------:|
|Mind-body      |   9374|       7.07|    28.8|     82.9|       20.3|               52.6|           60.8|    10.7|
|Other exercise | 315522|       6.99|    34.1|     49.4|       24.8|               29.4|           48.7|    25.8|
|No exercise    | 121378|       6.92|    40.4|     54.8|       32.6|               15.4|           30.2|    37.5|


``` r
rq3 %>%
  count(sex, mindbody, sleep_cat, wt = X_llcpwt) %>%   # n = sum of weights
  group_by(sex, mindbody) %>%
  mutate(share = n / sum(n)) %>%
  ggplot(aes(x = mindbody, y = share, fill = sleep_cat)) +
  geom_col() +
  geom_text(aes(label = scales::percent(share, accuracy = 1)),
            position = position_stack(vjust = 0.5), size = 3) +
  facet_wrap(~ sex) +
  scale_y_continuous(labels = scales::percent) +
  labs(x = "Exercise group", y = "Share of adults (weighted)", fill = "Sleep duration",
       title = "Figure 3.1: Share of short sleepers by exercise group and sex")
```

![plot of chunk rq3-sleep-category-plot](../figures/rq3-sleep-category-plot-1.png)


``` r
rq3 %>%
  group_by(sex, X_ageg5yr, mindbody) %>%
  summarise(pct_short = 100 * weighted.mean(sleptim1 <= 6, X_llcpwt), .groups = "drop") %>%
  ggplot(aes(x = X_ageg5yr, y = pct_short, colour = mindbody, group = mindbody)) +
  geom_point() + geom_line() +
  facet_wrap(~ sex) +
  labs(x = "Age group", y = "% sleeping 6 hours or less", colour = "Exercise group",
       title = "Figure 3.2: % sleeping 6 hours or less by age group, sex and exercise group") +
  theme(axis.text.x = element_text(angle = 90, hjust = 1))
```

![plot of chunk rq3-short-sleep-by-age-plot](../figures/rq3-short-sleep-by-age-plot-1.png)


``` r
# Mind-body vs other exercise only; "No exercise" is kept above as a reference
rq3_age <- rq3 %>%
  filter(mindbody != "No exercise") %>%
  mutate(grp = ifelse(mindbody == "Mind-body", "MB", "Other")) %>%
  group_by(sex, X_ageg5yr, grp) %>%
  summarise(n          = n(),
            pct_short  = 100 * weighted.mean(sleptim1 <= 6, X_llcpwt),
            .groups = "drop") %>%
  pivot_wider(names_from = grp, values_from = c(n, pct_short)) %>%
  mutate(short_diff = pct_short_MB - pct_short_Other)

knitr::kable(rq3_age, digits = c(0, 0, 0, 0, 1, 1, 1),
  caption = "Table 3.2: Short sleep by exercise group, within sex and age groups (mind-body vs other exercise)",
  col.names = c("Sex", "Age group", "n (mind-body)", "n (other)",
                "% short (mind-body)", "% short (other)",
                "Difference in % short (MB − other), points"))
```



**Table 3.2: Short sleep by exercise group, within sex and age groups (mind-body vs other exercise)**

|Sex    |Age group       | n (mind-body)| n (other)| % short (mind-body)| % short (other)| Difference in % short (MB − other), points|
|:------|:---------------|-------------:|---------:|-------------------:|---------------:|------------------------------------------:|
|Male   |Age 18 to 24    |            76|     10157|                33.8|            33.1|                                        0.7|
|Male   |Age 25 to 29    |            69|      7664|                20.7|            40.2|                                      -19.5|
|Male   |Age 30 to 34    |            97|      8290|                37.4|            39.2|                                       -1.7|
|Male   |Age 35 to 39    |            87|      8263|                51.5|            40.3|                                       11.3|
|Male   |Age 40 to 44    |            98|      9496|                35.4|            38.7|                                       -3.4|
|Male   |Age 45 to 49    |           104|     10451|                32.5|            40.4|                                       -7.9|
|Male   |Age 50 to 54    |           123|     13154|                36.5|            38.1|                                       -1.6|
|Male   |Age 55 to 59    |           144|     14508|                31.2|            34.9|                                       -3.7|
|Male   |Age 60 to 64    |           174|     14803|                27.0|            30.7|                                       -3.7|
|Male   |Age 65 to 69    |           113|     13877|                24.4|            26.1|                                       -1.7|
|Male   |Age 70 to 74    |            94|     10292|                20.0|            22.0|                                       -2.0|
|Male   |Age 75 to 79    |            36|      6890|                11.6|            21.7|                                      -10.1|
|Male   |Age 80 or older |            47|      7772|                25.9|            21.5|                                        4.5|
|Female |Age 18 to 24    |           500|      9169|                27.1|            32.5|                                       -5.4|
|Female |Age 25 to 29    |           508|      8233|                30.2|            35.2|                                       -5.0|
|Female |Age 30 to 34    |           564|     10405|                29.1|            35.9|                                       -6.8|
|Female |Age 35 to 39    |           596|     10821|                30.1|            33.9|                                       -3.8|
|Female |Age 40 to 44    |           585|     11812|                24.8|            37.5|                                      -12.6|
|Female |Age 45 to 49    |           659|     13690|                31.5|            35.8|                                       -4.3|
|Female |Age 50 to 54    |           854|     17916|                27.6|            37.1|                                       -9.5|
|Female |Age 55 to 59    |           929|     19695|                23.1|            35.1|                                      -12.0|
|Female |Age 60 to 64    |           904|     20023|                31.2|            30.0|                                        1.2|
|Female |Age 65 to 69    |           828|     18630|                28.7|            27.3|                                        1.4|
|Female |Age 70 to 74    |           558|     14905|                25.7|            26.8|                                       -1.1|
|Female |Age 75 to 79    |           302|     10881|                19.1|            25.9|                                       -6.8|
|Female |Age 80 or older |           325|     13725|                27.1|            25.1|                                        2.0|

``` r
# Average within-age gap for each sex, weighting each age group by its number of mind-body respondents
rq3_sex_gap <- rq3_age %>%
  group_by(sex) %>%
  summarise(short_gap = weighted.mean(short_diff, n_MB),
            n_MB      = sum(n_MB))
```

Within the same age group, women whose main exercises include a mind-body practice are on average 5 percentage points less likely to be short sleepers than other exercisers. For men the gap is -2.8 points. (Each age group is weighted by its number of mind-body respondents.)


``` r
# Wider age bands, so that the men's cells are large enough to read
rq3_band <- rq3 %>%
  filter(mindbody != "No exercise") %>%
  mutate(grp = ifelse(mindbody == "Mind-body", "MB", "Other")) %>%
  group_by(sex, age_band, grp) %>%
  summarise(n = n(), pct_short = 100 * weighted.mean(sleptim1 <= 6, X_llcpwt), .groups = "drop") %>%
  pivot_wider(names_from = grp, values_from = c(n, pct_short)) %>%
  mutate(short_diff = pct_short_MB - pct_short_Other,
         direction  = ifelse(short_diff < 0, "Fewer short sleepers in mind-body",
                                             "More short sleepers in mind-body"))

rq3_band %>%
  ggplot(aes(x = age_band, y = short_diff, fill = direction)) +
  geom_col() +
  geom_hline(yintercept = 0) +
  geom_text(aes(label = paste0("n = ", n_MB),
                vjust = ifelse(short_diff < 0, 1.3, -0.4)), size = 3) +
  facet_wrap(~ sex) +
  scale_y_continuous(expand = expansion(mult = 0.15)) +   # room for the n labels
  labs(x = "Age band", y = "Difference in % short sleep (MB − other), points", fill = NULL,
       caption = "n = number of mind-body respondents in the band",
       title = "Figure 3.3: Short-sleep difference in wider age bands") +
  theme(legend.position = "bottom")
```

![plot of chunk rq3-short-diff-band-plot](../figures/rq3-short-diff-band-plot-1.png)


``` r
# Mind-body minus other-exercise gap, computed inside every combination of `strata`,
# then averaged with each cell weighted by its number of mind-body respondents.
# Cells with fewer than 10 mind-body respondents are dropped (too noisy).
adjusted_gap <- function(data, strata) {
  data %>%
    filter(mindbody != "No exercise") %>%
    mutate(grp = ifelse(mindbody == "Mind-body", "MB", "Other")) %>%
    group_by(across(all_of(strata)), grp) %>%
    summarise(n         = n(),
              pct_short = 100 * weighted.mean(sleptim1 <= 6, X_llcpwt),
              .groups = "drop") %>%
    pivot_wider(names_from = grp, values_from = c(n, pct_short)) %>%
    filter(n_MB >= 10, !is.na(n_Other)) %>%
    summarise(short_gap = weighted.mean(pct_short_MB - pct_short_Other, n_MB),
              n_MB      = sum(n_MB))
}
```


``` r
# How each confounder relates to (a) taking up mind-body practice and (b) short sleep. Women who exercise.
women_ex <- rq3 %>% filter(sex == "Female", mindbody != "No exercise")

bind_rows(
  women_ex %>% filter(!is.na(X_educag)) %>%
    group_by(level = X_educag) %>%
    summarise(n = n(), pct_mindbody = 100 * weighted.mean(mindbody == "Mind-body", X_llcpwt),
              pct_short = 100 * weighted.mean(sleptim1 <= 6, X_llcpwt)) %>%
    mutate(confounder = "Education", level = as.character(level)),
  women_ex %>% filter(!is.na(X_bmi5cat)) %>%
    group_by(level = X_bmi5cat) %>%
    summarise(n = n(), pct_mindbody = 100 * weighted.mean(mindbody == "Mind-body", X_llcpwt),
              pct_short = 100 * weighted.mean(sleptim1 <= 6, X_llcpwt)) %>%
    mutate(confounder = "BMI category", level = as.character(level))) %>%
  select(confounder, level, n, pct_mindbody, pct_short) %>%
  knitr::kable(digits = 1,
    caption = "Table 3.3: Each confounder is linked to both mind-body practice and short sleep (women who exercise)",
    col.names = c("Confounder", "Level", "n", "% whose main exercise is mind-body", "% short sleep"))
```



**Table 3.3: Each confounder is linked to both mind-body practice and short sleep (women who exercise)**

|Confounder   |Level                                      |     n| % whose main exercise is mind-body| % short sleep|
|:------------|:------------------------------------------|-----:|----------------------------------:|-------------:|
|Education    |Did not graduate high school               | 11386|                                0.9|          37.4|
|Education    |Graduated high school                      | 48038|                                2.2|          35.5|
|Education    |Attended college or technical school       | 54643|                                4.6|          34.8|
|Education    |Graduated from college or technical school | 73668|                                8.1|          27.4|
|BMI category |Underweight                                |  3882|                                6.5|          33.3|
|BMI category |Normal weight                              | 73368|                                7.0|          29.5|
|BMI category |Overweight                                 | 55336|                                3.5|          33.6|
|BMI category |Obese                                      | 44064|                                2.1|          39.6|


``` r
# Same rows for every adjustment (women who exercise, education and BMI known),
# so that the changes come from the adjustment and not from different missing values.
women_cc <- women_ex %>% filter(!is.na(X_educag), !is.na(X_bmi5cat))

# The gap exists only below age 65 (Figure 3.3), so each adjustment is done separately
# for women under 65 (age groups 1-9) and 65 or older (10-13).
adjust_all <- function(data) bind_rows(
  "None (crude)"           = adjusted_gap(data, character(0)),
  "Age"                    = adjusted_gap(data, "X_ageg5yr"),
  "Age + education"        = adjusted_gap(data, c("X_ageg5yr", "X_educag")),
  "Age + BMI"              = adjusted_gap(data, c("X_ageg5yr", "X_bmi5cat")),
  "Age + education + BMI"  = adjusted_gap(data, c("X_ageg5yr", "X_educag", "X_bmi5cat")),
  .id = "adjusted_for")

rq3_adj <- bind_rows(
  "Under 65"    = adjust_all(women_cc %>% filter(as.integer(X_ageg5yr) <= 9)),
  "65 or older" = adjust_all(women_cc %>% filter(as.integer(X_ageg5yr) >= 10)),
  .id = "age_group")

knitr::kable(rq3_adj, digits = c(0, 0, 1, 0),
  caption = "Table 3.4: Mind-body minus other exercise (women), compared within strata, by age",
  col.names = c("Age", "Compared within", "% short, points", "Mind-body respondents used"))
```



**Table 3.4: Mind-body minus other exercise (women), compared within strata, by age**

|Age         |Compared within       | % short, points| Mind-body respondents used|
|:-----------|:---------------------|---------------:|--------------------------:|
|Under 65    |None (crude)          |            -6.7|                       5797|
|Under 65    |Age                   |            -6.6|                       5797|
|Under 65    |Age + education       |            -4.4|                       5757|
|Under 65    |Age + BMI             |            -5.0|                       5797|
|Under 65    |Age + education + BMI |            -3.3|                       5660|
|65 or older |None (crude)          |            -0.1|                       1963|
|65 or older |Age                   |            -0.3|                       1963|
|65 or older |Age + education       |             2.2|                       1953|
|65 or older |Age + BMI             |            -0.2|                       1954|
|65 or older |Age + education + BMI |             1.7|                       1857|

### Analysis

**Research question 3:** Among U.S. adults do those whose main exercises include mind-body practices (yoga or tai chi) report a different sleep duration than those whose main exercises are other kinds of exercise or no exercise at all, within the same age and sex groups?

**Variables.** BRFSS asks people who exercise which two activities they spent the most time on in the past month (`exract11` and `exract21`). A respondent is in the **mind-body** group if either answer is Yoga, Tai Chi or Pilates. They are in the **other exercise** group if they exercised but named neither, and in the **no exercise** group if `exerany2` is No. Exercisers who named no activity are left out. `sleptim1` is the self-reported average hours of sleep in a 24-hour period. As in RQ2, 6 hours or less counts as "short sleep". `X_ageg5yr` and `sex` are the stratifiers. `X_educag` and `X_bmi5cat` are the two confounders studied. All means and percentages are weighted with the final weight `X_llcpwt`; counts (n) are not weighted.

The main comparison is **mind-body vs other exercise**. Comparing mind-body practitioners with everyone would mostly measure "active vs inactive". Comparing them with other exercisers isolates the *type* of exercise.

#### Overall picture

Table 3.1 shows that mind-body practitioners report the most sleep (7.07 h), then other exercisers (6.99 h), then non-exercisers (6.92 h). The difference is clearer for short sleep: 28.8% of the mind-body group sleep 6 hours or less, against 34.1% of other exercisers and 40.4% of non-exercisers.

Table 3.1 also shows that the three groups are very different populations. The mind-body group is 82.9% women (49.4% among other exercisers). It is also more educated (52.6% college graduates vs 29.4%), richer (60.8% earn $50k or more vs 48.7%) and leaner (10.7% obese vs 25.8%). The no-exercise group is the opposite on every count: it is older, less educated and 37.5% obese. So its worse sleep cannot be compared with the mind-body group without much more adjustment, and the rest of this section compares exercisers only.

Figure 3.1 shows that among women, the mind-body group has fewer short sleepers (28% vs 33%). The difference in *mean* sleep is small (7.07 h vs 6.99 h in Table 3.1), so the percentage of short sleepers is the clearer measure, and the rest of the analysis uses it. Among men, the mind-body and other-exercise bars are almost identical (33% vs 35%).

#### Within age and sex groups: a women's finding

Figure 3.2 shows the share of short sleepers in each exercise group, within each age group and separately for each sex. Table 3.2 gives the numbers and the differences between mind-body and other exercisers.

* **Women:** in 10 of the 13 age groups, the mind-body line lies below the other-exercise line: mind-body practitioners are less often short sleepers. The gap is largest at 40–44 and 55–59 (about 12 points). At 60–64, 65–69 and 80 or older the mind-body group is 1–2 points *higher*. Figure 3.3 shows the same thing in wider age bands: the gap is about 6.5 points at 18–44 and at 45–64, but almost zero (−0.4 points) at 65 or older. Weighting each age group by its number of mind-body respondents, the average gap is 5.0 points.
* **Men:** the mind-body and other-exercise lines cross repeatedly, and the difference in Table 3.2 changes sign from one age group to the next, from +11.3 to −19.5 points, with no pattern. There are only 36–174 mind-body men per age group. As a rough check, the uncertainty of a proportion near 33% based on 100 people is about $\sqrt{0.33 \times 0.67 / 100} \approx 4.7$ points, so swings of this size are expected from chance alone. For about 600 women per age group it is about 1.9 points, so the women's largest gaps of about 12 points are well above the noise. These figures assume a simple random sample; the survey weights add more uncertainty, so the real noise is larger. Figure 3.3 groups men into three wide age bands (290–545 mind-body men each). The gap is negative in all three bands but small (−1.3 to −4.1 points). On average it is −2.8 points, which is within the noise.

This is the main hidden pattern. The overall gap in Table 3.1 (28.8% vs 34.1%) mixes a clear gap among women with no clear gap among men. The mind-body group is 83% women, so the pooled number is mostly the women's result. **From here on, the analysis uses women only.**

Age is not a confounder here, but it changes the size of the gap. Among women under 65, comparing within age groups barely moves it (from 6.7 to 6.6 points, Table 3.4). Among women 65 or older there is no gap to explain (−0.1 points). So the confounders below are assessed for women under 65, and the 65-or-older rows of Table 3.4 are kept as a reference: no adjustment produces a gap there.

#### Confounder 1: education (socio-economic status)

Income, education, BMI, days of poor mental health (`menthlth`), exercise frequency (`exeroft1`) and session length (`exerhmm1`) were each screened as candidates, by comparing the gap within their levels (screening not shown). Mental health, exercise frequency and session length moved the gap by less than half a point. Their profiles are almost the same in both groups, so they are not confounders here. Education moved it the most, then income, then BMI. Income and education both measure socio-economic status, so education (which is missing less often) is used as the first confounder and BMI as the second.

Education meets both conditions for a confounder (Table 3.3):

1. It is linked to mind-body practice. The share of women exercisers whose main exercise is mind-body rises from 0.9% without a high-school diploma to 8.1% among college graduates.
2. It is linked to sleep. Short sleep falls from 37.4% to 27.4% across the same levels.

So part of the raw gap is "more educated vs less educated". Among women under 65, comparing within age and education together shrinks the gap from 6.6 to 4.4 points (Table 3.4), so education explains about a third of it.

#### Confounder 2: BMI category

BMI also meets both conditions (Table 3.3):

1. The share of mind-body practitioners falls from 7.0% among normal-weight women to 2.1% among obese women.
2. Short sleep rises from 29.5% to 39.6%.

Short sleep follows a U-shape with BMI: lowest at normal weight, higher for underweight women and highest for obese women. Among women under 65, comparing within age and BMI shrinks the gap from 6.6 to 5.0 points, about a quarter.

#### Both confounders together

Comparing within age, education *and* BMI (Table 3.4), the gap among women under 65 falls from 6.6 to **3.3 points**. So about half of the age-adjusted gap is explained by mind-body practitioners being more educated and leaner. The other half remains.

#### Conclusion

Within the same age group, women under 65 whose main exercises include yoga, tai chi or Pilates are about 6.5 percentage points less likely to sleep 6 hours or less than women who do other kinds of exercise. From 65 onwards there is no gap. About half of the gap under 65 comes from education and BMI: mind-body practitioners are more often college graduates and less often obese, and both traits go with less short sleep. A gap of about 3.3 points remains after both are taken into account. Among men there is no clear association, but there are few mind-body men, so a small association cannot be ruled out. Non-exercisers sleep the least, but they differ from exercisers in too many ways for a direct comparison.

These are associations only. BRFSS is observational, so other confounders (stress, job type, having children) may explain the remaining gap. The direction could also be reversed: people who sleep well may have more time or energy for a yoga class. `sleptim1` measures self-reported duration, not sleep quality. Finally, the mind-body group only includes people for whom it is one of their *two main* activities, so occasional practitioners are counted as "other exercise".

* * *


---

[← Back to README](../README.md) · [← Previous](rq2-blood-pressure.md) · [Next →](annex.md)
