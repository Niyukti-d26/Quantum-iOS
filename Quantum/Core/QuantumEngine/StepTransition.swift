import Foundation

/// Represents a change in probability for a single basis state across a gate application.
public struct BasisProbabilityDelta: Identifiable, Equatable, Hashable, Sendable {
    public var id: String { ketString }
    public let ketString: String
    public let beforeProb: Double
    public let afterProb: Double
    public var delta: Double { afterProb - beforeProb }

    public var deltaFormatted: String {
        let percent = delta * 100.0
        if abs(percent) < 0.05 { return "0.0%" }
        let sign = percent > 0 ? "+" : ""
        return String(format: "%@%.1f%%", sign, percent)
    }

    public var beforeFormatted: String {
        return String(format: "%.1f%%", beforeProb * 100.0)
    }

    public var afterFormatted: String {
        return String(format: "%.1f%%", afterProb * 100.0)
    }
}

/// Models the complete BEFORE → GATE → AFTER transformation for student learning.
public struct StepTransition: Identifiable, Equatable, Hashable, Sendable {
    public var id: String { "step_\(stepIndex)" }
    public let stepIndex: Int
    public let beforeState: QuantumStateVector
    public let gateInstance: CircuitGateInstance?
    public let afterState: QuantumStateVector

    public let beforeDirac: String
    public let afterDirac: String
    public let gateTitle: String
    public let gateSymbol: String
    public let gateMatrixString: String
    public let educationalSummary: String
    public let mathematicalFormula: String
    public let targetQubitsDescription: String
    public let probabilityDeltas: [BasisProbabilityDelta]
    public let isEntanglementCreated: Bool

    public init(
        stepIndex: Int,
        beforeState: QuantumStateVector,
        gateInstance: CircuitGateInstance?,
        afterState: QuantumStateVector
    ) {
        self.stepIndex = stepIndex
        self.beforeState = beforeState
        self.gateInstance = gateInstance
        self.afterState = afterState

        self.beforeDirac = beforeState.diracNotation()
        self.afterDirac = afterState.diracNotation()

        if let gateInst = gateInstance {
            self.gateTitle = gateInst.gate.name
            self.gateSymbol = gateInst.gate.symbol
            self.gateMatrixString = gateInst.gate.matrixString
            self.mathematicalFormula = gateInst.gate.latexFormula
            self.targetQubitsDescription = gateInst.displayLabel

            // Generate pedagogical summary of this exact transition
            self.educationalSummary = StepTransition.explainTransition(
                gate: gateInst.gate,
                gateInst: gateInst,
                before: beforeState,
                after: afterState
            )
        } else {
            self.gateTitle = "Initial State"
            self.gateSymbol = "|0⟩"
            self.gateMatrixString = "Identity"
            self.mathematicalFormula = "|00...0⟩"
            self.targetQubitsDescription = "All Qubits in Ground State"
            self.educationalSummary = "Ground State initialization. All qubits are in pure state |0⟩ with 100% deterministic probability."
        }

        // Calculate probability deltas across all relevant states
        let beforeProbs = Dictionary(uniqueKeysWithValues: beforeState.probabilities.map { ($0.ketString, $0.probability) })
        let afterProbs = Dictionary(uniqueKeysWithValues: afterState.probabilities.map { ($0.ketString, $0.probability) })

        let allKets = Array(Set(beforeProbs.keys).union(afterProbs.keys)).sorted()
        self.probabilityDeltas = allKets.compactMap { ket in
            let b = beforeProbs[ket] ?? 0.0
            let a = afterProbs[ket] ?? 0.0
            if b < 1e-4 && a < 1e-4 { return nil }
            return BasisProbabilityDelta(ketString: ket, beforeProb: b, afterProb: a)
        }

        self.isEntanglementCreated = !beforeState.isEntangled && afterState.isEntangled
    }

    private static func explainTransition(
        gate: QuantumGate,
        gateInst: CircuitGateInstance,
        before: QuantumStateVector,
        after: QuantumStateVector
    ) -> String {
        switch gate.type {
        case .hadamard:
            let q = gateInst.targetQubit
            if before.blochVector(forQubit: q).z > 0.95 {
                return "Hadamard created equal quantum superposition on qubit \(q). The state rotated 180° around the X+Z axis from |0⟩ into ( |0⟩ + |1⟩ ) / √2."
            } else if before.blochVector(forQubit: q).z < -0.95 {
                return "Hadamard transformed |1⟩ into the orthogonal superposition state ( |0⟩ - |1⟩ ) / √2 with 50/50 measurement probabilities."
            } else {
                return "Hadamard performed interference on superposition on qubit \(q), rotating amplitudes between basis and superposition axes."
            }
        case .pauliX:
            return "Pauli-X (Quantum NOT) flipped basis amplitudes on qubit \(gateInst.targetQubit), performing a 180° rotation around the X-axis."
        case .pauliY:
            return "Pauli-Y applied a simultaneous bit flip and complex phase shift (±i) on qubit \(gateInst.targetQubit)."
        case .pauliZ:
            return "Pauli-Z flipped the quantum relative phase of state |1⟩ by 180° (π radians) without changing measurement probabilities directly."
        case .phaseS:
            return "S gate rotated qubit \(gateInst.targetQubit) by 90° (π/2) around the Z-axis, multiplying |1⟩ amplitude by i."
        case .phaseT:
            return "T gate applied a fine 45° (π/4) phase rotation to |1⟩ on qubit \(gateInst.targetQubit)."
        case .cnot:
            let c = gateInst.controlQubit ?? 0
            let t = gateInst.targetQubit
            if !before.isEntangled && after.isEntangled {
                return "CNOT entangled control qubit \(c) with target qubit \(t)! The system is now in an entangled quantum state (Bell state). Measuring one will instantly determine the other."
            }
            return "CNOT evaluated control qubit \(c). For basis components where q\(c) = 1, target qubit q\(t) was flipped."
        case .swap:
            let qA = gateInst.targetQubit
            let qB = gateInst.secondQubit ?? 1
            return "SWAP exchanged quantum states between qubit \(qA) and qubit \(qB)."
        case .cz:
            let c = gateInst.controlQubit ?? 0
            let t = gateInst.targetQubit
            return "Controlled-Z inverted the phase of joint state components where both q\(c) and q\(t) are 1."
        default:
            return "\(gate.name) unitary operation applied to qubit \(gateInst.targetQubit)."
        }
    }
}
