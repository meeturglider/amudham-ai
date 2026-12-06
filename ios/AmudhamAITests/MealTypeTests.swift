import Foundation
import Testing
@testable import AmudhamAI

struct MealTypeTests {
    @Test(arguments: [
        (3, 59, MealType.snack),
        (4, 0, .breakfast),
        (10, 59, .breakfast),
        (11, 0, .lunch),
        (15, 59, .lunch),
        (16, 0, .snack),
        (17, 59, .snack),
        (18, 0, .dinner),
        (22, 59, .dinner),
        (23, 0, .snack),
        (0, 30, .snack),
    ])
    func suggestionAtBoundaries(hour: Int, minute: Int, expected: MealType) {
        let calendar = indiaCalendar()
        let time = date(2026, 12, 6, hour, minute, calendar: calendar)
        #expect(MealType.suggested(for: time, calendar: calendar) == expected)
    }

    @Test func displayOrderIsBreakfastLunchDinnerSnack() {
        let ordered = MealType.allCases.sorted { $0.sortOrder < $1.sortOrder }
        #expect(ordered == [.breakfast, .lunch, .dinner, .snack])
    }

    @Test func persistedRawValuesAreStable() {
        #expect(MealType.allCases.map(\.rawValue) == ["breakfast", "lunch", "dinner", "snack"])
        #expect(ValueSource.allCases.map(\.rawValue) == ["manual", "aiEstimated", "aiConfirmed"])
        #expect(PortionUnit.allCases.map(\.rawValue) == [
            "gram", "millilitre", "piece", "cup", "bowl", "tablespoon", "teaspoon", "serving",
        ])
    }
}
