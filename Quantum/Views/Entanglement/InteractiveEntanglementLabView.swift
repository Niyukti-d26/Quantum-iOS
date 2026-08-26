import SwiftUI

/// Stage 3: Interactive 2-Qubit Entanglement Laboratory demonstrating "Change One -> Affects Other"
public struct InteractiveEntanglementLabView: View {
    @StateObject private var simulator = EntanglementSimulator()
    public var onProceedToQuiz: () -> Void

    public init(onProceedToQuiz: @escaping () -> Void) {
        self.onProceedToQuiz = onProceedToQuiz
    }

    public var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 18) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 8) {
                            Text("PHASE 3: INTERACTIVE 3D ENTANGLEMENT LAB")
                                .font(.system(size: 11, weight: .bold, design: .monospaced))
                                .foregroundColor(.quantumCyan)

                            if simulator.currentState.isEntangled {
                                Text("ENTANGLED")
                                    .font(.system(size: 9, weight: .bold))
                                    .foregroundColor(.black)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(Capsule().fill(Color.quantumCyan))
                            }
                        }

                        Text("Change One Qubit → Watch the Other React Instantly")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                    }

                    Spacer()

                    Button(action: {
                        HapticFeedback.success()
                        onProceedToQuiz()
                    }) {
                        HStack(spacing: 6) {
                            Text("Ready for Quiz?")
                            Image(systemName: "questionmark.circle.fill")
                        }
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.black)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(Color.quantumCyan))
                    }
                    .buttonStyle(ScaleButtonStyle())
                }
                .padding(.horizontal, 24)
                .padding(.top, 12)

                // Dual 3D Metal Bloch Spheres with Quantum Tether
                DualBlochSphereMetalView(
                    state: simulator.currentState,
                    isTetherFlaring: simulator.isTetherFlaring,
                    height: 290
                )
                .padding(.horizontal, 24)

                // 2-Column Dashboard Layout
                HStack(alignment: .top, spacing: 18) {
                    // Left Column: Live Formula & AI Explanation Card
                    VStack(spacing: 14) {
                        // Joint State Formula Box
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Image(systemName: "function").foregroundColor(.quantumCyan)
                                Text("Joint Two-Qubit State |ψ⟩")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(.white.opacity(0.8))
                                Spacer()
                                Text("Concurrence: \(simulator.currentState.entanglementPercentage)%")
                                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                                    .foregroundColor(.quantumPurple)
                            }

                            Text(simulator.currentState.diracFormula)
                                .font(.system(size: 16, weight: .bold, design: .monospaced))
                                .foregroundColor(.quantumCyan)
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                        }
                        .quantumCard(glowColor: .quantumCyan, cornerRadius: 14, padding: 14)

                        // Live AI Explanation & Action Feedback
                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: "sparkles")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.quantumPurple)

                            VStack(alignment: .leading, spacing: 4) {
                                Text("Live Quantum Dynamics")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(.quantumPurple)

                                Text(simulator.lastActionDescription)
                                    .font(.system(size: 13, weight: .regular))
                                    .foregroundColor(.white.opacity(0.95))
                                    .lineSpacing(3)
                            }
                        }
                        .quantumCard(glowColor: .quantumPurple, cornerRadius: 14, padding: 14)

                        // 4 Bell States Quick Palette
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Prepare Specific Bell States")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.white.opacity(0.8))

                            HStack(spacing: 8) {
                                BellStateButton(title: "|Φ⁺⟩", subtitle: "(|00⟩+|11⟩)/√2") {
                                    simulator.setBellState(.bellPhiPlus, name: "|Φ⁺⟩")
                                }
                                BellStateButton(title: "|Φ⁻⟩", subtitle: "(|00⟩-|11⟩)/√2") {
                                    simulator.setBellState(.bellPhiMinus, name: "|Φ⁻⟩")
                                }
                                BellStateButton(title: "|Ψ⁺⟩", subtitle: "(|01⟩+|10⟩)/√2") {
                                    simulator.setBellState(.bellPsiPlus, name: "|Ψ⁺⟩")
                                }
                                BellStateButton(title: "|Ψ⁻⟩", subtitle: "(|01⟩-|10⟩)/√2") {
                                    simulator.setBellState(.bellPsiMinus, name: "|Ψ⁻⟩")
                                }
                            }
                        }
                        .quantumCard(glowColor: .quantumCyan, cornerRadius: 14, padding: 12)
                    }
                    .frame(maxWidth: .infinity)

                    // Right Column: Controls for Alice and Bob + Correlated Measurement
                    VStack(spacing: 14) {
                        // Qubit A (Alice) Controls: Change One!
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Circle().fill(Color.quantumCyan).frame(width: 8, height: 8)
                                Text("Act on Qubit A (Alice) → Affects Joint State")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(.quantumCyan)
                            }

                            HStack(spacing: 8) {
                                GateActionButton(label: "X_A", title: "Bit Flip A") {
                                    simulator.applyXA()
                                }
                                GateActionButton(label: "Z_A", title: "Phase Flip A") {
                                    simulator.applyZA()
                                }
                                GateActionButton(label: "H_A", title: "Hadamard A") {
                                    simulator.applyHA()
                                }
                            }
                        }
                        .quantumCard(glowColor: .quantumCyan, cornerRadius: 14, padding: 12)

                        // Qubit B (Bob) Controls: Change Bob!
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Circle().fill(Color.quantumPurple).frame(width: 8, height: 8)
                                Text("Act on Qubit B (Bob) → Affects Joint State")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(.quantumPurple)
                            }

                            HStack(spacing: 8) {
                                GateActionButton(label: "X_B", title: "Bit Flip B") {
                                    simulator.applyXB()
                                }
                                GateActionButton(label: "Z_B", title: "Phase Flip B") {
                                    simulator.applyZB()
                                }
                                GateActionButton(label: "CNOT", title: "Entangle (A→B)") {
                                    simulator.applyCNOT()
                                }
                            }
                        }
                        .quantumCard(glowColor: .quantumPurple, cornerRadius: 14, padding: 12)

                        // Correlated Measurement Trigger Box
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Perform Instantaneous Correlated Measurement")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.white.opacity(0.85))

                            HStack(spacing: 8) {
                                // Measure Alice
                                Button(action: {
                                    HapticFeedback.heavyImpact()
                                    simulator.measureQubitA()
                                }) {
                                    VStack(spacing: 2) {
                                        Image(systemName: "scope")
                                            .font(.system(size: 13, weight: .bold))
                                        Text("Measure Alice (A)")
                                            .font(.system(size: 11, weight: .bold))
                                    }
                                    .foregroundColor(.black)
                                    .frame(maxWidth: .infinity, minHeight: 44)
                                    .background(Color.quantumCyan)
                                    .cornerRadius(10)
                                }
                                .buttonStyle(ScaleButtonStyle())

                                // Measure Bob
                                Button(action: {
                                    HapticFeedback.heavyImpact()
                                    simulator.measureQubitB()
                                }) {
                                    VStack(spacing: 2) {
                                        Image(systemName: "scope")
                                            .font(.system(size: 13, weight: .bold))
                                        Text("Measure Bob (B)")
                                            .font(.system(size: 11, weight: .bold))
                                    }
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity, minHeight: 44)
                                    .background(
                                        LinearGradient(
                                            colors: [Color.quantumPink, Color.quantumPurple],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .cornerRadius(10)
                                }
                                .buttonStyle(ScaleButtonStyle())

                                // Reset Button
                                Button(action: {
                                    simulator.resetToBellPair()
                                }) {
                                    VStack(spacing: 2) {
                                        Image(systemName: "arrow.counterclockwise")
                                            .font(.system(size: 13, weight: .bold))
                                        Text("Reset |Φ⁺⟩")
                                            .font(.system(size: 11, weight: .semibold))
                                    }
                                    .foregroundColor(.white.opacity(0.9))
                                    .frame(minWidth: 80, minHeight: 44)
                                    .background(Color(red: 0.12, green: 0.16, blue: 0.28))
                                    .cornerRadius(10)
                                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.white.opacity(0.2), lineWidth: 1))
                                }
                                .buttonStyle(ScaleButtonStyle())
                            }
                        }
                        .quantumCard(glowColor: .quantumPink, cornerRadius: 14, padding: 12)
                    }
                    .frame(maxWidth: .infinity)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
        }
    }
}

private struct GateActionButton: View {
    let label: String
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: {
            HapticFeedback.mediumImpact()
            action()
        }) {
            VStack(spacing: 2) {
                Text(label)
                    .font(.system(size: 14, weight: .bold, design: .monospaced))
                    .foregroundColor(.white)
                Text(title)
                    .font(.system(size: 9))
                    .foregroundColor(.white.opacity(0.65))
            }
            .frame(maxWidth: .infinity, minHeight: 42)
            .background(RoundedRectangle(cornerRadius: 10).fill(Color.white.opacity(0.08)))
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.white.opacity(0.15), lineWidth: 1))
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

private struct BellStateButton: View {
    let title: String
    let subtitle: String
    let action: () -> Void

    var body: some View {
        Button(action: {
            HapticFeedback.mediumImpact()
            action()
        }) {
            VStack(spacing: 1) {
                Text(title)
                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                    .foregroundColor(.quantumCyan)
                Text(subtitle)
                    .font(.system(size: 7))
                    .foregroundColor(.white.opacity(0.5))
            }
            .frame(maxWidth: .infinity, minHeight: 34)
            .background(RoundedRectangle(cornerRadius: 8).fill(Color.white.opacity(0.06)))
        }
        .buttonStyle(ScaleButtonStyle())
    }
}
