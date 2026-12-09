# Exploring the BRFSS 2013 data

Data analysis project for *Introduction to Probability and Data with R* (Duke University, Coursera).
It uses the 2013 Behavioral Risk Factor Surveillance System (BRFSS) survey to explore three research questions:

1. [Do adults with a history of cancer report different exercise, diet and sleep?](docs/rq1-cancer.md)
2. [Is sleep duration associated with high blood pressure, within age and BMI groups?](docs/rq2-blood-pressure.md)
3. [Do adults whose main exercise is a mind-body practice (yoga, tai chi, Pilates) sleep differently?](docs/rq3-mind-body.md)

The [annex](docs/annex.md) counts the records by interview date and by state.

> This README and the pages in [`docs/`](docs) are generated from [`intro_data_prob_project.rmd`](intro_data_prob_project.rmd) by
> [`make-readme.R`](make-readme.R). Edit the Rmd and rerun the script rather than editing these files.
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

#### Causality

No causal conclusions are possible. BRFSS is an observational survey.

So any relationship you find, for example between exercise and general health, or smoking and COPD, is an association only. It can be explained by:

Confounding: a third factor such as income, age or education drives both variables.
Reverse causation: poor health may cause less exercise, rather than the other way around.


* * *
#### Data Description

Complete description of the data columns are at this [page](https://d3c33hcgiwev3.cloudfront.net/_e34476fda339107329fc316d1f98e042_brfss_codebook.html?Expires=1796143081&Signature=kG4d8STLok7Ytd0T6v1c7~Lw4ORyw7ClfRYC2Fkrb3sELdGTnlqzzJaoDxiAS7MjNX0MhqFbkJiszSz-ETMvxg31DXQ2eGb3rZa72cJIAzStNzxyjdJmM0tu58bsuUo44HQke6D5xDf0410H4oxHw8~OyZIzClvJ6ekDZXs9wQI_&Key-Pair-Id=APKAJLTNE6QMUY6HBC5A).

## Part 2: Research questions

**[Research question 1](docs/rq1-cancer.md):** Do adults with a history of cancer (excluding skin cancer) report different exercise, diet and sleep than adults without, within the same age group?

**[Research question 2](docs/rq2-blood-pressure.md):** Among U.S. adults in 2013, is reported nightly sleep duration associated with having been told they have high blood pressure, and is the association still there within the same age group and BMI category?

**[Research question 3](docs/rq3-mind-body.md):** Among U.S. adults do those whose main exercises include mind-body practices (yoga or tai chi) report a different sleep duration than those whose main exercises are other kinds of exercise or no exercise at all, within the same age and sex groups?


* * *

## Contents

- [Research question 1: Cancer history and exercise, diet and sleep](docs/rq1-cancer.md)
- [Research question 2: Sleep and high blood pressure](docs/rq2-blood-pressure.md)
- [Research question 3: Mind-body exercise and sleep](docs/rq3-mind-body.md)
- [Annex: Number of records by interview date and by state](docs/annex.md)
