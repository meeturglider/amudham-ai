import SwiftData
import SwiftUI

struct HistoryView: View {
    @Query(sort: \Meal.eatenAt, order: .reverse) private var meals: [Meal]

    var body: some View {
        NavigationStack {
            let days = DayCalendar.daySummaries(for: meals.map(\.eatenAt))
            Group {
                if days.isEmpty {
                    ContentUnavailableView(
                        "No history yet",
                        systemImage: "calendar",
                        description: Text("Days with logged meals will be listed here.")
                    )
                } else {
                    List(days) { summary in
                        NavigationLink(value: summary.day) {
                            LabeledContent {
                                Text("^[\(summary.count) meal](inflect: true)")
                            } label: {
                                Text(summary.day, format: .dateTime.weekday(.wide).day().month(.wide).year())
                            }
                        }
                    }
                }
            }
            .navigationTitle("History")
            .navigationDestination(for: Date.self) { day in
                DayMealsScreen(
                    day: day,
                    title: day.formatted(.dateTime.day().month(.abbreviated).year())
                )
            }
        }
    }
}

#if DEBUG
#Preview {
    HistoryView()
        .modelContainer(SampleData.previewContainer())
}
#endif
