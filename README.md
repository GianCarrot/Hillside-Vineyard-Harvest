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

This pipeline represents the PDDL modeling, problem instances, generated plans, and validation workflow for the **Hillside Vineyard Harvest** automated planning.

---

## Table of Contents
- [Hillside Vineyard Harvest — Automated Planning Project](#hillside-vineyard-harvest--automated-planning-project)
  - [Table of Contents](#table-of-contents)
  - [Project Overview](#project-overview)
  - [Domain Modeling (`hillside_vineyard_harvest`)](#domain-modeling-hillside_vineyard_harvest)
    - [Types Hierarchy](#types-hierarchy)
    - [Predicates](#predicates)
    - [Actions](#actions)
  - [Problem 1 (`vineyard-p1-instance`)](#problem-1-vineyard-p1-instance)
  - [Problem 2 (`vineyard-p2-instance`)](#problem-2-vineyard-p2-instance)
  - [Environment Setup \& Execution](#environment-setup--execution)
    - [Prerequisites (WSL / Ubuntu)](#prerequisites-wsl--ubuntu)
    - [Running Fast Downward (`seq-sat-lama-2011`)](#running-fast-downward-seq-sat-lama-2011)
  - [Results (Problem 1)](#results-problem-1)
  - [Results (Problem 2)](#results-problem-2)
  - [Next Steps (Problems 3–5)](#next-steps-problems-35)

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

## Environment Setup & Execution

### Prerequisites (WSL / Ubuntu)
- Python 3 + `planutils`
- `apptainer` (for running Fast Downward container)
- `unzip` (for installing VAL)

### Running Fast Downward (`seq-sat-lama-2011`)
From the `problem1/` directory:

```bash
# Using planutils directly
planutils run downward -- --alias seq-sat-lama-2011 domain.pddl problem[1-2].pddl

# Or directly via Apptainer (if multiple planutils environments exist)
apptainer run /path/to/downward.sif --alias seq-sat-lama-2011 domain.pddl problem[1-2].pddl
```

*(Note: Use `--alias lama-first` if you want the planner to stop after finding the first valid solution.)*

---

## Results (Problem 1)

Fast Downward (`seq-sat-lama-2011`) successfully parsed and solved `problem1.pddl` in under **0.07s**, demonstrating anytime plan-quality improvement:

| Plan File | Search Phase | Plan Cost / Length | Crates Used |
| :--- | :--- | :---: | :---: |
| `sas_plan.1` | `lazy_greedy` | 59 steps | `c1`, `c2` |
| `sas_plan.2` | `lazy_wastar` | 46 steps | `c1` |
| `sas_plan.3` | `lazy_wastar` | **40 steps** | `c1` |

The best plan (`sas_plan.3`) efficiently reuses a single crate (`c1`), washing it at the `wash-station` after each pour:
1. Harvest `dolcetto` at `valley-plot` → pour into `t2` → wash `c1`.
2. Harvest `nebbiolo` at `north-terrace` → pour into `t1` → wash `c1`.
3. Harvest `barbera` at `south-terrace` → pour into `t2` → wash `c1`.
4. Return `h1` and clean `c1` to `cellar-yard` (with `c2` remaining clean at `cellar-yard`).

---

## Results (Problem 2)

Fast Downward (`seq-sat-lama-2011`) produced four progressively improved plans for `problem2.pddl`, reducing total plan cost from **62** down to **39** steps. All four plans were formally verified as valid by **VAL**:

| Plan File | Plan Cost / Length | VAL Status | Final Value |
| :--- | :---: | :---: | :---: |
| `sas_plan.1` | 62 steps | Plan valid | `62` |
| `sas_plan.2` | 49 steps | Plan valid | `49` |
| `sas_plan.3` | 43 steps | Plan valid | `43` |
| `sas_plan.4` | **39 steps** | Plan valid | **`39`** |

---

## Next Steps (Problems 3–5)

- **Problem 3 (HTN)**: Encode hierarchical tasks and methods in HDDL reusing Problem 2's actions.
- **Problem 4 (Temporal)**: Extend the domain with durative actions and parallel execution.
- **Problem 5 (PlanSys2)**: Integrate and execute the temporal planning model in ROS 2 / PlanSys2.
