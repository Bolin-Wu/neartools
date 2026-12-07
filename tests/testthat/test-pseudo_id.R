test_that("get_pseudo_id generates unique, reproducible IDs across waves", {
  w1 <- data.frame(unikt_nr = c(101, 102, NA), x = 1:3)
  w2 <- data.frame(unikt_nr = c(102, 103), x = 4:5)

  map1 <- get_pseudo_id(list(W1 = w1, W2 = w2), id_col = "unikt_nr", prefix = "p76_", seed = 42)
  map2 <- get_pseudo_id(list(W1 = w1, W2 = w2), id_col = "unikt_nr", prefix = "p76_", seed = 42)

  expect_equal(map1, map2)
  expect_equal(nrow(map1), 3L)
  expect_equal(names(map1), c("unikt_nr", "pseudo_id"))
  expect_true(all(grepl("^p76_[1-9][0-9]{6}$", map1$pseudo_id)))
})

test_that("get_pseudo_df replaces IDs for single df and list of dfs", {
  w1 <- data.frame(unikt_nr = c(101, 102, NA), age = c(65, 70, 68))
  w2 <- data.frame(unikt_nr = c(102, 103), age = c(75, 80))
  waves <- list(W1 = w1, W2 = w2)

  id_map <- get_pseudo_id(waves, id_col = "unikt_nr", prefix = "proj76_", seed = 1)

  w1_anon <- get_pseudo_df(w1, id_map)
  expect_equal(nrow(w1_anon), nrow(w1))
  expect_false("unikt_nr" %in% names(w1_anon))
  expect_equal(names(w1_anon)[1], "pseudo_id")
  expect_true(is.na(w1_anon$pseudo_id[3]))

  waves_anon <- get_pseudo_df(waves, id_map)
  expect_named(waves_anon, c("W1", "W2"))
  expect_equal(waves_anon$W1$pseudo_id[2], waves_anon$W2$pseudo_id[1])
})

test_that("get_pseudo_df errors when IDs are missing from id_map", {
  w1 <- data.frame(unikt_nr = c(101, 102))
  w2 <- data.frame(unikt_nr = c(101, 999))

  id_map <- get_pseudo_id(w1, id_col = "unikt_nr", seed = 1)
  expect_error(get_pseudo_df(w2, id_map), "not found in `id_map`")
})
