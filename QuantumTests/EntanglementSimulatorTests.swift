import XCTest
@testable import Quantum

final class EntanglementSimulatorTests: XCTestCase {

    func testBellStatesConcurrence() {
        XCTAssertEqual(TwoQubitState.bellPhiPlus.concurrence, 1.0, accuracy: 1e-4)
        XCTAssertEqual(TwoQubitState.bellPhiMinus.concurrence, 1.0, accuracy: 1e-4)
        XCTAssertEqual(TwoQubitState.bellPsiPlus.concurrence, 1.0, accuracy: 1e-4)
        XCTAssertEqual(TwoQubitState.bellPsiMinus.concurrence, 1.0, accuracy: 1e-4)

        // Separable state has concurrence = 0
        XCTAssertEqual(TwoQubitState.zeroZero.concurrence, 0.0, accuracy: 1e-4)
        XCTAssertFalse(TwoQubitState.zeroZero.isEntangled)
    }

    func testChangeOneQubitFlipsJointState() {
        let sim = EntanglementSimulator(initialState: .bellPhiPlus)
        XCTAssertTrue(sim.currentState.isClose(to: .bellPhiPlus))

        // Apply X to Alice -> Transforms |Φ⁺⟩ to |Ψ⁺⟩ = (|01⟩ + |10⟩)/√2
        sim.applyXA()
        XCTAssertTrue(sim.currentState.isClose(to: .bellPsiPlus))
        XCTAssertEqual(sim.currentState.prob00, 0.0, accuracy: 1e-4)
        XCTAssertEqual(sim.currentState.prob01, 0.5, accuracy: 1e-4)
        XCTAssertEqual(sim.currentState.prob10, 0.5, accuracy: 1e-4)
        XCTAssertEqual(sim.currentState.prob11, 0.0, accuracy: 1e-4)

        // Apply Z to Alice -> Transforms |Ψ⁺⟩ to -|Ψ⁻⟩ = (|01⟩ - |10⟩)/√2
        sim.applyZA()
        XCTAssertEqual(sim.currentState.c01.real, 1.0 / sqrt(2.0), accuracy: 1e-4)
        XCTAssertEqual(sim.currentState.c10.real, -1.0 / sqrt(2.0), accuracy: 1e-4)
    }

    func testCorrelatedMeasurementCollapse() {
        let sim = EntanglementSimulator(initialState: .bellPhiPlus)

        let outcome = sim.measureQubitA()
        let bitA = outcome.measuredBitA!

        // In |Φ⁺⟩, measuring A guarantees B collapses to the EXACT same bit
        XCTAssertEqual(outcome.measuredBitB, bitA)
        if bitA == 0 {
            XCTAssertTrue(sim.currentState.isClose(to: .zeroZero))
        } else {
            XCTAssertTrue(sim.currentState.isClose(to: .oneOne))
        }

        // After measurement, entanglement collapses to 0
        XCTAssertEqual(sim.currentState.concurrence, 0.0, accuracy: 1e-4)
    }

    func testAntiCorrelatedMeasurementCollapse() {
        let sim = EntanglementSimulator(initialState: .bellPsiPlus) // (|01⟩ + |10⟩)/√2

        let outcome = sim.measureQubitA()
        let bitA = outcome.measuredBitA!

        // In |Ψ⁺⟩, measuring A guarantees B collapses to the OPPOSITE bit
        let expectedB = (bitA == 0) ? 1 : 0
        XCTAssertEqual(outcome.measuredBitB, expectedB)
    }
}
