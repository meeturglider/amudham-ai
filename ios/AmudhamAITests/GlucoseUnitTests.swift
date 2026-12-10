import Foundation
import Testing
@testable import AmudhamAI

struct GlucoseUnitTests {
    @Test func conversionBetweenUnits() {
        #expect(abs(GlucoseUnit.mmolPerL.convert(5.5, to: .mgPerDL) - 99.1001) < 0.0001)
        #expect(abs(GlucoseUnit.mgPerDL.convert(180.182, to: .mmolPerL) - 10) < 0.0001)
        #expect(GlucoseUnit.mgPerDL.convert(110, to: .mgPerDL) == 110)
        #expect(GlucoseUnit.mmolPerL.convert(6.2, to: .mmolPerL) == 6.2)
    }

    @Test(arguments: [42.0, 110.0, 6.2, 33.3, 250.5])
    func conversionRoundTrips(value: Double) {
        let there = GlucoseUnit.mmolPerL.convert(value, to: .mgPerDL)
        let back = GlucoseUnit.mgPerDL.convert(there, to: .mmolPerL)
        #expect(abs(back - value) < 1e-9)
    }

    @Test func displayRoundsToUnitPrecision() {
        #expect(GlucoseUnit.mgPerDL.formatted(112.4, in: .mgPerDL, locale: usLocale) == "112 mg/dL")
        #expect(GlucoseUnit.mmolPerL.formatted(6.2, in: .mgPerDL, locale: usLocale) == "112 mg/dL")
        #expect(GlucoseUnit.mgPerDL.formatted(100, in: .mmolPerL, locale: usLocale) == "5.5 mmol/L")
        #expect(GlucoseUnit.mmolPerL.formatted(6, in: .mmolPerL, locale: usLocale) == "6.0 mmol/L")
        #expect(GlucoseUnit.mgPerDL.formatted(100, in: .mmolPerL, locale: germanLocale) == "5,5 mmol/L")
        #expect(GlucoseUnit.mgPerDL.formatted(1200, in: .mgPerDL, locale: usLocale) == "1200 mg/dL")
    }

    @Test(arguments: [
        (GlucoseUnit.mgPerDL, 20.0, true),
        (.mgPerDL, 19.9, false),
        (.mgPerDL, 600.0, true),
        (.mgPerDL, 600.1, false),
        (.mmolPerL, 1.0, false),
        (.mmolPerL, 1.1, true),
        (.mmolPerL, 33.3, true),
        (.mmolPerL, 33.4, false),
    ])
    func typicalRangeBoundaries(unit: GlucoseUnit, value: Double, expected: Bool) {
        #expect(unit.isWithinTypicalRange(value) == expected)
    }

    @Test func typicalRangeDescriptionInEachUnit() {
        #expect(GlucoseUnit.mgPerDL.typicalRangeDescription(locale: usLocale) == "20–600 mg/dL")
        #expect(GlucoseUnit.mmolPerL.typicalRangeDescription(locale: usLocale) == "1.1–33.3 mmol/L")
    }

    @Test func persistedRawValuesAreStable() {
        #expect(GlucoseUnit.allCases.map(\.rawValue) == ["mgPerDL", "mmolPerL"])
        #expect(GlucoseCategory.allCases.map(\.rawValue) == ["fasting", "preMeal", "postMeal", "bedtime", "other"])
    }
}
