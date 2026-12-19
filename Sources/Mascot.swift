import SwiftUI

struct Mascot: View {
    @EnvironmentObject var store: Store
    var size: CGFloat = 150
    @State private var idx = 0
    private let tips = ["点我一下，我给你表演～", "喊我跳舞、转圈、做鬼脸、比心…", "今天想聊点什么？", "要不要我帮你写段代码？", "有问题尽管问我～"]

    var body: some View {
        VStack(spacing: -14) {
            GirlView(size: size)
            TimelineView(.periodic(from: .now, by: 0.4)) { ctx in
                let over: String? = ctx.date < store.sayUntil ? store.say : nil
                Text(over ?? tips[idx])
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(Theme.text)
                    .padding(.horizontal, 16).padding(.vertical, 8)
                    .background(Capsule().fill(Color.white).shadow(color: .black.opacity(0.1), radius: 6, y: 3))
            }
        }
        .task {
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 4_000_000_000)
                idx = (idx + 1) % tips.count
            }
        }
    }
}

struct FlowLayout: Layout {
    var spacing: CGFloat = 10

    struct Row { var indices: [Int] = []; var width: CGFloat = 0; var height: CGFloat = 0 }

    private func makeRows(_ width: CGFloat, _ subviews: Subviews) -> [Row] {
        var rows: [Row] = [Row()]
        for i in subviews.indices {
            let s = subviews[i].sizeThatFits(.unspecified)
            var r = rows[rows.count - 1]
            if !r.indices.isEmpty, r.width + spacing + s.width > width {
                rows.append(Row())
                r = Row()
            }
            r.width += (r.indices.isEmpty ? 0 : spacing) + s.width
            r.height = max(r.height, s.height)
            r.indices.append(i)
            rows[rows.count - 1] = r
        }
        return rows
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let w = proposal.width ?? 300
        let rows = makeRows(w, subviews)
        let h = rows.map { $0.height }.reduce(0, +) + spacing * CGFloat(max(rows.count - 1, 0))
        return CGSize(width: w, height: h)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let rows = makeRows(bounds.width, subviews)
        var y = bounds.minY
        for row in rows {
            var x = bounds.minX + (bounds.width - row.width) / 2
            for i in row.indices {
                let s = subviews[i].sizeThatFits(.unspecified)
                subviews[i].place(at: CGPoint(x: x, y: y), proposal: .unspecified)
                x += s.width + spacing
            }
            y += row.height + spacing
        }
    }
}
