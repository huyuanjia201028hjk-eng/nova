import Foundation

/// 负责与 OpenAI 兼容协议的服务商通信：SSE 流式对话。
/// 不持有界面状态，返回异步行式流，方便 ViewModel 组合。
protocol ChatAPIClientProtocol {
    /// 发起流式请求，逐段返回助手增量文本；抛出 ChatError。
    func stream(
        baseURL: String,
        apiKey: String,
        model: String,
        systemPrompt: String,
        messages: [ChatMessage]
    ) async throws -> AsyncThrowingStream<String, Error>
}

final class ChatAPIClient: ChatAPIClientProtocol {
    private let session: URLSession
    private let decoder: JSONDecoder

    init(session: URLSession = .shared) {
        self.session = session
        self.decoder = JSONDecoder()
    }

    func stream(
        baseURL: String,
        apiKey: String,
        model: String,
        systemPrompt: String,
        messages: [ChatMessage]
    ) async throws -> AsyncThrowingStream<String, Error> {
        guard !apiKey.isEmpty else { throw ChatError.missingAPIKey }

        let trimmedBase = baseURL.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let endpoint = URL(string: trimmedBase + "/chat/completions") else {
            throw ChatError.invalidURL
        }

        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.timeoutInterval = 20
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")

        let payload = ChatRequest(
            model: model,
            messages: [ChatMessage(role: "system", content: systemPrompt)] + messages,
            stream: true
        )
        request.httpBody = try JSONEncoder().encode(payload)

        return AsyncThrowingStream { continuation in
            Task {
                do {
                    let (asyncBytes, response) = try await session.bytes(for: request)
                    guard let http = response as? HTTPURLResponse else {
                        continuation.finish(throwing: ChatError.network("无法解析响应"))
                        return
                    }
                    guard (200...299).contains(http.statusCode) else {
                        let body = await asyncBytes.reduce(into: Data()) { $0.append($1) }
                        continuation.finish(throwing: ChatError.http(
                            status: http.statusCode,
                            detail: String(data: body, encoding: .utf8) ?? "未知错误"
                        ))
                        return
                    }

                    for try await line in asyncBytes.lines {
                        guard line.hasPrefix("data: ") else { continue }
                        let raw = String(line.dropFirst(6)).trimmingCharacters(in: .whitespaces)
                        guard raw != "[DONE]" else { break }
                        guard let data = raw.data(using: .utf8),
                              let chunk = try? decoder.decode(ChatChunk.self, from: data),
                              let delta = chunk.choices?.first?.delta?.content,
                              !delta.isEmpty
                        else { continue }
                        continuation.yield(delta)
                    }
                    continuation.finish()
                } catch is CancellationError {
                    continuation.finish(throwing: ChatError.cancelled)
                } catch {
                    continuation.finish(throwing: ChatError.network(error.localizedDescription))
                }
            }
        }
    }
}

// MARK: - 请求与响应模型

private struct ChatRequest: Encodable {
    let model: String
    let messages: [ChatMessage]
    let stream: Bool
}

private struct ChatChunk: Decodable {
    let choices: [Choice]?

    struct Choice: Decodable {
        let delta: Delta?
    }
    struct Delta: Decodable {
        let content: String?
    }
}
