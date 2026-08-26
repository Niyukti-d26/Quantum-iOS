import SwiftUI

/// Animated banner showing measurement outcomes or tutorial step feedback
public struct MeasurementCollapseBanner: View {
    public let outcome: MeasurementOutcome
    public let onDismiss: () -> Void

    public init(outcome: MeasurementOutcome, onDismiss: @escaping () -> Void) {
        self.outcome = outcome
        self.onDismiss = onDismiss
    }

    public var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(outcome.measuredBit == 0 ? Color.quantumCyan : Color.quantumPurple)
                    .frame(width: 42, height: 42)
                    .shadow(color: (outcome.measuredBit == 0 ? Color.quantumCyan : Color.quantumPurple).opacity(0.6), radius: 8)

                Text("|\(outcome.measuredBit)⟩")
                    .font(.system(size: 18, weight: .bold, design: .monospaced))
                    .foregroundColor(.black)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text("Wavefunction Collapsed!")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.white)

                Text("Measured state: |\(outcome.measuredBit)⟩ (Prior Prob: \(Int(round((outcome.measuredBit == 0 ? outcome.prob0 : outcome.prob1) * 100)))%)")
                    .font(.system(size: 11, weight: .regular))
                    .foregroundColor(.white.opacity(0.8))
            }

            Spacer()

            Button(action: onDismiss) {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 20))
                    .foregroundColor(.white.opacity(0.6))
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color(red: 0.08, green: 0.12, blue: 0.22).opacity(0.95))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(outcome.measuredBit == 0 ? Color.quantumCyan : Color.quantumPurple, lineWidth: 1.5)
        )
        .shadow(color: Color.black.opacity(0.4), radius: 10, x: 0, y: 4)
        .transition(.move(edge: .top).combined(with: .opacity))
    }
}
