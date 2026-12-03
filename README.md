# Coding guides

Two guides for R analysis projects in infectious-disease epidemiology, kept in one place so that every project links here instead of carrying its own copy.

| Guide | Answers |
| --- | --- |
| [R Code Style Guide](R_CODE_STYLE_GUIDE.md) | How should a piece of code read? |
| [Repo Practice Guide](REPO_PRACTICE_GUIDE.md) | How is the project built and kept healthy? |

The R guide covers what happens inside a `.R` file or a Quarto chunk: layout, comments, names, grammar, functions, console output and plots. The repo guide covers everything around the code: the documentation hierarchy, analysis protocols, folder layout, inputs and outputs, running, reproducibility, tests, git and upkeep.

![The project brief links across to the guides and down to part pages and script headers; every page links back up](assets/documentation_hierarchy.svg)

## Using the guides in a project

**Link, never copy.** A project keeps one pointer page, `documentation/guides/GUIDES.md`, that links here at a tagged version and records when the project was last checked against it. A copy inside a project goes stale the day a guide changes.

**Start new projects from the templates.**

| Template | Becomes, in a project | Holds |
| --- | --- | --- |
| [project_README.md](templates/project_README.md) | `README.md` | the project brief: aim, objectives and their status, scope, parts and Map |
| [PART_folder.md](templates/PART_folder.md) | `code/NN_part/PART_NN_part.md` | one part's status, what it needs, its generated script table and its terms |
| [DATA_REGISTER.md](templates/DATA_REGISTER.md) | `data/DATA_REGISTER.md` | provenance, access, licence and personal data, per source |
| [plan_objective.md](templates/plan_objective.md) | `documentation/plan_<objective>.md` | the owner's plan for one objective: headings only, left empty for the owner |
| [protocol_step.md](templates/protocol_step.md) | `documentation/protocol_<step>.md` | one analysis step's protocol: its status (feasibility or version N), results and versions |
| [open_questions.md](templates/open_questions.md) | `documentation/open_questions.md` | decisions that wait for the owner, with the facts each depends on |
| [GUIDES.md](templates/GUIDES.md) | `documentation/guides/GUIDES.md` | links to these guides, the version followed and the date last checked |
| [script_header.R](templates/script_header.R) | the top of every run script | Purpose, Inputs, Outputs, Run and Part lines |
| [function_file_header.R](templates/function_file_header.R) | the top of every function file | Purpose, Sourced by and Part lines, and Outputs when its functions write |
| [update_indexes.R](templates/update_indexes.R) | `update_indexes.R` | regenerates the brief's page index and each part page's script table from page titles and script headers |
| [test-repo-health.R](templates/test-repo-health.R) | `tests/testthat/test-repo-health.R` | five checks: links resolve, indexes are current, Sourced by lines are true, environment variables are listed, nothing tracked is ignored or over 50 MB |
| [Rprofile](templates/Rprofile) | `.Rprofile` | the dated P3M snapshot for the machine's distribution, then renv |
| [lintr](templates/lintr) | `.lintr` | lint rules that suit a repo of sourced scripts |
| [gitignore](templates/gitignore) | `.gitignore` | session files, the renv library, run manifests, regenerated outputs, private inputs |
| [Renviron.example](templates/Renviron.example) | `.Renviron.example` | every environment variable, its default and its meaning |

## Versions

Each release is a git tag (`v1.0`, `v1.1`, ...), and [CHANGELOG.md](CHANGELOG.md) says what changed and whether projects need to act. A new or changed Must rule, or a changed convention, raises the minor version; wording fixes wait for the next release. A project moves to a new version by checking itself against the changelog entries since its last check, then updating the version and date in its `GUIDES.md`.

## Changing the guides

The markdown files in this repository are the only maintained copy. Propose a change as an issue, or as a pull request that edits the guide directly, and say which rule changes and why. A change that alters a rule carries its CHANGELOG entry in the same pull request.

## Licence

The guides, templates and diagram are licensed under [CC BY 4.0](LICENSE): they may be shared and adapted, including commercially, with attribution. A suitable attribution: "Based on [coding-guides](https://github.com/reneniehus/coding-guides), CC BY 4.0."
