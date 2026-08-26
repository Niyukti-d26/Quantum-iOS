import Foundation
import Metal
import MetalKit
import simd

/// Uniform buffer struct for Metal shaders (aligned to 16/256 bytes)
public struct MetalUniforms {
    public var modelMatrix: simd_float4x4
    public var viewMatrix: simd_float4x4
    public var projectionMatrix: simd_float4x4
    public var cameraPosition: SIMD4<Float>
    public var lightDirection: SIMD4<Float>
    public var colorMultiplier: SIMD4<Float>
    public var ambientIntensity: Float
    public var diffuseIntensity: Float
    public var specularIntensity: Float
    public var shininess: Float
    public var rimGlowIntensity: Float
    public var isLineOrWireframe: Int32
    public var _padding: SIMD4<Float> = SIMD4<Float>(0, 0, 0, 0)
}

/// Metal Shader MSL Source Code (embedded for robust runtime & simulator execution)
public let blochShaderMSLSource = """
#include <metal_stdlib>
using namespace metal;

struct VertexInput {
    float3 position [[attribute(0)]];
    float3 normal [[attribute(1)]];
    float4 color [[attribute(2)]];
};

struct Uniforms {
    float4x4 modelMatrix;
    float4x4 viewMatrix;
    float4x4 projectionMatrix;
    float4 cameraPosition;
    float4 lightDirection;
    float4 colorMultiplier;
    float ambientIntensity;
    float diffuseIntensity;
    float specularIntensity;
    float shininess;
    float rimGlowIntensity;
    int isLineOrWireframe;
};

struct VertexOutput {
    float4 position [[position]];
    float3 worldPosition;
    float3 worldNormal;
    float4 color;
};

vertex VertexOutput blochVertexShader(
    VertexInput in [[stage_in]],
    constant Uniforms &uniforms [[buffer(1)]]
) {
    VertexOutput out;
    float4 worldPos = uniforms.modelMatrix * float4(in.position, 1.0);
    out.worldPosition = worldPos.xyz;
    
    float3x3 normalMat = float3x3(
        uniforms.modelMatrix[0].xyz,
        uniforms.modelMatrix[1].xyz,
        uniforms.modelMatrix[2].xyz
    );
    out.worldNormal = normalize(normalMat * in.normal);
    
    out.position = uniforms.projectionMatrix * uniforms.viewMatrix * worldPos;
    out.color = in.color * uniforms.colorMultiplier;
    return out;
}

fragment float4 blochFragmentShader(
    VertexOutput in [[stage_in]],
    constant Uniforms &uniforms [[buffer(1)]]
) {
    if (uniforms.isLineOrWireframe != 0) {
        return in.color;
    }

    float3 N = normalize(in.worldNormal);
    float3 L = normalize(-uniforms.lightDirection.xyz);
    float3 V = normalize(uniforms.cameraPosition.xyz - in.worldPosition);
    float3 H = normalize(L + V);

    float3 ambient = uniforms.ambientIntensity * in.color.rgb;
    float NdotL = max(dot(N, L), 0.0);
    float3 diffuse = uniforms.diffuseIntensity * NdotL * in.color.rgb;

    float NdotH = max(dot(N, H), 0.0);
    float spec = pow(NdotH, uniforms.shininess);
    float3 specular = uniforms.specularIntensity * spec * float3(1.0, 1.0, 1.0);

    float rim = 1.0 - max(dot(V, N), 0.0);
    rim = pow(rim, 2.5);
    float3 rimGlow = uniforms.rimGlowIntensity * rim * float3(0.0, 0.94, 1.0);

    float3 finalColor = ambient + diffuse + specular + rimGlow;
    float alpha = in.color.a;

    return float4(finalColor, alpha);
}
"""

/// Renderer implementing MTKViewDelegate for real-time 3D Bloch sphere visualization
public final class BlochSphereRenderer: NSObject, MTKViewDelegate {
    public let device: MTLDevice
    private let commandQueue: MTLCommandQueue
    private var pipelineState: MTLRenderPipelineState?
    private var depthState: MTLDepthStencilState?
    private var depthDisabledState: MTLDepthStencilState?

    private var meshGenerator: SphereMeshGenerator
    private var sphereMesh: MeshBuffer?
    private var ringsMesh: MeshBuffer?
    private var axesMesh: MeshBuffer?
    private var arrowMesh: MeshBuffer?
    private var guidesMesh: MeshBuffer?

    // MARK: - State Vector & Animation
    public var targetBlochVector: BlochVector = .zeroState {
        didSet {
            isAnimating = true
        }
    }
    public private(set) var currentRenderedBlochVector: BlochVector = .zeroState
    private var isAnimating: Bool = false
    private var lastUpdateTime: CFTimeInterval = 0

    // MARK: - Camera Controls
    public var cameraYaw: Float = -Float.pi / 4.0      // Horizontal orbit angle
    public var cameraPitch: Float = Float.pi / 6.0    // Vertical elevation angle
    public var cameraDistance: Float = 3.4            // Zoom distance

    public init?(metalView: MTKView) {
        guard let device = metalView.device ?? MTLCreateSystemDefaultDevice(),
              let queue = device.makeCommandQueue() else {
            return nil
        }

        self.device = device
        self.commandQueue = queue
        self.meshGenerator = SphereMeshGenerator(device: device)

        metalView.device = device
        metalView.colorPixelFormat = .bgra8Unorm
        metalView.depthStencilPixelFormat = .depth32Float
        metalView.clearColor = MTLClearColor(red: 0.04, green: 0.06, blue: 0.12, alpha: 1.0)
        metalView.sampleCount = 1

        super.init()

        metalView.delegate = self
        setupPipeline(pixelFormat: metalView.colorPixelFormat, depthFormat: metalView.depthStencilPixelFormat)
        setupStaticMeshes()
        updateDynamicMeshes(vector: targetBlochVector)
    }

    private func setupPipeline(pixelFormat: MTLPixelFormat, depthFormat: MTLPixelFormat) {
        var library: MTLLibrary? = device.makeDefaultLibrary()
        if library == nil {
            // Fallback to runtime compilation from MSL source
            do {
                library = try device.makeLibrary(source: blochShaderMSLSource, options: nil)
            } catch {
                print("Failed to compile Metal library from source: \(error)")
            }
        }

        guard let metalLib = library,
              let vertexFunction = metalLib.makeFunction(name: "blochVertexShader"),
              let fragmentFunction = metalLib.makeFunction(name: "blochFragmentShader") else {
            print("Error: Could not load Metal shader functions")
            return
        }

        let pipelineDescriptor = MTLRenderPipelineDescriptor()
        pipelineDescriptor.label = "BlochSpherePipeline"
        pipelineDescriptor.vertexFunction = vertexFunction
        pipelineDescriptor.fragmentFunction = fragmentFunction
        pipelineDescriptor.colorAttachments[0].pixelFormat = pixelFormat

        // Alpha Blending for Glassmorphism
        pipelineDescriptor.colorAttachments[0].isBlendingEnabled = true
        pipelineDescriptor.colorAttachments[0].rgbBlendOperation = .add
        pipelineDescriptor.colorAttachments[0].alphaBlendOperation = .add
        pipelineDescriptor.colorAttachments[0].sourceRGBBlendFactor = .sourceAlpha
        pipelineDescriptor.colorAttachments[0].destinationRGBBlendFactor = .oneMinusSourceAlpha
        pipelineDescriptor.colorAttachments[0].sourceAlphaBlendFactor = .one
        pipelineDescriptor.colorAttachments[0].destinationAlphaBlendFactor = .oneMinusSourceAlpha

        pipelineDescriptor.depthAttachmentPixelFormat = depthFormat

        // Vertex Descriptor
        let vertexDescriptor = MTLVertexDescriptor()
        // Position
        vertexDescriptor.attributes[0].format = .float3
        vertexDescriptor.attributes[0].offset = 0
        vertexDescriptor.attributes[0].bufferIndex = 0
        // Normal
        vertexDescriptor.attributes[1].format = .float3
        vertexDescriptor.attributes[1].offset = MemoryLayout<SIMD3<Float>>.stride
        vertexDescriptor.attributes[1].bufferIndex = 0
        // Color
        vertexDescriptor.attributes[2].format = .float4
        vertexDescriptor.attributes[2].offset = MemoryLayout<SIMD3<Float>>.stride * 2
        vertexDescriptor.attributes[2].bufferIndex = 0

        vertexDescriptor.layouts[0].stride = MemoryLayout<MetalVertex>.stride
        vertexDescriptor.layouts[0].stepRate = 1
        vertexDescriptor.layouts[0].stepFunction = .perVertex

        pipelineDescriptor.vertexDescriptor = vertexDescriptor

        do {
            pipelineState = try device.makeRenderPipelineState(descriptor: pipelineDescriptor)
        } catch {
            print("Failed to create pipeline state: \(error)")
        }

        // Depth Stencil States
        let depthDesc = MTLDepthStencilDescriptor()
        depthDesc.depthCompareFunction = .lessEqual
        depthDesc.isDepthWriteEnabled = true
        depthState = device.makeDepthStencilState(descriptor: depthDesc)

        let depthDisabledDesc = MTLDepthStencilDescriptor()
        depthDisabledDesc.depthCompareFunction = .always
        depthDisabledDesc.isDepthWriteEnabled = false
        depthDisabledState = device.makeDepthStencilState(descriptor: depthDisabledDesc)
    }

    private func setupStaticMeshes() {
        sphereMesh = meshGenerator.createSphereMesh(radius: 1.0, rings: 36, sectors: 36)
        ringsMesh = meshGenerator.createWireframeRingsMesh(radius: 1.0, segments: 72)
        axesMesh = meshGenerator.createAxesMesh(length: 1.35)
    }

    private func updateDynamicMeshes(vector: BlochVector) {
        let simdTarget = vector.simdFloat3
        arrowMesh = meshGenerator.createStateVectorArrowMesh(to: simdTarget)
        guidesMesh = meshGenerator.createProjectionGuidesMesh(target: simdTarget)
    }

    // MARK: - Gesture Handlers

    public func panCamera(deltaX: Float, deltaY: Float) {
        let sensitivity: Float = 0.008
        cameraYaw += deltaX * sensitivity
        cameraPitch += deltaY * sensitivity

        // Clamp pitch to avoid gimbal lock at poles
        let maxPitch = Float.pi / 2.0 - 0.05
        cameraPitch = max(-maxPitch, min(maxPitch, cameraPitch))
    }

    public func zoomCamera(scaleMultiplier: Float) {
        cameraDistance /= scaleMultiplier
        cameraDistance = max(1.8, min(6.0, cameraDistance))
    }

    public func resetCamera() {
        cameraYaw = -Float.pi / 4.0
        cameraPitch = Float.pi / 6.0
        cameraDistance = 3.4
    }

    // MARK: - MTKViewDelegate

    public func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}

    public func draw(in view: MTKView) {
        guard let drawable = view.currentDrawable,
              let renderPassDescriptor = view.currentRenderPassDescriptor,
              let pipelineState = pipelineState,
              let commandBuffer = commandQueue.makeCommandBuffer(),
              let renderEncoder = commandBuffer.makeRenderCommandEncoder(descriptor: renderPassDescriptor) else {
            return
        }

        // Animation update
        let currentTime = CACurrentMediaTime()
        let dt = lastUpdateTime > 0 ? currentTime - lastUpdateTime : 0.016
        lastUpdateTime = currentTime

        if isAnimating {
            let slerpSpeed = 12.0 // Smooth spring speed
            let t = min(1.0, dt * slerpSpeed)
            currentRenderedBlochVector = BlochVector.slerp(from: currentRenderedBlochVector, to: targetBlochVector, t: t)

            updateDynamicMeshes(vector: currentRenderedBlochVector)

            let diff = (currentRenderedBlochVector.simdFloat3 - targetBlochVector.simdFloat3)
            if simd_length(diff) < 0.001 {
                currentRenderedBlochVector = targetBlochVector
                updateDynamicMeshes(vector: targetBlochVector)
                isAnimating = false
            }
        }

        // Camera Positioning (Spherical to Cartesian coordinates)
        let cosPitch = cos(cameraPitch)
        let sinPitch = sin(cameraPitch)
        let cosYaw = cos(cameraYaw)
        let sinYaw = sin(cameraYaw)

        let eyeX = cameraDistance * cosPitch * sinYaw
        let eyeY = cameraDistance * cosPitch * cosYaw
        let eyeZ = cameraDistance * sinPitch

        let eye = SIMD3<Float>(eyeX, eyeY, eyeZ)
        let target = SIMD3<Float>(0, 0, 0)
        let up = SIMD3<Float>(0, 0, 1)

        let aspect = Float(view.drawableSize.width / max(view.drawableSize.height, 1))
        let projMatrix = MetalMath.makePerspective(fovyRadians: Float.pi / 4.0, aspectRatio: aspect, nearZ: 0.1, farZ: 20.0)
        let viewMatrix = MetalMath.makeLookAt(eye: eye, target: target, up: up)
        let modelMatrix = simd_float4x4(1.0)

        // Setup Uniforms
        var uniforms = MetalUniforms(
            modelMatrix: modelMatrix,
            viewMatrix: viewMatrix,
            projectionMatrix: projMatrix,
            cameraPosition: SIMD4<Float>(eye.x, eye.y, eye.z, 1.0),
            lightDirection: simd_normalize(SIMD4<Float>(-1.0, -1.0, -1.5, 0.0)),
            colorMultiplier: SIMD4<Float>(1, 1, 1, 1),
            ambientIntensity: 0.45,
            diffuseIntensity: 0.75,
            specularIntensity: 0.65,
            shininess: 32.0,
            rimGlowIntensity: 0.85,
            isLineOrWireframe: 0
        )

        renderEncoder.setRenderPipelineState(pipelineState)
        renderEncoder.setDepthStencilState(depthState)

        // 1. Draw Coordinate Axes (Lines)
        if let axes = axesMesh {
            uniforms.isLineOrWireframe = 1
            renderEncoder.setVertexBytes(&uniforms, length: MemoryLayout<MetalUniforms>.stride, index: 1)
            renderEncoder.setFragmentBytes(&uniforms, length: MemoryLayout<MetalUniforms>.stride, index: 1)
            renderEncoder.setVertexBuffer(axes.vertexBuffer, offset: 0, index: 0)
            renderEncoder.drawPrimitives(type: axes.primitiveType, vertexStart: 0, vertexCount: axes.vertexCount)
        }

        // 2. Draw Wireframe Rings (Lines)
        if let rings = ringsMesh {
            uniforms.isLineOrWireframe = 1
            renderEncoder.setVertexBytes(&uniforms, length: MemoryLayout<MetalUniforms>.stride, index: 1)
            renderEncoder.setFragmentBytes(&uniforms, length: MemoryLayout<MetalUniforms>.stride, index: 1)
            renderEncoder.setVertexBuffer(rings.vertexBuffer, offset: 0, index: 0)
            renderEncoder.drawPrimitives(type: rings.primitiveType, vertexStart: 0, vertexCount: rings.vertexCount)
        }

        // 3. Draw Projection Guides
        if let guides = guidesMesh {
            uniforms.isLineOrWireframe = 1
            renderEncoder.setVertexBytes(&uniforms, length: MemoryLayout<MetalUniforms>.stride, index: 1)
            renderEncoder.setFragmentBytes(&uniforms, length: MemoryLayout<MetalUniforms>.stride, index: 1)
            renderEncoder.setVertexBuffer(guides.vertexBuffer, offset: 0, index: 0)
            renderEncoder.drawPrimitives(type: guides.primitiveType, vertexStart: 0, vertexCount: guides.vertexCount)
        }

        // 4. Draw State Vector Arrow (3D Solid with Phong Shading)
        if let arrow = arrowMesh, let iBuf = arrow.indexBuffer {
            uniforms.isLineOrWireframe = 0
            uniforms.specularIntensity = 1.2
            uniforms.shininess = 64.0
            renderEncoder.setVertexBytes(&uniforms, length: MemoryLayout<MetalUniforms>.stride, index: 1)
            renderEncoder.setFragmentBytes(&uniforms, length: MemoryLayout<MetalUniforms>.stride, index: 1)
            renderEncoder.setVertexBuffer(arrow.vertexBuffer, offset: 0, index: 0)
            renderEncoder.drawIndexedPrimitives(
                type: arrow.primitiveType,
                indexCount: arrow.indexCount,
                indexType: .uint16,
                indexBuffer: iBuf,
                indexBufferOffset: 0
            )
        }

        // 5. Draw Translucent Sphere Shell
        if let sphere = sphereMesh, let iBuf = sphere.indexBuffer {
            uniforms.isLineOrWireframe = 0
            uniforms.ambientIntensity = 0.3
            uniforms.diffuseIntensity = 0.5
            uniforms.specularIntensity = 0.8
            uniforms.shininess = 40.0
            uniforms.rimGlowIntensity = 1.1

            renderEncoder.setVertexBytes(&uniforms, length: MemoryLayout<MetalUniforms>.stride, index: 1)
            renderEncoder.setFragmentBytes(&uniforms, length: MemoryLayout<MetalUniforms>.stride, index: 1)
            renderEncoder.setVertexBuffer(sphere.vertexBuffer, offset: 0, index: 0)
            renderEncoder.drawIndexedPrimitives(
                type: sphere.primitiveType,
                indexCount: sphere.indexCount,
                indexType: .uint16,
                indexBuffer: iBuf,
                indexBufferOffset: 0
            )
        }

        renderEncoder.endEncoding()
        commandBuffer.present(drawable)
        commandBuffer.commit()
    }
}
