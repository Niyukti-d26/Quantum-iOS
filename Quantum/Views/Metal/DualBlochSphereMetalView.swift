import SwiftUI

/// Dual 3D Metal Bloch Sphere container rendering Qubit A (Alice) and Qubit B (Bob)
/// with an animated glowing quantum entanglement energy tether
public struct DualBlochSphereMetalView: View {
    public let state: TwoQubitState
    public let isTetherFlaring: Bool
    public var height: CGFloat = 280

    @State private var tetherPhase: CGFloat = 0.0

    public init(state: TwoQubitState, isTetherFlaring: Bool = false, height: CGFloat = 280) {
        self.state = state
        self.isTetherFlaring = isTetherFlaring
        self.height = height
    }

    public var body: some View {
        ZStack {
            // Background Dark Quantum Void
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(
                    RadialGradient(
                        colors: [
                            Color(red: 0.05, green: 0.10, blue: 0.22),
                            Color(red: 0.02, green: 0.03, blue: 0.08)
                        ],
                        center: .center,
                        startRadius: 40,
                        endRadius: 350
                    )
                )

            // Connecting Quantum Entanglement Beam / Tether
            if state.isEntangled {
                EntanglementBeamView(isFlaring: isTetherFlaring, phase: tetherPhase)
                    .padding(.horizontal, 80)
            }

            // Dual 3D Metal Bloch Spheres
            HStack(spacing: 24) {
                // Qubit A (Alice) Viewport
                VStack(spacing: 6) {
                    HStack(spacing: 6) {
                        Circle()
                            .fill(Color.quantumCyan)
                            .frame(width: 8, height: 8)
                        Text("QUBIT A (Alice)")
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .foregroundColor(.quantumCyan)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Capsule().fill(Color.black.opacity(0.6)))

                    ZStack {
                        MetalBlochSphereView(blochVector: state.blochVectorA)
                            .cornerRadius(16)

                        VStack {
                            Text("|0⟩_A")
                                .font(.system(size: 9, weight: .bold, design: .monospaced))
                                .foregroundColor(.quantumCyan.opacity(0.8))
                                .padding(.top, 4)
                            Spacer()
                            Text("|1⟩_A")
                                .font(.system(size: 9, weight: .bold, design: .monospaced))
                                .foregroundColor(.quantumPurple.opacity(0.8))
                                .padding(.bottom, 4)
                        }
                    }
                }
                .frame(maxWidth: .infinity)

                // Center Entanglement Status Badge
                VStack(spacing: 6) {
                    ZStack {
                        Circle()
                            .fill(state.isEntangled ? Color.quantumPurple.opacity(0.3) : Color.white.opacity(0.08))
                            .frame(width: 44, height: 44)
                            .overlay(
                                Circle()
                                    .stroke(state.isEntangled ? Color.quantumPurple : Color.white.opacity(0.2), lineWidth: 1.5)
                            )
                            .scaleEffect(isTetherFlaring ? 1.25 : 1.0)
                            .animation(.spring(response: 0.3, dampingFraction: 0.5), value: isTetherFlaring)

                        Image(systemName: state.isEntangled ? "bolt.horizontal.fill" : "bolt.slash.fill")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(state.isEntangled ? .quantumCyan : .white.opacity(0.4))
                    }

                    Text(state.isEntangled ? "ENTANGLED" : "SEPARABLE")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .foregroundColor(state.isEntangled ? .quantumCyan : .white.opacity(0.5))

                    Text("\(state.entanglementPercentage)%")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundColor(.white)
                }
                .frame(width: 80)

                // Qubit B (Bob) Viewport
                VStack(spacing: 6) {
                    HStack(spacing: 6) {
                        Circle()
                            .fill(Color.quantumPurple)
                            .frame(width: 8, height: 8)
                        Text("QUBIT B (Bob)")
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .foregroundColor(.quantumPurple)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Capsule().fill(Color.black.opacity(0.6)))

                    ZStack {
                        MetalBlochSphereView(blochVector: state.blochVectorB)
                            .cornerRadius(16)

                        VStack {
                            Text("|0⟩_B")
                                .font(.system(size: 9, weight: .bold, design: .monospaced))
                                .foregroundColor(.quantumCyan.opacity(0.8))
                                .padding(.top, 4)
                            Spacer()
                            Text("|1⟩_B")
                                .font(.system(size: 9, weight: .bold, design: .monospaced))
                                .foregroundColor(.quantumPurple.opacity(0.8))
                                .padding(.bottom, 4)
                        }
                    }
                }
                .frame(maxWidth: .infinity)
            }
            .padding(14)
        }
        .frame(height: height)
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [
                            state.isEntangled ? Color.quantumCyan.opacity(0.5) : Color.white.opacity(0.1),
                            state.isEntangled ? Color.quantumPurple.opacity(0.5) : Color.white.opacity(0.05)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.5
                )
        )
        .shadow(color: state.isEntangled ? Color.quantumPurple.opacity(0.2) : Color.black.opacity(0.4), radius: 14)
        .onAppear {
            withAnimation(.linear(duration: 3.0).repeatForever(autoreverses: false)) {
                tetherPhase = 1.0
            }
        }
    }
}

/// Animated quantum beam component
private struct EntanglementBeamView: View {
    let isFlaring: Bool
    let phase: CGFloat

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Background Glow Ribbon
                Path { path in
                    path.move(to: CGPoint(x: 0, y: geo.size.height / 2))
                    path.addLine(to: CGPoint(x: geo.size.width, y: geo.size.height / 2))
                }
                .stroke(
                    LinearGradient(
                        colors: [Color.quantumCyan.opacity(0.2), Color.quantumPurple.opacity(0.6), Color.quantumCyan.opacity(0.2)],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    lineWidth: isFlaring ? 16 : 8
                )
                .blur(radius: isFlaring ? 10 : 4)

                // Laser Beam Core
                Path { path in
                    path.move(to: CGPoint(x: 0, y: geo.size.height / 2))
                    path.addLine(to: CGPoint(x: geo.size.width, y: geo.size.height / 2))
                }
                .stroke(
                    LinearGradient(
                        colors: [Color.quantumCyan, Color.white, Color.quantumPurple],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    style: StrokeStyle(lineWidth: isFlaring ? 4 : 2, dash: [8, 4], dashPhase: phase * 24)
                )
                .shadow(color: Color.quantumCyan, radius: 6)
            }
        }
        .frame(height: 24)
    }
}
