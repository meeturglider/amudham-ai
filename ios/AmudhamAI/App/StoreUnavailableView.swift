import SwiftUI

/// Shown if the on-device store cannot be opened.
struct StoreUnavailableView: View {
    var body: some View {
        ContentUnavailableView {
            Label("Can't open your records", systemImage: "exclamationmark.triangle")
        } description: {
            Text("AmudhamAI couldn't open its storage on this iPhone. Your saved records have not been deleted. Close the app fully and open it again. If this keeps happening, check for an app update.")
        }
    }
}

#if DEBUG
#Preview {
    StoreUnavailableView()
}
#endif
