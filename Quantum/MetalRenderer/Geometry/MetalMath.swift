import Foundation
import simd

/// 3D Math utility for Metal Model-View-Projection matrices.
public struct MetalMath {
    /// Perspective projection matrix
    public static func makePerspective(
        fovyRadians: Float,
        aspectRatio: Float,
        nearZ: Float,
        farZ: Float
    ) -> simd_float4x4 {
        let ys = 1.0 / tan(fovyRadians * 0.5)
        let xs = ys / aspectRatio
        let zs = farZ / (nearZ - farZ)
        let ws = (nearZ * farZ) / (nearZ - farZ)

        return simd_float4x4(
            SIMD4<Float>(xs,  0,   0,   0),
            SIMD4<Float>( 0, ys,   0,   0),
            SIMD4<Float>( 0,  0,  zs,  -1),
            SIMD4<Float>( 0,  0,  ws,   0)
        )
    }

    /// Look-at view matrix
    public static func makeLookAt(
        eye: SIMD3<Float>,
        target: SIMD3<Float>,
        up: SIMD3<Float>
    ) -> simd_float4x4 {
        let zAxis = simd_normalize(eye - target)
        let xAxis = simd_normalize(simd_cross(up, zAxis))
        let yAxis = simd_cross(zAxis, xAxis)

        let translation = SIMD4<Float>(
            -simd_dot(xAxis, eye),
            -simd_dot(yAxis, eye),
            -simd_dot(zAxis, eye),
            1.0
        )

        return simd_float4x4(
            SIMD4<Float>(xAxis.x, yAxis.x, zAxis.x, 0),
            SIMD4<Float>(xAxis.y, yAxis.y, zAxis.y, 0),
            SIMD4<Float>(xAxis.z, yAxis.z, zAxis.z, 0),
            translation
        )
    }

    /// Rotation matrix around arbitrary axis
    public static func makeRotation(angle: Float, axis: SIMD3<Float>) -> simd_float4x4 {
        let a = simd_normalize(axis)
        let c = cos(angle)
        let s = sin(angle)
        let mc = 1.0 - c

        let c0 = SIMD4<Float>(
            c + a.x * a.x * mc,
            a.y * a.x * mc + a.z * s,
            a.z * a.x * mc - a.y * s,
            0
        )
        let c1 = SIMD4<Float>(
            a.x * a.y * mc - a.z * s,
            c + a.y * a.y * mc,
            a.z * a.y * mc + a.x * s,
            0
        )
        let c2 = SIMD4<Float>(
            a.x * a.z * mc + a.y * s,
            a.y * a.z * mc - a.x * s,
            c + a.z * a.z * mc,
            0
        )
        let c3 = SIMD4<Float>(0, 0, 0, 1)

        return simd_float4x4(c0, c1, c2, c3)
    }

    /// Translation matrix
    public static func makeTranslation(x: Float, y: Float, z: Float) -> simd_float4x4 {
        return simd_float4x4(
            SIMD4<Float>(1, 0, 0, 0),
            SIMD4<Float>(0, 1, 0, 0),
            SIMD4<Float>(0, 0, 1, 0),
            SIMD4<Float>(x, y, z, 1)
        )
    }

    /// Scale matrix
    public static func makeScale(x: Float, y: Float, z: Float) -> simd_float4x4 {
        return simd_float4x4(
            SIMD4<Float>(x, 0, 0, 0),
            SIMD4<Float>(0, y, 0, 0),
            SIMD4<Float>(0, 0, z, 0),
            SIMD4<Float>(0, 0, 0, 1)
        )
    }

    /// Normal matrix (inverse transpose of upper 3x3 model matrix)
    public static func makeNormalMatrix(from modelMatrix: simd_float4x4) -> simd_float3x3 {
        let m = simd_float3x3(
            SIMD3<Float>(modelMatrix.columns.0.x, modelMatrix.columns.0.y, modelMatrix.columns.0.z),
            SIMD3<Float>(modelMatrix.columns.1.x, modelMatrix.columns.1.y, modelMatrix.columns.1.z),
            SIMD3<Float>(modelMatrix.columns.2.x, modelMatrix.columns.2.y, modelMatrix.columns.2.z)
        )
        return simd_transpose(simd_inverse(m))
    }
}
