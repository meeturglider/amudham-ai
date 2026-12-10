import Foundation

/// When a glucose reading was taken.
///
/// Raw values are persisted. Do not rename existing cases.
enum GlucoseCategory: String, CaseIterable, Identifiable, Codable, Sendable {
    case fasting
    case preMeal
    case postMeal
    case bedtime
    case other

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .fasting: String(localized: "Fasting")
        case .preMeal: String(localized: "Before a meal")
        case .postMeal: String(localized: "After a meal")
        case .bedtime: String(localized: "Bedtime")
        case .other: String(localized: "Other")
        }
    }
}
