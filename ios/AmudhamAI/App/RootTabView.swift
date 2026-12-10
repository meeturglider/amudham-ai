import SwiftUI

struct RootTabView: View {
    var body: some View {
        TabView {
            TodayView()
                .tabItem { Label("Today", systemImage: "sun.max") }
            GlucoseView()
                .tabItem { Label("Glucose", systemImage: "drop") }
            HistoryView()
                .tabItem { Label("History", systemImage: "calendar") }
            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape") }
        }
    }
}

#if DEBUG
#Preview {
    RootTabView()
        .modelContainer(SampleData.previewContainer())
}
#endif
