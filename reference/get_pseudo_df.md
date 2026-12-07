# Replace Original IDs with Pseudonymous IDs

Joins a pseudonymous ID mapping table (created by
[`get_pseudo_id()`](https://bolin-wu.github.io/neartools/reference/get_pseudo_id.md))
onto one or more data frames, validates row counts and match
completeness, and optionally drops the original ID column.

## Usage

``` r
get_pseudo_df(
  data,
  id_map,
  id_col = names(id_map)[1],
  pseudo_col = names(id_map)[2],
  drop_original = TRUE,
  relocate_first = TRUE
)
```

## Arguments

- data:

  A single `data.frame` or a `list` of `data.frame`s to pseudonymize.

- id_map:

  A `data.frame` mapping original IDs to pseudonymous IDs, typically
  produced by
  [`get_pseudo_id()`](https://bolin-wu.github.io/neartools/reference/get_pseudo_id.md).

- id_col:

  Character string specifying the original ID column name. Defaults to
  the first column of `id_map`.

- pseudo_col:

  Character string specifying the pseudonymous ID column name. Defaults
  to the second column of `id_map`.

- drop_original:

  Logical. If `TRUE` (default), removes `id_col` from the returned data
  frame(s).

- relocate_first:

  Logical. If `TRUE` (default), moves `pseudo_col` to the first column
  position.

## Value

A pseudonymized `data.frame` if `data` is a `data.frame`, or a named
`list` of pseudonymized `data.frame`s if `data` is a `list`.

## Examples

``` r
w1 <- data.frame(unikt_nr = c(101, 102, 103, NA), age = c(65, 70, 72, 68))
w2 <- data.frame(unikt_nr = c(102, 103, 104), age = c(75, 77, 80))
waves <- list(W1 = w1, W2 = w2)

id_map <- get_pseudo_id(waves, id_col = "unikt_nr", prefix = "proj76_", seed = 123)

# Single data frame
w1_anon <- get_pseudo_df(w1, id_map)

# List of data frames
waves_anon <- get_pseudo_df(waves, id_map)
```
