import Foundation

/// An editable, not-yet-saved food item. Text fields hold exactly what the user typed.
struct MealItemDraft: Identifiable, Equatable, Sendable {
    var id: UUID = UUID()
    var name: String = ""
    var quantityText: String = ""
    var unit: PortionUnit = .serving
    var source: ValueSource = .manual
    /// Link to a reference food. Unused until the nutrition engine milestone.
    var referenceFoodID: String?

    /// A row the user has not typed anything into. Blank rows are ignored on save.
    var isBlank: Bool {
        name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && quantityText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}

/// An editable, not-yet-saved meal.
struct MealDraft: Equatable, Sendable {
    var mealType: MealType
    var eatenAt: Date
    var notes: String = ""
    var items: [MealItemDraft]

    /// A new meal at `date`, with a suggested meal type and one empty item row.
    static func new(at date: Date, calendar: Calendar = .current) -> MealDraft {
        MealDraft(
            mealType: .suggested(for: date, calendar: calendar),
            eatenAt: date,
            items: [MealItemDraft()]
        )
    }
}

/// A problem that prevents a draft from being saved.
enum MealValidationIssue: Equatable, Sendable {
    case noItems
    case missingName(itemID: UUID)
    case invalidQuantity(itemID: UUID)

    var message: String {
        switch self {
        case .noItems: String(localized: "Add at least one food item.")
        case .missingName: String(localized: "Enter a food name.")
        case .invalidQuantity: String(localized: "Enter an amount greater than 0.")
        }
    }
}

/// A meal that has passed validation and is ready to be stored.
struct ValidatedMeal: Equatable, Sendable {
    struct Item: Equatable, Sendable {
        var id: UUID
        var name: String
        var quantity: Double
        var unit: PortionUnit
        var source: ValueSource
        var referenceFoodID: String?
    }

    var mealType: MealType
    var eatenAt: Date
    var notes: String
    var items: [Item]
}

extension MealDraft {
    /// All problems in the draft. Blank item rows are ignored.
    func validationIssues(locale: Locale = .current) -> [MealValidationIssue] {
        let filled = items.filter { !$0.isBlank }
        guard !filled.isEmpty else { return [.noItems] }

        var issues: [MealValidationIssue] = []
        for item in filled {
            if item.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                issues.append(.missingName(itemID: item.id))
            }
            if !QuantityParser.isValidQuantity(item.quantityText, locale: locale) {
                issues.append(.invalidQuantity(itemID: item.id))
            }
        }
        return issues
    }

    /// The draft as a meal ready to save, or `nil` if it has validation issues.
    ///
    /// Saving from the review screen counts as the user's confirmation,
    /// so any AI-estimated item becomes `.aiConfirmed`.
    func validated(locale: Locale = .current) -> ValidatedMeal? {
        guard validationIssues(locale: locale).isEmpty else { return nil }

        var result: [ValidatedMeal.Item] = []
        for item in items where !item.isBlank {
            guard let quantity = QuantityParser.parse(item.quantityText, locale: locale) else { return nil }
            result.append(ValidatedMeal.Item(
                id: item.id,
                name: item.name.trimmingCharacters(in: .whitespacesAndNewlines),
                quantity: quantity,
                unit: item.unit,
                source: item.source.afterUserReview,
                referenceFoodID: item.referenceFoodID
            ))
        }

        return ValidatedMeal(
            mealType: mealType,
            eatenAt: eatenAt,
            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines),
            items: result
        )
    }
}
