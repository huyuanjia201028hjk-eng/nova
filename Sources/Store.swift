import Foundation
import SwiftUI

@MainActor
final class Store: ObservableObject {
    @Published var convs: [Conversation] = []
    @Published var currentID: UUID?
    @Published var isStreaming = false
    @Published var error: String?
    @Published var tab = 0
    @Published var deep = false
    @Published var web = false
    @Published var girlAction: GirlAction?
    @Published var girlStart = Date()
    @Published var say: String?
    @Published var sayUntil = Date.distantPast
    private var task: Task<Void, Never>?
    private let fileURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("convs.json")

    init() {
        if let d = try? Data(contentsOf: fileURL), let c = try? JSONDecoder().decode([Conversation].self, from: d) {
            convs = c
        }
    }

    var current: Conversation? { convs.first { $0.id == currentID } }

    func save() {
        if let d = try? JSONEncoder().encode(convs) { try? d.write(to: fileURL) }
    }

    func newChat() {
        stop()
        currentID = nil
        error = nil
    }

    func delete(_ id: UUID) {
        convs.removeAll { $0.id == id }
        if currentID == id { currentID = nil }
        save()
    }

    func stop() {
        task?.cancel()
        isStreaming = false
        save()
    }

    func perform(_ a: GirlAction) {
        girlAction = a
        girlStart = Date()
        say = a.say
        sayUntil = Date().addingTimeInterval(a.duration)
    }

    func startFrom(_ prompt: String) {
        newChat()
        tab = 0
        send(prompt)
    }

    func send(_ text: String) {
        let t = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !t.isEmpty, !isStreaming else { return }
        if currentID == nil {
            var c = Conversation()
            c.title = String(t.prefix(20))
            convs.insert(c, at: 0)
            currentID = c.id
        }
        guard let id = currentID, let i = convs.firstIndex(where: { $0.id == id }) else { return }
        convs[i].messages.append(ChatMessage(role: "user", content: t))
        if GirlAction.blocked(t) {
            convs[i].messages.append(ChatMessage(role: "assistant", content: "这个我不做哦。涉黄、脱衣服这类动作我一律不演，换个健康的吧——跳舞、做鬼脸、转圈、比心，我都行，你喊我我就做给你看。"))
            convs[i].updated = Date()
            save()
            return
        }
        if let a = GirlAction.match(t) {
            convs[i].messages.append(ChatMessage(role: "assistant", content: a.reply))
            convs[i].updated = Date()
            perform(a)
            save()
            return
        }
        run(id)
    }

    func regenerate() {
        guard !isStreaming, let id = currentID, let i = convs.firstIndex(where: { $0.id == id }) else { return }
        if convs[i].messages.last?.role == "assistant" { convs[i].messages.removeLast() }
        run(id)
    }

    private func run(_ id: UUID) {
        let d = UserDefaults.standard
        let key = d.string(forKey: "apiKey") ?? ""
        guard !key.isEmpty else { error = "请先到「设置」里填写 API Key"; return }
        let base = d.string(forKey: "baseURL") ?? Providers.all[0].baseURL
        let model = d.string(forKey: "model") ?? Providers.all[0].models[0]
        let mode = Mode(rawValue: d.string(forKey: "mode") ?? "") ?? .chat
        guard let i = convs.firstIndex(where: { $0.id == id }) else { return }
        var sys = mode.prompt
        if deep { sys += "\n请先在内部仔细分析、分步推理，再给出严谨、完整的答案。" }
        var history = [ChatMessage(role: "system", content: sys)]
        history += convs[i].messages
        let lastUser = convs[i].messages.last(where: { $0.role == "user" })?.content
        let useWeb = web
        convs[i].messages.append(ChatMessage(role: "assistant", content: ""))
        isStreaming = true
        error = nil
        task = Task {
            var h = history
            if useWeb, let q = lastUser {
                let r = await WebSearch.search(q)
                if !r.isEmpty {
                    h[0].content += "\n\n以下是联网搜索到的资料（可能不完整），请结合回答，并说明信息来自网络：\n" + r
                } else {
                    self.error = "联网搜索没有拿到结果，已直接回答"
                }
            }
            do {
                for try await piece in APIClient.stream(baseURL: base, key: key, model: model, messages: h) {
                    guard let j = convs.firstIndex(where: { $0.id == id }) else { break }
                    let last = convs[j].messages.count - 1
                    convs[j].messages[last].content += piece
                }
            } catch {
                if !Task.isCancelled { self.error = error.localizedDescription }
            }
            if let j = convs.firstIndex(where: { $0.id == id }) {
                convs[j].updated = Date()
                if convs[j].messages.last?.content.isEmpty == true { convs[j].messages.removeLast() }
            }
            isStreaming = false
            save()
        }
    }
}
