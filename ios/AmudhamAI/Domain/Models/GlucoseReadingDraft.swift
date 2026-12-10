import Foundation

/// An editable, not-yet-saved glucose reading. `valueText` holds exactly what the user typed.
struct GlucoseReadingDraft: Equatable, Sendable {
    var valueText: String = ""
    var unit: GlucoseUnit
    /// Not set until the user picks one. The category is never guessed.
    var category: GlucoseCategory?
    var measuredAt: Date
    var notes: String = ""

    static func new(at date: Date, unit: GlucoseUnit) -> GlucoseReadingDraft {
        GlucoseReadingDraft(unit: unit, category: nil, measuredAt: date)
    }
}

/// A problem that prevents a reading from being saved.
enum GlucoseValidationIssue: Equatable, Sendable {
    case missingValue
    case invalidValue
    case missingCategory

    var message: String {
        switch self {
        case .missingValue: String(localized: "Enter the reading from your meter.")
        case .invalidValue: String(localized: "Enter a number greater than 0.")
        case .missingCategory: String(localized: "Choose when the reading was taken.")
        }
    }
}

/// A reading that has passed validation and is ready to be stored.
struct ValidatedGlucoseReading: Equatable, Sendable {
    var value: Double
    var unit: GlucoseUnit
    var category: GlucoseCategory
    var measuredAt: Date
    var notes: String

    /// True when the value is outside the typical range. The user must confirm before saving.
    var needsConfirmation: Bool { !unit.isWithinTypicalRange(value) }
}

extension GlucoseReadingDraft {
    /// All problems in the draft, in display order.
    func validationIssues(locale: Locale = .current) -> [GlucoseValidationIssue] {
        var issues: [GlucoseValidationIssue] = []
        if valueText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            issues.append(.missingValue)
        } else if !QuantityParser.isValidQuantity(valueText, locale: locale) {
            issues.append(.invalidValue)
        }
        if category == nil {
            issues.append(.missingCategory)
        }
        return issues
    }

    /// The draft as a reading ready to save, or `nil` if it has validation issues.
    func validated(locale: Locale = .current) -> ValidatedGlucoseReading? {
        guard validationIssues(locale: locale).isEmpty,
              let category,
              let value = QuantityParser.parse(valueText, locale: locale)
        else { return nil }

        return ValidatedGlucoseReading(
            value: value,
            unit: unit,
            category: category,
            measuredAt: measuredAt,
            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines)
        )
    }
}
