# Rebuild README.md, docs/*.md and figures/ from intro_data_prob_project.rmd.
# Run from the project folder, with brfss2013.RData next to the Rmd:
#   Rscript make-readme.R
#
# README.md holds the introduction, setup, data description and the list of research
# questions. Each research question and the annex get their own page in docs/.

knitr::opts_chunk$set(fig.path = "figures/", fig.height = 4, fig.width = 7, dpi = 96)
knitr::knit("intro_data_prob_project.rmd", output = "README.md", quiet = TRUE)

# One page per research question, plus the annex (same order as in the Rmd)
pages <- data.frame(
  file  = c("rq1-cancer.md", "rq2-blood-pressure.md", "rq3-mind-body.md", "annex.md"),
  title = c("Research question 1: Cancer history and exercise, diet and sleep",
            "Research question 2: Sleep and high blood pressure",
            "Research question 3: Mind-body exercise and sleep",
            "Annex: Number of records by interview date and by state"),
  stringsAsFactors = FALSE
)
rq_link <- function(i, prefix = "docs/") paste0(prefix, pages$file[i])

header <- c(
  "# Exploring the BRFSS 2013 data",
  "",
  "Data analysis project for *Introduction to Probability and Data with R* (Duke University, Coursera).",
  "It uses the 2013 Behavioral Risk Factor Surveillance System (BRFSS) survey to explore three research questions:",
  "",
  paste0("1. [Do adults with a history of cancer report different exercise, diet and sleep?](", rq_link(1), ")"),
  paste0("2. [Is sleep duration associated with high blood pressure, within age and BMI groups?](", rq_link(2), ")"),
  paste0("3. [Do adults whose main exercise is a mind-body practice (yoga, tai chi, Pilates) sleep differently?](", rq_link(3), ")"),
  "",
  paste0("The [annex](", rq_link(4), ") counts the records by interview date and by state."),
  "",
  "> This README and the pages in [`docs/`](docs) are generated from [`intro_data_prob_project.rmd`](intro_data_prob_project.rmd) by",
  "> [`make-readme.R`](make-readme.R). Edit the Rmd and rerun the script rather than editing these files.",
  ">",
  "> **Data:** `brfss2013.RData` is not included in this repository. It is provided by the course;",
  "> place it next to the Rmd before knitting.",
  ""
)

md <- readLines("README.md")
yaml_end <- which(md == "---")[2]          # drop the R Markdown front matter
md <- c(header, md[-seq_len(yaml_end)])
md <- sub("^Table: (.*)$", "**\\1**", md)   # pandoc table captions -> bold lines GitHub can show

# Split points. Each must be found exactly once, so that a change in the Rmd stops
# the script here instead of producing broken pages.
part3 <- which(md == "## Part 3: Exploratory data analysis")
rq    <- grep("^\\*\\*Research quest?ion [0-9]:\\*\\*$", md)   # bare marker lines only
annex <- grep("^## Annex:", md)
stopifnot(length(part3) == 1, length(rq) == 3, length(annex) == 1,
          part3 < rq[1], rq[3] < annex)

starts <- c(rq, annex)
ends   <- c(rq[-1], annex, length(md) + 1) - 1

nav <- function(i) {
  links <- "[← Back to README](../README.md)"
  if (i > 1)           links <- paste0(links, " · [← Previous](", pages$file[i - 1], ")")
  if (i < nrow(pages)) links <- paste0(links, " · [Next →](", pages$file[i + 1], ")")
  links
}

dir.create("docs", showWarnings = FALSE)
for (i in seq_len(nrow(pages))) {
  body <- md[(starts[i] + 1):ends[i]]
  body <- gsub("](figures/", "](../figures/", body, fixed = TRUE)
  page <- c(paste("#", pages$title[i]), "", nav(i), "",
            "> The code on this page uses the packages and the `wquantile()` helper loaded in the",
            "> [Setup](../README.md#setup) section of the README.",
            body, "", "---", "", nav(i))
  writeLines(page, file.path("docs", pages$file[i]))
}

# README: everything before Part 3, with the research questions in Part 2 linked to their pages
readme <- md[seq_len(part3 - 1)]
for (i in 1:3) {
  readme <- sub(paste0("^\\*\\*Research quest?ion ", i, ":\\*\\* "),
                paste0("**[Research question ", i, "](", rq_link(i), "):** "), readme)
}
readme <- c(readme, "## Contents", "",
            paste0("- [", pages$title, "](", rq_link(seq_len(nrow(pages))), ")"))
writeLines(readme, "README.md")
