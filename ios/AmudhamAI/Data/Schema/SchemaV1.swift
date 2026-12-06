import Foundation
import SwiftData

/// Version 1 of the on-device store.
///
/// When a model changes, add a new `SchemaV2` (do not edit this one) and a
/// migration stage in `AmudhamMigrationPlan`, so users never lose records on update.
///
/// Enum values are stored as raw strings, which keeps them usable in
/// `#Predicate` queries. Every property has a default value, which keeps
/// future migrations simple.
enum SchemaV1: VersionedSchema {
    static var versionIdentifier: Schema.Version { Schema.Version(1, 0, 0) }

    static var models: [any PersistentModel.Type] {
        [Meal.self, MealItem.self]
    }

    @Model
    final class Meal {
        var id: UUID = UUID()
        var eatenAt: Date = Date.now
        var mealTypeRaw: String = MealType.snack.rawValue
        var notes: String = ""
        var createdAt: Date = Date.now
        var updatedAt: Date = Date.now

        @Relationship(deleteRule: .cascade, inverse: \MealItem.meal)
        var items: [MealItem] = []

        init(id: UUID = UUID(), eatenAt: Date, mealType: MealType, notes: String = "", createdAt: Date = .now) {
            self.id = id
            self.eatenAt = eatenAt
            self.mealTypeRaw = mealType.rawValue
            self.notes = notes
            self.createdAt = createdAt
            self.updatedAt = createdAt
        }
    }

    @Model
    final class MealItem {
        var id: UUID = UUID()
        var name: String = ""
        var quantity: Double = 0
        var unitRaw: String = PortionUnit.serving.rawValue
        var sourceRaw: String = ValueSource.manual.rawValue
        /// Link to a reference food. Unused until the nutrition engine milestone.
        var referenceFoodID: String?
        /// Display order within the meal. SwiftData does not keep array order.
        var position: Int = 0
        var meal: Meal?

        init(
            id: UUID = UUID(),
            name: String,
            quantity: Double,
            unit: PortionUnit,
            source: ValueSource,
            referenceFoodID: String? = nil,
            position: Int
        ) {
            self.id = id
            self.name = name
            self.quantity = quantity
            self.unitRaw = unit.rawValue
            self.sourceRaw = source.rawValue
            self.referenceFoodID = referenceFoodID
            self.position = position
        }
    }
}

typealias Meal = SchemaV1.Meal
typealias MealItem = SchemaV1.MealItem

// MARK: - Typed accessors

extension SchemaV1.Meal {
    /// An unrecognised stored value falls back to `.snack` instead of failing.
    /// This cannot happen with the cases defined today.
    var mealType: MealType {
        get { MealType(rawValue: mealTypeRaw) ?? .snack }
        set { mealTypeRaw = newValue.rawValue }
    }

    var sortedItems: [MealItem] {
        items.sorted { $0.position < $1.position }
    }
}

extension SchemaV1.MealItem {
    var unit: PortionUnit {
        get { PortionUnit(rawValue: unitRaw) ?? .serving }
        set { unitRaw = newValue.rawValue }
    }

    /// An unrecognised stored value is treated as an unreviewed estimate, the
    /// safest reading of unknown data.
    var source: ValueSource {
        get { ValueSource(rawValue: sourceRaw) ?? .aiEstimated }
        set { sourceRaw = newValue.rawValue }
    }
}
