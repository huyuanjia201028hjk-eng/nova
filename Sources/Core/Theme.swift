import SwiftUI

/// 全局配色与间距规范，界面统一引用这里的 token。
enum Theme {
    enum Spacing {
        static let xs: CGFloat = 6
        static let sm: CGFloat = 12
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
    }

    enum Radius {
        static let sm: CGFloat = 10
        static let md: CGFloat = 16
        static let lg: CGFloat = 22
    }

    static let accent = Color.purple
    static let secondaryAccent = Color.pink
}
