import Charts
import SwiftUI

/// Glucose readings over time as points, coloured and shaped by category.
/// It shows no target range and no high or low flags.
struct GlucoseChartView: View {
    let points: [GlucoseChartPoint]
    let unit: GlucoseUnit
    let range: GlucoseChartRange
    let interval: DateInterval

    var body: some View {
        if points.isEmpty {
            Text("No readings in the last \(range.title).")
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, minHeight: 200)
        } else {
            Chart(points) { point in
                PointMark(
                    x: .value("Date", point.date),
                    y: .value("Glucose", point.value)
                )
                // Shape as well as colour, so categories are not told apart by colour alone.
                .foregroundStyle(by: .value("When", point.category.displayName))
                .symbol(by: .value("When", point.category.displayName))
                .accessibilityLabel(Text("\(point.category.displayName), \(point.date.formatted(date: .abbreviated, time: .shortened))"))
                .accessibilityValue(Text(unit.formatted(point.value, in: unit)))
            }
            .chartXScale(domain: interval.start...interval.end)
            .chartYAxisLabel(unit.symbol)
            .chartLegend(position: .bottom, alignment: .leading)
            .frame(minHeight: 220)
            .padding(.vertical, 8)
        }
    }
}
