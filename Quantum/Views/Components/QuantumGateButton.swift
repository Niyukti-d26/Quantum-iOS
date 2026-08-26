import SwiftUI

/// Glowing interactive Quantum Gate button
public struct QuantumGateButton: View {
    public let gate: QuantumGate
    public var isHighlighted: Bool = false
    public let action: () -> Void

    public init(gate: QuantumGate, isHighlighted: Bool = false, action: @escaping () -> Void) {
        self.gate = gate
        self.isHighlighted = isHighlighted
        self.action = action
    }

    public var body: some View {
        Button(action: {
            HapticFeedback.mediumImpact()
            action()
        }) {
            VStack(spacing: 4) {
                Text(gate.symbol)
                    .font(.system(size: 24, weight: .bold, design: .monospaced))
                    .foregroundColor(.white)

                Text(gate.name)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(Color.white.opacity(0.7))
                    .lineLimit(1)
            }
            .frame(minWidth: 64, minHeight: 64)
            .padding(.horizontal, 10)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                isHighlighted ? Color.quantumCyan.opacity(0.35) : Color(red: 0.10, green: 0.14, blue: 0.25).opacity(0.9),
                                isHighlighted ? Color.quantumPurple.opacity(0.35) : Color(red: 0.05, green: 0.08, blue: 0.16).opacity(0.95)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(
                        isHighlighted ? Color.quantumCyan : Color.quantumCyan.opacity(0.3),
                        lineWidth: isHighlighted ? 2.5 : 1.2
                    )
            )
            .shadow(
                color: isHighlighted ? Color.quantumCyan.opacity(0.5) : Color.black.opacity(0.3),
                radius: isHighlighted ? 8 : 4,
                x: 0,
                y: 2
            )
            .scaleEffect(isHighlighted ? 1.05 : 1.0)
            .animation(.easeInOut(duration: 0.2), value: isHighlighted)
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

/// Subtle bounce button style on press
public struct ScaleButtonStyle: ButtonStyle {
    public init() {}
    
    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.93 : 1.0)
            .opacity(configuration.isPressed ? 0.85 : 1.0)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}
