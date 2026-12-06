import Foundation

/// Splits records into calendar days using the user's calendar and time zone.
enum DayCalendar {
    /// The half-open interval [start of day, start of next day) that contains `date`.
    static func dayInterval(containing date: Date, calendar: Calendar = .current) -> DateInterval {
        if let interval = calendar.dateInterval(of: .day, for: date) {
            return interval
        }
        // Fallback, practically unreachable for the Gregorian calendar.
        let start = calendar.startOfDay(for: date)
        return DateInterval(start: start, duration: 24 * 60 * 60)
    }

    /// The number of records on each day, newest day first.
    static func daySummaries(for dates: [Date], calendar: Calendar = .current) -> [DaySummary] {
        var counts: [Date: Int] = [:]
        for date in dates {
            counts[calendar.startOfDay(for: date), default: 0] += 1
        }
        return counts
            .map { DaySummary(day: $0.key, count: $0.value) }
            .sorted { $0.day > $1.day }
    }
}

/// One calendar day and the number of records on it.
struct DaySummary: Identifiable, Equatable, Sendable {
    /// Start of the day.
    var day: Date
    var count: Int

    var id: Date { day }
}

/// The meals of one meal type within a day.
struct MealSection<Element>: Identifiable {
    var mealType: MealType
    var elements: [Element]

    var id: MealType { mealType }
}

enum MealGrouping {
    /// Groups meals by type in breakfast, lunch, dinner, snack order, each
    /// group sorted by time. Meal types with no meals are left out.
    static func sections<Element>(
        _ elements: [Element],
        mealType: (Element) -> MealType,
        eatenAt: (Element) -> Date
    ) -> [MealSection<Element>] {
        let grouped = Dictionary(grouping: elements, by: mealType)
        return MealType.allCases
            .sorted { $0.sortOrder < $1.sortOrder }
            .compactMap { type in
                guard let meals = grouped[type], !meals.isEmpty else { return nil }
                return MealSection(
                    mealType: type,
                    elements: meals.sorted { eatenAt($0) < eatenAt($1) }
                )
            }
    }
}
