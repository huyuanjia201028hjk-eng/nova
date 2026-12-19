import SwiftUI

/// 历史会话列表：点击载入对应对话。
struct HistoryView: View {
    @EnvironmentObject private var viewModel: ChatViewModel

    var body: some View {
        NavigationStack {
            List {
                if viewModel.savedConversations.isEmpty {
                    ContentUnavailableView("暂无历史对话", systemImage: "clock",
                                           description: Text("开始一段对话后会自动保存在这里。"))
                } else {
                    ForEach(viewModel.savedConversations) { conv in
                        Button {
                            viewModel.loadConversation(conv)
                        } label: {
                            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                                Text(conv.title)
                                    .font(.headline)
                                Text(conv.messages.last?.content ?? "")
                                    .font(.footnote)
                                    .foregroundColor(.secondary)
                                    .lineLimit(1)
                            }
                        }
                    }
                }
            }
            .navigationTitle("历史")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("新对话") { viewModel.startNewConversation() }
                }
            }
        }
    }
}
