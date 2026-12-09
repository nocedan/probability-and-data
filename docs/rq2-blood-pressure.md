# Research question 2: Sleep and high blood pressure

[← Back to README](../README.md) · [← Previous](rq1-cancer.md) · [Next →](rq3-mind-body.md)

> The code on this page uses the packages and the `wquantile()` helper loaded in the
> [Setup](../README.md#setup) section of the README.

Among U.S. adults in 2013, is reported nightly sleep duration associated with having been told they have high blood pressure, and is the association still there within the same age group and BMI category?


``` r
rq2 <- brfss2013 %>%
  select(
    sleptim1,  # sleep duration (hours per 24h)
    X_rfhype5, # ever told high blood pressure (Yes/No)
    X_ageg5yr, # age group (13 five-year groups)
    X_bmi5cat, # BMI category (Underweight, ..., Obese)
    sex,       # extra confounder / breakdown variable
    X_llcpwt   # final survey weight for population estimates
  ) %>%
  filter(!is.na(sleptim1), sleptim1 <= 24, !is.na(X_rfhype5), !is.na(X_llcpwt))
```


``` r
rq2 %>%
  filter(!is.na(X_ageg5yr)) %>%
  group_by(X_ageg5yr, X_rfhype5) %>%
  summarise(mean_sleep = weighted.mean(sleptim1, X_llcpwt), .groups = "drop") %>%
  ggplot(aes(x = X_ageg5yr, y = mean_sleep, colour = X_rfhype5, group = X_rfhype5)) +
  geom_point() +
  geom_line() +
  labs(x = "Age group", y = "Mean sleep hours (weighted)",
       colour = "High blood pressure",
       title = "Figure 2.1: Mean sleep hours by age group and high blood pressure") +
  theme(axis.text.x = element_text(angle = 90, hjust = 1))
```

![plot of chunk rq2-sleep-by-age-plot](../figures/rq2-sleep-by-age-plot-1.png)


``` r
rq2 %>%
  filter(!is.na(X_ageg5yr)) %>%
  group_by(X_ageg5yr, X_rfhype5) %>%
  summarise(pct_short = 100 * weighted.mean(sleptim1 <= 6, X_llcpwt), .groups = "drop") %>%
  ggplot(aes(x = X_ageg5yr, y = pct_short, colour = X_rfhype5, group = X_rfhype5)) +
  geom_point() + geom_line() +
  labs(x = "Age group", y = "% sleeping 6 hours or less",
       colour = "High blood pressure",
       title = "Figure 2.2: % sleeping 6 hours or less by age group and high blood pressure") +
  theme(axis.text.x = element_text(angle = 90, hjust = 1))
```

![plot of chunk rq2-short-sleep-by-age-plot](../figures/rq2-short-sleep-by-age-plot-1.png)


``` r
rq2_age <- rq2 %>%
  filter(!is.na(X_ageg5yr)) %>%
  group_by(X_ageg5yr, X_rfhype5) %>%
  summarise(mean_sleep = weighted.mean(sleptim1, X_llcpwt),
            pct_short  = 100 * weighted.mean(sleptim1 <= 6, X_llcpwt),
            .groups = "drop") %>%
  pivot_wider(names_from = X_rfhype5, values_from = c(mean_sleep, pct_short)) %>%
  mutate(sleep_diff = mean_sleep_No - mean_sleep_Yes,
         short_diff = pct_short_Yes - pct_short_No) %>%
  select(X_ageg5yr, mean_sleep_No, mean_sleep_Yes, sleep_diff,
         pct_short_No, pct_short_Yes, short_diff)

knitr::kable(rq2_age, digits = 2,
  caption = "Table 2.1: Sleep by high blood pressure, within age groups",
  col.names = c("Age group", "Mean sleep (No)", "Mean sleep (Yes)", "Difference (No − Yes), h",
                "% short (No)", "% short (Yes)", "Difference (Yes − No), points"))
```



**Table 2.1: Sleep by high blood pressure, within age groups**

|Age group       | Mean sleep (No)| Mean sleep (Yes)| Difference (No − Yes), h| % short (No)| % short (Yes)| Difference (Yes − No), points|
|:---------------|---------------:|----------------:|------------------------:|------------:|-------------:|-----------------------------:|
|Age 18 to 24    |            7.12|             6.89|                     0.23|        32.42|         41.15|                          8.73|
|Age 25 to 29    |            6.92|             6.61|                     0.30|        37.38|         48.11|                         10.73|
|Age 30 to 34    |            6.94|             6.58|                     0.37|        36.78|         49.15|                         12.37|
|Age 35 to 39    |            6.88|             6.65|                     0.24|        37.11|         46.63|                          9.53|
|Age 40 to 44    |            6.86|             6.65|                     0.21|        37.27|         46.84|                          9.57|
|Age 45 to 49    |            6.85|             6.68|                     0.17|        37.75|         46.45|                          8.70|
|Age 50 to 54    |            6.88|             6.70|                     0.17|        36.92|         44.89|                          7.97|
|Age 55 to 59    |            6.93|             6.80|                     0.13|        34.46|         41.46|                          7.00|
|Age 60 to 64    |            7.05|             6.98|                     0.07|        30.68|         36.54|                          5.85|
|Age 65 to 69    |            7.19|             7.12|                     0.08|        26.60|         32.28|                          5.67|
|Age 70 to 74    |            7.28|             7.30|                    -0.03|        25.02|         27.24|                          2.22|
|Age 75 to 79    |            7.33|             7.34|                    -0.01|        24.54|         26.78|                          2.25|
|Age 80 or older |            7.54|             7.42|                     0.12|        21.81|         26.82|                          5.00|

Averaged over the 13 age groups, people with high blood pressure sleep 0.16 hours less and are 7.4 percentage points more likely to sleep 6 hours or less.


``` r
rq2 %>%
  filter(!is.na(X_bmi5cat)) %>%
  group_by(X_bmi5cat, X_rfhype5) %>%
  summarise(n = n(),
            mean_sleep = weighted.mean(sleptim1, X_llcpwt),
            pct_short  = 100 * weighted.mean(sleptim1 <= 6, X_llcpwt),
            .groups = "drop") %>%
  pivot_wider(names_from = X_rfhype5, values_from = c(n, mean_sleep, pct_short)) %>%
  mutate(sleep_diff = mean_sleep_No - mean_sleep_Yes,
         short_diff = pct_short_Yes - pct_short_No) %>%
  select(X_bmi5cat, n_No, n_Yes, mean_sleep_No, mean_sleep_Yes, sleep_diff,
         pct_short_No, pct_short_Yes, short_diff) %>%
  knitr::kable(digits = 2,
    caption = "Table 2.2: Sleep by high blood pressure, within BMI categories (all ages combined)",
    col.names = c("BMI category", "n (No)", "n (Yes)", "Mean sleep (No)", "Mean sleep (Yes)",
                  "Difference (No − Yes), h", "% short (No)", "% short (Yes)",
                  "Difference (Yes − No), points"))
```



**Table 2.2: Sleep by high blood pressure, within BMI categories (all ages combined)**

|BMI category  | n (No)| n (Yes)| Mean sleep (No)| Mean sleep (Yes)| Difference (No − Yes), h| % short (No)| % short (Yes)| Difference (Yes − No), points|
|:-------------|------:|-------:|---------------:|----------------:|------------------------:|------------:|-------------:|-----------------------------:|
|Underweight   |   5984|    2035|            7.02|             6.88|                     0.13|        35.33|         44.12|                          8.78|
|Normal weight | 110821|   41736|            7.05|             7.02|                     0.03|        31.47|         34.65|                          3.17|
|Overweight    |  96788|   67975|            6.96|             6.98|                    -0.02|        35.08|         36.14|                          1.06|
|Obese         |  58889|   73687|            6.85|             6.89|                    -0.04|        40.68|         41.26|                          0.58|


``` r
rq2 %>%
  filter(!is.na(X_bmi5cat)) %>%
  group_by(X_bmi5cat, X_rfhype5) %>%
  summarise(pct_short = 100 * weighted.mean(sleptim1 <= 6, X_llcpwt), .groups = "drop") %>%
  ggplot(aes(x = X_bmi5cat, y = pct_short, colour = X_rfhype5, group = X_rfhype5)) +
  geom_point() + geom_line() +
  labs(x = "BMI category", y = "% sleeping 6 hours or less",
       colour = "High blood pressure",
       title = "Figure 2.3: % sleeping 6 hours or less by BMI category and high blood pressure") +
  theme(axis.text.x = element_text(angle = 90, hjust = 1))
```

![plot of chunk rq2-short-sleep-by-bmi-plot](../figures/rq2-short-sleep-by-bmi-plot-1.png)


``` r
under_normal <- rq2 %>%
  filter(!is.na(X_ageg5yr), X_bmi5cat %in% c("Underweight", "Normal weight")) %>%
  group_by(X_ageg5yr, X_rfhype5) %>%
  summarise(n = n(), pct_short = 100 * weighted.mean(sleptim1 <= 6, X_llcpwt), .groups = "drop") %>%
  pivot_wider(names_from = X_rfhype5, values_from = c(n, pct_short)) %>%
  mutate(diff_pct = pct_short_Yes - pct_short_No)

knitr::kable(under_normal, digits = 1,
  caption = "Table 2.3: % sleeping 6 hours or less by high blood pressure, underweight and normal-weight adults, within age groups",
  col.names = c("Age group", "n (No)", "n (Yes)", "% short (No)", "% short (Yes)", "Difference (Yes − No), points"))
```



**Table 2.3: % sleeping 6 hours or less by high blood pressure, underweight and normal-weight adults, within age groups**

|Age group       | n (No)| n (Yes)| % short (No)| % short (Yes)| Difference (Yes − No), points|
|:---------------|------:|-------:|------------:|-------------:|-----------------------------:|
|Age 18 to 24    |  13919|     640|         30.9|          37.5|                           6.6|
|Age 25 to 29    |   8622|     578|         34.0|          44.3|                          10.3|
|Age 30 to 34    |   8902|     638|         32.7|          48.2|                          15.5|
|Age 35 to 39    |   8353|     695|         31.6|          45.1|                          13.5|
|Age 40 to 44    |   8531|     976|         35.1|          45.3|                          10.2|
|Age 45 to 49    |   9154|    1515|         34.2|          48.5|                          14.3|
|Age 50 to 54    |  10986|    2652|         34.9|          43.5|                           8.5|
|Age 55 to 59    |  11082|    3792|         32.7|          41.3|                           8.6|
|Age 60 to 64    |  10125|    4803|         29.5|          34.7|                           5.2|
|Age 65 to 69    |   8242|    5591|         25.5|          31.2|                           5.7|
|Age 70 to 74    |   6165|    5805|         24.9|          27.6|                           2.7|
|Age 75 to 79    |   4637|    5424|         24.1|          26.1|                           2.1|
|Age 80 or older |   7224|   10272|         21.5|          25.8|                           4.3|

Averaged over the age groups, the gap in Table 2.3 is 8.3 percentage points.


``` r
rq2 %>%
  group_by(X_rfhype5) %>%
  summarise(n = n(),
            mean_sleep   = weighted.mean(sleptim1, X_llcpwt),
            pct_short    = 100 * weighted.mean(sleptim1 <= 6, X_llcpwt),
            pct_60plus   = 100 * weighted.mean(as.integer(X_ageg5yr) >= 9, X_llcpwt, na.rm = TRUE)) %>%
  knitr::kable(digits = 2,
    caption = "Table 2.4: Overall sleep and age profile by high blood pressure (all ages combined)",
    col.names = c("High blood pressure", "n", "Mean sleep", "% short", "% aged 60+"))
```



**Table 2.4: Overall sleep and age profile by high blood pressure (all ages combined)**

|High blood pressure |      n| Mean sleep| % short| % aged 60+|
|:-------------------|------:|----------:|-------:|----------:|
|No                  | 288265|       6.99|   34.52|      15.52|
|Yes                 | 194868|       6.95|   38.03|      48.73|


``` r
# Level 9 of X_ageg5yr is "Age 60 to 64", so levels 9-13 are 60 or older
brfss2013 %>%
  filter(!is.na(sleptim1), sleptim1 <= 24, !is.na(X_ageg5yr), !is.na(X_llcpwt)) %>%
  mutate(age60 = ifelse(as.integer(X_ageg5yr) >= 9, "60+", "18-59")) %>%
  group_by(age60) %>%
  summarise(n         = n(),
            mean      = weighted.mean(sleptim1, X_llcpwt),
            median    = wquantile(sleptim1, X_llcpwt, 0.5),
            pct_short = 100 * weighted.mean(sleptim1 <= 6, X_llcpwt),
            pct_7plus = 100 * weighted.mean(sleptim1 >= 7, X_llcpwt)) %>%
  knitr::kable(digits = 2,
    caption = "Table 2.5: Sleep by age, 18–59 vs 60 or older (all respondents)",
    col.names = c("Age", "n", "Mean sleep", "Median sleep",
                  "% short (≤ 6 h)", "% 7 h or more"))
```



**Table 2.5: Sleep by age, 18–59 vs 60 or older (all respondents)**

|Age   |      n| Mean sleep| Median sleep| % short (≤ 6 h)| % 7 h or more|
|:-----|------:|----------:|------------:|---------------:|-------------:|
|18-59 | 270283|       6.89|            7|           37.97|         62.03|
|60+   | 209712|       7.21|            7|           29.15|         70.85|

### Analysis

**Research question 2:** Among U.S. adults in 2013, is reported nightly sleep duration associated with having been told they have high blood pressure, and is the association still there within the same age group and BMI category?

**Variables.** `sleptim1` is the self-reported average hours of sleep in a 24-hour period. It measures duration, not quality. `X_rfhype5` records whether the respondent was ever told by a health professional that they have high blood pressure. `X_ageg5yr` (13 age groups) and `X_bmi5cat` (4 BMI categories) are used to compare people within the same age or BMI group. The American Academy of Sleep Medicine and the Sleep Research Society recommended in 2015 that adults sleep at least 7 hours per night, so we call 6 hours or less "short sleep". All means and percentages are weighted with the final weight `X_llcpwt`, so they estimate the U.S. adult population; counts (n) are not weighted.

#### Sleep and high blood pressure within age groups

Figure 2.1 shows that, in nearly every age group, people with high blood pressure report less sleep on average. The gap is largest among younger adults and shrinks with age. At 70–79 the two groups sleep about the same (high blood pressure 0.01–0.03 hours *more*). The gap is small compared with the spread of sleep within each group (sleep is reported in whole hours, and the median is 7 hours both under and over 60, Table 2.5), but outside 70–79 its direction never changes, so the association is systematic.

Figure 2.2 shows the pattern more clearly for short sleep: in every age group, a higher share of people with high blood pressure sleep 6 hours or less. The gap narrows from about age 60.

Table 2.1 gives the numbers behind both figures. On average across age groups, people with high blood pressure sleep about 0.16 hours (about 10 minutes) less and are about 7.4 percentage points more likely to be short sleepers. Between ages 18 and 44 the gaps are about 0.21–0.37 hours and 9–12 points. From 65 onwards they fall to under 0.13 hours and about 2–6 points.

#### Sleep and high blood pressure within BMI categories

Table 2.2 compares the two groups within BMI categories, with all ages combined. Here the differences in mean sleep are tiny. Among underweight and normal-weight adults, people with high blood pressure sleep 0.13 and 0.03 hours less. Among overweight and obese adults the difference is slightly reversed (0.02–0.04 hours *more* sleep with high blood pressure). These comparisons are not made within age groups, so they are pulled towards zero by age (see the next subsection).

The short-sleep gap points the same way in every BMI category, but its size depends on BMI (Table 2.2 and Figure 2.3). It is 8.8 points for underweight adults (the least precise figure, since only about 2,000 underweight respondents have high blood pressure) and 3.2 points for normal-weight adults, but only 1.1 and 0.6 points for overweight and obese adults. So the association between high blood pressure and short sleep is weaker among overweight and obese people.

To check the underweight and normal-weight result without the age effect, Table 2.3 compares them within age groups. The short-sleep gap averages about 8.3 percentage points, and it is largest between ages 25 and 49 (10–15 points).

#### Age as a confounder

When the age groups are combined, the mean-sleep gap almost disappears: the high blood pressure group sleeps 6.95 hours and the other group 6.99 hours (Table 2.4), a difference of 0.04 hours against 0.16 hours on average within age groups. Age is a confounder here, because it is linked to both variables being compared:

1. Within nearly every age group, people with high blood pressure sleep less (Table 2.1).
2. Age is linked to high blood pressure: 49% of the high blood pressure group is 60 or older, against 16% of the others (Table 2.4).
3. Age is also linked to sleep: people aged 60 or older sleep 7.21 hours on average, against 6.89 hours for those aged 18–59 (Table 2.5).
4. So the high blood pressure group contains many more older people, who sleep longer. When all ages are combined, this offsets most of the within-age gap.

The overall comparison therefore partly measures "older vs younger" rather than "high blood pressure vs not". That is why this analysis compares people within age groups. The short-sleep gap is also smaller overall (38.0% vs 34.5%, 3.5 points) than within age groups (7.4 points).

#### Conclusion

Within the same age group, adults who were told they have high blood pressure report slightly shorter sleep (in every age group except 70–79) and are more often short sleepers (in every age group). The gap is largest among younger adults. The association holds among underweight and normal-weight adults, and is weaker among overweight and obese adults. BRFSS is an observational survey, so this is an association only: we cannot tell whether short sleep raises blood pressure, high blood pressure (or its treatment) affects sleep, or a third factor drives both.


---

[← Back to README](../README.md) · [← Previous](rq1-cancer.md) · [Next →](rq3-mind-body.md)
