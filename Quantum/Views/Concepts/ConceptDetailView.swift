import SwiftUI

/// Main Concept Learning Screen with responsive 2-column desktop layout for macOS
public struct ConceptDetailView: View {
    public let concept: Concept
    @StateObject private var learningVM: ConceptLearningViewModel
    @StateObject private var playgroundVM: QuantumPlaygroundViewModel
    @Environment(\.dismiss) private var dismiss

    public init(concept: Concept) {
        self.concept = concept
        _learningVM = StateObject(wrappedValue: ConceptLearningViewModel(concept: concept))
        _playgroundVM = StateObject(wrappedValue: QuantumPlaygroundViewModel())
    }

    public var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                // Top Header with Concept Title & Section Selector
                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 8) {
                            Image(systemName: concept.iconName)
                                .foregroundColor(.quantumCyan)
                                .font(.system(size: 20, weight: .bold))

                            Text(concept.title)
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.white)

                            if learningVM.isCompleted {
                                HStack(spacing: 4) {
                                    Image(systemName: "checkmark.circle.fill")
                                    Text("Mastered")
                                }
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(.quantumGreen)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(Capsule().fill(Color.quantumGreen.opacity(0.18)))
                            }
                        }

                        Text(concept.subtitle)
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(.white.opacity(0.7))
                    }

                    Spacer()

                    // Segmented Tabs
                    Picker("Section", selection: $learningVM.selectedSection) {
                        ForEach(ConceptLearningViewModel.SectionTab.allCases) { tab in
                            Label(tab.rawValue, systemImage: tab.iconName)
                                .tag(tab)
                        }
                    }
                    .pickerStyle(.segmented)
                    .frame(maxWidth: 380)
                }
                .padding(.horizontal, 24)
                .padding(.top, 16)

                // 2-Column Desktop Grid
                HStack(alignment: .top, spacing: 22) {
                    // Left Column: Theory, AI Analogy, Guided Tutorial Steps
                    VStack(spacing: 16) {
                        switch learningVM.selectedSection {
                        case .theory:
                            TheorySectionView(concept: concept)
                        case .aiAnalogy:
                            AIAnalogyCardView(concept: concept)
                        case .guided:
                            GuidedLearningView(viewModel: learningVM, playgroundVM: playgroundVM)
                        case .playground:
                            AIAnalogyCardView(concept: concept)
                        }
                    }
                    .frame(maxWidth: .infinity)

                    // Right Column: Interactive 3D Metal Bloch Sphere & Controls
                    VStack(spacing: 14) {
                        // 3D Metal Rendered Bloch Sphere
                        BlochSphereContainerView(blochVector: playgroundVM.currentBlochVector, height: 320)

                        // Measurement Collapse Banner
                        if let outcome = playgroundVM.lastOutcome, playgroundVM.isCollapsedBannerVisible {
                            MeasurementCollapseBanner(outcome: outcome) {
                                withAnimation {
                                    playgroundVM.isCollapsedBannerVisible = false
                                }
                            }
                        }

                        // Dirac State & Coordinates HUD
                        StateVectorHUDView(state: playgroundVM.currentState)

                        // Probability Gauge
                        ProbabilityGaugeView(
                            prob0: playgroundVM.currentState.prob0,
                            prob1: playgroundVM.currentState.prob1
                        )

                        // AI Live Explanation Card
                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: "sparkles")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.quantumPurple)

                            Text(playgroundVM.aiFeedbackText)
                                .font(.system(size: 13, weight: .regular))
                                .foregroundColor(.white.opacity(0.9))
                                .lineSpacing(3)
                        }
                        .quantumCard(glowColor: .quantumPurple, cornerRadius: 14, padding: 12)

                        // Gate Palette
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Apply Quantum Gates")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(.white.opacity(0.85))

                            HStack(spacing: 10) {
                                ForEach(playgroundVM.availableGates) { gate in
                                    let isHighlighted = learningVM.currentGuidedStep?.highlightGate == gate.symbol
                                    QuantumGateButton(gate: gate, isHighlighted: isHighlighted) {
                                        playgroundVM.applyGate(gate)
                                        learningVM.validateAction(gate: gate, currentState: playgroundVM.currentState)
                                    }
                                }
                            }
                        }

                        // Action Buttons: [ Measure ] [ Reset ] [ Multi-Shot Lab ]
                        HStack(spacing: 12) {
                            Button(action: {
                                HapticFeedback.heavyImpact()
                                playgroundVM.measure()
                                learningVM.validateAction(isMeasurement: true, currentState: playgroundVM.currentState)
                            }) {
                                HStack(spacing: 6) {
                                    Image(systemName: "scope")
                                        .font(.system(size: 14, weight: .bold))
                                    Text("Measure State")
                                        .font(.system(size: 14, weight: .bold))
                                }
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity, minHeight: 42)
                                .background(
                                    LinearGradient(
                                        colors: [Color.quantumPink, Color.quantumPurple],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .cornerRadius(12)
                                .shadow(color: Color.quantumPink.opacity(0.4), radius: 6, x: 0, y: 2)
                            }
                            .buttonStyle(ScaleButtonStyle())

                            Button(action: {
                                playgroundVM.reset()
                                learningVM.validateAction(currentState: playgroundVM.currentState)
                            }) {
                                HStack(spacing: 6) {
                                    Image(systemName: "arrow.counterclockwise")
                                    Text("Reset |0⟩")
                                }
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(.white.opacity(0.9))
                                .frame(minWidth: 95, minHeight: 42)
                                .background(Color(red: 0.12, green: 0.16, blue: 0.28))
                                .cornerRadius(12)
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.white.opacity(0.2), lineWidth: 1))
                            }
                            .buttonStyle(ScaleButtonStyle())

                            Button(action: {
                                playgroundVM.runShots(shots: 100)
                            }) {
                                Image(systemName: "chart.bar.xaxis")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(.quantumCyan)
                                    .frame(width: 42, height: 42)
                                    .background(Color(red: 0.12, green: 0.16, blue: 0.28))
                                    .cornerRadius(12)
                                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.quantumCyan.opacity(0.4), lineWidth: 1))
                            }
                            .buttonStyle(ScaleButtonStyle())
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
        }
        .sheet(isPresented: $playgroundVM.showMultiShotSheet) {
            if let result = playgroundVM.simulator.multiShotResult {
                MeasurementLabView(result: result)
                    .frame(minWidth: 500, minHeight: 400)
            }
        }
    }
}
