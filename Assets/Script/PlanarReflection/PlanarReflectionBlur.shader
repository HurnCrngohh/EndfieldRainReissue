Shader "Hidden/PlanarReflectionBlur"
{
    Properties
    {
        _MainTex    ("Source", 2D) = "white" {}
        _BlurRadius ("Blur Radius", Float) = 1.0
    }

    HLSLINCLUDE
    #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

    TEXTURE2D(_MainTex);
    SAMPLER(sampler_MainTex);

    CBUFFER_START(UnityPerMaterial)
        float4 _MainTex_TexelSize; // (1/w, 1/h, w, h)
        float  _BlurRadius;
    CBUFFER_END

    struct Attributes
    {
        float4 positionOS : POSITION;
        float2 uv         : TEXCOORD0;
    };

    struct Varyings
    {
        float4 positionCS : SV_POSITION;
        float2 uv         : TEXCOORD0;
    };

    Varyings vert(Attributes input)
    {
        Varyings output;
        output.positionCS = TransformObjectToHClip(input.positionOS.xyz);
        output.uv = input.uv;
        return output;
    }

    // 9-tap 分离式高斯权重（sigma ≈ 1.5）
    static const float k_Weights[5] = { 0.2270270270, 0.1945945946, 0.1216216216, 0.0540540541, 0.0162162162 };

    float4 BlurHorizontal(Varyings input) : SV_Target
    {
        float2 texelSize = _MainTex_TexelSize.xy * _BlurRadius;
        float4 col = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, input.uv) * k_Weights[0];
        UNITY_UNROLL
        for (int i = 1; i < 5; i++)
        {
            float offset = texelSize.x * i;
            col += SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, input.uv + float2(offset, 0)) * k_Weights[i];
            col += SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, input.uv - float2(offset, 0)) * k_Weights[i];
        }
        return col;
    }

    float4 BlurVertical(Varyings input) : SV_Target
    {
        float2 texelSize = _MainTex_TexelSize.xy * _BlurRadius;
        float4 col = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, input.uv) * k_Weights[0];
        UNITY_UNROLL
        for (int i = 1; i < 5; i++)
        {
            float offset = texelSize.y * i;
            col += SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, input.uv + float2(0, offset)) * k_Weights[i];
            col += SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, input.uv - float2(0, offset)) * k_Weights[i];
        }
        return col;
    }
    ENDHLSL

    SubShader
    {
        Tags { "RenderPipeline" = "UniversalPipeline" }
        ZTest Always ZWrite Off Cull Off

        // Pass 0: Horizontal Blur
        Pass
        {
            Name "BlurHorizontal"
            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment BlurHorizontal
            ENDHLSL
        }

        // Pass 1: Vertical Blur
        Pass
        {
            Name "BlurVertical"
            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment BlurVertical
            ENDHLSL
        }

    }
}
