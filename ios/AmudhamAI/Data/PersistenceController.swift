import Foundation
import SwiftData

/// Creates the app's on-device SwiftData store.
///
/// Privacy decisions (see docs/decisions/0001-local-first-ios-foundation.md):
/// - The store is local only, with CloudKit explicitly disabled.
/// - The store directory uses `completeUnlessOpen` data protection: files are
///   encrypted while the device is locked, but a database that is already open
///   can finish writing.
enum PersistenceController {
    static let storeFileName = "AmudhamAI.store"

    /// The newest schema version. Keep in step with `AmudhamMigrationPlan.schemas`.
    static var currentSchema: any VersionedSchema.Type { SchemaV2.self }

    /// - Parameters:
    ///   - inMemory: use a temporary in-memory store (tests and previews).
    ///   - storeURL: an on-disk location other than the default (tests only).
    static func makeContainer(inMemory: Bool = false, storeURL customURL: URL? = nil) throws -> ModelContainer {
        let schema = Schema(versionedSchema: currentSchema)
        let configuration: ModelConfiguration
        if inMemory {
            configuration = ModelConfiguration(
                schema: schema,
                isStoredInMemoryOnly: true,
                cloudKitDatabase: .none
            )
        } else {
            configuration = ModelConfiguration(
                schema: schema,
                url: try customURL ?? storeURL(),
                cloudKitDatabase: .none
            )
        }
        return try ModelContainer(
            for: schema,
            migrationPlan: AmudhamMigrationPlan.self,
            configurations: [configuration]
        )
    }

    /// The store's location: `Application Support/Store/AmudhamAI.store`.
    /// Creates the directory with data protection if it does not exist.
    static func storeURL() throws -> URL {
        let fileManager = FileManager.default
        let support = try fileManager.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        let directory = support.appendingPathComponent("Store", isDirectory: true)
        try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        #if os(iOS)
        // New files (including SQLite's -wal and -shm files) take on the directory's protection class.
        try fileManager.setAttributes(
            [.protectionKey: FileProtectionType.completeUnlessOpen],
            ofItemAtPath: directory.path
        )
        #endif
        return directory.appendingPathComponent(storeFileName)
    }
}
