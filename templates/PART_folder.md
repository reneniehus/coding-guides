Up: [project brief](../../README.md)

# code/03_data: load and check inputs

<One paragraph: what this part does, what it hands to the next part, and why.>

**Status:** <running, or "data ready; waiting for the owner's plan"
([plan_objective<N>.md](../../documentation/plan_objective<N>.md))>. A part that waits lists
no planned scripts: its one script is a placeholder entry function that reports the wait and
the data in place, and writes nothing.

**Needs:** data/erviss/<vintage>/ (public); $SURVEY_FULL_PATH (restricted; without it,
data/survey/survey_public_notext.xlsx is used and free-text outputs are skipped);
params$as_of.

## Entry functions (called by code/00_main.R)

- `load_erviss(params)`: ILI and ARI rates per 100 000 by country and ISO week
- `load_survey(params)`: survey answers, one row per country

## Scripts

Generated from each script's header by `Rscript update_indexes.R`; never edited by hand. Run
order is in code/00_main.R (or this part's staged runner); what each script reads and writes is
in its header block.

<!-- generated: scripts; edit the files it lists, then run Rscript update_indexes.R -->
| Script | Purpose | Run |
| --- | --- | --- |
| load_erviss.R | read and check the ERVISS vintage for params$as_of | sourced by code/00_main.R |
<!-- end of generated block -->

## Terms (optional)

Where code names differ from the words a reader uses. Reports and pages use the reader's term;
code and code blocks use the code name.

| Reader's term | Code name | Definition |
|---|---|---|
| surveillance indicator | `series` | one target in one country, such as ILI incidence in Germany |

## Outputs by question (optional)

| Output | Serves (objective or question in the brief) |
|---|---|
| output/figures/<name>.png | <objective N: what it shows> |

## Params used

- `params$as_of`, `params$scope_start`, `params$n_expected_countries`

## Assertions in this part

- <what is checked, and where the run stops>

## Known issues

- <YYYY-MM-DD: issue, or "none">
