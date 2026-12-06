import SwiftData
import SwiftUI

@main
struct AmudhamAIApp: App {
    private let container: Result<ModelContainer, Error>

    init() {
        do {
            container = .success(try PersistenceController.makeContainer())
        } catch {
            AppLog.persistence.fault("Opening the store failed: \(error.localizedDescription, privacy: .private)")
            container = .failure(error)
        }
    }

    var body: some Scene {
        WindowGroup {
            switch container {
            case .success(let container):
                RootTabView()
                    .modelContainer(container)
            case .failure:
                // Never delete or recreate the store automatically: it holds the user's health records.
                StoreUnavailableView()
            }
        }
    }
}
