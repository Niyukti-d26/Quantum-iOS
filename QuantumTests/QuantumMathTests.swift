import XCTest
@testable import Quantum

final class QuantumMathTests: XCTestCase {

    // MARK: - Complex Number Tests

    func testComplexArithmetic() {
        let z1 = ComplexNumber(real: 3, imaginary: 4)
        let z2 = ComplexNumber(real: 1, imaginary: -2)

        // Addition: (3+4i) + (1-2i) = 4 + 2i
        let add = z1 + z2
        XCTAssertEqual(add.real, 4.0)
        XCTAssertEqual(add.imaginary, 2.0)

        // Subtraction: (3+4i) - (1-2i) = 2 + 6i
        let sub = z1 - z2
        XCTAssertEqual(sub.real, 2.0)
        XCTAssertEqual(sub.imaginary, 6.0)

        // Multiplication: (3+4i)(1-2i) = (3 + 8) + (-6 + 4)i = 11 - 2i
        let mult = z1 * z2
        XCTAssertEqual(mult.real, 11.0)
        XCTAssertEqual(mult.imaginary, -2.0)

        // Magnitude: |3+4i| = 5
        XCTAssertEqual(z1.magnitude, 5.0)
        XCTAssertEqual(z1.magnitudeSquared, 25.0)

        // Conjugate: (3+4i)* = 3 - 4i
        XCTAssertEqual(z1.conjugate.real, 3.0)
        XCTAssertEqual(z1.conjugate.imaginary, -4.0)
    }

    func testGateMatricesAreUnitary() {
        XCTAssertTrue(QuantumGate.hadamard.matrix.isUnitary, "Hadamard matrix must be unitary")
        XCTAssertTrue(QuantumGate.pauliX.matrix.isUnitary, "Pauli-X matrix must be unitary")
        XCTAssertTrue(QuantumGate.pauliY.matrix.isUnitary, "Pauli-Y matrix must be unitary")
        XCTAssertTrue(QuantumGate.pauliZ.matrix.isUnitary, "Pauli-Z matrix must be unitary")
        XCTAssertTrue(QuantumGate.phaseS.matrix.isUnitary, "Phase-S matrix must be unitary")
        XCTAssertTrue(QuantumGate.phaseT.matrix.isUnitary, "Phase-T matrix must be unitary")
    }

    func testBlochVectorCoordinates() {
        // |0⟩ state -> North Pole (0, 0, 1)
        let vec0 = QuantumState.zero.blochVector
        XCTAssertEqual(vec0.x, 0.0, accuracy: 1e-5)
        XCTAssertEqual(vec0.y, 0.0, accuracy: 1e-5)
        XCTAssertEqual(vec0.z, 1.0, accuracy: 1e-5)

        // |1⟩ state -> South Pole (0, 0, -1)
        let vec1 = QuantumState.one.blochVector
        XCTAssertEqual(vec1.x, 0.0, accuracy: 1e-5)
        XCTAssertEqual(vec1.y, 0.0, accuracy: 1e-5)
        XCTAssertEqual(vec1.z, -1.0, accuracy: 1e-5)

        // |+⟩ state -> +X Axis (1, 0, 0)
        let vecPlus = QuantumState.plus.blochVector
        XCTAssertEqual(vecPlus.x, 1.0, accuracy: 1e-5)
        XCTAssertEqual(vecPlus.y, 0.0, accuracy: 1e-5)
        XCTAssertEqual(vecPlus.z, 0.0, accuracy: 1e-5)

        // |-⟩ state -> -X Axis (-1, 0, 0)
        let vecMinus = QuantumState.minus.blochVector
        XCTAssertEqual(vecMinus.x, -1.0, accuracy: 1e-5)
        XCTAssertEqual(vecMinus.y, 0.0, accuracy: 1e-5)
        XCTAssertEqual(vecMinus.z, 0.0, accuracy: 1e-5)

        // |+i⟩ state -> +Y Axis (0, 1, 0)
        let vecPlusI = QuantumState.plusI.blochVector
        XCTAssertEqual(vecPlusI.x, 0.0, accuracy: 1e-5)
        XCTAssertEqual(vecPlusI.y, 1.0, accuracy: 1e-5)
        XCTAssertEqual(vecPlusI.z, 0.0, accuracy: 1e-5)
    }
}
