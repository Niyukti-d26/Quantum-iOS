import Foundation

/// Represents a pure two-qubit quantum state in C^4:
/// |ψ⟩ = c00|00⟩ + c01|01⟩ + c10|10⟩ + c11|11⟩
public struct TwoQubitState: Equatable, Hashable, Sendable {
    public let c00: ComplexNumber
    public let c01: ComplexNumber
    public let c10: ComplexNumber
    public let c11: ComplexNumber

    public init(c00: ComplexNumber, c01: ComplexNumber, c10: ComplexNumber, c11: ComplexNumber) {
        let normSq = c00.magnitudeSquared + c01.magnitudeSquared + c10.magnitudeSquared + c11.magnitudeSquared
        if normSq > 1e-15 && abs(normSq - 1.0) > 1e-6 {
            let norm = sqrt(normSq)
            self.c00 = c00 / norm
            self.c01 = c01 / norm
            self.c10 = c10 / norm
            self.c11 = c11 / norm
        } else {
            self.c00 = c00
            self.c01 = c01
            self.c10 = c10
            self.c11 = c11
        }
    }

    // MARK: - Standard Product Basis States

    public static let zeroZero = TwoQubitState(c00: .one, c01: .zero, c10: .zero, c11: .zero) // |00⟩
    public static let zeroOne  = TwoQubitState(c00: .zero, c01: .one, c10: .zero, c11: .zero) // |01⟩
    public static let oneZero  = TwoQubitState(c00: .zero, c01: .zero, c10: .one, c11: .zero) // |10⟩
    public static let oneOne   = TwoQubitState(c00: .zero, c01: .zero, c10: .zero, c11: .one) // |11⟩

    // MARK: - The Four Maximally Entangled Bell States

    /// |Φ⁺⟩ = (|00⟩ + |11⟩) / √2
    public static let bellPhiPlus = TwoQubitState(
        c00: .oneOverSqrt2, c01: .zero,
        c10: .zero, c11: .oneOverSqrt2
    )

    /// |Φ⁻⟩ = (|00⟩ - |11⟩) / √2
    public static let bellPhiMinus = TwoQubitState(
        c00: .oneOverSqrt2, c01: .zero,
        c10: .zero, c11: -.oneOverSqrt2
    )

    /// |Ψ⁺⟩ = (|01⟩ + |10⟩) / √2
    public static let bellPsiPlus = TwoQubitState(
        c00: .zero, c01: .oneOverSqrt2,
        c10: .oneOverSqrt2, c11: .zero
    )

    /// |Ψ⁻⟩ = (|01⟩ - |10⟩) / √2 (Singlet State)
    public static let bellPsiMinus = TwoQubitState(
        c00: .zero, c01: .oneOverSqrt2,
        c10: -.oneOverSqrt2, c11: .zero
    )

    // MARK: - Joint Probabilities

    public var prob00: Double { max(0.0, min(1.0, c00.magnitudeSquared)) }
    public var prob01: Double { max(0.0, min(1.0, c01.magnitudeSquared)) }
    public var prob10: Double { max(0.0, min(1.0, c10.magnitudeSquared)) }
    public var prob11: Double { max(0.0, min(1.0, c11.magnitudeSquared)) }

    // MARK: - Marginal Probabilities

    /// Probability that Qubit A is measured as 0: P(A=0) = |c00|² + |c01|²
    public var probA0: Double { prob00 + prob01 }

    /// Probability that Qubit A is measured as 1: P(A=1) = |c10|² + |c11|²
    public var probA1: Double { prob10 + prob11 }

    /// Probability that Qubit B is measured as 0: P(B=0) = |c00|² + |c10|²
    public var probB0: Double { prob00 + prob10 }

    /// Probability that Qubit B is measured as 1: P(B=1) = |c01|² + |c11|²
    public var probB1: Double { prob01 + prob11 }

    // MARK: - Reduced Density Matrices & Bloch Vectors

    /// Reduced Bloch Vector for Qubit A (Trace over B)
    public var blochVectorA: BlochVector {
        let x = 2.0 * (c00 * c10.conjugate + c01 * c11.conjugate).real
        let y = 2.0 * (c00 * c10.conjugate + c01 * c11.conjugate).imaginary
        let z = (c00.magnitudeSquared + c01.magnitudeSquared) - (c10.magnitudeSquared + c11.magnitudeSquared)
        return BlochVector(x: x, y: y, z: z)
    }

    /// Reduced Bloch Vector for Qubit B (Trace over A)
    public var blochVectorB: BlochVector {
        let x = 2.0 * (c00 * c01.conjugate + c10 * c11.conjugate).real
        let y = 2.0 * (c00 * c01.conjugate + c10 * c11.conjugate).imaginary
        let z = (c00.magnitudeSquared + c10.magnitudeSquared) - (c01.magnitudeSquared + c11.magnitudeSquared)
        return BlochVector(x: x, y: y, z: z)
    }

    // MARK: - Entanglement Quantifiers

    /// Concurrence C(ψ) ∈ [0, 1]: 0 = Separable/Independent, 1 = Maximally Entangled
    /// C(ψ) = 2 * |c00*c11 - c01*c10|
    public var concurrence: Double {
        let det = (c00 * c11) - (c01 * c10)
        return max(0.0, min(1.0, 2.0 * det.magnitude))
    }

    /// Entanglement percentage for UI display (0% to 100%)
    public var entanglementPercentage: Int {
        return Int(round(concurrence * 100))
    }

    /// Is the state entangled? (Concurrence > 0.05)
    public var isEntangled: Bool {
        return concurrence > 0.05
    }

    // MARK: - Dirac Formula Display

    public var diracFormula: String {
        if isClose(to: .bellPhiPlus) { return "(|00⟩ + |11⟩)/√2  [|Φ⁺⟩]" }
        if isClose(to: .bellPhiMinus) { return "(|00⟩ - |11⟩)/√2  [|Φ⁻⟩]" }
        if isClose(to: .bellPsiPlus) { return "(|01⟩ + |10⟩)/√2  [|Ψ⁺⟩]" }
        if isClose(to: .bellPsiMinus) { return "(|01⟩ - |10⟩)/√2  [|Ψ⁻⟩]" }
        if isClose(to: .zeroZero) { return "|00⟩" }
        if isClose(to: .oneOne) { return "|11⟩" }
        if isClose(to: .zeroOne) { return "|01⟩" }
        if isClose(to: .oneZero) { return "|10⟩" }

        var terms: [String] = []
        if c00.magnitude > 1e-3 { terms.append("\(c00.description)|00⟩") }
        if c01.magnitude > 1e-3 { terms.append("\(c01.description)|01⟩") }
        if c10.magnitude > 1e-3 { terms.append("\(c10.description)|10⟩") }
        if c11.magnitude > 1e-3 { terms.append("\(c11.description)|11⟩") }

        return terms.isEmpty ? "|00⟩" : terms.joined(separator: " + ")
    }

    public func isClose(to other: TwoQubitState, tolerance: Double = 1e-4) -> Bool {
        let overlap = (c00.conjugate * other.c00 +
                       c01.conjugate * other.c01 +
                       c10.conjugate * other.c10 +
                       c11.conjugate * other.c11).magnitude
        return abs(overlap - 1.0) < tolerance
    }
}
