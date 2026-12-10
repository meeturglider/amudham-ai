import Foundation
import SwiftData
import Testing
@testable import AmudhamAI

@MainActor
struct GlucosePersistenceTests {
    private let container: ModelContainer
    private var context: ModelContext { container.mainContext }

    init() throws {
        container = try PersistenceController.makeContainer(inMemory: true)
    }

    private func reading(_ value: Double, _ unit: GlucoseUnit = .mgPerDL, at measuredAt: Date = date(2026, 12, 6, 7)) -> ValidatedGlucoseReading {
        ValidatedGlucoseReading(value: value, unit: unit, category: .fasting, measuredAt: measuredAt, notes: "")
    }

    @Test func savedReadingRoundTrips() throws {
        try GlucoseWriter.save(reading(6.4, .mmolPerL), in: context, now: date(2026, 12, 6, 7, 5))

        let stored = try #require(try context.fetch(FetchDescriptor<GlucoseReading>()).first)
        #expect(stored.value == 6.4)
        #expect(stored.unit == .mmolPerL)
        #expect(stored.category == .fasting)
        #expect(stored.measuredAt == date(2026, 12, 6, 7))
        #expect(stored.createdAt == date(2026, 12, 6, 7, 5))
        #expect(stored.formattedValue(in: .mgPerDL) == GlucoseUnit.mmolPerL.formatted(6.4, in: .mgPerDL))
    }

    @Test func updatingKeepsCreationTime() throws {
        let stored = try GlucoseWriter.save(reading(110), in: context, now: date(2026, 12, 6, 7, 5))
        var edited = reading(115)
        edited.category = .preMeal
        edited.notes = "rechecked"
        try GlucoseWriter.save(edited, to: stored, in: context, now: date(2026, 12, 6, 9))

        #expect(try context.fetchCount(FetchDescriptor<GlucoseReading>()) == 1)
        #expect(stored.value == 115)
        #expect(stored.category == .preMeal)
        #expect(stored.notes == "rechecked")
        #expect(stored.createdAt == date(2026, 12, 6, 7, 5))
        #expect(stored.updatedAt == date(2026, 12, 6, 9))
    }

    @Test func deletingRemovesOnlyThatReading() throws {
        let first = try GlucoseWriter.save(reading(110), in: context)
        try GlucoseWriter.save(reading(150, at: date(2026, 12, 6, 14)), in: context)

        try GlucoseWriter.delete(first, in: context)

        let remaining = try context.fetch(FetchDescriptor<GlucoseReading>())
        #expect(remaining.map(\.value) == [150])
    }

    @Test func editorModelRequiresValueAndCategory() throws {
        let model = GlucoseEditorModel(reading: nil, defaultDate: date(2026, 12, 6, 7), defaultUnit: .mmolPerL, locale: usLocale)
        #expect(model.draft.unit == .mmolPerL)
        #expect(model.canSave == false)
        #expect(model.valueMessage == nil) // Nothing typed yet.

        model.draft.valueText = "abc"
        #expect(model.valueMessage == GlucoseValidationIssue.invalidValue.message)

        model.draft.valueText = "6.1"
        #expect(model.canSave == false) // Category not chosen.
        model.draft.category = .fasting
        #expect(model.canSave)
        #expect(model.rangeConfirmationMessage == nil)
        #expect(try context.fetchCount(FetchDescriptor<GlucoseReading>()) == 0)

        try model.save(in: context)
        #expect(try context.fetchCount(FetchDescriptor<GlucoseReading>()) == 1)
    }

    @Test func editorModelAsksForConfirmationOutsideTypicalRange() {
        let model = GlucoseEditorModel(reading: nil, defaultDate: .now, defaultUnit: .mgPerDL, locale: usLocale)
        model.draft.valueText = "700"
        model.draft.category = .other
        #expect(model.canSave)
        let message = model.rangeConfirmationMessage ?? ""
        #expect(message.contains("700 mg/dL"))
        #expect(message.contains("20–600 mg/dL"))
    }

    @Test func editingKeepsTheEnteredUnit() throws {
        let stored = try GlucoseWriter.save(reading(6.4, .mmolPerL), in: context)
        let model = GlucoseEditorModel(reading: stored, defaultDate: .now, defaultUnit: .mgPerDL, locale: usLocale)
        #expect(model.isEditing)
        #expect(model.draft.unit == .mmolPerL)
        #expect(model.draft.valueText == "6.4")
        #expect(model.hasChanges == false)
    }
}
