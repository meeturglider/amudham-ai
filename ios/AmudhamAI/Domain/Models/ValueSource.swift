import Foundation

/// Where a recorded value came from.
///
/// This keeps values the user entered separate from AI estimates, so an
/// unreviewed estimate is never treated as confirmed data.
///
/// Raw values are persisted. Do not rename existing cases.
enum ValueSource: String, CaseIterable, Codable, Sendable {
    /// Entered by the user.
    case manual
    /// Suggested by AI and not yet reviewed by the user.
    /// Must never be counted as confirmed intake.
    case aiEstimated
    /// Suggested by AI, then reviewed (and possibly corrected) and confirmed by the user.
    case aiConfirmed

    var isConfirmed: Bool { self != .aiEstimated }

    /// The source a value has once the user has reviewed it and saved it.
    var afterUserReview: ValueSource {
        self == .aiEstimated ? .aiConfirmed : self
    }
}
