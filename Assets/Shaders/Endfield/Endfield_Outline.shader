Shader "Custom/Endfield_Outline"
{
    Properties
    {
        [Header(Base)]
        _BaseColor ("基础色", Color) = (1.0, 1.0, 1.0, 1.0)
        [NoScaleOffset]_BaseMap ("基础色贴图", 2D) = "white" {}
        
        [Space(10)]
        [Header(Outline)]
        _OutlineColor ("描边颜色", Color) = (0.0, 0.0, 0.0, 1.0)
        _OutlineWidth ("描边宽度", Range(0.0, 0.1)) = 0.01
        [NoScaleOffset]_OutlineWidthMap ("描边宽度贴图(R通道)", 2D) = "white" {}
        _OutlineWidthMapStrength ("描边宽度贴图强度", Range(0.0, 1.0)) = 1.0
        _OutlineZOffset ("描边Z偏移", Range(0.0, 0.1)) = 0.0
        
        [Space(10)]
        [Header(Outline Normal Mode)]
        [Toggle]_UseVertexColorNormal ("使用顶点色法线方向", Float) = 0
    }
    
    SubShader
    {
        Tags
        {
            "RenderPipeline" = "UniversalPipeline"
            "RenderType" = "Opaque"
            "Queue" = "Geometry"
        }
        
        // ============================================================================
        // Pass 1: Outline Pass (法线外扩描边)
        // ============================================================================
        Pass
        {
            Name "Outline"
            Tags { "LightMode" = "SRPDefaultUnlit" }
            
            Cull Front  // 剔除正面，只渲染背面（外扩部分）
            ZWrite On
            ZTest LEqual
            
            HLSLPROGRAM
            #pragma vertex OutlineVertex
            #pragma fragment OutlineFragment
            #pragma shader_feature _ _USEVERTEXCOLORNORMAL_ON
            
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            
            struct Attributes
            {
                float4 positionOS : POSITION;
                float3 normalOS   : NORMAL;
                float4 color      : COLOR;
                float2 uv         : TEXCOORD0;
            };
            
            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float4 color      : COLOR;
                float2 uv         : TEXCOORD0;
            };
            
            CBUFFER_START(UnityPerMaterial)
                half4 _BaseColor;
                half4 _OutlineColor;
                half _OutlineWidth;
                half _OutlineWidthMapStrength;
                half _OutlineZOffset;
                half _UseVertexColorNormal;
            CBUFFER_END
            
            TEXTURE2D(_BaseMap);        SAMPLER(sampler_BaseMap);
            TEXTURE2D(_OutlineWidthMap); SAMPLER(sampler_OutlineWidthMap);
            
            Varyings OutlineVertex(Attributes input)
            {
                Varyings output = (Varyings)0;
                
                // 获取描边宽度（可通过贴图控制局部宽度）
                half widthMap = SAMPLE_TEXTURE2D_LOD(_OutlineWidthMap, sampler_OutlineWidthMap, input.uv, 0).r;
                half outlineWidth = _OutlineWidth * lerp(1.0, widthMap, _OutlineWidthMapStrength);
                
                // 法线外扩
                float3 normalOS = input.normalOS;
                
                #ifdef _USEVERTEXCOLORNORMAL_ON
                // 使用顶点色存储的法线方向（用于特殊效果，如硬边描边）
                normalOS = normalize(input.color.rgb * 2.0 - 1.0);
                #endif
                
                // 在对象空间中沿法线外扩顶点
                float3 positionOS = input.positionOS.xyz + normalOS * outlineWidth;
                
                // 变换到裁剪空间
                float4 positionCS = TransformObjectToHClip(positionOS);
                
                // Z偏移处理（让描边稍微靠前，避免z-fighting）
                #if UNITY_REVERSED_Z
                positionCS.z += _OutlineZOffset * positionCS.w;
                #else
                positionCS.z -= _OutlineZOffset * positionCS.w;
                #endif
                
                output.positionCS = positionCS;
                output.uv = input.uv;
                output.color = input.color;
                
                return output;
            }
            
            half4 OutlineFragment(Varyings input) : SV_Target
            {
                // 描边颜色输出
                return half4(_OutlineColor.rgb, 1.0);
            }
            ENDHLSL
        }
        
        // ============================================================================
        // Pass 2: Main Pass (主体渲染)
        // ============================================================================
        Pass
        {
            Name "ForwardLit"
            Tags { "LightMode" = "UniversalForward" }
            
            Cull Back  // 正常剔除背面
            ZWrite On
            ZTest LEqual
            
            HLSLPROGRAM
            #pragma vertex MainVertex
            #pragma fragment MainFragment
            #pragma multi_compile _ _MAIN_LIGHT_SHADOWS
            #pragma multi_compile _ _MAIN_LIGHT_SHADOWS_CASCADE
            #pragma multi_compile _ _SHADOWS_SOFT
            
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Shadows.hlsl"
            
            struct Attributes
            {
                float4 positionOS : POSITION;
                float3 normalOS   : NORMAL;
                float4 tangentOS  : TANGENT;
                float2 uv         : TEXCOORD0;
            };
            
            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float3 positionWS : TEXCOORD0;
                float3 normalWS   : TEXCOORD1;
                float2 uv         : TEXCOORD2;
            };
            
            CBUFFER_START(UnityPerMaterial)
                half4 _BaseColor;
                half4 _OutlineColor;
                half _OutlineWidth;
                half _OutlineWidthMapStrength;
                half _OutlineZOffset;
                half _UseVertexColorNormal;
            CBUFFER_END
            
            TEXTURE2D(_BaseMap);        SAMPLER(sampler_BaseMap);
            TEXTURE2D(_OutlineWidthMap); SAMPLER(sampler_OutlineWidthMap);
            
            Varyings MainVertex(Attributes input)
            {
                Varyings output = (Varyings)0;
                
                VertexPositionInputs vertexInput = GetVertexPositionInputs(input.positionOS.xyz);
                VertexNormalInputs normalInput = GetVertexNormalInputs(input.normalOS, input.tangentOS);
                
                output.positionCS = vertexInput.positionCS;
                output.positionWS = vertexInput.positionWS;
                output.normalWS = normalInput.normalWS;
                output.uv = input.uv;
                
                return output;
            }
            
            half4 MainFragment(Varyings input) : SV_Target
            {
                // 采样基础色贴图
                half4 baseMap = SAMPLE_TEXTURE2D(_BaseMap, sampler_BaseMap, input.uv);
                half3 albedo = baseMap.rgb * _BaseColor.rgb;
                
                // 获取主光源
                Light mainLight = GetMainLight(TransformWorldToShadowCoord(input.positionWS));
                
                // 简单Lambert光照
                float3 normalWS = normalize(input.normalWS);
                float NdotL = saturate(dot(normalWS, mainLight.direction));
                
                // 光照计算
                half3 diffuse = albedo * mainLight.color * NdotL * mainLight.shadowAttenuation;
                
                // 环境光
                half3 ambient = albedo * half3(0.2, 0.2, 0.2);
                
                half3 finalColor = diffuse + ambient;
                
                return half4(finalColor, _BaseColor.a);
            }
            ENDHLSL
        }
        
        // ============================================================================
        // Shadow Caster Pass
        // ============================================================================
        Pass
        {
            Name "ShadowCaster"
            Tags { "LightMode" = "ShadowCaster" }
            
            ZWrite On
            ZTest LEqual
            ColorMask 0
            Cull Off
            
            HLSLPROGRAM
            #pragma vertex ShadowCasterVertex
            #pragma fragment ShadowCasterFragment
            
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
            
            struct Attributes
            {
                float4 positionOS : POSITION;
                float3 normalOS   : NORMAL;
            };
            
            struct Varyings
            {
                float4 positionCS : SV_POSITION;
            };
            
            CBUFFER_START(UnityPerMaterial)
                half4 _BaseColor;
                half4 _OutlineColor;
                half _OutlineWidth;
                half _OutlineWidthMapStrength;
                half _OutlineZOffset;
                half _UseVertexColorNormal;
            CBUFFER_END
            
            Varyings ShadowCasterVertex(Attributes input)
            {
                Varyings output = (Varyings)0;
                
                float3 positionWS = TransformObjectToWorld(input.positionOS.xyz);
                float3 normalWS = TransformObjectToWorldNormal(input.normalOS);
                
                output.positionCS = TransformWorldToHClip(
                    ApplyShadowBias(positionWS, normalWS, _MainLightPosition.xyz));
                
                #if UNITY_REVERSED_Z
                    output.positionCS.z = min(output.positionCS.z, UNITY_NEAR_CLIP_VALUE);
                #else
                    output.positionCS.z = max(output.positionCS.z, UNITY_NEAR_CLIP_VALUE);
                #endif
                
                return output;
            }
            
            half4 ShadowCasterFragment(Varyings input) : SV_Target
            {
                return 0;
            }
            ENDHLSL
        }
    }
    
    FallBack "Hidden/Universal Render Pipeline/FallbackError"
}