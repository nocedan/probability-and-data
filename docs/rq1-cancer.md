# Research question 1: Cancer history and exercise, diet and sleep

[← Back to README](../README.md) · [Next →](rq2-blood-pressure.md)

> The code on this page uses the packages and the `wquantile()` helper loaded in the
> [Setup](../README.md#setup) section of the README.

Do adults with a history of cancer (excluding skin cancer) report different exercise, diet and sleep than adults without, within the same age group?



``` r
brfss2013 %>% ggplot(aes(x=X_ageg5yr)) +
  geom_bar() +
  labs(x="Age group", y="Count", title="Respondants by age group") +
  theme(axis.text.x = element_text(angle=90, hjust=1))
```

![plot of chunk counts-by-age-group](../figures/counts-by-age-group-1.png)


``` r
brfss2013 %>%
  filter(!is.na(chcocncr), !is.na(X_llcpwt)) %>%
  group_by(X_ageg5yr) %>%
  summarise(prop_cancer = weighted.mean(chcocncr == "Yes", X_llcpwt)) %>%
  ggplot(aes(x = X_ageg5yr, y = prop_cancer)) + geom_col() +
  scale_y_continuous(labels=scales::percent) +
  labs(x="Age group", y="Disease rate", title="Cancer by age group") +
  theme(axis.text.x = element_text(angle=90, hjust=1))
```

![plot of chunk disease-occurences-by-age-group](../figures/disease-occurences-by-age-group-1.png)

``` r
brfss2013 %>%
  filter(!is.na(chcocncr), !is.na(X_llcpwt)) %>%
  group_by(X_ageg5yr) %>%
  summarise(prop_cancer = weighted.mean(chcocncr == "Yes", X_llcpwt)) %>%
  summarise(max(prop_cancer))
```

```
## # A tibble: 1 × 1
##   `max(prop_cancer)`
##                <dbl>
## 1              0.215
```


``` r
brfss2013 %>% 
  filter(!is.na(chcocncr), !is.na(exerany2), !is.na(X_ageg5yr), !is.na(X_llcpwt)) %>%
  group_by(X_ageg5yr, exerany2) %>%
  summarise(n=n(), prop_cancer = weighted.mean(chcocncr == "Yes", X_llcpwt), .groups = "drop") %>%
  ggplot(aes(x=X_ageg5yr, y = prop_cancer, fill=exerany2)) +
  geom_col(position="dodge") + 
  scale_y_continuous(labels = scales::percent) +
  labs(x = "Age group", y = "% ever told they had cancer", fill = "Exercise In Past 30 Days",
       title = "Cancer history by Exercise In Past 30 Days, within age groups") +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))
```

![plot of chunk disease-occurences-versus-exercise-by-age-group](../figures/disease-occurences-versus-exercise-by-age-group-1.png)


``` r
brfss2013 %>% 
  filter(!is.na(chcocncr), !is.na(exerany2), !is.na(X_ageg5yr), !is.na(X_llcpwt)) %>%
  group_by(X_ageg5yr, exerany2) %>%
  summarise(prop_cancer = weighted.mean(chcocncr == "Yes", X_llcpwt), .groups = "drop") %>%
  pivot_wider(names_from=exerany2, values_from=prop_cancer) %>%
  mutate(diff = No/Yes) %>%
  ggplot(aes(x=X_ageg5yr, y=diff)) + geom_col() + 
  labs(x= "Age group", y="Ratio of cancer for No/Yes for having exercised in Past 30 Days") + 
  theme(axis.text.x = element_text(angle=90, hjust=1))
```

![plot of chunk disease-occurences-versus-exercise-by-age-group-diff](../figures/disease-occurences-versus-exercise-by-age-group-diff-1.png)



``` r
brfss2013 %>% 
  filter(!is.na(chcocncr), !is.na(X_frutsum), !is.na(X_ageg5yr), !is.na(X_llcpwt)) %>%
  mutate(binned_frutsum=case_when(
    X_frutsum >= 100 ~ "1+ per day",
    X_frutsum < 100 ~ "less then 1 per day")) %>%
  group_by(X_ageg5yr, binned_frutsum) %>%
  summarise(n=n(), prop_cancer = weighted.mean(chcocncr == "Yes", X_llcpwt), .groups = "drop") %>%
  ggplot(aes(x=X_ageg5yr, y = prop_cancer, fill=binned_frutsum)) +
  geom_col(position="dodge") + 
  scale_y_continuous(labels = scales::percent) +
  labs(x = "Age group", y = "% ever told they had cancer", fill = "Fruit intake",
       title = "Cancer history by fruit intake, within age groups") +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))
```

![plot of chunk disease-occurences-versus-fruit-intake-by-age-group](../figures/disease-occurences-versus-fruit-intake-by-age-group-1.png)





``` r
brfss2013 %>%
  filter(!is.na(sleptim1), sleptim1 <= 24, !is.na(chcocncr), !is.na(X_ageg5yr), !is.na(X_llcpwt)) %>%
  group_by(X_ageg5yr, chcocncr) %>%
  summarise(mean_sleep_hours = weighted.mean(sleptim1, X_llcpwt), .groups = "drop") %>%
  pivot_wider(names_from = chcocncr, values_from = mean_sleep_hours) %>%
  mutate(difference = Yes - No, sleeps_more = case_when(
    difference > 0 ~ "Cancer=Yes",
    difference < 0 ~ "Cancer=No",
    TRUE ~ "Equal"
  )) %>%
  knitr::kable(
    caption   = "Mean sleep hours by cancer history, within age groups",
    digits    = 2,
    col.names = c("Age group", "Cancer: Yes", "Cancer: No",
                  "Difference (Yes − No)", "Sleeps more")
  )
```



**Mean sleep hours by cancer history, within age groups**

|Age group       | Cancer: Yes| Cancer: No| Difference (Yes − No)|Sleeps more |
|:---------------|-----------:|----------:|---------------------:|:-----------|
|Age 18 to 24    |        6.82|       7.11|                 -0.29|Cancer=No   |
|Age 25 to 29    |        6.63|       6.89|                 -0.25|Cancer=No   |
|Age 30 to 34    |        6.50|       6.90|                 -0.40|Cancer=No   |
|Age 35 to 39    |        6.60|       6.85|                 -0.25|Cancer=No   |
|Age 40 to 44    |        6.41|       6.82|                 -0.42|Cancer=No   |
|Age 45 to 49    |        6.52|       6.81|                 -0.29|Cancer=No   |
|Age 50 to 54    |        6.78|       6.82|                 -0.03|Cancer=No   |
|Age 55 to 59    |        6.85|       6.88|                 -0.03|Cancer=No   |
|Age 60 to 64    |        6.97|       7.02|                 -0.05|Cancer=No   |
|Age 65 to 69    |        7.20|       7.14|                  0.06|Cancer=Yes  |
|Age 70 to 74    |        7.25|       7.30|                 -0.05|Cancer=No   |
|Age 75 to 79    |        7.35|       7.34|                  0.01|Cancer=Yes  |
|Age 80 or older |        7.47|       7.46|                  0.01|Cancer=Yes  |

``` r
brfss2013 %>%
  filter(!is.na(sleptim1), sleptim1 <= 24, !is.na(chcocncr), !is.na(X_ageg5yr), !is.na(X_llcpwt)) %>%
  group_by(X_ageg5yr, chcocncr) %>%
  summarise(mean_sleep_hours = weighted.mean(sleptim1, X_llcpwt), .groups = "drop") %>%
  pivot_wider(names_from = chcocncr, values_from = mean_sleep_hours) %>%
  mutate(difference = Yes - No, sleeps_more = case_when(
    difference > 0 ~ "Cancer=Yes",
    difference < 0 ~ "Cancer=No",
    TRUE ~ "Equal"
  )) %>%
  ggplot(aes(x = X_ageg5yr, y = difference, fill = sleeps_more)) +
  geom_col() +
  geom_hline(yintercept = 0) +
  labs(x = "Age group", y = "Difference in mean sleep (Yes − No), hours",
       fill = "Sleeps more",
       title = "Sleep difference by cancer history, within age groups") +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))
```

![plot of chunk unnamed-chunk-3](../figures/unnamed-chunk-3-1.png)

### Analysis

**Research question 1:** Do adults with a history of cancer (excluding skin cancer) report different exercise, diet and sleep than adults without, within the same age group?

Cancer history comes from `chcocncr` ("ever told you had any other types of cancer", which excludes skin cancer). Because it asks whether someone was *ever* told, we don't know whether the cancer came before or after the behaviours below. Together with the observational design, this means every result here is an association, not a cause. All rates and means are weighted with the final weight `X_llcpwt`, so they estimate the U.S. adult population; counts are not weighted.

**Age distribution.** The number of respondents per age group (`X_ageg5yr`) rises from about 23,000 at 25–29 to a single peak of about 54,000 at 60–64, then falls -- the distribution is skewed to the left. The first and last groups (18–24 and 80 or older) look higher than their neighbours mainly because they are wider: 18–24 covers 7 years and "80 or older" has no upper limit. 4,730 respondents have no age group recorded.

**Cancer by age.** The share of respondents ever told they had cancer rises steadily with age, from 0.7% at 18–24 to 21.5% at 80 or older. Because cancer depends so strongly on age, the comparisons below are made within each age group.

#### Risk factor: exercise

`exerany2` asks whether the respondent did any physical activity or exercise, other than their regular job, in the past 30 days. In every age group except 65–69, where the two rates are equal (13.8%), respondents who reported no exercise had a higher cancer rate than those who exercised (for example 3.8% vs. 1.9% at 35–39, and 23.0% vs. 21.0% at 80 or older).

The ratio of the two rates (No/Yes) is largest at 35–39 (1.95) and generally falls with age, to about 1.0–1.1 from 65 onwards. In the youngest groups cancer is rare, so the ratios rest on few cases and are noisy. The peak at 35–39 rests on only about 750 respondents with cancer, so the ratio of 1.95 is uncertain and should be checked further before reading much into it. The direction is also open: cancer or its treatment may reduce physical activity, rather than inactivity being linked to cancer.

#### Risk factor: diet

As an example of healthy eating, we use fruit intake. `X_frutsum` is the total number of times per day the respondent ate fruit (stored ×100, so 100 = once per day), split into "1+ per day" and "less than 1 per day". It measures how often, not how much.

Within age groups, the cancer rate is almost the same in both fruit groups. The "1+ per day" group is higher by at most about 1.7 percentage points (at 75–79), within 0.1 points in five age groups, and lower at 70–74 (by 0.8 points). So there is no clear association between fruit intake and cancer history in this data. If anything, it leans towards cancer survivors eating fruit more often, which could reflect diet changes after a diagnosis. (TODO: add a hypothesis test to check whether these small differences are statistically significant.)

#### Risk factor: sleep

`sleptim1` is the self-reported average hours of sleep in a 24-hour period. It measures duration, not quality. As the table "Mean sleep hours by cancer history, within age groups" shows, respondents with a cancer history report less sleep in every age group from 18 to 64. From 65 onwards the two groups sleep about the same: the differences are at most about 4 minutes and change sign from one age group to the next.

The plot "Sleep difference by cancer history, within age groups" shows that the gap is largest among adults under 50 (about 25 minutes less at 40–44 and 24 minutes at 30–34) and becomes small from 50 onwards (2–3 minutes at 50–64). Below age 40, however, there are few respondents with cancer (243 to 749 per age group), and the survey weights add more noise, so the zig-zag between 0.25 and 0.42 hours should not be read age group by age group. From 50 onwards there are thousands of cases per age group. Overall, among younger adults a cancer history goes with noticeably shorter sleep. Possible reasons, such as treatment, pain or stress, are not measured here and could be explored further.




---

[← Back to README](../README.md) · [Next →](rq2-blood-pressure.md)
