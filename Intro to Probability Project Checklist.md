# Intro to Probability and Data with R

## Data Analysis Project Checklist

This checklist is intended to help you critically evaluate your Data Analysis Project. Remember that the more thoroughly you evaluate your project, the more useful this exercise will be to you and will set you up for success in future research projects.

---

## Format

- [x] Did you use the R Markdown to complete your project?

## Data

> **Generalizability:** Describe how the observations in the sample are collected, and the implications of this data collection method on generalizability.

- [x] Did you describe the sampling method, mentioning that a random sample was used?
- [x] Did you decide that the results can be generalized to the US population?
- [ ] If you discussed potential sources of bias, think about how these affected your conclusions.

> **Causality:** Describe how the observations in the sample are collected, and the implications of this data collection method on causality.

- [x] Did you decide that no random assignment was used, and hence causality cannot be inferred?

---

## Research Question One

> **Do adults with a history of cancer (excluding skin cancer) report different exercise, diet and sleep than adults without, within the same age group?**

#### Variables

| Role | Variable(s) | Notes |
|---|---|---|
| Explanatory | `chcocncr` | Ever told they had any other cancer (excludes skin cancer). |
| Response: exercise | `exerany2`, plus the minutes and frequency variables | |
| Response: diet | `_frutsum`, `_vegesum`, `_frtlt1`, `_veglt1` | How often people eat fruit and vegetables, not amounts. |
| Response: sleep | `sleptim1` | Hours per night only. It measures how long people sleep, not how well. |
| Response: hypertension | `bphigh4`, `bpmeds`, `_rfhype5` | |
| Stratifier | `_ageg5yr` | Age group. |
| Controls | `sex`, `_smoker3`, `_rfbmi5`, `_incomg`, `_educag`, `hlthpln1`, `checkup1` | |

#### Checklist

- [x] Is the research question phrased in a non-causal way?
- [x] Is the research question well defined / not vague?
  - **Note:** "Well defined" means it is obvious from the research questions which variables will be involved in the analysis.
- [x] Is it clear why this research question is of interest to you and/or the reader?

---

## Research Question Two

> **Among U.S. adults in 2013, is reported nightly sleep duration associated with having been told they have high blood pressure, and is the association still there within the same age group and BMI category?**

#### Variables

| Role | Variable(s) | Notes |
|---|---|---|
| Explanatory | `sleptim1` | Hours per night. Group it as ≤6 (short), 7–8 (recommended), ≥9 (long), and drop impossible values such as above 24. |
| Response | `bphigh4` or `_rfhype5` | `bphigh4` also includes "only during pregnancy" and "borderline", which you'll need to recode. `_rfhype5` is already yes/no, so it's simpler. |
| Stratifier | `_ageg5yr` (or `_age_g`) | Essential, because both sleep and blood pressure change with age. |
| Stratifier | `_bmi5cat` | Obesity is linked to both short sleep and hypertension. |
| Optional controls | `sex`, `_smoker3`, `exerany2`, `_incomg` | |
| Weight | `_llcpwt` | Use it for proportions that describe the population. |

Details for the analysis

The BMI comes from self-reported weight and height (weight2, height3). People tend to understate their weight and overstate their height, so obesity is likely somewhat underestimated. That's another self-report bias to mention.
The numeric version, _bmi5, is stored ×100 (24.5 is stored as 2450), so divide by 100 if you use it directly.
_rfbmi5 is a simpler yes/no version: overweight or obese (BMI ≥ 25) vs. not.

#### Analysis plan

Compare the proportion with hypertension across the three sleep groups, then repeat within each age group (faceted bar charts work well). If the pattern holds inside each age group, the association isn't only an age effect.

#### Checklist

- [x] Is the research question phrased in a non-causal way?
- [x] Is the research question well defined / not vague?
  - **Note:** "Well defined" means it is obvious from the research questions which variables will be involved in the analysis.
- [x] Is it clear why this research question is of interest to you and/or the reader?

---

## Research Question Three

> **Among U.S. adults do those whose main exercises include mind-body practices (yoga or tai chi) report a different sleep duration than those whose main exercises are other kinds of exercise or no exercise at all, within the same age and sex groups?**

#### Variables

| Role | Variable(s) | Notes |
|---|---|---|
| Explanatory | `mindbody` (new variable) | Yes if `exract11` or `exract21` is Yoga or Tai Chi (optionally also Pilates). Restrict to `exerany2` = Yes. |
| Response | `sleptim1` | Used as hours, or grouped as short (≤6), recommended (7–8) or long (≥9). |
| Stratifiers | `_ageg5yr`, `sex` | |
| Controls / checks | `_incomg`, `_educag`, `_bmi5cat`, `menthlth` | |
| Controls / checks | `exeroft1`, `exerhmm1` | Exercise amount, since yoga sessions may be lighter or longer than other exercise. |
| Weight | `_llcpwt` | |

#### Analysis plan

Comparing only people who exercise, rather than yoga vs. everyone, removes the gap between active and inactive people. The comparison is then about type of exercise, which is fairer.

**Optional extension:** add `menthlth` (days of poor mental health) as a second outcome. A few optional modules also come close to "wellbeing": `qlstres2` (days felt anxious, Module 3), `lsatisfy` and `emtsuprt` (life satisfaction and emotional support, Module 22). Only some states used those modules, so check whether your sample is large enough, and say clearly that the results cover only those states.

#### Checklist

- [x] Is the research question phrased in a non-causal way?
- [x] Is the research question well defined / not vague?
  - **Note:** "Well defined" means it is obvious from the research questions which variables will be involved in the analysis.
- [x] Is it clear why this research question is of interest to you and/or the reader?

---

## Research Questions

- [x] Do **at least two** of the research questions involve three variables?

---

## Exploratory Data Analysis (Research Question One)

### Plots

- [x] Do the plots address the research questions?
- [x] Are the plots properly constructed?
- [x] Are the plots formatted well? (Size not too large, not too small, etc.)

### Summary Statistics

- [x] Do the summary statistics address the research question?
- [ ] Are the summary statistics calculated correctly?
- [x] Are the summary statistics formatted well? (Not taking up pages and pages, etc.)

### Narrative

- [x] Is each plot and R output accompanied by a narrative?
- [ ] Does the narrative interpret the visuals and summary statistics correctly?
- [x] Does the narrative address the research question?

## Exploratory Data Analysis (Research Question Two)

### Plots

- [ ] Do the plots address the research questions?
- [ ] Are the plots properly constructed?
- [ ] Are the plots formatted well? (Size not too large, not too small, etc.)

### Summary Statistics

- [ ] Do the summary statistics address the research question?
- [ ] Are the summary statistics calculated correctly?
- [ ] Are the summary statistics formatted well? (Not taking up pages and pages, etc.)

### Narrative

- [ ] Is each plot and R output accompanied by a narrative?
- [ ] Does the narrative interpret the visuals and summary statistics correctly?
- [ ] Does the narrative address the research question?

## Exploratory Data Analysis (Research Question Three)

### Plots

- [ ] Do the plots address the research questions?
- [ ] Are the plots properly constructed?
- [ ] Are the plots formatted well? (Size not too large, not too small, etc.)

### Summary Statistics

- [ ] Do the summary statistics address the research question?
- [ ] Are the summary statistics calculated correctly?
- [ ] Are the summary statistics formatted well? (Not taking up pages and pages, etc.)

### Narrative

- [ ] Is each plot and R output accompanied by a narrative?
- [ ] Does the narrative interpret the visuals and summary statistics correctly?
- [ ] Does the narrative address the research question?

---

## Overall Project Details: Organization/Readability

- [x] The document follows the organization of parts outlined in the template.
- [x] The narrative uses correct grammar and clearly and succinctly addresses the research question.
- [x] The code is clear, readable, well organized, and uses syntax and packages taught in the course.
