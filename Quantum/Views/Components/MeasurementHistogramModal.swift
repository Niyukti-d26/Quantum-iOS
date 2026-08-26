import SwiftUI

/// Modal sheet displaying experimental Monte Carlo measurement shot distributions
/// alongside theoretical Born-rule probabilities.
public struct MeasurementHistogramModal: View {
    @ObservedObject public var viewModel: QuantumPlaygroundViewModel
    @Environment(\.dismiss) private var dismiss

    public init(viewModel: QuantumPlaygroundViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        VStack(spacing: 20) {
            // Header
            HStack {
                HStack(spacing: 8) {
                    Image(systemName: "chart.bar.fill")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.quantumGreen)
                    Text("MEASUREMENT LAB (MONTE CARLO SHOTS)")
                        .font(.system(size: 14, weight: .black, design: .monospaced))
                        .foregroundColor(.white)
                }

                Spacer()

                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 18))
                        .foregroundColor(.white.opacity(0.6))
                }
                .buttonStyle(PlainButtonStyle())
            }

            // Shot Selector Bar
            HStack(spacing: 12) {
                Text("Select Shots:")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white.opacity(0.8))

                ForEach([100, 500, 1000, 5000, 10000], id: \.self) { count in
                    Button {
                        viewModel.selectedShotsCount = count
                        viewModel.runShots(shots: count)
                    } label: {
                        Text("\(count)")
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .foregroundColor(viewModel.selectedShotsCount == count ? .black : .white)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(
                                viewModel.selectedShotsCount == count
                                    ? Color.quantumGreen
                                    : Color.white.opacity(0.08)
                            )
                            .cornerRadius(6)
                    }
                    .buttonStyle(PlainButtonStyle())
                }

                Spacer()

                Button {
                    viewModel.runShots(shots: viewModel.selectedShotsCount)
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.clockwise")
                        Text("Re-run")
                    }
                    .font(.system(size: 11, weight: .bold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(6)
                }
                .buttonStyle(PlainButtonStyle())
            }
            .padding(10)
            .background(Color.white.opacity(0.04))
            .cornerRadius(10)

            // Histogram Bars
            if let result = viewModel.simulator.latestShotResult {
                VStack(spacing: 12) {
                    ScrollView(.vertical, showsIndicators: true) {
                        VStack(spacing: 12) {
                            ForEach(result.bars) { bar in
                                histogramBarRow(bar: bar, totalShots: result.totalShots)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .frame(maxHeight: 300)

                    // Statistical Summary
                    HStack {
                        Text("Total Shots Sampled: \(result.totalShots)")
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .foregroundColor(.white.opacity(0.7))

                        Spacer()

                        Text("Notice how larger shot counts converge precisely to theoretical probabilities via the Law of Large Numbers.")
                            .font(.system(size: 10))
                            .foregroundColor(.white.opacity(0.5))
                    }
                    .padding(.top, 4)
                }
            } else {
                Text("No measurement data. Click Run Shots above.")
                    .font(.system(size: 13))
                    .foregroundColor(.white.opacity(0.5))
                    .frame(height: 200)
            }

            Spacer()
        }
        .padding(24)
        .frame(minWidth: 600, minHeight: 460)
        .background(Color.quantumDarkBg.ignoresSafeArea())
    }

    private func histogramBarRow(bar: ShotHistogramBar, totalShots: Int) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(bar.ketString)
                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                    .foregroundColor(.quantumCyan)
                    .frame(width: 60, alignment: .leading)

                Text("Experimental: \(bar.count) shots (\(bar.percentageFormatted))")
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .foregroundColor(.white)

                Spacer()

                Text("Theory: \(bar.theoreticalFormatted)")
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .foregroundColor(.yellow.opacity(0.9))
            }

            // Dual Bars: Experimental vs Theoretical
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    // Background track
                    Capsule()
                        .fill(Color.white.opacity(0.06))

                    // Theoretical target marker
                    let theoWidth = geo.size.width * CGFloat(bar.theoreticalPercentage / 100.0)
                    Rectangle()
                        .fill(Color.yellow.opacity(0.7))
                        .frame(width: 3, height: 16)
                        .offset(x: max(0, theoWidth - 1.5))

                    // Experimental fill bar
                    let expWidth = geo.size.width * CGFloat(bar.frequencyPercentage / 100.0)
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [Color.quantumGreen, Color.quantumCyan],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: max(0, expWidth))
                }
            }
            .frame(height: 12)
        }
        .padding(10)
        .background(Color.white.opacity(0.03))
        .cornerRadius(8)
    }
}
