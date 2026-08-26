import Foundation
import Metal
import simd

/// Vertex format matching Metal shader attribute layout
public struct MetalVertex {
    public var position: SIMD3<Float>
    public var normal: SIMD3<Float>
    public var color: SIMD4<Float>

    public init(position: SIMD3<Float>, normal: SIMD3<Float>, color: SIMD4<Float>) {
        self.position = position
        self.normal = normal
        self.color = color
    }
}

/// Metal mesh container containing vertex and index buffers
public struct MeshBuffer {
    public let vertexBuffer: MTLBuffer
    public let indexBuffer: MTLBuffer?
    public let vertexCount: Int
    public let indexCount: Int
    public let primitiveType: MTLPrimitiveType
}

/// Generates 3D meshes for the Bloch sphere, coordinate axes, rings, and state vector arrow
public final class SphereMeshGenerator {
    private let device: MTLDevice

    public init(device: MTLDevice) {
        self.device = device
    }

    // MARK: - Translucent Sphere Mesh

    public func createSphereMesh(radius: Float = 1.0, rings: Int = 36, sectors: Int = 36) -> MeshBuffer? {
        var vertices: [MetalVertex] = []
        var indices: [UInt16] = []

        let R = 1.0 / Float(rings)
        let S = 1.0 / Float(sectors)

        let sphereColor = SIMD4<Float>(0.05, 0.35, 0.70, 0.22) // Translucent quantum glass blue

        for r in 0...rings {
            let phi = Float.pi * Float(r) * R // [0, π]
            let sinPhi = sin(phi)
            let cosPhi = cos(phi)

            for s in 0...sectors {
                let theta = 2.0 * Float.pi * Float(s) * S // [0, 2π]
                let sinTheta = sin(theta)
                let cosTheta = cos(theta)

                // Coordinate system: Z is Up (North pole), X is forward (+X), Y is right (+Y)
                let x = radius * sinPhi * cosTheta
                let y = radius * sinPhi * sinTheta
                let z = radius * cosPhi

                let pos = SIMD3<Float>(x, y, z)
                let norm = simd_normalize(pos)

                vertices.append(MetalVertex(position: pos, normal: norm, color: sphereColor))
            }
        }

        for r in 0..<rings {
            for s in 0..<sectors {
                let first = UInt16(r * (sectors + 1) + s)
                let second = UInt16((r + 1) * (sectors + 1) + s)

                indices.append(first)
                indices.append(second)
                indices.append(first + 1)

                indices.append(second)
                indices.append(second + 1)
                indices.append(first + 1)
            }
        }

        guard let vBuf = device.makeBuffer(bytes: vertices, length: vertices.count * MemoryLayout<MetalVertex>.stride, options: .storageModeShared),
              let iBuf = device.makeBuffer(bytes: indices, length: indices.count * MemoryLayout<UInt16>.stride, options: .storageModeShared) else {
            return nil
        }

        return MeshBuffer(
            vertexBuffer: vBuf,
            indexBuffer: iBuf,
            vertexCount: vertices.count,
            indexCount: indices.count,
            primitiveType: .triangle
        )
    }

    // MARK: - Latitude / Longitude & Equator Wireframe Rings

    public func createWireframeRingsMesh(radius: Float = 1.0, segments: Int = 72) -> MeshBuffer? {
        var vertices: [MetalVertex] = []
        let ringColor = SIMD4<Float>(0.15, 0.50, 0.85, 0.28)
        let equatorColor = SIMD4<Float>(0.0, 0.94, 1.0, 0.75) // Bright cyan equator

        // Latitude circles at z = -0.866, -0.5, 0 (equator), 0.5, 0.866
        let latitudes: [Float] = [-0.866, -0.5, 0.0, 0.5, 0.866]

        for zVal in latitudes {
            let rCircle = sqrt(max(0.0, 1.0 - zVal * zVal)) * radius
            let zPos = zVal * radius
            let isEquator = abs(zVal) < 0.01
            let col = isEquator ? equatorColor : ringColor

            for i in 0..<segments {
                let theta0 = 2.0 * Float.pi * Float(i) / Float(segments)
                let theta1 = 2.0 * Float.pi * Float(i + 1) / Float(segments)

                let p0 = SIMD3<Float>(rCircle * cos(theta0), rCircle * sin(theta0), zPos)
                let p1 = SIMD3<Float>(rCircle * cos(theta1), rCircle * sin(theta1), zPos)

                vertices.append(MetalVertex(position: p0, normal: SIMD3<Float>(0, 0, 1), color: col))
                vertices.append(MetalVertex(position: p1, normal: SIMD3<Float>(0, 0, 1), color: col))
            }
        }

        // Longitude circles (every 45 degrees: 0, 45, 90, 135)
        let meridianCount = 4
        for m in 0..<meridianCount {
            let angle = Float(m) * Float.pi / Float(meridianCount)
            let cosA = cos(angle)
            let sinA = sin(angle)

            for i in 0..<segments {
                let phi0 = 2.0 * Float.pi * Float(i) / Float(segments)
                let phi1 = 2.0 * Float.pi * Float(i + 1) / Float(segments)

                let p0 = SIMD3<Float>(radius * sin(phi0) * cosA, radius * sin(phi0) * sinA, radius * cos(phi0))
                let p1 = SIMD3<Float>(radius * sin(phi1) * cosA, radius * sin(phi1) * sinA, radius * cos(phi1))

                vertices.append(MetalVertex(position: p0, normal: SIMD3<Float>(0, 0, 1), color: ringColor))
                vertices.append(MetalVertex(position: p1, normal: SIMD3<Float>(0, 0, 1), color: ringColor))
            }
        }

        guard let vBuf = device.makeBuffer(bytes: vertices, length: vertices.count * MemoryLayout<MetalVertex>.stride, options: .storageModeShared) else {
            return nil
        }

        return MeshBuffer(
            vertexBuffer: vBuf,
            indexBuffer: nil,
            vertexCount: vertices.count,
            indexCount: 0,
            primitiveType: .line
        )
    }

    // MARK: - 3D Coordinate Axes (+X Red, +Y Green, +Z Blue/Cyan)

    public func createAxesMesh(length: Float = 1.35) -> MeshBuffer? {
        var vertices: [MetalVertex] = []

        let xPosColor = SIMD4<Float>(1.0, 0.35, 0.35, 0.95) // Red +X (|+)
        let xNegColor = SIMD4<Float>(0.6, 0.15, 0.15, 0.5)  // Dark Red -X (|-)
        let yPosColor = SIMD4<Float>(0.35, 1.0, 0.55, 0.95) // Green +Y (|+i)
        let yNegColor = SIMD4<Float>(0.15, 0.6, 0.25, 0.5)  // Dark Green -Y (|-i)
        let zPosColor = SIMD4<Float>(0.25, 0.8, 1.0, 0.95)  // Blue/Cyan +Z (|0⟩)
        let zNegColor = SIMD4<Float>(0.15, 0.4, 0.7, 0.5)   // Dark Blue -Z (|1⟩)

        // X-Axis
        vertices.append(MetalVertex(position: SIMD3<Float>(-length, 0, 0), normal: SIMD3<Float>(0, 1, 0), color: xNegColor))
        vertices.append(MetalVertex(position: SIMD3<Float>(0, 0, 0), normal: SIMD3<Float>(0, 1, 0), color: xNegColor))
        vertices.append(MetalVertex(position: SIMD3<Float>(0, 0, 0), normal: SIMD3<Float>(0, 1, 0), color: xPosColor))
        vertices.append(MetalVertex(position: SIMD3<Float>(length, 0, 0), normal: SIMD3<Float>(0, 1, 0), color: xPosColor))

        // Y-Axis
        vertices.append(MetalVertex(position: SIMD3<Float>(0, -length, 0), normal: SIMD3<Float>(1, 0, 0), color: yNegColor))
        vertices.append(MetalVertex(position: SIMD3<Float>(0, 0, 0), normal: SIMD3<Float>(1, 0, 0), color: yNegColor))
        vertices.append(MetalVertex(position: SIMD3<Float>(0, 0, 0), normal: SIMD3<Float>(1, 0, 0), color: yPosColor))
        vertices.append(MetalVertex(position: SIMD3<Float>(0, length, 0), normal: SIMD3<Float>(1, 0, 0), color: yPosColor))

        // Z-Axis (Vertical: |0⟩ North, |1⟩ South)
        vertices.append(MetalVertex(position: SIMD3<Float>(0, 0, -length), normal: SIMD3<Float>(1, 0, 0), color: zNegColor))
        vertices.append(MetalVertex(position: SIMD3<Float>(0, 0, 0), normal: SIMD3<Float>(1, 0, 0), color: zNegColor))
        vertices.append(MetalVertex(position: SIMD3<Float>(0, 0, 0), normal: SIMD3<Float>(1, 0, 0), color: zPosColor))
        vertices.append(MetalVertex(position: SIMD3<Float>(0, 0, length), normal: SIMD3<Float>(1, 0, 0), color: zPosColor))

        // Add tick marks at ±1.0
        let tickSize: Float = 0.04
        let ticks: [(SIMD3<Float>, SIMD3<Float>, SIMD4<Float>)] = [
            (SIMD3<Float>(1.0, -tickSize, 0), SIMD3<Float>(1.0, tickSize, 0), xPosColor),
            (SIMD3<Float>(-1.0, -tickSize, 0), SIMD3<Float>(-1.0, tickSize, 0), xNegColor),
            (SIMD3<Float>(-tickSize, 1.0, 0), SIMD3<Float>(tickSize, 1.0, 0), yPosColor),
            (SIMD3<Float>(-tickSize, -1.0, 0), SIMD3<Float>(tickSize, -1.0, 0), yNegColor),
            (SIMD3<Float>(0, -tickSize, 1.0), SIMD3<Float>(0, tickSize, 1.0), zPosColor),
            (SIMD3<Float>(0, -tickSize, -1.0), SIMD3<Float>(0, tickSize, -1.0), zNegColor)
        ]

        for (p0, p1, col) in ticks {
            vertices.append(MetalVertex(position: p0, normal: SIMD3<Float>(0, 1, 0), color: col))
            vertices.append(MetalVertex(position: p1, normal: SIMD3<Float>(0, 1, 0), color: col))
        }

        guard let vBuf = device.makeBuffer(bytes: vertices, length: vertices.count * MemoryLayout<MetalVertex>.stride, options: .storageModeShared) else {
            return nil
        }

        return MeshBuffer(
            vertexBuffer: vBuf,
            indexBuffer: nil,
            vertexCount: vertices.count,
            indexCount: 0,
            primitiveType: .line
        )
    }

    // MARK: - Dynamic State Vector Arrow (3D Cylinder + Cone Tip)

    public func createStateVectorArrowMesh(
        to target: SIMD3<Float>,
        stemRadius: Float = 0.024,
        coneRadius: Float = 0.065,
        coneLength: Float = 0.18,
        segments: Int = 16
    ) -> MeshBuffer? {
        var vertices: [MetalVertex] = []
        var indices: [UInt16] = []

        let length = simd_length(target)
        guard length > 1e-4 else { return nil }

        let dir = simd_normalize(target)

        // Find orthogonal basis vectors
        var up = SIMD3<Float>(0, 0, 1)
        if abs(simd_dot(dir, up)) > 0.95 {
            up = SIMD3<Float>(0, 1, 0)
        }
        let right = simd_normalize(simd_cross(dir, up))
        let forward = simd_cross(right, dir)

        let stemEndPos = dir * max(0.0, length - coneLength)
        let stemColor = SIMD4<Float>(0.0, 0.94, 1.0, 1.0)       // Neon cyan
        let tipColor = SIMD4<Float>(0.75, 0.35, 1.0, 1.0)       // Electric violet tip

        // 1. Stem Cylinder
        let baseIndex = UInt16(vertices.count)
        for i in 0...segments {
            let angle = 2.0 * Float.pi * Float(i) / Float(segments)
            let cosA = cos(angle)
            let sinA = sin(angle)

            let radial = right * cosA + forward * sinA
            let norm = radial

            let pBottom = radial * stemRadius
            let pTop = stemEndPos + radial * stemRadius

            vertices.append(MetalVertex(position: pBottom, normal: norm, color: stemColor))
            vertices.append(MetalVertex(position: pTop, normal: norm, color: stemColor))
        }

        for i in 0..<segments {
            let idx0 = baseIndex + UInt16(i * 2)
            let idx1 = idx0 + 1
            let idx2 = baseIndex + UInt16((i + 1) * 2)
            let idx3 = idx2 + 1

            indices.append(idx0)
            indices.append(idx1)
            indices.append(idx2)

            indices.append(idx1)
            indices.append(idx3)
            indices.append(idx2)
        }

        // 2. Cone Tip
        let coneBaseIndex = UInt16(vertices.count)
        let tipPos = dir * length

        for i in 0...segments {
            let angle = 2.0 * Float.pi * Float(i) / Float(segments)
            let cosA = cos(angle)
            let sinA = sin(angle)

            let radial = right * cosA + forward * sinA
            let pConeBase = stemEndPos + radial * coneRadius
            let coneNorm = simd_normalize(radial + dir * 0.3)

            vertices.append(MetalVertex(position: pConeBase, normal: coneNorm, color: tipColor))
        }

        let tipIndex = UInt16(vertices.count)
        vertices.append(MetalVertex(position: tipPos, normal: dir, color: tipColor))

        for i in 0..<segments {
            let b0 = coneBaseIndex + UInt16(i)
            let b1 = coneBaseIndex + UInt16(i + 1)

            indices.append(b0)
            indices.append(tipIndex)
            indices.append(b1)
        }

        // 3. Tip sphere cap highlight for visual clarity
        let capIndex = UInt16(vertices.count)
        vertices.append(MetalVertex(position: tipPos + dir * 0.01, normal: dir, color: SIMD4<Float>(1.0, 1.0, 1.0, 1.0)))
        for i in 0..<segments {
            let b0 = coneBaseIndex + UInt16(i)
            let b1 = coneBaseIndex + UInt16(i + 1)
            indices.append(b1)
            indices.append(capIndex)
            indices.append(b0)
        }

        guard let vBuf = device.makeBuffer(bytes: vertices, length: vertices.count * MemoryLayout<MetalVertex>.stride, options: .storageModeShared),
              let iBuf = device.makeBuffer(bytes: indices, length: indices.count * MemoryLayout<UInt16>.stride, options: .storageModeShared) else {
            return nil
        }

        return MeshBuffer(
            vertexBuffer: vBuf,
            indexBuffer: iBuf,
            vertexCount: vertices.count,
            indexCount: indices.count,
            primitiveType: .triangle
        )
    }

    // MARK: - Equatorial and Z-Axis Projection Guides

    public func createProjectionGuidesMesh(target: SIMD3<Float>) -> MeshBuffer? {
        var vertices: [MetalVertex] = []
        let guideColor = SIMD4<Float>(0.0, 0.94, 1.0, 0.45)   // Cyan dashed guide
        let zGuideColor = SIMD4<Float>(0.6, 0.4, 1.0, 0.45)   // Violet dashed guide

        let eqProj = SIMD3<Float>(target.x, target.y, 0)
        let zProj = SIMD3<Float>(0, 0, target.z)

        // Line 1: State vector tip -> Equatorial plane (x, y, 0)
        vertices.append(MetalVertex(position: target, normal: SIMD3<Float>(0, 0, 1), color: guideColor))
        vertices.append(MetalVertex(position: eqProj, normal: SIMD3<Float>(0, 0, 1), color: guideColor))

        // Line 2: Origin -> Equatorial projection (x, y, 0) [shows phase phi]
        vertices.append(MetalVertex(position: SIMD3<Float>(0, 0, 0), normal: SIMD3<Float>(0, 0, 1), color: guideColor))
        vertices.append(MetalVertex(position: eqProj, normal: SIMD3<Float>(0, 0, 1), color: guideColor))

        // Line 3: State vector tip -> Z axis (0, 0, z) [shows amplitude z]
        vertices.append(MetalVertex(position: target, normal: SIMD3<Float>(0, 0, 1), color: zGuideColor))
        vertices.append(MetalVertex(position: zProj, normal: SIMD3<Float>(0, 0, 1), color: zGuideColor))

        guard let vBuf = device.makeBuffer(bytes: vertices, length: vertices.count * MemoryLayout<MetalVertex>.stride, options: .storageModeShared) else {
            return nil
        }

        return MeshBuffer(
            vertexBuffer: vBuf,
            indexBuffer: nil,
            vertexCount: vertices.count,
            indexCount: 0,
            primitiveType: .line
        )
    }
}
