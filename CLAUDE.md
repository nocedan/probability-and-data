# Project notes for Claude

BRFSS 2013 data analysis project for the Coursera course *Introduction to Probability and Data with R*.
The report source is `intro_data_prob_project.rmd`. `brfss2013.RData` is not tracked by git and must sit next to the Rmd.

## README.md is generated: refresh it before every merge to `main`

`README.md` is a Markdown version of `intro_data_prob_project.rmd` after knitting, with the figures saved in `figures/`.
Never edit `README.md` by hand. Edit the Rmd and regenerate it:

```sh
Rscript make-readme.R
```

**Before every merge into `main`, rerun `make-readme.R` and commit the updated `README.md` and `figures/` together with the Rmd changes,** so the README always matches the current analysis.

- `make-readme.R` adds the README header and drops the R Markdown front matter. Change the README layout there, not in the README itself.
- Pandoc on this machine is older than 2.8, so `rmarkdown::render` fails. `knitr::knit` (used by `make-readme.R`) still works.
- Knitting from the project folder without `make-readme.R` writes figures to an untracked `figure/` folder. Delete it; do not commit it.
