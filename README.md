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

### Dataset notes
Categorical values are factors in the R workspace. All missing values are coded NA in the R Workspace.

Many variables, such as age, race, education, as well as variables that measure counts of events (drinks, times eating fruit, etc.) have alternate versions in the Calculated Variables section of the dataset. Review this section prior to choosing variables for analysis.



``` r
# Keep plausible sleep values (0-24 h) and rows that have a final weight.
# In the R file, _llcpwt is called X_llcpwt.
dados <- brfss2013 %>%
  filter(!is.na(sleptim1), sleptim1 <= 24, !is.na(X_llcpwt))

# Unweighted mean (describes the sample) vs weighted mean (estimates the population)
dados %>%
  summarise(n_respondents  = n(),
            unweighted_mean = mean(sleptim1),
            weighted_mean   = sum(X_llcpwt * sleptim1) / sum(X_llcpwt))
```

```
##   n_respondents unweighted_mean weighted_mean
## 1        484383        7.051001      6.975377
```


``` r
weighted.mean(dados$sleptim1, w = dados$X_llcpwt)
```

```
## [1] 6.975377
```


``` r
dados %>%
  group_by(sex) %>%
  summarise(n_respondents  = n(),
            unweighted_mean = mean(sleptim1),
            weighted_mean   = sum(X_llcpwt * sleptim1) / sum(X_llcpwt))
```

```
## # A tibble: 3 × 4
##   sex    n_respondents unweighted_mean weighted_mean
##   <fct>          <int>           <dbl>         <dbl>
## 1 Male          198908            7.03          6.95
## 2 Female        285474            7.06          7.00
## 3 <NA>               1            8             8
```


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
  filter(!is.na(chcocncr)) %>%
  group_by(X_ageg5yr) %>%
  summarise(prop_cancer = mean(chcocncr=="Yes")) %>%
  ggplot(aes(x = X_ageg5yr, y = prop_cancer)) + geom_col() +
  scale_y_continuous(labels=scales::percent) +
  labs(x="Age group", y="Disease rate", title="Cancer by age group") +
  theme(axis.text.x = element_text(angle=90, hjust=1))
```

![plot of chunk disease-occurences-by-age-group](figures/disease-occurences-by-age-group-1.png)

``` r
brfss2013 %>%
  filter(!is.na(chcocncr)) %>%
  group_by(X_ageg5yr) %>%
  summarise(prop_cancer = mean(chcocncr=="Yes")) %>%
  summarise(max(prop_cancer))
```

```
## # A tibble: 1 × 1
##   `max(prop_cancer)`
##                <dbl>
## 1              0.216
```


``` r
brfss2013 %>% 
  filter(!is.na(chcocncr), !is.na(exerany2), !is.na(X_ageg5yr)) %>%
  group_by(X_ageg5yr, exerany2) %>%
  summarise(n=n(), prop_cancer = mean(chcocncr == "Yes"), .groups = "drop") %>%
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
  filter(!is.na(chcocncr), !is.na(exerany2), !is.na(X_ageg5yr)) %>%
  group_by(X_ageg5yr, exerany2) %>%
  summarise(prop_cancer = mean(chcocncr == "Yes"), .groups = "drop") %>%
  pivot_wider(names_from=exerany2, values_from=prop_cancer) %>%
  mutate(diff = No/Yes) %>%
  ggplot(aes(x=X_ageg5yr, y=diff)) + geom_col() + 
  labs(x= "Age group", y="Ratio of cancer for No/Yes for having exercised in Past 30 Days") + 
  theme(axis.text.x = element_text(angle=90, hjust=1))
```

![plot of chunk disease-occurences-versus-exercise-by-age-group-diff](figures/disease-occurences-versus-exercise-by-age-group-diff-1.png)



``` r
brfss2013 %>% 
  filter(!is.na(chcocncr), !is.na(X_frutsum), !is.na(X_ageg5yr)) %>%
  mutate(binned_frutsum=case_when(
    X_frutsum >= 100 ~ "1+ per day",
    X_frutsum < 100 ~ "less then 1 per day")) %>%
  group_by(X_ageg5yr, binned_frutsum) %>%
  summarise(n=n(), prop_cancer = mean(chcocncr == "Yes"), .groups = "drop") %>%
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
  filter(!is.na(sleptim1), sleptim1 <= 24, !is.na(chcocncr), !is.na(X_ageg5yr)) %>%
  group_by(X_ageg5yr, chcocncr) %>%
  summarise(mean_sleep_hours = mean(sleptim1), .groups = "drop") %>%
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
|Age 18 to 24    |        7.02|       7.12|                 -0.10|Cancer=No   |
|Age 25 to 29    |        6.46|       6.94|                 -0.47|Cancer=No   |
|Age 30 to 34    |        6.51|       6.87|                 -0.35|Cancer=No   |
|Age 35 to 39    |        6.45|       6.87|                 -0.42|Cancer=No   |
|Age 40 to 44    |        6.59|       6.86|                 -0.27|Cancer=No   |
|Age 45 to 49    |        6.62|       6.85|                 -0.22|Cancer=No   |
|Age 50 to 54    |        6.69|       6.87|                 -0.18|Cancer=No   |
|Age 55 to 59    |        6.85|       6.92|                 -0.07|Cancer=No   |
|Age 60 to 64    |        7.00|       7.06|                 -0.05|Cancer=No   |
|Age 65 to 69    |        7.21|       7.20|                  0.01|Cancer=Yes  |
|Age 70 to 74    |        7.30|       7.29|                  0.01|Cancer=Yes  |
|Age 75 to 79    |        7.34|       7.33|                  0.02|Cancer=Yes  |
|Age 80 or older |        7.47|       7.49|                 -0.02|Cancer=No   |

``` r
brfss2013 %>%
  filter(!is.na(sleptim1), sleptim1 <= 24, !is.na(chcocncr), !is.na(X_ageg5yr)) %>%
  group_by(X_ageg5yr, chcocncr) %>%
  summarise(mean_sleep_hours = mean(sleptim1), .groups = "drop") %>%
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

Cancer history comes from `chcocncr` ("ever told you had any other types of cancer", which excludes skin cancer). Because it asks whether someone was *ever* told, we don't know whether the cancer came before or after the behaviours below. Together with the observational design, this means every result here is an association, not a cause.

**Age distribution.** The number of respondents per age group (`X_ageg5yr`) rises from about 23,000 at 25–29 to a single peak of about 54,000 at 60–64, then falls -- the distribution is skewed to the left. The first and last groups (18–24 and 80 or older) look higher than their neighbours mainly because they are wider: 18–24 covers 7 years and "80 or older" has no upper limit. 4,730 respondents have no age group recorded.

**Cancer by age.** The share of respondents ever told they had cancer rises steadily with age, from 0.9% at 18–24 to 21.6% at 80 or older. Because cancer depends so strongly on age, the comparisons below are made within each age group.

#### Risk factor: exercise

`exerany2` asks whether the respondent did any physical activity or exercise, other than their regular job, in the past 30 days. In every age group, respondents who reported no exercise had a higher cancer rate than those who exercised (for example 3.8% vs. 2.4% at 35–39, and 22.2% vs. 21.4% at 80 or older).

The ratio of the two rates (No/Yes) is largest at 35–39 (1.58) and generally falls with age, down to 1.04 at 75 and older. In the youngest groups cancer is rare, so the ratios rest on few cases and are noisy. The peak at 35–39 should be checked further before reading much into it. The direction is also open: cancer or its treatment may reduce physical activity, rather than inactivity being linked to cancer.

#### Risk factor: diet

As an example of healthy eating, we use fruit intake. `X_frutsum` is the total number of times per day the respondent ate fruit (stored ×100, so 100 = once per day), split into "1+ per day" and "less than 1 per day". It measures how often, not how much.

Within age groups, the cancer rate is almost the same in both fruit groups. The "1+ per day" group is higher by at most about 1 percentage point, equal in three age groups, and slightly lower at 70–74. So there is no clear association between fruit intake and cancer history in this data. If anything, it leans towards cancer survivors eating fruit more often, which could reflect diet changes after a diagnosis. (TODO: add a hypothesis test to check whether these small differences are statistically significant.)

#### Risk factor: sleep

`sleptim1` is the self-reported average hours of sleep in a 24-hour period. It measures duration, not quality. As the table "Mean sleep hours by cancer history, within age groups" shows, respondents with a cancer history report less sleep in every age group from 18 to 64. From 65 to 79 the two groups sleep about the same (the cancer group about 1 minute more), and at 80 or older the cancer group again sleeps slightly less.

The plot "Sleep difference by cancer history, within age groups" shows that the gap is largest among younger adults (about 28 minutes less at 25–29) and shrinks with age (about 3 minutes at 60–64). So among younger adults, a cancer history goes with noticeably shorter sleep. Possible reasons, such as treatment, pain or stress, are not measured here and could be explored further.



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
  filter(!is.na(sleptim1), sleptim1 <= 24, !is.na(X_rfhype5))
```


``` r
dodge <- position_dodge(width = 0.4)
rq2 %>%
  filter(!is.na(X_ageg5yr)) %>%
  group_by(X_ageg5yr, X_rfhype5) %>%
  summarise(mean_sleep = mean(sleptim1),
            q1 = quantile(sleptim1, 0.25),
            q3 = quantile(sleptim1, 0.75),
            .groups = "drop") %>%
  ggplot(aes(x = X_ageg5yr, y = mean_sleep, colour = X_rfhype5, group = X_rfhype5)) +
  geom_errorbar(aes(ymin = q1, ymax = q3), width = 0.2, position = dodge) +
  geom_point(position = dodge) +
  geom_line(position = dodge) +
  labs(x = "Age group", y = "Mean sleep hours",
       colour = "High blood pressure",
       caption = "Bars show the interquartile range (25th–75th percentile)",
       title = "Figure 2.1: Mean sleep hours by age group and high blood pressure") +
  theme(axis.text.x = element_text(angle = 90, hjust = 1))
```

![plot of chunk rq2-sleep-by-age-plot](figures/rq2-sleep-by-age-plot-1.png)


``` r
rq2 %>%
  filter(!is.na(X_ageg5yr)) %>%
  group_by(X_ageg5yr, X_rfhype5) %>%
  summarise(pct_short = 100 * mean(sleptim1 <= 6), .groups = "drop") %>%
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
  summarise(mean_sleep = mean(sleptim1),
            pct_short  = 100 * mean(sleptim1 <= 6),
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
|Age 18 to 24    |            7.14|             6.85|                     0.28|        31.42|         42.38|                         10.96|
|Age 25 to 29    |            6.96|             6.65|                     0.31|        35.39|         47.50|                         12.10|
|Age 30 to 34    |            6.90|             6.58|                     0.32|        36.60|         47.96|                         11.36|
|Age 35 to 39    |            6.90|             6.63|                     0.27|        35.76|         47.38|                         11.62|
|Age 40 to 44    |            6.91|             6.66|                     0.25|        34.82|         46.26|                         11.44|
|Age 45 to 49    |            6.89|             6.69|                     0.20|        35.44|         44.97|                          9.53|
|Age 50 to 54    |            6.92|             6.76|                     0.16|        34.92|         42.86|                          7.94|
|Age 55 to 59    |            6.96|             6.84|                     0.12|        32.83|         40.00|                          7.17|
|Age 60 to 64    |            7.10|             7.01|                     0.09|        28.58|         34.90|                          6.32|
|Age 65 to 69    |            7.24|             7.17|                     0.06|        24.96|         29.99|                          5.02|
|Age 70 to 74    |            7.32|             7.28|                     0.04|        23.36|         27.43|                          4.07|
|Age 75 to 79    |            7.36|             7.32|                     0.04|        23.93|         27.04|                          3.11|
|Age 80 or older |            7.57|             7.44|                     0.13|        21.38|         25.82|                          4.43|

Averaged over the 13 age groups, people with high blood pressure sleep 0.18 hours less and are 8.1 percentage points more likely to sleep 6 hours or less.


``` r
rq2 %>%
  filter(!is.na(X_bmi5cat)) %>%
  group_by(X_bmi5cat, X_rfhype5) %>%
  summarise(n = n(),
            mean_sleep = mean(sleptim1),
            pct_short  = 100 * mean(sleptim1 <= 6),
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
|Underweight   |   5984|    2035|            7.08|             7.10|                    -0.02|        33.36|         37.54|                          4.19|
|Normal weight | 110821|   41736|            7.11|             7.14|                    -0.04|        28.81|         31.00|                          2.20|
|Overweight    |  96788|   67975|            7.03|             7.10|                    -0.07|        31.71|         32.00|                          0.29|
|Obese         |  58889|   73687|            6.92|             6.98|                    -0.06|        37.64|         37.98|                          0.34|


``` r
rq2 %>%
  filter(!is.na(X_bmi5cat)) %>%
  group_by(X_bmi5cat, X_rfhype5) %>%
  summarise(pct_short = 100 * mean(sleptim1 <= 6), .groups = "drop") %>%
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
  summarise(n = n(), pct_short = 100 * mean(sleptim1 <= 6), .groups = "drop") %>%
  pivot_wider(names_from = X_rfhype5, values_from = c(n, pct_short)) %>%
  mutate(diff_pct = pct_short_Yes - pct_short_No)

knitr::kable(under_normal, digits = 1,
  caption = "Table 2.3: % sleeping 6 hours or less by high blood pressure, underweight and normal-weight adults, within age groups",
  col.names = c("Age group", "n (No)", "n (Yes)", "% short (No)", "% short (Yes)", "Difference (Yes − No), points"))
```



**Table 2.3: % sleeping 6 hours or less by high blood pressure, underweight and normal-weight adults, within age groups**

|Age group       | n (No)| n (Yes)| % short (No)| % short (Yes)| Difference (Yes − No), points|
|:---------------|------:|-------:|------------:|-------------:|-----------------------------:|
|Age 18 to 24    |  13919|     640|         29.6|          37.8|                           8.3|
|Age 25 to 29    |   8622|     578|         32.3|          44.8|                          12.5|
|Age 30 to 34    |   8902|     638|         32.7|          46.2|                          13.5|
|Age 35 to 39    |   8353|     695|         30.6|          42.7|                          12.1|
|Age 40 to 44    |   8531|     976|         31.3|          42.4|                          11.2|
|Age 45 to 49    |   9154|    1515|         31.3|          46.9|                          15.6|
|Age 50 to 54    |  10986|    2652|         32.5|          43.7|                          11.2|
|Age 55 to 59    |  11082|    3792|         31.3|          39.2|                           7.8|
|Age 60 to 64    |  10125|    4803|         27.0|          33.0|                           6.0|
|Age 65 to 69    |   8242|    5591|         24.3|          27.7|                           3.4|
|Age 70 to 74    |   6165|    5805|         23.1|          27.1|                           4.0|
|Age 75 to 79    |   4637|    5424|         23.6|          26.3|                           2.6|
|Age 80 or older |   7224|   10272|         20.8|          25.2|                           4.4|

Averaged over the age groups, the gap in Table 2.3 is 8.7 percentage points.


``` r
rq2 %>%
  group_by(X_rfhype5) %>%
  summarise(n = n(),
            mean_sleep   = mean(sleptim1),
            w_mean_sleep = weighted.mean(sleptim1, X_llcpwt, na.rm = TRUE),
            pct_short    = 100 * mean(sleptim1 <= 6),
            pct_60plus   = 100 * mean(as.integer(X_ageg5yr) >= 9, na.rm = TRUE)) %>%
  knitr::kable(digits = 2,
    caption = "Table 2.4: Overall sleep and age profile by high blood pressure (all ages combined)",
    col.names = c("High blood pressure", "n", "Mean sleep", "Weighted mean sleep",
                  "% short", "% aged 60+"))
```



**Table 2.4: Overall sleep and age profile by high blood pressure (all ages combined)**

|High blood pressure |      n| Mean sleep| Weighted mean sleep| % short| % aged 60+|
|:-------------------|------:|----------:|-------------------:|-------:|----------:|
|No                  | 288265|       7.05|                6.99|   31.73|      29.83|
|Yes                 | 194868|       7.06|                6.95|   34.30|      64.12|


``` r
# Level 9 of X_ageg5yr is "Age 60 to 64", so levels 9-13 are 60 or older
brfss2013 %>%
  filter(!is.na(sleptim1), sleptim1 <= 24, !is.na(X_ageg5yr), !is.na(X_llcpwt)) %>%
  mutate(age60 = ifelse(as.integer(X_ageg5yr) >= 9, "60+", "18-59")) %>%
  group_by(age60) %>%
  summarise(n         = n(),
            mean      = mean(sleptim1),
            w_mean    = weighted.mean(sleptim1, X_llcpwt),
            median    = median(sleptim1),
            pct_short = 100 * mean(sleptim1 <= 6),
            pct_7plus = 100 * mean(sleptim1 >= 7)) %>%
  knitr::kable(digits = 2,
    caption = "Table 2.5: Sleep by age, 18–59 vs 60 or older (all respondents)",
    col.names = c("Age", "n", "Mean sleep", "Weighted mean sleep", "Median sleep",
                  "% short (≤ 6 h)", "% 7 h or more"))
```



**Table 2.5: Sleep by age, 18–59 vs 60 or older (all respondents)**

|Age   |      n| Mean sleep| Weighted mean sleep| Median sleep| % short (≤ 6 h)| % 7 h or more|
|:-----|------:|----------:|-------------------:|------------:|---------------:|-------------:|
|18-59 | 270283|       6.90|                6.89|            7|           36.83|         63.17|
|60+   | 209712|       7.25|                7.21|            7|           27.55|         72.45|

### Analysis

**Research question 2:** Among U.S. adults in 2013, is reported nightly sleep duration associated with having been told they have high blood pressure, and is the association still there within the same age group and BMI category?

**Variables.** `sleptim1` is the self-reported average hours of sleep in a 24-hour period. It measures duration, not quality. `X_rfhype5` records whether the respondent was ever told by a health professional that they have high blood pressure. `X_ageg5yr` (13 age groups) and `X_bmi5cat` (4 BMI categories) are used to compare people within the same age or BMI group. The American Academy of Sleep Medicine and the Sleep Research Society recommended in 2015 that adults sleep at least 7 hours per night, so we call 6 hours or less "short sleep". All results are unweighted, except where a weighted mean is shown.

#### Sleep and high blood pressure within age groups

Figure 2.1 shows that, in every age group, people with high blood pressure report less sleep on average. The gap is largest among younger adults and shrinks with age. It is small compared with the spread of sleep within each group (the interquartile ranges overlap heavily), but its direction never changes, so the association is systematic.

Figure 2.2 shows the same pattern for short sleep: in every age group, a higher share of people with high blood pressure sleep 6 hours or less. The gap narrows from about age 60.

Table 2.1 gives the numbers behind both figures. On average across age groups, people with high blood pressure sleep about 0.18 hours (about 10 minutes) less and are about 8 percentage points more likely to be short sleepers. Between ages 18 and 44 the gaps are about 0.25–0.32 hours and 11–12 points. From 65 onwards they fall to under 0.15 hours and about 3–5 points.

#### Sleep and high blood pressure within BMI categories

Table 2.2 compares the two groups within BMI categories, with all ages combined. Here the differences in mean sleep are tiny, and slightly reversed: people with high blood pressure report a few minutes *more* sleep. This reversal is explained by age (see the next subsection), because these comparisons are not made within age groups.

The short-sleep gap still points the same way, but its size depends on BMI (Table 2.2 and Figure 2.3). It is 4.2 points for underweight and 2.2 points for normal-weight adults, but only about 0.3 points for overweight and obese adults. So the association between high blood pressure and short sleep is weaker among overweight and obese people.

To check the underweight and normal-weight result without the age effect, Table 2.3 compares them within age groups. The short-sleep gap averages about 8.7 percentage points, and it is largest between ages 25 and 54.

#### Why the overall comparison is misleading: age as a confounder

When the age groups are combined, the mean-sleep result reverses: the high blood pressure group sleeps 7.06 hours and the other group 7.05 hours (Table 2.4). This is an example of **Simpson's paradox**: a relationship that holds inside every subgroup disappears or reverses when the subgroups are combined. It happens when a third variable (a confounder) is linked to both variables being compared.

Here the confounder is age:

1. Within every age group, people with high blood pressure sleep less (Table 2.1).
2. Age is linked to high blood pressure: 64% of the high blood pressure group is 60 or older, against 30% of the others (Table 2.4).
3. Age is also linked to sleep: people aged 60 or older sleep 7.25 hours on average, against 6.90 hours for those aged 18–59 (Table 2.5).
4. So the high blood pressure group is mostly older people who sleep longer. When all ages are combined, this offsets the within-age gap.

The overall comparison therefore partly measures "older vs younger" rather than "high blood pressure vs not". That is why this analysis compares people within age groups. The short-sleep rate does not reverse overall (34.3% vs 31.7%). Neither does the weighted mean (6.95 vs 6.99 hours), because the survey weights reduce the share of older respondents to match the population.

#### Conclusion

Within the same age group, adults who were told they have high blood pressure report slightly shorter sleep and are more often short sleepers. The gap is largest among younger adults. The association holds among underweight and normal-weight adults, and is weaker among overweight and obese adults. BRFSS is an observational survey, so this is an association only: we cannot tell whether short sleep raises blood pressure, high blood pressure (or its treatment) affects sleep, or a third factor drives both.

**Research question 3:**

Among U.S. adults do those whose main exercises include mind-body practices (yoga or tai chi) report a different sleep duration than those whose main exercises are other kinds of exercise or no exercise at all, within the same age and sex groups?


``` r
# Mind-body practices, matched by exact level name.
# (A text search for "tai" would also match "Mountain climbing" and "Stair climbing".)
mindbody_levels <- c("Yoga", "Tai Chi", "Pilates")

rq3 <- brfss2013 %>%
  filter(!is.na(sleptim1), sleptim1 <= 24, !is.na(exerany2),
         !is.na(X_ageg5yr), !is.na(sex)) %>%
  mutate(
    mindbody = case_when(
      exerany2 == "No" ~ "No exercise",
      exract11 %in% mindbody_levels | exract21 %in% mindbody_levels ~ "Mind-body",
      !is.na(exract11) ~ "Other exercise"),   # exercisers who named no activity are dropped
    mindbody  = factor(mindbody, levels = c("Mind-body", "Other exercise", "No exercise")),
    sleep_cat = cut(sleptim1, breaks = c(-Inf, 6, 8, Inf),
                    labels = c("Short (6 h or less)", "Recommended (7-8 h)", "Long (9 h or more)")),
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
            mean_sleep   = mean(sleptim1),
            pct_short    = 100 * mean(sleptim1 <= 6),
            pct_long     = 100 * mean(sleptim1 >= 9),
            pct_female   = 100 * mean(sex == "Female"),
            pct_60plus   = 100 * mean(as.integer(X_ageg5yr) >= 9),
            pct_college  = 100 * mean(X_educag == "Graduated from college or technical school", na.rm = TRUE),
            pct_income50 = 100 * mean(X_incomg == "$50,000 or more", na.rm = TRUE),
            pct_obese    = 100 * mean(X_bmi5cat == "Obese", na.rm = TRUE)) %>%
  knitr::kable(digits = c(0, 0, 2, 1, 1, 1, 1, 1, 1, 1),
    caption = "Table 3.1: Sleep and profile of each exercise group (all ages, both sexes)",
    col.names = c("Group", "n", "Mean sleep", "% short", "% long",
                  "% female", "% aged 60+", "% college graduate", "% income $50k+", "% obese"))
```



**Table 3.1: Sleep and profile of each exercise group (all ages, both sexes)**

|Group          |      n| Mean sleep| % short| % long| % female| % aged 60+| % college graduate| % income $50k+| % obese|
|:--------------|------:|----------:|-------:|------:|--------:|----------:|------------------:|--------------:|-------:|
|Mind-body      |   9374|       7.15|    25.3|    7.2|     86.5|       36.1|               63.4|           61.5|    12.0|
|Other exercise | 315522|       7.07|    30.8|    7.8|     57.0|       41.8|               39.9|           48.5|    26.2|
|No exercise    | 121378|       7.00|    38.2|   11.0|     62.3|       50.5|               22.0|           29.8|    38.5|


``` r
rq3 %>%
  count(sex, mindbody, sleep_cat) %>%
  group_by(sex, mindbody) %>%
  mutate(share = n / sum(n)) %>%
  ggplot(aes(x = mindbody, y = share, fill = sleep_cat)) +
  geom_col() +
  geom_text(aes(label = scales::percent(share, accuracy = 1)),
            position = position_stack(vjust = 0.5), size = 3) +
  facet_wrap(~ sex) +
  scale_y_continuous(labels = scales::percent) +
  labs(x = "Exercise group", y = "Share of respondents", fill = "Sleep duration",
       title = "Figure 3.1: Sleep duration category by exercise group and sex")
```

![plot of chunk rq3-sleep-category-plot](figures/rq3-sleep-category-plot-1.png)


``` r
rq3 %>%
  group_by(sex, X_ageg5yr, mindbody) %>%
  summarise(pct_short = 100 * mean(sleptim1 <= 6), .groups = "drop") %>%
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
            mean_sleep = mean(sleptim1),
            pct_short  = 100 * mean(sleptim1 <= 6),
            .groups = "drop") %>%
  pivot_wider(names_from = grp, values_from = c(n, mean_sleep, pct_short)) %>%
  mutate(sleep_diff_min = 60 * (mean_sleep_MB - mean_sleep_Other),
         short_diff     = pct_short_MB - pct_short_Other)

knitr::kable(rq3_age, digits = c(0, 0, 0, 0, 2, 2, 1, 1, 1, 1),
  caption = "Table 3.2: Sleep by exercise group, within sex and age groups (mind-body vs other exercise)",
  col.names = c("Sex", "Age group", "n (mind-body)", "n (other)", "Mean sleep (mind-body)",
                "Mean sleep (other)", "% short (mind-body)", "% short (other)",
                "Difference in mean sleep (MB − other), min", "Difference in % short (MB − other), points"))
```



**Table 3.2: Sleep by exercise group, within sex and age groups (mind-body vs other exercise)**

|Sex    |Age group       | n (mind-body)| n (other)| Mean sleep (mind-body)| Mean sleep (other)| % short (mind-body)| % short (other)| Difference in mean sleep (MB − other), min| Difference in % short (MB − other), points|
|:------|:---------------|-------------:|---------:|----------------------:|------------------:|-------------------:|---------------:|------------------------------------------:|------------------------------------------:|
|Male   |Age 18 to 24    |            76|     10157|                   7.07|               7.08|                35.5|            31.7|                                       -0.9|                                        3.8|
|Male   |Age 25 to 29    |            69|      7664|                   6.90|               6.86|                27.5|            37.1|                                        2.2|                                       -9.6|
|Male   |Age 30 to 34    |            97|      8290|                   6.77|               6.79|                38.1|            38.7|                                       -0.9|                                       -0.6|
|Male   |Age 35 to 39    |            87|      8263|                   6.74|               6.78|                39.1|            38.8|                                       -2.7|                                        0.3|
|Male   |Age 40 to 44    |            98|      9496|                   6.96|               6.80|                35.7|            38.1|                                        9.5|                                       -2.4|
|Male   |Age 45 to 49    |           104|     10451|                   6.98|               6.82|                30.8|            37.5|                                        9.8|                                       -6.8|
|Male   |Age 50 to 54    |           123|     13154|                   6.87|               6.87|                33.3|            35.6|                                        0.1|                                       -2.3|
|Male   |Age 55 to 59    |           144|     14508|                   6.92|               6.94|                32.6|            33.3|                                       -1.4|                                       -0.7|
|Male   |Age 60 to 64    |           174|     14803|                   7.01|               7.09|                29.3|            28.6|                                       -4.9|                                        0.7|
|Male   |Age 65 to 69    |           113|     13877|                   7.01|               7.25|                27.4|            24.3|                                      -14.6|                                        3.1|
|Male   |Age 70 to 74    |            94|     10292|                   7.28|               7.38|                24.5|            21.4|                                       -6.0|                                        3.1|
|Male   |Age 75 to 79    |            36|      6890|                   7.33|               7.45|                16.7|            20.8|                                       -6.7|                                       -4.1|
|Male   |Age 80 or older |            47|      7772|                   7.51|               7.59|                17.0|            19.6|                                       -4.5|                                       -2.6|
|Female |Age 18 to 24    |           500|      9169|                   7.13|               7.13|                29.8|            31.4|                                       -0.2|                                       -1.6|
|Female |Age 25 to 29    |           508|      8233|                   7.15|               7.02|                28.0|            33.9|                                        7.5|                                       -6.0|
|Female |Age 30 to 34    |           564|     10405|                   6.99|               6.96|                31.6|            35.0|                                        2.0|                                       -3.5|
|Female |Age 35 to 39    |           596|     10821|                   7.11|               6.94|                24.7|            34.5|                                       10.0|                                       -9.8|
|Female |Age 40 to 44    |           585|     11812|                   7.13|               6.94|                24.8|            33.7|                                       11.6|                                       -8.9|
|Female |Age 45 to 49    |           659|     13690|                   7.12|               6.93|                25.3|            34.1|                                       11.6|                                       -8.8|
|Female |Age 50 to 54    |           854|     17916|                   7.10|               6.91|                26.5|            34.7|                                       11.3|                                       -8.2|
|Female |Age 55 to 59    |           929|     19695|                   7.12|               6.96|                24.1|            33.2|                                        9.6|                                       -9.1|
|Female |Age 60 to 64    |           904|     20023|                   7.20|               7.09|                22.7|            28.9|                                        6.6|                                       -6.3|
|Female |Age 65 to 69    |           828|     18630|                   7.28|               7.21|                21.5|            25.9|                                        4.1|                                       -4.4|
|Female |Age 70 to 74    |           558|     14905|                   7.36|               7.26|                17.9|            25.3|                                        5.9|                                       -7.3|
|Female |Age 75 to 79    |           302|     10881|                   7.36|               7.28|                17.5|            25.8|                                        4.4|                                       -8.2|
|Female |Age 80 or older |           325|     13725|                   7.46|               7.41|                20.6|            23.9|                                        3.2|                                       -3.2|

``` r
# Average within-age gap for each sex, weighting each age group by its number of mind-body respondents
rq3_sex_gap <- rq3_age %>%
  group_by(sex) %>%
  summarise(short_gap = weighted.mean(short_diff, n_MB),
            sleep_gap = weighted.mean(sleep_diff_min, n_MB),
            n_MB      = sum(n_MB))
```

Within the same age group, women whose main exercises include a mind-body practice are on average 6.8 percentage points less likely to be short sleepers and sleep 7.2 minutes more than other exercisers. For men the gaps are -1 points and -1.6 minutes. (Each age group is weighted by its number of mind-body respondents.)


``` r
# Wider age bands, so that the men's cells are large enough to read
rq3_band <- rq3 %>%
  filter(mindbody != "No exercise") %>%
  mutate(grp = ifelse(mindbody == "Mind-body", "MB", "Other")) %>%
  group_by(sex, age_band, grp) %>%
  summarise(n = n(), pct_short = 100 * mean(sleptim1 <= 6), .groups = "drop") %>%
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
              pct_short = 100 * mean(sleptim1 <= 6),
              pct_long  = 100 * mean(sleptim1 >= 9),
              mean_min  = 60 * mean(sleptim1),
              .groups = "drop") %>%
    pivot_wider(names_from = grp, values_from = c(n, pct_short, pct_long, mean_min)) %>%
    filter(n_MB >= 10, !is.na(n_Other)) %>%
    summarise(short_gap = weighted.mean(pct_short_MB - pct_short_Other, n_MB),
              long_gap  = weighted.mean(pct_long_MB  - pct_long_Other,  n_MB),
              sleep_gap = weighted.mean(mean_min_MB  - mean_min_Other,  n_MB),
              n_MB      = sum(n_MB))
}
```


``` r
# How each confounder relates to (a) taking up mind-body practice and (b) short sleep. Women who exercise.
women_ex <- rq3 %>% filter(sex == "Female", mindbody != "No exercise")

bind_rows(
  women_ex %>% filter(!is.na(X_educag)) %>%
    group_by(level = X_educag) %>%
    summarise(n = n(), pct_mindbody = 100 * mean(mindbody == "Mind-body"),
              pct_short = 100 * mean(sleptim1 <= 6)) %>%
    mutate(confounder = "Education", level = as.character(level)),
  women_ex %>% filter(!is.na(X_bmi5cat)) %>%
    group_by(level = X_bmi5cat) %>%
    summarise(n = n(), pct_mindbody = 100 * mean(mindbody == "Mind-body"),
              pct_short = 100 * mean(sleptim1 <= 6)) %>%
    mutate(confounder = "BMI category", level = as.character(level))) %>%
  select(confounder, level, n, pct_mindbody, pct_short) %>%
  knitr::kable(digits = 1,
    caption = "Table 3.3: Each confounder is linked to both mind-body practice and short sleep (women who exercise)",
    col.names = c("Confounder", "Level", "n", "% whose main exercise is mind-body", "% short sleep"))
```



**Table 3.3: Each confounder is linked to both mind-body practice and short sleep (women who exercise)**

|Confounder   |Level                                      |     n| % whose main exercise is mind-body| % short sleep|
|:------------|:------------------------------------------|-----:|----------------------------------:|-------------:|
|Education    |Did not graduate high school               | 11386|                                0.8|          38.4|
|Education    |Graduated high school                      | 48038|                                1.8|          33.3|
|Education    |Attended college or technical school       | 54643|                                3.7|          32.2|
|Education    |Graduated from college or technical school | 73668|                                7.0|          25.6|
|BMI category |Underweight                                |  3882|                                6.3|          31.4|
|BMI category |Normal weight                              | 73368|                                6.4|          27.1|
|BMI category |Overweight                                 | 55336|                                3.5|          30.0|
|BMI category |Obese                                      | 44064|                                2.0|          36.1|


``` r
# Same rows for every adjustment (women who exercise, education and BMI known),
# so that the changes come from the adjustment and not from different missing values.
women_cc <- women_ex %>% filter(!is.na(X_educag), !is.na(X_bmi5cat))

rq3_adj <- bind_rows(
  "None (crude)"           = adjusted_gap(women_cc, character(0)),
  "Age"                    = adjusted_gap(women_cc, "X_ageg5yr"),
  "Age + education"        = adjusted_gap(women_cc, c("X_ageg5yr", "X_educag")),
  "Age + BMI"              = adjusted_gap(women_cc, c("X_ageg5yr", "X_bmi5cat")),
  "Age + education + BMI"  = adjusted_gap(women_cc, c("X_ageg5yr", "X_educag", "X_bmi5cat")),
  .id = "adjusted_for")

knitr::kable(rq3_adj, digits = c(0, 1, 1, 1, 0),
  caption = "Table 3.4: Mind-body minus other exercise (women), compared within strata",
  col.names = c("Compared within", "% short, points", "% long, points",
                "Mean sleep, minutes", "Mind-body respondents used"))
```



**Table 3.4: Mind-body minus other exercise (women), compared within strata**

|Compared within       | % short, points| % long, points| Mean sleep, minutes| Mind-body respondents used|
|:---------------------|---------------:|--------------:|-------------------:|--------------------------:|
|None (crude)          |            -6.2|           -0.8|                 5.6|                       7760|
|Age                   |            -6.9|           -0.4|                 7.3|                       7760|
|Age + education       |            -4.5|            0.1|                 5.4|                       7710|
|Age + BMI             |            -5.3|           -0.2|                 5.8|                       7751|
|Age + education + BMI |            -3.5|            0.3|                 4.5|                       7517|

### Analysis

**Research question 3:** Among U.S. adults do those whose main exercises include mind-body practices (yoga or tai chi) report a different sleep duration than those whose main exercises are other kinds of exercise or no exercise at all, within the same age and sex groups?

**Variables.** BRFSS asks people who exercise which two activities they spent the most time on in the past month (`exract11` and `exract21`). A respondent is in the **mind-body** group if either answer is Yoga, Tai Chi or Pilates. They are in the **other exercise** group if they exercised but named neither, and in the **no exercise** group if `exerany2` is No. Exercisers who named no activity are left out. `sleptim1` is the self-reported average hours of sleep in a 24-hour period. As in RQ2, 6 hours or less counts as "short sleep" and 9 hours or more as "long sleep". `X_ageg5yr` and `sex` are the stratifiers. `X_educag` and `X_bmi5cat` are the two confounders studied. All results are unweighted.

The main comparison is **mind-body vs other exercise**. Comparing mind-body practitioners with everyone would mostly measure "active vs inactive". Comparing them with other exercisers isolates the *type* of exercise.

#### Overall picture

Table 3.1 shows that mind-body practitioners report the most sleep (7.15 h), then other exercisers (7.07 h), then non-exercisers (7.00 h). The difference is clearer for short sleep: 25.3% of the mind-body group sleep 6 hours or less, against 30.8% of other exercisers and 38.2% of non-exercisers.

Table 3.1 also shows that the three groups are very different populations. The mind-body group is 86.5% women (57.0% among other exercisers). It is also more educated (63.4% college graduates vs 39.9%), richer (61.5% earn $50k or more vs 48.5%) and leaner (12.0% obese vs 26.2%). The no-exercise group is the opposite on every count: it is older, less educated and 38.5% obese. So its worse sleep cannot be compared with the mind-body group without much more adjustment, and the rest of this section compares exercisers only.

Figure 3.1 shows where the difference comes from. Among women, the mind-body group has fewer short sleepers (24% vs 31%) and slightly fewer long sleepers (7% vs 8%), so more of it is in the recommended 7–8 hours (68% vs 61%). The sleep distribution is narrower, not just shifted. This is why the difference in *mean* sleep is small (a few minutes): fewer short sleepers raise the mean, and fewer long sleepers lower it. The percentage of short sleepers is the clearer measure, and the rest of the analysis uses it. Among men, the mind-body and other-exercise bars are almost identical.

#### Within age and sex groups: a women's finding

Figure 3.2 shows the share of short sleepers in each exercise group, within each age group and separately for each sex. Table 3.2 gives the numbers and the differences between mind-body and other exercisers.

* **Women:** in all 13 age groups, the mind-body line lies below the other-exercise line: mind-body practitioners are less often short sleepers. The gap is smallest at 18–24 (1.6 points) and largest from 35 to 59 (8–10 points), where they also sleep 10–12 minutes more on average. Weighting each age group by its number of mind-body respondents, the average gap is 6.8 points and 7.2 minutes.
* **Men:** the mind-body and other-exercise lines cross repeatedly, and the difference in Table 3.2 changes sign from one age group to the next, from +3.8 to −9.6 points, with no pattern. There are only 36–174 mind-body men per age group. As a rough check, the uncertainty of a proportion near 33% based on 100 people is about $\sqrt{0.33 \times 0.67 / 100} \approx 4.7$ points, so swings of this size are expected from chance alone. For about 600 women per age group it is about 1.9 points, so the women's gaps of 8–10 points are well above the noise. Figure 3.3 groups men into three wide age bands (290–545 mind-body men each). The gap stays within about ±2 points and changes sign at 65+. On average it is −1.0 points and −1.6 minutes, which is essentially zero.

This is the main hidden pattern. The overall gap in Table 3.1 (25.3% vs 30.8%) mixes a clear gap among women with no gap among men. The mind-body group is 87% women, so the pooled number is mostly the women's result. **From here on, the analysis uses women only.**

Age does not explain the women's gap. Table 3.4 shows that comparing within age groups slightly *widens* it, from 6.2 to 6.9 points. Mind-body women are somewhat younger, and younger adults sleep less (Table 2.5), so the crude comparison partly hides the gap.

#### Confounder 1: education (socio-economic status)

Income, education, BMI, days of poor mental health (`menthlth`), exercise frequency (`exeroft1`) and session length (`exerhmm1`) were each screened as candidates, by comparing the gap within their levels (screening not shown). Mental health, exercise frequency and session length moved the gap by less than half a point. Their profiles are almost the same in both groups, so they are not confounders here. Education moved it the most, then income, then BMI. Income and education both measure socio-economic status, so education (which is missing less often) is used as the first confounder and BMI as the second.

Education meets both conditions for a confounder (Table 3.3):

1. It is linked to mind-body practice. The share of women exercisers whose main exercise is mind-body rises from 0.8% without a high-school diploma to 7.0% among college graduates.
2. It is linked to sleep. Short sleep falls from 38.4% to 25.6% across the same levels.

So part of the raw gap is "more educated vs less educated". Comparing within age and education together shrinks the gap from 6.9 to 4.5 points (Table 3.4), so education explains about a third of it.

#### Confounder 2: BMI category

BMI also meets both conditions (Table 3.3):

1. The share of mind-body practitioners falls from 6.4% among normal-weight women to 2.0% among obese women.
2. Short sleep rises from 27.1% to 36.1%.

Short sleep follows a U-shape with BMI: lowest at normal weight, higher for underweight women and highest for obese women. Comparing within age and BMI shrinks the gap from 6.9 to 5.3 points, about a quarter.

#### Both confounders together

Comparing within age, education *and* BMI (Table 3.4), the gap falls from 6.9 to **3.5 points** and from 7.3 to **4.5 minutes**. So about half of the age-adjusted gap is explained by mind-body practitioners being more educated and leaner. The other half remains. The long-sleep difference is within ±1 point in every row, so the association is only at the short-sleep end.

#### Conclusion

Within the same age group, women whose main exercises include yoga, tai chi or Pilates are about 7 percentage points less likely to sleep 6 hours or less than women who do other kinds of exercise, and sleep about 7 minutes more. Their sleep is more concentrated in the recommended 7–8 hours. About half of this gap comes from education and BMI: mind-body practitioners are more often college graduates and less often obese, and both traits go with less short sleep. A gap of about 3.5 points remains after both are taken into account. Among men there is no clear association, but there are few mind-body men, so a small association cannot be ruled out. Non-exercisers sleep the least, but they differ from exercisers in too many ways for a direct comparison.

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
