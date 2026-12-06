import Foundation
import Testing
@testable import AmudhamAI

struct QuantityParserTests {
    @Test(arguments: [
        ("2", 2.0),
        ("1.5", 1.5),
        (" 150 ", 150.0),
        (".5", 0.5),
        ("0.25", 0.25),
    ])
    func parsesPlainDecimals(text: String, expected: Double) {
        #expect(QuantityParser.parse(text, locale: usLocale) == expected)
    }

    @Test func commaIsDecimalSeparatorOnlyWhereTheLocaleUsesIt() {
        #expect(QuantityParser.parse("1,5", locale: germanLocale) == 1.5)
        // In en_US "," is a grouping separator; never read "1,5" as 15.
        #expect(QuantityParser.parse("1,5", locale: usLocale) == nil)
        // A dot is always accepted.
        #expect(QuantityParser.parse("1.5", locale: germanLocale) == 1.5)
    }

    @Test(arguments: ["", "   ", "abc", "1.2.3", "1,000.5", "-1", "+2", "nan", "inf", "1e3", "0x10", "½"])
    func rejectsNonPlainNumbers(text: String) {
        #expect(QuantityParser.parse(text, locale: usLocale) == nil)
    }

    @Test func validQuantityMustBeGreaterThanZero() {
        #expect(QuantityParser.isValidQuantity("0", locale: usLocale) == false)
        #expect(QuantityParser.isValidQuantity("0.0", locale: usLocale) == false)
        #expect(QuantityParser.isValidQuantity("0.01", locale: usLocale))
    }

    @Test(arguments: [1.0, 1.5, 0.25, 150.0, 2.75])
    func formattedTextParsesBack(value: Double) {
        for locale in [usLocale, germanLocale] {
            let text = QuantityParser.string(from: value, locale: locale)
            #expect(QuantityParser.parse(text, locale: locale) == value)
        }
    }

    @Test func formattingDropsTrailingZerosAndGrouping() {
        #expect(QuantityParser.string(from: 2, locale: usLocale) == "2")
        #expect(QuantityParser.string(from: 1500, locale: usLocale) == "1500")
        #expect(QuantityParser.string(from: 1.5, locale: germanLocale) == "1,5")
    }
}
