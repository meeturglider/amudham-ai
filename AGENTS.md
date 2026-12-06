# AmudhamAI — Agent Instructions

## 1. Product Overview

AmudhamAI is a personal iOS health, nutrition and diabetes-management companion.

The initial goal is to help users:
- Track meals using food photos and manual entry.
- Identify food items and estimate portion sizes using AI.
- Review and correct AI-generated food estimates.
- Calculate nutrition using verified food-composition reference data.
- Track carbohydrates, sugar, protein, fibre and calories.
- Record glucose readings and view historical trends.
- Track medications and whether they were taken, missed, skipped or remain unknown.
- Track weight and body measurements.

The product may expand into broader health and nutrition capabilities later.

## 2. Core Product Principles

- Offline-first wherever practical.
- User owns and controls their health data.
- AI estimates must be reviewable and editable.
- Never silently treat an AI estimate as confirmed data.
- Never assume a medication was missed because no entry exists.
- Never provide autonomous medication changes or dosage recommendations.
- Food photographs cannot determine blood glucose levels.
- Clearly distinguish measured values from estimated values.
- Protect sensitive health information.

## 3. Initial Technology Direction

### iOS
- Swift
- SwiftUI
- SwiftData
- Swift Charts
- Apple PhotosPicker and camera integration
- HealthKit integration only when justified and approved

### Backend — later milestone
- Python
- FastAPI
- PostgreSQL
- Google Cloud Run

Do not build backend infrastructure until the initial iOS experience justifies it.

## 4. Architecture Guidelines

- Start with a modular monolith.
- Avoid microservices and Kubernetes.
- Keep business logic separate from UI code.
- Keep nutrition calculations deterministic.
- Use AI for food identification and portion estimation, not authoritative nutrition calculations.
- Maintain clear boundaries between data, domain logic and presentation.
- Prefer simple, maintainable implementations over premature abstraction.

## 5. Development Rules

Before making changes:
1. Inspect the existing repository.
2. Read README.md and relevant project documentation.
3. Understand the current implementation.
4. Explain the proposed changes before substantial implementation.

While implementing:
- Make small, focused changes.
- Avoid modifying unrelated files.
- Do not overwrite existing work without approval.
- Add tests for important business logic.
- Handle errors explicitly.
- Document important architectural decisions.

After implementation:
- Run relevant tests and builds.
- Report files created or modified.
- Report test results and known limitations.
- Identify any decisions requiring user approval.

## 6. Security and Privacy

- Never commit API keys, passwords, tokens or credentials.
- Use environment variables or secure secret storage.
- Do not log sensitive health information unnecessarily.
- Do not send personal health data to external services without an explicit product decision.
- Use secure storage for sensitive local information.
- Consider data deletion, export and consent from the beginning.

## 7. Dependencies and Costs

- Prefer native Apple frameworks.
- Avoid unnecessary third-party dependencies.
- Do not purchase subscriptions or paid services.
- Do not enable paid APIs or cloud resources without explicit approval.
- Target an AI engineering budget of ₹3,000/month.

## 8. Working Style

- Work milestone by milestone.
- Ask before making high-impact or irreversible decisions.
- Do not invent requirements.
- Explain meaningful trade-offs.
- Keep implementation understandable and reviewable.
- Do not expand scope without discussing it first.
