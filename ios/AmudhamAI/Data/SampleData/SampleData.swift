#if DEBUG
import Foundation
import SwiftData

/// Development-only sample data, used by SwiftUI previews and by the
/// "Add sample meals" button in debug builds.
///
/// It is excluded from release builds by `#if DEBUG`, so it can never reach a user's store.
@MainActor
enum SampleData {
    static func insertSampleMeals(into context: ModelContext, now: Date = .now, calendar: Calendar = .current) throws {
        let today = calendar.startOfDay(for: now)
        guard let yesterday = calendar.date(byAdding: .day, value: -1, to: today) else { return }

        let meals: [(Date, Int, MealType, [(String, Double, PortionUnit)])] = [
            (today, 8, .breakfast, [("Idli", 3, .piece), ("Sambar", 1, .bowl), ("Coconut chutney", 2, .tablespoon)]),
            (today, 11, .snack, [("Filter coffee", 150, .millilitre)]),
            (yesterday, 8, .breakfast, [("Ragi dosa", 2, .piece)]),
            (yesterday, 13, .lunch, [("Rice", 1, .cup), ("Rasam", 1, .bowl), ("Beans poriyal", 1, .bowl), ("Curd", 100, .gram)]),
            (yesterday, 20, .dinner, [("Chapati", 2, .piece), ("Dal", 1, .bowl)]),
        ]

        for (day, hour, type, items) in meals {
            guard let eatenAt = calendar.date(bySettingHour: hour, minute: 0, second: 0, of: day) else { continue }
            let validated = ValidatedMeal(
                mealType: type,
                eatenAt: eatenAt,
                notes: "",
                items: items.map {
                    ValidatedMeal.Item(id: UUID(), name: $0.0, quantity: $0.1, unit: $0.2, source: .manual, referenceFoodID: nil)
                }
            )
            try MealWriter.save(validated, in: context, now: now)
        }

        try insertSampleGlucoseReadings(into: context, now: now, calendar: calendar)
    }

    /// About two weeks of example readings, including one in mmol/L.
    static func insertSampleGlucoseReadings(into context: ModelContext, now: Date = .now, calendar: Calendar = .current) throws {
        let today = calendar.startOfDay(for: now)
        let pattern: [(hour: Int, category: GlucoseCategory, base: Double)] = [
            (7, .fasting, 118),
            (14, .postMeal, 162),
            (22, .bedtime, 135),
        ]
        for daysAgo in 0..<14 {
            guard let day = calendar.date(byAdding: .day, value: -daysAgo, to: today) else { continue }
            for (index, entry) in pattern.enumerated() {
                guard let measuredAt = calendar.date(bySettingHour: entry.hour, minute: 0, second: 0, of: day),
                      measuredAt <= now
                else { continue }
                let variation = Double((daysAgo * 7 + index * 13) % 25) - 12
                let reading = ValidatedGlucoseReading(
                    value: entry.base + variation,
                    unit: .mgPerDL,
                    category: entry.category,
                    measuredAt: measuredAt,
                    notes: ""
                )
                try GlucoseWriter.save(reading, in: context, now: now)
            }
        }

        if let measuredAt = calendar.date(bySettingHour: 11, minute: 30, second: 0, of: today), measuredAt <= now {
            let mmol = ValidatedGlucoseReading(value: 6.4, unit: .mmolPerL, category: .preMeal, measuredAt: measuredAt, notes: "Clinic meter")
            try GlucoseWriter.save(mmol, in: context, now: now)
        }
    }

    /// An in-memory container filled with sample meals, for previews.
    static func previewContainer() -> ModelContainer {
        do {
            let container = try PersistenceController.makeContainer(inMemory: true)
            try insertSampleMeals(into: container.mainContext)
            return container
        } catch {
            fatalError("Preview container failed: \(error)") // Previews only.
        }
    }
}
#endif
