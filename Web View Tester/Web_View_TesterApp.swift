import SwiftUI

@main
struct Web_View_TesterApp: App {
    @State private var subscriptionManager = SubscriptionManager()
    @State private var historyManager = URLHistoryManager()
    @State private var selectedTab = 0

    var body: some Scene {
        WindowGroup {
            TabView(selection: $selectedTab) {
                ContentView(selectedTab: $selectedTab)
                    .tabItem {
                        Label("Tester", systemImage: "wrench.and.screwdriver")
                    }
                    .tag(0)

                HistoryView { url in
                    // Auto-fill URL and switch to Tester tab
                    UserDefaults.standard.set(url, forKey: "savedURL")
                    selectedTab = 0
                    // Post notification so ContentView picks up the new URL
                    NotificationCenter.default.post(name: .historyURLSelected, object: url)
                }
                .tabItem {
                    Label("History", systemImage: "clock.arrow.circlepath")
                }
                .tag(1)
            }
            .environment(subscriptionManager)
            .environment(historyManager)
        }
    }
}

extension Notification.Name {
    static let historyURLSelected = Notification.Name("historyURLSelected")
}
