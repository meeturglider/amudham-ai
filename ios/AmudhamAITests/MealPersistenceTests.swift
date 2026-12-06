import Foundation
import SwiftData
import Testing
@testable import AmudhamAI

@MainActor
struct MealPersistenceTests {
    private let container: ModelContainer
    private var context: ModelContext { container.mainContext }

    init() throws {
        container = try PersistenceController.makeContainer(inMemory: true)
    }

    private func validatedMeal(_ items: [(UUID, String, Double, PortionUnit)], type: MealType = .lunch) -> ValidatedMeal {
        ValidatedMeal(
            mealType: type,
            eatenAt: date(2026, 12, 6, 13),
            notes: "note",
            items: items.map {
                ValidatedMeal.Item(id: $0.0, name: $0.1, quantity: $0.2, unit: $0.3, source: .manual, referenceFoodID: nil)
            }
        )
    }

    @Test func savedMealRoundTripsWithItemsInOrder() throws {
        let ids = [UUID(), UUID(), UUID()]
        try MealWriter.save(validatedMeal([
            (ids[0], "Rice", 1, .cup),
            (ids[1], "Rasam", 1, .bowl),
            (ids[2], "Curd", 100, .gram),
        ]), in: context)

        let meals = try context.fetch(FetchDescriptor<Meal>())
        #expect(meals.count == 1)
        let meal = try #require(meals.first)
        #expect(meal.mealType == .lunch)
        #expect(meal.notes == "note")
        #expect(meal.sortedItems.map(\.name) == ["Rice", "Rasam", "Curd"])
        #expect(meal.sortedItems.map(\.id) == ids)
        #expect(meal.sortedItems.map(\.unit) == [.cup, .bowl, .gram])
        #expect(meal.sortedItems.allSatisfy { $0.source == .manual })
    }

    @Test func updatingKeepsItemIDsAndRemovesDroppedItems() throws {
        let rice = UUID(), rasam = UUID(), curd = UUID()
        let meal = try MealWriter.save(validatedMeal([
            (rice, "Rice", 1, .cup),
            (rasam, "Rasam", 1, .bowl),
        ]), in: context, now: date(2026, 12, 6, 13))

        var edited = validatedMeal([(rasam, "Rasam", 2, .bowl), (curd, "Curd", 50, .gram)], type: .dinner)
        edited.notes = ""
        try MealWriter.save(edited, to: meal, in: context, now: date(2026, 12, 6, 14))

        #expect(meal.mealType == .dinner)
        #expect(meal.notes == "")
        #expect(meal.updatedAt == date(2026, 12, 6, 14))
        #expect(meal.createdAt == date(2026, 12, 6, 13))
        #expect(meal.sortedItems.map(\.id) == [rasam, curd])
        #expect(meal.sortedItems.map(\.quantity) == [2, 50])
        #expect(try context.fetchCount(FetchDescriptor<MealItem>()) == 2)
        #expect(try context.fetchCount(FetchDescriptor<Meal>()) == 1)
    }

    @Test func deletingAMealDeletesItsItems() throws {
        let meal = try MealWriter.save(validatedMeal([(UUID(), "Idli", 3, .piece), (UUID(), "Sambar", 1, .bowl)]), in: context)
        try MealWriter.save(validatedMeal([(UUID(), "Dosa", 2, .piece)]), in: context)

        try MealWriter.delete(meal, in: context)

        #expect(try context.fetchCount(FetchDescriptor<Meal>()) == 1)
        let remainingItems = try context.fetch(FetchDescriptor<MealItem>())
        #expect(remainingItems.map(\.name) == ["Dosa"])
    }

    @Test func dayQueryIncludesOnlyThatDay() throws {
        let calendar = indiaCalendar()
        for (day, hour, minute) in [(5, 23, 59), (6, 0, 0), (6, 23, 59), (7, 0, 0)] {
            var meal = validatedMeal([(UUID(), "Item", 1, .serving)])
            meal.eatenAt = date(2026, 12, day, hour, minute, calendar: calendar)
            try MealWriter.save(meal, in: context)
        }

        let interval = DayCalendar.dayInterval(containing: date(2026, 12, 6, calendar: calendar), calendar: calendar)
        let start = interval.start, end = interval.end
        let descriptor = FetchDescriptor<Meal>(
            predicate: #Predicate { $0.eatenAt >= start && $0.eatenAt < end },
            sortBy: [SortDescriptor(\.eatenAt)]
        )
        let meals = try context.fetch(descriptor)
        #expect(meals.map(\.eatenAt) == [
            date(2026, 12, 6, 0, 0, calendar: calendar),
            date(2026, 12, 6, 23, 59, calendar: calendar),
        ])
    }

    @Test func editorModelSavesNewMealAndLeavesStoreUntouchedUntilSave() throws {
        let model = MealEditorModel(meal: nil, defaultDate: date(2026, 12, 6, 8), locale: usLocale)
        #expect(model.canSave == false)

        model.draft.items[0].name = "Pongal"
        model.draft.items[0].quantityText = "1"
        model.draft.items[0].unit = .bowl
        #expect(try context.fetchCount(FetchDescriptor<Meal>()) == 0)
        #expect(model.canSave)
        #expect(model.hasChanges)

        try model.save(in: context)

        let meal = try #require(try context.fetch(FetchDescriptor<Meal>()).first)
        #expect(meal.mealType == .breakfast)
        #expect(meal.sortedItems.map(\.name) == ["Pongal"])
    }

    @Test func editorModelLoadsExistingMeal() throws {
        let meal = try MealWriter.save(validatedMeal([(UUID(), "Chapati", 2, .piece)]), in: context)
        let model = MealEditorModel(meal: meal, defaultDate: .now, locale: usLocale)

        #expect(model.isEditing)
        #expect(model.hasChanges == false)
        #expect(model.draft.items.map(\.quantityText) == ["2"])
        #expect(model.message(for: model.draft.items[0]) == nil)
    }

    @Test func editorModelShowsMessagesOnlyForPartlyFilledRows() {
        let model = MealEditorModel(meal: nil, defaultDate: .now, locale: usLocale)
        #expect(model.message(for: model.draft.items[0]) == nil) // Blank row.
        #expect(model.formMessage == MealValidationIssue.noItems.message)

        model.draft.items[0].name = "Vada"
        #expect(model.message(for: model.draft.items[0]) == MealValidationIssue.invalidQuantity(itemID: UUID()).message)
        #expect(model.formMessage == nil)
    }
}
