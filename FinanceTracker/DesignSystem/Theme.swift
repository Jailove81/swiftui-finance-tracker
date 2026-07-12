import SwiftUI

enum Theme {
    enum Palette {
        static let accent = Color(hex: "#4E8CFF")
        static let positive = Color.green
        static let negative = Color.red
    }
    enum Spacing {
        static let s: CGFloat = 8
        static let m: CGFloat = 16
        static let l: CGFloat = 24
    }
    enum Radius {
        static let card: CGFloat = 16
    }
}

extension Color {
    /// Creates a color from a `#RRGGBB` hex string, falling back to the accent color.
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        var value: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&value)
        let r, g, b: UInt64
        if cleaned.count == 6 {
            (r, g, b) = (value >> 16 & 0xFF, value >> 8 & 0xFF, value & 0xFF)
        } else {
            (r, g, b) = (78, 140, 255)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: 1
        )
    }
}
