Shader "Custom/Endfield/Floor_Test"
{
    Properties
    {
        _MainMap            ("MainMap：基础色贴图", 2D) = "white" {}
        _Color1             ("背景色", Color) = (1, 1, 1, 1)
        _Color2             ("细节色", Color) = (0, 0, 0, 1)
        _ShadowStrength           ("阴影强度", Range(0.0, 1.0)) = 1.0
        _ShadowRange           ("阴影边缘过度范围", Float) = 1.0
        _ShadowSoftMin           ("阴影边缘过度(Min)", Range(0.0, 1.0)) = 1.0
        _ShadowSoftMax           ("阴影边缘过度(Max)", Range(0.0, 10.0)) = 1.0
    }
    
    SubShader
    {
        Tags       
        { 
            "RenderPipeline"="UniversalPipeline"
            "RenderType"="Opaque" 
            "Queue"="Geometry"
        }

        Pass
        {
            Tags { "LightMode"="UniversalForward" }
            
            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma multi_compile _ _MAIN_LIGHT_SHADOWS
            #pragma multi_compile _ _MAIN_LIGHT_SHADOWS_CASCADE
            #pragma multi_compile_instancing
            #pragma multi_compile _ _SHADOWS_SOFT
            #pragma multi_compile_fragment _ _SCREEN_SPACE_OCCLUSION
            #pragma multi_compile_fog

            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Shadows.hlsl"
            #include "EndfieldCommon.hlsl"

            struct Attributes
            {
                float4 positionOS    : POSITION;
                float3 normalOS      : NORMAL;
                float2 uv            : TEXCOORD0;
            };

            struct Varyings
            {
                float4 positionCS    : SV_POSITION;
                float3 normalWS      : NORMAL;
                float4 uv            : TEXCOORD0;
                float3 positionWS    : TEXCOORD1;
                float4 shadowCoord   : TEXCOORD2;
                float fogCoord       : TEXCOORD4;
            };

            CBUFFER_START(UnityPerMaterial)
            float4 _MainMap_ST;
            half4 _Color1;
            half4 _Color2;
            half _ShadowStrength;
            half _ShadowRange;
            half _ShadowSoftMin;
            half _ShadowSoftMax;
            CBUFFER_END
            TEXTURE2D(_MainMap); SAMPLER(sampler_MainMap);
            
            Varyings vert (Attributes v)
            {
                Varyings o;
                o.positionCS = TransformObjectToHClip(v.positionOS.xyz);
                o.normalWS = TransformObjectToWorldNormal(v.normalOS);
                o.positionWS = TransformObjectToWorld(v.positionOS.xyz);
                o.uv.xy = TRANSFORM_TEX(v.uv, _MainMap);
                o.shadowCoord = ComputeScreenPos(o.positionCS);
                o.fogCoord = ComputeFogFactor(o.positionCS.z);
                return o;
            }

            //片元着色器
            half4 frag (Varyings input) : SV_Target
            {
                float2 center = float2(0.0, 0.0); // 该坐标为场景模型在世界空间下的位置坐标
                float d = distance(float2(input.positionWS.x, input.positionWS.z), center);

                // Shadow
                half3 screenShadow = saturate(SamplePerObjectScreenSpaceShadowMap(input.shadowCoord));
                screenShadow = lerp(half3(1.0, 1.0, 1.0), screenShadow, _ShadowStrength);
                float shadowMask = pow(smoothstep(0.0, _ShadowSoftMax, d), _ShadowRange);
                screenShadow = lerp(screenShadow, 1.0, shadowMask);

                // SSAO
                float ssaoMask = smoothstep(0.3, 0.6, d);
                float2 normalizedScreenSpaceUV = GetNormalizedScreenSpaceUV(input.positionCS);
                AmbientOcclusionFactor aoFactor = GetScreenSpaceAmbientOcclusion(normalizedScreenSpaceUV);
                float ssao = lerp(aoFactor.directAmbientOcclusion, 1.0, ssaoMask);
                screenShadow *= ssao;

                // Color
                half var_MainTex = SAMPLE_TEXTURE2D(_MainMap, sampler_MainMap, input.uv.xy).r;
                
                half3 color = lerp(_Color1, _Color2, var_MainTex);
                color *= screenShadow;
                color = MixFog(color, input.fogCoord);
                
                return half4(color.rgb, 1);
                return screenShadow.r;
            }
            ENDHLSL
        }
        
        Pass
        {
            Name "DepthOnly"
            Tags { "LightMode" = "DepthOnly" }

            Stencil
            {
                Ref 0
                Comp Equal
                Pass Replace
            }

            ZWrite On
            ColorMask R
            Cull Back

            HLSLPROGRAM
            #pragma target 2.0
            #pragma vertex DepthOnlyVertex
            #pragma fragment DepthOnlyFragment

            #pragma multi_compile_instancing

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

            struct DepthOnlyAttributes
            {
                float4 positionOS : POSITION;
                UNITY_VERTEX_INPUT_INSTANCE_ID
            };

            struct DepthOnlyVaryings
            {
                float4 positionCS : SV_POSITION;
                UNITY_VERTEX_INPUT_INSTANCE_ID
                UNITY_VERTEX_OUTPUT_STEREO
            };

            DepthOnlyVaryings DepthOnlyVertex(DepthOnlyAttributes input)
            {
                DepthOnlyVaryings output = (DepthOnlyVaryings)0;
                UNITY_SETUP_INSTANCE_ID(input);
                UNITY_TRANSFER_INSTANCE_ID(input, output);
                UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(output);

                output.positionCS = TransformObjectToHClip(input.positionOS.xyz);
                return output;
            }

            half DepthOnlyFragment(DepthOnlyVaryings input) : SV_TARGET
            {
                UNITY_SETUP_INSTANCE_ID(input);
                UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(input);
                return input.positionCS.z;
            }
            ENDHLSL
        }
    }
}
