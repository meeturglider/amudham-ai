import Foundation

/// A fixed calendar (India Standard Time) so tests do not depend on the machine's time zone.
func indiaCalendar() -> Calendar {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "Asia/Kolkata")!
    return calendar
}

func date(
    _ year: Int, _ month: Int, _ day: Int,
    _ hour: Int = 12, _ minute: Int = 0,
    calendar: Calendar = indiaCalendar()
) -> Date {
    calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute))!
}

let usLocale = Locale(identifier: "en_US")
let germanLocale = Locale(identifier: "de_DE")
