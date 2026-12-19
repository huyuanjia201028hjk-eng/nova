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
    ) -> AsyncThrowingStream<String, Error>
}

final class ChatAPIClient: ChatAPIClientProtocol {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func stream(
        baseURL: String,
        apiKey: String,
        model: String,
        systemPrompt: String,
        messages: [ChatMessage]
    ) -> AsyncThrowingStream<String, Error> {
        AsyncThrowingStream { continuation in
            let task = Task {
                do {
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

                    let requestMessages = [ChatMessage(role: "system", content: systemPrompt)] + messages
                    let body: [String: Any] = [
                        "model": model,
                        "stream": true,
                        "messages": requestMessages.map { ["role": $0.role, "content": $0.content] }
                    ]
                    request.httpBody = try JSONSerialization.data(withJSONObject: body)

                    let (asyncBytes, response) = try await session.bytes(for: request)
                    guard let http = response as? HTTPURLResponse else {
                        throw ChatError.network("无法解析响应")
                    }
                    guard (200...299).contains(http.statusCode) else {
                        var errText = ""
                        for try await line in asyncBytes.lines { errText += line }
                        throw ChatError.http(
                            status: http.statusCode,
                            detail: String(errText.prefix(300))
                        )
                    }

                    for try await line in asyncBytes.lines {
                        guard line.hasPrefix("data:") else { continue }
                        let raw = String(line.dropFirst(5)).trimmingCharacters(in: .whitespaces)
                        guard raw != "[DONE]" else { break }
                        guard let data = raw.data(using: .utf8),
                              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                              let choices = json["choices"] as? [[String: Any]],
                              let first = choices.first,
                              let delta = first["delta"] as? [String: Any],
                              let deltaText = delta["content"] as? String,
                              !deltaText.isEmpty
                        else { continue }
                        continuation.yield(deltaText)
                    }
                    continuation.finish()
                } catch is CancellationError {
                    continuation.finish(throwing: ChatError.cancelled)
                } catch let err as ChatError {
                    continuation.finish(throwing: err)
                } catch {
                    continuation.finish(throwing: ChatError.network(error.localizedDescription))
                }
            }
            continuation.onTermination = { _ in task.cancel() }
        }
    }
}
