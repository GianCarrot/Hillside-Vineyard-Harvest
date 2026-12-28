# Hillside Vineyard Harvest

> Automated Planning - A.A. 2026-2027, Artificial Intelligence System, University of Trento - Department of Information Engineering and Computer Science (DISI)

<br>

<p align="center">
  <img src="UniTrento_logo_ITA_colore.jpg" alt="University of Trento Logo" width="250"/>
</p>

---

## 👥 Authors 

Gianluca Rota — gianluca.rota@studenti.unitn.it

---

This workflow covers the PDDL modeling, problem instances, generated plans, and validation pipeline for the **Hillside Vineyard Harvest** scenario.

---

## Table of Contents
- [Hillside Vineyard Harvest](#hillside-vineyard-harvest)
  - [👥 Authors](#-authors)
  - [Table of Contents](#table-of-contents)
  - [Project Overview](#project-overview)
  - [Domain Modeling (`hillside_vineyard_harvest`)](#domain-modeling-hillside_vineyard_harvest)
    - [Types Hierarchy](#types-hierarchy)
    - [Predicates](#predicates)
    - [Actions](#actions)
  - [Problem 1 (`vineyard-p1-instance`)](#problem-1-vineyard-p1-instance)
    - [Results Analysis](#results-analysis)
  - [Problem 2 (`vineyard-p2-instance`)](#problem-2-vineyard-p2-instance)
    - [Results Analysis](#results-analysis-1)
  - [Environment Setup \& Execution](#environment-setup--execution)
    - [Prerequisites (WSL / Ubuntu)](#prerequisites-wsl--ubuntu)
    - [Running Fast Downward (`seq-sat-lama-2011`)](#running-fast-downward-seq-sat-lama-2011)
  - [Problem 3: HTN Planning (HDDL)](#problem-3-htn-planning-hddl)
    - [Key Features](#key-features)
    - [Notes on Plan Quality](#notes-on-plan-quality)

---

## Project Overview

The **Hillside Vineyard Harvest** domain models a collaborative robotic harvest in a hillside vineyard composed of flat and steep tracks connecting:
- **Locations**: `cellar-yard`, `wash-station`, `valley-plot`, `north-terrace`, `south-terrace`, `fermentation-hall`, and `junction`.
- **Agents**:
  - **Picker** (`picker`): harvests grape varieties from vineyard rows into clean, empty crates and can traverse both flat and steep tracks.
  - **Hauler** (`hauler` / `tracked-hauler`): transports crates between locations, pours harvested grapes into fermentation tanks, and washes dirty empty crates at the wash station. Only `tracked-hauler` agents are allowed to traverse steep tracks.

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

## Problem 1 (`vineyard-p1-instance`)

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

## Problem 2 (`vineyard-p2-instance`)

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

Fast Downward (`seq-sat-lama-2011`) generated four progressively improved plans for `problem2.pddl`, cutting the total cost from **62** down to **39 steps** (a **37.1% reduction**). All four solutions were formally verified as valid by **VAL**:

| Plan File | Plan Cost / Length | Improvement vs. Initial | VAL Status | Final Value |
| :--- | :---: | :---: | :---: | :---: |
| `sas_plan.1` | 62 steps | Baseline | Plan valid | `62` |
| `sas_plan.2` | 49 steps | -13 steps (-21.0%) | Plan valid | `49` |
| `sas_plan.3` | 43 steps | -19 steps (-30.6%) | Plan valid | `43` |
| `sas_plan.4` | **39 steps** | **-23 steps (-37.1%)** | Plan valid | **`39`** |

Despite the higher structural complexity of the extended scenario, which introduces two haulers, two pickers, symbolic trailer load counters, and four required grape varieties instead of three, the planner follows the same anytime refinement pattern observed in the first scenario. Starting from an initial feasible plan of cost 62, the search iteratively prunes redundant actions down to 39 steps, achieving an even steeper relative reduction (-37.1% compared to -32.2% in `vineyard-p1-instance`). Interestingly, even though this instance must deliver an extra grape variety (`moscato` into `t3`), its best plan is **1 step shorter** than Problem 1's best solution (39 vs. 40 steps). This improvement stems directly from the domain extensions: `unload-crate-into-tank` can now pour grapes directly from the trailer (`crate-on-trailer`), skipping the extra ground-unloading action required in the base formulation. At the same time, distributing the workload across two pickers (`p1` at `valley-plot` and `p2` at `north-terrace`) and two specialized haulers (`h-tracked` for steep terraces and `h-wheeled` with capacity `n3` for flat tracks) significantly reduces unnecessary travel across the central `junction`. As confirmed by **VAL**, all four generated plans are formally valid and respect every domain constraint: only `h-tracked` traverses the steep tracks leading to `north-terrace` and `south-terrace`, trailer loads stay strictly within their symbolic capacities (`n0`–`n2` and `n0`–`n3`), dirty crates are washed before reuse, and both haulers and clean crates return to the `cellar-yard` at the end of the mission.

## Environment Setup & Execution

### Prerequisites (WSL / Ubuntu)
- Python 3 + `planutils`
- `apptainer` (for running Fast Downward container)
- `unzip` (for installing VAL)

### Running Fast Downward (`seq-sat-lama-2011`)
From the `problem[1-2]/` directory:

```bash
`PATH = /home/gianl/.local/lib/python3.14/site-packages/planutils/packages/downward/`

# Using planutils directly
planutils run downward -- --alias seq-sat-lama-2011 domain.pddl problem[1-2].pddl

# Or directly via Apptainer (if multiple planutils environments exist)
apptainer run [`PATH`]/downward.sif --alias seq-sat-lama-2011 domain.pddl problem[1-2].pddl
```

*(Note: Use `--alias lama-first` if you want the planner to stop after finding the first valid solution.)*

---

## Problem 3: HTN Planning (HDDL)

This folder contains the Hierarchical Task Network (HTN) reformulation of the trailer-extended scenario using **HDDL**.

### Key Features
- **Hierarchical Decomposition:** Models the harvest workflow using compound tasks, ordered subtasks, and domain methods grounded on the same physical and hygiene constraints as Problem 2.
- **No-op Actions:** Includes `noop-picker` and `noop-hauler` actions to handle already-positioned or idle robots during method decomposition.
- **Valid vs. Optimal:** Generates a **54-step** valid plan (`solution_problem3.txt`) that fulfills all tank recipes (`nebbiolo`, `barbera`, `dolcetto`, `moscato`), washes the crate after each pour, and returns all robots and clean crates to `cellar-yard`.

### Notes on Plan Quality
As expected in satisficing HTN planning, the solver prioritizes **hierarchical validity** over global optimality. The resulting plan uses a single crate (`c1`) and a single hauler (`h-tracked`) across all four harvests—leaving `h-wheeled` idle at the `cellar-yard` and requiring four separate wash cycles at the `wash-station`.
