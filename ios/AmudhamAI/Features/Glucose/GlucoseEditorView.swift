import SwiftData
import SwiftUI

struct GlucoseEditorView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    @State private var model: GlucoseEditorModel
    @State private var showingRangeConfirmation = false
    @State private var showingDeleteConfirmation = false
    @State private var errorMessage: String?

    init(request: GlucoseEditorRequest, defaultUnit: GlucoseUnit) {
        _model = State(initialValue: GlucoseEditorModel(
            reading: request.reading,
            defaultDate: request.defaultDate,
            defaultUnit: defaultUnit
        ))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    let layout = dynamicTypeSize.isAccessibilitySize
                        ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
                        : AnyLayout(HStackLayout(spacing: 12))
                    layout {
                        TextField("Reading", text: $model.draft.valueText, prompt: Text("e.g. 110"))
                            .keyboardType(.decimalPad)
                            .font(.title2.monospacedDigit())
                        Picker("Unit", selection: $model.draft.unit) {
                            ForEach(GlucoseUnit.allCases) { unit in
                                Text(unit.symbol).tag(unit)
                            }
                        }
                        .pickerStyle(.segmented)
                        .fixedSize()
                    }
                    if let message = model.valueMessage {
                        Label(message, systemImage: "exclamationmark.circle")
                            .font(.footnote)
                            .foregroundStyle(.red)
                    }
                } header: {
                    Text("Reading")
                } footer: {
                    Text("Enter the number shown on your glucose meter.")
                }

                Section("When was it taken?") {
                    Picker("Type", selection: $model.draft.category) {
                        Text("Choose").tag(GlucoseCategory?.none)
                        ForEach(GlucoseCategory.allCases) { category in
                            Text(category.displayName).tag(Optional(category))
                        }
                    }
                    DatePicker("Date and time", selection: $model.draft.measuredAt, in: ...Date.now)
                }

                Section("Notes") {
                    TextField("Notes", text: $model.draft.notes, prompt: Text("Optional"), axis: .vertical)
                        .lineLimit(1...4)
                }

                if model.isEditing {
                    Section {
                        Button("Delete reading", role: .destructive) {
                            showingDeleteConfirmation = true
                        }
                    }
                }
            }
            .navigationTitle(model.isEditing ? Text("Edit reading") : Text("Add reading"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if model.rangeConfirmationMessage != nil {
                            showingRangeConfirmation = true
                        } else {
                            save()
                        }
                    }
                    .disabled(!model.canSave)
                }
            }
            .interactiveDismissDisabled(model.hasChanges)
            .alert("Check this reading", isPresented: $showingRangeConfirmation) {
                Button("Save anyway") { save() }
                Button("Edit", role: .cancel) {}
            } message: {
                Text(model.rangeConfirmationMessage ?? "")
            }
            .confirmationDialog(
                "Delete this reading?",
                isPresented: $showingDeleteConfirmation,
                titleVisibility: .visible
            ) {
                Button("Delete reading", role: .destructive) { delete() }
            } message: {
                Text("This glucose reading will be permanently deleted.")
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
            errorMessage = String(localized: "The reading couldn't be saved. Please try again.")
        }
    }

    private func delete() {
        do {
            try model.delete(in: modelContext)
            dismiss()
        } catch {
            errorMessage = String(localized: "The reading couldn't be deleted. Please try again.")
        }
    }
}

#if DEBUG
#Preview("New reading") {
    GlucoseEditorView(request: .newReading(on: .now), defaultUnit: .mgPerDL)
        .modelContainer(SampleData.previewContainer())
}
#endif
