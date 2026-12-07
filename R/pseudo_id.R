#' Generate a Pseudonymous ID Mapping Table
#'
#' Extracts all unique non-missing participant IDs across one or more data frames
#' and assigns each a random, unique pseudonymous ID.
#'
#' @param data A single `data.frame` or a `list` of `data.frame`s (e.g., multiple
#'   study waves) containing the original ID column.
#' @param id_col Character string specifying the name of the original ID column
#'   present in `data`.
#' @param prefix Character string prepended to each generated numeric ID
#'   (e.g., `"proj76_"`). Defaults to `""`.
#' @param digits Integer between 1 and 9 specifying the number of random digits
#'   in the generated ID (drawn without leading zeros, e.g., `1000000`–`9999999`
#'   for `digits = 7`). Defaults to `7L`.
#' @param pseudo_col Character string specifying the name of the generated
#'   pseudonymous ID column. Defaults to `"pseudo_id"`.
#' @param seed Optional integer passed to [base::set.seed()] for reproducible ID
#'   generation. Defaults to `NULL`.
#' @param save_path Optional file path (typically ending in `.rds`) to save the
#'   ID mapping key via [base::saveRDS()]. Defaults to `NULL` (does not save).
#'
#' @return A [tibble::tibble()] with two columns: the original ID column (named
#'   `id_col`) and the pseudonymous ID column (named `pseudo_col`).
#'
#' @export
#'
#' @examples
#' w1 <- data.frame(unikt_nr = c(101, 102, 103, NA), age = c(65, 70, 72, 68))
#' w2 <- data.frame(unikt_nr = c(102, 103, 104), age = c(75, 77, 80))
#'
#' id_map <- get_pseudo_id(
#'   data = list(W1 = w1, W2 = w2),
#'   id_col = "unikt_nr",
#'   prefix = "proj76_",
#'   seed = 20261203
#' )
#' id_map
get_pseudo_id <- function(
    data,
    id_col,
    prefix = "",
    digits = 7L,
    pseudo_col = "pseudo_id",
    seed = NULL,
    save_path = NULL
) {
  if (!is.character(id_col) || length(id_col) != 1L || is.na(id_col)) {
    stop("`id_col` must be a single non-NA character string.", call. = FALSE)
  }
  if (!is.character(pseudo_col) || length(pseudo_col) != 1L || is.na(pseudo_col)) {
    stop("`pseudo_col` must be a single non-NA character string.", call. = FALSE)
  }
  if (id_col == pseudo_col) {
    stop("`pseudo_col` must be different from `id_col`.", call. = FALSE)
  }
  if (!is.numeric(digits) || length(digits) != 1L || digits < 1 || digits > 9 || digits %% 1 != 0) {
    stop("`digits` must be a single integer between 1 and 9.", call. = FALSE)
  }

  df_list <- if (is.data.frame(data)) {
    list(data)
  } else if (is.list(data) && length(data) > 0L) {
    data
  } else {
    stop("`data` must be a data.frame or a non-empty list of data.frames.", call. = FALSE)
  }

  for (i in seq_along(df_list)) {
    if (!is.data.frame(df_list[[i]])) {
      stop("Element ", i, " of `data` is not a data.frame.", call. = FALSE)
    }
    if (!id_col %in% names(df_list[[i]])) {
      stop("Column '", id_col, "' not found in element ", i, " of `data`.", call. = FALSE)
    }
  }

  all_ids <- unique(unlist(lapply(df_list, `[[`, id_col), use.names = FALSE))
  all_ids <- all_ids[!is.na(all_ids)]

  n_ids <- length(all_ids)
  if (n_ids == 0L) {
    warning("No non-NA IDs found in `data`. Returning an empty mapping table.", call. = FALSE)
  }

  digits <- as.integer(digits)
  min_val <- as.integer(10^(digits - 1L))
  pool_size <- as.integer(9L * min_val)

  if (n_ids > pool_size) {
    stop(
      "Number of unique IDs (", n_ids, ") exceeds the available pool (",
      pool_size, ") for `digits = ", digits, "`. Increase `digits`.",
      call. = FALSE
    )
  }

  if (!is.null(seed)) {
    set.seed(seed)
  }

  random_nums <- sample.int(n = pool_size, size = n_ids, replace = FALSE) + min_val - 1L
  fmt <- paste0("%s%0", digits, "d")
  id_pool <- sprintf(fmt, prefix, random_nums)

  id_map <- tibble::tibble(all_ids, id_pool)
  names(id_map) <- c(id_col, pseudo_col)

  if (!is.null(save_path)) {
    saveRDS(id_map, file = save_path)
    message("ID mapping key saved to: ", save_path, " (keep under restricted access)")
  }

  id_map
}

#' Replace Original IDs with Pseudonymous IDs
#'
#' Joins a pseudonymous ID mapping table (created by [get_pseudo_id()]) onto one
#' or more data frames, validates row counts and match completeness, and
#' optionally drops the original ID column.
#'
#' @param data A single `data.frame` or a `list` of `data.frame`s to pseudonymize.
#' @param id_map A `data.frame` mapping original IDs to pseudonymous IDs,
#'   typically produced by [get_pseudo_id()].
#' @param id_col Character string specifying the original ID column name.
#'   Defaults to the first column of `id_map`.
#' @param pseudo_col Character string specifying the pseudonymous ID column name.
#'   Defaults to the second column of `id_map`.
#' @param drop_original Logical. If `TRUE` (default), removes `id_col` from the
#'   returned data frame(s).
#' @param relocate_first Logical. If `TRUE` (default), moves `pseudo_col` to the
#'   first column position.
#'
#' @return A pseudonymized `data.frame` if `data` is a `data.frame`, or a named
#'   `list` of pseudonymized `data.frame`s if `data` is a `list`.
#'
#' @export
#'
#' @examples
#' w1 <- data.frame(unikt_nr = c(101, 102, 103, NA), age = c(65, 70, 72, 68))
#' w2 <- data.frame(unikt_nr = c(102, 103, 104), age = c(75, 77, 80))
#' waves <- list(W1 = w1, W2 = w2)
#'
#' id_map <- get_pseudo_id(waves, id_col = "unikt_nr", prefix = "proj76_", seed = 123)
#'
#' # Single data frame
#' w1_anon <- get_pseudo_df(w1, id_map)
#'
#' # List of data frames
#' waves_anon <- get_pseudo_df(waves, id_map)
get_pseudo_df <- function(
    data,
    id_map,
    id_col = names(id_map)[1],
    pseudo_col = names(id_map)[2],
    drop_original = TRUE,
    relocate_first = TRUE
) {
  if (!is.data.frame(id_map)) {
    stop("`id_map` must be a data.frame.", call. = FALSE)
  }
  if (!id_col %in% names(id_map) || !pseudo_col %in% names(id_map)) {
    stop("`id_map` must contain columns '", id_col, "' and '", pseudo_col, "'.", call. = FALSE)
  }
  if (anyNA(id_map[[id_col]]) || anyNA(id_map[[pseudo_col]])) {
    stop("`id_map` must not contain NA values in '", id_col, "' or '", pseudo_col, "'.", call. = FALSE)
  }
  if (anyDuplicated(id_map[[id_col]]) > 0L) {
    stop("`id_map` contains duplicate values in '", id_col, "'.", call. = FALSE)
  }
  if (anyDuplicated(id_map[[pseudo_col]]) > 0L) {
    stop("`id_map` contains duplicate values in '", pseudo_col, "'.", call. = FALSE)
  }

  map_sub <- dplyr::select(id_map, dplyr::all_of(c(id_col, pseudo_col)))

  replace_one <- function(df, label = NULL) {
    ctx <- if (is.null(label)) "" else paste0(" in '", label, "'")
    if (!is.data.frame(df)) {
      stop("Expected a data.frame", ctx, ".", call. = FALSE)
    }
    if (!id_col %in% names(df)) {
      stop("Column '", id_col, "' not found", ctx, ".", call. = FALSE)
    }
    if (pseudo_col %in% names(df)) {
      stop("Column '", pseudo_col, "' already exists", ctx, ".", call. = FALSE)
    }

    out <- dplyr::left_join(df, map_sub, by = id_col)

    if (nrow(out) != nrow(df)) {
      stop("Row count changed during join", ctx, " (expected ", nrow(df), ", got ", nrow(out), ").", call. = FALSE)
    }

    n_orig <- sum(!is.na(df[[id_col]]))
    n_pseudo <- sum(!is.na(out[[pseudo_col]]))
    if (n_orig != n_pseudo) {
      missing_ids <- unique(df[[id_col]][!is.na(df[[id_col]]) & is.na(out[[pseudo_col]])])
      stop(
        length(missing_ids), " ID(s)", ctx, " not found in `id_map` (e.g., ",
        paste(utils::head(missing_ids, 5), collapse = ", "), ").",
        call. = FALSE
      )
    }

    if (isTRUE(drop_original)) {
      out <- dplyr::select(out, -dplyr::all_of(id_col))
    }
    if (isTRUE(relocate_first)) {
      out <- dplyr::relocate(out, dplyr::all_of(pseudo_col), .before = 1)
    }

    out
  }

  if (is.data.frame(data)) {
    return(replace_one(data))
  }

  if (is.list(data) && length(data) > 0L) {
    labels <- names(data)
    if (is.null(labels)) {
      labels <- paste0("element ", seq_along(data))
    }
    res <- Map(replace_one, data, labels)
    names(res) <- names(data)
    return(res)
  }

  stop("`data` must be a data.frame or a non-empty list of data.frames.", call. = FALSE)
}
