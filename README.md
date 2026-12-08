# Exploring the BRFSS 2013 data

Data analysis project for *Introduction to Probability and Data with R* (Duke University, Coursera).
It uses the 2013 Behavioral Risk Factor Surveillance System (BRFSS) survey to explore three research questions:

1. Do adults with a history of cancer report different exercise, diet and sleep?
2. Is sleep duration associated with high blood pressure, within age and BMI groups?
3. Do adults whose main exercise is a mind-body practice (yoga, tai chi, Pilates) sleep differently?

> This README is generated from [`intro_data_prob_project.rmd`](intro_data_prob_project.rmd) by
> [`make-readme.R`](make-readme.R). Edit the Rmd and rerun the script rather than editing this file.
>
> **Data:** `brfss2013.RData` is not included in this repository. It is provided by the course;
> place it next to the Rmd before knitting.


## Setup

### Load packages


``` r
library(ggplot2)
library(dplyr)
library(tidyr)

# Weighted quantile: the value below which a share p of the total weight lies
wquantile <- function(x, w, p) {
  o  <- order(x)
  cw <- cumsum(w[o]) / sum(w)
  x[o][which(cw >= p)[1]]
}
```

## Part 1: Data

### Load data


``` r
load("brfss2013.RData")
```


### The Behavioral Risk Factor Surveillance System (BRFSS) - 2013

The Behavioral Risk Factor Surveillance System (BRFSS) is a collaborative project between all of the states in the United States (US) and participating US territories and the Centers for Disease Control and Prevention (CDC). The BRFSS is administered and supported by CDC's Population Health Surveillance Branch, under the Division of Population Health at the National Center for Chronic Disease Prevention and Health Promotion. **BRFSS is an ongoing surveillance system designed to measure behavioral risk factors for the non-institutionalized adult population (18 years of age and older) residing in the US.** The BRFSS was initiated in 1984, with 15 states collecting surveillance data on risk behaviors through monthly telephone interviews. Over time, the number of states participating in the survey increased; by 2001, 50 states, the District of Columbia, Puerto Rico, Guam, and the US Virgin Islands were participating in the BRFSS. Today, all 50 states, the District of Columbia, Puerto Rico, and Guam collect data annually and American Samoa, Federated States of Micronesia, and Palau collect survey data over a limited point- in-time (usually one to three months). In this document, the term “state” is used to refer to all areas participating in BRFSS, including the District of Columbia, Guam, and the Commonwealth of Puerto Rico.

**The BRFSS objective is to collect uniform, state-specific data on preventive health practices and risk behaviors that are linked to chronic diseases, injuries, and preventable infectious diseases that affect the adult population.** Factors assessed by the BRFSS in 2013 include tobacco use, HIV/AIDS knowledge and prevention, exercise, immunization, health status, healthy days — health-related quality of life, health care access, inadequate sleep, hypertension awareness, cholesterol awareness, chronic health conditions, alcohol consumption, fruits and vegetables consumption, arthritis burden, and seatbelt use. 


### Sampling, generalization and causal inference

The sample is a stratified random sample. Each state is sampled separately, and within each state telephone numbers are divided into strata (_ststr) and randomly selected at different rates. For landlines there is a second stage, where one adult is randomly chosen from the adults in the household.

**Since 2011, BRFSS conducts both landline telephone- and cellular telephone-based surveys. In conducting the BRFSS landline telephone survey, interviewers collect data from a randomly selected adult in a household. In conducting the cellular telephone version of the BRFSS questionnaire, interviewers collect data from an adult who participates by using a cellular telephone and resides in a private residence or college housing.**

Because people are selected at random, the results can be generalized to the non-institutionalized adult population of the US, as long as the final weight (_llcpwt) is used. The weight corrects for unequal chances of selection and adjusts the sample to match the population's age, sex, race, education and other characteristics.

In 2013, additional question sets were included as optional modules to provide a measure for several childhood health and wellness indicators, including asthma prevalence for people aged 17 years or younger.

#### Generalization

Because people are selected at random, results can be generalized to non-institutionalized US adults, with these caveats:

**Coverage:** people without a phone, and people living in institutions (nursing homes, prisons, military bases), are left out.

**Non-response:** people who refuse or can't be reached may differ systematically from those who answer. For example, very sick people or people who work long hours may be under-represented.

**Self-report bias:** everything is reported by the respondent, including weight, height, drinking and exercise. Expect recall errors and answers shaded toward what sounds acceptable.

**Weighting:** Weighting is described as **"a blanket adjustment for noncoverage and nonresponse"**. Raw, unweighted averages may not represent the population.The section warns that an unweighted analysis assumes noncoverage and nonresponse are the same in every group of the population.
It also says weighting is meant to reduce bias from unequal chances of being selected, and that raking and weight trimming reduce error in the estimates

<question>
Quando se fala de bias, como isso afeta os resultados a seguir?
Qualquer análise feita sem a utilização dos pesos irá carregar possíveis diferenças em taxas de resposta e cobertura para diferentes grupos da população. Quando considerados os pesos, somente o efeito de Self-report bias poderão influenciar na acurácia dos resultados.
</question>

#### Causality

No causal conclusions are possible. BRFSS is an observational survey.

So any relationship you find, for example between exercise and general health, or smoking and COPD, is an association only. It can be explained by:

Confounding: a third factor such as income, age or education drives both variables.
Reverse causation: poor health may cause less exercise, rather than the other way around.


* * *
#### Data Description

Complete description of the data columns are at this [page](https://d3c33hcgiwev3.cloudfront.net/_e34476fda339107329fc316d1f98e042_brfss_codebook.html?Expires=1796143081&Signature=kG4d8STLok7Ytd0T6v1c7~Lw4ORyw7ClfRYC2Fkrb3sELdGTnlqzzJaoDxiAS7MjNX0MhqFbkJiszSz-ETMvxg31DXQ2eGb3rZa72cJIAzStNzxyjdJmM0tu58bsuUo44HQke6D5xDf0410H4oxHw8~OyZIzClvJ6ekDZXs9wQI_&Key-Pair-Id=APKAJLTNE6QMUY6HBC5A).

## Part 2: Research questions

**Research quesion 1:** Do adults with a history of cancer (excluding skin cancer) report different exercise, diet and sleep than adults without, within the same age group?

**Research quesion 2:** Among U.S. adults in 2013, is reported nightly sleep duration associated with having been told they have high blood pressure, and is the association still there within the same age group and BMI category?

**Research quesion 3:** Among U.S. adults do those whose main exercises include mind-body practices (yoga or tai chi) report a different sleep duration than those whose main exercises are other kinds of exercise or no exercise at all, within the same age and sex groups?


* * *

## Part 3: Exploratory data analysis


**Research quesion 1:**

Do adults with a history of cancer (excluding skin cancer) report different exercise, diet and sleep than adults without, within the same age group?



``` r
brfss2013 %>% ggplot(aes(x=X_ageg5yr)) +
  geom_bar() +
  labs(x="Age group", y="Count", title="Respondants by age group") +
  theme(axis.text.x = element_text(angle=90, hjust=1))
```

![plot of chunk counts-by-age-group](figures/counts-by-age-group-1.png)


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

![plot of chunk disease-occurences-by-age-group](figures/disease-occurences-by-age-group-1.png)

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

![plot of chunk disease-occurences-versus-exercise-by-age-group](figures/disease-occurences-versus-exercise-by-age-group-1.png)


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

![plot of chunk disease-occurences-versus-exercise-by-age-group-diff](figures/disease-occurences-versus-exercise-by-age-group-diff-1.png)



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

![plot of chunk disease-occurences-versus-fruit-intake-by-age-group](figures/disease-occurences-versus-fruit-intake-by-age-group-1.png)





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

![plot of chunk unnamed-chunk-3](figures/unnamed-chunk-3-1.png)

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



**Research quesion 2:**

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

![plot of chunk rq2-sleep-by-age-plot](figures/rq2-sleep-by-age-plot-1.png)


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

![plot of chunk rq2-short-sleep-by-age-plot](figures/rq2-short-sleep-by-age-plot-1.png)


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

![plot of chunk rq2-short-sleep-by-bmi-plot](figures/rq2-short-sleep-by-bmi-plot-1.png)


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

**Research question 3:**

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

![plot of chunk rq3-sleep-category-plot](figures/rq3-sleep-category-plot-1.png)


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

![plot of chunk rq3-short-sleep-by-age-plot](figures/rq3-short-sleep-by-age-plot-1.png)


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

![plot of chunk rq3-short-diff-band-plot](figures/rq3-short-diff-band-plot-1.png)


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

## Annex: Number of records by interview date and by state

### Records by interview year and month

`iyear` and `imonth` are the year and month of the interview. Although this is the 2013 survey, some interviews took place in January–March 2014, so both years appear.


``` r
brfss2013 %>%
  filter(!is.na(iyear), !is.na(imonth)) %>%
  count(iyear, imonth) %>%
  mutate(year_month = factor(paste(iyear, imonth, sep = "-"),
                             levels = paste(iyear, imonth, sep = "-"))) %>%
  ggplot(aes(x = year_month, y = n, fill = iyear)) +
  geom_col() +
  scale_y_continuous(labels = scales::comma) +
  labs(x = "Interview year-month", y = "Number of rows", fill = "Year",
       title = "Number of records by interview year and month") +
  theme(axis.text.x = element_text(angle = 90, hjust = 1, vjust = 0.5))
```

![plot of chunk annex-rows-by-year-month](figures/annex-rows-by-year-month-1.png)

### Records by state

`X_state` is the state FIPS code, stored as the state name. Two rows carry invalid codes ("0" and "80") and are kept here so that every row is counted.


``` r
brfss2013 %>%
  filter(!is.na(X_state)) %>%
  count(X_state) %>%
  ggplot(aes(x = reorder(X_state, n), y = n)) +
  geom_col() +
  coord_flip() +
  scale_y_continuous(labels = scales::comma) +
  labs(x = "State", y = "Number of rows",
       title = "Number of records by state") +
  theme(axis.text.y = element_text(size = 7))
```

![plot of chunk annex-rows-by-state](figures/annex-rows-by-state-1.png)
