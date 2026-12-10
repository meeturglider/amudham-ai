import Foundation

/// Units for a blood glucose value.
///
/// Readings are stored in the unit they were entered in and converted only
/// for display.
///
/// Raw values are persisted. Do not rename existing cases.
enum GlucoseUnit: String, CaseIterable, Identifiable, Codable, Sendable {
    case mgPerDL
    case mmolPerL

    var id: String { rawValue }

    /// mg/dL per mmol/L for glucose (molar mass 180.16 g/mol).
    static let mgPerDLPerMmolPerL = 18.0182

    /// Values outside this range (in this unit) can still be saved, but the
    /// user is asked to confirm first, to catch typing mistakes.
    /// This is a typo check, not a clinical high or low threshold.
    ///
    /// The bounds are set per unit, as shown to the user (20–600 mg/dL is about
    /// 1.1–33.3 mmol/L), so the check always agrees with the message.
    var typicalRange: ClosedRange<Double> {
        switch self {
        case .mgPerDL: 20...600
        case .mmolPerL: 1.1...33.3
        }
    }

    var symbol: String {
        switch self {
        case .mgPerDL: String(localized: "mg/dL")
        case .mmolPerL: String(localized: "mmol/L")
        }
    }

    /// Decimal places shown for this unit: whole numbers for mg/dL, one place for mmol/L.
    var displayFractionDigits: Int {
        switch self {
        case .mgPerDL: 0
        case .mmolPerL: 1
        }
    }

    func convert(_ value: Double, to target: GlucoseUnit) -> Double {
        switch (self, target) {
        case (.mgPerDL, .mmolPerL): value / Self.mgPerDLPerMmolPerL
        case (.mmolPerL, .mgPerDL): value * Self.mgPerDLPerMmolPerL
        default: value
        }
    }

    /// Whether `value` in this unit lies within the typical (typo-check) range.
    func isWithinTypicalRange(_ value: Double) -> Bool {
        typicalRange.contains(value)
    }

    /// `value` (given in `self`) converted to `displayUnit` and rounded for display,
    /// e.g. "112 mg/dL" or "6.2 mmol/L".
    func formatted(_ value: Double, in displayUnit: GlucoseUnit, locale: Locale = .current) -> String {
        let converted = convert(value, to: displayUnit)
        let number = converted.formatted(
            .number
                .precision(.fractionLength(displayUnit.displayFractionDigits))
                .grouping(.never)
                .locale(locale)
        )
        return "\(number) \(displayUnit.symbol)"
    }

    /// The typical range expressed in this unit, for messages, e.g. "20–600 mg/dL".
    func typicalRangeDescription(locale: Locale = .current) -> String {
        let style = FloatingPointFormatStyle<Double>.number
            .precision(.fractionLength(displayFractionDigits))
            .grouping(.never)
            .locale(locale)
        let lower = typicalRange.lowerBound.formatted(style)
        let upper = typicalRange.upperBound.formatted(style)
        return "\(lower)–\(upper) \(symbol)"
    }
}
