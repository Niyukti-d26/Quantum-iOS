import SwiftUI

/// Timeline playback toolbar providing step-by-step navigation, animated play/pause,
/// speed tuning, undo/redo, and direct measurement execution.
public struct PlaybackControlsView: View {
    @ObservedObject public var viewModel: QuantumPlaygroundViewModel

    public init(viewModel: QuantumPlaygroundViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        HStack(spacing: 14) {
            // Undo / Redo Group
            HStack(spacing: 6) {
                Button {
                    viewModel.undo()
                } label: {
                    Image(systemName: "arrow.uturn.backward")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(viewModel.canUndo ? .white : .white.opacity(0.3))
                        .frame(width: 32, height: 32)
                        .background(Color.white.opacity(0.06))
                        .cornerRadius(8)
                }
                .buttonStyle(PlainButtonStyle())
                .disabled(!viewModel.canUndo)
                .help("Undo")

                Button {
                    viewModel.redo()
                } label: {
                    Image(systemName: "arrow.uturn.forward")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(viewModel.canRedo ? .white : .white.opacity(0.3))
                        .frame(width: 32, height: 32)
                        .background(Color.white.opacity(0.06))
                        .cornerRadius(8)
                }
                .buttonStyle(PlainButtonStyle())
                .disabled(!viewModel.canRedo)
                .help("Redo")
            }

            Divider()
                .frame(height: 20)
                .background(Color.white.opacity(0.15))

            // Main Playback Controls: [Restart] [Prev] [Play/Pause] [Next]
            HStack(spacing: 8) {
                Button {
                    viewModel.restart()
                } label: {
                    Image(systemName: "backward.end.fill")
                        .font(.system(size: 13))
                        .frame(width: 32, height: 32)
                        .background(Color.white.opacity(0.06))
                        .cornerRadius(8)
                }
                .buttonStyle(PlainButtonStyle())
                .help("Restart from step 0")

                Button {
                    viewModel.stepPrevious()
                } label: {
                    Image(systemName: "backward.fill")
                        .font(.system(size: 13))
                        .frame(width: 32, height: 32)
                        .background(Color.white.opacity(0.06))
                        .cornerRadius(8)
                }
                .buttonStyle(PlainButtonStyle())
                .disabled(viewModel.currentStepIndex <= 0)
                .help("Previous Step")

                // Play / Pause Prominent Button
                Button {
                    viewModel.togglePlay()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: viewModel.isPlaying ? "pause.fill" : "play.fill")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.black)
                        Text(viewModel.isPlaying ? "Pause" : "Play")
                            .font(.system(size: 12, weight: .heavy))
                            .foregroundColor(.black)
                    }
                    .padding(.horizontal, 14)
                    .frame(height: 34)
                    .background(
                        LinearGradient(
                            colors: [Color.quantumCyan, Color.quantumPurple],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(8)
                    .shadow(color: Color.quantumCyan.opacity(0.4), radius: 6)
                }
                .buttonStyle(PlainButtonStyle())
                .help("Play / Pause Step-by-Step Evolution")

                Button {
                    viewModel.stepNext()
                } label: {
                    Image(systemName: "forward.fill")
                        .font(.system(size: 13))
                        .frame(width: 32, height: 32)
                        .background(Color.white.opacity(0.06))
                        .cornerRadius(8)
                }
                .buttonStyle(PlainButtonStyle())
                .disabled(viewModel.currentStepIndex >= viewModel.simulationResult.states.count - 1)
                .help("Next Step")
            }

            // Step Indicator Badge
            let totalSteps = max(1, viewModel.simulationResult.states.count - 1)
            HStack(spacing: 4) {
                Text("Step")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.white.opacity(0.6))
                Text("\(viewModel.currentStepIndex) / \(totalSteps)")
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                    .foregroundColor(.quantumCyan)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
            .background(Color.white.opacity(0.05))
            .cornerRadius(6)

            Spacer()

            // Measurement Group: [1000 Shots] & [Collapse State]
            HStack(spacing: 8) {
                Button {
                    viewModel.measureAndCollapse()
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "hand.tap.fill")
                            .font(.system(size: 11))
                        Text("Collapse State")
                            .font(.system(size: 11, weight: .semibold))
                    }
                    .padding(.horizontal, 10)
                    .frame(height: 32)
                    .background(Color.yellow.opacity(0.18))
                    .foregroundColor(.yellow)
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.yellow.opacity(0.4), lineWidth: 1)
                    )
                }
                .buttonStyle(PlainButtonStyle())
                .help("Perform single-shot projective measurement according to Born's Rule")

                Button {
                    viewModel.runShots(shots: viewModel.selectedShotsCount)
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "chart.bar.fill")
                            .font(.system(size: 11))
                        Text("Run \(viewModel.selectedShotsCount) Shots")
                            .font(.system(size: 11, weight: .semibold))
                    }
                    .padding(.horizontal, 10)
                    .frame(height: 32)
                    .background(Color.quantumGreen.opacity(0.18))
                    .foregroundColor(.quantumGreen)
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.quantumGreen.opacity(0.4), lineWidth: 1)
                    )
                }
                .buttonStyle(PlainButtonStyle())
                .help("Run Monte Carlo measurement experiment and display histogram")
            }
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
