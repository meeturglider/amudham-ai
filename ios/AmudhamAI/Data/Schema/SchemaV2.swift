import Foundation
import SwiftData

/// Version 2 of the on-device store: adds glucose readings.
///
/// The meal models are unchanged, so V2 reuses the `SchemaV1` classes. Only new
/// or changed models are defined here.
enum SchemaV2: VersionedSchema {
    static var versionIdentifier: Schema.Version { Schema.Version(2, 0, 0) }

    static var models: [any PersistentModel.Type] {
        [SchemaV1.Meal.self, SchemaV1.MealItem.self, GlucoseReading.self]
    }

    /// A blood glucose value the user measured with their meter and entered.
    @Model
    final class GlucoseReading {
        var id: UUID = UUID()
        /// The value exactly as entered, in `unit`.
        var value: Double = 0
        var unitRaw: String = GlucoseUnit.mgPerDL.rawValue
        var measuredAt: Date = Date.now
        var categoryRaw: String = GlucoseCategory.other.rawValue
        var notes: String = ""
        var createdAt: Date = Date.now
        var updatedAt: Date = Date.now

        init(
            id: UUID = UUID(),
            value: Double,
            unit: GlucoseUnit,
            measuredAt: Date,
            category: GlucoseCategory,
            notes: String = "",
            createdAt: Date = .now
        ) {
            self.id = id
            self.value = value
            self.unitRaw = unit.rawValue
            self.measuredAt = measuredAt
            self.categoryRaw = category.rawValue
            self.notes = notes
            self.createdAt = createdAt
            self.updatedAt = createdAt
        }
    }
}

typealias GlucoseReading = SchemaV2.GlucoseReading

extension SchemaV2.GlucoseReading {
    /// An unrecognised stored value falls back to mg/dL. This cannot happen with today's cases.
    var unit: GlucoseUnit {
        get { GlucoseUnit(rawValue: unitRaw) ?? .mgPerDL }
        set { unitRaw = newValue.rawValue }
    }

    var category: GlucoseCategory {
        get { GlucoseCategory(rawValue: categoryRaw) ?? .other }
        set { categoryRaw = newValue.rawValue }
    }

    var sample: GlucoseSample {
        GlucoseSample(id: id, value: value, unit: unit, measuredAt: measuredAt, category: category)
    }

    func formattedValue(in displayUnit: GlucoseUnit) -> String {
        unit.formatted(value, in: displayUnit)
    }
}
