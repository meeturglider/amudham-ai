import SwiftData
import SwiftUI

/// The meals logged on one past day, opened from History.
struct DayMealsScreen: View {
    let day: Date
    let title: String

    @Environment(\.modelContext) private var modelContext
    @State private var editorRequest: MealEditorRequest?
    @State private var mealPendingDeletion: Meal?

    var body: some View {
        List {
            DayMealSections(
                day: day,
                onAdd: { editorRequest = .newMeal(on: day) },
                onSelect: { editorRequest = .edit($0) },
                onRequestDelete: { mealPendingDeletion = $0 }
            )
        }
        .navigationTitle(title)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    editorRequest = .newMeal(on: day)
                } label: {
                    Label("Add meal", systemImage: "plus")
                }
            }
        }
        .sheet(item: $editorRequest) { request in
            MealEditorView(request: request)
        }
        .mealDeleteConfirmation($mealPendingDeletion, in: modelContext)
    }
}

/// A request to open the meal editor.
struct MealEditorRequest: Identifiable {
    let id = UUID()
    let meal: Meal?
    let defaultDate: Date

    static func edit(_ meal: Meal) -> MealEditorRequest {
        MealEditorRequest(meal: meal, defaultDate: meal.eatenAt)
    }

    static func newMeal(on day: Date, now: Date = .now, calendar: Calendar = .current) -> MealEditorRequest {
        MealEditorRequest(meal: nil, defaultDate: DayCalendar.defaultEntryDate(on: day, now: now, calendar: calendar))
    }
}

#if DEBUG
#Preview {
    NavigationStack {
        DayMealsScreen(day: .now, title: "Today")
    }
    .modelContainer(SampleData.previewContainer())
}
#endif
