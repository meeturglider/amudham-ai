import Foundation

/// The kind of meal being logged.
///
/// Raw values are persisted. Do not rename existing cases.
enum MealType: String, CaseIterable, Identifiable, Codable, Sendable {
    case breakfast
    case lunch
    case dinner
    case snack

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .breakfast: String(localized: "Breakfast")
        case .lunch: String(localized: "Lunch")
        case .dinner: String(localized: "Dinner")
        case .snack: String(localized: "Snack")
        }
    }

    /// Order in which meal types are shown within a day.
    var sortOrder: Int {
        switch self {
        case .breakfast: 0
        case .lunch: 1
        case .dinner: 2
        case .snack: 3
        }
    }

    /// A suggested meal type for a time of day. This is only a default;
    /// the user can always change it.
    ///
    /// - 04:00–10:59 breakfast
    /// - 11:00–15:59 lunch
    /// - 18:00–22:59 dinner
    /// - any other time: snack
    static func suggested(for date: Date, calendar: Calendar = .current) -> MealType {
        let hour = calendar.component(.hour, from: date)
        switch hour {
        case 4..<11: return .breakfast
        case 11..<16: return .lunch
        case 18..<23: return .dinner
        default: return .snack
        }
    }
}
