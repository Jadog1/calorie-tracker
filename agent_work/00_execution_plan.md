# Agent Execution Plan

## Overview
This document describes the execution order and parallelization strategy for implementing the calorie tracker app.

## Agent Files Summary
| # | Agent | Description |
|---|-------|-------------|
| 01 | project_setup | Core infrastructure, dependencies, folder structure |
| 02 | data_models | All Dart data models with Firestore serialization |
| 03 | auth_service | Firebase Authentication |
| 04 | firestore_service | Firestore CRUD services |
| 05 | fatsecret_service | FatSecret API integration |
| 06 | meal_logging_ui | Meal logging screens and widgets |
| 07 | weight_tracking_ui | Weight entry and history UI |
| 08 | workout_logging_ui | Workout logging and routines UI |
| 09 | user_profile_ui | Profile management screens |
| 10 | goals_ui | Goal setting and tracking UI |
| 11 | charts_graphs | Visualization with fl_chart |
| 12 | ai_features | Firebase AI recommendations and analysis |
| 13 | main_navigation | App shell, navigation, dashboard |

---

## Execution Phases

### Phase 1: Foundation
**Run sequentially:**
```
01_project_setup
```
Must complete first. Sets up dependencies and folder structure.

---

### Phase 2: Core Layer
**Run in parallel:**
```
┌─────────────────┐
│  02_data_models │
└─────────────────┘
┌─────────────────┐
│  03_auth_service│
└─────────────────┘
```
Both depend only on 01. Can run simultaneously.

---

### Phase 3: Services
**Run in parallel:**
```
┌─────────────────────┐
│  04_firestore_service│ (requires 02)
└─────────────────────┘
┌─────────────────────┐
│  05_fatsecret_service│ (requires 02)
└─────────────────────┘
```
Both require data models. Can run simultaneously after Phase 2.

---

### Phase 4: Feature UIs
**Run in parallel:**
```
┌──────────────────────┐
│  06_meal_logging_ui  │ (requires 04, 05)
└──────────────────────┘
┌──────────────────────┐
│  07_weight_tracking_ui│ (requires 04)
└──────────────────────┘
┌──────────────────────┐
│  08_workout_logging_ui│ (requires 04)
└──────────────────────┘
┌──────────────────────┐
│  09_user_profile_ui  │ (requires 03, 04)
└──────────────────────┘
┌──────────────────────┐
│  10_goals_ui         │ (requires 04)
└──────────────────────┘
┌──────────────────────┐
│  11_charts_graphs    │ (requires 04)
└──────────────────────┘
```
All require Firestore service. 06 also requires FatSecret. Can run in parallel.

---

### Phase 5: AI Features
**Run after Phase 4:**
```
┌──────────────────────┐
│  12_ai_features      │ (requires 04, 09)
└──────────────────────┘
```
Needs profile data and Firestore service.

---

### Phase 6: Integration
**Run last:**
```
┌──────────────────────┐
│  13_main_navigation  │ (requires all UI screens)
└──────────────────────┘
```
Ties everything together. Must run after all feature UIs complete.

---

## Dependency Graph (Visual)
```
                    ┌────┐
                    │ 01 │ Project Setup
                    └──┬─┘
           ┌──────────┴──────────┐
           │                     │
        ┌──▼──┐               ┌──▼──┐
        │ 02  │ Models        │ 03  │ Auth
        └──┬──┘               └──┬──┘
     ┌─────┴─────┐               │
     │           │               │
  ┌──▼──┐     ┌──▼──┐           │
  │ 04  │     │ 05  │           │
  │Fstore│    │FatS │           │
  └──┬──┘     └──┬──┘           │
     │           │               │
     ├───────────┼───────────────┤
     │           │               │
┌────┼─────┬─────┼─────┬────┬────┼────┐
│    │     │     │     │    │    │    │
▼    ▼     ▼     ▼     ▼    ▼    ▼    │
06   07    08    10    11   09◄──┘    │
Meal Wgt   Work  Goal Chart Profile   │
     │     │     │     │    │         │
     └─────┴─────┴─────┴────┴────┐    │
                                 │    │
                              ┌──▼────▼─┐
                              │   12    │ AI
                              └────┬────┘
                                   │
                              ┌────▼────┐
                              │   13    │ Navigation
                              └─────────┘
```

---

## Parallel Execution Summary

| Phase | Agents | Can Parallelize? |
|-------|--------|------------------|
| 1 | 01 | No (single) |
| 2 | 02, 03 | **Yes** |
| 3 | 04, 05 | **Yes** |
| 4 | 06, 07, 08, 09, 10, 11 | **Yes** |
| 5 | 12 | No (single) |
| 6 | 13 | No (single) |

**Maximum parallelization in Phase 4: 6 agents simultaneously**
