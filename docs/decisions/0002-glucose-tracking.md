# ADR 0002: Glucose tracking

**Status:** Accepted (milestone 2)
**Date:** 2026-12-07

## Context

Milestone 2 adds manual blood glucose readings. The nutrition engine (Phase 3) was
postponed because the food dataset licence is unresolved (see
`docs/research/competitive-landscape.md`).

## Decisions

1. **Each reading is stored in the unit it was entered in**, either mg/dL or mmol/L.
   It is converted only for display, using 18.0182 mg/dL per mmol/L.
   mg/dL is shown as a whole number and mmol/L to one decimal place. Editing a
   reading keeps its original unit.
2. **The display unit is a preference** (default mg/dL), kept in `UserDefaults` under
   `AppSettings.glucoseDisplayUnitKey`. Only preferences are stored there, never health data.
3. **Typo check, not clinical flags.** Values outside 20–600 mg/dL or 1.1–33.3 mmol/L
   can be saved after the user confirms. Each unit has its own bounds, so the check
   always agrees with the range shown in the message. There are no target ranges,
   no high or low labels and no colour coding by value.
4. **The category is required and never guessed.** A new reading starts with no
   category, and the user must choose fasting, before a meal, after a meal, bedtime
   or other.
5. **Schema V2** adds `GlucoseReading` and reuses the unchanged `SchemaV1` meal
   classes. V1 → V2 is a lightweight migration. `MigrationTests` opens a real V1
   on-disk store with V2 and checks that the meals are intact.
6. **Screens.** A new Glucose tab shows a 7/30/90-day point chart (colour and
   symbol by category) and the readings grouped by day. Today shows a Glucose
   section above Meals. Meal and glucose deletion share one confirmation modifier.

## Not included (later milestones)

Linking readings to meals, Apple Health, export, and target ranges.
