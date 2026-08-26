import SwiftUI

/// Gate toolbox allowing students to select gates for placement or inspect their matrix mathematics.
public struct GatePaletteView: View {
    @ObservedObject public var viewModel: QuantumPlaygroundViewModel

    public init(viewModel: QuantumPlaygroundViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Header
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: "square.grid.3x3.topleft.filled")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.quantumCyan)
                    Text("GATE PALETTE")
                        .font(.system(size: 11, weight: .black, design: .monospaced))
                        .foregroundColor(.white.opacity(0.8))
                }

                Spacer()

                if let selected = viewModel.selectedGateForPlacement {
                    HStack(spacing: 4) {
                        Text("Selected:")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(.white.opacity(0.6))
                        Text(selected.name)
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.quantumCyan)

                        Button {
                            viewModel.selectedGateForPlacement = nil
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 12))
                                .foregroundColor(.white.opacity(0.5))
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.quantumCyan.opacity(0.12))
                    .cornerRadius(6)
                }
            }

            // Gate Buttons Row
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(viewModel.allGates) { gate in
                        gateButton(gate)
                    }
                }
                .padding(.vertical, 2)
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color(red: 0.05, green: 0.07, blue: 0.12))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(Color.white.opacity(0.08), lineWidth: 1)
                )
        )
    }

    private func gateButton(_ gate: QuantumGate) -> some View {
        let isSelected = viewModel.selectedGateForPlacement?.id == gate.id

        return Button {
            if isSelected {
                viewModel.selectedGateForPlacement = nil
            } else {
                viewModel.selectedGateForPlacement = gate
                HapticFeedback.light()
            }
        } label: {
            VStack(spacing: 3) {
                Text(gate.symbol)
                    .font(.system(size: 14, weight: .heavy, design: .monospaced))
                    .foregroundColor(isSelected ? .black : .white)

                Text(gate.name)
                    .font(.system(size: 8, weight: .semibold))
                    .foregroundColor(isSelected ? .black.opacity(0.8) : .white.opacity(0.6))
                    .lineLimit(1)
            }
            .frame(width: 52, height: 46)
            .background(
                isSelected
                    ? Color.quantumCyan
                    : Color(hex: gate.badgeColorHex).opacity(0.15)
            )
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(
                        isSelected ? Color.white : Color(hex: gate.badgeColorHex).opacity(0.5),
                        lineWidth: isSelected ? 2 : 1
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
        .help("\(gate.name): \(gate.subtitle)")
        .contextMenu {
            Button {
                viewModel.inspectGate(gate)
            } label: {
                Label("Inspect Math & Theory", systemImage: "info.circle")
            }
        }
    }
}
