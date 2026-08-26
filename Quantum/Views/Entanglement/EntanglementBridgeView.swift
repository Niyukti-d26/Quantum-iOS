import SwiftUI

/// Stage 2: Translating the layman story into formal 2-qubit quantum mechanics & Bell states
public struct EntanglementBridgeView: View {
    public var onProceedToLab: () -> Void

    public init(onProceedToLab: @escaping () -> Void) {
        self.onProceedToLab = onProceedToLab
    }

    public var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 22) {
                // Header
                HStack(spacing: 8) {
                    Image(systemName: "atom")
                        .foregroundColor(.quantumPurple)
                    Text("PHASE 2: BRIDGING STORY TO QUANTUM MATH")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundColor(.quantumPurple)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(Capsule().fill(Color.quantumPurple.opacity(0.15)))
                .padding(.top, 10)

                VStack(spacing: 4) {
                    Text("From Crystals to Qubits")
                        .font(.system(size: 26, weight: .bold))
                        .foregroundColor(.white)

                    Text("The Mathematical Physics of the Bell State")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white.opacity(0.7))
                }

                // Translation Table Card
                VStack(alignment: .leading, spacing: 14) {
                    Text("The Story vs. The Quantum Math")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)

                    VStack(spacing: 8) {
                        BridgeRow(story: "Crystal in Earth's Lab", math: "Qubit A (Alice's Qubit)")
                        BridgeRow(story: "Crystal on Distant Starship", math: "Qubit B (Bob's Qubit)")
                        BridgeRow(story: "Shimmering Blue or Gold", math: "Superposition of |0⟩ and |1⟩")
                        BridgeRow(story: "The Shared Cosmic Link", math: "Entangled Bell State |Φ⁺⟩")
                    }
                }
                .quantumCard(glowColor: .quantumCyan, cornerRadius: 18, padding: 18)

                // Bell State Equation Breakdown Card
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        Image(systemName: "function")
                            .foregroundColor(.quantumPurple)
                        Text("The Maximally Entangled Bell State")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                    }

                    // Equation Hero Box
                    VStack(spacing: 6) {
                        Text("|Φ⁺⟩ = \\frac{|00⟩ + |11⟩}{\\sqrt{2}}")
                            .font(.system(size: 20, weight: .bold, design: .monospaced))
                            .foregroundColor(.quantumCyan)

                        Text("Equal amplitude (1/√2) for |00⟩ and |11⟩. Zero amplitude for |01⟩ and |10⟩!")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.white.opacity(0.75))
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity)
                    .background(RoundedRectangle(cornerRadius: 12).fill(Color.black.opacity(0.4)))
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.quantumCyan.opacity(0.3), lineWidth: 1))

                    Text("Notice what this equation says:\n• If you find Qubit A is **0**, Qubit B **MUST be 0** (from |00⟩).\n• If you find Qubit A is **1**, Qubit B **MUST be 1** (from |11⟩).\n• There is zero chance of finding mismatched states |01⟩ or |10⟩.")
                        .font(.system(size: 13, weight: .regular))
                        .foregroundColor(.white.opacity(0.9))
                        .lineSpacing(3)
                }
                .quantumCard(glowColor: .quantumPurple, cornerRadius: 18, padding: 18)

                // How Bell Pairs are Created Card
                VStack(alignment: .leading, spacing: 14) {
                    Text("How to Create Entanglement in a Circuit")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)

                    HStack(spacing: 16) {
                        CircuitStepBox(step: "1", title: "Start Ground", desc: "Initialize |00⟩")
                        Image(systemName: "arrow.right").foregroundColor(.quantumCyan)
                        CircuitStepBox(step: "2", title: "Hadamard on A", desc: "Creates (|00⟩+|10⟩)/√2")
                        Image(systemName: "arrow.right").foregroundColor(.quantumCyan)
                        CircuitStepBox(step: "3", title: "CNOT (A → B)", desc: "Entangles into |Φ⁺⟩")
                    }
                    .frame(maxWidth: .infinity)
                }
                .quantumCard(glowColor: .quantumCyan, cornerRadius: 18, padding: 18)

                // Proceed to Lab Button
                Button(action: {
                    HapticFeedback.success()
                    onProceedToLab()
                }) {
                    HStack(spacing: 8) {
                        Text("Launch Interactive Entanglement Lab")
                        Image(systemName: "play.circle.fill")
                    }
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.black)
                    .padding(.horizontal, 28)
                    .padding(.vertical, 14)
                    .background(Capsule().fill(Color.quantumCyan))
                    .shadow(color: Color.quantumCyan.opacity(0.5), radius: 10)
                }
                .buttonStyle(ScaleButtonStyle())
                .padding(.bottom, 24)
            }
            .padding(.horizontal, 24)
        }
    }
}

private struct BridgeRow: View {
    let story: String
    let math: String

    var body: some View {
        HStack {
            HStack(spacing: 6) {
                Circle().fill(Color.orange).frame(width: 6, height: 6)
                Text(story)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.white.opacity(0.85))
            }
            Spacer()
            Image(systemName: "arrow.right")
                .font(.system(size: 11))
                .foregroundColor(.white.opacity(0.4))
            Spacer()
            HStack(spacing: 6) {
                Circle().fill(Color.quantumCyan).frame(width: 6, height: 6)
                Text(math)
                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                    .foregroundColor(.quantumCyan)
            }
        }
        .padding(.vertical, 4)
    }
}

private struct CircuitStepBox: View {
    let step: String
    let title: String
    let desc: String

    var body: some View {
        VStack(spacing: 4) {
            Text(step)
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(.black)
                .frame(width: 18, height: 18)
                .background(Circle().fill(Color.quantumCyan))

            Text(title)
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(.white)

            Text(desc)
                .font(.system(size: 9))
                .foregroundColor(.white.opacity(0.6))
                .multilineTextAlignment(.center)
        }
        .padding(8)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 10).fill(Color.white.opacity(0.05)))
    }
}
