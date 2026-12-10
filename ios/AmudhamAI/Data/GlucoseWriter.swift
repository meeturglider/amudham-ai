import Foundation
import SwiftData

/// Writes glucose readings to the store. Views edit a `GlucoseReadingDraft`
/// and pass the validated result here.
@MainActor
enum GlucoseWriter {
    /// Creates a new reading, or updates `existing`, then saves.
    @discardableResult
    static func save(
        _ validated: ValidatedGlucoseReading,
        to existing: GlucoseReading? = nil,
        in context: ModelContext,
        now: Date = .now
    ) throws -> GlucoseReading {
        let reading: GlucoseReading
        if let existing {
            reading = existing
            reading.value = validated.value
            reading.unit = validated.unit
            reading.category = validated.category
            reading.measuredAt = validated.measuredAt
            reading.notes = validated.notes
            reading.updatedAt = now
        } else {
            reading = GlucoseReading(
                value: validated.value,
                unit: validated.unit,
                measuredAt: validated.measuredAt,
                category: validated.category,
                notes: validated.notes,
                createdAt: now
            )
            context.insert(reading)
        }

        do {
            try context.save()
        } catch {
            context.rollback()
            AppLog.persistence.error("Saving a glucose reading failed: \(error.localizedDescription, privacy: .private)")
            throw error
        }
        return reading
    }

    static func delete(_ reading: GlucoseReading, in context: ModelContext) throws {
        context.delete(reading)
        do {
            try context.save()
        } catch {
            context.rollback()
            AppLog.persistence.error("Deleting a glucose reading failed: \(error.localizedDescription, privacy: .private)")
            throw error
        }
    }
}
