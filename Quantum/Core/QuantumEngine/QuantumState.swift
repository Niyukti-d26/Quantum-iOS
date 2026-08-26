import Foundation

/// Represents a pure single-qubit quantum state |ψ⟩ = α|0⟩ + β|1⟩
public struct QuantumState: Equatable, Hashable, Sendable {
    public let alpha: ComplexNumber
    public let beta: ComplexNumber

    public init(alpha: ComplexNumber, beta: ComplexNumber) {
        // Normalize state to ensure |α|² + |β|² = 1
        let normSq = alpha.magnitudeSquared + beta.magnitudeSquared
        if normSq > 1e-15 && abs(normSq - 1.0) > 1e-6 {
            let norm = sqrt(normSq)
            self.alpha = alpha / norm
            self.beta = beta / norm
        } else {
            self.alpha = alpha
            self.beta = beta
        }
    }

    // MARK: - Basis States

    /// Computational ground state |0⟩
    public static let zero = QuantumState(alpha: .one, beta: .zero)

    /// Computational excited state |1⟩
    public static let one = QuantumState(alpha: .zero, beta: .one)

    /// Plus state |+⟩ = (|0⟩ + |1⟩)/√2
    public static let plus = QuantumState(alpha: .oneOverSqrt2, beta: .oneOverSqrt2)

    /// Minus state |-⟩ = (|0⟩ - |1⟩)/√2
    public static let minus = QuantumState(alpha: .oneOverSqrt2, beta: -.oneOverSqrt2)

    /// Plus-i state |+i⟩ = (|0⟩ + i|1⟩)/√2
    public static let plusI = QuantumState(alpha: .oneOverSqrt2, beta: .iOverSqrt2)

    /// Minus-i state |-i⟩ = (|0⟩ - i|1⟩)/√2
    public static let minusI = QuantumState(alpha: .oneOverSqrt2, beta: -.iOverSqrt2)

    // MARK: - Probabilities

    /// Probability of measuring |0⟩ : P(0) = |α|²
    public var prob0: Double {
        return max(0.0, min(1.0, alpha.magnitudeSquared))
    }

    /// Probability of measuring |1⟩ : P(1) = |β|²
    public var prob1: Double {
        return max(0.0, min(1.0, beta.magnitudeSquared))
    }

    /// Percentages formatted for UI display
    public var prob0Percentage: Int {
        return Int(round(prob0 * 100))
    }

    public var prob1Percentage: Int {
        return Int(round(prob1 * 100))
    }

    // MARK: - Bloch Vector

    /// Corresponding Bloch vector (x, y, z) on the unit sphere
    public var blochVector: BlochVector {
        return BlochVector.from(alpha: alpha, beta: beta)
    }

    // MARK: - Gate Application

    /// Applies a 2x2 unitary gate to produce a new QuantumState
    public func applying(gate: QuantumGate) -> QuantumState {
        let (newAlpha, newBeta) = gate.matrix.multiply(alpha: alpha, beta: beta)
        return QuantumState(alpha: newAlpha, beta: newBeta)
    }

    // MARK: - Dirac Bra-Ket String Formatting

    /// Pedagogical Dirac bra-ket notation string
    public var diracNotation: String {
        // Special case standard states
        if isClose(to: .zero) { return "|0⟩" }
        if isClose(to: .one) { return "|1⟩" }
        if isClose(to: .plus) { return "(|0⟩ + |1⟩)/√2" }
        if isClose(to: .minus) { return "(|0⟩ - |1⟩)/√2" }
        if isClose(to: .plusI) { return "(|0⟩ + i|1⟩)/√2" }
        if isClose(to: .minusI) { return "(|0⟩ - i|1⟩)/√2" }

        var result = ""
        let alphaMag = alpha.magnitude
        let betaMag = beta.magnitude

        if alphaMag > 1e-4 {
            result += "\(alpha.description)|0⟩"
        }

        if betaMag > 1e-4 {
            if !result.isEmpty {
                result += " + "
            }
            result += "\(beta.description)|1⟩"
        }

        return result.isEmpty ? "|0⟩" : result
    }

    /// Simplified human-readable equation for student dashboard
    public var simplifiedFormula: String {
        if isClose(to: .zero) { return "|ψ⟩ = |0⟩" }
        if isClose(to: .one) { return "|ψ⟩ = |1⟩" }
        if isClose(to: .plus) { return "|ψ⟩ = (|0⟩ + |1⟩)/√2" }
        if isClose(to: .minus) { return "|ψ⟩ = (|0⟩ - |1⟩)/√2" }
        if isClose(to: .plusI) { return "|ψ⟩ = (|0⟩ + i|1⟩)/√2" }
        if isClose(to: .minusI) { return "|ψ⟩ = (|0⟩ - i|1⟩)/√2" }
        return "|ψ⟩ = \(diracNotation)"
    }

    public func isClose(to other: QuantumState, tolerance: Double = 1e-4) -> Bool {
        // Account for global phase invariance: |ψ⟩ ~ e^(iθ)|ψ⟩
        // Dot product magnitude |⟨ψ1|ψ2⟩| ≈ 1
        let overlap = alpha.conjugate * other.alpha + beta.conjugate * other.beta
        return abs(overlap.magnitude - 1.0) < tolerance
    }
}
