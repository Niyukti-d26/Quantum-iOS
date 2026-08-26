import Foundation

/// Represents a complex number z = a + bi with real and imaginary parts.
public struct ComplexNumber: Equatable, Hashable, Sendable, CustomStringConvertible {
    public var real: Double
    public var imaginary: Double

    public init(real: Double, imaginary: Double = 0.0) {
        self.real = real
        self.imaginary = imaginary
    }

    public static let zero = ComplexNumber(real: 0.0, imaginary: 0.0)
    public static let one = ComplexNumber(real: 1.0, imaginary: 0.0)
    public static let minusOne = ComplexNumber(real: -1.0, imaginary: 0.0)
    public static let i = ComplexNumber(real: 0.0, imaginary: 1.0)
    public static let minusI = ComplexNumber(real: 0.0, imaginary: -1.0)
    public static let oneOverSqrt2 = ComplexNumber(real: 1.0 / sqrt(2.0), imaginary: 0.0)
    public static let iOverSqrt2 = ComplexNumber(real: 0.0, imaginary: 1.0 / sqrt(2.0))

    /// |z|² = a² + b²
    public var magnitudeSquared: Double {
        return real * real + imaginary * imaginary
    }

    /// |z| = √(a² + b²)
    public var magnitude: Double {
        return sqrt(magnitudeSquared)
    }

    /// Complex conjugate z* = a - bi
    public var conjugate: ComplexNumber {
        return ComplexNumber(real: real, imaginary: -imaginary)
    }

    /// Phase angle φ in radians [-π, π]
    public var phase: Double {
        return atan2(imaginary, real)
    }

    /// Polar form constructor z = r * e^(iθ)
    public static func fromPolar(r: Double, theta: Double) -> ComplexNumber {
        return ComplexNumber(real: r * cos(theta), imaginary: r * sin(theta))
    }

    // MARK: - Operators

    public static func + (lhs: ComplexNumber, rhs: ComplexNumber) -> ComplexNumber {
        return ComplexNumber(real: lhs.real + rhs.real, imaginary: lhs.imaginary + rhs.imaginary)
    }

    public static func - (lhs: ComplexNumber, rhs: ComplexNumber) -> ComplexNumber {
        return ComplexNumber(real: lhs.real - rhs.real, imaginary: lhs.imaginary - rhs.imaginary)
    }

    public static prefix func - (val: ComplexNumber) -> ComplexNumber {
        return ComplexNumber(real: -val.real, imaginary: -val.imaginary)
    }

    public static func * (lhs: ComplexNumber, rhs: ComplexNumber) -> ComplexNumber {
        return ComplexNumber(
            real: lhs.real * rhs.real - lhs.imaginary * rhs.imaginary,
            imaginary: lhs.real * rhs.imaginary + lhs.imaginary * rhs.real
        )
    }

    public static func * (lhs: ComplexNumber, rhs: Double) -> ComplexNumber {
        return ComplexNumber(real: lhs.real * rhs, imaginary: lhs.imaginary * rhs)
    }

    public static func * (lhs: Double, rhs: ComplexNumber) -> ComplexNumber {
        return ComplexNumber(real: lhs * rhs.real, imaginary: lhs * rhs.imaginary)
    }

    public static func / (lhs: ComplexNumber, rhs: Double) -> ComplexNumber {
        return ComplexNumber(real: lhs.real / rhs, imaginary: lhs.imaginary / rhs)
    }

    public static func / (lhs: ComplexNumber, rhs: ComplexNumber) -> ComplexNumber {
        let denom = rhs.magnitudeSquared
        guard denom > 1e-15 else { return .zero }
        return ComplexNumber(
            real: (lhs.real * rhs.real + lhs.imaginary * rhs.imaginary) / denom,
            imaginary: (lhs.imaginary * rhs.real - lhs.real * rhs.imaginary) / denom
        )
    }

    public var description: String {
        let rRounded = (abs(real) < 1e-6) ? 0.0 : real
        let iRounded = (abs(imaginary) < 1e-6) ? 0.0 : imaginary

        if abs(iRounded) < 1e-6 {
            return String(format: "%.3f", rRounded)
        } else if abs(rRounded) < 1e-6 {
            if abs(iRounded - 1.0) < 1e-6 { return "i" }
            if abs(iRounded + 1.0) < 1e-6 { return "-i" }
            return String(format: "%.3fi", iRounded)
        } else {
            let sign = iRounded > 0 ? "+" : "-"
            return String(format: "%.3f %@ %.3fi", rRounded, sign, abs(iRounded))
        }
    }

    public func isClose(to other: ComplexNumber, tolerance: Double = 1e-5) -> Bool {
        return (self - other).magnitude < tolerance
    }
}
