import SwiftData
import SwiftUI

/// The meals logged on one day, used by both Today and History.
struct DayMealsScreen: View {
    let day: Date
    let title: String

    @State private var editorRequest: MealEditorRequest?

    var body: some View {
        DayMealsList(
            day: day,
            onAdd: { editorRequest = .newMeal(on: day) },
            onSelect: { editorRequest = .edit($0) }
        )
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

    /// A new meal on `day`. Today defaults to now. Another day defaults to the
    /// current time of day on that date.
    static func newMeal(on day: Date, now: Date = .now, calendar: Calendar = .current) -> MealEditorRequest {
        if calendar.isDate(day, inSameDayAs: now) {
            return MealEditorRequest(meal: nil, defaultDate: now)
        }
        let time = calendar.dateComponents([.hour, .minute], from: now)
        let date = calendar.date(
            bySettingHour: time.hour ?? 12,
            minute: time.minute ?? 0,
            second: 0,
            of: day
        ) ?? day
        return MealEditorRequest(meal: nil, defaultDate: min(date, now))
    }
}

private struct DayMealsList: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var meals: [Meal]

    let onAdd: () -> Void
    let onSelect: (Meal) -> Void

    @State private var mealPendingDeletion: Meal?
    @State private var errorMessage: String?

    init(day: Date, onAdd: @escaping () -> Void, onSelect: @escaping (Meal) -> Void) {
        let interval = DayCalendar.dayInterval(containing: day)
        let start = interval.start
        let end = interval.end
        _meals = Query(
            filter: #Predicate<Meal> { $0.eatenAt >= start && $0.eatenAt < end },
            sort: \Meal.eatenAt
        )
        self.onAdd = onAdd
        self.onSelect = onSelect
    }

    var body: some View {
        Group {
            if meals.isEmpty {
                ContentUnavailableView {
                    Label("No meals logged", systemImage: "fork.knife")
                } description: {
                    Text("Meals you log for this day will appear here.")
                } actions: {
                    Button("Add meal", action: onAdd)
                        .buttonStyle(.borderedProminent)
                }
            } else {
                List {
                    Section {
                        NutritionPlaceholderRow()
                    }
                    ForEach(MealGrouping.sections(meals, mealType: \.mealType, eatenAt: \.eatenAt)) { section in
                        Section(section.mealType.displayName) {
                            ForEach(section.elements) { meal in
                                Button {
                                    onSelect(meal)
                                } label: {
                                    MealRow(meal: meal)
                                }
                                .foregroundStyle(.primary)
                                .accessibilityHint(Text("Opens the meal to edit"))
                                .swipeActions {
                                    // A plain red button rather than a destructive role,
                                    // so the row stays until the deletion is confirmed.
                                    Button {
                                        mealPendingDeletion = meal
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                    .tint(.red)
                                }
                            }
                        }
                    }
                }
            }
        }
        .confirmationDialog(
            "Delete this meal?",
            isPresented: Binding(
                get: { mealPendingDeletion != nil },
                set: { if !$0 { mealPendingDeletion = nil } }
            ),
            titleVisibility: .visible,
            presenting: mealPendingDeletion
        ) { meal in
            Button("Delete meal", role: .destructive) { delete(meal) }
        } message: { _ in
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

    private func delete(_ meal: Meal) {
        do {
            try MealWriter.delete(meal, in: modelContext)
        } catch {
            errorMessage = String(localized: "The meal couldn't be deleted. Please try again.")
        }
    }
}

private struct MealRow: View {
    let meal: Meal

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(meal.eatenAt, style: .time)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            ForEach(meal.sortedItems) { item in
                Text(verbatim: "\(item.name) · \(QuantityParser.string(from: item.quantity)) \(item.unit.shortLabel)")
            }
            if !meal.notes.isEmpty {
                Text(meal.notes)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
        }
        .padding(.vertical, 2)
        .accessibilityElement(children: .combine)
    }
}

/// Shown until the nutrition engine exists. It must never show zeros,
/// which would wrongly suggest a measured value of zero.
private struct NutritionPlaceholderRow: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            LabeledContent("Nutrition totals") {
                Text("Not available yet")
            }
            Text("Calories, carbohydrates, sugar, protein, fat and fibre will be calculated from a verified food reference in a later update.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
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
