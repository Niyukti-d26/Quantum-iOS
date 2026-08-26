import Foundation

/// Represents a 2x2 complex matrix for single-qubit quantum operations.
public struct Matrix2x2: Equatable, Hashable, Sendable {
    public var m00: ComplexNumber
    public var m01: ComplexNumber
    public var m10: ComplexNumber
    public var m11: ComplexNumber

    public init(m00: ComplexNumber, m01: ComplexNumber, m10: ComplexNumber, m11: ComplexNumber) {
        self.m00 = m00
        self.m01 = m01
        self.m10 = m10
        self.m11 = m11
    }

    public static let identity = Matrix2x2(
        m00: .one, m01: .zero,
        m10: .zero, m11: .one
    )

    public static let zero = Matrix2x2(
        m00: .zero, m01: .zero,
        m10: .zero, m11: .zero
    )

    /// Matrix multiplication: M1 * M2
    public static func * (lhs: Matrix2x2, rhs: Matrix2x2) -> Matrix2x2 {
        return Matrix2x2(
            m00: lhs.m00 * rhs.m00 + lhs.m01 * rhs.m10,
            m01: lhs.m00 * rhs.m01 + lhs.m01 * rhs.m11,
            m10: lhs.m10 * rhs.m00 + lhs.m11 * rhs.m10,
            m11: lhs.m10 * rhs.m01 + lhs.m11 * rhs.m11
        )
    }

    /// Scalar multiplication: c * M
    public static func * (scalar: ComplexNumber, matrix: Matrix2x2) -> Matrix2x2 {
        return Matrix2x2(
            m00: scalar * matrix.m00,
            m01: scalar * matrix.m01,
            m10: scalar * matrix.m10,
            m11: scalar * matrix.m11
        )
    }

    /// Scalar multiplication: d * M
    public static func * (scalar: Double, matrix: Matrix2x2) -> Matrix2x2 {
        return Matrix2x2(
            m00: matrix.m00 * scalar,
            m01: matrix.m01 * scalar,
            m10: matrix.m10 * scalar,
            m11: matrix.m11 * scalar
        )
    }

    /// Vector multiplication: M * [alpha, beta]^T -> [alpha', beta']^T
    public func multiply(alpha: ComplexNumber, beta: ComplexNumber) -> (ComplexNumber, ComplexNumber) {
        let newAlpha = m00 * alpha + m01 * beta
        let newBeta = m10 * alpha + m11 * beta
        return (newAlpha, newBeta)
    }

    /// Hermitian adjoint (conjugate transpose) M†
    public var adjoint: Matrix2x2 {
        return Matrix2x2(
            m00: m00.conjugate,
            m01: m10.conjugate,
            m10: m01.conjugate,
            m11: m11.conjugate
        )
    }

    /// Checks if the matrix is unitary (M† M == I)
    public var isUnitary: Bool {
        let prod = adjoint * self
        return prod.m00.isClose(to: .one) &&
               prod.m01.isClose(to: .zero) &&
               prod.m10.isClose(to: .zero) &&
               prod.m11.isClose(to: .one)
    }
}
