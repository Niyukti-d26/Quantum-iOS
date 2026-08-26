import SwiftUI

/// HUD overlay displaying the real-time mathematical quantum state and Bloch vector
public struct StateVectorHUDView: View {
    public let state: QuantumState

    public init(state: QuantumState) {
        self.state = state
    }

    private var vec: BlochVector { state.blochVector }

    public var body: some View {
        VStack(spacing: 8) {
            // Main Dirac State Formula
            HStack(spacing: 8) {
                Image(systemName: "function")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.quantumCyan)

                Text(state.simplifiedFormula)
                    .font(.system(size: 16, weight: .bold, design: .monospaced))
                    .foregroundColor(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)

                Spacer()

                // State Badge
                Text(stateBadgeTitle)
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(.black)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Capsule().fill(Color.quantumCyan))
            }

            Divider()
                .background(Color.white.opacity(0.15))

            // Coordinates & Angles
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Bloch Vector")
                        .font(.system(size: 9, weight: .medium))
                        .foregroundColor(.white.opacity(0.5))

                    Text("(\(formatVal(vec.x)), \(formatVal(vec.y)), \(formatVal(vec.z)))")
                        .font(.system(size: 12, weight: .semibold, design: .monospaced))
                        .foregroundColor(.white.opacity(0.9))
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    Text("Angles (θ, φ)")
                        .font(.system(size: 9, weight: .medium))
                        .foregroundColor(.white.opacity(0.5))

                    Text("θ: \(formatDeg(vec.theta))°, φ: \(formatDeg(vec.phi))°")
                        .font(.system(size: 12, weight: .semibold, design: .monospaced))
                        .foregroundColor(.quantumPurple)
                }
            }
        }
        .quantumCard(glowColor: .quantumCyan, cornerRadius: 14, padding: 12)
    }

    private func formatVal(_ val: Double) -> String {
        let rounded = abs(val) < 1e-4 ? 0.0 : val
        return String(format: "%.2f", rounded)
    }

    private func formatDeg(_ rad: Double) -> String {
        var deg = rad * 180.0 / Double.pi
        if deg < -179.9 { deg = 180.0 }
        return String(format: "%.0f", deg)
    }

    private var stateBadgeTitle: String {
        if state.isClose(to: .zero) { return "Ground |0⟩" }
        if state.isClose(to: .one) { return "Excited |1⟩" }
        if state.isClose(to: .plus) { return "Superposition |+⟩" }
        if state.isClose(to: .minus) { return "Superposition |-⟩" }
        if state.isClose(to: .plusI) { return "Phase |+i⟩" }
        if state.isClose(to: .minusI) { return "Phase |-i⟩" }
        return "Quantum State"
    }
}
