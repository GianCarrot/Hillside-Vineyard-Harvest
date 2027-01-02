# Hillside Vineyard Harvest

> Automated Planning - A.A. 2026-2027, Artificial Intelligence System, University of Trento - Department of Information Engineering and Computer Science (DISI)

<br>

<p align="center">
  <img src="UniTrento_logo_ITA_colore.jpg" alt="University of Trento Logo" width="250"/>
</p>

---

## 👥 Authors 

Gianluca Rota (gianluca.rota@studenti.unitn.it)

---

This workflow covers the PDDL modeling, problem instances, generated plans, and validation pipeline for the **Hillside Vineyard Harvest** scenario.

---

## Table of Contents
- [Hillside Vineyard Harvest](#hillside-vineyard-harvest)
  - [👥 Authors](#-authors)
  - [Table of Contents](#table-of-contents)
  - [Project Overview](#project-overview)
  - [Repository Structure](#repository-structure)
  - [Domain Modeling (`hillside_vineyard_harvest`)](#domain-modeling-hillside_vineyard_harvest)
    - [Types Hierarchy](#types-hierarchy)
    - [Predicates](#predicates)
    - [Actions](#actions)
  - [Base Scenario (`vineyard-p1-instance`)](#base-scenario-vineyard-p1-instance)
    - [Results Analysis](#results-analysis)
  - [Trailers and Load Capacities (`vineyard-p2-instance`)](#trailers-and-load-capacities-vineyard-p2-instance)
    - [Results Analysis](#results-analysis-1)
    - [Scalability \& Solver Comparison](#scalability--solver-comparison)
  - [Environment Setup \& Execution](#environment-setup--execution)
    - [Prerequisites (WSL / Ubuntu)](#prerequisites-wsl--ubuntu)
    - [Installing `planutils`, Fast Downward, OPTIC, and VAL](#installing-planutils-fast-downward-optic-and-val)
    - [Running Fast Downward (`seq-sat-lama-2011`)](#running-fast-downward-seq-sat-lama-2011)
    - [Reproducing the Scalability Tests (WSL / Ubuntu)](#reproducing-the-scalability-tests-wsl--ubuntu)
  - [Plan Validation (VAL)](#plan-validation-val)
    - [Execution (WSL / Ubuntu)](#execution-wsl--ubuntu)
  - [HTN Planning (HDDL)](#htn-planning-hddl)
    - [Results Analysis](#results-analysis-2)
    - [Execution (WSL / Ubuntu)](#execution-wsl--ubuntu-1)
  - [Temporal Planning (PDDL 2.1)](#temporal-planning-pddl-21)
    - [Key Features](#key-features)
    - [Duration Rationale](#duration-rationale)
    - [Results Analysis](#results-analysis-3)
    - [Execution (WSL / Ubuntu)](#execution-wsl--ubuntu-2)
    - [Plan Validation (VAL)](#plan-validation-val-1)
  - [Robotic Integration (ROS 2 \& PlanSys2)](#robotic-integration-ros-2--plansys2)
    - [Environment \& Dependencies](#environment--dependencies)
    - [Package Structure \& Files Created](#package-structure--files-created)
    - [Domain Adaptations \& Node Logic](#domain-adaptations--node-logic)
    - [Build \& Execution (WSL / Ubuntu)](#build--execution-wsl--ubuntu)
    - [Results Analysis](#results-analysis-4)
  - [Summary Comparison](#summary-comparison)

---

## Project Overview

The **Hillside Vineyard Harvest** domain models a collaborative robotic harvest in a hillside vineyard composed of flat and steep tracks connecting:
- **Locations**: `cellar-yard`, `wash-station`, `valley-plot`, `north-terrace`, `south-terrace`, `fermentation-hall`, and `junction`.
- **Agents**:
  - **Picker** (`picker`): harvests grape varieties from vineyard rows into clean, empty crates and can traverse both flat and steep tracks.
  - **Hauler** (`hauler` / `tracked-hauler`): transports crates between locations, pours harvested grapes into fermentation tanks, and washes dirty empty crates at the wash station. Only `tracked-hauler` agents are allowed to traverse steep tracks.

---

## Repository Structure

```text
Hillside-Vineyard-Harvest/
├── README.md
├── problem1/
│   ├── domain.pddl
│   ├── problem1.pddl
│   ├── sas_plan.1
│   ├── sas_plan.2
│   └── sas_plan.3
├── problem2/
│   ├── domain.pddl
│   ├── problem2.pddl
│   ├── sas_plan.1 .. sas_plan.4
│   └── scalability/
│       ├── problem2_medium.pddl
│       ├── problem2_large.pddl
│       ├── plan_medium_lama.txt
│       ├── plan_large_lama.txt
│       ├── log_medium_lama.txt
│       ├── log_medium_opt.txt
│       ├── log_large_lama.txt
│       └── log_large_opt.txt
├── problem3/
│   ├── domain.hddl
│   ├── problem3.hddl
│   ├── PANDA.jar
│   └── solution_problem3.txt
├── problem4/
│   ├── domain.pddl
│   ├── problem4.pddl
│   ├── solution_problem4.txt
│   └── plan_p4_clean.txt
└── problem5/
    ├── launch_log.txt
    ├── terminal_log.txt
    ├── solution_problem5.txt
    └── vineyard_ws/
        └── src/
            └── vineyard_plansys2/
                ├── CMakeLists.txt
                ├── package.xml
                ├── config/
                ├── include/
                ├── launch/
                │   └── commands.txt
                │   └── vineyard_launch.py
                ├── pddl/
                │   ├── domain.pddl
                │   └── problem4_ROS.pddl
                └── src/
                    └── fake_action_node.cpp
```
                  
---

## Domain Modeling (`hillside_vineyard_harvest`)

The domain (`domain.pddl`) adheres to classical planning with the following requirements:
```pddl
(:requirements :strips :typing :negative-preconditions :equality)
```

### Types Hierarchy
- `location`: vineyard plots, cellar yard, wash station, fermentation hall, junction.
- `vineyard-row`: single harvestable row belonging to a location and containing one grape variety.
- `crate`: transport container that can be empty/full and clean/dirty.
- `variety`: grape varieties (e.g., `nebbiolo`, `barbera`, `dolcetto`, `moscato`).
- `tank`: fermentation tanks located in the fermentation hall.
- `picker`: harvesting robot.
- `hauler`: generic transport robot.
  - `tracked-hauler - hauler`: subtype authorized to traverse steep tracks.

### Predicates
- **Static topology**: `flat-track-connected`, `steep-track-connected`, `is-wash-station`.
- **Positions**: `picker-at`, `hauler-at`, `tank-at`, `crate-at`, `vineyard-row-at`.
- **Row state**: `vineyard-row-harvested`, `vineyard-row-variety`.
- **Crate state**: `crate-contains-variety`, `is-crate-empty`, `is-crate-clean`.
- **Tank state**: `tank-contains-variety`.
- **Hauler state**: `hauler-has-crate`, `is-hauler-empty`.

### Actions
- **Picker**:
  - `move-picker-flat` / `move-picker-steep`: move across flat or steep tracks.
  - `harvest-vineyard-row`: harvest an unharvested row into a clean, empty crate at the same location.
- **Hauler**:
  - `move-hauler-flat`: move any `hauler` along flat tracks.
  - `move-hauler-steep`: move **only** a `tracked-hauler` along steep tracks.
  - `load-crate-onto-hauler` / `unload-crate-from-hauler`: load/unload a single crate at the current location.
  - `unload-crate-into-tank`: pour grape variety from a carried crate into a tank; leaves the crate empty and dirty (`not is-crate-clean`).
  - `wash-crate`: clean an empty, dirty crate carried by a hauler at the `wash-station`.

---

## Base Scenario (`vineyard-p1-instance`)

- **Objects**: 7 locations, 6 vineyard rows (2 per plot), 2 crates (`c1`, `c2`), 4 grape varieties, 4 tanks (`t1`–`t4`), 1 picker (`p1`), and 1 tracked hauler (`h1`).
- **Initial State**:
  - All crates start clean and empty at `cellar-yard`.
  - `h1` starts empty at `cellar-yard`; `p1` starts at `valley-plot`.
  - All vineyard rows are unharvested (Closed World Assumption).
- **Goal**:
  - `t1` contains `nebbiolo`; `t2` contains `barbera` and `dolcetto`.
  - `h1` and both crates (`c1`, `c2`) end at `cellar-yard`, with all crates clean.

---

### Results Analysis

Fast Downward (`seq-sat-lama-2011`) parsed and solved `problem1.pddl` in under **0.07s**, demonstrating a clear anytime improvement in plan quality. Across three search iterations, the planner reduced the total plan cost from **59** down to **40 steps** (a **32.2% reduction**):

| Plan File | Search Phase | Plan Cost / Length | Improvement vs. Initial | Crates Used |
| :--- | :--- | :---: | :---: | :---: |
| `sas_plan.1` | `lazy_greedy` | 59 steps | Baseline | `c1`, `c2` |
| `sas_plan.2` | `lazy_wastar` | 46 steps | -13 steps (-22.0%) | `c1` |
| `sas_plan.3` | `lazy_wastar` | **40 steps** | **-19 steps (-32.2%)** | `c1` |

The first solution (`sas_plan.1`, produced by `lazy_greedy`) focuses on reaching the goal as quickly as possible rather than minimizing cost. As a result, it deploys both crates (`c1` and `c2`), introducing unnecessary loading, unloading, and washing operations. During the subsequent weighted A* (`lazy_wastar`) iterations, the planner discovers a more compact strategy: by leaving `c2` unused at the `cellar-yard`, it can fulfill all blend recipes by cycling a single crate (`c1`) through the vineyard. In the best plan (`sas_plan.3`, 40 steps), `c1` is first used to harvest `dolcetto` at the `valley-plot`, which is poured into `t2` and followed by a wash cycle at the `wash-station`. The same crate is then reused for `nebbiolo` from the `north-terrace` (poured into `t1`) and washed again, before completing the final harvest of `barbera` from the `south-terrace` (poured into `t2`). After one last stop at the `wash-station`, both `h1` and the clean crate `c1` return to the `cellar-yard`, meeting `c2`, which remained clean and parked there throughout the mission.

---

## Trailers and Load Capacities (`vineyard-p2-instance`)

- **Objects**: 7 locations, 4 vineyard rows (`r-n1`, `r-s1`, `r-v1`, `r-v2`), 2 crates (`c1`, `c2`), 4 grape varieties (`nebbiolo`, `barbera`, `dolcetto`, `moscato`), 4 tanks (`t1`–`t4`), 2 pickers (`p1`, `p2`), 1 tracked hauler (`h-tracked` with trailer `tr1`, capacity `n2`), and 1 wheeled hauler (`h-wheeled` with trailer `tr2`, capacity `n3`).
- **Initial State**:
  - All crates start clean and empty at `cellar-yard`.
  - `h-tracked` and `h-wheeled` start at `cellar-yard` with empty trailers (`trailer-load n0`).
  - `p1` starts at `valley-plot`; `p2` starts at `north-terrace`.
- **Modeling & Optimization Notes**:
  - Trailer capacity is enforced symbolically via the `next` predicate (`n0` → `n1` → `n2` → `n3`) without numeric fluents.
  - Compared to an initial instance with 4 crates and 6 rows, keeping 2 crates (`c1`, `c2`) and 1 row per required variety (`r-n1`, `r-s1`, `r-v1`, `r-v2`) reduces state-space symmetry and avoids excessive memory consumption during `lazy_wastar` optimization.
- **Goal**:
  - `t1` contains `nebbiolo`; `t2` contains `barbera` and `dolcetto`; `t3` contains `moscato`.
  - Both haulers (`h-tracked`, `h-wheeled`) and both crates (`c1`, `c2`) end at `cellar-yard`, with all crates clean.

---

### Results Analysis

Fast Downward (`seq-sat-lama-2011`, executed with a **60s time limit** for reproducibility since `repeat_last=true` keeps searching indefinitely) generated four progressively improved plans for `problem2.pddl`, cutting the total cost from **62** down to **39 steps** (a **37.1% reduction**). All four solutions were formally verified as valid by **VAL**:

| Plan File | Plan Cost / Length | Improvement vs. Initial | VAL Status | Final Value |
| :--- | :---: | :---: | :---: | :---: |
| `sas_plan.1` | 62 steps | Baseline | Plan valid | `62` |
| `sas_plan.2` | 49 steps | -13 steps (-21.0%) | Plan valid | `49` |
| `sas_plan.3` | 43 steps | -19 steps (-30.6%) | Plan valid | `43` |
| `sas_plan.4` | **39 steps** | **-23 steps (-37.1%)** | Plan valid | **`39`** |

Despite the higher structural complexity of the extended scenario, which introduces two haulers, two pickers, symbolic trailer load counters, and four required grape varieties instead of three, the planner follows the same anytime refinement pattern observed in the first scenario. Starting from an initial feasible plan of cost 62, the search iteratively prunes redundant actions down to 39 steps, achieving an even steeper relative reduction (-37.1% compared to -32.2% in `vineyard-p1-instance`). Interestingly, even though this instance must deliver an extra grape variety (`moscato` into `t3`), its best plan is **1 step shorter** than Problem 1's best solution (39 vs. 40 steps). This improvement stems directly from the domain extensions: `unload-crate-into-tank` can now pour grapes directly from the trailer (`crate-on-trailer`), skipping the extra ground-unloading action required in the base formulation. At the same time, distributing the workload across two pickers (`p1` at `valley-plot` and `p2` at `north-terrace`) and two specialized haulers (`h-tracked` for steep terraces and `h-wheeled` with capacity `n3` for flat tracks) significantly reduces unnecessary travel across the central `junction`. As confirmed by **VAL**, all four generated plans are formally valid and respect every domain constraint: only `h-tracked` traverses the steep tracks leading to `north-terrace` and `south-terrace`, trailer loads stay strictly within their symbolic capacities (`n0`–`n2` and `n0`–`n3`), dirty crates are washed before reuse, and both haulers and clean crates return to the `cellar-yard` at the end of the mission.

### Scalability & Solver Comparison

To assess scalability, two larger instances of `problem2.pddl` were tested in **Fast Downward** with a **60s time limit**, comparing **`lama-first`** (satisficing) against **`seq-opt-lmcut`** (optimal A*):

- **Medium (`problem2_medium.pddl`):** 6 vineyard rows, 4 crates, 2 pickers, 2 haulers/trailers (472 operators).
- **Large (`problem2_large.pddl`):** 8 vineyard rows, 6 crates, 3 pickers, 3 haulers/trailers (1,058 operators).

| Instance | Configuration | Status | Plan Cost | Expanded States | Search Time | Total Time |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: |
| **Medium** | `lama-first` | Solved | 54 | 289 | 0.010s | 0.024s |
| **Medium** | `seq-opt-lmcut` | Timeout | Not Estimated | 110325 | >60s | >60s |
| **Large** | `lama-first` | Solved | 45 | 487 | 0.015s | 0.030s |
| **Large** | `seq-opt-lmcut` | Timeout | Not Estimated | 11305 | >60s | >60s |

While `lama-first` solves both scaled instances in under **0.03s**, the optimal `seq-opt-lmcut` configuration hits the 60s timeout on both due to the combinatorial growth of the state space. Notably, `lama-first` produces a shorter plan on **Large** (45 steps) than on **Medium** (54 steps) because adding `p3` directly at `south-terrace` removes the extra picker travel required in Medium.

## Environment Setup & Execution

### Prerequisites (WSL / Ubuntu)
- Python 3 + `planutils`
- `apptainer` (for running the Fast Downward container)
- `unzip` (for installing VAL)

### Installing `planutils`, Fast Downward, OPTIC, and VAL

```bash
# 1. Install planutils (if not already available)
pip install planutils

# 2. Install solvers and validator (if not already available)
planutils install downward
planutils install optic
planutils install val
```

### Running Fast Downward (`seq-sat-lama-2011`)
From the `problem1/` or `problem2/` directory, set the Apptainer image path and run Fast Downward:

```bash
AppPATH=$HOME/.local/lib/python3.14/site-packages/planutils/packages/downward/downward.sif

# Problem 1
cd problem1/
timeout 60 apptainer run $AppPATH --alias seq-sat-lama-2011 domain.pddl problem1.pddl

# Problem 2
cd problem2/
timeout 60 apptainer run $AppPATH --alias seq-sat-lama-2011 domain.pddl problem2.pddl
```

*(Note: Because `seq-sat-lama-2011` is an anytime planner configured with `repeat_last=true`, it keeps searching after finding valid solutions until interrupted. Prefixing the command with `timeout 60` ensures reproducible runs without manual `Ctrl+C` interruption. Alternatively, use `--alias lama-first` to stop immediately after the first valid plan:)*

```bash
apptainer run $AppPATH --alias lama-first domain.pddl problem1.pddl
```

### Reproducing the Scalability Tests (WSL / Ubuntu)
From the `problem2/` directory, run Fast Downward with a **60s budget** (`timeout 60`) for each instance and solver configuration. Passing `--plan-file` redirects plan output to `scalability/` so that the existing `sas_plan.*` files in `problem2/` are preserved:

```bash
# Medium instance
timeout 60 apptainer run $AppPATH --alias lama-first \
  --plan-file scalability/plan_medium_lama.txt domain.pddl scalability/problem2_medium.pddl > scalability/log_medium_lama.txt

timeout 60 apptainer run $AppPATH --alias seq-opt-lmcut \
  --plan-file scalability/plan_medium_opt.txt domain.pddl scalability/problem2_medium.pddl > scalability/log_medium_opt.txt

# Large instance
timeout 60 apptainer run $AppPATH --alias lama-first \
  --plan-file scalability/plan_large_lama.txt domain.pddl scalability/problem2_large.pddl > scalability/log_large_lama.txt

timeout 60 apptainer run $AppPATH --alias seq-opt-lmcut \
  --plan-file scalability/plan_large_opt.txt domain.pddl scalability/problem2_large.pddl > scalability/log_large_opt.txt
```

## Plan Validation (VAL)

To formally verify that the generated classical plans respect all domain preconditions, effects, typing rules, and symbolic capacity constraints, all solutions for **Problem 1** and **Problem 2** were validated using **VAL** (`Validate`).

### Execution (WSL / Ubuntu)
From the `problem1/` or `problem2/` directory, run VAL against the domain, problem, and generated plan file:

```bash
VAL_PATH=$HOME/.local/lib/python3.14/site-packages/planutils/packages/val/bin/Validate

# Example validating the generated plans
$VAL_PATH domain.pddl problem{1,2}.pddl sas_plan.{1,2,3,4}
```

---

## HTN Planning (HDDL)

- **Hierarchical Decomposition:** Models the harvest workflow using compound tasks (`deliver_variety`, `ensure_crate_ready`, `finalize_crate`, `get_hauler_to`, `get_picker_to`), ordered subtasks (`totally ordered = true`), and domain methods grounded on the same physical and hygiene constraints as the trailer-extended formulation.
- **Loop-Free Navigation (No `noop` Actions):** Replaces explicit `noop-picker` and `noop-hauler` actions with empty base-case methods (`m_picker_already_there`, `m_hauler_already_there`) and cycle-prevention bookkeeping (`mark-*-visited` / `unmark-*-visited`).
- **Complete Goal Satisfaction (`finalize_crate`):** After all four deliveries, `finalize_crate` ensures every crate ends clean, empty, and unloaded on the ground at `cellar-yard`, matching the full final goal of `problem2.pddl`.
- **Valid vs. Optimal:** Generates a valid plan of **132 primitive actions** (`solution_problem3.txt`, out of 187 modifications including 55 decompositions) that fulfills all tank recipes (`nebbiolo`, `barbera`, `dolcetto`, `moscato`), cleans and unloads `c1` at `cellar-yard`, and leaves both haulers and both clean crates at `cellar-yard`.

### Results Analysis

Using A* search with the `hhRelaxedComposition-with-hFF-EQ` heuristic, **PANDA** solves the instance in **1,282 ms** of search time (**3,360 ms** total, **37,623** search nodes, **265.7 MB** peak memory):

| Metric | Classical PDDL (`problem2`, best) | HTN / HDDL (`problem3`) |
| :--- | :---: | :---: |
| **Plan Length** | **39 actions** | 132 primitive actions* (46 domain) |
| **Crates Used** | `c1`, `c2` | `c1` (with `c2` idle at `cellar-yard`) |
| **Haulers Used** | `h-tracked` | `h-tracked` (+ parked `h-wheeled`) |
| **Wash Cycles** | 2 | 4 |
| **No-op Actions** | 0 | 0 (empty subtasks replace `noop`) |

*\*Breakdown of the 132 primitive actions reported by PANDA: **46 actual domain actions**, **28 cycle-prevention bookkeeping actions** (`mark-*-visited` / `unmark-*-visited`), and **58 internal `SHOP_method..._precondition` checks**.*

> **Why `SHOP_method..._precondition` appears in the plan:** Following the **SHOP** (*Simple Hierarchical Ordered Planner*) paradigm, HDDL methods declare explicit state preconditions. During parsing, PANDA enables `CompileSHOPMethods` to translate each method precondition into a dummy primitive action placed at the start of its subtasks. This lets the progression search verify method applicability using the same mechanism as regular primitive actions, which increases the reported total of 132 actions.

As expected in satisficing HTN planning, the solver prioritizes **hierarchical validity** over global plan optimization. Unlike Fast Downward's anytime refinement (`seq-sat-lama-2011`), which actively minimizes action count, the HTN planner accepts the first decomposition that satisfies all compound tasks and domain constraints:

- **Harvest and Finalization Sequence:** Using a single crate (`c1`) and a single hauler (`h-tracked` with `tr1`), the plan executes four sequential delivery cycles followed by final crate sanitization and unloading:
  1. `nebbiolo` from `r-n1` (`north-terrace`, picked by `p2`) → `t1` → `wash-station`
  2. `barbera` from `r-v1` (`valley-plot`, picked by `p1`) → `t2` → `wash-station`
  3. `dolcetto` from `r-v2` (`valley-plot`, picked by `p1`) → `t2` → `wash-station`
  4. `moscato` from `r-s1` (`south-terrace`, picked by `p1`) → `t3` → `wash-station` → `cellar-yard` (unloaded clean)
- **Final State:** After unloading `moscato` into `t3`, `m_finalize_crate_dirty_on_trailer` takes `c1` to `wash-station`, washes it, returns to `cellar-yard`, and unloads it onto the ground. `c2` remains clean and unloaded at `cellar-yard` (`m_finalize_crate_done`), while both `h-tracked` and `h-wheeled` end parked there (`m_hauler_already_there`).
- **Observed Sub-optimality:** Relying exclusively on `c1` and `h-tracked` introduces redundant travel across `junction` and forces four separate trips to `wash-station`. These inefficiencies reflect the trade-off between **explicit procedural control** in HDDL methods and **automated optimization** in classical/temporal planners.

### Execution (WSL / Ubuntu)
From the `problem3/` directory, run the PANDA HTN planner on the HDDL domain and problem files:

```bash
# Run PANDA with the built-in HDDL parser
java -jar PANDA.jar -parser hddl domain.hddl problem3.hddl > solution_problem3.txt
```
---

## Temporal Planning (PDDL 2.1)

The trailer-extended scenario is reformulated using **PDDL 2.1** (`:durative-actions`) and solved with **OPTIC** to enable concurrent execution across heterogeneous robots.

### Key Features
- **Concurrent Execution:** Enables parallel coordination across both pickers (`p1`, `p2`) and both haulers (`h-tracked`, `h-wheeled`) using explicit mutex predicates (`picker-free`, `hauler-free`) locked at action start and released at action end.
- **Inversion Predicates:** Because OPTIC does not support ADL negative preconditions, they are replaced with positive predicates initialized in the problem file (`vineyard-row-unharvested`, `is-crate-dirty`, `trailer-not-full`).
- **Domain Optimizations:**
  - `harvest-vineyard-row-on-trailer`: allows harvesting directly into a clean, empty crate resting on a hauler's trailer, removing redundant unload/reload cycles at the vineyard plots.
  - **Symmetry reduction:** keeps 2 crates (`c1`, `c2`) instead of 4 to avoid combinatorial explosion during forward-chaining search.

### Duration Rationale
Each action is assigned a proportional duration (abstract time units, roughly corresponding to minutes) to reflect relative operational complexity:
- **Flat vs. steep traversal (`10` vs. `20`):** Steep terraced tracks take twice as long as flat tracks ($2\times$ ratio) due to slower speeds and tighter navigation on slopes.
- **Harvesting (`15`):** Longer than flat travel (`10`) because of picking manipulation, yet shorter than steep traversal (`20`), encouraging parallel overlap with transport tasks.
- **Crate washing (`8`):** Requires dedicated rinsing and draining at the `wash-station`.
- **Pouring into a tank (`6`):** Slightly slower than basic loading/unloading (`5`) due to alignment and emptying into the tank.
- **Loading and unloading (`5`):** Fastest atomic crate transfer, serving as the baseline unit for handling.

### Results Analysis

**OPTIC** was selected for its native support of PDDL 2.1 `:durative-actions`, its integration with `planutils` / `Apptainer`, and the `-N` flag for fast satisficing runs. It evaluated **11,674 states** and produced a valid concurrent plan in **12.15s** with a total makespan of **473.046** time units:

| Metric | Value |
| :--- | :---: |
| **Planner** | OPTIC (`-N`) |
| **States Evaluated** | 11674 |
| **Search Time** | **12.15s** |
| **Makespan (Cost)** | **473.046** |
| **Haulers Used** | `h-tracked`, `h-wheeled` |
| **Crates Used** | `c1`, `c2` |
| **Wash Cycles** | 4 (2 per crate) |

Unlike the HTN solution (where `h-wheeled` stayed idle), the temporal plan coordinates **both haulers and both pickers in parallel** right from `t=0.000`. All four tank recipes are fulfilled (`t2`: `barbera` at `205.016` and `dolcetto` at `424.041`; `t1`: `nebbiolo` at `245.020`; `t3`: `moscato` at `414.039`), and both haulers and clean crates return to `cellar-yard`. Because the `-N` flag stops at the first valid solution, the makespan trades global optimality for speed, leaving a few redundant early maneuvers (such as `p1` and `p2` swapping positions and an initial empty trip by `h-tracked`).

### Execution (WSL / Ubuntu)
From the `problem4/` directory, run OPTIC via Apptainer with `-N` and strip carriage returns (`\r`) so the output file renders cleanly:

```bash
VALOptic=$HOME/.local/lib/python3.14/site-packages/planutils/packages/optic/optic.sif

apptainer run $VALOptic -N domain.pddl problem4.pddl | tr -d '\r' > solution_problem4.txt
```

### Plan Validation (VAL)

To validate the temporal plan with **VAL**, first strip OPTIC's header/summary lines so that only timestamped actions remain, then run `Validate` with the `-t 0.001` temporal tolerance (needed for OPTIC's incremental $\epsilon$ offsets):

```bash
grep -E '^[0-9]+\.[0-9]+:' solution_problem4.txt > plan_p4_clean.txt

$VAL_PATH -v -t 0.001 domain.pddl problem4.pddl plan_p4_clean.txt
```

---

## Robotic Integration (ROS 2 & PlanSys2)

The temporal planning is integrated into a robotic execution framework using **ROS 2 (Lyrical)** and **PlanSys2**, bridging abstract PDDL 2.1 planning with simulated node execution via fake action executors.

### Environment & Dependencies
- **OS / Environment:** WSL2 running Ubuntu 26.04 ("Lyrical")
- **Framework:** ROS 2 + PlanSys2 (`plansys2_bringup`, `plansys2_terminal`, `plansys2_executor`, `plansys2_domain_expert`, `plansys2_problem_expert`, `plansys2_planner`, `plansys2_bt_actions`, `plansys2_msgs`, `rclcpp`)
- **Build System:** `colcon` (`ament_cmake` with `CMake >= 3.10`)
- **Planner Backend:** **KAIROS** (`plansys2/KairosPlanSolver`, default timeout: `15s`)

*(Note: On this ROS 2 release, `ament_target_dependencies` has been deprecated/removed in favor of standard CMake `target_link_libraries` with explicit targets.)*

### Package Structure & Files Created
During development, the package lives inside a standard ROS 2 workspace (`problem5/vineyard_ws/src/vineyard_plansys2`). For final submission, only the `vineyard_plansys2/` package directory is required (excluding generated `build/`, `install/`, and `log/` folders):

```text
vineyard_plansys2/
├── CMakeLists.txt                       # Build configuration linking ROS 2 & PlanSys2 targets
├── package.xml                          # Package metadata and dependencies
├── pddl/
│   ├── domain.pddl                      # PlanSys2-compatible temporal PDDL domain
│   └── problem4_ROS.pddl                # Reference temporal PDDL problem instance
├── launch/
│   ├── commands.txt                     # Scripted instances, predicates, goal, get plan, run & check
│   └── vineyard_launch.py               # Monolithic launch file starting PlanSys2 + 9 action nodes
├── src/
│   └── fake_action_node.cpp             # Parametric C++ ActionExecutorClient for all actions
├── config/                              # Optional configuration files
└── include/                             # Package header directory
```

### Domain Adaptations & Node Logic

- **Type Hierarchy Flattening (`domain.pddl`):** PlanSys2's PDDL parser triggered a `Cycle of types with "hauler"` error when parsing the `tracked-hauler / wheeled-hauler - hauler` subtype hierarchy. To preserve identical domain semantics while maintaining full compatibility with PlanSys2, the hierarchy was flattened into a single `hauler` type paired with an explicit predicate:
  - Added `(is-tracked ?h - hauler)` to `:predicates`.
  - Updated `move-hauler-steep` to accept `?h - hauler` and enforce `(over all (is-tracked ?h))` as a precondition.
- **Single Parametric Action Node (`src/fake_action_node.cpp`):** Instead of duplicating nine nearly identical C++ source files, a single `FakeActionNode` class extending `plansys2::ActionExecutorClient` is used. At runtime, it:
  - receives the action name via command-line arguments and sanitizes hyphens (`-`) to underscores (`_`) to form a valid ROS 2 node name (`<action>_action_node`);
  - logs progress in `25%` increments via `send_feedback()` and notifies completion with `finish(true, 1.0, ...)`, taking `~1s` per action (`~200ms` per step) in the recorded run to keep end-to-end testing fast (instead of scaling via `get_planned_duration()`);
  - overrides `on_deactivate()` to reset progress cleanly if an action is cancelled/deactivated by the executor;
  - exposes an optional `fail_action` boolean parameter (default: `false`) to simulate controlled failures midway through execution (`progress >= 50%`).
- **Monolithic Launch File (`launch/vineyard_launch.py`):** Includes `plansys2_bringup_launch_monolithic.py` passing `pddl/domain.pddl` as `model_file`, and spawns nine instances of `fake_action_node`, one for each durative action in the domain (`move-picker-flat`, `move-picker-steep`, `harvest-vineyard-row-on-trailer`, `move-hauler-flat`, `move-hauler-steep`, `load-crate-onto-trailer`, `unload-crate-from-trailer`, `wash-crate`, `unload-crate-into-tank`).

### Build & Execution (WSL / Ubuntu)

The following steps reproduce the full end-to-end execution of the adapted temporal PDDL 2.1 domain inside **PlanSys2** on **ROS 2 (Lyrical)**. All action executions are *simulated* by `fake_action_node` instances (no physical robots are controlled).

1. **Build the workspace** (from `problem5/vineyard_ws/`):

Compiles the `vineyard_plansys2` C++ package and links the ROS 2 / PlanSys2 libraries. Using `--symlink-install` keeps launch, PDDL, and script files linked directly to the source tree so edits do not require a full rebuild.

```bash
cd problem5/vineyard_ws
colcon build --symlink-install
```

2. **Terminal 1 — Launch PlanSys2 and the 9 simulated action nodes:**

Sources the ROS 2 base environment and the local workspace overlay, then starts the monolithic PlanSys2 stack (`domain_expert`, `problem_expert`, `planner`, `executor`) together with the 9 `fake_action_node` executors (one per durative action). `2>&1 | tee ../launch_log.txt` displays both standard output and errors in real time while saving a copy to `problem5/launch_log.txt`.

```bash
cd problem5/vineyard_ws
source /opt/ros/lyrical/setup.bash
source install/setup.bash
ros2 launch vineyard_plansys2 vineyard_launch.py 2>&1 | tee ../launch_log.txt
```

3. **Terminal 2 — Run the scripted PlanSys2 terminal session:**

Feeds `launch/commands.txt` directly into `plansys2_terminal` to avoid manual typing errors. The script automatically:

- loads all object instances, initial predicates, and the goal (matching `pddl/problem4_ROS.pddl`);
- computes the temporal plan via **KAIROS** (`get plan`);
- dispatches the plan to the simulated action nodes (`run`);
- dumps the final state predicates for inspection (`get problem predicates`).

All console output is recorded to `problem5/terminal_log.txt`.

```bash
cd problem5/vineyard_ws
source /opt/ros/lyrical/setup.bash
source install/setup.bash
ros2 run plansys2_terminal plansys2_terminal < src/vineyard_plansys2/launch/commands.txt 2>&1 | tee ../terminal_log.txt
```

4. **Extract the executed plan**

Parses `problem5/terminal_log.txt` with `awk` to isolate only the non-empty lines printed between the `plan:` header and the next `>` terminal prompt, saving the clean plan sequence to `problem5/solution_problem5.txt` (from `problem5/vineyard_ws/`):

```bash
awk '/^plan:/{flag=1; next} /^>/{flag=0} flag && NF' ../terminal_log.txt > ../solution_problem5.txt
```

### Results Analysis

**PlanSys2** successfully parsed the adapted domain, activated all lifecycle nodes (`domain_expert`, `problem_expert`, `planner`, `executor`), and used **KAIROS** to compute a valid temporal plan covering all goal requirements (`t1`: `nebbiolo`; `t2`: `barbera` and `dolcetto`; `t3`: `moscato`; both haulers and all four clean crates returned to `cellar_yard`).

| Metric | Value |
| :--- | :---: |
| **Planner Backend** | KAIROS (`plansys2/KairosPlanSolver`) |
| **Plan Makespan** | **356.032** time units |
| **Actions Executed** | 35 (with parallel steps at `t=0` and `t=40.003`) |
| **Haulers Used** | `h_tracked` (`h_wheeled` parked at `cellar_yard`) |
| **Crates Used** | `c4` (4 wash cycles at `wash_station`) |
| **Final Predicates** | 76 |
| **Execution Status** | `execute_and_check_plan: Plan Succeeded` |

During execution, `fake_action_node` instances ran concurrently where allowed by the temporal plan (e.g., `load-crate-onto-trailer` overlapping with `move-picker-steep` at `t=0`, and `move-picker-steep` overlapping with `move-hauler-steep` at `t=40.003`), completing every step cleanly (`PLAN_END: succeeded`) and confirming end-to-end integration between PDDL 2.1 planning and ROS 2 execution.

## Summary Comparison

| Scenario | Planner | Actions / Length | Makespan | Validation |
| :--- | :--- | :---: | :---: | :--- |
| **P1 – Base** | Fast Downward (`seq-sat-lama-2011`) | 40 steps (best) | — | VAL (`Plan valid`, value `40`) |
| **P2 – Trailers** | Fast Downward (`seq-sat-lama-2011`) | 39 steps (best) | — | VAL (`Plan valid`, value `39`) |
| **P2 – Medium / Large** | Fast Downward (`lama-first` / `seq-opt-lmcut`) | 54 / 45 (timeout opt.) | — | VAL (satisficing plans) |
| **P3 – HTN** | PANDA (`-parser hddl`) | 132* (46 domain) | — | Internal progression check |
| **P4 – Temporal** | OPTIC (`-N`) | 92 durative actions | 473.046 | VAL (`-t 0.001`, `Plan valid`) |
| **P5 – PlanSys2 / ROS 2** | KAIROS (`KairosPlanSolver`) | 35 durative actions | 356.032 | Simulated execution (`Plan Succeeded`) |

*\*Note: Metrics are not directly comparable across paradigms. Classical plans report unit-cost sequential action counts; the 132 primitive actions reported by PANDA include 46 domain actions, 28 cycle-prevention bookkeeping steps (`mark`/`unmark-visited`), and 58 internal `SHOP_method..._precondition` checks. Temporal planners (OPTIC, KAIROS) optimize or report parallel makespan in abstract time units rather than step count, and `problem5` runs on the adapted 6-row, 4-crate ROS 2 instance (`problem4_ROS.pddl`).*