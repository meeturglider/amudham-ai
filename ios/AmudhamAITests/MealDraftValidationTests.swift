import Foundation
import Testing
@testable import AmudhamAI

struct MealDraftValidationTests {
    private func draft(_ items: [MealItemDraft]) -> MealDraft {
        MealDraft(mealType: .lunch, eatenAt: date(2026, 12, 6, 13), items: items)
    }

    @Test func newDraftSuggestsMealTypeAndHasOneEmptyRow() {
        let calendar = indiaCalendar()
        let new = MealDraft.new(at: date(2026, 12, 6, 8), calendar: calendar)
        #expect(new.mealType == .breakfast)
        #expect(new.items.count == 1)
        #expect(new.items[0].isBlank)
        #expect(new.items[0].source == .manual)
    }

    @Test func draftWithOnlyBlankRowsCannotBeSaved() {
        let blank = draft([MealItemDraft(), MealItemDraft(name: "  ", quantityText: " ")])
        #expect(blank.validationIssues(locale: usLocale) == [.noItems])
        #expect(blank.validated(locale: usLocale) == nil)
    }

    @Test func missingNameAndInvalidQuantityAreReportedPerItem() {
        let noName = MealItemDraft(name: "", quantityText: "2")
        let badQuantity = MealItemDraft(name: "Idli", quantityText: "0")
        let issues = draft([noName, badQuantity]).validationIssues(locale: usLocale)
        #expect(issues == [.missingName(itemID: noName.id), .invalidQuantity(itemID: badQuantity.id)])
    }

    @Test func validDraftIsTrimmedAndBlankRowsAreDropped() throws {
        let idli = MealItemDraft(name: "  Idli ", quantityText: "3", unit: .piece)
        let sambar = MealItemDraft(name: "Sambar", quantityText: "1.5", unit: .bowl)
        var meal = draft([idli, MealItemDraft(), sambar])
        meal.notes = "  after walk \n"

        let validated = try #require(meal.validated(locale: usLocale))

        #expect(validated.notes == "after walk")
        #expect(validated.items.map(\.name) == ["Idli", "Sambar"])
        #expect(validated.items.map(\.quantity) == [3, 1.5])
        #expect(validated.items.map(\.unit) == [.piece, .bowl])
        #expect(validated.items.map(\.id) == [idli.id, sambar.id])
    }

    @Test func savingFromReviewConfirmsAIEstimates() throws {
        let estimated = MealItemDraft(name: "Rice", quantityText: "1", unit: .cup, source: .aiEstimated)
        let manual = MealItemDraft(name: "Curd", quantityText: "100", unit: .gram, source: .manual)
        let validated = try #require(draft([estimated, manual]).validated(locale: usLocale))
        #expect(validated.items.map(\.source) == [.aiConfirmed, .manual])
        #expect(validated.items.allSatisfy { $0.source.isConfirmed })
    }

    @Test func aiEstimatedIsNeverConfirmed() {
        #expect(ValueSource.aiEstimated.isConfirmed == false)
        #expect(ValueSource.manual.isConfirmed)
        #expect(ValueSource.aiConfirmed.isConfirmed)
    }
}
