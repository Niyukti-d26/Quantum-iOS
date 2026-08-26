import SwiftUI

/// Primary Quantum Computing Playground view for iPadOS and macOS.
/// Seamlessly unites the Circuit Builder, 3D Bloch Sphere, Before-Gate-After math,
/// Multi-qubit Amplitudes, Measurement Lab, and Hand Tracking into a unified native experience.
public struct QuantumPlaygroundView: View {
    @StateObject private var viewModel = QuantumPlaygroundViewModel()
    @StateObject private var handTrackingService = HandTrackingService()

    public init() {}

    public var body: some View {
        ScrollView(.vertical, showsIndicators: true) {
            VStack(spacing: 16) {
                // Top Action & Status Bar
                topHeaderBar

                // Wavefunction Collapse Toast Banner (if triggered)
                if viewModel.isCollapsedBannerVisible, let banner = viewModel.simulator.collapsedKetBanner {
                    HStack(spacing: 8) {
                        Image(systemName: "bolt.fill")
                            .foregroundColor(.yellow)
                        Text(banner)
                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                            .foregroundColor(.white)
                        Spacer()
                        Button {
                            viewModel.isCollapsedBannerVisible = false
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 11))
                                .foregroundColor(.white.opacity(0.6))
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(Color.yellow.opacity(0.2))
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.yellow.opacity(0.5), lineWidth: 1)
                    )
                }

                // SECTION 1: CIRCUIT BUILDER & GATE PALETTE
                VStack(spacing: 12) {
                    CircuitBuilderView(viewModel: viewModel)
                    GatePaletteView(viewModel: viewModel)
                    PlaybackControlsView(viewModel: viewModel)
                }

                // SECTION 2: THE BEFORE → GATE → AFTER LEARNING CENTERPIECE
                BeforeGateAfterCardView(
                    transition: viewModel.currentTransition,
                    currentStateVector: viewModel.currentStateVector,
                    onInspectGate: { gate in
                        viewModel.inspectGate(gate)
                    }
                )

                // SECTION 3: VISUALIZATIONS ROW (3D BLOCH SPHERE + MULTI-QUBIT AMPLITUDES)
                HStack(alignment: .top, spacing: 16) {
                    // 3D Bloch Sphere
                    BlochSphereCardView(viewModel: viewModel)
                        .frame(maxWidth: .infinity)

                    // State Vector Amplitudes & Entanglement Meter
                    MultiQubitAmplitudesView(stateVector: viewModel.currentStateVector)
                        .frame(maxWidth: .infinity)
                }

                // Optional Floating Hand Tracking Section (if enabled)
                if viewModel.isHandTrackingEnabled {
                    HandTrackingCameraView(handService: handTrackingService)
                }
            }
            .padding(18)
        }
        .background(Color.quantumDarkBg.ignoresSafeArea())
        .sheet(isPresented: $viewModel.showPresetPicker) {
            PresetCircuitPicker(viewModel: viewModel)
        }
        .sheet(isPresented: $viewModel.showMultiShotModal) {
            MeasurementHistogramModal(viewModel: viewModel)
        }
        .sheet(isPresented: $viewModel.showGateInspector) {
            if let gate = viewModel.inspectedGate {
                GateInspectorSheet(gate: gate, viewModel: viewModel)
            }
        }
    }

    // MARK: - Top Header Bar

    private var topHeaderBar: some View {
        HStack(spacing: 12) {
            // Brand & State Tag
            HStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color.quantumCyan, Color.quantumPurple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 32, height: 32)
                        .shadow(color: Color.quantumCyan.opacity(0.5), radius: 6)

                    Image(systemName: "atom")
                        .font(.system(size: 16, weight: .black))
                        .foregroundColor(.black)
                }

                VStack(alignment: .leading, spacing: 1) {
                    Text("Quantum Playground")
                        .font(.system(size: 16, weight: .black))
                        .foregroundColor(.white)
                    Text("Interactive State-Vector Simulator (1–8 Qubits)")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.quantumCyan)
                }
            }

            Spacer()

            // Presets Catalog Button
            Button {
                viewModel.showPresetPicker = true
            } label: {
                HStack(spacing: 5) {
                    Image(systemName: "sparkles.rectangle.stack.fill")
                        .font(.system(size: 12))
                    Text("Algorithm Presets")
                        .font(.system(size: 11, weight: .bold))
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color.quantumPurple.opacity(0.2))
                .foregroundColor(.quantumPurple)
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.quantumPurple.opacity(0.5), lineWidth: 1)
                )
            }
            .buttonStyle(PlainButtonStyle())

            // Hand Tracking Toggle
            Button {
                viewModel.isHandTrackingEnabled.toggle()
                if viewModel.isHandTrackingEnabled {
                    handTrackingService.startTracking()
                } else {
                    handTrackingService.stopTracking()
                }
            } label: {
                HStack(spacing: 5) {
                    Image(systemName: "hand.raised.fill")
                        .font(.system(size: 12))
                    Text(viewModel.isHandTrackingEnabled ? "Hand Cam Active" : "Hand Tracking")
                        .font(.system(size: 11, weight: .bold))
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(viewModel.isHandTrackingEnabled ? Color.quantumGreen.opacity(0.25) : Color.white.opacity(0.06))
                .foregroundColor(viewModel.isHandTrackingEnabled ? .quantumGreen : .white.opacity(0.8))
                .cornerRadius(8)
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color(red: 0.05, green: 0.07, blue: 0.13))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(Color.white.opacity(0.08), lineWidth: 1)
                )
        )
    }
}
