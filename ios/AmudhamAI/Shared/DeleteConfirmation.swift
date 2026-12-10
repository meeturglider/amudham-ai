import SwiftUI

extension View {
    /// Asks the user to confirm before deleting `item`, then runs `delete`.
    /// If deletion fails, shows `failureMessage` in an alert.
    func deleteConfirmation<Item>(
        _ title: LocalizedStringKey,
        item: Binding<Item?>,
        message: LocalizedStringKey,
        actionTitle: LocalizedStringKey,
        failureMessage: String,
        perform delete: @escaping (Item) throws -> Void
    ) -> some View {
        modifier(DeleteConfirmationModifier(
            title: title,
            item: item,
            message: message,
            actionTitle: actionTitle,
            failureMessage: failureMessage,
            delete: delete
        ))
    }
}

private struct DeleteConfirmationModifier<Item>: ViewModifier {
    let title: LocalizedStringKey
    @Binding var item: Item?
    let message: LocalizedStringKey
    let actionTitle: LocalizedStringKey
    let failureMessage: String
    let delete: (Item) throws -> Void

    @State private var errorMessage: String?

    func body(content: Content) -> some View {
        content
            .confirmationDialog(
                title,
                isPresented: Binding(
                    get: { item != nil },
                    set: { if !$0 { item = nil } }
                ),
                titleVisibility: .visible,
                presenting: item
            ) { value in
                Button(actionTitle, role: .destructive) {
                    do {
                        try delete(value)
                    } catch {
                        errorMessage = failureMessage
                    }
                }
            } message: { _ in
                Text(message)
            }
            .alert(
                "Something went wrong",
                isPresented: Binding(
                    get: { errorMessage != nil },
                    set: { if !$0 { errorMessage = nil } }
                )
            ) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorMessage ?? "")
            }
    }
}
