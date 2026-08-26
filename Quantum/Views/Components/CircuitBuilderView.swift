import SwiftUI

/// Interactive visual circuit builder with 1–8 qubit wires, time-step columns,
/// multi-qubit connector rendering (CNOT/SWAP), step highlighting, and drag/tap interactions.
public struct CircuitBuilderView: View {
    @ObservedObject public var viewModel: QuantumPlaygroundViewModel
    @State private var hoveredCell: (qubit: Int, step: Int)? = nil

    private let cellWidth: CGFloat = 58
    private let rowHeight: CGFloat = 52
    private let wireLeadWidth: CGFloat = 70

    public init(viewModel: QuantumPlaygroundViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Circuit Header Toolbar
            HStack(spacing: 12) {
                HStack(spacing: 6) {
                    Image(systemName: "cpu")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.quantumCyan)
                    Text("QUANTUM CIRCUIT")
                        .font(.system(size: 12, weight: .black, design: .monospaced))
                        .foregroundColor(.white)
                }

                Spacer()

                // Qubit Count Stepper (1 to 8 Qubits)
                HStack(spacing: 8) {
                    Text("Qubits:")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(.white.opacity(0.7))

                    Button {
                        if viewModel.numQubits > 1 {
                            viewModel.numQubits -= 1
                        }
                    } label: {
                        Image(systemName: "minus")
                            .font(.system(size: 10, weight: .bold))
                            .frame(width: 22, height: 22)
                            .background(Color.white.opacity(0.1))
                            .cornerRadius(4)
                    }
                    .buttonStyle(PlainButtonStyle())
                    .disabled(viewModel.numQubits <= 1)

                    Text("\(viewModel.numQubits)")
                        .font(.system(size: 13, weight: .bold, design: .monospaced))
                        .foregroundColor(.quantumCyan)
                        .frame(width: 16)

                    Button {
                        if viewModel.numQubits < 8 {
                            viewModel.numQubits += 1
                        }
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 10, weight: .bold))
                            .frame(width: 22, height: 22)
                            .background(Color.white.opacity(0.1))
                            .cornerRadius(4)
                    }
                    .buttonStyle(PlainButtonStyle())
                    .disabled(viewModel.numQubits >= 8)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.white.opacity(0.05))
                .cornerRadius(8)

                // Add Column Button
                Button {
                    viewModel.simulator.circuit.maxTimeSteps += 2
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "plus.rectangle")
                            .font(.system(size: 11))
                        Text("Add Step")
                            .font(.system(size: 11, weight: .semibold))
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.white.opacity(0.08))
                    .cornerRadius(6)
                }
                .buttonStyle(PlainButtonStyle())

                // Clear Circuit Button
                Button {
                    viewModel.clearCircuit()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "trash")
                            .font(.system(size: 11))
                        Text("Clear")
                            .font(.system(size: 11, weight: .semibold))
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.red.opacity(0.15))
                    .foregroundColor(.red.opacity(0.9))
                    .cornerRadius(6)
                }
                .buttonStyle(PlainButtonStyle())
            }

            // Circuit Timeline Canvas
            ScrollView([.horizontal, .vertical], showsIndicators: true) {
                ZStack(alignment: .topLeading) {
                    // Time step column markers
                    VStack(alignment: .leading, spacing: 0) {
                        HStack(spacing: 0) {
                            Text("QUBIT")
                                .font(.system(size: 9, weight: .bold, design: .monospaced))
                                .foregroundColor(.white.opacity(0.4))
                                .frame(width: wireLeadWidth, alignment: .leading)
                                .padding(.leading, 8)

                            ForEach(0..<viewModel.simulator.circuit.maxTimeSteps, id: \.self) { step in
                                Text("t\(step)")
                                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                                    .foregroundColor(viewModel.currentStepIndex == step + 1 ? .quantumCyan : .white.opacity(0.35))
                                    .frame(width: cellWidth)
                            }
                        }
                        .frame(height: 20)

                        // Grid of Wires & Cells
                        ForEach(0..<viewModel.numQubits, id: \.self) { qubit in
                            HStack(spacing: 0) {
                                // Qubit Lead Label: q0 |0⟩
                                HStack(spacing: 4) {
                                    Text("q\(qubit)")
                                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                                        .foregroundColor(.white)
                                    Text("|0⟩")
                                        .font(.system(size: 11, weight: .medium, design: .monospaced))
                                        .foregroundColor(.quantumCyan.opacity(0.8))
                                }
                                .frame(width: wireLeadWidth, alignment: .leading)
                                .padding(.leading, 8)

                                // Time step wire slots
                                ForEach(0..<viewModel.simulator.circuit.maxTimeSteps, id: \.self) { step in
                                    cellView(qubit: qubit, step: step)
                                }
                            }
                            .frame(height: rowHeight)
                        }
                    }

                    // Multi-qubit connection lines (CNOT, SWAP, CZ)
                    multiQubitConnectorsOverlay
                }
                .padding(.vertical, 8)
                .padding(.trailing, 20)
            }
            .frame(minHeight: CGFloat(viewModel.numQubits) * rowHeight + 40, maxHeight: 320)
            .background(Color(red: 0.03, green: 0.05, blue: 0.10))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.white.opacity(0.08), lineWidth: 1)
            )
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

    // MARK: - Single Cell Slot View

    private func cellView(qubit: Int, step: Int) -> some View {
        let isCurrentPlaybackStep = (viewModel.currentStepIndex == step + 1)
        let gateAtCell = viewModel.simulator.circuit.gates.first {
            $0.timeStep == step && ($0.targetQubit == qubit || $0.controlQubit == qubit || $0.secondQubit == qubit)
        }

        return ZStack {
            // Horizontal Quantum Wire Line
            Rectangle()
                .fill(Color.white.opacity(0.25))
                .frame(height: 1.5)

            // Current Playback Column Highlight
            if isCurrentPlaybackStep {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.quantumCyan.opacity(0.12))
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.quantumCyan.opacity(0.6), lineWidth: 1.5)
                    )
                    .padding(2)
            }

            // Placed Gate Node or Interactive Empty Drop Slot
            if let gateInst = gateAtCell {
                gateNodeView(gateInst: gateInst, currentQubit: qubit)
            } else {
                emptySlotButton(qubit: qubit, step: step)
            }
        }
        .frame(width: cellWidth, height: rowHeight)
    }

    // MARK: - Placed Gate Node

    private func gateNodeView(gateInst: CircuitGateInstance, currentQubit: Int) -> some View {
        Group {
            if gateInst.gate.type == .cnot {
                if gateInst.controlQubit == currentQubit {
                    // Control Dot (●)
                    Circle()
                        .fill(Color.quantumCyan)
                        .frame(width: 14, height: 14)
                        .shadow(color: Color.quantumCyan.opacity(0.8), radius: 4)
                } else if gateInst.targetQubit == currentQubit {
                    // Target Qubit (⊕)
                    ZStack {
                        Circle()
                            .stroke(Color.quantumCyan, lineWidth: 2)
                            .background(Circle().fill(Color.quantumDarkBg))
                            .frame(width: 24, height: 24)
                        Image(systemName: "plus")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.quantumCyan)
                    }
                }
            } else if gateInst.gate.type == .swap {
                // SWAP Cross (⨉)
                Image(systemName: "multiply")
                    .font(.system(size: 16, weight: .black))
                    .foregroundColor(Color(hex: gateInst.gate.badgeColorHex))
                    .frame(width: 26, height: 26)
                    .background(Color.quantumDarkBg)
            } else if gateInst.gate.type == .cz {
                if gateInst.controlQubit == currentQubit || gateInst.targetQubit == currentQubit {
                    Circle()
                        .fill(Color(hex: gateInst.gate.badgeColorHex))
                        .frame(width: 14, height: 14)
                }
            } else {
                // Standard Single Qubit Gate Badge (H, X, Y, Z, S, T, etc.)
                Button {
                    viewModel.inspectGate(gateInst.gate)
                } label: {
                    Text(gateInst.gate.symbol)
                        .font(.system(size: 14, weight: .black, design: .monospaced))
                        .foregroundColor(.black)
                        .frame(width: 34, height: 34)
                        .background(Color(hex: gateInst.gate.badgeColorHex))
                        .cornerRadius(8)
                        .shadow(color: Color(hex: gateInst.gate.badgeColorHex).opacity(0.5), radius: 4)
                }
                .buttonStyle(PlainButtonStyle())
                .contextMenu {
                    Button(role: .destructive) {
                        viewModel.removeGate(id: gateInst.id)
                    } label: {
                        Label("Delete Gate", systemImage: "trash")
                    }

                    Button {
                        viewModel.inspectGate(gateInst.gate)
                    } label: {
                        Label("Inspect Math", systemImage: "info.circle")
                    }
                }
            }
        }
    }

    // MARK: - Empty Slot Button

    private func emptySlotButton(qubit: Int, step: Int) -> some View {
        Button {
            if let selected = viewModel.selectedGateForPlacement {
                if selected.isMultiQubit {
                    // For multi-qubit gate, default control to adjacent qubit
                    let otherQubit = (qubit == 0) ? min(viewModel.numQubits - 1, 1) : 0
                    if selected.type == .cnot || selected.type == .cz {
                        viewModel.placeGate(selected, atQubit: qubit, timeStep: step, controlQubit: otherQubit)
                    } else if selected.type == .swap {
                        viewModel.placeGate(selected, atQubit: qubit, timeStep: step, secondQubit: otherQubit)
                    }
                } else {
                    viewModel.placeGate(selected, atQubit: qubit, timeStep: step)
                }
            } else {
                viewModel.jumpToStep(step + 1)
            }
        } label: {
            RoundedRectangle(cornerRadius: 6)
                .fill(Color.white.opacity(0.001))
                .frame(width: cellWidth - 6, height: rowHeight - 6)
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(
                            viewModel.selectedGateForPlacement != nil ? Color.quantumCyan.opacity(0.4) : Color.clear,
                            style: StrokeStyle(lineWidth: 1, dash: [3])
                        )
                )
        }
        .buttonStyle(PlainButtonStyle())
    }

    // MARK: - Multi-Qubit Connectors

    private var multiQubitConnectorsOverlay: some View {
        ForEach(viewModel.simulator.circuit.gates) { gate in
            if gate.gate.isMultiQubit {
                let step = gate.timeStep
                let q1 = gate.targetQubit
                let q2 = gate.controlQubit ?? gate.secondQubit ?? 0

                let minY = min(q1, q2)
                let maxY = max(q1, q2)

                let xPos = wireLeadWidth + CGFloat(step) * cellWidth + (cellWidth / 2.0)
                let startY = 20.0 + CGFloat(minY) * rowHeight + (rowHeight / 2.0)
                let endY = 20.0 + CGFloat(maxY) * rowHeight + (rowHeight / 2.0)

                Path { path in
                    path.move(to: CGPoint(x: xPos, y: startY))
                    path.addLine(to: CGPoint(x: xPos, y: endY))
                }
                .stroke(Color(hex: gate.gate.badgeColorHex), lineWidth: 2)
            }
        }
    }
}
