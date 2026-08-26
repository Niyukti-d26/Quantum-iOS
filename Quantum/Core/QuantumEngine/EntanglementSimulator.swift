import Foundation
import Combine

/// Result of measuring one or both qubits in an entangled system
public struct EntanglementMeasurementOutcome: Identifiable, Equatable, Sendable {
    public let id: UUID
    public let measuredTarget: MeasuredTarget
    public let measuredBitA: Int?
    public let measuredBitB: Int?
    public let preMeasurementState: TwoQubitState
    public let collapsedState: TwoQubitState
    public let probability: Double
    public let explanation: String
    public let timestamp: Date

    public enum MeasuredTarget: String, Sendable {
        case qubitA = "Qubit A (Alice)"
        case qubitB = "Qubit B (Bob)"
        case both = "Both Qubits (Joint)"
    }

    public init(
        measuredTarget: MeasuredTarget,
        measuredBitA: Int?,
        measuredBitB: Int?,
        preMeasurementState: TwoQubitState,
        collapsedState: TwoQubitState,
        probability: Double,
        explanation: String,
        timestamp: Date = Date()
    ) {
        self.id = UUID()
        self.measuredTarget = measuredTarget
        self.measuredBitA = measuredBitA
        self.measuredBitB = measuredBitB
        self.preMeasurementState = preMeasurementState
        self.collapsedState = collapsedState
        self.probability = probability
        self.explanation = explanation
        self.timestamp = timestamp
    }
}

/// Simulation engine managing 2-qubit state evolution, Bell state transformations, and correlated collapse
public final class EntanglementSimulator: ObservableObject {
    @Published public private(set) var currentState: TwoQubitState
    @Published public private(set) var previousState: TwoQubitState?
    @Published public private(set) var lastMeasurement: EntanglementMeasurementOutcome?
    @Published public private(set) var lastActionDescription: String = "Initialized in Maximally Entangled Bell State |Φ⁺⟩ = (|00⟩ + |11⟩)/√2."
    @Published public var isTetherFlaring: Bool = false

    public init(initialState: TwoQubitState = .bellPhiPlus) {
        self.currentState = initialState
        self.previousState = nil
        self.lastMeasurement = nil
    }

    // MARK: - Single-Qubit Gates on Qubit A (Alice)

    /// Applies Pauli-X (Bit Flip) on Qubit A: X_A ⊗ I_B
    public func applyXA() {
        previousState = currentState
        lastMeasurement = nil
        // |00⟩ <-> |10⟩ and |01⟩ <-> |11⟩
        let newState = TwoQubitState(
            c00: currentState.c10,
            c01: currentState.c11,
            c10: currentState.c00,
            c11: currentState.c01
        )
        currentState = newState
        lastActionDescription = "Applied Pauli-X to Qubit A (Alice): Bit-flipped Alice's qubit. Notice how this instantaneously converted the joint entangled state from |Φ⁺⟩ to |Ψ⁺⟩ = (|01⟩ + |10⟩)/√2! Now measuring Alice's qubit will yield the OPPOSITE outcome for Bob."
        triggerTetherFlare()
    }

    /// Applies Pauli-Z (Phase Flip) on Qubit A: Z_A ⊗ I_B
    public func applyZA() {
        previousState = currentState
        lastMeasurement = nil
        // |00⟩ -> |00⟩, |01⟩ -> |01⟩, |10⟩ -> -|10⟩, |11⟩ -> -|11⟩
        let newState = TwoQubitState(
            c00: currentState.c00,
            c01: currentState.c01,
            c10: -currentState.c10,
            c11: -currentState.c11
        )
        currentState = newState
        lastActionDescription = "Applied Pauli-Z to Qubit A (Alice): Phase-flipped Alice's qubit. The entangled state rotated from |Φ⁺⟩ into |Φ⁻⟩ = (|00⟩ - |11⟩)/√2. The relative quantum phase across both qubits shifted by π!"
        triggerTetherFlare()
    }

    /// Applies Hadamard on Qubit A: H_A ⊗ I_B
    public func applyHA() {
        previousState = currentState
        lastMeasurement = nil
        let invSqrt2 = 1.0 / sqrt(2.0)
        let newC00 = (currentState.c00 + currentState.c10) * invSqrt2
        let newC01 = (currentState.c01 + currentState.c11) * invSqrt2
        let newC10 = (currentState.c00 - currentState.c10) * invSqrt2
        let newC11 = (currentState.c01 - currentState.c11) * invSqrt2

        let newState = TwoQubitState(c00: newC00, c01: newC01, c10: newC10, c11: newC11)
        currentState = newState
        lastActionDescription = "Applied Hadamard to Qubit A: Transformed Alice's basis into superposition. Notice how this disentangles the Bell state if applied at the creation stage, changing the joint entanglement entropy."
        triggerTetherFlare()
    }

    // MARK: - Single-Qubit Gates on Qubit B (Bob)

    /// Applies Pauli-X (Bit Flip) on Qubit B: I_A ⊗ X_B
    public func applyXB() {
        previousState = currentState
        lastMeasurement = nil
        // |00⟩ <-> |01⟩ and |10⟩ <-> |11⟩
        let newState = TwoQubitState(
            c00: currentState.c01,
            c01: currentState.c00,
            c10: currentState.c11,
            c11: currentState.c10
        )
        currentState = newState
        lastActionDescription = "Applied Pauli-X to Qubit B (Bob): Bit-flipped Bob's qubit. Notice how changing Bob's qubit transformed the global Bell pair to |Ψ⁺⟩ = (|01⟩ + |10⟩)/√2!"
        triggerTetherFlare()
    }

    /// Applies Pauli-Z (Phase Flip) on Qubit B: I_A ⊗ Z_B
    public func applyZB() {
        previousState = currentState
        lastMeasurement = nil
        let newState = TwoQubitState(
            c00: currentState.c00,
            c01: -currentState.c01,
            c10: currentState.c10,
            c11: -currentState.c11
        )
        currentState = newState
        lastActionDescription = "Applied Pauli-Z to Qubit B (Bob): Shifted Bob's phase, transforming the Bell state to |Φ⁻⟩."
        triggerTetherFlare()
    }

    // MARK: - 2-Qubit Entangling Gates

    /// Controlled-NOT (CNOT) with Control A and Target B
    public func applyCNOT() {
        previousState = currentState
        lastMeasurement = nil
        // |10⟩ <-> |11⟩
        let newState = TwoQubitState(
            c00: currentState.c00,
            c01: currentState.c01,
            c10: currentState.c11,
            c11: currentState.c10
        )
        currentState = newState
        lastActionDescription = "Applied CNOT Gate (Control: A, Target: B): Flipped Bob's qubit only when Alice is |1⟩. This is the universal quantum gate that creates and destroys entanglement!"
        triggerTetherFlare()
    }

    // MARK: - Quick Bell State Setters

    public func setBellState(_ state: TwoQubitState, name: String) {
        previousState = currentState
        lastMeasurement = nil
        currentState = state
        lastActionDescription = "Switched directly to Bell State \(name). Both qubits are 100% entangled (Concurrence = 1.0)."
        triggerTetherFlare()
    }

    // MARK: - Measurement Operations (Instantaneous Correlated Collapse)

    /// Measures Qubit A (Alice) and collapses the joint quantum state
    @discardableResult
    public func measureQubitA() -> EntanglementMeasurementOutcome {
        previousState = currentState
        let pA0 = currentState.probA0
        let randomVal = Double.random(in: 0.0..<1.0)

        let measuredBitA: Int
        let collapsed: TwoQubitState
        let prob: Double

        if randomVal < pA0 {
            measuredBitA = 0
            prob = pA0
            // Collapse to A=0 subspace: keep c00 and c01
            let norm = sqrt(pA0)
            collapsed = TwoQubitState(
                c00: norm > 1e-12 ? currentState.c00 / norm : .one,
                c01: norm > 1e-12 ? currentState.c01 / norm : .zero,
                c10: .zero,
                c11: .zero
            )
        } else {
            measuredBitA = 1
            prob = currentState.probA1
            // Collapse to A=1 subspace: keep c10 and c11
            let norm = sqrt(currentState.probA1)
            collapsed = TwoQubitState(
                c00: .zero,
                c01: .zero,
                c10: norm > 1e-12 ? currentState.c10 / norm : .one,
                c11: norm > 1e-12 ? currentState.c11 / norm : .zero
            )
        }

        let bitB = collapsed.probB0 > 0.99 ? 0 : (collapsed.probB1 > 0.99 ? 1 : nil)
        let bitBStr = bitB != nil ? "|\(bitB!)⟩" : "superposition"

        let explanation = "Alice measured Qubit A and observed |\(measuredBitA)⟩ (Probability: \(Int(round(prob * 100)))%). INSTANTANEOUS COLLAPSE: Because the qubits were entangled, this single measurement immediately collapsed Bob's Qubit B to \(bitBStr) across any distance!"

        let outcome = EntanglementMeasurementOutcome(
            measuredTarget: .qubitA,
            measuredBitA: measuredBitA,
            measuredBitB: bitB,
            preMeasurementState: currentState,
            collapsedState: collapsed,
            probability: prob,
            explanation: explanation
        )

        lastMeasurement = outcome
        currentState = collapsed
        lastActionDescription = explanation
        return outcome
    }

    /// Measures Qubit B (Bob) and collapses the joint quantum state
    @discardableResult
    public func measureQubitB() -> EntanglementMeasurementOutcome {
        previousState = currentState
        let pB0 = currentState.probB0
        let randomVal = Double.random(in: 0.0..<1.0)

        let measuredBitB: Int
        let collapsed: TwoQubitState
        let prob: Double

        if randomVal < pB0 {
            measuredBitB = 0
            prob = pB0
            let norm = sqrt(pB0)
            collapsed = TwoQubitState(
                c00: norm > 1e-12 ? currentState.c00 / norm : .one,
                c01: .zero,
                c10: norm > 1e-12 ? currentState.c10 / norm : .zero,
                c11: .zero
            )
        } else {
            measuredBitB = 1
            prob = currentState.probB1
            let norm = sqrt(currentState.probB1)
            collapsed = TwoQubitState(
                c00: .zero,
                c01: norm > 1e-12 ? currentState.c01 / norm : .one,
                c10: .zero,
                c11: norm > 1e-12 ? currentState.c11 / norm : .zero
            )
        }

        let bitA = collapsed.probA0 > 0.99 ? 0 : (collapsed.probA1 > 0.99 ? 1 : nil)
        let bitAStr = bitA != nil ? "|\(bitA!)⟩" : "superposition"

        let explanation = "Bob measured Qubit B and observed |\(measuredBitB)⟩ (Probability: \(Int(round(prob * 100)))%). INSTANTANEOUS COLLAPSE: Alice's Qubit A instantly collapsed into \(bitAStr)!"

        let outcome = EntanglementMeasurementOutcome(
            measuredTarget: .qubitB,
            measuredBitA: bitA,
            measuredBitB: measuredBitB,
            preMeasurementState: currentState,
            collapsedState: collapsed,
            probability: prob,
            explanation: explanation
        )

        lastMeasurement = outcome
        currentState = collapsed
        lastActionDescription = explanation
        return outcome
    }

    /// Resets the simulator to the Bell State |Φ⁺⟩
    public func resetToBellPair() {
        previousState = currentState
        lastMeasurement = nil
        currentState = .bellPhiPlus
        lastActionDescription = "Reset system to the Maximally Entangled Bell State |Φ⁺⟩ = (|00⟩ + |11⟩)/√2."
        triggerTetherFlare()
    }

    /// Resets the simulator to separable ground state |00⟩
    public func resetToSeparableZero() {
        previousState = currentState
        lastMeasurement = nil
        currentState = .zeroZero
        lastActionDescription = "Reset system to unentangled ground state |00⟩ (Concurrence = 0%)."
    }

    private func triggerTetherFlare() {
        isTetherFlaring = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { [weak self] in
            self?.isTetherFlaring = false
        }
    }
}
