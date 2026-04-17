#include <metal_stdlib>
using namespace metal;

struct Uniforms {
    float4x4 modelViewProjectionMatrix;
    float4x4 modelMatrix; 
};

struct Light {
    packed_float3 position;
    packed_float3 color;
    float intensity;
    float padding;
};

struct Material {
    packed_float3 ambientColor;
    packed_float3 diffuseColor;
    packed_float3 specularColor;
    float shininess;
    float padding;
};

struct VertexIn {
    float3 position [[attribute(0)]];
    float3 normal   [[attribute(1)]];
};

struct VertexOut {
    float4 position [[position]];
    float3 normal;      
    float3 worldPosition; 
};

vertex VertexOut vertex_main(const VertexIn in [[stage_in]],
                              constant Uniforms &uniforms [[buffer(0)]]) {
    VertexOut out;
    out.position = uniforms.modelViewProjectionMatrix * float4(in.position, 1.0);
    out.normal = (uniforms.modelMatrix * float4(in.normal, 0.0)).xyz;
    out.worldPosition = (uniforms.modelMatrix * float4(in.position, 1.0)).xyz;
    return out;
}

fragment float4 fragment_main(VertexOut in [[stage_in]],
                              constant Light &light [[buffer(1)]],
                              constant Material &material [[buffer(2)]]) {
    
    float3 n = normalize(in.normal);
    
    // Simple normal-based coloring (green/blue gradient)
    float3 baseColor = 0.5 + 0.5 * n;
    
    // Specular highlight from light
    float3 viewDir = normalize(float3(0, 0, 3) - in.worldPosition);
    float3 lightDir = normalize(light.position - in.worldPosition);
    float3 halfVec = normalize(lightDir + viewDir);
    float spec = pow(max(dot(n, halfVec), 0.0), material.shininess);
    
    float3 finalColor = baseColor * 0.6 + float3(spec) * light.intensity * 0.5;
    
    return float4(finalColor, 1.0);
}