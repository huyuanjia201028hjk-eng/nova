import SwiftUI

/// App 入口：装配顶层状态与四个 Tab。
@main
struct NovaApp: App {
    @StateObject private var chatViewModel = ChatViewModel()

    var body: some Scene {
        WindowGroup {
            TabView {
                ChatView()
                    .tabItem { Label("聊天", systemImage: "bubble.left.and.bubble.right") }
                HistoryView()
                    .tabItem { Label("历史", systemImage: "clock") }
                InspirationView()
                    .tabItem { Label("灵感", systemImage: "lightbulb") }
                SettingsView()
                    .tabItem { Label("设置", systemImage: "gearshape") }
            }
            .environmentObject(chatViewModel)
        }
    }
}
