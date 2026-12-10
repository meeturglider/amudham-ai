# AmudhamAI

A private, offline-first iPhone app for food logging and diabetes self-management.
See [docs/PRODUCT.md](docs/PRODUCT.md) for requirements and [AGENTS.md](AGENTS.md) for engineering rules.

## Status

**Milestone 2: glucose tracking** (builds on milestone 1, manual meal logging).

- Tabs: Today, Glucose, History, Settings.
- Add, edit and delete meals with a meal type, a date and time, and food items (name, amount, unit).
- Add, edit and delete glucose readings in mg/dL or mmol/L, with a category, a time and notes.
  The Glucose tab shows a 7/30/90-day trend chart. Today shows the day's readings and meals.
- Data is stored on the device with SwiftData and works fully offline.
- Nutrition totals show "Not available yet" until the nutrition engine (Phase 3) is built.

## Requirements

- Xcode 16 or later (the project uses folder-synchronised groups)
- iOS 17 or later (simulator or device)

## Build and run

1. Open `ios/AmudhamAI.xcodeproj` in Xcode.
2. Select the **AmudhamAI** scheme and an iPhone simulator.
3. Run with ⌘R.

To run on a physical iPhone, set your team under *Signing & Capabilities*.
The bundle identifier `com.amudhamai.AmudhamAI` is a placeholder.

In debug builds, **Settings → Add sample meals** fills the store with example data.

## Tests

In Xcode press ⌘U, or from the command line run:

```sh
xcodebuild test \
  -project ios/AmudhamAI.xcodeproj \
  -scheme AmudhamAI \
  -destination 'platform=iOS Simulator,name=iPhone 16'
```

## Project layout

```
ios/
├── AmudhamAI/
│   ├── App/          entry point, tabs, store-error screen
│   ├── Features/     SwiftUI screens (Today, Meals, History, Settings)
│   ├── Domain/       plain Swift: models, validation, date logic
│   ├── Data/         SwiftData schema, migrations, persistence, sample data
│   └── Resources/    assets, string catalog
└── AmudhamAITests/   Swift Testing unit tests
docs/
├── PRODUCT.md
├── decisions/        architecture decision records
└── research/         competitive landscape
```
