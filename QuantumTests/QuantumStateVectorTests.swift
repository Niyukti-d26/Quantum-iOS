import XCTest
@testable import Quantum

final class QuantumStateVectorTests: XCTestCase {

    // MARK: - Requirement 1: |0⟩ + X = |1⟩
    func testPauliXBitFlipOnStateVector() {
        var state = QuantumStateVector.groundState(numQubits: 1)
        XCTAssertEqual(state.probabilities[0].probability, 1.0, accuracy: 1e-6)
        XCTAssertEqual(state.probabilities[1].probability, 0.0, accuracy: 1e-6)

        // Apply X gate
        state = state.applying(gate: .pauliX, targetQubit: 0)

        // Verifies |1⟩
        XCTAssertEqual(state.probabilities[0].probability, 0.0, accuracy: 1e-6)
        XCTAssertEqual(state.probabilities[1].probability, 1.0, accuracy: 1e-6)
        XCTAssertEqual(state.diracNotation(), "|1⟩")
    }

    // MARK: - Requirement 2: |0⟩ + H = 50% |0⟩ + 50% |1⟩
    func testHadamardSuperpositionOnStateVector() {
        var state = QuantumStateVector.groundState(numQubits: 1)

        // Apply H gate
        state = state.applying(gate: .hadamard, targetQubit: 0)

        // Verifies 50% |0⟩ and 50% |1⟩
        XCTAssertEqual(state.probabilities[0].probability, 0.5, accuracy: 1e-6)
        XCTAssertEqual(state.probabilities[1].probability, 0.5, accuracy: 1e-6)
        XCTAssertEqual(state.amplitudes[0].real, 1.0 / sqrt(2.0), accuracy: 1e-6)
        XCTAssertEqual(state.amplitudes[1].real, 1.0 / sqrt(2.0), accuracy: 1e-6)
    }

    // MARK: - Requirement 3: H + H = |0⟩
    func testHadamardInvolution() {
        var state = QuantumStateVector.groundState(numQubits: 1)

        // H |0⟩ -> |+⟩
        state = state.applying(gate: .hadamard, targetQubit: 0)
        XCTAssertEqual(state.probabilities[0].probability, 0.5, accuracy: 1e-6)

        // H |+⟩ -> |0⟩
        state = state.applying(gate: .hadamard, targetQubit: 0)
        XCTAssertEqual(state.probabilities[0].probability, 1.0, accuracy: 1e-6)
        XCTAssertEqual(state.probabilities[1].probability, 0.0, accuracy: 1e-6)
        XCTAssertEqual(state.diracNotation(), "|0⟩")
    }

    // MARK: - Requirement 4: H + CNOT = Bell State (|00⟩ + |11⟩)/√2 (approx 50% |00⟩ & 50% |11⟩)
    func testBellStateGeneration() {
        // Initial state |00⟩
        var state = QuantumStateVector.groundState(numQubits: 2)

        // 1. Apply Hadamard on qubit 0 -> (|00⟩ + |10⟩)/√2
        state = state.applying(gate: .hadamard, targetQubit: 0)
        XCTAssertEqual(state.probabilities[0].probability, 0.5, accuracy: 1e-6) // |00⟩
        XCTAssertEqual(state.probabilities[2].probability, 0.5, accuracy: 1e-6) // |10⟩

        // 2. Apply CNOT (control = 0, target = 1) -> (|00⟩ + |11⟩)/√2
        state = state.applyingCNOT(control: 0, target: 1)

        // Verifies Bell State: 50% |00⟩, 0% |01⟩, 0% |10⟩, 50% |11⟩
        XCTAssertEqual(state.probabilities[0].probability, 0.5, accuracy: 1e-6) // |00⟩
        XCTAssertEqual(state.probabilities[1].probability, 0.0, accuracy: 1e-6) // |01⟩
        XCTAssertEqual(state.probabilities[2].probability, 0.0, accuracy: 1e-6) // |10⟩
        XCTAssertEqual(state.probabilities[3].probability, 0.5, accuracy: 1e-6) // |11⟩

        // Entanglement Verification
        XCTAssertTrue(state.isEntangled)
        XCTAssertEqual(state.entanglementEntropy(forQubit: 0), 1.0, accuracy: 1e-4) // Maximal 1.0 bit entropy
        XCTAssertEqual(state.concurrence, 1.0, accuracy: 1e-4) // Maximal concurrence = 1.0
    }

    // MARK: - SWAP Gate Test
    func testSWAPGate() {
        // Prepare |01⟩ (qubit 0 = 0, qubit 1 = 1)
        var state = QuantumStateVector.basisState(numQubits: 2, index: 1)
        XCTAssertEqual(state.probabilities[1].probability, 1.0, accuracy: 1e-6) // |01⟩

        // Apply SWAP between qubit 0 and qubit 1
        state = state.applyingSWAP(qubitA: 0, qubitB: 1)

        // Result must be |10⟩ (index 2)
        XCTAssertEqual(state.probabilities[1].probability, 0.0, accuracy: 1e-6)
        XCTAssertEqual(state.probabilities[2].probability, 1.0, accuracy: 1e-6) // |10⟩
    }

    // MARK: - S and T Phase Gates Tests (S² = Z, T² = S)
    func testPhaseGatesRelationships() {
        // S on |1⟩ -> i|1⟩
        var sState = QuantumStateVector.basisState(numQubits: 1, index: 1)
        sState = sState.applying(gate: .phaseS, targetQubit: 0)
        XCTAssertEqual(sState.amplitudes[1].real, 0.0, accuracy: 1e-6)
        XCTAssertEqual(sState.amplitudes[1].imaginary, 1.0, accuracy: 1e-6) // i

        // Two S gates = One Z gate
        var s2State = QuantumStateVector.basisState(numQubits: 1, index: 1)
        s2State = s2State.applying(gate: .phaseS, targetQubit: 0)
        s2State = s2State.applying(gate: .phaseS, targetQubit: 0)

        var zState = QuantumStateVector.basisState(numQubits: 1, index: 1)
        zState = zState.applying(gate: .pauliZ, targetQubit: 0)

        XCTAssertEqual(s2State.amplitudes[1].real, zState.amplitudes[1].real, accuracy: 1e-6)
        XCTAssertEqual(s2State.amplitudes[1].imaginary, zState.amplitudes[1].imaginary, accuracy: 1e-6)

        // Two T gates = One S gate
        var t2State = QuantumStateVector.basisState(numQubits: 1, index: 1)
        t2State = t2State.applying(gate: .phaseT, targetQubit: 0)
        t2State = t2State.applying(gate: .phaseT, targetQubit: 0)

        XCTAssertEqual(t2State.amplitudes[1].real, sState.amplitudes[1].real, accuracy: 1e-6)
        XCTAssertEqual(t2State.amplitudes[1].imaginary, sState.amplitudes[1].imaginary, accuracy: 1e-6)
    }

    // MARK: - GHZ 3-Qubit State Test: (|000⟩ + |111⟩)/√2
    func testGHZStateGeneration() {
        var state = QuantumStateVector.groundState(numQubits: 3)
        state = state.applying(gate: .hadamard, targetQubit: 0)
        state = state.applyingCNOT(control: 0, target: 1)
        state = state.applyingCNOT(control: 1, target: 2)

        // |000⟩ index 0, |111⟩ index 7
        XCTAssertEqual(state.probabilities[0].probability, 0.5, accuracy: 1e-6)
        XCTAssertEqual(state.probabilities[7].probability, 0.5, accuracy: 1e-6)

        // All intermediate states are 0%
        for i in 1...6 {
            XCTAssertEqual(state.probabilities[i].probability, 0.0, accuracy: 1e-6)
        }

        XCTAssertTrue(state.isEntangled)
    }

    // MARK: - 8-Qubit Scalability & Exact Unitary Conservation
    func testEightQubitSimulationAndConservation() {
        var state = QuantumStateVector.groundState(numQubits: 8)
        XCTAssertEqual(state.dimension, 256)

        // Apply Hadamards across all 8 qubits to create a 256-state uniform superposition
        for q in 0..<8 {
            state = state.applying(gate: .hadamard, targetQubit: q)
        }

        // Probability of every single basis state must be exactly 1/256 ≈ 0.00390625
        let expectedProb = 1.0 / 256.0
        for p in state.probabilities {
            XCTAssertEqual(p.probability, expectedProb, accuracy: 1e-6)
        }

        // Sum of all probabilities must be 1.0
        let totalProb = state.probabilities.reduce(0.0) { $0 + $1.probability }
        XCTAssertEqual(totalProb, 1.0, accuracy: 1e-6)

        // Apply multiple CNOTs across distant qubits in 8-qubit space
        state = state.applyingCNOT(control: 0, target: 7)
        state = state.applyingCNOT(control: 3, target: 4)

        let totalProbAfter = state.probabilities.reduce(0.0) { $0 + $1.probability }
        XCTAssertEqual(totalProbAfter, 1.0, accuracy: 1e-6)
    }

    // MARK: - Circuit Simulation & Step-by-Step Playback
    func testCircuitStepByStepTransitions() {
        var circuit = QuantumCircuit(numQubits: 2)
        circuit.addGate(.hadamard, atQubit: 0, timeStep: 0)
        circuit.addGate(.cnot, atQubit: 1, timeStep: 1, controlQubit: 0)

        let result = circuit.simulate()

        // 3 states: Initial |00⟩ -> after H (|00⟩+|10⟩)/√2 -> after CNOT (|00⟩+|11⟩)/√2
        XCTAssertEqual(result.states.count, 3)
        XCTAssertEqual(result.transitions.count, 2)

        // Step 1 Transition (Hadamard on q0)
        let t0 = result.transitions[0]
        XCTAssertEqual(t0.gateSymbol, "H")
        XCTAssertEqual(t0.beforeState.diracNotation(), "|00⟩")
        XCTAssertFalse(t0.beforeState.isEntangled)

        // Step 2 Transition (CNOT on q1)
        let t1 = result.transitions[1]
        XCTAssertEqual(t1.gateSymbol, "CX")
        XCTAssertTrue(t1.afterState.isEntangled)
        XCTAssertTrue(t1.isEntanglementCreated)
    }
}
