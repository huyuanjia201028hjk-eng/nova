import SwiftUI

/// 拟人角色状态：随对话心情变化。
enum GirlMood: Equatable {
    case idle, thinking, speaking, happy
}

/// 角色动画视图：用简单形状 + 透明度/位移模拟表情与动作，不依赖图片资源。
struct Girl: View {
    var mood: GirlMood = .idle
    @State private var bob = false

    var body: some View {
        ZStack {
            Circle()
                .fill(.linearGradient(colors: [.pink.opacity(0.35), .purple.opacity(0.35)],
                                      startPoint: .top, endPoint: .bottom))
                .frame(width: 120, height: 120)

            // 眼睛
            HStack(spacing: 24) {
                eye
                eye
            }
            // 嘴
            mouth
                .offset(y: 34)
        }
        .offset(y: bob ? -6 : 0)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) {
                bob = true
            }
        }
    }

    private var eye: some View {
        Circle()
            .frame(width: 12, height: 12)
            .foregroundColor(.primary)
            .opacity(mood == .speaking ? 0.9 : 0.7)
    }

    @ViewBuilder
    private var mouth: some View {
        switch mood {
        case .happy:
            Capsule().frame(width: 26, height: 10).foregroundColor(.pink)
        case .speaking:
            Circle().frame(width: 12, height: 12).foregroundColor(.pink.opacity(0.8))
        case .thinking:
            Capsule().frame(width: 18, height: 6).foregroundColor(.secondary)
        case .idle:
            Capsule().frame(width: 16, height: 5).foregroundColor(.secondary)
        }
    }
}
