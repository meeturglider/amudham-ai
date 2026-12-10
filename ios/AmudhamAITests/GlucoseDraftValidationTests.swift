import Foundation
import Testing
@testable import AmudhamAI

struct GlucoseDraftValidationTests {
    private func draft(_ value: String, unit: GlucoseUnit = .mgPerDL, category: GlucoseCategory? = .fasting) -> GlucoseReadingDraft {
        GlucoseReadingDraft(valueText: value, unit: unit, category: category, measuredAt: date(2026, 12, 6, 7))
    }

    @Test func newDraftHasNoCategoryAndUsesTheGivenUnit() {
        let new = GlucoseReadingDraft.new(at: date(2026, 12, 6, 7), unit: .mmolPerL)
        #expect(new.category == nil)
        #expect(new.unit == .mmolPerL)
        #expect(new.validationIssues(locale: usLocale) == [.missingValue, .missingCategory])
        #expect(new.validated(locale: usLocale) == nil)
    }

    @Test(arguments: ["abc", "0", "-5", "1.2.3", "nan"])
    func invalidValuesAreRejected(text: String) {
        #expect(draft(text).validationIssues(locale: usLocale) == [.invalidValue])
    }

    @Test func categoryMustBeChosen() {
        #expect(draft("110", category: nil).validationIssues(locale: usLocale) == [.missingCategory])
    }

    @Test func validDraftIsTrimmedAndKeepsEnteredUnit() throws {
        var reading = draft(" 6,2 ", unit: .mmolPerL, category: .postMeal)
        reading.notes = "  after lunch \n"
        let validated = try #require(reading.validated(locale: germanLocale))
        #expect(validated.value == 6.2)
        #expect(validated.unit == .mmolPerL)
        #expect(validated.category == .postMeal)
        #expect(validated.notes == "after lunch")
        #expect(validated.needsConfirmation == false)
    }

    @Test func outOfRangeValuesAreValidButNeedConfirmation() throws {
        let high = try #require(draft("650").validated(locale: usLocale))
        #expect(high.needsConfirmation)
        let low = try #require(draft("15").validated(locale: usLocale))
        #expect(low.needsConfirmation)
        let normal = try #require(draft("110").validated(locale: usLocale))
        #expect(normal.needsConfirmation == false)
    }
}
