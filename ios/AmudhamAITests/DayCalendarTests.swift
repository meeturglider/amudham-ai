import Foundation
import Testing
@testable import AmudhamAI

struct DayCalendarTests {
    @Test func dayIntervalIsHalfOpenAroundMidnight() {
        let calendar = indiaCalendar()
        let interval = DayCalendar.dayInterval(containing: date(2026, 12, 6, 15), calendar: calendar)

        let lastMinute = date(2026, 12, 6, 23, 59, calendar: calendar)
        let nextMidnight = date(2026, 12, 7, 0, 0, calendar: calendar)

        #expect(interval.start == date(2026, 12, 6, 0, 0, calendar: calendar))
        #expect(interval.end == nextMidnight)
        #expect(lastMinute >= interval.start && lastMinute < interval.end)
        // The range check used by the day query excludes the next midnight.
        #expect(!(nextMidnight < interval.end))
    }

    @Test func dayDependsOnTimeZone() {
        // 20:00 UTC on 6 Dec is 01:30 on 7 Dec in India.
        var utc = Calendar(identifier: .gregorian)
        utc.timeZone = TimeZone(identifier: "UTC")!
        let instant = date(2026, 12, 6, 20, 0, calendar: utc)

        let india = indiaCalendar()
        #expect(utc.component(.day, from: DayCalendar.dayInterval(containing: instant, calendar: utc).start) == 6)
        #expect(india.component(.day, from: DayCalendar.dayInterval(containing: instant, calendar: india).start) == 7)
    }

    @Test func daySummariesCountMealsPerDayNewestFirst() {
        let calendar = indiaCalendar()
        let dates = [
            date(2026, 12, 5, 8, calendar: calendar),
            date(2026, 12, 6, 23, 59, calendar: calendar),
            date(2026, 12, 6, 0, 1, calendar: calendar),
            date(2026, 12, 7, 0, 0, calendar: calendar),
            date(2026, 12, 5, 20, calendar: calendar),
        ]
        let summaries = DayCalendar.daySummaries(for: dates, calendar: calendar)
        #expect(summaries.map(\.day) == [
            date(2026, 12, 7, 0, 0, calendar: calendar),
            date(2026, 12, 6, 0, 0, calendar: calendar),
            date(2026, 12, 5, 0, 0, calendar: calendar),
        ])
        #expect(summaries.map(\.count) == [1, 2, 2])
    }

    @Test func daySummariesOfNoDatesIsEmpty() {
        #expect(DayCalendar.daySummaries(for: []).isEmpty)
    }

    @Test func mealsAreGroupedInMealOrderThenByTime() {
        struct Entry { var type: MealType; var time: Date; var name: String }
        let entries = [
            Entry(type: .snack, time: date(2026, 12, 6, 16), name: "tea"),
            Entry(type: .dinner, time: date(2026, 12, 6, 20), name: "dinner"),
            Entry(type: .breakfast, time: date(2026, 12, 6, 9), name: "late breakfast"),
            Entry(type: .breakfast, time: date(2026, 12, 6, 7), name: "early breakfast"),
            Entry(type: .snack, time: date(2026, 12, 6, 11), name: "fruit"),
        ]

        let sections = MealGrouping.sections(entries, mealType: \.type, eatenAt: \.time)

        #expect(sections.map(\.mealType) == [.breakfast, .dinner, .snack]) // No empty lunch section.
        #expect(sections[0].elements.map(\.name) == ["early breakfast", "late breakfast"])
        #expect(sections[2].elements.map(\.name) == ["fruit", "tea"])
    }
}
