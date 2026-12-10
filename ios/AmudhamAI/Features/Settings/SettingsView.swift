import SwiftData
import SwiftUI

struct SettingsView: View {
    #if DEBUG
    @Environment(\.modelContext) private var modelContext
    #endif

    @AppStorage(AppSettings.glucoseDisplayUnitKey) private var glucoseUnit: GlucoseUnit = AppSettings.defaultGlucoseUnit

    private var appVersion: String {
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "–"
        let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "–"
        return "\(version) (\(build))"
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Picker("Glucose unit", selection: $glucoseUnit) {
                        ForEach(GlucoseUnit.allCases) { unit in
                            Text(unit.symbol).tag(unit)
                        }
                    }
                } header: {
                    Text("Glucose")
                } footer: {
                    Text("Readings are shown in this unit. Each reading keeps the unit it was entered in.")
                }

                Section("Your data") {
                    Text("Everything you record is stored on this iPhone. AmudhamAI has no account and doesn't send your records to any server.")
                }

                Section("Important") {
                    Text("AmudhamAI helps you keep a personal record. It is not a medical device. It does not diagnose conditions, give medical advice or recommend changes to your medication. Talk to your doctor about your treatment.")
                }

                Section("About") {
                    LabeledContent("Version", value: appVersion)
                }

                #if DEBUG
                Section("Developer (debug builds only)") {
                    Button("Add sample meals") {
                        try? SampleData.insertSampleMeals(into: modelContext)
                    }
                }
                #endif
            }
            .navigationTitle("Settings")
        }
    }
}

#if DEBUG
#Preview {
    SettingsView()
        .modelContainer(SampleData.previewContainer())
}
#endif
