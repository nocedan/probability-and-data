# Rebuild README.md and figures/ from intro_data_prob_project.rmd.
# Run from the project folder, with brfss2013.RData next to the Rmd:
#   Rscript make-readme.R

knitr::opts_chunk$set(fig.path = "figures/", fig.height = 4, fig.width = 7, dpi = 96)
knitr::knit("intro_data_prob_project.rmd", output = "README.md", quiet = TRUE)

header <- c(
  "# Exploring the BRFSS 2013 data",
  "",
  "Data analysis project for *Introduction to Probability and Data with R* (Duke University, Coursera).",
  "It uses the 2013 Behavioral Risk Factor Surveillance System (BRFSS) survey to explore three research questions:",
  "",
  "1. Do adults with a history of cancer report different exercise, diet and sleep?",
  "2. Is sleep duration associated with high blood pressure, within age and BMI groups?",
  "3. Do adults whose main exercise is a mind-body practice (yoga, tai chi, Pilates) sleep differently?",
  "",
  "> This README is generated from [`intro_data_prob_project.rmd`](intro_data_prob_project.rmd) by",
  "> [`make-readme.R`](make-readme.R). Edit the Rmd and rerun the script rather than editing this file.",
  ">",
  "> **Data:** `brfss2013.RData` is not included in this repository. It is provided by the course;",
  "> place it next to the Rmd before knitting.",
  ""
)

md <- readLines("README.md")
yaml_end <- which(md == "---")[2]          # drop the R Markdown front matter
md <- c(header, md[-seq_len(yaml_end)])

# Leave out the "Dataset notes" section (notes and weighted-mean examples) up to Part 2
notes_start <- which(md == "### Dataset notes")
part2_start <- which(md == "## Part 2: Research questions")
if (length(notes_start) == 1 && length(part2_start) == 1) md <- md[-(notes_start:(part2_start - 1))]
md <- sub("^Table: (.*)$", "**\\1**", md)   # pandoc table captions -> bold lines GitHub can show
writeLines(md, "README.md")
