import Foundation
import Observation
import SwiftData

/// State and actions for adding or editing a meal.
///
/// The editor changes only a `MealDraft`. The store changes when the user saves,
/// so cancelling never leaves a half-edited meal behind.
@Observable
@MainActor
final class MealEditorModel {
    var draft: MealDraft
    let meal: Meal?

    private let original: MealDraft
    private let locale: Locale

    init(meal: Meal?, defaultDate: Date, locale: Locale = .current) {
        self.meal = meal
        self.locale = locale
        let draft: MealDraft
        if let meal {
            draft = MealDraft(
                mealType: meal.mealType,
                eatenAt: meal.eatenAt,
                notes: meal.notes,
                items: meal.sortedItems.map { item in
                    MealItemDraft(
                        id: item.id,
                        name: item.name,
                        quantityText: QuantityParser.string(from: item.quantity, locale: locale),
                        unit: item.unit,
                        source: item.source,
                        referenceFoodID: item.referenceFoodID
                    )
                }
            )
        } else {
            draft = .new(at: defaultDate)
        }
        self.draft = draft
        self.original = draft
    }

    var isEditing: Bool { meal != nil }
    var hasChanges: Bool { draft != original }
    var canSave: Bool { draft.validated(locale: locale) != nil }

    /// The message shown when no item is filled in, if that is the problem.
    var formMessage: String? {
        draft.validationIssues(locale: locale).contains(.noItems)
            ? MealValidationIssue.noItems.message
            : nil
    }

    /// The validation message for one item row, or `nil`. Blank rows show no message.
    func message(for item: MealItemDraft) -> String? {
        guard !item.isBlank else { return nil }
        return draft.validationIssues(locale: locale).first { issue in
            switch issue {
            case .missingName(let id), .invalidQuantity(let id): id == item.id
            case .noItems: false
            }
        }?.message
    }

    func addItem() {
        draft.items.append(MealItemDraft())
    }

    func removeItems(at offsets: IndexSet) {
        draft.items.remove(atOffsets: offsets)
    }

    func save(in context: ModelContext) throws {
        guard let validated = draft.validated(locale: locale) else { return }
        try MealWriter.save(validated, to: meal, in: context)
    }

    func delete(in context: ModelContext) throws {
        guard let meal else { return }
        try MealWriter.delete(meal, in: context)
    }
}
