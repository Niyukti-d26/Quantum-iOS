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

// MARK: - Vertex Shader
vertex VertexOutput blochVertexShader(
    VertexInput in [[stage_in]],
    constant Uniforms &uniforms [[buffer(1)]]
) {
    VertexOutput out;
    float4 worldPos = uniforms.modelMatrix * float4(in.position, 1.0);
    out.worldPosition = worldPos.xyz;
    
    // Normal transform (using upper 3x3 of model matrix)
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

// MARK: - Fragment Shader
fragment float4 blochFragmentShader(
    VertexOutput in [[stage_in]],
    constant Uniforms &uniforms [[buffer(1)]]
) {
    if (uniforms.isLineOrWireframe != 0) {
        // Direct glowing line emission without shadow
        return in.color;
    }

    float3 N = normalize(in.worldNormal);
    float3 L = normalize(-uniforms.lightDirection.xyz);
    float3 V = normalize(uniforms.cameraPosition.xyz - in.worldPosition);
    float3 H = normalize(L + V);

    // Ambient
    float3 ambient = uniforms.ambientIntensity * in.color.rgb;

    // Diffuse
    float NdotL = max(dot(N, L), 0.0);
    float3 diffuse = uniforms.diffuseIntensity * NdotL * in.color.rgb;

    // Specular (Blinn-Phong)
    float NdotH = max(dot(N, H), 0.0);
    float spec = pow(NdotH, uniforms.shininess);
    float3 specular = uniforms.specularIntensity * spec * float3(1.0, 1.0, 1.0);

    // Fresnel / Rim Glow effect for quantum aura
    float rim = 1.0 - max(dot(V, N), 0.0);
    rim = pow(rim, 2.5);
    float3 rimGlow = uniforms.rimGlowIntensity * rim * float3(0.0, 0.94, 1.0); // Cyan quantum glow

    float3 finalColor = ambient + diffuse + specular + rimGlow;
    float alpha = in.color.a;

    return float4(finalColor, alpha);
}
