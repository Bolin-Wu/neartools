# Bulk import SPSS (sav), STATA (dta), CSV, MS Excel (xlsx), Rdata, and RDS files into R

Many NEAR databases store data in SPSS, STATA, or MS Excel. This
function bulk imports supported data files from a folder—and optionally
its subfolders—into an R environment.

## Usage

``` r
import_bulk(
  data_dir = NULL,
  file_type = "all",
  recursive = FALSE,
  prefix_subdir = FALSE,
  envir = .GlobalEnv
)
```

## Arguments

- data_dir:

  The folder storing data files.

- file_type:

  The data file type. Options are `"all"`, `"sav"`, `"dta"`, `"csv"`,
  `"xlsx"`, `"Rdata"`, or `"rds"`. Defaults to `"all"`.

  - sav uses `read_sav()` from the `haven` package.

  - dta uses `read_dta()` from the `haven` package.

  - csv uses [`read.csv()`](https://rdrr.io/r/utils/read.table.html)
    from the `utils` package.

  - xlsx uses `read_excel()` from the `readxl` package.

  - Rdata and rds use [`load()`](https://rdrr.io/r/base/load.html) and
    [`readRDS()`](https://rdrr.io/r/base/readRDS.html) from base R.

  - The default `"all"` imports all six file types.

- recursive:

  Logical. If `TRUE`, also searches all subfolders inside `data_dir`.
  Defaults to `FALSE`.

- prefix_subdir:

  Logical. Only used when `recursive = TRUE`. If `TRUE`, prepends the
  relative subfolder path to each imported object name (e.g.,
  `Betula_W1`) to distinguish files from different subfolders. If
  `FALSE` (default), uses only the filename and appends `_1`, `_2`, etc.
  if duplicate filenames exist across subfolders.

- envir:

  Environment where imported objects are assigned. Defaults to
  `.GlobalEnv`.

## Value

A list containing `tb_name`, a character vector of the imported object
names (in addition to assigning the imported tables to `envir`).

## Note

- [`here::here()`](https://here.r-lib.org/reference/here.html) is a
  convenient way to construct `data_dir`.

- Be careful when importing CSV files, as this function uses the default
  parameters of [`read.csv()`](https://rdrr.io/r/utils/read.table.html).

- File extension matching is case-insensitive (e.g., `.Rdata`, `.RData`,
  `.rdata`, `.Rds`, `.rds`).

## Examples

``` r
if (FALSE) { # \dontrun{
db_dir <- here::here("data", "raw", "SNAC-K")

# Import all supported files in db_dir only
import_bulk(data_dir = db_dir)

# Import all supported files in db_dir and all subfolders
import_bulk(data_dir = db_dir, recursive = TRUE)

# Include subfolder names in object names (e.g., Betula_B_p076_W1)
import_bulk(data_dir = db_dir, file_type = "xlsx", recursive = TRUE, prefix_subdir = TRUE)
} # }
```
