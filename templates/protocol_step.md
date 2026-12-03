Up: [project brief](../README.md) · Plan: [plan_objective<N>.md](plan_objective<N>.md) · Code: [code/<NN_part>](../code/<NN_part>/PART_<NN_part>.md)

# Protocol: <step, in the reader's words>

**Status:** <feasibility | version N, set YYYY-MM-DD <before any estimate of the target quantity
was read | after feasibility estimates of <which> were seen | after reading version N-1's
results>: <one line on why>.>

*Written by whoever builds the step, from the owner's plan. Owner-level choices come from the
plan or a decisions.md entry; technical choices are marked "(technical)" where they appear. How
this page changes: Repo Practice Guide, Analysis protocols.*

## Estimand

<The question in the reader's words, the quantity, the population and the comparison.>

## Data

<What enters, at which grain; what is left out and why.>

## Design and model

<The model, its terms and why. Constants it fixes live in <code/<NN_part>/<step>_constants.R>.
A change within the version is written on the line it changes:
"*Amendment (YYYY-MM-DD, before | after its estimates):* <what and why>".>

## Checks

<Computation, recovery on simulated data, predictive checks: what passes and what fails.>

## Decision rules

<How results are read and worded; what happens when a check fails.>

## Results

<Empty during feasibility and until the version's stages have run. Then the finding first (what,
how much, compared with what, for which population and period), then the tables and figures it
cites, then caveats. Each number cites a committed table.>

## Feasibility notes

- <YYYY-MM-DD: approach tried, and why it was dropped (one line each; optional)>

## Versions

<A superseded version moves unchanged to archive/protocol_<step>_vN.md, with one first line:
"Superseded by version N+1 on YYYY-MM-DD; its tables and figures are at commit <hash>.">

| Version | Set on | Set after | Page |
| --- | --- | --- | --- |
| 2 | YYYY-MM-DD | reading version 1's results: <one-line reason> | this page |
| 1 | YYYY-MM-DD | feasibility; no estimate of the target quantity read | [protocol_<step>_v1.md](archive/protocol_<step>_v1.md), tables at <commit> |

## References

- <Author A, Author B, Author C, et al. Title. Journal or preprint server, year. [doi:10.xxxx/yyyy](https://doi.org/10.xxxx/yyyy)>
