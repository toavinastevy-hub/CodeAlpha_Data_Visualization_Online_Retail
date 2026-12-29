# ==========================================================
# CodeAlpha Task 3 - Data Visualization: Online Retail
# Script 00: Run the whole project from start to finish
# ----------------------------------------------------------
# HOW TO USE:
# 1. Download the dataset (see README) and save it as
#    data/raw/Online_Retail.xlsx
# 2. Open the RStudio project (the .Rproj file) so that the working
#    directory is the project's main folder.
# 3. Run this script (Source button). It runs scripts 01 to 05 in order,
#    saves the printed results in reports/results/ and the charts in
#    visualizations/.
# Required packages (install once):
#   install.packages(c("tidyverse", "readxl"))
# ==========================================================

if (!file.exists("data/raw/Online_Retail.xlsx")) {
  stop("Raw data not found. Download the dataset (see README.md), save it as ",
       "data/raw/Online_Retail.xlsx, and open the folder as an RStudio Project.")
}

dir.create("reports/results", showWarnings = FALSE, recursive = TRUE)
dir.create("reports/tables",  showWarnings = FALSE, recursive = TRUE)
dir.create("data/processed",  showWarnings = FALSE, recursive = TRUE)
dir.create("visualizations",  showWarnings = FALSE)

scripts <- c("01_import_and_inspect.R",
             "02_clean_data.R",
             "03_trend_and_timing_charts.R",
             "04_product_country_customer_charts.R",
             "05_returns_and_order_charts.R")

for (s in scripts) {
  message("Running ", s, " ...")
  out_file <- file.path("reports/results",
                        paste0(tools::file_path_sans_ext(s), "_output.txt"))
  sink(out_file)                                   # send printed output to a file
  tryCatch(source(file.path("scripts", s), echo = FALSE, print.eval = TRUE),
           finally = sink())                       # always switch printing back on
}

writeLines(capture.output(sessionInfo()), "reports/results/session_info.txt")
message("Done. Charts are in visualizations/ and results in reports/results/")
