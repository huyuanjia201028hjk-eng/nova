import SwiftUI

/// 历史会话列表：点击载入对应对话。
struct HistoryView: View {
    @EnvironmentObject private var viewModel: ChatViewModel

    var body: some View {
        NavigationStack {
            List {
                if viewModel.savedConversations.isEmpty {
                    emptyState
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

    private var emptyState: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Image(systemName: "clock")
                .font(.largeTitle)
                .foregroundColor(.secondary)
            Text("暂无历史对话")
                .font(.headline)
            Text("开始一段对话后会自动保存在这里。")
                .font(.footnote)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.Spacing.lg)
    }
}
