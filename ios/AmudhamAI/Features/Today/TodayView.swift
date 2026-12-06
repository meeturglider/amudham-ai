import SwiftUI

struct TodayView: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var today = Date.now

    var body: some View {
        NavigationStack {
            DayMealsScreen(day: today, title: String(localized: "Today"))
        }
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
