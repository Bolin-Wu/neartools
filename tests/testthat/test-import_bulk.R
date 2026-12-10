test_that("Data directory can not be empty", {
  expect_error(import_bulk(), "`data_dir` must be an existing directory path.")
})


test_that("import_bulk imports from subfolders when recursive = TRUE", {
  tmp <- tempfile("bulk_")
  dir.create(file.path(tmp, "Betula"), recursive = TRUE)
  dir.create(file.path(tmp, "SNAC-K"), recursive = TRUE)
  on.exit(unlink(tmp, recursive = TRUE), add = TRUE)

  utils::write.csv(data.frame(a = 1:2), file.path(tmp, "root.csv"), row.names = FALSE)
  utils::write.csv(data.frame(a = 3:4), file.path(tmp, "Betula", "W1.csv"), row.names = FALSE)
  saveRDS(data.frame(a = 5:6), file.path(tmp, "SNAC-K", "W1.rds"))

  # Default: top-level only
  env1 <- new.env(parent = emptyenv())
  res1 <- import_bulk(tmp, recursive = FALSE, envir = env1)
  expect_equal(res1$tb_name, "root")
  expect_true(exists("root", envir = env1))

  # Recursive with subfolder prefix
  env2 <- new.env(parent = emptyenv())
  res2 <- import_bulk(tmp, recursive = TRUE, prefix_subdir = TRUE, envir = env2)
  expect_setequal(res2$tb_name, c("root", "Betula_W1", "SNAC_K_W1"))
  expect_equal(nrow(env2$SNAC_K_W1), 2L)

  # Recursive without prefix: duplicate basenames become W1 and W1_1
  env3 <- new.env(parent = emptyenv())
  res3 <- import_bulk(tmp, recursive = TRUE, prefix_subdir = FALSE, envir = env3)
  expect_setequal(res3$tb_name, c("root", "W1", "W1_1"))
})
