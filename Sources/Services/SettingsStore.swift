import Foundation
import Security

/// 设置项读写：非敏感配置存 UserDefaults，API Key 存 Keychain。
/// 这样即使应用沙盒被他人读取，Key 也不会随偏好文件一并泄露。
final class SettingsStore {
    static let shared = SettingsStore()

    private let defaults: UserDefaults
    private let keychainAccount = "nova.apiKey"

    private init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    // MARK: - 非敏感配置（UserDefaults）

    var providerID: String {
        get { defaults.string(forKey: "providerID") ?? ProviderCatalog.all[0].id }
        set { defaults.set(newValue, forKey: "providerID") }
    }

    var baseURL: String {
        get { defaults.string(forKey: "baseURL") ?? ProviderCatalog.all[0].baseURL }
        set { defaults.set(newValue, forKey: "baseURL") }
    }

    var model: String {
        get { defaults.string(forKey: "model") ?? ProviderCatalog.all[0].models[0] }
        set { defaults.set(newValue, forKey: "model") }
    }

    var modeRaw: String {
        get { defaults.string(forKey: "mode") ?? ChatMode.chat.rawValue }
        set { defaults.set(newValue, forKey: "mode") }
    }

    var userName: String {
        get { defaults.string(forKey: "userName") ?? "" }
        set { defaults.set(newValue, forKey: "userName") }
    }

    var currentMode: ChatMode {
        get { ChatMode(rawValue: modeRaw) ?? .chat }
        set { modeRaw = newValue.rawValue }
    }

    // MARK: - API Key（Keychain）

    var apiKey: String {
        get { readKeychain() ?? "" }
        set {
            if newValue.isEmpty {
                clearKeychain()
            } else {
                saveKeychain(newValue)
            }
        }
    }

    var hasAPIKey: Bool { !apiKey.isEmpty }

    // MARK: - Keychain 读写

    private func saveKeychain(_ value: String) {
        let data = Data(value.utf8)
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: keychainAccount
        ]
        // 已存在则更新，不存在则新增。
        let attributes: [String: Any] = [kSecValueData as String: data]
        let status = SecItemUpdate(query as CFDictionary, attributes as CFDictionary)
        if status == errSecItemNotFound {
            var addQuery = query
            addQuery[kSecValueData as String] = data
            SecItemAdd(addQuery as CFDictionary, nil)
        }
    }

    private func readKeychain() -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: keychainAccount,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var result: AnyObject?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    private func clearKeychain() {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: keychainAccount
        ]
        SecItemDelete(query as CFDictionary)
    }
}
