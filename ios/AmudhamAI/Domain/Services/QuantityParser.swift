import Foundation

/// Reads and writes food quantities as typed text.
///
/// "." is always accepted as the decimal separator. The locale's own separator
/// (for example "," in many European locales) is accepted too. Grouping
/// separators are rejected, so "1,5" is never read as 15.
enum QuantityParser {
    /// The number in `text`, or `nil` if it is not a plain decimal number.
    /// This does not check the range of the value.
    static func parse(_ text: String, locale: Locale = .current) -> Double? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        // Allow only ASCII digits and at most one "." or ",". This rejects
        // "nan", "inf", exponents, hex and signs, which Double(_:) would accept.
        let separators = trimmed.filter { $0 == "." || $0 == "," }
        guard separators.count <= 1,
              trimmed.allSatisfy({ ("0"..."9").contains($0) || $0 == "." || $0 == "," })
        else { return nil }

        if separators.isEmpty || separators == "." {
            return Double(trimmed)
        }
        // A single "," is accepted only where it is the locale's decimal separator.
        if locale.decimalSeparator == "," {
            return Double(trimmed.replacingOccurrences(of: ",", with: "."))
        }
        return nil
    }

    /// Whether `text` is a quantity that can be saved: a finite number greater than zero.
    static func isValidQuantity(_ text: String, locale: Locale = .current) -> Bool {
        guard let value = parse(text, locale: locale) else { return false }
        return value.isFinite && value > 0
    }

    /// `value` as editable text, using the locale's decimal separator, no
    /// grouping, and at most two decimal places. `parse` reads it back.
    static func string(from value: Double, locale: Locale = .current) -> String {
        // Format with a fixed POSIX locale so the digits are always ASCII.
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.numberStyle = .decimal
        formatter.usesGroupingSeparator = false
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = 2
        let text = formatter.string(from: NSNumber(value: value)) ?? String(value)
        return locale.decimalSeparator == "," ? text.replacingOccurrences(of: ".", with: ",") : text
    }
}
