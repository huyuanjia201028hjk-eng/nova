import SwiftUI

/// 灵感/推荐问题列表，点击后回填到聊天输入。
struct InspirationView: View {
    @EnvironmentObject private var viewModel: ChatViewModel

    private let prompts: [String] = [
        "帮我梳理一份高中学习计划",
        "用通俗的话解释一个技术概念",
        "写一段 SwiftUI 登录界面代码",
        "帮我润色一段自我介绍",
        "推荐周末可以做的小事",
        "把一段话改得更有礼貌"
    ]

    var body: some View {
        NavigationStack {
            List(prompts, id: \.self) { prompt in
                Button {
                    viewModel.inputText = prompt
                } label: {
                    Text(prompt)
                }
            }
            .navigationTitle("灵感")
        }
    }
}
