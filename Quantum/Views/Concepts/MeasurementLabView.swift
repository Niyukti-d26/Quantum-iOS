import SwiftUI

/// Sheet displaying multi-shot statistical measurement histogram
public struct MeasurementLabView: View {
    public let result: MultiShotResult
    @Environment(\.dismiss) private var dismiss

    public init(result: MultiShotResult) {
        self.result = result
    }

    public var body: some View {
        NavigationView {
            ZStack {
                Color.quantumDarkBg.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        // Header
                        VStack(spacing: 6) {
                            Text("Multi-Shot Measurement Lab")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.white)

                            Text("Simulated \(result.totalShots) Quantum Shots")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(.quantumCyan)
                        }
                        .padding(.top, 10)

                        // Histogram Comparison Bars
                        VStack(spacing: 16) {
                            Text("Empirical Shot Distribution")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(.white)

                            // 0 Outcome
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text("|0⟩ Counts: \(result.count0) / \(result.totalShots)")
                                        .font(.system(size: 13, weight: .bold, design: .monospaced))
                                        .foregroundColor(.quantumCyan)
                                    Spacer()
                                    Text(String(format: "%.1f%% (Expected: %.0f%%)", result.percentage0, result.expectedProb0 * 100))
                                        .font(.system(size: 11, weight: .medium))
                                        .foregroundColor(.white.opacity(0.8))
                                }

                                GeometryReader { geo in
                                    ZStack(alignment: .leading) {
                                        RoundedRectangle(cornerRadius: 6).fill(Color.white.opacity(0.1))
                                        RoundedRectangle(cornerRadius: 6)
                                            .fill(Color.quantumCyan)
                                            .frame(width: geo.size.width * CGFloat(result.percentage0 / 100.0))
                                    }
                                }
                                .frame(height: 14)
                            }

                            // 1 Outcome
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text("|1⟩ Counts: \(result.count1) / \(result.totalShots)")
                                        .font(.system(size: 13, weight: .bold, design: .monospaced))
                                        .foregroundColor(.quantumPurple)
                                    Spacer()
                                    Text(String(format: "%.1f%% (Expected: %.0f%%)", result.percentage1, result.expectedProb1 * 100))
                                        .font(.system(size: 11, weight: .medium))
                                        .foregroundColor(.white.opacity(0.8))
                                }

                                GeometryReader { geo in
                                    ZStack(alignment: .leading) {
                                        RoundedRectangle(cornerRadius: 6).fill(Color.white.opacity(0.1))
                                        RoundedRectangle(cornerRadius: 6)
                                            .fill(Color.quantumPurple)
                                            .frame(width: geo.size.width * CGFloat(result.percentage1 / 100.0))
                                    }
                                }
                                .frame(height: 14)
                            }
                        }
                        .quantumCard(glowColor: .quantumCyan, cornerRadius: 16, padding: 16)

                        // Pedagogical takeaway card
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Image(systemName: "lightbulb.fill")
                                    .foregroundColor(.yellow)
                                Text("Quantum Statistic Principle")
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(.white)
                            }

                            Text("A single quantum measurement collapses the state irreversibly into either 0 or 1. However, by preparing identical states and measuring repeatedly across many 'shots', the empirical histogram approaches the exact theoretical probabilities |α|² and |β|² predicted by Born's Rule.")
                                .font(.system(size: 13, weight: .regular))
                                .foregroundColor(.white.opacity(0.85))
                                .lineSpacing(3)
                        }
                        .quantumCard(glowColor: .quantumPurple, cornerRadius: 16, padding: 16)
                    }
                    .padding(16)
                }
            }
            .navigationTitle("Measurement Lab")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(.quantumCyan)
                }
            }
        }
    }
}
