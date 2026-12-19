import SwiftUI

struct SettingsView: View {
    @AppStorage("providerID") private var providerID = "openrouter"
    @AppStorage("apiKey") private var apiKey = ""
    @AppStorage("baseURL") private var baseURL = Providers.all[0].baseURL
    @AppStorage("model") private var model = Providers.all[0].models[0]
    @AppStorage("userName") private var userName = ""

    private var provider: Provider { Providers.all.first { $0.id == providerID } ?? Providers.all[0] }

    var body: some View {
        NavigationStack {
            Form {
                Section("昵称") {
                    TextField("怎么称呼你", text: $userName)
                }
                Section("服务商") {
                    Picker("服务商", selection: $providerID) {
                        ForEach(Providers.all) { Text($0.name).tag($0.id) }
                    }
                    .onChange(of: providerID) { _ in
                        if provider.id != "custom" {
                            baseURL = provider.baseURL
                            model = provider.models.first ?? model
                        }
                    }
                    if provider.id == "custom" {
                        TextField("Base URL，例如 https://xxx/v1", text: $baseURL)
                            .textInputAutocapitalization(.never).autocorrectionDisabled()
                    }
                }
                Section("API Key") {
                    SecureField("粘贴你的 API Key", text: $apiKey)
                        .textInputAutocapitalization(.never).autocorrectionDisabled()
                }
                Section("模型") {
                    if !provider.models.isEmpty {
                        Picker("推荐模型", selection: $model) {
                            ForEach(provider.models, id: \.self) { Text($0).tag($0) }
                        }
                    }
                    TextField("或手动输入模型名", text: $model)
                        .textInputAutocapitalization(.never).autocorrectionDisabled()
                }
                Section {
                    Text("API Key 只保存在你的手机上。免费模型的名称可能会更新，如果报错，请到服务商官网复制最新的模型名填到上面。")
                        .font(.footnote).foregroundColor(Theme.sub)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.bg)
            .navigationTitle("设置")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
