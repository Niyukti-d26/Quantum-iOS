import SwiftUI

#if canImport(UIKit)
import UIKit
#endif

/// Cross-platform safe Haptic Feedback generator for macOS and iPadOS/iOS
public struct HapticFeedback {
    public static func light() {
        #if os(iOS)
        let impact = UIImpactFeedbackGenerator(style: .light)
        impact.impactOccurred()
        #endif
    }

    public static func medium() {
        #if os(iOS)
        let impact = UIImpactFeedbackGenerator(style: .medium)
        impact.impactOccurred()
        #endif
    }

    public static func heavy() {
        #if os(iOS)
        let impact = UIImpactFeedbackGenerator(style: .heavy)
        impact.impactOccurred()
        #endif
    }

    public static func mediumImpact() {
        medium()
    }

    public static func heavyImpact() {
        heavy()
    }

    public static func success() {
        #if os(iOS)
        let notify = UINotificationFeedbackGenerator()
        notify.notificationOccurred(.success)
        #endif
    }
}
