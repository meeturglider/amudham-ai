# AmudhamAI — Product Requirements

**Status:** Initial draft
**Product type:** Personal iOS health and nutrition companion
**Initial platform:** iPhone
**Primary focus:** Nutrition and diabetes self-management

---

## 1. Product Vision

AmudhamAI helps people understand their daily food intake, nutrition and health trends through a simple, intelligent and user-controlled experience.

The app combines:
- Food logging and nutrition tracking.
- AI-assisted food identification.
- Glucose monitoring.
- Medication tracking.
- Personal health history and trends.

The initial release focuses on making daily food and health tracking easier, with room to expand into a broader personal health companion.

## 2. Target Users

Initial target:
- People managing Type 2 diabetes.
- People who want to understand their daily nutrition.
- People who need a simple way to maintain health records.

Design for users who may not be technically sophisticated.

## 3. Core Features

### 3.1 Food Logging

Users should be able to:
- Capture a meal using the iPhone camera.
- Select an existing photo.
- Enter food items manually.
- Specify meal type: breakfast, lunch, dinner or snack.
- Set or edit portion sizes.
- Correct food identification results before saving.

AI-assisted workflow:
1. User captures a food photo.
2. AI identifies likely food items.
3. AI estimates portions and quantities.
4. App presents the estimates for user review.
5. User edits or confirms the items.
6. The confirmed meal is saved.

Important:
- AI identification is an estimate, not a verified measurement.
- Never silently save an unreviewed AI estimate as confirmed food intake.
- Mixed dishes and regional Indian foods need special consideration.

### 3.2 Nutrition Tracking

For each confirmed food item, calculate:
- Calories.
- Carbohydrates.
- Total sugars.
- Protein.
- Fat.
- Fibre.

Calculation principles:
- Use a structured food-composition reference dataset.
- Keep nutrition calculations deterministic.
- Do not ask an LLM to invent nutrition values.
- Clearly identify approximate or unavailable values.
- Account for serving size and quantity.
- Allow users to correct quantities.

The app should support Indian foods and common regional meals.

### 3.3 Daily Dashboard

The home screen should provide:
- Today's food intake.
- Total calories.
- Carbohydrates and sugar.
- Protein and fibre.
- Meal history.
- Glucose summary, when readings are available.
- Medication status, when configured.

Dashboard values must be calculated from saved records, not generated independently by AI.

### 3.4 Glucose Tracking

Users should be able to manually record:
- Fasting glucose.
- Pre-meal glucose.
- Post-meal glucose.
- Bedtime glucose.
- Other readings.

Each reading should include:
- Value.
- Unit.
- Date and time.
- Reading category.
- Optional notes.

Users should be able to:
- View historical readings.
- View charts and trends.
- Associate readings with meals where appropriate.
- Export their records.

Apple Health integration may be considered in a later milestone.

### 3.5 Medication Tracking

Users should be able to:
- Add medication names.
- Configure schedules.
- Record whether medication was taken.
- Mark an entry as missed or skipped.
- Leave a record as unknown or unconfirmed.

Important:
- No medication entry does not mean medication was missed.
- Do not recommend medication changes or dosage adjustments.
- Medication reminders must be configurable.
- Preserve a history of recorded medication events.

### 3.6 Weight and Body Measurements

Users should be able to record:
- Weight.
- Waist measurement.
- Other optional body measurements.

Provide historical charts and progress trends.

### 3.7 Reports and Export

Users should eventually be able to:
- Review daily and weekly summaries.
- View nutrition and glucose trends.
- Export personal records.
- Share selected reports with a healthcare professional.

This is not a clinical diagnostic reporting system.

---

## 4. AI Capabilities

AI should initially be used for:

1. Food identification from photos.
2. Portion estimation.
3. Understanding natural-language food descriptions.
4. Helping users correct ambiguous food entries.

AI must not:
- Diagnose medical conditions.
- Determine blood glucose from photographs.
- Prescribe or change medication.
- Invent authoritative nutritional values.
- Automatically change a user's health records without confirmation.

Nutrition calculations remain deterministic and reference-data-driven.

---

## 5. Data and Privacy Principles

- The user owns their personal health data.
- Prefer local storage and offline-first functionality.
- Ask for consent before sending personal health data to external AI services.
- Protect sensitive information at rest and in transit.
- Never hardcode API keys.
- Provide a path for data export and deletion.
- Avoid unnecessary collection of personal information.

Cloud synchronization and backend services can be introduced when required.

---

## 6. MVP Scope

The first development milestone should establish the iOS application foundation and a usable daily dashboard.

Proposed implementation sequence:

### Phase 1 — Application foundation
- SwiftUI application.
- Navigation structure.
- Basic dashboard.
- Local persistence.
- Sample data for development.

### Phase 2 — Food logging
- Manual food entry.
- Meal categorization.
- Portion and quantity editing.
- Daily meal history.

### Phase 3 — Nutrition engine
- Food reference data.
- Nutrition calculations.
- Daily nutrition summaries.
- Unit and serving-size handling.

### Phase 4 — AI food recognition
- Photo capture and selection.
- AI food identification.
- Portion estimation.
- User confirmation and correction.

### Phase 5 — Glucose and medication
- Manual glucose recording.
- Historical charts.
- Medication schedules and status tracking.

### Phase 6 — Health history
- Weight tracking.
- Reports and export.
- Consider Apple Health integration.

The sequence can change based on implementation findings, but each phase should produce working software.

---

## 7. Non-Functional Requirements

- Native iOS experience.
- Responsive and accessible UI.
- Reliable local persistence.
- Clear error handling.
- Maintainable modular code.
- Testable business logic.
- Minimal unnecessary dependencies.
- Reasonable battery and network usage.
- Secure handling of health information.

---

## 8. Out of Scope for Initial MVP

- Medical diagnosis.
- Automated treatment recommendations.
- Medication dosage decisions.
- Continuous glucose monitoring integrations.
- Multi-clinic management.
- Doctor or hospital administration portals.
- Complex cloud infrastructure.
- Multi-platform application support.

These may be reconsidered in future product phases.

---

## 9. Success Criteria

The initial product should demonstrate that a user can:

1. Open the app and understand their daily health summary.
2. Record meals without unnecessary friction.
3. Review and correct food quantities.
4. See nutrition values calculated consistently.
5. Record glucose readings.
6. Track medication status accurately.
7. Access their historical records.

The priority is a reliable, useful personal application—not the maximum number of AI features.
