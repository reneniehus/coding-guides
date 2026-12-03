# Copy to tests/testthat/test-repo-health.R. It tests only claims that mislead a reader or leak
# data when false; add a check only after a real failure it would have caught. Test files carry
# no header block: their test_that() descriptions document them. Needs readr, stringr and purrr
# attached by code/01_support/setup.R, sourced in tests/testthat/setup.R, and git on the path.

test_that("every relative link in the navigation and documentation pages resolves", {
  markdown_pages <- c(
    here::here("README.md"),
    here::here("data", "DATA_REGISTER.md"),
    list.files(
      here::here("code"), pattern = "^PART_.*\\.md$", recursive = TRUE, full.names = TRUE
    ),
    list.files(
      here::here("documentation"), pattern = "\\.md$", recursive = TRUE, full.names = TRUE
    )
  )
  # An archived protocol page is kept unchanged, so its relative links may no longer resolve
  markdown_pages <- markdown_pages[!grepl("/documentation/archive/", markdown_pages)]
  for (page in markdown_pages[file.exists(markdown_pages)]) {
    link_targets <- str_match_all(read_file(page), "\\]\\(([^)\\s]+)\\)")[[1]][, 2]
    link_targets <- link_targets[!grepl("^(https?:|mailto:|#)", link_targets)]
    link_paths <- str_remove(link_targets, "#.*$")  # drop a section anchor
    for (link_path in link_paths) {
      expect_true(
        file.exists(file.path(dirname(page), link_path)),
        info = paste(link_path, "in", basename(page))
      )
    }
  }
})

test_that("the generated indexes are up to date (Rscript update_indexes.R fixes them)", {
  check_output <- suppressWarnings(system2(
    "Rscript", c(here::here("update_indexes.R"), "--check"), stdout = TRUE, stderr = TRUE
  ))
  expect_null(attr(check_output, "status"), info = paste(check_output, collapse = "\n"))
})

test_that("every Sourced by line names files that source the file", {
  r_files <- list.files(here::here("code"), pattern = "\\.R$", recursive = TRUE)
  for (r_file in file.path("code", r_files)) {
    header <- head(readLines(here::here(r_file), warn = FALSE), 40)
    sourced_by <- grep("^#\\s*Sourced by:", header, value = TRUE)
    named_files <- unique(unlist(str_extract_all(sourced_by, "[A-Za-z0-9_./-]+\\.R\\b")))
    for (named_file in named_files) {
      named_path <- here::here(named_file)
      sources_it <- file.exists(named_path) &&
        grepl(basename(r_file), read_file(named_path), fixed = TRUE)
      expect_true(sources_it, info = paste(r_file, "says it is sourced by", named_file))
    }
  }
})

test_that("every environment variable is in .Renviron.example; shell scripts read no other", {
  code_files <- list.files(
    here::here("code"), pattern = "\\.R$", recursive = TRUE, full.names = TRUE
  )
  code_text <- paste(map_chr(code_files, read_file), collapse = "\n")
  read_pattern <- "(?:Sys\\.getenv|env_or_default)\\(\\s*\"([A-Z0-9_]+)\""
  r_names <- unique(str_match_all(code_text, read_pattern)[[1]][, 2])
  example_text <- read_file(here::here(".Renviron.example"))
  for (r_name in r_names) {
    expect_true(grepl(paste0("(^|\n)", r_name, "="), example_text), info = r_name)
  }
  shell_scripts <- list.files(here::here(), pattern = "\\.sh$", full.names = TRUE)
  for (shell_script in shell_scripts) {
    shell_names <- str_match_all(read_file(shell_script), "\\$\\{([A-Z_][A-Z0-9_]*):-")[[1]][, 2]
    unknown_names <- setdiff(shell_names, r_names)  # read by the shell but not by settings()
    expect_equal(length(unknown_names), 0, info = paste(basename(shell_script), unknown_names))
  }
})

test_that("no tracked file is listed in .gitignore (the private list) or over 50 MB", {
  root <- here::here()
  ignored_but_tracked <- system2(
    "git", c("-C", root, "ls-files", "--cached", "--ignored", "--exclude-standard"),
    stdout = TRUE
  )
  expect_equal(ignored_but_tracked, character(), info = "tracked, though .gitignore lists them")
  tracked <- system2("git", c("-C", root, "ls-files"), stdout = TRUE)
  sizes_mb <- file.size(file.path(root, tracked)) / 1e6
  expect_equal(tracked[which(sizes_mb > 50)], character(), info = "tracked files over 50 MB")
})

# Optional: where figure captions are built from a path literal (R Code Style Guide, Anatomy of a script)
test_that("every fig_*.R and run script names its own path", {
  script_paths <- list.files(
    here::here("code"), pattern = "^(fig|run)_.*\\.R$", recursive = TRUE
  )
  for (script_path in file.path("code", script_paths)) {
    script_text <- read_file(here::here(script_path))
    has_own_path <- grepl(paste0("\"", script_path, "\""), script_text, fixed = TRUE)
    expect_true(has_own_path, info = script_path)
  }
})
