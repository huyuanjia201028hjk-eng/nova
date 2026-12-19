import Foundation

struct ChatMessage: Identifiable, Codable, Equatable {
    var id = UUID()
    var role: String
    var content: String
}

struct Conversation: Identifiable, Codable, Equatable {
    var id = UUID()
    var title: String = "新对话"
    var messages: [ChatMessage] = []
    var updated = Date()
}

struct Provider: Identifiable, Hashable {
    let id: String
    let name: String
    let baseURL: String
    let models: [String]
}

enum Providers {
    static let all: [Provider] = [
        Provider(id: "openrouter", name: "OpenRouter（免费模型）", baseURL: "https://openrouter.ai/api/v1",
                 models: ["deepseek/deepseek-chat-v3-0324:free", "qwen/qwen3-coder:free", "deepseek/deepseek-r1:free"]),
        Provider(id: "siliconflow", name: "硅基流动", baseURL: "https://api.siliconflow.cn/v1",
                 models: ["deepseek-ai/DeepSeek-V3", "Qwen/Qwen2.5-Coder-7B-Instruct", "Qwen/Qwen3-8B"]),
        Provider(id: "groq", name: "Groq", baseURL: "https://api.groq.com/openai/v1",
                 models: ["llama-3.3-70b-versatile", "qwen/qwen3-32b"]),
        Provider(id: "custom", name: "自定义（OpenAI 兼容）", baseURL: "", models: [])
    ]
}

enum Mode: String, CaseIterable {
    case chat = "智能"
    case code = "写代码"
    var prompt: String {
        switch self {
        case .chat: return "你是一个乐于助人、回答清晰的 AI 助手。用用户使用的语言回答。"
        case .code: return "你是资深软件工程师。先用一两句话说明思路，再给出完整、可直接运行的代码，用 Markdown 代码块并标注语言。必要时简要说明如何运行。"
        }
    }
}
