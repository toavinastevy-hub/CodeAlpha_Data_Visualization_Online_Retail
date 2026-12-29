# ==========================================================
# Shared look for all charts in this project
# Load it at the top of each chart script with: source("scripts/00_theme.R")
# ==========================================================
library(ggplot2)
library(scales)

# Colour palette (kept small on purpose, so charts look consistent)
retail_colours <- c(
  primary = "#1F4E79",   # dark blue: main data
  accent  = "#E07B39",   # orange: highlights and warnings
  grey    = "#8C8C8C",   # grey: context
  light   = "#D6E4F0"    # light blue: backgrounds
)

# Pound sign written as a code so it works on every computer
gbp <- "\u00a3"

# One theme used by every chart
theme_retail <- function(base_size = 12) {
  theme_minimal(base_size = base_size) +
    theme(
      plot.title.position   = "plot",
      plot.caption.position = "plot",
      plot.title    = element_text(face = "bold", size = base_size + 3),
      plot.subtitle = element_text(colour = "grey30", margin = margin(b = 10)),
      plot.caption  = element_text(colour = "grey40", size = base_size - 3, hjust = 0),
      axis.title    = element_text(colour = "grey25"),
      panel.grid.minor = element_blank(),
      legend.position  = "right"
    )
}

source_note <- "Source: UCI Online Retail dataset (Chen, 2015). Sales exclude returns, postage and fees."
