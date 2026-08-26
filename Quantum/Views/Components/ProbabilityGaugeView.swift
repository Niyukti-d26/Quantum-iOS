import SwiftUI

/// Animated visual gauge displaying quantum measurement probabilities P(0) and P(1)
public struct ProbabilityGaugeView: View {
    public let prob0: Double
    public let prob1: Double

    public init(prob0: Double, prob1: Double) {
        self.prob0 = prob0
        self.prob1 = prob1
    }

    private var prob0Int: Int { Int(round(prob0 * 100)) }
    private var prob1Int: Int { Int(round(prob1 * 100)) }

    public var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Measurement Probabilities")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.white.opacity(0.85))

                Spacer()

                Text("Born's Rule: P = |amplitude|²")
                    .font(.system(size: 10, weight: .regular))
                    .foregroundColor(.white.opacity(0.5))
            }

            // Probability Bar Row
            HStack(spacing: 14) {
                // |0⟩ State Bar
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("|0⟩")
                            .font(.system(size: 14, weight: .bold, design: .monospaced))
                            .foregroundColor(.quantumCyan)

                        Spacer()

                        Text("\(prob0Int)%")
                            .font(.system(size: 14, weight: .bold, design: .monospaced))
                            .foregroundColor(.white)
                    }

                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 6)
                                .fill(Color.white.opacity(0.1))

                            RoundedRectangle(cornerRadius: 6)
                                .fill(
                                    LinearGradient(
                                        colors: [Color.quantumCyan, Color.quantumBlue],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: max(4, geo.size.width * CGFloat(prob0)))
                                .animation(.spring(response: 0.4, dampingFraction: 0.75), value: prob0)
                        }
                    }
                    .frame(height: 10)
                }

                // |1⟩ State Bar
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("|1⟩")
                            .font(.system(size: 14, weight: .bold, design: .monospaced))
                            .foregroundColor(.quantumPurple)

                        Spacer()

                        Text("\(prob1Int)%")
                            .font(.system(size: 14, weight: .bold, design: .monospaced))
                            .foregroundColor(.white)
                    }

                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 6)
                                .fill(Color.white.opacity(0.1))

                            RoundedRectangle(cornerRadius: 6)
                                .fill(
                                    LinearGradient(
                                        colors: [Color.quantumPurple, Color.quantumPink],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: max(4, geo.size.width * CGFloat(prob1)))
                                .animation(.spring(response: 0.4, dampingFraction: 0.75), value: prob1)
                        }
                    }
                    .frame(height: 10)
                }
            }
        }
        .quantumCard(glowColor: .quantumCyan, cornerRadius: 14, padding: 12)
    }
}
