import SwiftUI

/// Educational Theory Section presenting concepts cleanly for university students
public struct TheorySectionView: View {
    public let concept: Concept

    public init(concept: Concept) {
        self.concept = concept
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            // Header summary card
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: concept.iconName)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.quantumCyan)

                    Text(concept.title)
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.white)
                }

                Text(concept.subtitle)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white.opacity(0.7))

                Text(concept.summary)
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(.white.opacity(0.85))
                    .padding(.top, 4)
            }
            .quantumCard(glowColor: .quantumCyan, cornerRadius: 16, padding: 16)

            // Classical vs Quantum Side-by-Side Comparison
            VStack(alignment: .leading, spacing: 12) {
                Text("Classical vs Quantum Comparison")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)

                HStack(alignment: .top, spacing: 12) {
                    // Classical
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Circle().fill(Color.orange).frame(width: 8, height: 8)
                            Text("Classical")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.orange)
                        }
                        Text(concept.classicalComparison.classical)
                            .font(.system(size: 12, weight: .regular))
                            .foregroundColor(.white.opacity(0.8))
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .topLeading)
                    .background(RoundedRectangle(cornerRadius: 12).fill(Color.white.opacity(0.04)))
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.orange.opacity(0.3), lineWidth: 1))

                    // Quantum
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Circle().fill(Color.quantumCyan).frame(width: 8, height: 8)
                            Text("Quantum")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.quantumCyan)
                        }
                        Text(concept.classicalComparison.quantum)
                            .font(.system(size: 12, weight: .regular))
                            .foregroundColor(.white.opacity(0.8))
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .topLeading)
                    .background(RoundedRectangle(cornerRadius: 12).fill(Color.white.opacity(0.04)))
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.quantumCyan.opacity(0.4), lineWidth: 1))
                }
            }
            .quantumCard(glowColor: .quantumPurple, cornerRadius: 16, padding: 16)

            // Key Mathematical Equations
            if !concept.keyFormulas.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Image(systemName: "function")
                            .foregroundColor(.quantumPurple)
                        Text("Core Quantum Mathematics")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.white)
                    }

                    ForEach(concept.keyFormulas, id: \.self) { formula in
                        HStack {
                            Text("•")
                                .foregroundColor(.quantumCyan)
                                .font(.system(size: 16, weight: .bold))
                            Text(formula)
                                .font(.system(size: 14, weight: .semibold, design: .monospaced))
                                .foregroundColor(.white.opacity(0.9))
                        }
                        .padding(.vertical, 2)
                    }
                }
                .quantumCard(glowColor: .quantumCyan, cornerRadius: 16, padding: 14)
            }
        }
    }
}
