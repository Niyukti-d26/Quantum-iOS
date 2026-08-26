import XCTest
@testable import Quantum

final class QuantumSimulatorTests: XCTestCase {

    func testHadamardSuperpositionEvolution() {
        let sim = QuantumSimulator()
        XCTAssertTrue(sim.currentState.isClose(to: .zero))

        // Apply H to |0⟩ -> |+⟩
        sim.apply(gate: .hadamard)
        XCTAssertTrue(sim.currentState.isClose(to: .plus))
        XCTAssertEqual(sim.currentState.prob0, 0.5, accuracy: 1e-4)
        XCTAssertEqual(sim.currentState.prob1, 0.5, accuracy: 1e-4)

        // Apply H again to |+⟩ -> |0⟩ (Constructive & Destructive Interference)
        sim.apply(gate: .hadamard)
        XCTAssertTrue(sim.currentState.isClose(to: .zero))
        XCTAssertEqual(sim.currentState.prob0, 1.0, accuracy: 1e-4)
        XCTAssertEqual(sim.currentState.prob1, 0.0, accuracy: 1e-4)
    }

    func testPauliXBitFlip() {
        let sim = QuantumSimulator()

        // X |0⟩ = |1⟩
        sim.apply(gate: .pauliX)
        XCTAssertTrue(sim.currentState.isClose(to: .one))
        XCTAssertEqual(sim.currentState.prob0, 0.0, accuracy: 1e-4)
        XCTAssertEqual(sim.currentState.prob1, 1.0, accuracy: 1e-4)

        // X |1⟩ = |0⟩
        sim.apply(gate: .pauliX)
        XCTAssertTrue(sim.currentState.isClose(to: .zero))
    }

    func testPauliZPhaseFlip() {
        let sim = QuantumSimulator()

        // Prepare |+⟩ = (|0⟩ + |1⟩)/√2
        sim.apply(gate: .hadamard)
        XCTAssertTrue(sim.currentState.isClose(to: .plus))

        // Apply Z: Z|+⟩ = |-⟩ = (|0⟩ - |1⟩)/√2
        sim.apply(gate: .pauliZ)
        XCTAssertTrue(sim.currentState.isClose(to: .minus))

        // Verify Bloch vector rotated from +X to -X
        XCTAssertEqual(sim.currentBlochVector.x, -1.0, accuracy: 1e-4)
    }

    func testDeterministicMeasurementOnBasisStates() {
        let sim = QuantumSimulator()

        // |0⟩ measurement should always collapse to 0
        let outcome0 = sim.measure()
        XCTAssertEqual(outcome0.measuredBit, 0)
        XCTAssertTrue(sim.currentState.isClose(to: .zero))

        // Flip to |1⟩
        sim.apply(gate: .pauliX)
        let outcome1 = sim.measure()
        XCTAssertEqual(outcome1.measuredBit, 1)
        XCTAssertTrue(sim.currentState.isClose(to: .one))
    }

    func testMultiShotSamplingDistribution() {
        let engine = MeasurementEngine()
        let plusState = QuantumState.plus // 50% / 50%

        let result = engine.runShots(state: plusState, shots: 1000)
        XCTAssertEqual(result.totalShots, 1000)

        // With 1000 shots, count0 should be approximately 500 (within 3 standard deviations ~ ±48)
        XCTAssertGreaterThan(result.count0, 420)
        XCTAssertLessThan(result.count0, 580)
    }
}
