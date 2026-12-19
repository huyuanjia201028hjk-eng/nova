import SwiftUI

@main
struct NovaApp: App {
    @StateObject private var store = Store()
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .preferredColorScheme(.light)
        }
    }
}

struct ContentView: View {
    @EnvironmentObject var store: Store
    private let tabs: [(String, String)] = [("bubble.left", "聊天"), ("clock", "历史"), ("lightbulb", "灵感"), ("gearshape", "设置")]

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                ChatView().opacity(store.tab == 0 ? 1 : 0).allowsHitTesting(store.tab == 0)
                HistoryView().opacity(store.tab == 1 ? 1 : 0).allowsHitTesting(store.tab == 1)
                InspirationView().opacity(store.tab == 2 ? 1 : 0).allowsHitTesting(store.tab == 2)
                SettingsView().opacity(store.tab == 3 ? 1 : 0).allowsHitTesting(store.tab == 3)
            }
            HStack {
                ForEach(0..<tabs.count, id: \.self) { i in
                    Button { store.tab = i; UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil) } label: {
                        VStack(spacing: 3) {
                            Image(systemName: store.tab == i ? tabs[i].0 + ".fill" : tabs[i].0).font(.system(size: 21))
                            Text(tabs[i].1).font(.system(size: 10))
                        }
                        .foregroundColor(store.tab == i ? Theme.text : Theme.sub.opacity(0.7))
                        .frame(maxWidth: .infinity)
                    }
                }
            }
            .padding(.top, 8).padding(.bottom, 4)
        }
        .background(Theme.bg.ignoresSafeArea())
    }
}
