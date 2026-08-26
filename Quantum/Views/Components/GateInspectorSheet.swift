import SwiftUI

/// Detailed educational modal sheet breaking down a gate's mathematical definition,
/// matrix formulation, truth table, Bloch sphere rotation, and physical intuition.
public struct GateInspectorSheet: View {
    public let gate: QuantumGate
    @ObservedObject public var viewModel: QuantumPlaygroundViewModel
    @Environment(\.dismiss) private var dismiss

    public init(gate: QuantumGate, viewModel: QuantumPlaygroundViewModel) {
        self.gate = gate
        self.viewModel = viewModel
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Header
            HStack {
                HStack(spacing: 12) {
                    Text(gate.symbol)
                        .font(.system(size: 24, weight: .heavy, design: .monospaced))
                        .foregroundColor(.black)
                        .frame(width: 52, height: 52)
                        .background(Color(hex: gate.badgeColorHex))
                        .cornerRadius(12)
                        .shadow(color: Color(hex: gate.badgeColorHex).opacity(0.5), radius: 8)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(gate.name)
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white)
                        Text(gate.subtitle)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.quantumCyan)
                    }
                }

                Spacer()

                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.white.opacity(0.6))
                }
                .buttonStyle(PlainButtonStyle())
            }

            Divider()
                .background(Color.white.opacity(0.15))

            ScrollView(.vertical, showsIndicators: true) {
                VStack(alignment: .leading, spacing: 18) {
                    // 1. Pedagogical Overview
                    sectionCard(title: "WHAT IT DOES", icon: "lightbulb.fill", color: .yellow) {
                        Text(gate.pedagogicalExplanation)
                            .font(.system(size: 13, weight: .regular))
                            .foregroundColor(.white.opacity(0.9))
                            .lineSpacing(4)
                    }

                    // 2. Matrix Representation & Formula
                    sectionCard(title: "UNITARY MATRIX FORMULATION", icon: "function", color: .quantumCyan) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(gate.matrixString)
                                .font(.system(size: 13, weight: .bold, design: .monospaced))
                                .foregroundColor(.quantumCyan)
                                .padding(10)
                                .background(Color.black.opacity(0.4))
                                .cornerRadius(8)

                            Text("LaTeX: \(gate.latexFormula)")
                                .font(.system(size: 11, design: .monospaced))
                                .foregroundColor(.white.opacity(0.5))
                        }
                    }

                    // 3. Truth Table / State Transformations
                    sectionCard(title: "STATE TRANSFORMATIONS", icon: "arrow.triangle.swap", color: .quantumGreen) {
                        Text(gate.truthTableDescription.isEmpty ? "Standard unitary transformation." : gate.truthTableDescription)
                            .font(.system(size: 13, weight: .medium, design: .monospaced))
                            .foregroundColor(.white.opacity(0.9))
                            .lineSpacing(4)
                    }

                    // 4. Bloch Sphere Geometric Effect
                    sectionCard(title: "GEOMETRIC EFFECT ON BLOCH SPHERE", icon: "globe", color: .quantumPurple) {
                        Text(gate.blochEffect)
                            .font(.system(size: 13, weight: .regular))
                            .foregroundColor(.white.opacity(0.85))
                            .lineSpacing(4)
                    }
                }
                .padding(.vertical, 4)
            }

            // Quick Add to Circuit Footer
            HStack {
                Spacer()
                Button {
                    viewModel.selectedGateForPlacement = gate
                    dismiss()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "plus.circle.fill")
                        Text("Select for Placement")
                    }
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.black)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Color.quantumCyan)
                    .cornerRadius(8)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(24)
        .frame(minWidth: 540, minHeight: 520)
        .background(Color.quantumDarkBg.ignoresSafeArea())
    }

    private func sectionCard<Content: View>(title: String, icon: String, color: Color, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(color)
                Text(title)
                    .font(.system(size: 10, weight: .black, design: .monospaced))
                    .foregroundColor(color)
            }

            content()
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white.opacity(0.04))
        .cornerRadius(10)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
    }
}
