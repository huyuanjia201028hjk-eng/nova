import SwiftUI

enum GirlAction: String, CaseIterable {
    case wave, dance, spin, face, heart, sing, nod, wink, sleep

    var duration: Double {
        switch self {
        case .wave: return 3
        case .dance: return 5
        case .spin: return 3.2
        case .face: return 3.5
        case .heart: return 3.5
        case .sing: return 5
        case .nod: return 2.5
        case .wink: return 2
        case .sleep: return 5
        }
    }

    var keywords: [String] {
        switch self {
        case .wave: return ["挥手", "招手", "打招呼", "挥挥手"]
        case .dance: return ["跳舞", "跳个舞", "舞蹈", "扭一扭", "跳一段"]
        case .spin: return ["转圈", "转个圈", "转一圈", "旋转"]
        case .face: return ["鬼脸"]
        case .heart: return ["比心", "爱心", "比个心"]
        case .sing: return ["唱歌", "唱首歌", "哼歌", "唱一首", "唱个歌"]
        case .nod: return ["点头", "点点头"]
        case .wink: return ["眨眼", "抛媚眼", "wink"]
        case .sleep: return ["睡觉", "晚安", "睡一觉"]
        }
    }

    var say: String {
        switch self {
        case .wave: return "嗨～你好呀！"
        case .dance: return "看我跳一段～"
        case .spin: return "转圈圈～"
        case .face: return "看好啦，我把鼻子皱起来啦"
        case .heart: return "比个心给你～"
        case .sing: return "啦啦啦～"
        case .nod: return "嗯嗯，明白啦"
        case .wink: return "给你抛个媚眼～"
        case .sleep: return "晚安，Zzz…"
        }
    }

    var reply: String {
        switch self {
        case .wave: return "嗨～我在这儿！"
        case .dance: return "好嘞，给你跳一段！"
        case .spin: return "转起来啦！"
        case .face: return "略略略～看好啦！"
        case .heart: return "比心～送你一颗小爱心！"
        case .sing: return "那我来哼一段～"
        case .nod: return "嗯嗯，收到！"
        case .wink: return "眨眨眼～"
        case .sleep: return "晚安～我先睡啦，Zzz…"
        }
    }

    static func match(_ text: String) -> GirlAction? {
        let t = text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard t.count <= 16 else { return nil }
        return allCases.first { a in a.keywords.contains { t.contains($0) } }
    }

    static func blocked(_ text: String) -> Bool {
        let t = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard t.count <= 24 else { return false }
        return ["脱衣", "脱光", "裸体", "裸照", "涉黄", "性感", "内衣", "露点"].contains { t.contains($0) }
    }
}

enum EyeKind { case open, closed, wink, cross, winkCross }

struct Pose {
    var bob: CGFloat = 0
    var headBob: CGFloat = 0
    var tilt: Double = 0
    var spin: Double = 0
    var leftArm: Double = 8
    var rightArm: Double = 8
    var eyes: EyeKind = .open
    var mouth: CGFloat = 0
    var tongue = false
    var heart = false
    var heartChest = false
    var notes = false
    var zzz = false
    var blush: CGFloat = 0.5
}

func makePose(action: GirlAction?, t: Double, idle: Double) -> Pose {
    var p = Pose()
    let blinkPhase = idle.truncatingRemainder(dividingBy: 3.6)
    p.eyes = blinkPhase > 3.45 ? .closed : .open
    p.bob = CGFloat(sin(idle * 2) * 2.5)
    p.leftArm = 8 + sin(idle * 2) * 2
    p.rightArm = 8 + sin(idle * 2 + 1) * 2
    guard let a = action, t >= 0, t < a.duration else { return p }
    switch a {
    case .wave:
        p.rightArm = 150 + sin(t * 11) * 22
        p.mouth = 0.3
        p.tilt = sin(t * 3) * 3
    case .dance:
        let w = t * 6.5
        p.bob = -CGFloat(abs(sin(w))) * 9
        p.tilt = sin(w / 2) * 9
        p.leftArm = 120 + sin(w) * 45
        p.rightArm = 120 + sin(w + Double.pi) * 45
        p.mouth = 0.5
        p.notes = true
    case .spin:
        let k = min(t / (a.duration - 0.4), 1)
        let e = k * k * (3 - 2 * k)
        p.spin = e * 720
        p.leftArm = 45
        p.rightArm = 45
        p.mouth = 0.4
        p.bob = -CGFloat(sin(k * Double.pi)) * 6
    case .face:
        p.eyes = (Int(t * 3) % 2 == 0) ? .cross : .winkCross
        p.tongue = true
        p.mouth = 0.5
        p.tilt = sin(t * 8) * 6
        p.blush = 0.8
    case .heart:
        p.leftArm = -95
        p.rightArm = -95
        p.heartChest = true
        p.blush = 0.9
        p.eyes = .closed
    case .sing:
        p.mouth = CGFloat(abs(sin(t * 7))) * 0.9 + 0.1
        p.notes = true
        p.tilt = sin(t * 2) * 6
        p.rightArm = 100 + sin(t * 4) * 15
        p.eyes = .closed
    case .nod:
        p.headBob = CGFloat(abs(sin(t * 7))) * 10
        p.blush = 0.7
    case .wink:
        p.eyes = (t > 0.25 && t < 1.5) ? .wink : .open
        p.heart = t > 0.8
        p.blush = 0.9
    case .sleep:
        p.eyes = .closed
        p.tilt = 10
        p.zzz = true
        p.mouth = 0.15
        p.headBob = 6
    }
    return p
}

struct GirlView: View {
    @EnvironmentObject var store: Store
    var size: CGFloat

    private let skin = Color(red: 1.0, green: 0.87, blue: 0.78)
    private let hair = Color(red: 0.45, green: 0.27, blue: 0.18)
    private let dark = Color(white: 0.13)

    var body: some View {
        TimelineView(.animation) { ctx in
            let t = ctx.date.timeIntervalSince(store.girlStart)
            let p = makePose(action: store.girlAction, t: t, idle: ctx.date.timeIntervalSinceReferenceDate)
            scene(p, t)
        }
        .frame(width: size, height: size)
        .contentShape(Circle())
        .onTapGesture { store.perform(GirlAction.allCases.randomElement() ?? .wave) }
    }

    private func scene(_ p: Pose, _ t: Double) -> some View {
        let s = size
        return ZStack {
            Circle()
                .fill(LinearGradient(colors: [Color(red: 1, green: 0.95, blue: 0.93), Color(red: 0.93, green: 0.95, blue: 1)],
                                     startPoint: .topLeading, endPoint: .bottomTrailing))
                .overlay(Circle().stroke(Color.white, lineWidth: 2))
                .shadow(color: .black.opacity(0.12), radius: 14, y: 6)
            ZStack {
                bodyView(s)
                headView(p, s)
                armView(sign: -1, angle: p.leftArm, s)
                armView(sign: 1, angle: p.rightArm, s)
            }
            .offset(y: p.bob + s * 0.06)
            .rotation3DEffect(.degrees(p.spin), axis: (x: 0, y: 1, z: 0), perspective: 0.4)
            if p.heart {
                Image(systemName: "heart.fill").font(.system(size: s * 0.14)).foregroundColor(.pink)
                    .scaleEffect(1 + 0.15 * CGFloat(sin(t * 8)))
                    .offset(x: s * 0.3, y: -s * 0.28)
            }
            if p.heartChest {
                Image(systemName: "heart.fill").font(.system(size: s * 0.2)).foregroundColor(.red)
                    .scaleEffect(1 + 0.15 * CGFloat(sin(t * 8)))
                    .offset(y: s * 0.33)
            }
            if p.notes {
                ForEach(0..<2, id: \.self) { i in
                    let ph = (t * 0.5 + Double(i) * 0.5).truncatingRemainder(dividingBy: 1)
                    Image(systemName: "music.note").font(.system(size: s * 0.11)).foregroundColor(.purple.opacity(0.8))
                        .offset(x: (i == 0 ? -0.34 : 0.34) * s, y: -s * 0.2 - CGFloat(ph) * s * 0.2)
                        .opacity(1 - ph)
                }
            }
            if p.zzz {
                Text("Zzz").font(.system(size: s * 0.12, weight: .bold)).foregroundColor(.blue.opacity(0.6))
                    .offset(x: s * 0.3, y: -s * 0.28 + CGFloat(sin(t * 2)) * 3)
            }
        }
        .frame(width: s, height: s)
    }

    private func bodyView(_ s: CGFloat) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: s * 0.18).fill(Color.white)
                .overlay(RoundedRectangle(cornerRadius: s * 0.18).stroke(Color(white: 0.87), lineWidth: 1))
                .frame(width: s * 0.56, height: s * 0.4)
                .offset(y: s * 0.45)
            Capsule().fill(Color(red: 1, green: 0.7, blue: 0.75))
                .frame(width: s * 0.2, height: s * 0.05)
                .offset(y: s * 0.265)
        }
        .frame(width: s, height: s)
        .mask(Circle())
    }

    private func armView(sign: CGFloat, angle: Double, _ s: CGFloat) -> some View {
        let h = s * 0.3
        return VStack(spacing: 0) {
            Capsule().fill(Color.white)
                .overlay(Capsule().stroke(Color(white: 0.85), lineWidth: 1))
                .frame(width: s * 0.11, height: s * 0.2)
            Circle().fill(skin).frame(width: s * 0.1, height: s * 0.1)
        }
        .frame(width: s * 0.12, height: h, alignment: .top)
        .rotationEffect(.degrees(-Double(sign) * angle), anchor: .top)
        .offset(x: sign * s * 0.22, y: s * 0.3 + h / 2)
    }

    private func eyeView(left: Bool, kind: EyeKind, _ s: CGFloat) -> some View {
        var closed = false
        var cross = false
        switch kind {
        case .open: break
        case .closed: closed = true
        case .wink: closed = !left
        case .cross: cross = true
        case .winkCross:
            closed = !left
            cross = !closed
        }
        let dir: CGFloat = left ? 1 : -1
        return ZStack {
            if closed {
                Circle().trim(from: 0.6, to: 0.9)
                    .stroke(dark, style: StrokeStyle(lineWidth: s * 0.014, lineCap: .round))
                    .frame(width: s * 0.07, height: s * 0.07)
            } else {
                ZStack {
                    Ellipse().fill(dark).frame(width: s * 0.065, height: s * 0.09)
                    Circle().fill(Color.white).frame(width: s * 0.024, height: s * 0.024).offset(x: -s * 0.01, y: -s * 0.02)
                }
                .offset(x: cross ? dir * s * 0.022 : 0)
            }
        }
        .offset(x: (left ? -1 : 1) * s * 0.095, y: s * 0.02)
    }

    private func headView(_ p: Pose, _ s: CGFloat) -> some View {
        let mouthColor = Color(red: 0.55, green: 0.2, blue: 0.22)
        let pink = Color(red: 1, green: 0.55, blue: 0.62)
        return ZStack {
            ForEach([-1, 1], id: \.self) { sx in
                Capsule().fill(hair).frame(width: s * 0.15, height: s * 0.32)
                    .rotationEffect(.degrees(Double(sx) * -12 - p.tilt * 0.8), anchor: .top)
                    .offset(x: CGFloat(sx) * s * 0.27, y: s * 0.17)
            }
            Circle().fill(hair).frame(width: s * 0.54, height: s * 0.54).offset(y: -s * 0.01)
            Circle().trim(from: 0.5, to: 1)
                .stroke(dark, lineWidth: s * 0.026)
                .frame(width: s * 0.52, height: s * 0.52)
                .offset(y: s * 0.01)
            Circle().fill(skin).frame(width: s * 0.46, height: s * 0.46)
            Circle().trim(from: 0.5, to: 1).fill(hair)
                .frame(width: s * 0.48, height: s * 0.48)
                .scaleEffect(x: 1, y: 0.55, anchor: .top)
            ForEach([-1, 1], id: \.self) { sx in
                Capsule().fill(dark).frame(width: s * 0.075, height: s * 0.17)
                    .offset(x: CGFloat(sx) * s * 0.255, y: s * 0.01)
            }
            ZStack {
                Circle().fill(Color.white).frame(width: s * 0.2, height: s * 0.2).offset(x: -s * 0.1, y: -s * 0.335)
                Circle().fill(Color.white).frame(width: s * 0.2, height: s * 0.2).offset(x: s * 0.1, y: -s * 0.335)
                Circle().fill(Color.white).frame(width: s * 0.22, height: s * 0.22).offset(y: -s * 0.37)
                RoundedRectangle(cornerRadius: s * 0.03).fill(Color.white)
                    .frame(width: s * 0.44, height: s * 0.07).offset(y: -s * 0.235)
            }
            .shadow(color: .black.opacity(0.12), radius: 1.5)
            eyeView(left: true, kind: p.eyes, s)
            eyeView(left: false, kind: p.eyes, s)
            ForEach([-1, 1], id: \.self) { sx in
                Ellipse().fill(pink.opacity(Double(p.blush) * 0.6))
                    .frame(width: s * 0.08, height: s * 0.05)
                    .offset(x: CGFloat(sx) * s * 0.15, y: s * 0.09)
            }
            Circle().fill(Color(red: 0.95, green: 0.75, blue: 0.65)).frame(width: s * 0.018, height: s * 0.018).offset(y: s * 0.065)
            if p.mouth > 0.05 {
                Ellipse().fill(mouthColor)
                    .frame(width: s * 0.1, height: s * (0.03 + 0.07 * p.mouth))
                    .offset(y: s * 0.12)
            } else {
                Circle().trim(from: 0.12, to: 0.38)
                    .stroke(mouthColor, style: StrokeStyle(lineWidth: s * 0.014, lineCap: .round))
                    .frame(width: s * 0.1, height: s * 0.1)
                    .offset(y: s * 0.085)
            }
            if p.tongue {
                Capsule().fill(pink).frame(width: s * 0.05, height: s * 0.07).offset(y: s * 0.165)
            }
        }
        .rotationEffect(.degrees(p.tilt), anchor: .bottom)
        .offset(y: p.headBob)
    }
}
