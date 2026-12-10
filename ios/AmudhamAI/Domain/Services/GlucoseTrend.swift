import Foundation

/// A stored glucose reading as plain values, independent of storage.
struct GlucoseSample: Equatable, Sendable {
    var id: UUID
    var value: Double
    var unit: GlucoseUnit
    var measuredAt: Date
    var category: GlucoseCategory
}

/// A point on the trend chart, already converted to the display unit.
struct GlucoseChartPoint: Identifiable, Equatable, Sendable {
    var id: UUID
    var date: Date
    var value: Double
    var category: GlucoseCategory
}

/// How far back the trend chart looks.
enum GlucoseChartRange: Int, CaseIterable, Identifiable, Sendable {
    case week = 7
    case month = 30
    case quarter = 90

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .week: String(localized: "7 days")
        case .month: String(localized: "30 days")
        case .quarter: String(localized: "90 days")
        }
    }

    /// The last `rawValue` calendar days, today included: from the start of
    /// day (n − 1) days ago to the start of tomorrow.
    func interval(endingOn now: Date, calendar: Calendar = .current) -> DateInterval {
        let today = DayCalendar.dayInterval(containing: now, calendar: calendar)
        let start = calendar.date(byAdding: .day, value: -(rawValue - 1), to: today.start) ?? today.start
        return DateInterval(start: start, end: today.end)
    }
}

enum GlucoseTrend {
    /// Samples within `range`, converted to `displayUnit`, oldest first.
    static func chartPoints(
        from samples: [GlucoseSample],
        range: GlucoseChartRange,
        displayUnit: GlucoseUnit,
        now: Date,
        calendar: Calendar = .current
    ) -> [GlucoseChartPoint] {
        let interval = range.interval(endingOn: now, calendar: calendar)
        return samples
            .filter { $0.measuredAt >= interval.start && $0.measuredAt < interval.end }
            .sorted { $0.measuredAt < $1.measuredAt }
            .map {
                GlucoseChartPoint(
                    id: $0.id,
                    date: $0.measuredAt,
                    value: $0.unit.convert($0.value, to: displayUnit),
                    category: $0.category
                )
            }
    }
}
