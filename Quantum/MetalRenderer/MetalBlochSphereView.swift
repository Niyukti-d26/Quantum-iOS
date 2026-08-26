import SwiftUI
import MetalKit

#if os(macOS)
import AppKit

/// Custom MTKView subclass for macOS handling mouse drag orbit and scroll/pinch zoom
public final class InteractiveMetalBlochSphereNSView: MTKView {
    public var renderer: BlochSphereRenderer?
    private var lastMousePoint: CGPoint = .zero

    public override var acceptsFirstResponder: Bool { true }

    public override func mouseDown(with event: NSEvent) {
        lastMousePoint = convert(event.locationInWindow, from: nil)
        if event.clickCount == 2 {
            renderer?.resetCamera()
        }
    }

    public override func mouseDragged(with event: NSEvent) {
        guard let renderer = renderer else { return }
        let currentPoint = convert(event.locationInWindow, from: nil)
        let deltaX = Float(currentPoint.x - lastMousePoint.x)
        let deltaY = Float(currentPoint.y - lastMousePoint.y)

        renderer.panCamera(deltaX: deltaX, deltaY: deltaY)
        lastMousePoint = currentPoint
    }

    public override func scrollWheel(with event: NSEvent) {
        guard let renderer = renderer else { return }
        let zoomFactor: Float = event.deltaY > 0 ? 1.05 : 0.95
        renderer.zoomCamera(scaleMultiplier: zoomFactor)
    }

    public override func magnify(with event: NSEvent) {
        guard let renderer = renderer else { return }
        let factor = Float(1.0 + event.magnification)
        renderer.zoomCamera(scaleMultiplier: factor)
    }
}

/// SwiftUI NSViewRepresentable wrapper for the 3D Metal Bloch Sphere on macOS
public struct MetalBlochSphereView: NSViewRepresentable {
    public let blochVector: BlochVector

    public init(blochVector: BlochVector) {
        self.blochVector = blochVector
    }

    public func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    public func makeNSView(context: Context) -> InteractiveMetalBlochSphereNSView {
        let mtkView = InteractiveMetalBlochSphereNSView()
        mtkView.preferredFramesPerSecond = 60
        mtkView.enableSetNeedsDisplay = false
        mtkView.isPaused = false

        if let renderer = BlochSphereRenderer(metalView: mtkView) {
            context.coordinator.renderer = renderer
            mtkView.renderer = renderer
            renderer.targetBlochVector = blochVector
        }

        return mtkView
    }

    public func updateNSView(_ nsView: InteractiveMetalBlochSphereNSView, context: Context) {
        context.coordinator.renderer?.targetBlochVector = blochVector
        nsView.renderer?.targetBlochVector = blochVector
    }

    public final class Coordinator: NSObject {
        var parent: MetalBlochSphereView
        var renderer: BlochSphereRenderer?

        init(_ parent: MetalBlochSphereView) {
            self.parent = parent
        }
    }
}

#elseif os(iOS)
import UIKit

/// SwiftUI UIViewRepresentable wrapper for the 3D Metal Bloch Sphere on iOS
public struct MetalBlochSphereView: UIViewRepresentable {
    public let blochVector: BlochVector

    public init(blochVector: BlochVector) {
        self.blochVector = blochVector
    }

    public func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    public func makeUIView(context: Context) -> MTKView {
        let mtkView = MTKView()
        mtkView.preferredFramesPerSecond = 60
        mtkView.enableSetNeedsDisplay = false
        mtkView.isPaused = false
        mtkView.backgroundColor = .clear

        if let renderer = BlochSphereRenderer(metalView: mtkView) {
            context.coordinator.renderer = renderer
            renderer.targetBlochVector = blochVector
        }

        let panGesture = UIPanGestureRecognizer(
            target: context.coordinator,
            action: #selector(Coordinator.handlePan(_:))
        )
        mtkView.addGestureRecognizer(panGesture)

        let pinchGesture = UIPinchGestureRecognizer(
            target: context.coordinator,
            action: #selector(Coordinator.handlePinch(_:))
        )
        mtkView.addGestureRecognizer(pinchGesture)

        let doubleTapGesture = UITapGestureRecognizer(
            target: context.coordinator,
            action: #selector(Coordinator.handleDoubleTap(_:))
        )
        doubleTapGesture.numberOfTapsRequired = 2
        mtkView.addGestureRecognizer(doubleTapGesture)

        return mtkView
    }

    public func updateUIView(_ uiView: MTKView, context: Context) {
        context.coordinator.renderer?.targetBlochVector = blochVector
    }

    public final class Coordinator: NSObject {
        var parent: MetalBlochSphereView
        var renderer: BlochSphereRenderer?
        private var lastPanTranslation: CGPoint = .zero

        init(_ parent: MetalBlochSphereView) {
            self.parent = parent
        }

        @objc func handlePan(_ gesture: UIPanGestureRecognizer) {
            guard let renderer = renderer else { return }
            switch gesture.state {
            case .began:
                lastPanTranslation = gesture.translation(in: gesture.view)
            case .changed:
                let translation = gesture.translation(in: gesture.view)
                let deltaX = Float(translation.x - lastPanTranslation.x)
                let deltaY = Float(translation.y - lastPanTranslation.y)
                renderer.panCamera(deltaX: deltaX, deltaY: deltaY)
                lastPanTranslation = translation
            case .ended, .cancelled:
                lastPanTranslation = .zero
            default:
                break
            }
        }

        @objc func handlePinch(_ gesture: UIPinchGestureRecognizer) {
            guard let renderer = renderer else { return }
            if gesture.state == .changed {
                let scale = Float(gesture.scale)
                renderer.zoomCamera(scaleMultiplier: scale)
                gesture.scale = 1.0
            }
        }

        @objc func handleDoubleTap(_ gesture: UITapGestureRecognizer) {
            renderer?.resetCamera()
        }
    }
}
#endif
