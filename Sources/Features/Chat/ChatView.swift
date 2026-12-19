import SwiftUI

/// 聊天主界面：消息列表 + 输入栏。
struct ChatView: View {
    @EnvironmentObject private var viewModel: ChatViewModel
    @FocusState private var inputFocused: Bool

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                mascotHeader
                messageList
                if let error = viewModel.errorMessage {
                    errorBanner(error)
                }
                inputBar
            }
            .navigationTitle("Nova")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var mascotHeader: some View {
        HStack {
            Girl(mood: viewModel.isStreaming ? .speaking : .idle)
                .frame(width: 72, height: 72)
            VStack(alignment: .leading) {
                Text("Nova 助手")
                    .font(.headline)
                Text(viewModel.isStreaming ? "正在回复…" : "随时可以聊聊")
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }
            Spacer()
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.sm)
    }

    private var messageList: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                if viewModel.messages.isEmpty {
                    emptyState
                }
                ForEach(viewModel.messages) { message in
                    MessageRow(message: message)
                }
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
        }
    }

    private var emptyState: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Text("从一句话开始")
                .font(.headline)
            Text("可以问问题、聊想法，或让我帮忙写代码。")
                .font(.footnote)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.Spacing.lg)
    }

    private func errorBanner(_ text: String) -> some View {
        Text(text)
            .font(.footnote)
            .foregroundColor(.red)
            .padding(Theme.Spacing.sm)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.red.opacity(0.08))
    }

    private var inputBar: some View {
        HStack(spacing: Theme.Spacing.sm) {
            TextField("输入消息…", text: $viewModel.inputText, axis: .vertical)
                .focused($inputFocused)
                .lineLimit(1...4)
                .padding(Theme.Spacing.sm)
                .background(.quaternary, in: RoundedRectangle(cornerRadius: Theme.Radius.md))

            Button {
                inputFocused = false
                Task { await viewModel.send() }
            } label: {
                Image(systemName: "arrow.up.circle.fill")
                    .font(.title)
                    .foregroundStyle(Theme.accent)
            }
            .disabled(viewModel.inputText.trimmingCharacters(in: .whitespaces).isEmpty
                       || viewModel.isStreaming)
        }
        .padding(Theme.Spacing.md)
    }
}

/// 单条消息气泡。
struct MessageRow: View {
    let message: ChatMessage

    private var isUser: Bool { message.role == "user" }

    var body: some View {
        HStack {
            if isUser { Spacer() }
            Text(message.content.isEmpty ? "…" : message.content)
                .padding(Theme.Spacing.sm)
                .background(
                    isUser ? Theme.accent.opacity(0.9) : Color.secondary.opacity(0.15),
                    in: RoundedRectangle(cornerRadius: Theme.Radius.md)
                )
                .foregroundColor(isUser ? .white : .primary)
            if !isUser { Spacer() }
        }
    }
}
