Shader "Custom/Endfield_Shadow"
{
    Properties
    {
        _ShadowColor ("阴影颜色", Color) = (1, 1, 1, 1)
        [Header(Eye Shadow Mode)]
        [Toggle] _UseEyeShadow ("启用眼睛阴影", Float) = 0
        _ShadowMask ("阴影遮罩", 2D) = "white" {}
        _ShadowStrength           ("阴影强度", Range(0.0, 1.0)) = 1.0
    }
    
    
    SubShader
    {
         Tags       
         { 
            "RenderPipeline"="UniversalPipeline"
            "RenderType"="Transparent" 
            "Queue"="Transparent"
         }

         Pass
         {
             Blend SrcAlpha OneMinusSrcAlpha
             ZWrite Off
             
             HLSLPROGRAM
             #pragma vertex vert
             #pragma fragment frag
             #pragma shader_feature _ _USEEYESHADOW_ON
             #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
             #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
 
             struct Attributes
             {
                 float4 positionOS : POSITION;
                 float2 texcoord0 : TEXCOORD0;
             };
 
             struct Varyings
             {
                 float4 positionCS : SV_POSITION;
                 float4 screenUV : TEXCOORD0;
                 float2 uv : TEXCOORD1;
             };
 
             CBUFFER_START(UnityPerMaterial)
             half4 _ShadowColor;
             half _ShadowStrength;
             CBUFFER_END
             TEXTURE2D(_ShadowMask);   SAMPLER(sampler_ShadowMask);
             
             
             Varyings vert(Attributes input)
             {
                 Varyings output = (Varyings)0;
                 VertexPositionInputs vertexInput = GetVertexPositionInputs(input.positionOS.xyz);
                 output.uv = input.texcoord0;
                 output.positionCS = vertexInput.positionCS;
                 return output;
             }

             void frag(Varyings input, out half4 outColor : SV_Target0)
             {
                 half shadowMask = 1.0;
                 
                 #ifdef _USEEYESHADOW_ON
                 shadowMask = SAMPLE_TEXTURE2D(_ShadowMask, sampler_ShadowMask, input.uv);
                 shadowMask = pow(shadowMask, _ShadowStrength);
                 #endif
                 half alpha = shadowMask * _ShadowColor.a;

                 outColor = half4(_ShadowColor.rgb, alpha);
                 //outColor = pow(shadowMask,0.5);
             }
             ENDHLSL
         }
     } 
}
