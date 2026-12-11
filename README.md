# coe-winprof

Profiling harness for Path of Building, extracted from the `test/ailment-*` branches of `Clement-Fontenaille/PathOfBuilding` (commit `84d01ce2d` of `test/ailment-in-turn`). It measures what a change to the calculation costs on real builds, by counting calls to `calcs.perform` rather than timing them, and writes per-build JSON results and consolidated Markdown/HTML reports.

For now it is specific to one change (default effects of non-damaging ailments); the goal is to make it generic.

## Layout

| Path | Role |
|---|---|
| `bench/AilmentDefaults_spec.lua` | The measure, run by busted inside PoB's headless wrapper. One JSON per build. |
| `bench/report.py` | Reports (Python 3, standard library only): `single` (one branch: overview, then details per build), `details` (a build job's summary), `compare` (several branches side by side). |
| `bench/builds/NN.xml` | The 16 benchmark builds (public characters, level 92–100). |
| `ci/ailment-bench.yml` | GitHub Actions workflow: one job per build, then a report job that also compares with the latest report of every other `test/` branch. |
| `ci/busted-bench-profile.lua` | The `bench` profile to add to PoB's `.busted`. |
| `local/run_any_spec.lua` | Minimal busted shim to run a spec through the local headless harness (`lecture-de-build/environnement/pob/pob.py`), with `SPEC_PATH` pointing to the spec. |

## Using it on a PoB branch

1. Copy `bench/` to the root of the PoB clone (force-add `bench/builds`: PoB's `.gitignore` ignores `Builds/`, case-insensitively on Windows).
2. Add the profile of `ci/busted-bench-profile.lua` to `.busted`.
3. Copy `ci/ailment-bench.yml` to `.github/workflows/`. It runs on pushes to `test/**`.

Locally, without busted: `BENCH_DIR=<path to bench> BENCH_BUILD=09 SPEC_PATH=<path to the spec> python pob.py run <any build.xml> local/run_any_spec.lua`. The local harness forbids writing files from Lua, so the spec also prints each result as a `BENCH_JSON {...}` line.

## What it measures today

For each build, against a Pinnacle boss, with every non-damaging ailment checked and its effect left empty:

- predicted ailments against Pinnacle and Uber, with what they are made of, and the cost of solving them from scratch;
- the node power map (Full DPS, nodes at most 5 points away) and the uniques list (each unique in its first valid slot), once with the predicted values typed in (the baseline) and once left empty;
- for each: comparisons, calls to `calcs.perform` (total, per comparison, distribution, the 20 costliest nodes and uniques), solver evaluations, unsettled solves, indicative times;
- on the trace branch, what stopping the solver after 4 steps would save and cost (`_G.AILMENT_TRACE`).

## What is specific to the ailment change (to generalise)

- **Baseline and variant.** "Typed" versus "predicted" are two configurations of the same code. A generic harness would compare two configurations, or two code versions, given as parameters.
- **Setup per build.** Checking every ailment and setting the boss is hard-coded in `benchBuild`. It should be a scenario: config inputs to set, boss, main skill.
- **Measures.** Node power and the uniques list are generic and reusable as is. The predicted-ailment table and the solver counters (`calcs.solveAilmentDefaults`, `_G.AILMENT_TRACE`) are specific and should become optional probes.
- **Counters.** Counting `calcs.perform` calls by wrapping the function, and per comparison by wrapping the misc calculator, is generic.
- **Reports.** The overview and detail tables name ailment columns; the rest (ratios, distributions, costliest, comparison of branches) is generic.
- **Builds.** The list of builds and their labels is hard-coded in the spec; it could be read from `bench/builds`.
