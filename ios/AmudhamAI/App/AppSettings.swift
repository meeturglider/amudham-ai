/// Keys and defaults for user preferences kept in `UserDefaults`.
/// Only preferences go here. Health records never do.
enum AppSettings {
    static let glucoseDisplayUnitKey = "glucoseDisplayUnit"
    static let defaultGlucoseUnit: GlucoseUnit = .mgPerDL
}
