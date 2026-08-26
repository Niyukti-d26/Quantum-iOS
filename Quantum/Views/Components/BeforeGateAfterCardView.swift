import SwiftUI

/// Prominent, student-friendly interactive card showing:
/// BEFORE STATE → GATE OPERATION → AFTER STATE
/// with real-time Dirac notation, probability transitions, and mathematical insights.
public struct BeforeGateAfterCardView: View {
    public let transition: StepTransition?
    public let currentStateVector: QuantumStateVector
    public let onInspectGate: (QuantumGate) -> Void

    public init(
        transition: StepTransition?,
        currentStateVector: QuantumStateVector,
        onInspectGate: @escaping (QuantumGate) -> Void
    ) {
        self.transition = transition
        self.currentStateVector = currentStateVector
        self.onInspectGate = onInspectGate
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            // Header: Title & Step Tag
            HStack {
                HStack(spacing: 8) {
                    Image(systemName: "arrow.triangle.swap")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.quantumCyan)
                    Text("BEFORE → GATE → AFTER")
                        .font(.system(size: 13, weight: .black, design: .monospaced))
                        .foregroundColor(.quantumCyan)
                }

                Spacer()

                if let tr = transition {
                    Text("STEP \(tr.stepIndex + 1)")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Color.quantumCyan.opacity(0.15))
                        .foregroundColor(.quantumCyan)
                        .cornerRadius(6)
                }
            }

            // 3-Card Flow: [BEFORE STATE] ➔ [GATE BADGE] ➔ [AFTER STATE]
            HStack(spacing: 12) {
                // 1. BEFORE STATE
                VStack(alignment: .leading, spacing: 6) {
                    Text("BEFORE STATE")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundColor(.white.opacity(0.5))

                    Text(transition?.beforeDirac ?? currentStateVector.diracNotation())
                        .font(.system(size: 15, weight: .bold, design: .monospaced))
                        .foregroundColor(.white)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(10)
                        .background(Color.white.opacity(0.04))
                        .cornerRadius(10)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color.white.opacity(0.1), lineWidth: 1)
                        )
                }
                .frame(maxWidth: .infinity)

                // 2. GATE OPERATION BADGE
                VStack(spacing: 4) {
                    Image(systemName: "arrow.right")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.quantumCyan.opacity(0.7))

                    if let gateInst = transition?.gateInstance {
                        Button {
                            onInspectGate(gateInst.gate)
                        } label: {
                            VStack(spacing: 2) {
                                Text(gateInst.gate.symbol)
                                    .font(.system(size: 16, weight: .heavy, design: .monospaced))
                                    .foregroundColor(.black)
                                Text(gateInst.gate.name)
                                    .font(.system(size: 8, weight: .bold))
                                    .foregroundColor(.black.opacity(0.8))
                            }
                            .frame(width: 54, height: 50)
                            .background(
                                LinearGradient(
                                    colors: [Color.quantumCyan, Color.quantumPurple],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .cornerRadius(12)
                            .shadow(color: Color.quantumCyan.opacity(0.5), radius: 6)
                        }
                        .buttonStyle(PlainButtonStyle())
                        .help("Click to inspect gate mathematics and truth table")
                    } else {
                        VStack(spacing: 2) {
                            Text("INIT")
                                .font(.system(size: 12, weight: .bold, design: .monospaced))
                                .foregroundColor(.white.opacity(0.7))
                        }
                        .frame(width: 54, height: 50)
                        .background(Color.white.opacity(0.06))
                        .cornerRadius(12)
                    }

                    if let gateInst = transition?.gateInstance {
                        Text(gateInst.displayLabel)
                            .font(.system(size: 9, weight: .medium))
                            .foregroundColor(.white.opacity(0.6))
                            .lineLimit(1)
                    }
                }
                .frame(width: 80)

                // 3. AFTER STATE
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("AFTER STATE")
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundColor(.quantumCyan)

                        Spacer()

                        if transition?.isEntanglementCreated == true {
                            HStack(spacing: 3) {
                                Image(systemName: "link")
                                    .font(.system(size: 9, weight: .bold))
                                Text("ENTANGLED")
                                    .font(.system(size: 8, weight: .black))
                            }
                            .foregroundColor(.yellow)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 2)
                            .background(Color.yellow.opacity(0.15))
                            .cornerRadius(4)
                        }
                    }

                    Text(transition?.afterDirac ?? currentStateVector.diracNotation())
                        .font(.system(size: 15, weight: .bold, design: .monospaced))
                        .foregroundColor(.quantumCyan)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(10)
                        .background(Color.quantumCyan.opacity(0.08))
                        .cornerRadius(10)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color.quantumCyan.opacity(0.3), lineWidth: 1)
                        )
                }
                .frame(maxWidth: .infinity)
            }

            // Real-Time Probability Delta Badges
            if let deltas = transition?.probabilityDeltas, !deltas.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(deltas) { delta in
                            HStack(spacing: 6) {
                                Text(delta.ketString)
                                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                                    .foregroundColor(.white)

                                Text(delta.afterFormatted)
                                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                                    .foregroundColor(.quantumCyan)

                                if abs(delta.delta) > 0.001 {
                                    Text(delta.deltaFormatted)
                                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                                        .foregroundColor(delta.delta > 0 ? .quantumGreen : .red.opacity(0.9))
                                        .padding(.horizontal, 4)
                                        .padding(.vertical, 1)
                                        .background((delta.delta > 0 ? Color.quantumGreen : Color.red).opacity(0.15))
                                        .cornerRadius(4)
                                }
                            }
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.white.opacity(0.04))
                            .cornerRadius(6)
                        }
                    }
                }
            }

            // Pedagogical Insight Footer
            if let explanation = transition?.educationalSummary {
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 12))
                        .foregroundColor(.yellow)
                        .padding(.top, 2)

                    Text(explanation)
                        .font(.system(size: 12, weight: .regular))
                        .foregroundColor(.white.opacity(0.85))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.yellow.opacity(0.06))
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.yellow.opacity(0.2), lineWidth: 1)
                )
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(red: 0.07, green: 0.10, blue: 0.18))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.white.opacity(0.12), lineWidth: 1)
                )
        )
    }
}
