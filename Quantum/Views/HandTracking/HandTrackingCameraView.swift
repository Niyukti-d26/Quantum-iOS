import SwiftUI

/// Floating picture-in-picture widget with live Vision hand-tracking status,
/// gesture visualizer, and toggle controls.
public struct HandTrackingCameraView: View {
    @ObservedObject public var handService: HandTrackingService

    public init(handService: HandTrackingService) {
        self.handService = handService
    }

    public var body: some View {
        VStack(spacing: 8) {
            HStack {
                HStack(spacing: 6) {
                    Circle()
                        .fill(handService.isRunning ? Color.quantumGreen : Color.red.opacity(0.7))
                        .frame(width: 8, height: 8)

                    Text("HAND TRACKING (VISION)")
                        .font(.system(size: 10, weight: .black, design: .monospaced))
                        .foregroundColor(.white)
                }

                Spacer()

                Button {
                    handService.toggleTracking()
                } label: {
                    Text(handService.isRunning ? "Disable" : "Enable")
                        .font(.system(size: 10, weight: .bold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(handService.isRunning ? Color.red.opacity(0.2) : Color.quantumCyan.opacity(0.2))
                        .foregroundColor(handService.isRunning ? .red : .quantumCyan)
                        .cornerRadius(4)
                }
                .buttonStyle(PlainButtonStyle())
            }

            if handService.isRunning {
                // Tracking Canvas
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.black.opacity(0.6))
                        .frame(height: 90)

                    // Pinch Indicator Dot
                    if handService.pinchLocation != .zero {
                        GeometryReader { geo in
                            ZStack {
                                Circle()
                                    .fill(handService.isPinching ? Color.yellow : Color.quantumCyan)
                                    .frame(width: handService.isPinching ? 18 : 12, height: handService.isPinching ? 18 : 12)
                                    .shadow(color: handService.isPinching ? Color.yellow : Color.quantumCyan, radius: 6)

                                if handService.isPinching {
                                    Circle()
                                        .stroke(Color.white, lineWidth: 2)
                                        .frame(width: 26, height: 26)
                                }
                            }
                            .position(
                                x: handService.pinchLocation.x * geo.size.width,
                                y: handService.pinchLocation.y * geo.size.height
                            )
                        }
                        .frame(height: 90)
                    }

                    // Status Text Overlay
                    VStack {
                        Spacer()
                        HStack {
                            Text(handService.lastGestureAction)
                                .font(.system(size: 9, weight: .medium, design: .monospaced))
                                .foregroundColor(.white.opacity(0.8))
                            Spacer()
                            Text(handService.isPinching ? "PINCH" : "OPEN")
                                .font(.system(size: 9, weight: .bold, design: .monospaced))
                                .foregroundColor(handService.isPinching ? .yellow : .quantumGreen)
                        }
                        .padding(6)
                    }
                }
                .frame(height: 90)

                Text("Pinch thumb & index finger to rotate 3D Bloch sphere or scrub timeline.")
                    .font(.system(size: 9))
                    .foregroundColor(.white.opacity(0.55))
            }
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color(red: 0.06, green: 0.08, blue: 0.15))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(Color.white.opacity(0.12), lineWidth: 1)
                )
        )
    }
}
