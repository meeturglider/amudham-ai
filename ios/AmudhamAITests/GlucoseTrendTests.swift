import Foundation
import Testing
@testable import AmudhamAI

struct GlucoseTrendTests {
    private let calendar = indiaCalendar()
    private var now: Date { date(2026, 12, 6, 15, 0, calendar: calendar) }

    private func sample(_ value: Double, _ unit: GlucoseUnit = .mgPerDL, at measuredAt: Date) -> GlucoseSample {
        GlucoseSample(id: UUID(), value: value, unit: unit, measuredAt: measuredAt, category: .fasting)
    }

    @Test(arguments: [
        (GlucoseChartRange.week, 30, 11),  // 30 Nov
        (.month, 7, 11),                   // 7 Nov
        (.quarter, 8, 9),                  // 8 Sep
    ])
    func rangeCoversTodayAndPreviousDays(range: GlucoseChartRange, startDay: Int, startMonth: Int) {
        let interval = range.interval(endingOn: now, calendar: calendar)
        #expect(interval.start == date(2026, startMonth, startDay, 0, 0, calendar: calendar))
        #expect(interval.end == date(2026, 12, 7, 0, 0, calendar: calendar))
    }

    @Test func chartPointsAreFilteredSortedAndConverted() {
        let beforeRange = sample(100, at: date(2026, 11, 29, 23, 59, calendar: calendar))
        let firstMoment = sample(120, at: date(2026, 11, 30, 0, 0, calendar: calendar))
        let mmol = sample(6.2, .mmolPerL, at: date(2026, 12, 6, 8, 0, calendar: calendar))
        let latest = sample(140, at: date(2026, 12, 6, 14, 0, calendar: calendar))

        let points = GlucoseTrend.chartPoints(
            from: [latest, beforeRange, mmol, firstMoment],
            range: .week,
            displayUnit: .mgPerDL,
            now: now,
            calendar: calendar
        )

        #expect(points.map(\.id) == [firstMoment.id, mmol.id, latest.id])
        #expect(points[0].value == 120)
        #expect(abs(points[1].value - 6.2 * GlucoseUnit.mgPerDLPerMmolPerL) < 1e-9)
    }

    @Test func noSamplesGiveNoPoints() {
        #expect(GlucoseTrend.chartPoints(from: [], range: .month, displayUnit: .mmolPerL, now: now, calendar: calendar).isEmpty)
    }

    @Test func groupedByDayIsNewestFirst() {
        let dates = [
            date(2026, 12, 5, 7, calendar: calendar),
            date(2026, 12, 6, 7, calendar: calendar),
            date(2026, 12, 6, 22, calendar: calendar),
            date(2026, 12, 5, 22, calendar: calendar),
        ]
        let groups = DayCalendar.groupedByDay(dates, date: { $0 }, calendar: calendar)
        #expect(groups.map(\.day) == [date(2026, 12, 6, 0, 0, calendar: calendar), date(2026, 12, 5, 0, 0, calendar: calendar)])
        #expect(groups[0].elements == [date(2026, 12, 6, 22, calendar: calendar), date(2026, 12, 6, 7, calendar: calendar)])
    }

    @Test func defaultEntryDateForTodayPastAndFutureDays() {
        #expect(DayCalendar.defaultEntryDate(on: now, now: now, calendar: calendar) == now)
        #expect(
            DayCalendar.defaultEntryDate(on: date(2026, 12, 2, 9, calendar: calendar), now: now, calendar: calendar)
                == date(2026, 12, 2, 15, 0, calendar: calendar)
        )
        // Never later than now.
        #expect(DayCalendar.defaultEntryDate(on: date(2026, 12, 8, calendar: calendar), now: now, calendar: calendar) == now)
    }
}
