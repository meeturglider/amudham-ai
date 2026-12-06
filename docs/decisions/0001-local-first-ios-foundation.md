# ADR 0001: Local-first iOS foundation

**Status:** Accepted (milestone 1)
**Date:** 2026-12-06

## Context

AmudhamAI stores sensitive health records for users who may not be technical.
The product principles require offline-first use, user ownership of data, and a strict
separation of measured and estimated values. There is no backend yet.

## Decisions

1. **One SwiftUI app target plus one unit-test target, no third-party dependencies.**
   Minimum iOS 17 (needed for SwiftData and Observation). iPhone only, portrait.
2. **Three layers, separated by folder:**
   - `Domain/` is plain Swift (Foundation only): enums, drafts, validation, calculations.
     Most tests target this layer.
   - `Data/` holds SwiftData models, the store, writes and debug-only sample data.
   - `Features/` holds SwiftUI screens. Screens with logic use a small `@Observable` model.
3. **Views never change stored models directly.** Editors work on a `MealDraft`.
   `MealWriter` saves a validated draft in one step. Cancelling leaves the store unchanged.
4. **The store is versioned from day one** (`SchemaV1` with `AmudhamMigrationPlan`).
   Enums are stored as raw strings, and every property has a default value.
5. **Every food item records its origin** in `ValueSource` (`manual`, `aiEstimated`, `aiConfirmed`).
   Saving from the review screen is the user's confirmation. An unrecognised stored
   value is read as `aiEstimated`, the safest assumption.
6. **Privacy:**
   - The store is on the device only, with CloudKit explicitly disabled (`cloudKitDatabase: .none`).
   - The store directory uses `FileProtectionType.completeUnlessOpen`: files are encrypted
     while the device is locked, and an open database can still finish a write.
   - No networking code. Logs never contain health data.
   - If the store fails to open, the app shows an error and **never deletes or recreates the store**.
7. **Until the nutrition engine exists, nutrition totals show "Not available yet", never 0.**
8. **Tests use Swift Testing**, with in-memory SwiftData containers for persistence tests.

## Consequences

- Data is lost if the phone is lost and no device backup exists. Backup, export and
  sync are open decisions for a later milestone.
- With `completeUnlessOpen`, an existing store cannot be opened while the device is
  locked. If the app is launched in the background while locked, opening fails and the
  user sees "Can't open your records" until they relaunch. Milestone 1 does no
  background work, so this does not happen yet.
  **Decision (2026-12-06):** keep `completeUnlessOpen` for its stronger protection.
  **Revisit in the medication milestone**, before reminders or any other background
  work, by adding retry-on-unlock (`protectedDataDidBecomeAvailable`). The fallback is
  `completeUntilFirstUserAuthentication`.
- Household units (cup, bowl …) are stored as entered. Converting them to grams depends on
  the Phase 3 reference dataset.
