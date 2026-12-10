import SwiftData
import SwiftUI

/// Today's glucose readings and meals.
struct TodayView: View {
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.modelContext) private var modelContext
    @AppStorage(AppSettings.glucoseDisplayUnitKey) private var displayUnit: GlucoseUnit = AppSettings.defaultGlucoseUnit

    @State private var today = Date.now
    @State private var mealEditor: MealEditorRequest?
    @State private var glucoseEditor: GlucoseEditorRequest?
    @State private var mealPendingDeletion: Meal?
    @State private var readingPendingDeletion: GlucoseReading?

    var body: some View {
        NavigationStack {
            List {
                GlucoseDaySection(
                    day: today,
                    displayUnit: displayUnit,
                    onAdd: { glucoseEditor = .newReading(on: today) },
                    onSelect: { glucoseEditor = .edit($0) },
                    onRequestDelete: { readingPendingDeletion = $0 }
                )
                DayMealSections(
                    day: today,
                    onAdd: { mealEditor = .newMeal(on: today) },
                    onSelect: { mealEditor = .edit($0) },
                    onRequestDelete: { mealPendingDeletion = $0 }
                )
            }
            .navigationTitle("Today")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Menu {
                        Button("Add meal", systemImage: "fork.knife") {
                            mealEditor = .newMeal(on: today)
                        }
                        Button("Add glucose reading", systemImage: "drop") {
                            glucoseEditor = .newReading(on: today)
                        }
                    } label: {
                        Label("Add", systemImage: "plus")
                    }
                }
            }
            // Each sheet and dialog is attached to a different view,
            // so they don't conflict.
            .sheet(item: $mealEditor) { request in
                MealEditorView(request: request)
            }
            .mealDeleteConfirmation($mealPendingDeletion, in: modelContext)
        }
        .sheet(item: $glucoseEditor) { request in
            GlucoseEditorView(request: request, defaultUnit: displayUnit)
        }
        .glucoseDeleteConfirmation($readingPendingDeletion, in: modelContext)
        // Move to the new day at midnight, or when the app returns from the background.
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged).receive(on: RunLoop.main)) { _ in
            today = .now
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { today = .now }
        }
    }
}

#if DEBUG
#Preview {
    TodayView()
        .modelContainer(SampleData.previewContainer())
}
#endif
