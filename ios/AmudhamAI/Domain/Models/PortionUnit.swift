import Foundation

/// Units a user can record a food quantity in.
///
/// Household units (cup, bowl, piece …) are kept as entered. Converting them
/// to grams for nutrition calculation is a later milestone and will depend on
/// the food reference dataset.
///
/// Raw values are persisted. Do not rename existing cases.
enum PortionUnit: String, CaseIterable, Identifiable, Codable, Sendable {
    case gram
    case millilitre
    case piece
    case cup
    case bowl
    case tablespoon
    case teaspoon
    case serving

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .gram: String(localized: "Grams (g)")
        case .millilitre: String(localized: "Millilitres (ml)")
        case .piece: String(localized: "Pieces")
        case .cup: String(localized: "Cups")
        case .bowl: String(localized: "Bowls (katori)")
        case .tablespoon: String(localized: "Tablespoons")
        case .teaspoon: String(localized: "Teaspoons")
        case .serving: String(localized: "Servings")
        }
    }

    /// Short label shown after a quantity, e.g. "150 g" or "2 pieces".
    var shortLabel: String {
        switch self {
        case .gram: String(localized: "g")
        case .millilitre: String(localized: "ml")
        case .piece: String(localized: "piece(s)")
        case .cup: String(localized: "cup(s)")
        case .bowl: String(localized: "bowl(s)")
        case .tablespoon: String(localized: "tbsp")
        case .teaspoon: String(localized: "tsp")
        case .serving: String(localized: "serving(s)")
        }
    }
}
