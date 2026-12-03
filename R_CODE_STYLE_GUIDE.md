# R Code Style Guide

*How should a piece of code read?*

*Version 1.2, 3 December 2026. Maintained in [coding-guides](https://github.com/reneniehus/coding-guides); what changed between versions is in the [changelog](CHANGELOG.md).*

## Purpose and scope

Code should read like a well-kept lab notebook: the comments tell the story, the code tells the steps, and a colleague can follow both without running anything. This guide covers what happens inside an `.R` file or an R chunk of a Quarto document. How the repository around the code is organised is the [Repo Practice Guide](REPO_PRACTICE_GUIDE.md). Where this guide is silent, the [tidyverse style guide](https://style.tidyverse.org) applies.

Four principles sit behind every rule:

1. **Write for the reader six months from now:** usually the author, checking a number before a meeting.
2. **Say why, show what.** Comments carry intent, assumptions and units; code carries the mechanics.
3. **Make wrong data and every data change loud.** Code checks data where it enters, stops on what is wrong, and reports what it read, dropped and wrote.
4. **Prefer explicit code over compact code.** Name the intermediate results, and choose the obvious construct over the clever one.

*Must* is the default, broken only with a comment saying why. *Prefer* is a default that judgement may overrule. Old code is brought in line when it is next touched, not in a sweep.

## Anatomy of a script

Every `.R` file is one of two kinds. A run script is an entry point that reads, transforms and writes. A function file only defines functions and constants for another file to source.

### Header block

- **Must** open every file with a header block. The `+++` banner comes first, with a plain title saying what the file makes. Then:
  - a run script has `Purpose`, `Inputs`, `Outputs`, `Run` and `Part` lines;
  - a function file has `Purpose`, `Sourced by` and `Part`, plus `Outputs` when its functions write.

  `Part` names the file's part page, or `README.md (the project brief)` for 00_main.R, 01_support/, 02_settings/ and test helpers. Test files and files a tool generates carry no header.
- **Must** open the Purpose line with a one-clause summary that ends at the first semicolon or full stop. The part page's generated script table quotes this clause.
- **Must** keep the header true, the `Sourced by` line above all, which the repo-health test checks. Example to avoid: a header claiming the test setup sourced its file; the claim was false, so the file's functions went untested and nobody noticed.
- **Must** write Inputs and Outputs as repo-relative paths, and give each output's grain and units. An input from outside the repo names its environment variable.
- **Prefer** writing a `Sourced by` list of functions as prose (`#             and newest_vintage()`). lintr reports a comment line that holds only calls as commented-out code.

### Run scripts and function files

- **Must** make a run script self-contained: it sources setup.R and the settings itself. `Rscript <path>` from the project root then behaves exactly as sourcing the script from 00_main.R does.
- **Prefer** one order in a run script: header, setup, constants, numbered `|-` steps, writes last.
- **Prefer** `SCRIPT <- "<path>"` and `here::i_am(SCRIPT)` as the first lines of code, with figure captions built from `SCRIPT`. `here::i_am()` errors when the file has moved, so a caption cannot name a stale path.
- **Prefer** that a function file which builds captions names its own path in a string literal inside the function. A shared `SCRIPT` would not work, because each sourced file would overwrite it.
- **Must** let a function file only define functions and constants: sourcing it reads, writes and prints nothing.
- **Prefer**, in a Quarto document:
  - a first chunk that sources setup.R and the settings;
  - a label on every chunk;
  - heavy work in `.R` functions;
  - every path through `here::here()`.

The run script below shows most of this guide at work. `newest_vintage()` is a setup.R helper, shown under Data safety in code.

```r
# +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
### Weekly ILI rates by country #############################################
# +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
# Purpose: one ERVISS ILI series per country, dated by ISO week like hub truth
# Inputs:  data/erviss/<newest vintage on or before params$as_of>/erviss_iliari.csv
#          data/reference/countries.csv (one row per ERVISS country name)
# Outputs: output/tables/ili_by_country_week.csv: one row per country_iso2 x year_week;
#          ili_per_100k per 100 000 sentinel population; NA = not reported
# Run:     Rscript code/03_data/build_ili_weekly.R
# Part:    code/03_data/PART_03_data.md

SCRIPT <- "code/03_data/build_ili_weekly.R"  # this file; named in logs and captions
here::i_am(SCRIPT)
source(here::here("code/01_support/setup.R"))  # packages, conflicts, helpers
source(here::here("code/02_settings/settings_v3.R"))
params <- settings()  # params$as_of comes from AS_OF, default today

# ---- |-0. Constants ----
COUNTRY_FILE <- "data/reference/countries.csv"  # ERVISS country name -> country_iso2
OUT_FILE <- "output/tables/ili_by_country_week.csv"  # one row per country_iso2 x year_week
SUNDAY <- 7L  # ISO weekday, Monday = 1
EXCLUDE <- c(LU = "series alternates 0 and 2200, a reporting artefact")  # iso2 = reason

# ---- |-1. Read the vintage for the as-of date ----
cli_h1("Weekly ILI rates by country, as of {params$as_of}")
erviss_vintage <- newest_vintage("data/erviss", before = params$as_of)  # aborts if none
erviss_rows <- read_csv(
  here::here(erviss_vintage$path, "erviss_iliari.csv"),
  col_types = cols(.default = col_character(), value = col_double()),
  na = c("", "-")  # ERVISS writes "-" for not reported
)
stop_for_problems(erviss_rows)
ili_raw <- erviss_rows |>
  filter(indicator == "ILIconsultationrate", age == "total") |>
  select(country_name = countryname, year_week = yearweek, ili_per_100k = value)
week_span <- paste(range(ili_raw$year_week), collapse = " to ")
cli_alert_info("Vintage {erviss_vintage$vintage}: {nrow(ili_raw)} rows, ISO weeks {week_span}")

# ---- |-2. Code countries and apply exclusions ----
country_lookup <- read_csv(here::here(COUNTRY_FILE), col_types = cols(.default = "c"))
ili_coded <- inner_join(
  ili_raw,
  select(country_lookup, country_name, country_iso2),
  by = join_by(country_name),
  relationship = "many-to-one",   # one code per country name
  unmatched = c("error", "drop")  # every ERVISS name must be known; unused codes may go
)
ili_kept <- filter(ili_coded, !(country_iso2 %in% names(EXCLUDE)))
n_excluded <- nrow(ili_coded) - nrow(ili_kept)
cli_alert_warning("Excluded {n_excluded} row{?s} for {.val {names(EXCLUDE)}}: {EXCLUDE}")

# ---- |-3. Date each row by its ISO week ----
ili_by_country_week <- ili_kept |>
  complete(nesting(country_name, country_iso2), year_week) |>  # a missing report is NA, not 0
  mutate(
    week_end = ISOweek::ISOweek2date(paste0(year_week, "-", SUNDAY)),  # Sunday ending the week
    unit = "per 100 000 sentinel population",
    vintage = erviss_vintage$vintage
  )
stopifnot(
  "every week_end is a Sunday" = all(wday(ili_by_country_week$week_end, week_start = 1) == SUNDAY),
  "one row per country and ISO week" =
    !anyDuplicated(ili_by_country_week[c("country_iso2", "year_week")])
)
n_missing <- sum(is.na(ili_by_country_week$ili_per_100k))
cli_alert_info("{n_missing} country-week{?s} not reported, kept as NA")

# ---- |-4. Write and report ----
write_csv(ili_by_country_week, here::here(OUT_FILE), na = "")
cli_alert_success("Wrote {.file {OUT_FILE}}: {nrow(ili_by_country_week)} rows, {week_span}")
```

## Comments

```r
# ---- |-severity_modulated ----
# Severity after vaccination, assuming no waning
severity_modulated <- function(severity_baseline,  # [a] risk of a severe outcome per infection
                               vaccine_uptake,     # [t, a] fraction vaccinated
                               ve_severe) {        # [1] VE against severe outcomes
  # 1: a vaccinated person keeps (1 - VE) of the baseline risk
  severity_factor <- 1 - vaccine_uptake * ve_severe  # [t, a]
  # 2: scale each age column by its own baseline; m * v would recycle down columns
  severity_by_week_age <- sweep(severity_factor, 2, severity_baseline, `*`)  # [t, a]
  return(severity_by_week_age)
}
```

- **Must** mark each big part with the three-line `+++` banner, and each subsection with `# ---- |-Name ----`. A subsection line must end in four or more dashes, or RStudio will not fold it. Keep to these two outline levels.
- **Must** write comments that say what the code cannot:
  - why a step exists;
  - what it assumes, such as units, grain or week convention;
  - what could be misread, such as a filter that also drops NAs, recycling, or a provisional value.

  A comment that restates a function name is noise. Numbered steps that tell the story of a block are welcome.
- **Must** give every params entry and constant an inline comment saying what it controls, with its unit; for a switch, say what each value does.
- **Prefer** a shape comment on arrays and list fields (`# [t, a]`, and `# [1]` for a scalar), with the letters defined once in setup.R's header. **Prefer** a grain comment wherever a table is created or reshaped: `# one row per country_iso2 x year_week`.
- **Prefer** naming the incident in one line where code guards against a past failure, so a tidy-up does not bring the bug back. **Prefer** writing TODOs as `# TODO(name, YYYY-MM): what and why`.
- **Must** leave no commented-out code, because git keeps it. A one-line usage example, or one line on an approach that lost, is fine.
- **Must** keep identifying data, credentials and machine-specific paths out of comments.

## Naming

A name says what a value holds, at what grain and in what unit.

| Kind | Pattern | Example |
| --- | --- | --- |
| Data object | content_by_grain | `ili_by_country_week`, `draws_by_season` |
| Stage or side-effect function | verb_object | `load_erviss()`, `write_hub_submission()` |
| Constant | UPPER_SNAKE, top of file | `PER_100K`, `QUANTILE_LEVELS` |
| Logical column, count | `is_`, `has_`, `n_` | `is_eu_eea`, `n_reports` |
| One-quantity column | quantity_unit | `ili_per_100k`, `delay_days`, `positivity_prop` |
| Weekly time | fixed names | `week_end` (Sunday), `year_week` (`"2026-W45"`) |
| Daily date | event_date | `onset_date`, `report_date`, `origin_date` |
| Season | fixed names | `season` (`"2026/27"`), `season_week` (1 = W40) |
| Country code | country_system | `country_iso2`, `country_ecdc` |

- **Must** use snake_case. Rename at read only the source names that mislead or are not snake_case (`countryname` to `country_name`, `value` to `ili_per_100k`); keep community schemas, such as the hubverse columns, verbatim.
- **Must** name data objects for their content and grain: `ili_by_country_week`, never `df`, `df2`, `tmp`, `res`, `out` or `final`. `x`, `p` and model symbols are fine in small helpers.
- **Must** put the unit in the name of a column that holds one quantity. Keep proportions (`_prop`, 0 to 1) apart from percentages (`_pct`, 0 to 100). A long table that mixes indicators carries a `unit` column instead.
- **Must** name time columns as in the table, never a bare `date` or `week`.
- **Must** name the code system in a country-code column. Greece is GR in ISO and the hubs, but EL at ECDC and Eurostat, and a join across the two drops it silently.
- **Prefer**:
  - verb_object for stage and side-effect functions, so 00_main.R reads as sentences;
  - UPPER_SNAKE only for values fixed by the method or the source;
  - `is_` or `has_` for logical columns, and `n_` for counts.
- **Prefer** full words over abbreviations (`forecast`, not `fc`), with the project's few abbreviations (ili, wis, ve) listed in setup.R's header. Personal aliases, such as `mlast()` or `g <- glimpse`, belong in `~/.Rprofile`, never in project code.

## Tidyverse grammar

- **Must** use one pipe per repo, the native `|>` in new repos. Name each result at the left margin, never with `%<>%` or `->`.
- **Prefer** one verb per line and about ten steps per pipeline. A longer chain becomes named intermediates.
- **Must** never leave data grouped: use `.by =`, or `summarise(.groups = "drop")`.
- **Must** recode with `case_when(..., .default = )` or `if_else()`, never `ifelse()`, which strips the Date class and coerces types silently.
- **Must** iterate with `map()` and combine with `list_rbind(names_to = )`. Never grow an object with `rbind()` in a loop, and never use `sapply()`, whose return type depends on its input. A pre-allocated for loop is fine for side effects and stepwise state, such as SIR time steps.
- **Prefer** `\(x)` for anonymous functions in new code.
- **Must** deduplicate revisions deliberately: `arrange()` by the stated preference, `distinct()` on the key, and report how many rows were superseded. Which revision survives changes the results.

```r
fits_by_country <- map(
  set_names(params$run_countries),
  \(country_iso2) fit_country(params, ili_by_country_week, country_iso2),
  .progress = "Fitting countries"
)
parameters_by_country <- fits_by_country |>
  map(extract_parameters) |>
  list_rbind(names_to = "country_iso2")

# one row per location x year_week: the newest snapshot wins over earlier revisions
ili_latest <- ili_all_snapshots |>
  arrange(location, year_week, desc(snapshot_date)) |>
  distinct(location, year_week, .keep_all = TRUE)
cli_alert_info("{nrow(ili_all_snapshots) - nrow(ili_latest)} superseded revisions dropped")
```

## Functions

- **Prefer** one job per function, about a screen long.
- **Prefer** `params` as the first argument of every stage function that 00_main.R calls. Small helpers take data first and only the values they need, so they work in a pipe and can be tested without params.
- **Must** take analysis choices (as-of date, countries, thresholds, seed) from params or arguments, never from literals, defaults or `Sys.getenv()`.
- **Must** read nothing hidden: a function uses its arguments and the constants of setup.R, reference.R or its own file. Never use `<<-`.
- **Must** validate where data or settings enter, in stage functions and readers, and fail with `cli_abort()` naming the bad value. Use `rlang::arg_match()` for choices. Internal helpers trust their callers.
- **Must** write `.env$name` inside a dplyr verb when an argument has the same name as a column. `filter(ili, country_iso2 == country_iso2)` compares the column with itself and keeps every row.
- **Prefer** keeping computing and acting apart:
  - computing functions return a tibble of stated grain, or a named list;
  - `plot_`, `write_` and `save_` functions return their object or path invisibly.
- **Prefer** ending settings() with one check of params: required fields present, no unknown fields, valid types and ranges.
- **Prefer** wrapping long safety idioms once in setup.R so that each costs one line: `newest_vintage()`, `muffle_warning()`, `save_figure()`, `load_or_build()`.

```r
# ---- |-fit_country ----
# Fit the SIR model to one country; run_model() maps it over params$run_countries
fit_country <- function(params, ili_by_country_week, country_iso2) {
  country_iso2 <- rlang::arg_match(country_iso2, params$run_countries)
  ili_one_country <- filter(ili_by_country_week, country_iso2 == .env$country_iso2)
  stan_fit <- rstan::stan(
    file = here::here("stan/sir.stan"),
    data = make_stan_data(ili_one_country),
    seed = params$simulation_seed,
    chains = params$n_chains
  )
  return(list(
    stan_fit = stan_fit,             # stanfit with draws of every model parameter
    n_weeks = nrow(ili_one_country)  # [1] country-weeks passed to the fit
  ))
}
```

## Console output

Console output lets a scientist supervise a run: which stage is running, whether the data look right, and what needs attention. The same lines remain afterwards as the run's audit trail.

| Event | Call | Example line in the log |
| --- | --- | --- |
| Stage | `cli_h1()`, `cli_h2()` | `-- 2. Coding countries --` |
| Read | `cli_alert_info()` | Vintage 2026-11-13: 12 340 rows, ISO weeks 2015-W40 to 2026-W45 |
| Dropped | `cli_alert_warning()` | Excluded 96 rows for "LU": series alternates 0 and 2200 |
| Wrote | `cli_alert_success()` | Wrote output/tables/ili_by_country_week.csv: 12 402 rows |
| Unhandled problem | `cli_warn()` | 2 hub files unreadable: ... |
| Fixable failure | `cli_abort()` | Hub clone not found ... i Set HUB_DIR in .Renviron |

- **Prefer** cli for all console output, through the calls in the table.
- **Must** put values into cli messages by interpolation (`{n}`, `{.file {path}}`), never by `paste()` into the template. cli evaluates braces, so a pasted path that contains `{` aborts the run.
- **Must** report:
  - each read: rows, ISO-week range, and the vintage read from the data;
  - each drop: how many rows, which keys and why;
  - each write: the path, the rows and the key range.
- **Must** handle problems by kind:
  - a failure the user can fix stops with `cli_abort()`, naming the value and giving an `i` hint;
  - internal invariants are guarded with named `stopifnot()` conditions;
  - an unhandled problem that may change a result raises `cli_warn()`.
- **Must** muffle only a named, expected warning, around the one call that raises it.
- **Prefer** a progress bar on long loops: `map(..., .progress = "Fitting countries")`.

```r
cli_abort(c(
  "Hub clone not found: {.file {params$hub_dir}}.",
  i = "Set {.envvar HUB_DIR} in {.file .Renviron}; see {.file .Renviron.example}."
))

# ---- |-muffle_warning ----
# Muffle one expected warning, matched on a version-stable fragment of its message
muffle_warning <- function(expr, fragment) {
  withCallingHandlers(
    expr,
    warning = \(w) {
      if (grepl(fragment, cli::ansi_strip(conditionMessage(w)), fixed = TRUE)) {
        invokeRestart("muffleWarning")
      }
    }
  )
}
```

## Data safety in code

Wrong data must stop the run or show up in the log; nothing that changes a result may happen silently.

### Joins, keys and reads

- **Must** declare `relationship =` in every join.
  - When every row must find a partner, use `inner_join(..., unmatched = c("error", "drop"))`.
  - After a `left_join()`, assert that the joined columns hold no NA.
- **Must** join on every key column. Never join on a pasted composite key, and never compare computed doubles with `==`. Key quantile levels on `sprintf("%.3f", as.numeric(output_type_id))`: one hub writes "0.1" and "0.100" for the same level.
- **Must** assert, after every join and before every write, that the key is unique at the stated grain. Address columns by name, never by position.
- **Must** read with:
  - declared column types;
  - `na` set to the source's own missing markers;
  - `readr::stop_for_problems()`, so the run stops on parse problems.
- **Must** check that a field means what its name says before building on it, and report any disagreement in the log and in a committed check table. One hub's `median` disagreed with its own 0.5 quantile in 60% of rows.

```r
# every admissions row must find a population; unused population years may drop
admissions_with_population <- inner_join(
  admissions_by_country_week,
  population_by_country_year,
  by = join_by(country_iso2, iso_year),
  relationship = "many-to-one",
  unmatched = c("error", "drop")
)
```

### Missing values

- **Must** keep three states apart: a reported value, a reported zero and no report. Complete the expected grid with NA, never 0, and count zeros and gaps in separate steps.
- **Must** remember that `filter()` drops rows whose condition is NA. Comment which way each filter goes, and give each `na.rm = TRUE` its reason.

```r
n_zero <- sum(ili_by_country_week$ili_per_100k == 0, na.rm = TRUE)  # reported zeros only
n_gap <- sum(is.na(ili_by_country_week$ili_per_100k))  # not reported
ili_log_axis <- filter(ili_by_country_week, ili_per_100k > 0)  # log axis: zeros and gaps go
cli_alert_info("Log axis leaves out {n_zero} reported zero{?s} and {n_gap} gap{?s}")
```

### Dates and ISO weeks

- **Must** parse dates once, at read.
  - Date each weekly row by `week_end`, the Sunday that ends its ISO week, with `year_week` (`"2026-W45"`) beside it.
  - Convert other conventions once, with `week_end_of()`.
  - Join sources on `year_week`.
- **Must** derive `week_end` from the source's week label when the source carries both a label and a date. In early snapshots, one hub's `truth_date` ran 7 days late, so 2020-W53 and 2021-W01 shared a date.
- **Must** never assume 52 weeks: no `1:52` and no 364-day shift, because 2026 has a W53. Assert weekdays with `wday(x, week_start = 1)`, never `weekdays()`, whose output depends on the locale.
- **Prefer** defining the season once, on ISO weeks: `params$season_start_week <- 40L`, with labels such as `"2026/27"`.

### Vintages, units and randomness

- **Must** apply `params$as_of` to every input, through `newest_vintage()`. No script calls `Sys.Date()` or reads `AS_OF` itself.
- **Must** state which truth vintage forecasts are scored against (as known at each round, or the latest revision) in the log, the caption and the output.
- **Must** check the overlap before splicing two sources: the weeks of overlap and the median relative difference, against a stated tolerance. Write the agreement table.
- **Must** read reference data from one lookup, never from vectors retyped in a script: country codes, EU/EEA membership, population and units. Hand-made exclusions sit in one named vector at the top of the script and are printed on every run.
- **Must** keep a source's rate on the source's own denominator. Aggregate rates as summed numerators over summed denominators, never as a mean of rates.
- **Must** seed randomness from `params$simulation_seed` at each point of use:
  - `seed =` in Stan calls;
  - `withr::with_seed()` for local draws;
  - `furrr_options(seed = )` for parallel maps.
- **Prefer** readr for text, and `write_csv()` with a stated `na`, never `write.csv()`. Write non-ASCII characters in R strings as escapes, such as `"–"`.

```r
# ---- |-read_as_of ----
# As-of date from AS_OF; unset or empty: `default` in dev and refresh runs, an abort in a full run
read_as_of <- function(mode, default = Sys.Date()) {  # mode: "dev", "refresh" or "full"
  as_of_text <- Sys.getenv("AS_OF")
  if (!nzchar(as_of_text) && mode == "full") {
    cli::cli_abort("A full run needs {.envvar AS_OF} (YYYY-MM-DD); none is set.")
  }
  as_of <- if (nzchar(as_of_text)) as.Date(as_of_text, format = "%Y-%m-%d") else default
  if (is.na(as_of)) cli::cli_abort("{.envvar AS_OF} must look like {.val 2026-11-16}.")
  return(as_of)
}

# ---- |-newest_vintage ----
# Newest vintage folder dated on or before `before`; folders are named YYYY-MM-DD
newest_vintage <- function(dir, before) {  # dir: repo-relative source folder; before: Date
  vintage_names <- basename(list.dirs(here::here(dir), recursive = FALSE))
  vintage_dates <- as.Date(vintage_names, format = "%Y-%m-%d")  # NA for any other folder
  is_usable <- !is.na(vintage_dates) & vintage_dates <= before
  if (!any(is_usable)) {
    cli::cli_abort(c(
      "No vintage folder in {.file {dir}} on or before {before}.",
      i = "Fetch or freeze the vintage first; see {.file data/DATA_REGISTER.md}."
    ))
  }
  vintage <- max(vintage_dates[is_usable])
  return(list(
    path = file.path(dir, format(vintage)),  # [1] repo-relative vintage folder
    vintage = vintage  # [1] Date the vintage was delivered or frozen
  ))
}
```

## Plots

- **Prefer** one `theme_project()` and one fixed, named, colourblind-safe palette from setup.R, Okabe-Ito in new projects. Check that every category has a colour: a category missing from `values` is drawn grey without a warning.
- **Must** label axes with their units.
- **Must** caption every figure with the data source, the data vintage and the script that built it. **Prefer** also stating in the caption the rules that shape the figure (exclusions, truncation, the scale rule), built from the tables that hold them.
- **Must** keep ggplot from dropping data silently:
  - zoom with `coord_cartesian()`, never `xlim()` or `ylim()`, which turn values outside the range into NA;
  - draw isolated weekly observations with `geom_point()`, since a point between two gaps vanishes from `geom_line()`;
  - on a log axis, write `ymin = 0`, never `-Inf`;
  - drop degenerate groups yourself, and report how many.
- **Prefer** a free y scale per country for ILI and ARI levels, which are not comparable between countries, and say so in the caption.
- **Prefer** ASCII in plot text (`-`, `+/-`) unless the font is known to carry the glyphs.
- **Must** save with explicit width, height, units, dpi, bg and device, to a `here()` path. Open the rendered file before calling the figure done; some problems show only there.

```r
fig_ili <- ggplot(ili_plot, aes(week_end, ili_per_100k)) +
  geom_line(colour = palette_indicator[["ILI"]]) +
  facet_wrap(vars(country_iso2), scales = "free_y") +  # levels differ by sentinel system
  coord_cartesian(xlim = c(season_start, params$as_of)) +
  labs(
    x = "ISO week (week ending Sunday)",
    y = "ILI consultations per 100 000 sentinel population",
    caption = paste0(
      "Source: ERVISS, data as of ", erviss_vintage$vintage, ". ",
      "Free y scale: levels are not comparable between countries. Built by ", SCRIPT, "."
    )
  ) +
  theme_project()
ggsave(
  here::here("output/figures/ili_by_country.png"), fig_ili,
  width = 16, height = 10, units = "cm", dpi = 300, bg = "white", device = ragg::agg_png
)
```

## Formatting

- **Must** lint every changed file with the committed `.lintr`, copied from [templates/lintr](templates/lintr). lintr is the one authority on formatting: it reports nothing, or each exception carries a comment saying why.
  - It checks:
    - assignment with `<-`;
    - `TRUE` and `FALSE` written in full;
    - double quotes;
    - lines of at most 100 characters;
    - spacing;
    - one pipe;
    - functions to avoid: `setwd()`, `require()`, `sapply()`, `browser()`, `attach()`.
  - Two linters are off. `object_usage_linter` reports helpers sourced from other files as undefined. `indentation_linter` rejects the hanging indents that styler writes.
- **Prefer** styler, `styler::style_file(path, strict = FALSE)`, on changed files only, never across a whole repo. Strict mode would undo the two-space inline comments this guide uses.
- **Must** load packages with `library()` in one `suppressPackageStartupMessages()` block in setup.R, never with `require()`. Resolve conflicts with `conflicted::conflicts_prefer()`, never by re-masking such as `select <- dplyr::select`.
- **Prefer**:
  - attaching the tidyverse components a project uses, rather than `library(tidyverse)`;
  - attaching only packages used throughout, and calling one-off functions as `pkg::fun()`, above all `data.table::fread()`, since data.table masks dplyr and lubridate functions;
  - spelling argument names in full: `units =`, not `unit =`.

```r
# ---- |-Packages ----
suppressPackageStartupMessages({
  library(conflicted)
  library(dplyr)
  library(tidyr)
  library(readr)
  library(purrr)
  library(lubridate)
  library(ggplot2)
  library(cli)
})
stopifnot("dplyr >= 1.1.0 (.by, join_by)" = packageVersion("dplyr") >= "1.1.0")
conflicts_prefer(dplyr::filter, dplyr::select, dplyr::lag, lubridate::wday)
options(warnPartialMatchDollar = TRUE)  # a misspelt params field must not match silently
```

## Habits to avoid

- **Must** never override package functions globally, such as by redefining `ggplot()` or `library()` in setup.R. Write a named wrapper instead, such as `theme_project()`.
- **Must** never call `setwd()` or write absolute or `../` paths. Use `here::here()`, and params for locations on a machine.
- **Must** name every number that encodes a decision that changes results (seeds, tolerances, thresholds, cut-offs, dates, Stan tuning) as a params entry or a commented constant. Unit conversions and plot cosmetics stay inline.
- **Must** never swallow errors with `tryCatch(..., error = function(e) NULL)`. Collect failures with `purrr::safely()` and report them, or let the run fail.
- **Prefer**:
  - a clean state from Rscript or a restarted session, over `rm(list = ls())`;
  - `saveRDS()` of one named object, over `save()` and `load()`;
  - scratch code in the sandbox, over `if (FALSE)` blocks.

```r
read_attempts <- map(set_names(hub_paths), safely(read_hub_file))
failed_paths <- names(keep(read_attempts, \(attempt) !is.null(attempt$error)))
if (length(failed_paths) > 0) {
  cli_warn("{length(failed_paths)} hub file{?s} unreadable: {.file {failed_paths}}")
}
```

## Before committing a script

Run these checks before a change reaches main or feeds a shared table, figure or deliverable. Work in progress on a branch can be pushed freely.

1. The header is true, and `Rscript update_indexes.R` has run if the Purpose summary or the Run line changed.
2. The script runs clean from a fresh session with its Run line, once with warnings as errors: `Rscript -e 'options(warn = 2); source("<path>")'`.
3. The log shows each read, each drop with its reason, and each write.
4. Every join declares its relationship, and keys are asserted unique at the stated grain.
5. Weekly rows carry `week_end` and `year_week`, and every input is filtered by `params$as_of`.
6. Every figure was opened as rendered, with units on its axes and the source, vintage and script in its caption.
7. lintr reports nothing on the file.
