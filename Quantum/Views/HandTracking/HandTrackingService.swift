import Foundation
import AVFoundation
import Vision
import Combine
import SwiftUI

/// Manages front-camera video capture and Apple Vision hand pose detection
/// for touch-free gestures (pinch to select, air-drag, Bloch sphere air-rotation).
public final class HandTrackingService: NSObject, ObservableObject, AVCaptureVideoDataOutputSampleBufferDelegate, @unchecked Sendable {
    @Published public var isRunning: Bool = false
    @Published public var hasCameraPermission: Bool = false
    @Published public var isPinching: Bool = false
    @Published public var handCenter: CGPoint = .zero
    @Published public var pinchLocation: CGPoint = .zero
    @Published public var gestureDelta: CGPoint = .zero
    @Published public var lastGestureAction: String = "Tracking ready"

    private let captureSession = AVCaptureSession()
    private let videoOutput = AVCaptureVideoDataOutput()
    private let sessionQueue = DispatchQueue(label: "com.quantum.handtracking.session")
    private var previousPinchLoc: CGPoint? = nil

    public override init() {
        super.init()
    }

    public func toggleTracking() {
        if isRunning {
            stopTracking()
        } else {
            startTracking()
        }
    }

    public func startTracking() {
        checkPermissionAndSetup()
    }

    public func stopTracking() {
        sessionQueue.async { [weak self] in
            guard let self = self else { return }
            if self.captureSession.isRunning {
                self.captureSession.stopRunning()
            }
            DispatchQueue.main.async {
                self.isRunning = false
                self.isPinching = false
                self.previousPinchLoc = nil
            }
        }
    }

    private func checkPermissionAndSetup() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            self.hasCameraPermission = true
            setupAndStartSession()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                DispatchQueue.main.async {
                    self?.hasCameraPermission = granted
                    if granted {
                        self?.setupAndStartSession()
                    }
                }
            }
        default:
            self.hasCameraPermission = false
        }
    }

    private func setupAndStartSession() {
        sessionQueue.async { [weak self] in
            guard let self = self else { return }
            guard !self.captureSession.isRunning else { return }

            self.captureSession.beginConfiguration()
            self.captureSession.sessionPreset = .vga640x480

            if let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front) ?? AVCaptureDevice.default(for: .video) {
                do {
                    let input = try AVCaptureDeviceInput(device: device)
                    if self.captureSession.canAddInput(input) {
                        self.captureSession.addInput(input)
                    }

                    if self.captureSession.canAddOutput(self.videoOutput) {
                        self.videoOutput.alwaysDiscardsLateVideoFrames = true
                        self.videoOutput.setSampleBufferDelegate(self, queue: DispatchQueue(label: "com.quantum.handtracking.processing"))
                        self.captureSession.addOutput(self.videoOutput)
                    }
                } catch {
                    print("Error setting up hand camera: \(error)")
                }
            }

            self.captureSession.commitConfiguration()
            self.captureSession.startRunning()

            DispatchQueue.main.async {
                self.isRunning = self.captureSession.isRunning
            }
        }
    }

    // MARK: - AVCaptureVideoDataOutputSampleBufferDelegate

    public func captureOutput(
        _ output: AVCaptureOutput,
        didOutput sampleBuffer: CMSampleBuffer,
        from connection: AVCaptureConnection
    ) {
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }

        let request = VNDetectHumanHandPoseRequest()
        request.maximumHandCount = 1

        let handler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer, orientation: .upMirrored, options: [:])
        do {
            try handler.perform([request])
            guard let observation = request.results?.first else {
                DispatchQueue.main.async { [weak self] in
                    self?.isPinching = false
                    self?.previousPinchLoc = nil
                }
                return
            }

            let thumbPoints = try observation.recognizedPoints(.thumb)
            let indexPoints = try observation.recognizedPoints(.indexFinger)

            guard let thumbTip = thumbPoints[.thumbTip], thumbTip.confidence > 0.3,
                  let indexTip = indexPoints[.indexTip], indexTip.confidence > 0.3 else {
                DispatchQueue.main.async { [weak self] in
                    self?.isPinching = false
                }
                return
            }

            let thumbLoc = CGPoint(x: thumbTip.location.x, y: 1.0 - thumbTip.location.y)
            let indexLoc = CGPoint(x: indexTip.location.x, y: 1.0 - indexTip.location.y)

            let dx = thumbLoc.x - indexLoc.x
            let dy = thumbLoc.y - indexLoc.y
            let dist = sqrt(dx * dx + dy * dy)

            let midPoint = CGPoint(x: (thumbLoc.x + indexLoc.x) / 2.0, y: (thumbLoc.y + indexLoc.y) / 2.0)
            let isPinch = dist < 0.08

            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                var delta = CGPoint.zero
                if let prev = self.previousPinchLoc, isPinch {
                    delta = CGPoint(x: (midPoint.x - prev.x) * 100.0, y: (midPoint.y - prev.y) * 100.0)
                }

                self.isPinching = isPinch
                self.pinchLocation = midPoint
                self.gestureDelta = delta
                self.previousPinchLoc = isPinch ? midPoint : nil

                if isPinch {
                    self.lastGestureAction = "Pinch active (air-drag / rotate)"
                } else {
                    self.lastGestureAction = "Hand detected"
                }
            }
        } catch {
            // Vision processing error
        }
    }
}
