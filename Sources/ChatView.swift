import SwiftUI
import UIKit

enum Seg: Identifiable {
    case text(Int, String)
    case code(Int, String, String)
    var id: Int {
        switch self { case .text(let i, _): return i; case .code(let i, _, _): return i }
    }
}

func stripThink(_ s: String) -> String {
    var t = s
    while let a = t.range(of: "<think>") {
        if let b = t.range(of: "</think>", range: a.upperBound..<t.endIndex) {
            t.removeSubrange(a.lowerBound..<b.upperBound)
        } else {
            t.removeSubrange(a.lowerBound..<t.endIndex)
        }
    }
    return t.trimmingCharacters(in: .whitespacesAndNewlines)
}

func parseSegments(_ s: String) -> [Seg] {
    var out: [Seg] = []
    var cur = ""
    var inCode = false
    var lang = ""
    func flushText() {
        let t = cur.trimmingCharacters(in: .whitespacesAndNewlines)
        if !t.isEmpty { out.append(.text(out.count, t)) }
        cur = ""
    }
    for line in s.components(separatedBy: "\n") {
        if line.hasPrefix("```") {
            if inCode {
                out.append(.code(out.count, lang, cur.trimmingCharacters(in: .newlines)))
                cur = ""; inCode = false
            } else {
                flushText()
                lang = String(line.dropFirst(3)).trimmingCharacters(in: .whitespaces)
                inCode = true
            }
        } else {
            cur += line + "\n"
        }
    }
    if inCode { out.append(.code(out.count, lang, cur.trimmingCharacters(in: .newlines))) } else { flushText() }
    return out
}

struct Chip {
    let icon: String
    let title: String
    let prompt: String
    var web = false
    var code = false
}

struct ChatView: View {
    @EnvironmentObject var store: Store
    @AppStorage("mode") private var modeRaw = Mode.chat.rawValue
    @AppStorage("userName") private var userName = ""
    @State private var input = ""
    @FocusState private var focused: Bool

    private let chips = [
        Chip(icon: "globe", title: "看看今天有啥新闻", prompt: "今天有什么重要新闻？请简要列出。", web: true),
        Chip(icon: "chevron.left.forwardslash.chevron.right", title: "写个贪吃蛇小游戏", prompt: "用 Python 写一个可以直接运行的贪吃蛇小游戏", code: true),
        Chip(icon: "sparkles", title: "阳台种点啥好", prompt: "我家有个朝南的小阳台，适合种点什么？给我几个新手友好的建议。"),
        Chip(icon: "pencil", title: "写句冬至祝福", prompt: "帮我写 3 句温暖的冬至祝福语，适合发朋友圈。"),
        Chip(icon: "briefcase", title: "派个活：做网页 / 写方案", prompt: "我想让你帮我做一件事：做网页或者写方案。请先问我需要的关键信息。"),
        Chip(icon: "sparkles", title: "喊她表演：做个鬼脸", prompt: "做个鬼脸"),
        Chip(icon: "figure.dance", title: "让她跳个舞", prompt: "跳个舞")
    ]

    private var greeting: String {
        let h = Calendar.current.component(.hour, from: Date())
        switch h {
        case 5..<11: return "早上好"
        case 11..<13: return "中午好"
        case 13..<18: return "下午好"
        default: return "晚上好"
        }
    }

    private var hasMessages: Bool { !(store.current?.messages.isEmpty ?? true) }
    private var mode: Mode { Mode(rawValue: modeRaw) ?? .chat }

    var body: some View {
        VStack(spacing: 0) {
            Text("Nova").font(.system(size: 20, weight: .semibold)).foregroundColor(Theme.text).padding(.top, 6)
            ZStack(alignment: .top) {
                if hasMessages, let c = store.current { messageList(c) } else { welcome }
                HStack {
                    circleButton("line.3.horizontal") { store.tab = 1 }
                    Spacer()
                    circleButton("square.and.pencil") { store.newChat() }
                }
                .padding(.horizontal, 16).padding(.top, 10)
            }
            if let e = store.error {
                Text(e).font(.footnote).foregroundColor(.red.opacity(0.85))
                    .padding(.horizontal, 20).padding(.bottom, 4)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            inputCard
            Text("免费模型 · 需在设置填 Key · 回答可能有误，请核实")
                .font(.system(size: 11)).foregroundColor(Theme.sub).padding(.top, 6).padding(.bottom, 4)
        }
        .background(Theme.bg)
    }

    private func circleButton(_ icon: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon).font(.system(size: 18, weight: .medium)).foregroundColor(Theme.text)
                .frame(width: 46, height: 46)
                .background(Circle().fill(Color.white).shadow(color: .black.opacity(0.12), radius: 8, y: 3))
        }
    }

    private var welcome: some View {
        ScrollView {
            VStack(spacing: 22) {
                Mascot(size: 150).padding(.top, 14)
                Text("\(greeting)，\(userName.isEmpty ? "朋友" : userName)")
                    .font(.system(size: 38, weight: .bold, design: .serif))
                    .minimumScaleFactor(0.6).lineLimit(1)
                    .foregroundColor(Theme.text)
                    .padding(.top, 6)
                FlowLayout(spacing: 12) {
                    ForEach(chips.indices, id: \.self) { i in
                        let c = chips[i]
                        Button {
                            if c.code { modeRaw = Mode.code.rawValue }
                            store.web = c.web
                            store.send(c.prompt)
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: c.icon).font(.system(size: 15))
                                Text(c.title).font(.system(size: 16))
                            }
                            .foregroundColor(Theme.text)
                            .padding(.horizontal, 18).padding(.vertical, 13)
                            .background(Capsule().fill(Theme.card))
                        }
                    }
                }
                .padding(.horizontal, 20)
            }
            .padding(.bottom, 20)
        }
        .scrollDismissesKeyboard(.interactively)
    }

    private func messageList(_ c: Conversation) -> some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 22) {
                    Mascot(size: 130).padding(.top, 4)
                    ForEach(c.messages) { m in
                        MessageRow(message: m, streaming: store.isStreaming && m.id == c.messages.last?.id)
                    }
                    if !store.isStreaming, c.messages.last?.role == "assistant" {
                        Button { store.regenerate() } label: {
                            Label("重新生成", systemImage: "arrow.clockwise").font(.footnote).foregroundColor(Theme.sub)
                        }
                    }
                    Color.clear.frame(height: 1).id("bottom")
                }
                .padding(.horizontal, 18).padding(.bottom, 10)
            }
            .scrollDismissesKeyboard(.interactively)
            .onChange(of: c.messages.last?.content) { _ in proxy.scrollTo("bottom", anchor: .bottom) }
            .onChange(of: c.messages.count) { _ in proxy.scrollTo("bottom", anchor: .bottom) }
        }
    }

    private func toggleChip(_ icon: String, _ title: String, on: Bool, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon).font(.system(size: 15))
                Text(title).font(.system(size: 15))
            }
            .foregroundColor(Theme.text)
            .padding(.horizontal, 14).padding(.vertical, 10)
            .background(Capsule().fill(on ? Theme.card2 : Color.clear))
        }
    }

    private var canSend: Bool { !input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    private var inputCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            TextField("说点什么…", text: $input, axis: .vertical)
                .lineLimit(1...5)
                .focused($focused)
                .font(.system(size: 18))
                .foregroundColor(Theme.text)
                .padding(.horizontal, 12).padding(.top, 10)
            HStack(spacing: 2) {
                toggleChip(mode == .chat ? "sparkles" : "chevron.left.forwardslash.chevron.right", mode.rawValue, on: true) {
                    modeRaw = (mode == .chat ? Mode.code : Mode.chat).rawValue
                }
                toggleChip("brain", "深度思考", on: store.deep) { store.deep.toggle() }
                toggleChip("globe", "联网", on: store.web) { store.web.toggle() }
                Spacer()
                Button {
                    if store.isStreaming { store.stop() }
                    else if canSend { let t = input; input = ""; focused = false; store.send(t) }
                } label: {
                    Image(systemName: store.isStreaming ? "stop.fill" : "arrow.up")
                        .font(.system(size: 20, weight: .bold)).foregroundColor(.white)
                        .frame(width: 48, height: 48)
                        .background(Circle().fill(store.isStreaming || canSend ? Theme.dark : Color(white: 0.6)))
                }
            }
        }
        .padding(10)
        .background(RoundedRectangle(cornerRadius: 32).fill(Color.white).shadow(color: .black.opacity(0.12), radius: 14, y: 4))
        .padding(.horizontal, 14)
    }
}

struct MessageRow: View {
    let message: ChatMessage
    var streaming = false
    @State private var copied = false

    var body: some View {
        if message.role == "user" {
            HStack {
                Spacer(minLength: 60)
                Text(message.content)
                    .foregroundColor(Theme.text)
                    .padding(.horizontal, 18).padding(.vertical, 12)
                    .background(RoundedRectangle(cornerRadius: 24).fill(Theme.card))
                    .textSelection(.enabled)
            }
        } else {
            let shown = stripThink(message.content)
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 8) {
                    Image(systemName: "asterisk").font(.system(size: 16, weight: .heavy))
                    Text("Nova").font(.system(size: 22, weight: .bold, design: .serif))
                }
                .foregroundColor(Theme.text)
                if shown.isEmpty {
                    HStack(spacing: 8) { ProgressView(); Text("思考中…").font(.footnote).foregroundColor(Theme.sub) }
                } else {
                    ForEach(parseSegments(shown)) { seg in
                        switch seg {
                        case .text(_, let t):
                            Text((try? AttributedString(markdown: t, options: .init(interpretedSyntax: .inlineOnlyPreservingWhitespace))) ?? AttributedString(t))
                                .font(.system(size: 17)).lineSpacing(6)
                                .foregroundColor(Theme.text)
                                .textSelection(.enabled)
                        case .code(_, let lang, let code):
                            CodeBlock(lang: lang, code: code)
                        }
                    }
                    if !streaming {
                        Button {
                            UIPasteboard.general.string = shown
                            copied = true
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { copied = false }
                        } label: {
                            Label(copied ? "已复制" : "复制", systemImage: copied ? "checkmark" : "doc.on.doc")
                                .font(.system(size: 14)).foregroundColor(Theme.sub)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

struct CodeBlock: View {
    let lang: String
    let code: String
    @State private var copied = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(lang.isEmpty ? "code" : lang).font(.caption).foregroundColor(.white.opacity(0.6))
                Spacer()
                Button {
                    UIPasteboard.general.string = code
                    copied = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { copied = false }
                } label: {
                    Label(copied ? "已复制" : "复制", systemImage: copied ? "checkmark" : "doc.on.doc")
                        .font(.caption).foregroundColor(.white.opacity(0.6))
                }
            }
            .padding(.horizontal, 12).padding(.vertical, 8)
            .background(Theme.codeHead)
            ScrollView(.horizontal, showsIndicators: false) {
                Text(code).font(.system(size: 13, design: .monospaced))
                    .foregroundColor(Theme.codeText)
                    .textSelection(.enabled)
                    .padding(12)
            }
            .background(Theme.codeBg)
        }
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}
