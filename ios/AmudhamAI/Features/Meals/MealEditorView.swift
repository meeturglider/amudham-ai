import SwiftData
import SwiftUI

struct MealEditorView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var model: MealEditorModel
    @State private var showingDeleteConfirmation = false
    @State private var errorMessage: String?

    init(request: MealEditorRequest) {
        _model = State(initialValue: MealEditorModel(meal: request.meal, defaultDate: request.defaultDate))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Meal") {
                    Picker("Meal type", selection: $model.draft.mealType) {
                        ForEach(MealType.allCases) { type in
                            Text(type.displayName).tag(type)
                        }
                    }
                    // Intake is recorded after eating, so future times are not offered.
                    DatePicker("Date and time", selection: $model.draft.eatenAt, in: ...Date.now)
                }

                Section {
                    ForEach($model.draft.items) { $item in
                        MealItemEditorRow(item: $item, message: model.message(for: item))
                    }
                    .onDelete { model.removeItems(at: $0) }

                    Button("Add another item", systemImage: "plus.circle") {
                        model.addItem()
                    }
                } header: {
                    Text("Food items")
                } footer: {
                    if let message = model.formMessage {
                        Text(message)
                    } else {
                        Text("Enter each food and how much you had. Swipe left on an item to remove it.")
                    }
                }

                Section("Notes") {
                    TextField("Notes", text: $model.draft.notes, prompt: Text("Optional"), axis: .vertical)
                        .lineLimit(1...4)
                }

                if model.isEditing {
                    Section {
                        Button("Delete meal", role: .destructive) {
                            showingDeleteConfirmation = true
                        }
                    }
                }
            }
            .navigationTitle(model.isEditing ? Text("Edit meal") : Text("Add meal"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(!model.canSave)
                }
            }
            .interactiveDismissDisabled(model.hasChanges)
            .confirmationDialog(
                "Delete this meal?",
                isPresented: $showingDeleteConfirmation,
                titleVisibility: .visible
            ) {
                Button("Delete meal", role: .destructive) { delete() }
            } message: {
                Text("This meal and its food items will be permanently deleted.")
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

    private func save() {
        do {
            try model.save(in: modelContext)
            dismiss()
        } catch {
            errorMessage = String(localized: "The meal couldn't be saved. Please try again.")
        }
    }

    private func delete() {
        do {
            try model.delete(in: modelContext)
            dismiss()
        } catch {
            errorMessage = String(localized: "The meal couldn't be deleted. Please try again.")
        }
    }
}

private struct MealItemEditorRow: View {
    @Binding var item: MealItemDraft
    let message: String?

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            TextField("Food name", text: $item.name, prompt: Text("Food, e.g. Idli"))
                .textInputAutocapitalization(.sentences)

            // At accessibility text sizes, put amount and unit on separate lines.
            let layout = dynamicTypeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
                : AnyLayout(HStackLayout(spacing: 12))
            layout {
                TextField("Amount", text: $item.quantityText, prompt: Text("Amount"))
                    .keyboardType(.decimalPad)
                Picker("Unit", selection: $item.unit) {
                    ForEach(PortionUnit.allCases) { unit in
                        Text(unit.displayName).tag(unit)
                    }
                }
                .fixedSize()
            }

            if let message {
                Label(message, systemImage: "exclamationmark.circle")
                    .font(.footnote)
                    .foregroundStyle(.red)
            }
        }
        .padding(.vertical, 4)
    }
}

#if DEBUG
#Preview("New meal") {
    MealEditorView(request: .newMeal(on: .now))
        .modelContainer(SampleData.previewContainer())
}
#endif
