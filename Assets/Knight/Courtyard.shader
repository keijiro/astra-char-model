Shader "Knight/Courtyard"
{
HLSLINCLUDE

#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"

void VertCommon(float4 position : POSITION,
                out float4 outPosition : SV_Position,
                out float3 outWorld : TEXCOORD0)
{
    outWorld = TransformObjectToWorld(position.xyz);
    outPosition = TransformWorldToHClip(outWorld);
}

float Line(float d, float width)
{
    float aa = max(fwidth(d), 0.0001);
    return 1 - smoothstep(width - aa, width + aa, abs(d));
}

float4 FragCommon(float4 position : SV_Position, float3 world : TEXCOORD0) : SV_Target
{
    float2 uv = position.xy / _ScaledScreenParams.xy;
    float2 tile = mul(float2x2(0.8, -0.6, 0.6, 0.8), world.xz) * 0.85 + 0.5;
    float2 q = abs(frac(tile) - 0.5);
    float edge = 0.5 - max(q.x, q.y);
    float diamond = 1 - q.x - q.y;
    float mortar = Line(edge, 0.0018) * 0.066;
    float inlay = Line(diamond, 0.039) * 0.14 + Line(diamond, 0.021) * 0.08;
    float stone = frac(dot(floor(tile), float2(0.143, 0.651)));
    float radius = distance(world, GetObjectToWorldMatrix()._m03_m13_m23);
    float fade = 1 - smoothstep(1, 5, radius);

    float3 base = float3(0.88, 0.84, 0.79);
    base += ((stone - 0.5) * 0.038 - mortar - inlay) * fade;
    base += 0.038 - dot(uv - 0.5, uv - 0.5) * 0.18;
    base = lerp(float3(0.88, 0.85, 0.83), base, fade);

    float shadow = MainLightRealtimeShadow(TransformWorldToShadowCoord(world));
    base *= lerp(float3(0.82, 0.79, 0.82), 1, shadow);
    base *= 1 - 0.175 * exp(-8 * radius * radius);
    return float4(SRGBToLinear(base), 1);
}

ENDHLSL

    SubShader
    {
        Tags { "RenderPipeline" = "UniversalPipeline" "RenderType" = "Opaque" }

        Pass
        {
            Name "Limestone"
            HLSLPROGRAM
            #pragma vertex VertCommon
            #pragma fragment FragCommon
            #pragma multi_compile _ _MAIN_LIGHT_SHADOWS _MAIN_LIGHT_SHADOWS_CASCADE
            #pragma multi_compile_fragment _ _SHADOWS_SOFT _SHADOWS_SOFT_LOW _SHADOWS_SOFT_MEDIUM _SHADOWS_SOFT_HIGH
            ENDHLSL
        }

        UsePass "Universal Render Pipeline/Lit/DepthOnly"
    }
}
