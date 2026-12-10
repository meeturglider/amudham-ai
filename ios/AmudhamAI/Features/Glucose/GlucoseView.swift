import SwiftData
import SwiftUI

/// The Glucose tab: a trend chart, then all readings grouped by day.
struct GlucoseView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \GlucoseReading.measuredAt, order: .reverse) private var readings: [GlucoseReading]
    @AppStorage(AppSettings.glucoseDisplayUnitKey) private var displayUnit: GlucoseUnit = AppSettings.defaultGlucoseUnit

    @State private var range: GlucoseChartRange = .week
    @State private var editorRequest: GlucoseEditorRequest?
    @State private var readingPendingDeletion: GlucoseReading?

    var body: some View {
        NavigationStack {
            Group {
                if readings.isEmpty {
                    ContentUnavailableView {
                        Label("No glucose readings", systemImage: "drop")
                    } description: {
                        Text("Readings you enter from your meter will appear here, with a chart of how they change over time.")
                    } actions: {
                        Button("Add reading") { editorRequest = .newReading(on: .now) }
                            .buttonStyle(.borderedProminent)
                    }
                } else {
                    readingsList
                }
            }
            .navigationTitle("Glucose")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        editorRequest = .newReading(on: .now)
                    } label: {
                        Label("Add reading", systemImage: "plus")
                    }
                }
            }
            .sheet(item: $editorRequest) { request in
                GlucoseEditorView(request: request, defaultUnit: displayUnit)
            }
            .glucoseDeleteConfirmation($readingPendingDeletion, in: modelContext)
        }
    }

    private var readingsList: some View {
        let now = Date.now
        return List {
            Section {
                Picker("Period", selection: $range) {
                    ForEach(GlucoseChartRange.allCases) { range in
                        Text(range.title).tag(range)
                    }
                }
                .pickerStyle(.segmented)

                GlucoseChartView(
                    points: GlucoseTrend.chartPoints(
                        from: readings.map(\.sample),
                        range: range,
                        displayUnit: displayUnit,
                        now: now
                    ),
                    unit: displayUnit,
                    range: range,
                    interval: range.interval(endingOn: now)
                )
            } header: {
                Text("Trend")
            } footer: {
                Text("Readings you entered from your meter.")
            }

            ForEach(DayCalendar.groupedByDay(readings, date: \.measuredAt)) { group in
                Section {
                    ForEach(group.elements) { reading in
                        GlucoseReadingButton(
                            reading: reading,
                            displayUnit: displayUnit,
                            onSelect: { editorRequest = .edit($0) },
                            onRequestDelete: { readingPendingDeletion = $0 }
                        )
                    }
                } header: {
                    Text(group.day, format: .dateTime.weekday(.wide).day().month(.wide).year())
                }
            }
        }
    }
}

#if DEBUG
#Preview {
    GlucoseView()
        .modelContainer(SampleData.previewContainer())
}
#endif
