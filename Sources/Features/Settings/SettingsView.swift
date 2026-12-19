import SwiftUI

/// 设置：服务商、模型、对话模式、API Key、昵称。
/// API Key 经 SettingsStore 写入 Keychain，不落 UserDefaults。
struct SettingsView: View {
    @EnvironmentObject private var viewModel: ChatViewModel
    @State private var settings = SettingsStore.shared

    @State private var providerID: String
    @State private var baseURL: String
    @State private var model: String
    @State private var apiKey: String
    @State private var userName: String
    @State private var mode: ChatMode

    init() {
        let store = SettingsStore.shared
        _providerID = State(initialValue: store.providerID)
        _baseURL = State(initialValue: store.baseURL)
        _model = State(initialValue: store.model)
        _apiKey = State(initialValue: store.apiKey)
        _userName = State(initialValue: store.userName)
        _mode = State(initialValue: store.currentMode)
    }

    private var selectedProvider: Provider {
        ProviderCatalog.provider(id: providerID)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("服务商") {
                    Picker("服务商", selection: $providerID) {
                        ForEach(ProviderCatalog.all) { provider in
                            Text(provider.name).tag(provider.id)
                        }
                    }
                    .onChange(of: providerID) { _, newValue in
                        let p = ProviderCatalog.provider(id: newValue)
                        baseURL = p.baseURL
                        if let firstModel = p.models.first {
                            model = firstModel
                        }
                        persist()
                    }

                    TextField("接口地址（OpenAI 兼容）", text: $baseURL)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)

                    Picker("模型", selection: $model) {
                        let options = selectedProvider.models.isEmpty ? [model] : selectedProvider.models
                        ForEach(options, id: \.self) { Text($0).tag($0) }
                    }
                }

                Section("对话模式") {
                    Picker("模式", selection: $mode) {
                        ForEach(ChatMode.allCases, id: \.self) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)
                }

                Section("账号") {
                    SecureField("API Key", text: $apiKey)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                    TextField("昵称（可选）", text: $userName)
                }

                Section("关于") {
                    Text("Nova 是一个兼容 OpenAI 协议的本地聊天客户端。API Key 仅保存在本机 Keychain，不会上传。")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("设置")
            .onDisappear { persist() }
        }
    }

    private func persist() {
        settings.providerID = providerID
        settings.baseURL = baseURL.trimmingCharacters(in: .whitespacesAndNewlines)
        settings.model = model
        settings.apiKey = apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
        settings.userName = userName
        settings.currentMode = mode
    }
}
