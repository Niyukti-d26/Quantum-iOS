import SwiftUI

/// Visual AI Learning Assistant card featuring intuitive analogies (e.g. spinning coin)
public struct AIAnalogyCardView: View {
    public let concept: Concept
    @State private var isSpinning: Bool = false

    public init(concept: Concept) {
        self.concept = concept
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // AI Assistant Header
            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color.quantumCyan, Color.quantumPurple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 34, height: 34)

                    Image(systemName: "sparkles")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.black)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("AI Learning Assistant")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)

                    Text("Intuitive Metaphor & Visual Example")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.quantumCyan)
                }

                Spacer()
            }

            // Analogy Title & Body
            VStack(alignment: .leading, spacing: 10) {
                Text(concept.aiAnalogyTitle)
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(.white)

                Text(concept.aiAnalogyBody)
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(.white.opacity(0.9))
                    .lineSpacing(4)
            }

            // Interactive Metaphor Diagram (e.g. Spinning Coin for Superposition / Qubit)
            if concept.id == "superposition" || concept.id == "qubit" || concept.id == "measurement" {
                VStack(spacing: 12) {
                    HStack(spacing: 24) {
                        // Classical State
                        VStack(spacing: 6) {
                            ZStack {
                                Circle()
                                    .fill(Color(red: 0.15, green: 0.20, blue: 0.35))
                                    .frame(width: 54, height: 54)
                                    .overlay(Circle().stroke(Color.white.opacity(0.2), lineWidth: 1.5))

                                Text("H")
                                    .font(.system(size: 20, weight: .bold, design: .rounded))
                                    .foregroundColor(.white.opacity(0.8))
                            }

                            Text("Classical\nHeads OR Tails")
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundColor(.white.opacity(0.7))
                                .multilineTextAlignment(.center)
                        }

                        Image(systemName: "arrow.right")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.quantumCyan)

                        // Quantum State (Spinning Coin)
                        VStack(spacing: 6) {
                            ZStack {
                                Circle()
                                    .fill(
                                        LinearGradient(
                                            colors: [Color.quantumCyan, Color.quantumPurple],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .frame(width: 54, height: 54)
                                    .rotation3DEffect(
                                        .degrees(isSpinning ? 360 : 0),
                                        axis: (x: 0, y: 1, z: 0)
                                    )
                                    .shadow(color: Color.quantumCyan.opacity(0.5), radius: 8)

                                Text("|ψ⟩")
                                    .font(.system(size: 18, weight: .bold, design: .monospaced))
                                    .foregroundColor(.black)
                            }

                            Text("Quantum\n(|0⟩ + |1⟩)/√2")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(.quantumCyan)
                                .multilineTextAlignment(.center)
                        }
                    }
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity)
                    .background(RoundedRectangle(cornerRadius: 12).fill(Color.black.opacity(0.35)))
                    .onAppear {
                        withAnimation(.linear(duration: 2.0).repeatForever(autoreverses: false)) {
                            isSpinning = true
                        }
                    }
                }
            }
        }
        .quantumCard(glowColor: .quantumPurple, cornerRadius: 16, padding: 16)
    }
}
