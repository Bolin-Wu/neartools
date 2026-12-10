#' Bulk import SPSS (sav), STATA (dta), CSV, MS Excel (xlsx), Rdata, and RDS files into R
#'
#' Many NEAR databases store data in SPSS, STATA, or MS Excel. This function bulk
#' imports supported data files from a folder—and optionally its subfolders—into
#' an R environment.
#'
#' @param data_dir The folder storing data files.
#' @param file_type The data file type. Options are `"all"`, `"sav"`, `"dta"`,
#'   `"csv"`, `"xlsx"`, `"Rdata"`, or `"rds"`. Defaults to `"all"`.
#' \itemize{
#'   \item sav uses `read_sav()` from the `haven` package.
#'   \item dta uses `read_dta()` from the `haven` package.
#'   \item csv uses `read.csv()` from the `utils` package.
#'   \item xlsx uses `read_excel()` from the `readxl` package.
#'   \item Rdata and rds use `load()` and `readRDS()` from base R.
#'   \item The default `"all"` imports all six file types.
#' }
#' @param recursive Logical. If `TRUE`, also searches all subfolders inside
#'   `data_dir`. Defaults to `FALSE`.
#' @param prefix_subdir Logical. Only used when `recursive = TRUE`. If `TRUE`,
#'   prepends the relative subfolder path to each imported object name (e.g.,
#'   `Betula_W1`) to distinguish files from different subfolders. If `FALSE`
#'   (default), uses only the filename and appends `_1`, `_2`, etc. if duplicate
#'   filenames exist across subfolders.
#' @param envir Environment where imported objects are assigned. Defaults to
#'   `.GlobalEnv`.
#'
#' @note
#' * `here::here()` is a convenient way to construct `data_dir`.
#' * Be careful when importing CSV files, as this function uses the default
#'   parameters of `read.csv()`.
#' * File extension matching is case-insensitive (e.g., `.Rdata`, `.RData`,
#'   `.rdata`, `.Rds`, `.rds`).
#'
#' @return A list containing `tb_name`, a character vector of the imported object
#'   names (in addition to assigning the imported tables to `envir`).
#' @md
#'
#' @importFrom tools file_path_sans_ext file_ext
#' @importFrom utils read.csv
#' @importFrom haven read_sav read_dta
#' @importFrom readxl read_excel
#'
#' @examples
#' \dontrun{
#' db_dir <- here::here("data", "raw", "SNAC-K")
#'
#' # Import all supported files in db_dir only
#' import_bulk(data_dir = db_dir)
#'
#' # Import all supported files in db_dir and all subfolders
#' import_bulk(data_dir = db_dir, recursive = TRUE)
#'
#' # Include subfolder names in object names (e.g., Betula_B_p076_W1)
#' import_bulk(data_dir = db_dir, file_type = "xlsx", recursive = TRUE, prefix_subdir = TRUE)
#' }
#'
#' @export
import_bulk <- function(
    data_dir = NULL,
    file_type = "all",
    recursive = FALSE,
    prefix_subdir = FALSE,
    envir = .GlobalEnv
) {
  if (is.null(data_dir) || !dir.exists(data_dir)) {
    stop("`data_dir` must be an existing directory path.", call. = FALSE)
  }

  valid_types <- c("all", "sav", "dta", "csv", "xlsx", "Rdata", "rds")
  if (!is.character(file_type) || length(file_type) != 1L || !file_type %in% valid_types) {
    stop(
      "Invalid `file_type`. Must be one of: ",
      paste(sprintf("'%s'", valid_types), collapse = ", "), ".",
      call. = FALSE
    )
  }

  pattern <- switch(
    file_type,
    sav   = "\\.sav$",
    dta   = "\\.dta$",
    csv   = "\\.csv$",
    xlsx  = "\\.xlsx$",
    Rdata = "\\.rdata$",
    rds   = "\\.rds$",
    all   = "\\.(sav|dta|csv|xlsx|rdata|rds)$"
  )

  tb_name <- list.files(
    path = data_dir,
    pattern = pattern,
    recursive = isTRUE(recursive),
    ignore.case = TRUE
  )

  # Exclude directories and temporary Office lock files (~$...)
  tb_name <- tb_name[
    !dir.exists(file.path(data_dir, tb_name)) &
      !grepl("^~\\$", basename(tb_name))
  ]

  if (length(tb_name) == 0L) {
    stop("Cannot find relevant data files in '", data_dir, "'.", call. = FALSE)
  }

  # Build valid object names
  if (isTRUE(recursive) && isTRUE(prefix_subdir)) {
    clean_name <- tools::file_path_sans_ext(tb_name)
    clean_name <- gsub("[/\\\\ -]+", "_", clean_name)
  } else {
    clean_name <- tools::file_path_sans_ext(basename(tb_name))
    clean_name <- gsub("[ -]+", "_", clean_name)
  }

  # Prevent silent overwrites if two subfolders have the same filename
  clean_name <- make.unique(clean_name, sep = "_")

  for (i in seq_along(tb_name)) {
    full_path <- file.path(data_dir, tb_name[i])
    ext <- tolower(tools::file_ext(tb_name[i]))

    obj <- switch(
      ext,
      sav = haven::read_sav(full_path),
      dta = haven::read_dta(full_path),
      csv = utils::read.csv(full_path),
      xlsx = readxl::read_excel(full_path, sheet = 1),
      rds = readRDS(full_path),
      rdata = {
        tmp_env <- new.env(parent = emptyenv())
        loaded_objs <- load(full_path, envir = tmp_env)
        if (length(loaded_objs) > 1L) {
          warning(
            "Multiple objects found in '", tb_name[i],
            "'; only importing the first ('", loaded_objs[1], "').",
            call. = FALSE
          )
        }
        tmp_env[[loaded_objs[1]]]
      }
    )

    assign(clean_name[i], obj, envir = envir)
  }

  return(list(tb_name = clean_name))
}
