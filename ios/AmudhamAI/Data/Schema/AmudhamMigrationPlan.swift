import SwiftData

/// The ordered list of store schema versions and how to migrate between them.
///
/// To change a model:
/// 1. Copy the latest schema to a new `SchemaVn` and make the change there.
/// 2. Append it to `schemas`.
/// 3. Add a lightweight or custom `MigrationStage` to `stages`.
/// 4. Point the `Meal` and `MealItem` typealiases at the new version.
enum AmudhamMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] {
        [SchemaV1.self]
    }

    static var stages: [MigrationStage] {
        []
    }
}
