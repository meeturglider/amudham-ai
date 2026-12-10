import Foundation
import SwiftData
import Testing
@testable import AmudhamAI

/// Opens stores written by earlier schema versions with the current schema and
/// migration plan, and checks that no records are lost.
@MainActor
struct MigrationTests {
    private let directory: URL

    init() throws {
        directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("MigrationTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    }

    @Test func v1StoreWithMealsOpensAsV2() throws {
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = directory.appendingPathComponent("v1.store")
        let mealID = UUID()
        let itemIDs = [UUID(), UUID()]

        // Write a store with the V1 schema only, as milestone 1 shipped it.
        do {
            let v1Schema = Schema(versionedSchema: SchemaV1.self)
            let v1 = try ModelContainer(
                for: v1Schema,
                configurations: [ModelConfiguration(schema: v1Schema, url: url, cloudKitDatabase: .none)]
            )
            let context = ModelContext(v1)
            let meal = try MealWriter.save(
                ValidatedMeal(
                    mealType: .breakfast,
                    eatenAt: date(2026, 12, 6, 8),
                    notes: "before migration",
                    items: [
                        .init(id: itemIDs[0], name: "Idli", quantity: 3, unit: .piece, source: .manual, referenceFoodID: nil),
                        .init(id: itemIDs[1], name: "Sambar", quantity: 1, unit: .bowl, source: .manual, referenceFoodID: nil),
                    ]
                ),
                in: context
            )
            meal.id = mealID
            try context.save()
        }

        // Reopen with the current schema and migration plan.
        let current = try PersistenceController.makeContainer(storeURL: url)
        let context = ModelContext(current)

        let meals = try context.fetch(FetchDescriptor<Meal>())
        #expect(meals.count == 1)
        let meal = try #require(meals.first)
        #expect(meal.id == mealID)
        #expect(meal.mealType == .breakfast)
        #expect(meal.notes == "before migration")
        #expect(meal.sortedItems.map(\.id) == itemIDs)
        #expect(meal.sortedItems.map(\.name) == ["Idli", "Sambar"])

        // The new entity is usable in the migrated store.
        try GlucoseWriter.save(
            ValidatedGlucoseReading(value: 110, unit: .mgPerDL, category: .fasting, measuredAt: date(2026, 12, 6, 7), notes: ""),
            in: context
        )
        #expect(try context.fetchCount(FetchDescriptor<GlucoseReading>()) == 1)
        #expect(try context.fetchCount(FetchDescriptor<Meal>()) == 1)
    }

    @Test func currentSchemaIsTheLastInTheMigrationPlan() {
        let last = AmudhamMigrationPlan.schemas.last
        #expect(last.map { ObjectIdentifier($0) } == ObjectIdentifier(PersistenceController.currentSchema))
    }
}
