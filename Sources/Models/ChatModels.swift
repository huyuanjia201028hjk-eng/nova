import Foundation

// MARK: - 会话与消息

/// 单条聊天消息，可编码落盘。
struct ChatMessage: Identifiable, Codable, Equatable {
    var id = UUID()
    var role: String
    var content: String
}

/// 一段历史对话。
struct Conversation: Identifiable, Codable, Equatable {
    var id = UUID()
    var title: String = "新对话"
    var messages: [ChatMessage] = []
    var updated = Date()
}

// MARK: - 服务商与模型

/// 一个兼容 OpenAI 协议的服务商。
struct Provider: Identifiable, Hashable {
    let id: String
    let name: String
    let baseURL: String
    let models: [String]
}

/// 内置服务商目录，可在设置里切换；自定义服务商可手工填 Base URL 与模型名。
enum ProviderCatalog {
    static let all: [Provider] = [
        Provider(
            id: "openrouter",
            name: "OpenRouter（免费模型）",
            baseURL: "https://openrouter.ai/api/v1",
            models: [
                "deepseek/deepseek-chat-v3-0324:free",
                "qwen/qwen3-coder:free",
                "deepseek/deepseek-r1:free"
            ]
        ),
        Provider(
            id: "siliconflow",
            name: "硅基流动",
            baseURL: "https://api.siliconflow.cn/v1",
            models: [
                "deepseek-ai/DeepSeek-V3",
                "Qwen/Qwen2.5-Coder-7B-Instruct",
                "Qwen/Qwen3-8B"
            ]
        ),
        Provider(
            id: "groq",
            name: "Groq",
            baseURL: "https://api.groq.com/openai/v1",
            models: [
                "llama-3.3-70b-versatile",
                "qwen/qwen3-32b"
            ]
        ),
        Provider(
            id: "custom",
            name: "自定义（OpenAI 兼容）",
            baseURL: "",
            models: []
        )
    ]

    static func provider(id: String) -> Provider {
        all.first { $0.id == id } ?? all[0]
    }
}

/// 对话模式：智能 / 写代码。
enum ChatMode: String, CaseIterable, Codable {
    case chat
    case code

    var title: String {
        switch self {
        case .chat: return "智能"
        case .code: return "写代码"
        }
    }

    var systemPrompt: String {
        switch self {
        case .chat:
            return "你是一个乐于助人、回答清晰的 AI 助手。用用户使用的语言回答。"
        case .code:
            return "你是资深软件工程师。先用一两句话说明思路，再给出完整、可直接运行的代码，用 Markdown 代码块并标注语言。必要时简要说明如何运行。"
        }
    }
}

// MARK: - 网络错误

/// 统一的网络/业务错误，便于界面展示友好提示。
enum ChatError: LocalizedError, Equatable {
    case missingAPIKey
    case invalidURL
    case http(status: Int, detail: String)
    case network(String)
    case cancelled

    var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            return "请先到「设置」里填写 API Key"
        case .invalidURL:
            return "服务商地址不正确，无法发起请求"
        case .http(let status, let detail):
            return "请求失败（HTTP \(status)）：\(detail)"
        case .network(let message):
            return "网络异常：\(message)"
        case .cancelled:
            return "已停止生成"
        }
    }
}
