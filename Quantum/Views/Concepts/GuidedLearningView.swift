import SwiftUI

/// Guided step-by-step interactive tutorial view
public struct GuidedLearningView: View {
    @ObservedObject var viewModel: ConceptLearningViewModel
    @ObservedObject var playgroundVM: QuantumPlaygroundViewModel

    public init(viewModel: ConceptLearningViewModel, playgroundVM: QuantumPlaygroundViewModel) {
        self.viewModel = viewModel
        self.playgroundVM = playgroundVM
    }

    public var body: some View {
        VStack(spacing: 14) {
            // Step Progress Header
            HStack {
                Text("Guided Step \(viewModel.currentStepIndex + 1) of \(max(1, viewModel.totalSteps))")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.quantumCyan)

                Spacer()

                // Mini step progress dots
                HStack(spacing: 6) {
                    ForEach(0..<viewModel.totalSteps, id: \.self) { idx in
                        Circle()
                            .fill(idx <= viewModel.currentStepIndex ? Color.quantumCyan : Color.white.opacity(0.2))
                            .frame(width: 8, height: 8)
                    }
                }
            }

            if let step = viewModel.currentGuidedStep {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Image(systemName: "hand.tap.fill")
                            .foregroundColor(.quantumPurple)

                        Text(step.title)
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                    }

                    Text(step.instruction)
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(.white.opacity(0.9))
                        .lineSpacing(3)

                    // Success Feedback if triggered
                    if let successMsg = viewModel.guidedStepSuccessMessage {
                        HStack(spacing: 8) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.quantumGreen)

                            Text(successMsg)
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.white)
                        }
                        .padding(10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(RoundedRectangle(cornerRadius: 10).fill(Color.quantumGreen.opacity(0.2)))
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.quantumGreen.opacity(0.4), lineWidth: 1))
                    }
                }
            }

            // Next / Continue Button
            HStack {
                Button(action: {
                    viewModel.restartGuidedSteps()
                    playgroundVM.reset()
                }) {
                    Text("Restart Steps")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.white.opacity(0.6))
                }

                Spacer()

                Button(action: {
                    viewModel.advanceStep()
                }) {
                    HStack(spacing: 6) {
                        Text(viewModel.currentStepIndex + 1 >= viewModel.totalSteps ? "Complete Concept" : "Next Step")
                            .font(.system(size: 13, weight: .bold))

                        Image(systemName: "arrow.right")
                            .font(.system(size: 11, weight: .bold))
                    }
                    .foregroundColor(.black)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(Capsule().fill(Color.quantumCyan))
                }
            }
        }
        .quantumCard(glowColor: .quantumCyan, cornerRadius: 16, padding: 14)
    }
}
