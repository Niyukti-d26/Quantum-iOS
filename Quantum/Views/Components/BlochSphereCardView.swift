import SwiftUI

/// Wraps the interactive 3D Bloch Sphere with a Qubit Selector for multi-qubit circuits,
/// live coordinate HUD, and entanglement purity indicator.
public struct BlochSphereCardView: View {
    @ObservedObject public var viewModel: QuantumPlaygroundViewModel

    public init(viewModel: QuantumPlaygroundViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Header: Title & Qubit Picker
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: "globe")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.quantumCyan)
                    Text("3D BLOCH SPHERE")
                        .font(.system(size: 12, weight: .black, design: .monospaced))
                        .foregroundColor(.white)
                }

                Spacer()

                // Qubit selector dropdown if numQubits > 1
                if viewModel.numQubits > 1 {
                    Menu {
                        ForEach(0..<viewModel.numQubits, id: \.self) { q in
                            Button("Qubit q\(q)") {
                                viewModel.simulator.selectedBlochQubit = q
                            }
                        }
                    } label: {
                        HStack(spacing: 4) {
                            Text("Qubit q\(viewModel.simulator.selectedBlochQubit)")
                                .font(.system(size: 11, weight: .bold, design: .monospaced))
                                .foregroundColor(.quantumCyan)
                            Image(systemName: "chevron.down")
                                .font(.system(size: 9))
                                .foregroundColor(.quantumCyan.opacity(0.8))
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Color.quantumCyan.opacity(0.12))
                        .cornerRadius(6)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }

            // 3D Metal Bloch Sphere Canvas
            BlochSphereContainerView(
                blochVector: viewModel.currentBlochVector,
                height: 240
            )

            // Live Vector Coordinates Readout Footer
            let bv = viewModel.currentBlochVector
            HStack(spacing: 12) {
                coordinateBadge(label: "θ", value: String(format: "%.1f°", bv.thetaDegrees), color: .quantumCyan)
                coordinateBadge(label: "φ", value: String(format: "%.1f°", bv.phiDegrees), color: .quantumPurple)
                coordinateBadge(label: "x", value: String(format: "%.2f", bv.x), color: .white.opacity(0.8))
                coordinateBadge(label: "y", value: String(format: "%.2f", bv.y), color: .white.opacity(0.8))
                coordinateBadge(label: "z", value: String(format: "%.2f", bv.z), color: .white.opacity(0.8))

                Spacer()

                // Vector Magnitude Purity (1.0 = Pure, <1.0 = Mixed/Entangled)
                let r = sqrt(bv.x * bv.x + bv.y * bv.y + bv.z * bv.z)
                HStack(spacing: 3) {
                    Text("|r|:")
                        .font(.system(size: 9, weight: .medium))
                        .foregroundColor(.white.opacity(0.5))
                    Text(String(format: "%.2f", r))
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundColor(r > 0.95 ? .quantumGreen : .yellow)
                }
            }
            .padding(.top, 2)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(red: 0.05, green: 0.07, blue: 0.13))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
        )
    }

    private func coordinateBadge(label: String, value: String, color: Color) -> some View {
        HStack(spacing: 3) {
            Text(label)
                .font(.system(size: 10, weight: .bold, design: .monospaced))
                .foregroundColor(.white.opacity(0.5))
            Text(value)
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundColor(color)
        }
    }
}
