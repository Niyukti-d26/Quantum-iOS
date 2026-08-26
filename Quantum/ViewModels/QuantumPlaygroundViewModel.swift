import Foundation
import Combine
import SwiftUI

/// Main ViewModel coordinating the Quantum Circuit Builder, Step-by-Step Playback,
/// 3D Bloch Sphere, Before-Gate-After math, Measurement Lab, and Hand Tracking.
public final class QuantumPlaygroundViewModel: ObservableObject {
    // MARK: - Published Properties

    @Published public var simulator: QuantumSimulator
    @Published public var selectedGateForPlacement: QuantumGate? = nil
    @Published public var inspectedGate: QuantumGate? = nil
    @Published public var showGateInspector: Bool = false
    @Published public var showMultiShotModal: Bool = false
    @Published public var showMultiShotSheet: Bool = false
    @Published public var showPresetPicker: Bool = false
    @Published public var isHandTrackingEnabled: Bool = false
    @Published public var selectedShotsCount: Int = 1000

    // Educational feed & AI commentary
    @Published public var educationalCommentary: String = "Quantum Playground ready. Place gates on qubits or pick a preset algorithm to begin."
    @Published public var aiFeedbackText: String = "Welcome to the Quantum Playground. Apply gates to watch the 3D Bloch sphere evolve in real time."
    @Published public var isCollapsedBannerVisible: Bool = false

    public let coreGates: [QuantumGate] = QuantumGate.coreGates
    public let allGates: [QuantumGate] = QuantumGate.allAvailableGates
    public var availableGates: [QuantumGate] { allGates }

    private var cancellables = Set<AnyCancellable>()

    // MARK: - Initialization

    public init(
        simulator: QuantumSimulator = QuantumSimulator(numQubits: 2)
    ) {
        self.simulator = simulator

        // Listen for simulator state changes to update educational commentary
        simulator.$currentStepIndex
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.updateEducationalFeedback()
            }
            .store(in: &cancellables)

        simulator.$collapsedKetBanner
            .receive(on: DispatchQueue.main)
            .sink { [weak self] banner in
                if banner != nil {
                    self?.isCollapsedBannerVisible = true
                }
            }
            .store(in: &cancellables)

        simulator.$lastMeasurement
            .receive(on: DispatchQueue.main)
            .sink { [weak self] outcome in
                if let out = outcome {
                    self?.isCollapsedBannerVisible = true
                    self?.aiFeedbackText = "Qubit measured: collapsed to |\(out.measuredBit)⟩ with Born rule."
                }
            }
            .store(in: &cancellables)
    }

    // MARK: - Convenience Accessors

    public var numQubits: Int {
        get { simulator.circuit.numQubits }
        set { simulator.setNumQubits(newValue) }
    }

    public var currentStateVector: QuantumStateVector {
        simulator.currentStateVector
    }

    public var currentState: QuantumState {
        simulator.currentState
    }

    public var currentBlochVector: BlochVector {
        simulator.currentBlochVector
    }

    public var currentTransition: StepTransition? {
        simulator.currentTransition
    }

    public var simulationResult: CircuitSimulationResult {
        simulator.simulationResult
    }

    public var isPlaying: Bool {
        simulator.isPlaying
    }

    public var currentStepIndex: Int {
        simulator.currentStepIndex
    }

    public var canUndo: Bool { simulator.canUndo }
    public var canRedo: Bool { simulator.canRedo }

    public var lastOutcome: MeasurementOutcome? {
        simulator.lastMeasurement
    }

    // MARK: - Circuit Editing Actions

    public func placeGate(
        _ gate: QuantumGate,
        atQubit qubit: Int,
        timeStep: Int,
        controlQubit: Int? = nil,
        secondQubit: Int? = nil
    ) {
        simulator.addGate(
            gate,
            atQubit: qubit,
            timeStep: timeStep,
            controlQubit: controlQubit,
            secondQubit: secondQubit
        )
        selectedGateForPlacement = nil
        HapticFeedback.light()
    }

    public func applyGate(_ gate: QuantumGate) {
        simulator.apply(gate: gate)
        HapticFeedback.light()
    }

    public func removeGate(atQubit qubit: Int, timeStep: Int) {
        simulator.removeGate(atQubit: qubit, timeStep: timeStep)
        HapticFeedback.light()
    }

    public func removeGate(id: UUID) {
        simulator.removeGate(id: id)
        HapticFeedback.light()
    }

    public func clearCircuit() {
        simulator.clearCircuit()
        educationalCommentary = "Circuit cleared. All qubits reset to ground state |0⟩."
        aiFeedbackText = "Qubit reset to ground state |0⟩ (North pole)."
        isCollapsedBannerVisible = false
    }

    public func reset() {
        clearCircuit()
    }

    public func undo() {
        simulator.undo()
    }

    public func redo() {
        simulator.redo()
    }

    public func loadPreset(_ preset: QuantumCircuit, name: String) {
        simulator.loadPreset(preset)
        educationalCommentary = "Loaded preset: \(name). Use Play or Next to step through each gate transformation."
        showPresetPicker = false
        isCollapsedBannerVisible = false
    }

    // MARK: - Playback Actions

    public func stepPrevious() {
        simulator.stepPrevious()
        HapticFeedback.light()
    }

    public func stepNext() {
        simulator.stepNext()
        HapticFeedback.light()
    }

    public func togglePlay() {
        simulator.togglePlay()
        HapticFeedback.medium()
    }

    public func restart() {
        simulator.restart()
        HapticFeedback.light()
    }

    public func jumpToStep(_ step: Int) {
        simulator.jumpToStep(step)
    }

    // MARK: - Measurements & Shots

    public func runShots(shots: Int = 1000) {
        _ = simulator.runShotsExperiment(shots: shots)
        showMultiShotModal = true
        showMultiShotSheet = true
        HapticFeedback.success()
    }

    public func measure() {
        measureAndCollapse()
    }

    public func measureAndCollapse() {
        simulator.measureAndCollapse()
        HapticFeedback.success()
    }

    public func inspectGate(_ gate: QuantumGate) {
        self.inspectedGate = gate
        self.showGateInspector = true
    }

    // MARK: - Educational Commentary Generator

    private func updateEducationalFeedback() {
        if let transition = simulator.currentTransition {
            self.educationalCommentary = transition.educationalSummary
            self.aiFeedbackText = transition.educationalSummary
        } else {
            let notation = simulator.currentStateVector.diracNotation()
            self.educationalCommentary = "Step \(simulator.currentStepIndex): State |ψ⟩ = \(notation)"
            self.aiFeedbackText = "State: |ψ⟩ = \(notation)"
        }
    }
}
