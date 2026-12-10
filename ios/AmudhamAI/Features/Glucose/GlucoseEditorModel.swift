import Foundation
import Observation
import SwiftData

/// A request to open the glucose reading editor.
struct GlucoseEditorRequest: Identifiable {
    let id = UUID()
    let reading: GlucoseReading?
    let defaultDate: Date

    static func edit(_ reading: GlucoseReading) -> GlucoseEditorRequest {
        GlucoseEditorRequest(reading: reading, defaultDate: reading.measuredAt)
    }

    static func newReading(on day: Date, now: Date = .now, calendar: Calendar = .current) -> GlucoseEditorRequest {
        GlucoseEditorRequest(reading: nil, defaultDate: DayCalendar.defaultEntryDate(on: day, now: now, calendar: calendar))
    }
}

/// State and actions for adding or editing a glucose reading. The store changes only on save.
@Observable
@MainActor
final class GlucoseEditorModel {
    var draft: GlucoseReadingDraft
    let reading: GlucoseReading?

    private let original: GlucoseReadingDraft
    private let locale: Locale

    /// - Parameter defaultUnit: the unit a new reading starts in (the user's display unit).
    ///   An existing reading always keeps the unit it was entered in.
    init(reading: GlucoseReading?, defaultDate: Date, defaultUnit: GlucoseUnit, locale: Locale = .current) {
        self.reading = reading
        self.locale = locale
        let draft: GlucoseReadingDraft
        if let reading {
            draft = GlucoseReadingDraft(
                valueText: QuantityParser.string(from: reading.value, locale: locale),
                unit: reading.unit,
                category: reading.category,
                measuredAt: reading.measuredAt,
                notes: reading.notes
            )
        } else {
            draft = .new(at: defaultDate, unit: defaultUnit)
        }
        self.draft = draft
        self.original = draft
    }

    var isEditing: Bool { reading != nil }
    var hasChanges: Bool { draft != original }
    var validated: ValidatedGlucoseReading? { draft.validated(locale: locale) }
    var canSave: Bool { validated != nil }

    /// Shown under the value field once something has been typed and is invalid.
    var valueMessage: String? {
        draft.validationIssues(locale: locale).contains(.invalidValue)
            ? GlucoseValidationIssue.invalidValue.message
            : nil
    }

    /// The message shown when the value is outside the typical range, or `nil`.
    var rangeConfirmationMessage: String? {
        guard let validated, validated.needsConfirmation else { return nil }
        let value = validated.unit.formatted(validated.value, in: validated.unit, locale: locale)
        let range = validated.unit.typicalRangeDescription(locale: locale)
        return String(localized: "\(value) is outside the usual range of \(range). Please check that it matches your meter.")
    }

    func save(in context: ModelContext) throws {
        guard let validated else { return }
        try GlucoseWriter.save(validated, to: reading, in: context)
    }

    func delete(in context: ModelContext) throws {
        guard let reading else { return }
        try GlucoseWriter.delete(reading, in: context)
    }
}
