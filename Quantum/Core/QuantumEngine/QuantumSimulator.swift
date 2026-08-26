import Foundation
import Combine
import SwiftUI

/// Core Quantum Simulator managing circuit construction, state evolution, step playback, and measurements.
public final class QuantumSimulator: ObservableObject {
    // MARK: - Published Properties

    /// Active editable quantum circuit
    @Published public var circuit: QuantumCircuit {
        didSet {
            recalculateSimulation()
        }
    }

    /// Complete timeline simulation result containing states and transitions for every step
    @Published public private(set) var simulationResult: CircuitSimulationResult

    /// Current step in playback [0 ... simulationResult.states.count - 1]
    @Published public var currentStepIndex: Int = 0

    /// Is auto playback running
    @Published public var isPlaying: Bool = false

    /// Playback speed in seconds per step
    @Published public var playbackSpeed: Double = 1.0

    /// Selected qubit for 3D Bloch sphere view (0 to numQubits - 1)
    @Published public var selectedBlochQubit: Int = 0

    /// Selected gate in the circuit grid for detail inspection
    @Published public var selectedCircuitGate: CircuitGateInstance? = nil

    /// Multi-shot experiment outcome
    @Published public var latestShotResult: MultiQubitShotResult? = nil

    /// Single shot collapsed state banner visibility
    @Published public var collapsedKetBanner: String? = nil

    // Single-qubit backward compatibility
    @Published public private(set) var currentState: QuantumState = .zero
    @Published public private(set) var previousState: QuantumState? = nil
    @Published public private(set) var gateHistory: [QuantumGate] = []
    @Published public private(set) var lastMeasurement: MeasurementOutcome? = nil
    @Published public private(set) var lastAppliedGate: QuantumGate? = nil
    @Published public private(set) var multiShotResult: MultiShotResult? = nil

    // Undo / Redo history
    private var undoStack: [QuantumCircuit] = []
    private var redoStack: [QuantumCircuit] = []

    private var playbackTimer: AnyCancellable?
    private let measurementEngine: MeasurementEngine

    // MARK: - Initialization

    public init(
        numQubits: Int = 1,
        measurementEngine: MeasurementEngine = .shared
    ) {
        let initialCircuit = QuantumCircuit(numQubits: numQubits, maxTimeSteps: 6)
        self.circuit = initialCircuit
        self.measurementEngine = measurementEngine
        self.simulationResult = initialCircuit.simulate()
        self.currentStepIndex = 0
        syncSingleQubitState()
    }

    // MARK: - Current State Accessors

    /// The exact QuantumStateVector at the active playback step
    public var currentStateVector: QuantumStateVector {
        guard currentStepIndex < simulationResult.states.count else {
            return simulationResult.finalState
        }
        return simulationResult.states[currentStepIndex]
    }

    /// The active step transition (BEFORE → GATE → AFTER)
    public var currentTransition: StepTransition? {
        if currentStepIndex == 0 {
            return simulationResult.transitions.first
        }
        let transitionIdx = currentStepIndex - 1
        guard transitionIdx < simulationResult.transitions.count else { return nil }
        return simulationResult.transitions[transitionIdx]
    }

    /// The 3D Bloch vector for the currently selected qubit
    public var currentBlochVector: BlochVector {
        return currentStateVector.blochVector(forQubit: selectedBlochQubit)
    }

    // MARK: - Simulation Update

    private func recalculateSimulation() {
        let res = circuit.simulate()
        self.simulationResult = res
        if currentStepIndex >= res.states.count {
            currentStepIndex = max(0, res.states.count - 1)
        }
        syncSingleQubitState()
    }

    private func syncSingleQubitState() {
        if circuit.numQubits == 1 && currentStateVector.amplitudes.count >= 2 {
            self.currentState = QuantumState(
                alpha: currentStateVector.amplitudes[0],
                beta: currentStateVector.amplitudes[1]
            )
        }
    }

    // MARK: - Circuit Modification & Undo/Redo

    private func pushUndo() {
        undoStack.append(circuit)
        if undoStack.count > 30 { undoStack.removeFirst() }
        redoStack.removeAll()
    }

    public var canUndo: Bool { !undoStack.isEmpty }
    public var canRedo: Bool { !redoStack.isEmpty }

    public func undo() {
        guard let prev = undoStack.popLast() else { return }
        redoStack.append(circuit)
        circuit = prev
    }

    public func redo() {
        guard let next = redoStack.popLast() else { return }
        undoStack.append(circuit)
        circuit = next
    }

    public func setNumQubits(_ count: Int) {
        let clamped = min(8, max(1, count))
        guard clamped != circuit.numQubits else { return }
        pushUndo()
        circuit.numQubits = clamped
        if selectedBlochQubit >= clamped {
            selectedBlochQubit = 0
        }
    }

    public func addGate(
        _ gate: QuantumGate,
        atQubit targetQubit: Int,
        timeStep: Int,
        controlQubit: Int? = nil,
        secondQubit: Int? = nil,
        parameter: Double? = nil
    ) {
        pushUndo()
        circuit.addGate(
            gate,
            atQubit: targetQubit,
            timeStep: timeStep,
            controlQubit: controlQubit,
            secondQubit: secondQubit,
            parameter: parameter
        )
        currentStepIndex = min(timeStep + 1, simulationResult.states.count - 1)
        syncSingleQubitState()
    }

    public func removeGate(id: UUID) {
        pushUndo()
        circuit.removeGate(id: id)
    }

    public func removeGate(atQubit qubit: Int, timeStep: Int) {
        pushUndo()
        circuit.removeGate(atQubit: qubit, timeStep: timeStep)
    }

    public func clearCircuit() {
        pushUndo()
        circuit.clear()
        currentStepIndex = 0
        collapsedKetBanner = nil
        latestShotResult = nil
    }

    public func loadPreset(_ preset: QuantumCircuit) {
        pushUndo()
        circuit = preset
        currentStepIndex = 0
        collapsedKetBanner = nil
        latestShotResult = nil
    }

    // MARK: - Playback Timeline Controls

    public func stepPrevious() {
        pause()
        if currentStepIndex > 0 {
            currentStepIndex -= 1
            syncSingleQubitState()
        }
    }

    public func stepNext() {
        pause()
        if currentStepIndex < simulationResult.states.count - 1 {
            currentStepIndex += 1
            syncSingleQubitState()
        }
    }

    public func restart() {
        pause()
        currentStepIndex = 0
        syncSingleQubitState()
    }

    public func jumpToStep(_ step: Int) {
        pause()
        currentStepIndex = min(max(0, step), simulationResult.states.count - 1)
        syncSingleQubitState()
    }

    public func togglePlay() {
        if isPlaying {
            pause()
        } else {
            play()
        }
    }

    public func play() {
        isPlaying = true
        if currentStepIndex >= simulationResult.states.count - 1 {
            currentStepIndex = 0
        }

        playbackTimer?.cancel()
        playbackTimer = Timer.publish(every: playbackSpeed, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self else { return }
                if self.currentStepIndex < self.simulationResult.states.count - 1 {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        self.currentStepIndex += 1
                        self.syncSingleQubitState()
                    }
                } else {
                    self.pause()
                }
            }
    }

    public func pause() {
        isPlaying = false
        playbackTimer?.cancel()
        playbackTimer = nil
    }

    // MARK: - Measurement & Shots

    @discardableResult
    public func measure() -> MeasurementOutcome {
        let outcome = measurementEngine.measure(state: currentState)
        self.lastMeasurement = outcome
        self.currentState = outcome.collapsedState
        self.collapsedKetBanner = "Measurement collapsed state to |\(outcome.measuredBit)⟩"
        return outcome
    }

    public func runShotsExperiment(shots: Int = 1000) -> MultiQubitShotResult {
        let result = measurementEngine.sampleShots(state: currentStateVector, shots: shots)
        self.latestShotResult = result
        if circuit.numQubits == 1 {
            self.multiShotResult = measurementEngine.runShots(state: currentState, shots: shots)
        }
        return result
    }

    public func measureAndCollapse() {
        let (ket, collapsed) = measurementEngine.collapseState(state: currentStateVector)
        self.collapsedKetBanner = "Wavefunction collapsed to \(ket) with 100% certainty!"

        if circuit.numQubits == 1 && collapsed.amplitudes.count >= 2 {
            let bit = ket.contains("1") ? 1 : 0
            self.currentState = (bit == 0) ? .zero : .one
            self.lastMeasurement = MeasurementOutcome(
                measuredBit: bit,
                collapsedState: self.currentState,
                preMeasurementState: self.currentState,
                prob0: currentStateVector.probabilities[0].probability,
                prob1: currentStateVector.probabilities[1].probability
            )
        }
    }

    // Single-qubit direct apply support
    @discardableResult
    public func apply(gate: QuantumGate) -> QuantumState {
        let nextStep = circuit.gates.map(\.timeStep).max().map { $0 + 1 } ?? 0
        addGate(gate, atQubit: 0, timeStep: nextStep)
        currentStepIndex = simulationResult.states.count - 1
        syncSingleQubitState()
        return currentState
    }

    public func reset() {
        clearCircuit()
    }
}
