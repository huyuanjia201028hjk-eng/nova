import Foundation

/// 历史会话的本地持久化：Documents/convs.json。
/// 与设置项分离，便于后续替换为 iCloud 或云端存储。
final class ConversationStore {
    private let fileURL: URL

    init(fileManager: FileManager = .default) {
        let dir = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
        fileURL = dir.appendingPathComponent("convs.json")
    }

    func load() -> [Conversation] {
        guard let data = try? Data(contentsOf: fileURL),
              let decoded = try? JSONDecoder().decode([Conversation].self, from: data)
        else { return [] }
        return decoded
    }

    func save(_ conversations: [Conversation]) {
        guard let data = try? JSONEncoder().encode(conversations) else { return }
        try? data.write(to: fileURL)
    }
}
