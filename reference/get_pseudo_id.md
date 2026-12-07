# Generate a Pseudonymous ID Mapping Table

Extracts all unique non-missing participant IDs across one or more data
frames and assigns each a random, unique pseudonymous ID.

## Usage

``` r
get_pseudo_id(
  data,
  id_col,
  prefix = "",
  digits = 7L,
  pseudo_col = "pseudo_id",
  seed = NULL,
  save_path = NULL
)
```

## Arguments

- data:

  A single `data.frame` or a `list` of `data.frame`s (e.g., multiple
  study waves) containing the original ID column.

- id_col:

  Character string specifying the name of the original ID column present
  in `data`.

- prefix:

  Character string prepended to each generated numeric ID (e.g.,
  `"proj76_"`). Defaults to `""`.

- digits:

  Integer between 1 and 9 specifying the number of random digits in the
  generated ID (drawn without leading zeros, e.g., `1000000`–`9999999`
  for `digits = 7`). Defaults to `7L`.

- pseudo_col:

  Character string specifying the name of the generated pseudonymous ID
  column. Defaults to `"pseudo_id"`.

- seed:

  Optional integer passed to
  [`base::set.seed()`](https://rdrr.io/r/base/Random.html) for
  reproducible ID generation. Defaults to `NULL`.

- save_path:

  Optional file path (typically ending in `.rds`) to save the ID mapping
  key via [`base::saveRDS()`](https://rdrr.io/r/base/readRDS.html).
  Defaults to `NULL` (does not save).

## Value

A
[`tibble::tibble()`](https://tibble.tidyverse.org/reference/tibble.html)
with two columns: the original ID column (named `id_col`) and the
pseudonymous ID column (named `pseudo_col`).

## Examples

``` r
w1 <- data.frame(unikt_nr = c(101, 102, 103, NA), age = c(65, 70, 72, 68))
w2 <- data.frame(unikt_nr = c(102, 103, 104), age = c(75, 77, 80))

id_map <- get_pseudo_id(
  data = list(W1 = w1, W2 = w2),
  id_col = "unikt_nr",
  prefix = "proj76_",
  seed = 20261203
)
id_map
#> # A tibble: 4 × 2
#>   unikt_nr pseudo_id     
#>      <dbl> <chr>         
#> 1      101 proj76_3464099
#> 2      102 proj76_8921087
#> 3      103 proj76_4349022
#> 4      104 proj76_8297530
```
