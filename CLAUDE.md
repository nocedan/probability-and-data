# Project notes for Claude

BRFSS 2013 data analysis project for the Coursera course *Introduction to Probability and Data with R*.
The report source is `intro_data_prob_project.rmd`. `brfss2013.RData` is not tracked by git and must sit next to the Rmd.

## README.md is generated: refresh it before every merge to `main`

`README.md` and `docs/*.md` are a Markdown version of `intro_data_prob_project.rmd` after knitting, with the figures saved in `figures/`.
`README.md` holds the intro, setup, data and the list of research questions; each research question and the annex has its own page in `docs/`.
Never edit `README.md` or `docs/*.md` by hand. Edit the Rmd and regenerate it:

```sh
Rscript make-readme.R
```

**Before every merge into `main`, rerun `make-readme.R` and commit the updated `README.md`, `docs/` and `figures/` together with the Rmd changes,** so the README always matches the current analysis.

- `make-readme.R` adds the README header, drops the R Markdown front matter and splits the output into pages at the bare `**Research quesion N:**` lines and the `## Annex:` heading of the Rmd. If you rename those lines, update the script; it stops with an error when a split point is missing. Change the README layout there, not in the generated files.
- Pandoc on this machine is older than 2.8, so `rmarkdown::render` fails. `knitr::knit` (used by `make-readme.R`) still works.
- Knitting from the project folder without `make-readme.R` writes figures to an untracked `figure/` folder. Delete it; do not commit it.
