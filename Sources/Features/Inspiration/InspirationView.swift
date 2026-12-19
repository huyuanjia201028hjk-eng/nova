import SwiftUI

/// 灵感/推荐问题列表，点击后回填到聊天输入。
struct InspirationView: View {
    @EnvironmentObject private var viewModel: ChatViewModel

    private let groups: [(String, [(String, String)])] = [
        ("写代码", [
            ("用 SwiftUI 写一个待办清单页面", "用 SwiftUI 写一个待办清单页面，带添加、完成、删除功能，给出完整代码"),
            ("写一个网页版计算器", "写一个单文件 HTML 网页计算器，界面好看，给出完整代码"),
            ("解释这段报错怎么修", "我会贴一段报错信息给你，请你帮我定位原因并给出修复方法。请先告诉我你需要哪些信息。"),
            ("帮我优化代码性能", "我会贴一段代码，请你找出性能问题并给出优化后的版本，并解释改了什么。")
        ]),
        ("写作", [
            ("写一封得体的请假邮件", "帮我写一封得体简洁的请假邮件，我会告诉你原因和时间，请先问我。"),
            ("润色一段文字", "我会发一段文字，请帮我润色，保持原意，更通顺自然。"),
            ("起 10 个公众号标题", "我要写一篇文章，请你先问我主题，然后给我 10 个吸引人的标题。")
        ]),
        ("学习", [
            ("用大白话讲讲什么是 API", "用大白话和生活中的例子给我讲讲什么是 API"),
            ("帮我做一份 7 天学习计划", "我想学一项新技能，请先问我想学什么和每天有多少时间，然后做一份 7 天计划。"),
            ("出 5 道英语练习题", "给我出 5 道中等难度的英语选择题，我做完你来批改并讲解。")
        ]),
        ("生活", [
            ("今晚吃什么", "帮我想想今晚吃什么，先问我口味和家里有的食材。"),
            ("周末去哪儿玩", "帮我规划一个轻松的周末半日游，先问我所在城市和预算。")
        ])
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    ForEach(groups, id: \.0) { group in
                        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                            Text(group.0)
                                .font(.headline)
                            ForEach(group.1, id: \.0) { item in
                                Button {
                                    viewModel.inputText = item.1
                                } label: {
                                    HStack {
                                        Text(item.0)
                                        Spacer()
                                        Image(systemName: "arrow.up.right")
                                            .font(.footnote)
                                            .foregroundColor(.secondary)
                                    }
                                    .padding(Theme.Spacing.md)
                                    .background(RoundedRectangle(cornerRadius: Theme.Radius.md)
                                        .fill(Color.secondary.opacity(0.12)))
                                }
                            }
                        }
                    }
                }
                .padding(Theme.Spacing.md)
            }
            .navigationTitle("灵感")
        }
    }
}
