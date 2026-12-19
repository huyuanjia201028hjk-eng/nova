import Foundation

/// 聊天界面的视图模型：管理当前会话、发送/接收状态、错误信息。
/// 界面只绑定这里的状态，网络与持久化由服务层完成。
@MainActor
final class ChatViewModel: ObservableObject {
    @Published var messages: [ChatMessage] = []
    @Published var inputText: String = ""
    @Published var isStreaming: Bool = false
    @Published var errorMessage: String?
    @Published var currentConversationID: UUID?

    private let apiClient: ChatAPIClientProtocol
    private let settings: SettingsStore
    private let store: ConversationStore
    private var conversations: [Conversation] = []

    init(
        apiClient: ChatAPIClientProtocol = ChatAPIClient(),
        settings: SettingsStore = .shared,
        store: ConversationStore = ConversationStore()
    ) {
        self.apiClient = apiClient
        self.settings = settings
        self.store = store
        loadConversations()
    }

    // MARK: - 历史会话

    private func loadConversations() {
        conversations = store.load()
        if let last = conversations.first {
            messages = last.messages
            currentConversationID = last.id
        } else {
            startNewConversation()
        }
    }

    func startNewConversation() {
        messages = []
        currentConversationID = nil
        errorMessage = nil
    }

    func loadConversation(_ conversation: Conversation) {
        messages = conversation.messages
        currentConversationID = conversation.id
        errorMessage = nil
    }

    var savedConversations: [Conversation] { conversations }

    // MARK: - 发送消息

    func send() async {
        let trimmed = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !isStreaming else { return }

        let userMessage = ChatMessage(role: "user", content: trimmed)
        messages.append(userMessage)
        inputText = ""
        errorMessage = nil
        isStreaming = true

        let assistantIndex = messages.count
        messages.append(ChatMessage(role: "assistant", content: ""))

        do {
            let stream = try await apiClient.stream(
                baseURL: settings.baseURL,
                apiKey: settings.apiKey,
                model: settings.model,
                systemPrompt: settings.currentMode.systemPrompt,
                messages: messages.dropLast().map { $0 }
            )
            for try await delta in stream {
                guard assistantIndex < messages.count else { break }
                messages[assistantIndex].content += delta
            }
            persistCurrentConversation()
        } catch {
            messages.remove(at: assistantIndex)
            errorMessage = error.localizedDescription
        }
        isStreaming = false
    }

    /// 停止当前流（预留）。当前实现依赖网络层取消，这里只复位状态。
    func stopStreaming() {
        isStreaming = false
    }

    // MARK: - 持久化

    private func persistCurrentConversation() {
        guard !messages.isEmpty else { return }

        let title = title(for: messages)
        if let id = currentConversationID,
           let index = conversations.firstIndex(where: { $0.id == id }) {
            conversations[index].messages = messages
            conversations[index].title = title
            conversations[index].updated = Date()
        } else {
            let conv = Conversation(title: title, messages: messages, updated: Date())
            conversations.insert(conv, at: 0)
            currentConversationID = conv.id
        }
        conversations.sort { $0.updated > $1.updated }
        store.save(conversations)
    }

    private func title(for messages: [ChatMessage]) -> String {
        let firstUser = messages.first(where: { $0.role == "user" })?.content ?? "新对话"
        return String(firstUser.prefix(24))
    }
}
