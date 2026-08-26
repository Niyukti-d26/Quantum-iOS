import Foundation
import simd

/// Represents the 3D Bloch vector (x, y, z) on the unit Bloch sphere.
public struct BlochVector: Equatable, Hashable, Sendable, CustomStringConvertible {
    public var x: Double
    public var y: Double
    public var z: Double

    public init(x: Double, y: Double, z: Double) {
        self.x = x
        self.y = y
        self.z = z
    }

    public init(x: Double, y: Double, z: Double, theta: Double, phi: Double) {
        self.x = x
        self.y = y
        self.z = z
    }

    /// Standard basis Bloch vectors
    public static let zeroState = BlochVector(x: 0, y: 0, z: 1)       // |0⟩: North Pole
    public static let oneState = BlochVector(x: 0, y: 0, z: -1)      // |1⟩: South Pole
    public static let plusState = BlochVector(x: 1, y: 0, z: 0)      // |+⟩: +X axis
    public static let minusState = BlochVector(x: -1, y: 0, z: 0)    // |-⟩: -X axis
    public static let plusIState = BlochVector(x: 0, y: 1, z: 0)     // |+i⟩: +Y axis
    public static let minusIState = BlochVector(x: 0, y: -1, z: 0)    // |-i⟩: -Y axis

    /// Converts complex amplitudes α and β to Bloch vector (x, y, z)
    public static func from(alpha: ComplexNumber, beta: ComplexNumber) -> BlochVector {
        let alphaStarBeta = alpha.conjugate * beta
        let x = 2.0 * alphaStarBeta.real
        let y = 2.0 * alphaStarBeta.imaginary
        let z = alpha.magnitudeSquared - beta.magnitudeSquared
        return BlochVector(x: x, y: y, z: z)
    }

    /// Polar angle θ (colatitude) in radians [0, π]
    public var theta: Double {
        let clampedZ = max(-1.0, min(1.0, z))
        return acos(clampedZ)
    }

    /// Polar angle in degrees [0°, 180°]
    public var thetaDegrees: Double {
        return theta * 180.0 / .pi
    }

    /// Azimuthal angle φ (longitude) in radians [-π, π]
    public var phi: Double {
        return atan2(y, x)
    }

    /// Azimuthal angle in degrees [-180°, 180°]
    public var phiDegrees: Double {
        return phi * 180.0 / .pi
    }

    /// Length of vector (should be 1.0 for pure states, <1.0 when entangled)
    public var length: Double {
        return sqrt(x * x + y * y + z * z)
    }

    /// Normalized unit vector
    public var normalized: BlochVector {
        let len = length
        guard len > 1e-12 else { return .zeroState }
        return BlochVector(x: x / len, y: y / len, z: z / len)
    }

    /// SIMD3 representation for Metal rendering
    public var simdFloat3: SIMD3<Float> {
        return SIMD3<Float>(Float(x), Float(y), Float(z))
    }

    public static func slerp(from v0: BlochVector, to v1: BlochVector, t: Double) -> BlochVector {
        let clampedT = max(0.0, min(1.0, t))
        let u0 = v0.normalized
        let u1 = v1.normalized

        var dot = u0.x * u1.x + u0.y * u1.y + u0.z * u1.z
        dot = max(-1.0, min(1.0, dot))

        if dot > 0.9995 {
            let rx = u0.x + clampedT * (u1.x - u0.x)
            let ry = u0.y + clampedT * (u1.y - u0.y)
            let rz = u0.z + clampedT * (u1.z - u0.z)
            return BlochVector(x: rx, y: ry, z: rz).normalized
        }

        if dot < -0.9995 {
            var ortho = BlochVector(x: -u0.y, y: u0.x, z: 0)
            if ortho.length < 0.1 {
                ortho = BlochVector(x: 0, y: -u0.z, z: u0.y)
            }
            ortho = ortho.normalized
            let angle = Double.pi * clampedT
            let rx = u0.x * cos(angle) + ortho.x * sin(angle)
            let ry = u0.y * cos(angle) + ortho.y * sin(angle)
            let rz = u0.z * cos(angle) + ortho.z * sin(angle)
            return BlochVector(x: rx, y: ry, z: rz).normalized
        }

        let theta = acos(dot)
        let sinTheta = sin(theta)
        let w0 = sin((1.0 - clampedT) * theta) / sinTheta
        let w1 = sin(clampedT * theta) / sinTheta

        let rx = w0 * u0.x + w1 * u1.x
        let ry = w0 * u0.y + w1 * u1.y
        let rz = w0 * u0.z + w1 * u1.z
        return BlochVector(x: rx, y: ry, z: rz).normalized
    }

    public var description: String {
        return String(format: "(x: %.3f, y: %.3f, z: %.3f)", x, y, z)
    }
}
