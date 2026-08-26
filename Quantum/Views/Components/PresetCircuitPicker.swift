import SwiftUI

/// Preset item definition for algorithm picker
struct PresetItem: Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let qubits: Int
    let gatesSummary: String
    let circuit: QuantumCircuit
    let icon: String
    let color: Color
}

/// Modal selector presenting classic quantum computing algorithms and foundational circuits.
public struct PresetCircuitPicker: View {
    @ObservedObject public var viewModel: QuantumPlaygroundViewModel
    @Environment(\.dismiss) private var dismiss

    private let presets: [PresetItem] = [
        PresetItem(
            id: "bell",
            title: "Bell State (|Φ⁺⟩)",
            subtitle: "Maximally entangled 2-qubit state: (|00⟩ + |11⟩)/√2",
            qubits: 2,
            gatesSummary: "H on q0 → CNOT(q0 → q1)",
            circuit: QuantumCircuit.presetBellState,
            icon: "link",
            color: .yellow
        ),
        PresetItem(
            id: "superposition",
            title: "Quantum Superposition",
            subtitle: "Hadamard gate transforms |0⟩ into equal 50/50 superposition",
            qubits: 1,
            gatesSummary: "H on q0",
            circuit: QuantumCircuit.presetSuperposition,
            icon: "atom",
            color: .quantumCyan
        ),
        PresetItem(
            id: "phase_interference",
            title: "Phase Interference (H → Z → H)",
            subtitle: "Demonstrates how relative phase induces constructive/destructive interference",
            qubits: 1,
            gatesSummary: "H → Z → H on q0",
            circuit: QuantumCircuit.presetPhaseInterference,
            icon: "wave.3.forward",
            color: .quantumPurple
        ),
        PresetItem(
            id: "ghz",
            title: "GHZ 3-Qubit Entanglement",
            subtitle: "Greenberger–Horne–Zeilinger state: (|000⟩ + |111⟩)/√2",
            qubits: 3,
            gatesSummary: "H on q0 → CNOT(q0→q1) → CNOT(q1→q2)",
            circuit: QuantumCircuit.presetGHZState,
            icon: "triangle.fill",
            color: .quantumGreen
        ),
        PresetItem(
            id: "teleportation",
            title: "Quantum Teleportation",
            subtitle: "Transfers an unknown quantum state from Alice to Bob using entanglement",
            qubits: 3,
            gatesSummary: "Bell Pair + Bell Measurement + Corrections",
            circuit: QuantumCircuit.presetQuantumTeleportation,
            icon: "paperplane.fill",
            color: .cyan
        ),
        PresetItem(
            id: "superdense",
            title: "Superdense Coding",
            subtitle: "Transmits 2 classical bits by sending only 1 entangled qubit",
            qubits: 2,
            gatesSummary: "Bell Pair + Pauli Encoding + Bell Decode",
            circuit: QuantumCircuit.presetSuperdenseCoding,
            icon: "bolt.horizontal.fill",
            color: .orange
        ),
        PresetItem(
            id: "deutsch",
            title: "Deutsch's Algorithm",
            subtitle: "Determines if a function is constant or balanced in a single quantum query",
            qubits: 2,
            gatesSummary: "Superposition + Balanced Oracle + Interference",
            circuit: QuantumCircuit.presetDeutschAlgorithm,
            icon: "speedometer",
            color: .pink
        ),
        PresetItem(
            id: "grover",
            title: "Grover's Search (2 Qubits)",
            subtitle: "Quantum amplitude amplification finding marked state |11⟩",
            qubits: 2,
            gatesSummary: "Superposition + Phase Oracle + Diffusion Operator",
            circuit: QuantumCircuit.presetGroverSearch,
            icon: "magnifyingglass",
            color: .purple
        ),
        PresetItem(
            id: "qft",
            title: "Quantum Fourier Transform (3 Qubits)",
            subtitle: "Transforms state into frequency domain for Shor's and phase estimation",
            qubits: 3,
            gatesSummary: "Hadamard + Controlled Phase Rotations + SWAP",
            circuit: QuantumCircuit.presetQuantumFourierTransform,
            icon: "waveform.path.ecg",
            color: .mint
        )
    ]

    public init(viewModel: QuantumPlaygroundViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            // Header
            HStack {
                HStack(spacing: 8) {
                    Image(systemName: "sparkles.rectangle.stack.fill")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.quantumCyan)
                    Text("PRESET QUANTUM ALGORITHMS")
                        .font(.system(size: 14, weight: .black, design: .monospaced))
                        .foregroundColor(.white)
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

            Text("Select a classic circuit to load it into the playground and step through its quantum state transitions.")
                .font(.system(size: 12))
                .foregroundColor(.white.opacity(0.7))

            // Presets Grid
            ScrollView(.vertical, showsIndicators: true) {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    ForEach(presets) { item in
                        Button {
                            viewModel.loadPreset(item.circuit, name: item.title)
                            dismiss()
                        } label: {
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Image(systemName: item.icon)
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundColor(item.color)

                                    Text(item.title)
                                        .font(.system(size: 13, weight: .bold))
                                        .foregroundColor(.white)

                                    Spacer()

                                    Text("\(item.qubits)Q")
                                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(item.color.opacity(0.18))
                                        .foregroundColor(item.color)
                                        .cornerRadius(4)
                                }

                                Text(item.subtitle)
                                    .font(.system(size: 11))
                                    .foregroundColor(.white.opacity(0.7))
                                    .lineLimit(2)
                                    .multilineTextAlignment(.leading)

                                HStack {
                                    Text("Steps: \(item.gatesSummary)")
                                        .font(.system(size: 9, weight: .medium, design: .monospaced))
                                        .foregroundColor(.white.opacity(0.45))
                                        .lineLimit(1)
                                }
                            }
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.white.opacity(0.04))
                            .cornerRadius(10)
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(item.color.opacity(0.25), lineWidth: 1)
                            )
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(.vertical, 4)
            }
        }
        .padding(24)
        .frame(minWidth: 640, minHeight: 520)
        .background(Color.quantumDarkBg.ignoresSafeArea())
    }
}
