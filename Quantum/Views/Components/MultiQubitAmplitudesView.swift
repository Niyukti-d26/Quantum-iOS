import SwiftUI

/// Displays state-vector amplitudes, phase discs, measurement probability bars,
/// and Entanglement / Von Neumann Entropy diagnostics.
public struct MultiQubitAmplitudesView: View {
    public let stateVector: QuantumStateVector

    public init(stateVector: QuantumStateVector) {
        self.stateVector = stateVector
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            // Header: Title & Entanglement Indicator
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: "chart.bar.xaxis")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.quantumCyan)
                    Text("STATE VECTOR & PROBABILITIES")
                        .font(.system(size: 12, weight: .black, design: .monospaced))
                        .foregroundColor(.white.opacity(0.9))
                }

                Spacer()

                // Entanglement Status Banner
                if stateVector.numQubits >= 2 {
                    entanglementBadge
                }
            }

            // Basis States Probabilities & Amplitudes Grid
            let items = stateVector.probabilities
            ScrollView(.vertical, showsIndicators: true) {
                VStack(spacing: 8) {
                    ForEach(items) { item in
                        BasisStateRowView(item: item)
                    }
                }
                .padding(.vertical, 2)
            }
            .frame(maxHeight: 220)

            // Von Neumann Entropy & Purity Footer
            if stateVector.numQubits >= 2 {
                HStack(spacing: 16) {
                    HStack(spacing: 4) {
                        Text("Entropy S(q₀):")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(.white.opacity(0.6))
                        Text(String(format: "%.3f bits", stateVector.entanglementEntropy(forQubit: 0)))
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .foregroundColor(stateVector.isEntangled ? .yellow : .quantumCyan)
                    }

                    if stateVector.numQubits == 2 {
                        HStack(spacing: 4) {
                            Text("Concurrence:")
                                .font(.system(size: 10, weight: .medium))
                                .foregroundColor(.white.opacity(0.6))
                            Text(String(format: "%.3f", stateVector.concurrence))
                                .font(.system(size: 11, weight: .bold, design: .monospaced))
                                .foregroundColor(stateVector.concurrence > 0.1 ? .yellow : .white.opacity(0.8))
                        }
                    }

                    Spacer()

                    Text("dim: \(stateVector.dimension) states")
                        .font(.system(size: 10, weight: .regular, design: .monospaced))
                        .foregroundColor(.white.opacity(0.4))
                }
                .padding(.top, 4)
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(red: 0.05, green: 0.08, blue: 0.14))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
        )
    }

    @ViewBuilder
    private var entanglementBadge: some View {
        if stateVector.isEntangled {
            HStack(spacing: 4) {
                Image(systemName: "link")
                    .font(.system(size: 10, weight: .bold))
                Text("ENTANGLED")
                    .font(.system(size: 9, weight: .heavy, design: .monospaced))
            }
            .foregroundColor(.yellow)
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background(Color.yellow.opacity(0.18))
            .cornerRadius(6)
            .overlay(
                RoundedRectangle(cornerRadius: 6)
                    .stroke(Color.yellow.opacity(0.4), lineWidth: 1)
            )
        } else {
            HStack(spacing: 4) {
                Image(systemName: "circle.grid.2x1")
                    .font(.system(size: 10))
                Text("SEPARABLE")
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
            }
            .foregroundColor(.quantumGreen)
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background(Color.quantumGreen.opacity(0.12))
            .cornerRadius(6)
        }
    }
}

/// A row showing the basis state, amplitude complex number, phase wheel, and probability bar
struct BasisStateRowView: View {
    let item: BasisProbability

    var body: some View {
        HStack(spacing: 10) {
            // Ket label: e.g. |00⟩
            Text(item.ketString)
                .font(.system(size: 13, weight: .bold, design: .monospaced))
                .foregroundColor(item.probability > 0.001 ? .quantumCyan : .white.opacity(0.4))
                .frame(width: 55, alignment: .leading)

            // Phase Disc (Q-sphere phase angle)
            PhaseDiscView(phase: item.amplitude.phase, magnitude: item.amplitude.magnitude)
                .frame(width: 18, height: 18)

            // Probability Bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    // Track
                    Capsule()
                        .fill(Color.white.opacity(0.06))

                    // Progress Fill
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.quantumCyan,
                                    Color.quantumPurple
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: max(0, geo.size.width * CGFloat(item.probability)))
                }
            }
            .frame(height: 8)

            // Percentage readout
            Text(item.percentageString)
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundColor(item.probability > 0.001 ? .white : .white.opacity(0.3))
                .frame(width: 50, alignment: .trailing)

            // Complex Amplitude (a + bi)
            Text(item.amplitude.description)
                .font(.system(size: 10, weight: .medium, design: .monospaced))
                .foregroundColor(.white.opacity(0.5))
                .frame(width: 75, alignment: .trailing)
                .lineLimit(1)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(item.probability > 0.001 ? Color.white.opacity(0.03) : Color.clear)
        .cornerRadius(6)
    }
}

/// Small interactive phase wheel showing phase angle θ ∈ [-π, π] with hue
struct PhaseDiscView: View {
    let phase: Double
    let magnitude: Double

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.2), lineWidth: 1)
                .background(Circle().fill(phaseColor.opacity(max(0.15, magnitude))))

            // Pointer arrow
            if magnitude > 0.05 {
                Rectangle()
                    .fill(Color.white)
                    .frame(width: 1.5, height: 7)
                    .offset(y: -3.5)
                    .rotationEffect(.radians(phase))
            }
        }
    }

    private var phaseColor: Color {
        let normalized = (phase + .pi) / (2.0 * .pi) // 0 to 1
        return Color(hue: normalized, saturation: 0.8, brightness: 0.9)
    }
}
