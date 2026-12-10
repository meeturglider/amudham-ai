import SwiftData
import SwiftUI

/// One glucose reading, shown in the display unit.
struct GlucoseRow: View {
    let reading: GlucoseReading
    let displayUnit: GlucoseUnit

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text(reading.formattedValue(in: displayUnit))
                    .font(.headline.monospacedDigit())
                Text(reading.category.displayName)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                if reading.unit != displayUnit {
                    Text("Entered as \(reading.formattedValue(in: reading.unit))")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                if !reading.notes.isEmpty {
                    Text(reading.notes)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
            }
            Spacer()
            Text(reading.measuredAt, style: .time)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
    }
}

/// A list section with one day's glucose readings, used on Today.
struct GlucoseDaySection: View {
    @Query private var readings: [GlucoseReading]

    let displayUnit: GlucoseUnit
    let onAdd: () -> Void
    let onSelect: (GlucoseReading) -> Void
    let onRequestDelete: (GlucoseReading) -> Void

    init(
        day: Date,
        displayUnit: GlucoseUnit,
        onAdd: @escaping () -> Void,
        onSelect: @escaping (GlucoseReading) -> Void,
        onRequestDelete: @escaping (GlucoseReading) -> Void
    ) {
        let interval = DayCalendar.dayInterval(containing: day)
        let start = interval.start
        let end = interval.end
        _readings = Query(
            filter: #Predicate<GlucoseReading> { $0.measuredAt >= start && $0.measuredAt < end },
            sort: \GlucoseReading.measuredAt
        )
        self.displayUnit = displayUnit
        self.onAdd = onAdd
        self.onSelect = onSelect
        self.onRequestDelete = onRequestDelete
    }

    var body: some View {
        Section("Glucose") {
            if readings.isEmpty {
                EmptySectionRow(message: "No glucose readings for this day.", actionTitle: "Add reading", action: onAdd)
            } else {
                ForEach(readings) { reading in
                    GlucoseReadingButton(
                        reading: reading,
                        displayUnit: displayUnit,
                        onSelect: onSelect,
                        onRequestDelete: onRequestDelete
                    )
                }
            }
        }
    }
}

/// A tappable reading row that opens the editor, with swipe to delete.
struct GlucoseReadingButton: View {
    let reading: GlucoseReading
    let displayUnit: GlucoseUnit
    let onSelect: (GlucoseReading) -> Void
    let onRequestDelete: (GlucoseReading) -> Void

    var body: some View {
        Button {
            onSelect(reading)
        } label: {
            GlucoseRow(reading: reading, displayUnit: displayUnit)
        }
        .foregroundStyle(.primary)
        .accessibilityHint(Text("Opens the reading to edit"))
        .swipeActions {
            // A plain red button so the row stays until the deletion is confirmed.
            Button {
                onRequestDelete(reading)
            } label: {
                Label("Delete", systemImage: "trash")
            }
            .tint(.red)
        }
    }
}

extension View {
    /// Confirms and performs deletion of a glucose reading.
    func glucoseDeleteConfirmation(_ reading: Binding<GlucoseReading?>, in context: ModelContext) -> some View {
        deleteConfirmation(
            "Delete this reading?",
            item: reading,
            message: "This glucose reading will be permanently deleted.",
            actionTitle: "Delete reading",
            failureMessage: String(localized: "The reading couldn't be deleted. Please try again.")
        ) { reading in
            try GlucoseWriter.delete(reading, in: context)
        }
    }
}
