# +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
### Regenerate the indexes that the navigation pages carry ####################
# +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
# Purpose: rewrite the generated blocks, so no list of files is kept by hand; each part page's
#          script table comes from the header of each script in its folder, and the brief's
#          page index from the title of each part page and documentation page. With --check it
#          changes nothing and exits non-zero when a block is out of date (the repo-health
#          test runs it so). Base R only, so it runs before renv is restored.
# Inputs:  README.md; code/**/PART_*.md and the .R and .py files beside them;
#          data/DATA_REGISTER.md; documentation/**/*.md (documentation/archive/ left out)
# Outputs: the generated blocks in README.md and in each code/**/PART_*.md
# Run:     Rscript update_indexes.R, or Rscript update_indexes.R --check
# Part:    README.md (the project brief)

# A generated block sits between these two lines; everything outside them is written by hand
BLOCK_START <- "<!-- generated: %s; edit the files it lists, then run Rscript update_indexes.R -->"
BLOCK_END <- "<!-- end of generated block -->"
HEADER_LINES <- 40L  # a header block ends within the first 40 lines of a file

# ---- |-header_field ----
# The value of one header field ("Purpose", "Run", "Sourced by") with its continuation lines
# joined, or NA when the header has no such field
header_field <- function(lines, field) {
  lines <- head(lines, HEADER_LINES)
  first <- grep(paste0("^#\\s*", field, ":"), lines)[1]
  if (is.na(first)) return(NA_character_)
  value <- sub(paste0("^#\\s*", field, ":\\s*"), "", lines[first])
  following <- first + 1L
  is_continuation <- function(line) {
    grepl("^#\\s{2,}\\S", line) && !grepl("^#\\s*[A-Z][A-Za-z ]*:\\s", line)
  }
  while (following <= length(lines) && is_continuation(lines[following])) {
    value <- paste(value, trimws(sub("^#", "", lines[following])))
    following <- following + 1L
  }
  return(trimws(value))
}

# ---- |-summary_clause ----
# The Purpose line's opening clause, up to its first semicolon or full stop (abbreviations such
# as "et al." do not end it), cut to 140 characters: the summary the R Code Style Guide asks
# every Purpose line to open with
summary_clause <- function(purpose, max_characters = 140L) {
  if (is.na(purpose)) return("(no Purpose line)")
  abbreviations <- c("et al.", "e.g.", "i.e.", "vs.", "cf.")
  for (index in seq_along(abbreviations)) {
    purpose <- gsub(abbreviations[index], sprintf("@%d@", index), purpose, fixed = TRUE)
  }
  clause <- sub("[;.]$", "", sub("([;.])\\s.*$", "", purpose))
  for (index in seq_along(abbreviations)) {
    clause <- gsub(sprintf("@%d@", index), abbreviations[index], clause, fixed = TRUE)
  }
  if (nchar(clause) > max_characters) {
    clause <- paste0(sub("\\s+\\S*$", "", substr(clause, 1L, max_characters)), " ...")
  }
  return(clause)
}

# ---- |-table_cell ----
# Text made safe for a Markdown table cell
table_cell <- function(text) gsub("|", "\\|", text, fixed = TRUE)

# ---- |-script_table ----
# The generated script table of one part page: one row per .R or .py file in its folder
script_table <- function(part_page) {
  folder <- dirname(part_page)
  scripts <- sort(list.files(folder, pattern = "\\.(R|py)$"))
  rows <- vapply(scripts, function(script) {
    lines <- readLines(file.path(folder, script), warn = FALSE)
    run <- header_field(lines, "Run")
    sourced_by <- header_field(lines, "Sourced by")
    how <- if (!is.na(run)) run else if (!is.na(sourced_by)) {
      paste("sourced by", summary_clause(sourced_by))
    } else {
      "(no Run or Sourced by line)"
    }
    paste0(
      "| ", script, " | ", table_cell(summary_clause(header_field(lines, "Purpose"))),
      " | ", table_cell(how), " |"
    )
  }, character(1))
  c("| Script | Purpose | Run |", "| --- | --- | --- |", unname(rows))
}

# ---- |-page_title ----
# The first level-1 heading of a Markdown page, or its file name when it has none
page_title <- function(path) {
  heading <- grep("^# ", readLines(path, warn = FALSE), value = TRUE)[1]
  if (is.na(heading)) basename(path) else sub("^# ", "", heading)
}

# ---- |-page_index ----
# The brief's generated page index: every part page, the data register and every
# documentation page outside documentation/archive/, linked from the root
page_index <- function(root) {
  pages <- c(
    sort(list.files(file.path(root, "code"), pattern = "^PART_.*\\.md$", recursive = TRUE,
                    full.names = TRUE)),
    file.path(root, "data", "DATA_REGISTER.md"),
    sort(list.files(file.path(root, "documentation"), pattern = "\\.md$", recursive = TRUE,
                    full.names = TRUE))
  )
  pages <- pages[file.exists(pages) & !grepl("/documentation/archive/", pages)]
  relative <- substring(pages, nchar(root) + 2L)
  rows <- paste0("| [", relative, "](", relative, ") | ", table_cell(vapply(pages, page_title, "")),
                 " |")
  c("| Page | Title |", "| --- | --- |", rows)
}

# ---- |-replace_block ----
# The page's lines with its generated block named `block` replaced by `content`; NULL when the
# page has no such block
replace_block <- function(lines, block, content) {
  start <- which(lines == sprintf(BLOCK_START, block))
  end <- which(lines == BLOCK_END)
  end <- end[end > start[1]][1]
  if (length(start) != 1 || is.na(end)) return(NULL)
  c(lines[seq_len(start)], content, lines[end:length(lines)])
}

# ---- |-Run ----
script_arg <- grep("^--file=", commandArgs(trailingOnly = FALSE), value = TRUE)
root <- if (length(script_arg) == 1) dirname(sub("^--file=", "", script_arg)) else "."
root <- normalizePath(root)  # the folder this script sits in: the project root
check_only <- "--check" %in% commandArgs(trailingOnly = TRUE)
targets <- c(
  list(list(page = file.path(root, "README.md"), block = "page index",
            content = function(page) page_index(root))),
  lapply(list.files(file.path(root, "code"), pattern = "^PART_.*\\.md$", recursive = TRUE,
                    full.names = TRUE),
         function(page) list(page = page, block = "scripts", content = script_table))
)
problems <- character()
for (target in targets) {
  lines <- readLines(target$page, warn = FALSE)
  updated <- replace_block(lines, target$block, target$content(target$page))
  name <- substring(target$page, nchar(root) + 2L)
  if (is.null(updated)) {
    problems <- c(problems, paste0(name, ": no '", target$block, "' block"))
  } else if (!identical(updated, lines)) {
    if (check_only) {
      problems <- c(problems, paste0(name, ": '", target$block, "' block out of date"))
    } else {
      writeLines(updated, target$page)
      message("updated ", name)
    }
  }
}
if (length(problems) > 0) {
  message(paste(problems, collapse = "\n"))
  if (check_only) quit(status = 1)
}
