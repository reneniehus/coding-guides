# Repo Practice Guide

*How is the project built and kept healthy?*

*Version 1.2, 3 December 2026. Maintained in [coding-guides](https://github.com/reneniehus/coding-guides); what changed between versions is in the [changelog](CHANGELOG.md).*

## Purpose and principles

A healthy project is one that an authorised colleague can clone, read top-down from its brief, and rebuild with one command, without asking its author anything. Seven principles sit behind the rules:

1. **The brief governs.** The root README.md states the aim, the objectives, the parts and their status. Everything else serves a part named there.
2. **Documentation is a hierarchy.** It runs from the brief to part pages to script headers; each level links down and back up. Lists of files are generated, not kept by hand.
3. **Inputs are read-only; outputs are disposable.** Raw data is never edited by hand, and every output can be deleted and rebuilt by code.
4. **One command, one settings object.** A runner rebuilds the project from its inputs, driven by one versioned params list.
5. **Health is routine.** A short health test runs before every push to main, and a full rebuild before every report.
6. **The owner decides.** The repo prepares data, checks and structure. Plans, and the choices that change what is claimed, belong to the project's owner.
7. **Analyses learn in the open.** A protocol may change after its results are seen, as a new numbered version that says why. Only the current version's results stand on top.

*Must* is the default, broken only with a stated reason. A lasting departure goes in the Known departures table of documentation/guides/GUIDES.md; a one-off departure goes in a comment where it happens. *Prefer* is a default that judgement may overrule.

**The core.** Every project, even a one-off analysis, follows the core:
- the brief;
- the code/00_main.R runner;
- one settings_vN.R;
- a read-only data/;
- a .gitignore written before the first commit;
- no private data in a public repo;
- a daily push.

The rest of this guide applies once a project feeds a report or runs for more than a few weeks.

How code inside a file reads is the job of the [R Code Style Guide](R_CODE_STYLE_GUIDE.md).

## Documentation

![One brief governs; every page links down and back up](assets/documentation_hierarchy.svg)

| Level | File | Answers |
| --- | --- | --- |
| 1. Brief | `README.md` | What is the project for, where does each objective stand, what has it found, how is it run, what may be seen? |
| 2. Part page | `code/NN_part/PART_NN_part.md` | What does this part do, what does it need, which scripts does it hold? |
| 3. Script header | Top of each `.R` file | What does this script do, what does it read and write, and how is it run? |

- **Must** keep the project's aim, its objectives (each with its output and status), its scope and its headline findings in the brief itself.
  - Correct any page that disagrees with the brief in the same commit that finds the disagreement; a scope kept on a second page is the part nobody updates.
  - An external copy of the brief is either regenerated from it or marked with the date it was last synchronised.
- **Must** give each piece of information one home, at the level that owns it; higher levels summarise and link. Example to avoid: a brief that copied script lists, and missed three scripts added later.
- **Must** keep one Map table in the brief (path | holds | link) for the top folders and root files. Below it goes the generated page index, which lists every part page, data/DATA_REGISTER.md and every documentation page.
- **Must** give every code part folder a part page named after it, such as code/03_data/PART_03_data.md. The page says what the part needs (inputs with their access level, environment variables, fallbacks) and carries the part's generated script table. Run order lives in 00_main.R or the part's staged runner. What each script reads and writes lives only in its header.
- **Must** open every script with the header that the R Code Style Guide sets; its Part line links up to the part page. Open every page below the brief with an up-link, such as `Up: [project brief](../../README.md)`.
- **Must** reach the guides through documentation/guides/GUIDES.md, which links to this repository at a tagged version and records when the project was last checked against it. Never keep a copy of the guides in a project.
- **Prefer** keeping documentation/ to the pages below, each with one job; any further page needs a reason. Uppercase names mark navigation pages (README.md, PART_\*.md, DATA_REGISTER.md, GUIDES.md); lowercase names mark working pages.

| Page | Holds | Entry shape |
| --- | --- | --- |
| `decisions.md` | Owner decisions, and the technical choices that change a result, each labelled as which | `## YYYY-MM-DD: <decision>`, the label, where it was taken, two lines of why |
| `open_questions.md` | Decisions that wait for the owner, each with the facts it depends on | `## <question>` and its facts with links; deleted when a decisions.md entry closes it |
| `plan_<objective>.md` | One per objective: the analysis plan, written by the owner | The template's headings |
| `protocol_<step>.md` | One per analysis step: how the plan is carried out, at its current version, with that version's results | The template's headings |
| `archive/` | Superseded protocol versions, `protocol_<step>_vN.md` | Reached only from the protocol page's Versions table |
| `findings.md` | Lab notebook: results, data quirks, failures and dead ends | `## YYYY-MM-DD: <finding>`, the output file, the settings or protocol version |
| `reflections.md` | Interpretation, caveats, overclaims to avoid | Dated paragraphs |
| `data_overview.md` | What the data contain and mean: codebook, verified fields, time conventions | One section per source |
| `quickstart.md` | Clone to first result, including the Environment section | Numbered steps |
| `guides/GUIDES.md` | Link to the guides at a tagged version, and the date last checked | Two lines |

- **Must** record failures as fully as successes. Each result, negative result and abandoned approach gets a dated findings.md entry, saying what was tried and why it was dropped. During a protocol's feasibility phase, a one-line note on the protocol page takes the entry's place. Otherwise the next person repeats the dead ends, and the results that survive look stronger than they are.
- **Prefer** plain Markdown for documentation pages. Reports are Quarto (.qmd) documents, never new .Rmd files; they live in a code part and are rendered to output/ or artefact/.
- **Prefer** a CLAUDE.md, where one exists, of at most 20 lines. It points to README.md, the guides, the commands and the never-do list; the list includes "draft no plan, option or recommendation unless the owner asks".

### Generated indexes

No list of files is kept by hand. The root script update_indexes.R, copied unchanged from [templates/update_indexes.R](templates/update_indexes.R), rewrites each block between two marker lines:
- the brief's page index, built from the first heading of each page;
- each part page's script table, built from the opening clause of each script's Purpose line and from its Run or Sourced by line.

Everything outside the markers is written by hand. The script needs base R only.

```markdown
<!-- generated: scripts; edit the files it lists, then run Rscript update_indexes.R -->
| Script | Purpose | Run |
| --- | --- | --- |
| load_erviss.R | read and check the ERVISS vintage for params$as_of | sourced by code/00_main.R |
<!-- end of generated block -->
```

- **Must** run `Rscript update_indexes.R` in any commit that adds, removes or renames a script or page, or that changes a page title or a header's Purpose, Run or Sourced by line. Never edit inside a generated block. The repo-health test fails until the indexes are current.

### Words, numbers and references

- **Must** let every number on a documentation page cite the committed script or table that produces it. A count with no committed source is backed by a committed check, or left out.
- **Must** write results in the reader's words. A term that exists for the code, such as `series` for what readers call a surveillance indicator, appears only in code. Where code names differ from readers' terms, the part page carries a Terms table. Example to avoid: a code name used throughout a report, which the owner then corrected in 16 places.
- **Prefer** opening every statement of a result with the finding alone: what, how much, compared with what, for which population and period. The method and caveats follow on the protocol page.
- **Must** link a paper through its DOI at its first mention on each page, as `[Author et al. 2023](https://doi.org/10.xxxx/yyyy)`. End a page that relies on papers with a References section. Cite the published version where one exists, and the preprint otherwise.
- **Must** mark a reference recalled from memory, whether by a person or an AI assistant, "to check" until its DOI has been opened and matches.

## Plans, decisions and protocols

### The owner decides

Owner-level choices change what is estimated or claimed: the question, the population, the comparison, the outcome, the primary analysis, and how results are worded. Technical choices change only how something is computed: a solver, a basis size, a grid, a file layout, a fix that lets a fit run. Whoever builds the repo, a collaborator or an AI assistant, makes the technical choices and marks them where they are written. Owner-level choices wait for the owner.

- **Must** give each objective a plan page, documentation/plan_\<objective>.md, made from [templates/plan_objective.md](templates/plan_objective.md) and left empty until the owner writes it. Example to avoid: a first build that drafted plan pages with a recommendation per decision, which pre-empted the owner.
- **Must** list each decision that waits for the owner on documentation/open_questions.md, with the facts it depends on, each linked to a committed table or page. Give no options or recommendation unless the owner asks.
- **Must** fix no choice in code or pages that the owner has not made. A part that waits for its plan shows a Status line, and a placeholder entry function that writes nothing.
- **Must** log in decisions.md the owner's decisions, and the technical choices that change a result. Label each entry and say where the decision was taken. Transcribe a decision given in a meeting, a review document or a chat in the same session that receives it. Other technical choices are explained by their commit message.

### Analysis protocols: feasibility, then versions

An analysis learns from its results, and its protocol may change with them, openly. Each analysis step has one protocol page, documentation/protocol_\<step>.md, made from [templates/protocol_step.md](templates/protocol_step.md). The page goes through two phases:
- feasibility, in which the approach is found and only the current page is kept;
- numbered versions, each saying when it was set and what had been seen by then.

Only the current version sits on the protocol page. Superseded versions move one level down, so that results which no longer stand do not crowd the ones that do.

| | Feasibility | Version N |
| --- | --- | --- |
| The page | Rewritten freely; drafts are not kept | Changed by dated amendments, or replaced by version N+1 |
| Committed outputs | None | The summary tables and figures its results cite |
| Fits | Gitignored, overwritten freely | Gitignored, named by version |
| Logged | One line per dropped approach (optional) | One decisions.md entry when it opens; one findings.md entry when its results are read |
| When superseded | Nothing kept | Moved to documentation/archive/ |

- **Must** begin each step in feasibility. Code, models and the page change freely, and nothing is committed to output/. Feasibility is where the dead ends are; keeping each one's protocol and outputs would bury the approach that works.
- **Must** open version 1 once the step runs end to end and its checks pass or have a written reading. The checks cover computation, recovery on simulated data for a new model, and predictive checks. Version 1 states which estimates of the target quantity had been seen by then. A choice made after seeing estimates is legitimate when the page says so; one that hides it is a forking path nobody can see.
- **Must** open a new version for any change to what an estimate means or which estimates are reported: the estimand, the data, the primary model, or a decision rule. A new version may follow from results; it gives its reason in one line.
- **Must** record any other change as a dated amendment on the line it changes, saying whether it came before or after the version's estimates were read:

```markdown
*Amendment (2026-12-02, before its estimates):* the round effect replaces the time smooth in
this sensitivity analysis; with both, the fit did not finish within an hour. (technical)
```

- **Must** archive a superseded version. Move its page unchanged to documentation/archive/protocol_\<step>\_vN.md, adding one first line: "Superseded by version N+1 on YYYY-MM-DD; its tables and figures are at commit \<hash>". The hash is that of the commit checked out at the time.
  - The version's results leave the protocol page and the brief.
  - Git keeps its tables, and the Versions table links to the archived page.
  - The link test skips the archive.

  Example to avoid: a protocol page that carried three versions' results one under another.
- **Must** log one decisions.md entry when a version opens: what changed, why, whose choice it was, and what had been seen. Log one findings.md entry when its results are first read. Feasibility changes and technical amendments need neither. The commit that opens a version is its fixed point; a tag is optional.
- **Prefer** keeping the constants a protocol fixes (variants, priors, basis sizes, numbers of draws) in one constants file beside the step's code, named on the protocol page. A new version is then one diff in one place.

Opening a version takes four edits, in one commit:

1. From version 2 on, move the current page to documentation/archive/ with its Superseded line.
2. On the protocol page, write the Status line (version, date, what had been seen, one line of why). Then change the sections that the version changes, empty the Results, and add the version's row.
3. Add the decisions.md entry.
4. Update the step's constants, and the protocol version that its runner records.

## Folder layout

```text
<name>/
├── README.md               project brief; governs everything
├── CLAUDE.md               optional pointer for AI sessions, 20 lines at most
├── LICENSE                 code licence; required in a public repo
├── <name>.Rproj            opens RStudio at the root, where here() anchors
├── .Rprofile, renv.lock, renv/   dated P3M snapshot and renv; renv/library/ gitignored
├── .Renviron.example       every environment variable, its default and meaning
├── .lintr, .gitignore      lint rules; ignored files, written before the first commit
├── reproduce.sh            one command: inputs to every output and deliverable
├── fetch-<source>.sh       one per external source, if any
├── refresh-<output>.sh     one per recurring update, if any
├── run_tests.R             runs the whole suite; exits non-zero on failure
├── update_indexes.R        regenerates the brief's page index and the part pages' script tables
├── code/
│   ├── 00_main.R           the runner: settings, then each part in run order
│   ├── 01_support/         setup.R (packages, conflicts, theme) and helpers; computes nothing
│   ├── 02_settings/        settings_vN.R, each returning one params list
│   ├── 03_data/            one folder per part, numbered in run order
│   │   └── PART_03_data.md part page
│   └── 99_sandbox/         scratch scripts; never sourced, tested or linted
├── stan/                   Stan models, one per file
├── data/                   inputs only: one folder per source, dated vintages with manifest.json
│   └── DATA_REGISTER.md    provenance, access, licence and personal data per source
├── output/                 everything code writes: tables/ figures/ fits/ cache/ logs/
│   └── frozen/<step>_vN/   committed results too costly to rebuild
├── artefact/               deliverables that leave the project, with manifests/<tag>.json
├── documentation/          the pages in the table above; archive/ for superseded protocols
│   └── guides/GUIDES.md    links to the guides at a tagged version
└── tests/testthat/         unit tests; fixtures/ holds small synthetic data
```

- **Must** add nothing at the root without a Map row.
- **Must** keep the numbered code folders: 00_main.R, then 01_support/, then 02_settings/, then part folders numbered in run order, each number used once. 01_support/ holds definitions only, so sourcing it computes and writes nothing. Name part folders by stage (03_data) or by evidence base (03_survey), one convention per repo.
- **Must** give each top folder one direction of flow. People write code/, stan/ and documentation/. Code reads data/ and writes only output/ and artefact/; the exception is a source's own fetch, freeze or de-identification script.
- **Must** keep each method constant that more than one part needs in one home:
  - reference tables go in a lookup in data/reference/, with a register row;
  - conventions fixed by a source go in code/01_support/reference.R;
  - anything that may change between runs goes in settings().
- **Prefer** file names in lowercase ASCII snake_case, with no spaces, dates, people or "final" in them. Uppercase navigation pages, LICENSE and community formats are the exceptions. Name scripts verb_object.R, such as load_erviss.R or fig_ili_slope.R.
- **Prefer** keeping scratch work in code/99_sandbox/, committed but never sourced. Once a scratch result is used, the script moves into a part, with a header.
- **Prefer** starting a new repo by copying the [templates](templates/), which change together with the guides.

## Inputs

data/ holds only what came from outside the project. Each source has its own folder, every vintage is kept, and every file's origin is written down.

- **Must** never write to data/ from analysis code, and never edit a delivered file by hand. Only three kinds of script write there, each into its own source folder:
  - a fetch script;
  - a freeze script, which copies a dated, unmodified subset of an external clone;
  - a de-identification script.

  Corrections are code, never hand edits.
- **Must** keep each delivered extract, and each download of a source that revises its own history, as a dated vintage folder such as data/erviss/2026-11-13/, never overwritten. The script that writes a vintage also writes its manifest.json: each file's sha256 and row count, the source commits or URLs, and the rules applied. **Prefer** that each loader verifies the vintage against its manifest.
- **Must** give every source a row in data/DATA_REGISTER.md with:
  - what it is and who provides it;
  - its vintages and refresh script;
  - its access level and licence;
  - whether it holds personal data;
  - for an extract of a repository, that repository's commit.

  Before a source, or a table derived from it, enters a public repo, the row confirms that the licence allows it.
- **Must** treat anything that code cannot regenerate as an input, even if it was made in-house, with its own data/ folder and register row.
- **Must** clone external repositories outside the project and locate each through one environment variable read in settings(), defaulting to a sibling folder such as ../hubs/\<repo>. When a source is missing, code stops with a message that names its fetch script.
- **Must** take every date that limits a run from params$as_of, which settings() sets from AS_OF.
  - Without AS_OF, dev and refresh runs use today, or the newest committed vintage when every input is one; a full run stops.
  - Loaders read the newest vintage on or before as_of.
  - The latest week of each series is read off the data, never typed.

  Example to avoid: a script that called Sys.Date() deep inside, and nearly used an open round's provisional ensemble.
- **Prefer** checking, when freezing an extract from a live clone, that it holds nothing newer than as_of. Review the repository's hidden folders first: one hub keeps each round's ensemble membership only in .github/logs/.

### Private and restricted data

- **Must** state each repo's visibility, and who has access, in the brief's Status line. Private is the normal choice for restricted data or unpublished results.
- **Must** keep identifiable data only where everyone with access may see it: in a private repo whose access list matches the data's, or outside the working tree, reached through a variable such as SURVEY_FULL_PATH.
- **Must** share data beyond the people cleared for it only as a de-identified version made and verified by a script. Name the file for its access level (survey_public_notext.xlsx) and list it in the brief's Published / withheld table. Code runs on either version and records in the manifest which one it used.
- **Must** give every derived file the access level of its most sensitive input until a check shows otherwise; this covers tables, figures, logs, caches and syntheses.

## Outputs

- **Must** keep in output/ only what code writes, so deleting it and rerunning brings every file back. quickstart.md states what each reproduce.sh mode needs and rebuilds, including what a bare fresh clone can run.
- **Must** keep fits, caches and logs gitignored. Say in .gitignore, with a comment, which outputs are committed and why: the small summary tables that a deliverable or page needs. Committed outputs change only by regeneration, in the same commit as the change that caused them.
- **Must** commit an analysis step's outputs only from a protocol version, never from feasibility. A superseded version's outputs stay in git history, at the commit its archived page names.
- **Must** commit a result that only a heavy environment can rebuild once per protocol version, compressed, in output/frozen/\<step>\_v\<N>/ with its manifest. An example is forecasts from a pretrained model that needs Python and pinned weights.
- **Must** build every deliverable in artefact/ with a script reachable from ./reproduce.sh, and tag its commit.
  - Print the tag, the settings version and the as-of date in its footer.
  - Commit the file as sent, with a copy of its run manifest in artefact/manifests/\<tag>.json.
- **Prefer**:
  - naming outputs for content and grain, with no version, date or person; deliverables carry their as-of date;
  - leaving a regenerated figure unstaged when only its rendering changed;
  - keeping the console log of each full rebuild in output/logs/.

## Running the project

```r
# +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
### Run the analysis from inputs to deliverables ##################
# +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
# Purpose: wire the parts together in run order; no analysis logic here
# Inputs:  data/ (see data/DATA_REGISTER.md); clones named in .Renviron.example
# Outputs: output/, artefact/, output/run_manifest.json
# Run:     Rscript code/00_main.R, or section by section in RStudio
# Part:    README.md (the project brief)

# ---- |-Set up ----
source(here::here("code", "01_support", "setup.R"))
source(here::here("code", "02_settings", "settings_v2.R"))
params <- settings()

# ---- |-Data ----
source(here::here("code", "03_data", "load_erviss.R"))
ili_by_country_week <- load_erviss(params)

# ---- |-Analysis and figures ----
source(here::here("code", "04_analysis", "fit_sir_model.R"))
sir_fits <- fit_sir_model(params, ili_by_country_week)
source(here::here("code", "05_figures", "draw_all_figures.R"))
draw_all_figures(params, ili_by_country_week, sir_fits)

write_manifest(params, entry_point = "code/00_main.R")
cli_h1("Done")
```

- **Must** keep code/00_main.R as the R entry point for a full run, except for the stages of heavy steps.
  - It opens with a Set up section that builds params.
  - It calls one function per part, with params first.
  - It ends with `write_manifest(params, entry_point)`.

  It stays wiring, and runs section by section in RStudio as well as end to end with Rscript.
- **Must** let ./reproduce.sh reach every script that writes to output/ or artefact/. A script it cannot reach is a bug.
- **Must** keep run settings in one settings() function in code/02_settings/settings_vN.R. It returns one params list, with a comment on every line. Edit the current version until a tag or report uses it, then freeze it; the next change that alters results opens v(N+1).
- **Must** make every switch a param, and read environment variables only inside settings().
  - Treat an empty value as unset: a copied .Renviron.example leaves variables set but empty.
  - Give every variable a project-relative default or a stated fallback, and a line in a committed .Renviron.example. Never commit .Renviron.
  - A shell entry point reads only variables that settings() reads, with the same defaults.
- **Must** run scripts with plain Rscript, never `Rscript --vanilla`, which skips .Rprofile, so renv never activates. Each standalone script sources setup.R and the settings itself, and writes its own manifest.
- **Prefer** one refresh command at the root for each recurring update. It pulls, recomputes and redraws without code edits, and lists what it refreshed.
- **Prefer** opening each shell entry point with:
  - a header saying what it does, its usage and when to run it;
  - `set -euo pipefail` and `cd "$(dirname "$0")"`;
  - prerequisite checks that give a fix hint.
- **Prefer** a cheap mode for frequent runs, such as a rapid fit or a page-only rebuild, recorded in the manifest. Report builds stop unless the mode is "full".

```r
# ---- |-env_or_default ----
# Value of an environment variable; unset and set-but-empty both give the default
env_or_default <- function(name, default) {
  value <- Sys.getenv(name)
  if (nzchar(value)) value else default
}

# ---- |-settings ----
settings <- function() {
  params <- list()
  params$settings_version <- "v2"  # frozen once a tag uses it
  params$mode <- env_or_default("RUN_MODE", "dev")  # dev, refresh or full (report)
  params$as_of <- read_as_of(params$mode)  # final-data cut-off; a full run needs AS_OF
  params$simulation_seed <- 20261113L  # the one seed for every stochastic call
  params$hub_dir <- env_or_default("HUB_DIR", here::here("..", "hubs", "<hub-repo>"))  # clone
  return(params)
}
```

### Heavy steps: staged runners

A step whose fits take more than a few minutes runs in stages. Each stage can then be run, checked and committed alone, and a failure late in the step does not cost the fits before it.

```bash
Rscript code/05_objective1/run_logwis_gam.R design        # the analysis data
Rscript code/05_objective1/run_logwis_gam.R fit primary   # output/fits/logwis_v4_primary.rds
Rscript code/05_objective1/run_logwis_gam.R contrasts     # reads the fits, writes summary tables
```

- **Must** give a heavy step one staged runner, run_\<step>.R, which takes a stage and, where needed, a variant.
  - Each stage reads the fits it needs from output/fits/.
  - Each stage writes its own tables, figures and manifest; the manifest has a `protocol` field naming the version.
  - ./reproduce.sh reaches every stage; 00_main.R runs only the light ones.
- **Must** name each fit by step, version and variant: output/fits/logwis_v4_primary.rds, or logwis_feasibility_primary.rds before version 1. Keep fits gitignored, and commit only the summary tables drawn from them. A fit runs to hundreds of megabytes and changes on every run; its summary table is small, and its diff shows what changed.
- **Prefer** running a long stage from a frozen copy of its runner. Rscript reads a script as it runs, so an edit made in the meantime can break the run halfway:

```bash
cp code/05_objective1/run_logwis_gam.R output/cache/run_logwis_gam_frozen.R
nohup Rscript output/cache/run_logwis_gam_frozen.R fit primary > output/logs/fit_primary.log 2>&1 &
```

## Reproducibility

Any tagged result must be rebuildable on a new machine from its tag, its lock file and its manifest.

- **Must** use renv with snapshot type "implicit", pointed at a dated P3M snapshot for the machine's distribution, as [templates/Rprofile](templates/Rprofile) does.
  - Commit renv.lock, .Rprofile, renv/activate.R and renv/settings.json; gitignore renv/library/.
  - Snapshot in the same commit as any package change.
  - Build the first lock from a library that the dated snapshot can restore.
- **Prefer** having setup.R warn when renv is not active, or when the running R differs in minor version from renv.lock's, and recording `renv_active` in the manifest. Some containers stop activate.R from running without a message.
- **Prefer** adding a package from a machine of another platform with `renv::record()`, at the version the snapshot serves. Leave R's recommended packages out, and let the owner snapshot on the lock's platform.
- **Prefer** provisioning each machine through one mechanism, such as a cloud environment's setup script. Let setup and code tolerate a missing renv.lock, .Renviron, clone or private file, and say which fallback they used.
- **Must** write a run manifest on every run, through one helper, `write_manifest(params, entry_point)`. 00_main.R writes output/run_manifest.json, and each standalone script writes output/manifests/\<script>.json. Manifests are gitignored, except the copy beside each deliverable.

| Field | Filled from |
| --- | --- |
| `entry_point`, `settings_version`, `mode`, `protocol`, `as_of` | the arguments and `params` |
| `git_commit`, `git_dirty`, `tag` | `git rev-parse HEAD`, `git status --porcelain`, `git describe --tags --exact-match` |
| `inputs`, `outputs` | each file read or written, with its sha256; which version of a restricted input was used |
| `clone_shas` | `git -C <clone> rev-parse HEAD` for each external clone |
| `r_version`, `os`, `renv_active` | `sessionInfo()`, `renv::project()` |
| `non_r_steps`, `models` | each step's interpreter, lock sha256 and key packages; each model's revision and training cut-off |
| `started`, `finished` | `Sys.time()` |

- **Must** build outputs that feed a report from a clean working tree, with git_dirty false, so the run can be rebuilt from git: byte-identical for deterministic outputs, and within stated tolerances for MCMC.
- **Must** key every cache by source, vintage and settings version, as in output/cache/erviss_2026-11-13_v2.rds, and let params$regenerate force a rebuild.
- **Prefer** deterministic outputs: sorted rows, a fixed column order, stable rounding, and no timestamps inside data files.

quickstart.md carries an Environment section with:
- the R version;
- the install route, and how to confirm renv is active;
- the provisioning mechanism;
- the environment variables;
- for any non-R step, its interpreter, lock file and where its weights live.

### Non-R steps and pretrained models

- **Must** lock each non-R environment with a hashed lock file at the root, such as uv.lock, or a requirements.txt from `pip-compile --generate-hashes`. Give each such script the same header lines, in its own comment syntax, and let ./reproduce.sh reach it.
- **Must** pin every pretrained model to an exact revision (a commit hash, never "main") as a params entry.
  - Keep its weights outside the repo, in a folder named by a variable such as MODEL_DIR.
  - Give it a register row with its licence and its stated training cut-off. A model trained on data that overlap the evaluation period leaks, and only the cut-off shows it.
- **Prefer** passing data between R and other languages through files in output/ with a stated grain. Run offline once the weights are downloaded (HF_HUB_OFFLINE=1).

## Tests and checks

| Layer | Catches | Where | Runs |
| --- | --- | --- | --- |
| Assertions | New bad data | Inside each `load_*()`, and after filters and joins | Every run |
| Unit tests | Broken logic | `tests/testthat/`, on small fixtures | Before every push or merge to main |
| Regression tests | Unexplained changes in key numbers | `tests/testthat/test-regression.R` | Before every report or tag |
| Repo health | Pages that mislead, files that leak | `tests/testthat/test-repo-health.R` | With the unit tests; may fail on a branch, must pass before main |

- **Must** put each source's data contract inside its load_\*() function, as assertions by column name: required columns, unique keys, allowed values and expected counts. The run stops and prints the offending values.
- **Must** keep unit tests offline and under a minute, on small fixtures or on simulated data with a known truth. Fixtures for private sources are synthetic rows with the real columns, never sampled real rows.
- **Must** keep run_tests.R at the root. It runs the suite in a fresh session and exits non-zero on failure. Run it before every push or merge to main.
- **Must** keep tests/testthat/test-repo-health.R, started from [templates/test-repo-health.R](templates/test-repo-health.R), to five claims that mislead a reader or leak data when false:
  - every relative link resolves;
  - the generated indexes are current;
  - every Sourced by line is true;
  - every environment variable is in .Renviron.example;
  - no tracked file is gitignored or over 50 MB.

  Add a check only after a real failure it would have caught: every check is upkeep on every change. On its first run in one repo, the Sourced by check found seven stale headers.
- **Prefer** unit tests for what is easy to get wrong and expensive to notice: ISO weeks across 53-week years, join keys, rate conversions, exclusion rules. With each bug fix, add a test or assertion that would have caught the bug.
- **Prefer**, once a project feeds reports:
  - a few headline numbers pinned as regression references, with their settings version and as-of date;
  - a smoke test of 00_main.R on fixtures;
  - CI where hosted runners are allowed, running run_tests.R with no secrets.

## Git hygiene

- **Must** write .gitignore before the first commit, and before any data enters the folder. List every private file by exact path, with a comment saying why. Ignoring a file after it was committed does not remove it from history.

```text
# ---- private survey microdata: NEVER commit to a public repo ----
data/survey/survey_full_restricted.xlsx  # free text names countries and institutes
data/survey/redaction_names.csv  # the names make_public_survey.R removes
```

- **Must** never commit secrets or .Renviron; list only their names in .Renviron.example. A secret that reached history must be rotated.
- **Must** commit a LICENSE for the code in every public repo, and state the data licence separately in the brief.
- **Must** keep files over about 50 MB, and external bulk data, out of git. Use git LFS only by a recorded decision.
- **Must** push at the end of every session, and at least daily. Containers get recycled and laptops fail.
- **Prefer**:
  - commit messages that say what changed and why: an imperative subject of about 72 characters, and numbers in the body when results change;
  - one logical change per commit, with its regenerated indexes and outputs;
  - short-lived branches, deleted after merging.
- **Must** audit the full history, contents as well as paths, before a repo goes public, gains a remote, or shares commits with another repo:

```bash
git log --all --oneline -- data/survey/survey_full_restricted.xlsx   # must print nothing
while read -r name; do git log --all --oneline -S"$name"; done < "$PRIVATE_NAMES_FILE"
git stash list; git ls-remote origin 'refs/pull/*'   # GitHub serves these too
```

- **Must** treat private data or secrets that were pushed as disclosed:
  - rewrite history with filter-repo;
  - ask GitHub support to purge cached views and pull-request refs;
  - report to the data owner or DPO;
  - log it in decisions.md.

  A rewrite alone undoes nothing, because GitHub keeps old commits reachable.
- **Must** split redaction into public, generic code (make_public_survey.R) and a private input (the name list), and gitignore only the input. A script that lists the names it removes is a key to reversing the redaction.

## Keeping it healthy

- **Must** call a change done only when all three hold:
  - it runs fresh through its entry point, with committed outputs regenerated;
  - its header is current, and update_indexes.R has run;
  - decisions.md or findings.md has a dated entry, if an owner-level choice, a protocol version or a reported result changed.
- **Must** run the pre-report routine, kept in quickstart.md, before every report or tag:
  1. Full rebuild from a fresh clone, with AS_OF set.
  2. `Rscript run_tests.R` and the regression comparison.
  3. renv is active and in sync with the lock.
  4. lintr on the R files changed since the last tag.
  5. Every protocol the report draws on is at a version, and the brief's headline findings cite that version.
  6. Prune dead scripts, the sandbox, and settings versions no tag uses; keep every data vintage.
- **Prefer**:
  - reading each refresh's log for new exclusions, warnings and dropped rows before committing it;
  - updating packages on purpose, right after a tag, in a commit of their own;
  - moving an existing repo to this layout only when it is next touched for a report, in one "Restructure to house layout" commit.

| Sign of decay | Fix |
| --- | --- |
| Two pages state the same thing differently | The brief wins; correct or delete the other page in the same commit |
| An output that the one command does not rebuild | Wire its script into reproduce.sh, or delete the output |
| A file in the wrong place, or a setting outside params | Move it; one definition, read everywhere |
| A generated index out of date | Run `Rscript update_indexes.R` |
| A superseded protocol version's results beside the current ones | Archive that version's page |
| A plan, option or recommendation the owner did not ask for | Remove it; list the open decision on open_questions.md |
| A number with no committed source, or a code name where readers use another word | Cite its table or remove it; use the reader's term |

## Templates

Start every new page and configuration file from [templates/](templates/); the guides' [README](README.md#using-the-guides-in-a-project) lists what each template becomes. Names such as erviss/, HUB_DIR or fig_ili_slope.R are examples; replace them with the project's own.
