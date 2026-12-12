Shader "Custom/Endfield_Eye"
{
     Properties
     {
         [Header(RenderingMode)]
         [KeywordEnum(Eyeball, Eyebrow)] _EyeType ("启用瞳孔渲染模式", Int) = 0
         
         [HDR]_AlbedoColor   ("基础色", Color) = (1.0, 1.0, 1.0, 1.0)
         [NoScaleOffset]
         [NoScaleOffset]_AlbedoMap   ("基础色贴图", 2D) = "white" {}
         _AlbedoStrength           ("基础色强度", Range(0.0, 10.0)) = 1.0
         
         [NoScaleOffset]_SpecularMask   ("高光遮罩", 2D) = "white" {}
         [HDR]_SpecularColor   ("高光颜色", Color) = (1.0, 1.0, 1.0, 1.0)
         
         [Space(10)]
         [NoScaleOffset]_EnvMatCap   ("环境MatCap贴图", 2D) = "white" {}
         _EnvMatCapIntensity ("环境MatCap强度", Range(0.0, 3.0)) = 1.0
         [NoScaleOffset]_RefMatCap   ("反射MatCap贴图", 2D) = "white" {}
         _RefMatCapColor   ("反射MatCap颜色", Color) = (1.0, 1.0, 1.0, 1.0)
         _RefMatCapIntensity ("反射MatCap强度", Range(0.0, 10.0)) = 1.0
         [Space(10)]
         _ParallaxDepth                ("视差深度", Range(-1.0, 1.0)) = 0.0
         
         [Space(10)]
         _HairOcclusionColor   ("头发遮挡区域颜色", Color) = (1.0, 1.0, 1.0, 1.0)
         _HairOcclusionFade                ("头发遮挡区域渐变", Range(0.0, 1.0)) = 0.0
         _HairOcclusionAlpha                ("头发遮挡区域透明度", Range(0.0, 1.0)) = 0.0
         
         [Space(10)]
         _SideFadeStart                ("侧面渐隐起点", Range(0.0, 1.0)) = 0.0
         _SideFadeEnd                ("侧面渐隐终点", Range(0.0, 1.0)) = 0.0
         _Test                ("Test", Range(0.0, 1.0)) = 0.0
         _StencilEyebrowRef ("Stencil Eyebrow Ref (Bitmask)", Float) = 128
     }
    
     SubShader
     {
         Tags
         {
             "RenderPipeline"="UniversalPipeline"
             "RenderType"="Transparent"
             "Queue"="Transparent"
         }

         Cull Back

         Pass
         {
             Stencil
            {
                Ref [_StencilEyebrowRef]
                Comp NotEqual
                Pass Replace
            }
            Blend SrcAlpha OneMinusSrcAlpha
            ZWrite Off
            ZTest Always
             
             HLSLPROGRAM
             #pragma vertex vert
             #pragma fragment frag
             #pragma multi_compile _ _MAIN_LIGHT_SHADOWS
             #pragma multi_compile _ _MAIN_LIGHT_SHADOWS_CASCADE
             #pragma multi_compile _ _SHADOWS_SOFT
             #pragma shader_feature_local _ _EYETYPE_EYEBALL _EYETYPE_EYEBROW
             #pragma multi_compile _ _DEBUG_ALBEDO _DEBUG_NORMAL _DEBUG_METALLIC _DEBUG_ROUGHNESS _DEBUG_EMISSIVE _DEBUG_DIRECT_DIFFUSE _DEBUG_DIRECT_SPECULAR _DEBUG_INDIRECT_DIFFUSE _DEBUG_INDIRECT_SPECULAR _DEBUG_RIMLIGHT _DEBUG_AO _DEBUG_SHADOW
             #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
             #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
             #include "EndfieldCommon.hlsl"
 
             struct Attributes
             {
                 float4 positionOS : POSITION;
                 half4 normalOS    : NORMAL;
                 half4 tangentOS   : TANGENT;
                 half2 texcoord0   : TEXCOORD0;
                 half2 texcoord1   : TEXCOORD1;
             };
 
             struct Varyings
             {
                 float4 positionCS : SV_POSITION;
                 float4 positionWS : TEXCOORD0;
                 half4 normalWS    : TEXCOORD1;
                 half3 tangentWS   : TEXCOORD2;
                 half4 uv0         : TEXCOORD3;
                 float3x3 TBN      : TEXCOORD4;
                 float4 screenPos  : TEXCOORD9;
             };
 
             CBUFFER_START(UnityPerMaterial)
             half4 _AlbedoColor;
             half _AlbedoStrength;
             half4 _SpecularColor;
             half _EnvMatCapIntensity;
             half4 _RefMatCapColor;
             half _RefMatCapIntensity;
             half _ParallaxDepth;
             half4 _HairOcclusionColor;
             half _HairOcclusionFade;
             half _HairOcclusionAlpha;
             float4 _FaceForward;
             half _SideFadeStart;
             half _SideFadeEnd;
             half _Test;
             CBUFFER_END
             TEXTURE2D(_AlbedoMap);      SAMPLER(sampler_AlbedoMap);
             TEXTURE2D(_SpecularMask);      SAMPLER(sampler_SpecularMask);
             TEXTURE2D(_EnvMatCap);    SAMPLER(sampler_EnvMatCap);
             TEXTURE2D(_RefMatCap);       SAMPLER(sampler_RefMatCap);
             
             
             Varyings vert(Attributes input)
             {
                 Varyings output = (Varyings)0;
                 VertexPositionInputs vertexInput = GetVertexPositionInputs(input.positionOS.xyz);
                 VertexNormalInputs normalInput = GetVertexNormalInputs(input.normalOS.xyz, input.tangentOS);
                 output.positionWS.xyz = vertexInput.positionWS;
                 output.TBN = float3x3(normalInput.tangentWS, normalInput.bitangentWS, normalInput.normalWS);
                 output.normalWS.xyz = normalInput.normalWS;
                 output.tangentWS = normalInput.tangentWS;
                 output.uv0.xy = input.texcoord0;
                 output.uv0.zw = input.texcoord1;
                 output.positionCS = TransformWorldToHClip(output.positionWS.xyz);
                 output.screenPos = ComputeScreenPos(output.positionCS);
                 return output;
             }

             void frag(Varyings input, out half4 outColor : SV_Target0)
             {
                 half3 color = 0.0;
                 float3 normal = 0.0;
                 half3 baseSpecularLighting = 0.0;
                 half3 indirectSpecularLighting = 0.0;
                 half specularMask = SAMPLE_TEXTURE2D(_SpecularMask, sampler_SpecularMask, input.uv0.xy).r;
                 half4 var_AlbedoMap = SAMPLE_TEXTURE2D(_AlbedoMap, sampler_AlbedoMap, input.uv0.xy);
                 half3 viewDirWS = normalize(GetWorldSpaceViewDir(input.positionWS.xyz));
                 
                 #ifdef _EYETYPE_EYEBALL
                 // Parallax UV
            	 float3 viewDirTS = mul(input.TBN, viewDirWS);
                 half2 parallaxUV = input.uv0.xy + (viewDirTS.xy / viewDirTS.z) * (_ParallaxDepth * 0.1);
                 parallaxUV = lerp(parallaxUV, input.uv0.xy, specularMask);

                 //MatCap (基于UV构建伪球体法线)
                 float2 centeredUV = (input.uv0 - 0.5) * 2.0;
                 float sphereZ = sqrt(max(0.0, 1.0 - dot(centeredUV, centeredUV)));
                 float3 fakeNormalTS = normalize(half3(centeredUV.x, centeredUV.y, sphereZ));
                 float3 fakeNormalWS = normalize(mul(fakeNormalTS, input.TBN));
                 normal = fakeNormalWS;
                 float3 fakeNormalVS = normalize(mul(UNITY_MATRIX_V, fakeNormalWS));
                 float2 matCapUV = fakeNormalVS.xy * 0.5 + 0.5;
                 indirectSpecularLighting = lerp(0.0, SAMPLE_TEXTURE2D(_EnvMatCap, sampler_EnvMatCap, matCapUV), _EnvMatCapIntensity);

                 // Albedo
                 var_AlbedoMap = SAMPLE_TEXTURE2D(_AlbedoMap, sampler_AlbedoMap, parallaxUV);
                 half3 albedoColor = lerp(pow(var_AlbedoMap.rgb * _AlbedoColor.rgb, _AlbedoStrength), var_AlbedoMap.rgb * _SpecularColor.rgb, specularMask);
                 half albedoAlpha = var_AlbedoMap.a;
                 
                 // Specular Reflect
                 baseSpecularLighting = lerp(0.0, SAMPLE_TEXTURE2D(_RefMatCap, sampler_RefMatCap, input.uv0.xy), _RefMatCapIntensity) * _RefMatCapColor.rgb;

                 color = albedoColor + indirectSpecularLighting + baseSpecularLighting;
                 #elif _EYETYPE_EYEBROW
                 // Albedo
                 half3 albedoColor = pow(var_AlbedoMap.rgb * _AlbedoColor.rgb, _AlbedoStrength);
                 half albedoAlpha = var_AlbedoMap.a;
                 color = albedoColor;
                 #endif

                 // Eyebrow Occlusion
                 float2 screenUV = input.screenPos.xy / input.screenPos.w;
                 float currentLinearDepth = input.screenPos.w;
                 float hairLinearDepth = LinearEyeDepth(SAMPLE_TEXTURE2D_X(_PerObjectTransparentDepthTexture, sampler_PerObjectTransparentDepthTexture, screenUV).r, _ZBufferParams);
                 float hairDepthDelta = saturate(currentLinearDepth - hairLinearDepth);
                 half hairOcclusion = smoothstep(0.0, max(0.01, _HairOcclusionFade), hairDepthDelta);
                 half alpha = lerp(1.0, _HairOcclusionAlpha, hairOcclusion);

                 // Side Fade
                 float3 headForwardWS = normalize(_FaceForward.xyz);
                 float fDotv = max(0.0, dot(headForwardWS, viewDirWS));
                 float sideFade = smoothstep(_SideFadeEnd, max(_SideFadeStart, _SideFadeEnd + 0.01), fDotv);
                 sideFade = lerp(1.0, sideFade, hairOcclusion);
                 alpha *= sideFade;

                 // Clip
                 float sceneLinearDepth = LinearEyeDepth(SAMPLE_TEXTURE2D(_CameraDepthTexture, sampler_CameraDepthTexture, screenUV).r, _ZBufferParams);
                 clip(sceneLinearDepth - currentLinearDepth);

                 outColor = ApplyDebugOutput(half4(color, alpha), half4(var_AlbedoMap.rgb, 1.0), normal, 0.0, 0.0, 0.0,
                                            half4(var_AlbedoMap.rgb, 1.0), baseSpecularLighting, half4(var_AlbedoMap.rgb * 0.5, 1.0), indirectSpecularLighting,
                                            0.0, 1.0, 1.0);
                 //outColor = half4(indirectSpecularLighting.rgb,1);
                 //outColor = half4(color, alpha);
                 //outColor = sideFade;

             }
             ENDHLSL
         }
     } 
} 
 