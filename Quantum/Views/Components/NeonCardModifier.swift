import SwiftUI

/// Reusable Glassmorphism & Neon Glow card styling for quantum dark aesthetic
public struct QuantumCardModifier: ViewModifier {
    var glowColor: Color
    var cornerRadius: CGFloat
    var padding: CGFloat

    public init(glowColor: Color = Color(red: 0.0, green: 0.85, blue: 1.0), cornerRadius: CGFloat = 16, padding: CGFloat = 16) {
        self.glowColor = glowColor
        self.cornerRadius = cornerRadius
        self.padding = padding
    }

    public func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.08, green: 0.11, blue: 0.20).opacity(0.85),
                                Color(red: 0.04, green: 0.06, blue: 0.13).opacity(0.92)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [
                                glowColor.opacity(0.6),
                                glowColor.opacity(0.1),
                                Color.white.opacity(0.05)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.2
                    )
            )
            .shadow(color: glowColor.opacity(0.12), radius: 10, x: 0, y: 4)
    }
}

public extension View {
    func quantumCard(glowColor: Color = Color(red: 0.0, green: 0.85, blue: 1.0), cornerRadius: CGFloat = 16, padding: CGFloat = 16) -> some View {
        self.modifier(QuantumCardModifier(glowColor: glowColor, cornerRadius: cornerRadius, padding: padding))
    }
}

/// Color Palette Extensions for Quantum App
public extension Color {
    static let quantumCyan = Color(red: 0.0, green: 0.94, blue: 1.0)
    static let quantumPurple = Color(red: 0.65, green: 0.35, blue: 1.0)
    static let quantumPink = Color(red: 0.95, green: 0.30, blue: 0.65)
    static let quantumBlue = Color(red: 0.15, green: 0.50, blue: 1.0)
    static let quantumGreen = Color(red: 0.20, green: 0.90, blue: 0.60)
    static let quantumDarkBg = Color(red: 0.03, green: 0.05, blue: 0.09)
    static let quantumSurface = Color(red: 0.07, green: 0.10, blue: 0.18)

    init(hex: String) {
        let hexClean = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hexClean).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hexClean.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 229, 255)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
