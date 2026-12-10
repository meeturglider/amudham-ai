import SwiftData
import SwiftUI

/// The list sections for one day's meals: a nutrition summary followed by
/// one section per meal type. Used inside a `List` by Today and History.
struct DayMealSections: View {
    @Query private var meals: [Meal]

    let onAdd: () -> Void
    let onSelect: (Meal) -> Void
    let onRequestDelete: (Meal) -> Void

    init(
        day: Date,
        onAdd: @escaping () -> Void,
        onSelect: @escaping (Meal) -> Void,
        onRequestDelete: @escaping (Meal) -> Void
    ) {
        let interval = DayCalendar.dayInterval(containing: day)
        let start = interval.start
        let end = interval.end
        _meals = Query(
            filter: #Predicate<Meal> { $0.eatenAt >= start && $0.eatenAt < end },
            sort: \Meal.eatenAt
        )
        self.onAdd = onAdd
        self.onSelect = onSelect
        self.onRequestDelete = onRequestDelete
    }

    var body: some View {
        if meals.isEmpty {
            Section("Meals") {
                EmptySectionRow(message: "No meals logged for this day.", actionTitle: "Add meal", action: onAdd)
            }
        } else {
            Section("Meals") {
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
                                onRequestDelete(meal)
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

extension View {
    /// Confirms and performs deletion of a meal.
    func mealDeleteConfirmation(_ meal: Binding<Meal?>, in context: ModelContext) -> some View {
        deleteConfirmation(
            "Delete this meal?",
            item: meal,
            message: "This meal and its food items will be permanently deleted.",
            actionTitle: "Delete meal",
            failureMessage: String(localized: "The meal couldn't be deleted. Please try again.")
        ) { meal in
            try MealWriter.delete(meal, in: context)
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
