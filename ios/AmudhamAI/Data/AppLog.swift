import OSLog

/// App loggers.
///
/// Never log health data (food names, quantities, notes, readings). Mark
/// any value that could contain it as `privacy: .private`.
enum AppLog {
    private static let subsystem = Bundle.main.bundleIdentifier ?? "AmudhamAI"

    static let persistence = Logger(subsystem: subsystem, category: "persistence")
}
