import Foundation

/// Protocol defining the AI Educational Assistant interface
public protocol AIExplanationServiceProtocol: Sendable {
    func explainGateAction(gate: QuantumGate, fromState: QuantumState, toState: QuantumState) -> String
    func explainMeasurement(outcome: MeasurementOutcome) -> String
    func explainConceptAnalogy(concept: Concept) -> String
    func askQuestion(prompt: String, currentState: QuantumState) async -> String
}

/// Educational AI Assistant providing concise, pedagogical insights
public final class AIExplanationService: AIExplanationServiceProtocol, @unchecked Sendable {
    public static let shared = AIExplanationService()

    public init() {}

    /// Explains the exact mathematical and physical effect of applying a gate
    public func explainGateAction(gate: QuantumGate, fromState: QuantumState, toState: QuantumState) -> String {
        switch gate.id {
        case "hadamard":
            if fromState.isClose(to: .zero) {
                return "The Hadamard gate split the ground state |0⟩ into an equal 50/50 superposition (|0⟩ + |1⟩)/√2. The state vector rotated 90° to point along the +X axis on the equator."
            } else if fromState.isClose(to: .one) {
                return "The Hadamard gate mapped |1⟩ to ( |0⟩ - |1⟩ )/√2. Notice the relative phase of π (negative sign on |1⟩), placing the vector at the -X axis."
            } else if fromState.isClose(to: .plus) {
                return "Applying Hadamard to |+⟩ created constructive interference for |0⟩ and destructive interference for |1⟩, collapsing the state back to pure |0⟩ (H² = I)."
            } else {
                return "Hadamard performed a 180° rotation around the diagonal (X+Z)/√2 axis, altering amplitudes and relative phase."
            }

        case "pauliX":
            return "The Pauli-X gate rotated the state 180° around the X-axis. It swapped the amplitudes of |0⟩ and |1⟩, acting as a quantum bit-flip NOT gate."

        case "pauliY":
            return "The Pauli-Y gate applied a 180° rotation around the Y-axis, combining a bit flip with a relative imaginary phase factor (±i)."

        case "pauliZ":
            if fromState.isClose(to: .plus) {
                return "The Pauli-Z gate flipped the relative phase of |1⟩ from + to -, rotating the vector 180° across the equator from |+⟩ (+X) to |-⟩ (-X)."
            } else {
                return "The Pauli-Z gate left |0⟩ unaffected and multiplied |1⟩ by -1. Because measurement probabilities only depend on squared magnitudes, P(0) and P(1) remained unchanged!"
            }

        case "phaseS":
            return "The Phase (S) gate applied a +90° (π/2) rotation around the Z-axis, shifting the quantum phase counter-clockwise along the equator."

        case "phaseT":
            return "The T gate added a +45° (π/4) phase angle. Repeated T gates enable universal quantum computation."

        default:
            return "The quantum state was updated via unitary matrix transformation \(gate.name)."
        }
    }

    /// Explains measurement collapse
    public func explainMeasurement(outcome: MeasurementOutcome) -> String {
        let bit = outcome.measuredBit
        let priorProb = bit == 0 ? outcome.prob0 : outcome.prob1
        let percentage = Int(round(priorProb * 100))

        return "Quantum Measurement Triggered: The wave function collapsed into |\(bit)⟩! Prior to observation, the quantum probability of this outcome was \(percentage)%. The delicate superposition has vanished."
    }

    /// Provides conceptual analogy
    public func explainConceptAnalogy(concept: Concept) -> String {
        return concept.aiAnalogyBody
    }

    /// Asynchronous question response (structured for future Gemini API integration)
    public func askQuestion(prompt: String, currentState: QuantumState) async -> String {
        // Mocked educational AI responses for offline prototype; easily connects to Gemini API
        let lower = prompt.lowercased()
        if lower.contains("superposition") {
            return "Superposition is when a qubit's state vector points somewhere other than the North or South poles. It contains non-zero amplitudes for both |0⟩ and |1⟩."
        } else if lower.contains("bloch") {
            return "The Bloch Sphere is a geometric representation of pure 2-level quantum states. The North pole is |0⟩, South is |1⟩, and the equator represents equal superpositions with different phases."
        } else if lower.contains("measurement") || lower.contains("collapse") {
            return "When you measure, the continuous 3D state vector collapses instantaneously to either the +Z (|0⟩) or -Z (|1⟩) axis according to Born's Rule."
        } else {
            return "In quantum mechanics, state |ψ⟩ = α|0⟩ + β|1⟩ evolves unitarily under gates and collapses probabilistically upon measurement."
        }
    }
}
