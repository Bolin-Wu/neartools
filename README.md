
<!-- README.md is generated from README.Rmd. Please edit that file -->

<!-- badges: start -->
[![R-CMD-check](https://github.com/Bolin-Wu/neartools/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/Bolin-Wu/neartools/actions/workflows/R-CMD-check.yaml)
<!-- badges: end -->

<!-- badges: start -->
[![Codecov-test-coverage](https://codecov.io/gh/Bolin-Wu/neartools/graph/badge.svg)](https://app.codecov.io/gh/Bolin-Wu/neartools)
<!-- badges: end -->

![](man/figures/country_map.jpeg)<!-- -->

![](man/figures/project_map_movie.gif)<!-- -->

## Installation

You can install the development version of `neartools` from
[GitHub](https://github.com/Bolin-Wu/neartools) with:

``` r
# install.packages("devtools")
devtools::install_github("Bolin-Wu/neartools")
## To repaire a broken or incomplete installation
devtools::install_github("Bolin-Wu/neartools", force = TRUE)
```

## Core Functionality

1.  Data Exploration & Variable Discovery Quickly locate variables or
    examine column metadata across multiple datasets in your global
    environment.

``` r
library(neartools)

# Load example data into Global Environment
data("fake_snacn_ph_fu")
data("fake_snacn_ph_wave3")

# Search for variables starting with 'ph' across SNAC-N datasets
get_vars_by_pattern(dataset_pattern = "^fake_snacn_ph", var_pattern = "^ph")

# Get comprehensive column metadata (labels, NA percentages, etc.)
get_all_colnames(df_name = c("fake_snacn_ph_fu", "fake_snacn_ph_wave3"))
```

2.  Bulk Data Import & Export Manage multiple files simultaneously,
    including specialized conversions for SPSS data.

``` r
# Import all supported files in a folder
import_bulk(data_dir = "path/to/data", file_type = "all")

# Convert all .sav (SPSS) files in a directory to .csv
export_sav_to_csv(target_dir = "path/to/spss_files")
```

3.  Data Cleaning Utilities Standardize and clean data frames with
    specialized utility functions:

- Uniqueness Checks: `get_unique_join()` performs joins while ensuring
  uniqueness to prevent row inflation.
- Missing Values: `fix_empty_string()` converts empty strings to NA
  across a dataframe.
- Date Parsing: `get_date_digit()` extracts standardized date components
  from numeric strings.
- Label Management: `get_label_df()` creates a tidy tibble of variable
  labels and types.

4.  Pseudonymous ID Generation

``` r
w1 <- data.frame(unikt_nr = c(101, 102, 103, NA), age = c(65, 70, 72, 68))
w2 <- data.frame(unikt_nr = c(102, 103, 104), age = c(75, 77, 80))

waves <- list(W1 = w1, W2 = w2)

# 1. Generate and save the restricted ID key
id_map <- get_pseudo_id(
  data = waves,
  id_col = "unikt_nr",
  prefix = "proj76_",
  seed = 20261203,
  save_path = "restricted/id_key.rds"
)

# 2. Replace original IDs across all waves
waves_anon <- get_pseudo_df(waves, id_map)
```

## Template Generation

Generate standardized R Markdown templates for HTML, PDF, or Word
reports:

``` r
get_pretty_template(type = "html", output_dir = "reports")
```

## Changelog

Please check
[NEWS.md](https://github.com/Bolin-Wu/neartools/blob/master/NEWS.md) for
history updates.
