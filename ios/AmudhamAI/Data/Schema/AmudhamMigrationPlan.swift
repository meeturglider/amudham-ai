import SwiftData

/// The ordered list of store schema versions and how to migrate between them.
///
/// To change a model:
/// 1. Add a new `SchemaVn`. Define new or changed models there and reuse unchanged
///    model classes from earlier versions.
/// 2. Append it to `schemas` and update `PersistenceController.currentSchema`.
/// 3. Add a lightweight or custom `MigrationStage` to `stages`.
/// 4. Point the model typealiases at the newest definitions.
/// 5. Extend `MigrationTests` to open a store from the previous version.
enum AmudhamMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] {
        [SchemaV1.self, SchemaV2.self]
    }

    static var stages: [MigrationStage] {
        [migrateV1toV2]
    }

    /// Adds the `GlucoseReading` entity. Existing meals are unchanged.
    static var migrateV1toV2: MigrationStage {
        .lightweight(fromVersion: SchemaV1.self, toVersion: SchemaV2.self)
    }
}
