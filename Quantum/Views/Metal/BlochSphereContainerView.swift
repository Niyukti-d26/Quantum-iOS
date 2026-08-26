import SwiftUI

/// Container wrapping the 3D Metal Bloch Sphere with HUD overlay badges and coordinate labels
public struct BlochSphereContainerView: View {
    public let blochVector: BlochVector
    public var height: CGFloat = 280

    public init(blochVector: BlochVector, height: CGFloat = 280) {
        self.blochVector = blochVector
        self.height = height
    }

    public var body: some View {
        ZStack {
            // Background Quantum Grid Gradient
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(
                    RadialGradient(
                        colors: [
                            Color(red: 0.06, green: 0.12, blue: 0.24),
                            Color(red: 0.02, green: 0.04, blue: 0.09)
                        ],
                        center: .center,
                        startRadius: 20,
                        endRadius: 200
                    )
                )

            // Native Metal 3D View
            MetalBlochSphereView(blochVector: blochVector)
                .cornerRadius(20)

            // Coordinate Pole Badges & Labels Overlay
            VStack {
                // North Pole Label (|0⟩)
                HStack {
                    Spacer()
                    PoleLabel(symbol: "|0⟩", axis: "+Z (North)", color: .quantumCyan)
                    Spacer()
                }
                .padding(.top, 10)

                Spacer()

                // Equator Axis Markers
                HStack {
                    AxisBadge(label: "|-⟩ (-X)", color: .red.opacity(0.8))
                    Spacer()
                    AxisBadge(label: "|+⟩ (+X)", color: .quantumCyan)
                }
                .padding(.horizontal, 16)

                Spacer()

                // South Pole Label (|1⟩)
                HStack {
                    Spacer()
                    PoleLabel(symbol: "|1⟩", axis: "-Z (South)", color: .quantumPurple)
                    Spacer()
                }
                .padding(.bottom, 10)
            }

            // Gesture hint badge
            VStack {
                HStack {
                    HStack(spacing: 6) {
                        Image(systemName: "hand.draw")
                            .font(.system(size: 10))
                        Text("Drag to orbit • Pinch to zoom")
                            .font(.system(size: 10, weight: .medium))
                    }
                    .foregroundColor(.white.opacity(0.6))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(Color.black.opacity(0.5)))

                    Spacer()
                }
                .padding(10)

                Spacer()
            }
        }
        .frame(height: height)
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [Color.quantumCyan.opacity(0.4), Color.quantumPurple.opacity(0.3), Color.white.opacity(0.05)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.5
                )
        )
        .shadow(color: Color.quantumCyan.opacity(0.15), radius: 12, x: 0, y: 4)
    }
}

private struct PoleLabel: View {
    let symbol: String
    let axis: String
    let color: Color

    var body: some View {
        HStack(spacing: 4) {
            Text(symbol)
                .font(.system(size: 12, weight: .bold, design: .monospaced))
                .foregroundColor(color)
            Text("(\(axis))")
                .font(.system(size: 9, weight: .medium))
                .foregroundColor(.white.opacity(0.6))
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 3)
        .background(Capsule().fill(Color.black.opacity(0.65)))
        .overlay(Capsule().stroke(color.opacity(0.5), lineWidth: 0.8))
    }
}

private struct AxisBadge: View {
    let label: String
    let color: Color

    var body: some View {
        Text(label)
            .font(.system(size: 9, weight: .bold, design: .monospaced))
            .foregroundColor(color)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(Capsule().fill(Color.black.opacity(0.55)))
    }
}
