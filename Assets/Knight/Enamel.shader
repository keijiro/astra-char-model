Shader "Knight/Enamel"
{
    Properties
    {
        [HideInInspector] _Cull("Cull", Float) = 2
    }

HLSLINCLUDE

#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"

// UV0 stores the rest position so the flecks follow the skin.
void VertCommon(float4 position : POSITION,
                float3 normal : NORMAL,
                float4 color : COLOR,
                float3 rest : TEXCOORD0,
                out float4 outPosition : SV_Position,
                out float3 outNormal : TEXCOORD0,
                out float4 outColor : COLOR,
                out float3 outRest : TEXCOORD1)
{
    outPosition = TransformObjectToHClip(position.xyz);
    outNormal = TransformObjectToWorldNormal(normal);
    outColor = color;
    outRest = rest;
}

float Fleck(float3 pos)
{
    float3 p = frac(floor(pos) * float3(0.1031, 0.11369, 0.13787));
    p += dot(p, p.yzx + 19.19);
    return frac((p.x + p.y) * p.z);
}

float4 FragCommon(float3 normal : TEXCOORD0,
                  float4 color : COLOR,
                  float3 rest : TEXCOORD1) : SV_Target
{
    // The palette uses sRGB vertex colors. Alpha identifies the finish.
    float3 n = normalize(normal);
    float3 l = GetMainLight().direction;
    float3 v = -GetViewForwardDir();
    float diffuse = dot(n, l);
    float metal = 1 - step(0.12, abs(color.a - 1.0 / 3));
    float painted = step(0.1, color.a);
    float grain = Fleck(rest * 23);
    float variation = (step(0.77, grain) - step(grain, 0.19)) * 0.035;
    float3 albedo = color.rgb * (1 + painted * variation);
    float3 shade = lerp(float3(0.69, 0.66, 0.69), float3(1.11, 1.10, 1.08),
                        saturate(diffuse * 0.63 + 0.47));
    shade = lerp(lerp(0.87, 1.04, saturate(diffuse + 0.38)), shade, painted);
    float shine = saturate(dot(n, normalize(l + v)));
    float glint = smoothstep(0.92, 1, shine + variation * 0.65);
    float rim = pow(1 - saturate(dot(n, v)), 4) * saturate(n.y + 0.28);
    float3 rgb = albedo * shade + metal * glint * 0.085 + rim * 0.09;
    return float4(SRGBToLinear(saturate(rgb)), 1);
}

ENDHLSL

    SubShader
    {
        Tags { "RenderPipeline" = "UniversalPipeline" "RenderType" = "Opaque" }

        Pass
        {
            Name "Enamel"
            Tags { "LightMode" = "UniversalForward" }
            HLSLPROGRAM
            #pragma vertex VertCommon
            #pragma fragment FragCommon
            ENDHLSL
        }

        UsePass "Universal Render Pipeline/Lit/ShadowCaster"
        UsePass "Universal Render Pipeline/Lit/DepthOnly"
    }
}
