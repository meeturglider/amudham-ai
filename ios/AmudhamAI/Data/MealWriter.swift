import Foundation
import SwiftData

/// Writes meals to the store. Views never change meal models directly;
/// they edit a `MealDraft` and pass the validated result here.
@MainActor
enum MealWriter {
    /// Creates a new meal, or updates `existing`, from a validated draft, then saves.
    ///
    /// Item IDs are preserved: items matched by ID are updated, new ones are
    /// inserted and items no longer in the draft are deleted.
    @discardableResult
    static func save(
        _ validated: ValidatedMeal,
        to existing: Meal? = nil,
        in context: ModelContext,
        now: Date = .now
    ) throws -> Meal {
        let meal: Meal
        if let existing {
            meal = existing
        } else {
            meal = Meal(eatenAt: validated.eatenAt, mealType: validated.mealType, createdAt: now)
            context.insert(meal)
        }

        meal.eatenAt = validated.eatenAt
        meal.mealType = validated.mealType
        meal.notes = validated.notes
        meal.updatedAt = now

        let keptIDs = Set(validated.items.map(\.id))
        for item in meal.items where !keptIDs.contains(item.id) {
            context.delete(item)
        }

        let existingByID = Dictionary(
            meal.items.filter { keptIDs.contains($0.id) }.map { ($0.id, $0) },
            uniquingKeysWith: { first, _ in first }
        )

        for (position, value) in validated.items.enumerated() {
            if let item = existingByID[value.id] {
                item.name = value.name
                item.quantity = value.quantity
                item.unit = value.unit
                item.source = value.source
                item.referenceFoodID = value.referenceFoodID
                item.position = position
            } else {
                let item = MealItem(
                    id: value.id,
                    name: value.name,
                    quantity: value.quantity,
                    unit: value.unit,
                    source: value.source,
                    referenceFoodID: value.referenceFoodID,
                    position: position
                )
                context.insert(item)
                item.meal = meal
            }
        }

        do {
            try context.save()
        } catch {
            context.rollback()
            AppLog.persistence.error("Saving a meal failed: \(error.localizedDescription, privacy: .private)")
            throw error
        }
        return meal
    }

    /// Deletes a meal and its items, then saves.
    static func delete(_ meal: Meal, in context: ModelContext) throws {
        context.delete(meal)
        do {
            try context.save()
        } catch {
            context.rollback()
            AppLog.persistence.error("Deleting a meal failed: \(error.localizedDescription, privacy: .private)")
            throw error
        }
    }
}
