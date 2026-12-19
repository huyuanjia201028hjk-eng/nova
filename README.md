# Nova

一个兼容 OpenAI 协议的 SwiftUI 本地聊天客户端，支持 SSE 流式回复、多服务商切换、历史会话与灵感推荐。

## 架构分层

```
Sources/
├── Core/              # 主题、间距等全局规范
├── Models/           # 会话、消息、服务商、错误类型等纯模型
├── Services/          # API 通信、设置存储（Keychain）、历史持久化
├── Features/
│   ├── Chat/         # 聊天视图 + 视图模型
│   ├── History/      # 历史会话列表
│   ├── Inspiration/   # 灵感推荐
│   ├── Mascot/       # 拟人角色动画
│   └── Settings/     # 设置页
└── NovaApp.swift      # App 入口与 Tab 装配
```

- **视图层**只绑定 `ChatViewModel` 的状态，不直接发起网络请求。
- **服务层**负责网络通信、Keychain 存储、本地 JSON 持久化，可独立替换。
- API Key 存放在系统 Keychain，不写入 UserDefaults。

## 本地构建

需要 Xcode 15+ / iOS 16 部署目标：

```bash
xcodegen generate
xcodebuild -project Nova.xcodeproj -scheme Nova -configuration Release -sdk iphoneos build
```

云端无签名打包由 `.github/workflows/build.yml` 完成。

## 安装

Release 中的 `Nova.ipa` 为无签名包，使用全能签等签名工具签名后侧载安装。
