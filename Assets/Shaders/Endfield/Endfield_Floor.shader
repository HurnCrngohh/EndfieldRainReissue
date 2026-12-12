Shader "Custom/Endfield/Floor"
{
    Properties
    {
        _MainMap            ("MainMap：基础色贴图", 2D) = "white" {}
        _Color1             ("背景色", Color) = (1, 1, 1, 1)
        _Color2             ("细节色", Color) = (0, 0, 0, 1)
        [Header(Normal)]
        _NormalMap          ("法线贴图", 2D) = "bump" {}
        _NormalStrength     ("法线强度", Range(0, 2)) = 1.0
        _Metallic           ("金属度", Range(0, 1)) = 0.0
        _Roughness         ("粗糙度", Range(0, 1)) = 0.5
        _ShadowStrength           ("阴影强度", Range(0.0, 1.0)) = 1.0
        _ShadowRange           ("阴影边缘过度范围", Float) = 1.0
        _ShadowSoftMin           ("阴影边缘过度(Min)", Range(0.0, 1.0)) = 1.0
        _ShadowSoftMax           ("阴影边缘过度(Max)", Range(0.0, 10.0)) = 1.0
        
        [Header(Specular)]
        [HDR]_SpecularColor             ("高光颜色", Color) = (1, 1, 1, 1)
        _SpecularIntensity("高光强度", Range(0, 5)) = 1.0
        _SpecularShininess("高光范围", Range(1, 512)) = 10.0
        
        [HDR]_EnvColor     ("环境光颜色", Color) = (0.0, 0.0, 0.0, 0.0)
         _EnvLightStrength       ("环境强度", Range(0.0, 1.0)) = 1.0
        _EnvCube            ("环境反射Cubemap", Cube) = "" {}
        _SSRPStrength       ("SSRP反射强度", Range(0.0, 1.0)) = 1.0
        
        [Header(Triplanar)]
        _TriplanarTiling("Triplanar Tiling", Range(0.01, 10)) = 0.1
        _TriplanarSharpness("Triplanar Sharpness", Range(1, 64)) = 4.0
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
            #include "EndfieldRain.hlsl"

            struct Attributes
            {
                float4 positionOS    : POSITION;
                float3 normalOS      : NORMAL;
                float4 tangentOS     : TANGENT;
                float2 uv            : TEXCOORD0;
            };

            struct Varyings
            {
                float4 positionCS    : SV_POSITION;
                float3 normalWS      : NORMAL;
                float4 tangentWS     : TEXCOORD5;
                float4 uv            : TEXCOORD0;
                float3 positionWS    : TEXCOORD1;
                float4 shadowCoord   : TEXCOORD2;
                float fogCoord       : TEXCOORD4;
            };

            CBUFFER_START(UnityPerMaterial)
            float4 _MainMap_ST;
            half4 _Color1;
            half4 _Color2;
            half _NormalStrength;
            float _Metallic;
            float _Roughness;
            half _ShadowStrength;
            half _ShadowRange;
            half _ShadowSoftMin;
            half _ShadowSoftMax;
            half4 _SpecularColor;
            half _SpecularIntensity;
            half _SpecularShininess;
            half4 _EnvColor;
            half _EnvLightStrength;
            half _SSRPStrength;
            float _TriplanarTiling;
            float _TriplanarSharpness;
            CBUFFER_END
            TEXTURE2D(_MainMap); SAMPLER(sampler_MainMap);
            TEXTURE2D(_NormalMap); SAMPLER(sampler_NormalMap);
            TEXTURECUBE(_EnvCube); SAMPLER(sampler_EnvCube);
            TEXTURE2D(_ReflectionRT); SAMPLER(sampler_ReflectionRT);
            
            Varyings vert (Attributes i)
            {
                Varyings o;
                VertexPositionInputs vertexInput = GetVertexPositionInputs(i.positionOS.xyz);
                o.positionCS = vertexInput.positionCS;
                o.positionWS = vertexInput.positionWS;
                o.uv.xy = TRANSFORM_TEX(i.uv, _MainMap);
                o.shadowCoord = ComputeScreenPos(o.positionCS);
                o.fogCoord = ComputeFogFactor(o.positionCS.z);
                o.normalWS = TransformObjectToWorldNormal(i.normalOS);
                o.tangentWS.xyz = TransformObjectToWorldDir(i.tangentOS.xyz);
                o.tangentWS.w = i.tangentOS.w;
                return o;
            }

            void frag(Varyings input, out half4 outColor : SV_Target0)
            {
                // Permeability
                half permeability = PermeabilityApproximation(_Roughness, _Metallic, input.uv, 0);

                // Color
                half var_MainTex = SAMPLE_TEXTURE2D(_MainMap, sampler_MainMap, input.uv.xy).r;
                half3 albedoColor = lerp(_Color1, _Color2, var_MainTex);
                
                // Normal
                half3 normalWS = normalize(input.normalWS);
                half3 tangentWS = normalize(input.tangentWS.xyz);
                half3 bitangentWS = cross(normalWS, tangentWS) * input.tangentWS.w;
                half3x3 TBN = half3x3(tangentWS, bitangentWS, normalWS);
                half4 normalMap = SampleTriplanar(_NormalMap, sampler_NormalMap, input.positionWS, input.normalWS, _TriplanarTiling, _TriplanarSharpness);
                half3 normalTS = UnpackNormal(normalMap);
                normalTS.xy *= _NormalStrength;
                normalTS = normalize(normalTS);
                half3 mapNormalWS = normalize(mul(normalTS, TBN));
                
                float dropMask = 0.0;
                float dripMask = 0.0;
                float puddleMask = 0.0;
                float flowingWallMask = 0.0;
                float finalRainMask = 0.0;
                float2 ssprDistortion;
                
                Rain_Scene(input.positionWS, input.normalWS, permeability,
                           mapNormalWS, TBN, normalWS, dropMask, dripMask, puddleMask, flowingWallMask, finalRainMask, ssprDistortion);

                //RainDrops_Scene(input.positionWS, input.normalWS, permeability, normalWS, dropMask, finalRainMask);
                //RainDrips_Scene(input.positionWS, input.normalWS, permeability,0, normalWS, dripMask, finalRainMask);
                
                half wetRoughness = _Roughness;
                half shininess = _SpecularShininess;
                half wetSpecIntensity = _SpecularIntensity;
                ApplyWetness_ScenePuddle(permeability, input.positionWS, input.normalWS, dropMask, dripMask, puddleMask, flowingWallMask, finalRainMask,
                    albedoColor, wetRoughness, shininess, wetSpecIntensity);
                
                float2 center = float2(0.0, 0.0); // 该坐标为场景模型在世界空间下的位置坐标
                float dis = distance(float2(input.positionWS.x, input.positionWS.z), center);

                // Shadow
                half3 screenShadow = saturate(SamplePerObjectScreenSpaceShadowMap(input.shadowCoord, ssprDistortion));
                screenShadow = lerp(half3(1.0, 1.0, 1.0), screenShadow, _ShadowStrength);
                float shadowMask = pow(smoothstep(0.0, _ShadowSoftMax, dis), _ShadowRange);
                half3 shadow  = lerp(screenShadow, 1.0, shadowMask);

                // SSAO
                float ssaoMask = smoothstep(0.3, 0.6, dis);
                float2 normalizedScreenSpaceUV = GetNormalizedScreenSpaceUV(input.positionCS);
                AmbientOcclusionFactor aoFactor = GetScreenSpaceAmbientOcclusion(normalizedScreenSpaceUV);
                float ssao = lerp(aoFactor.directAmbientOcclusion, 1.0, ssaoMask);
                shadow *= ssao;

                Light mainLight = GetMainLight(TransformWorldToShadowCoord(input.positionWS.xyz));
                half3 lightDir = mainLight.direction;
                float3 viewDirWS = GetWorldSpaceNormalizeViewDir(input.positionWS.xyz);
                float3 halfDir = normalize(viewDirWS + mainLight.direction);
                float3 reflectDir = normalize(reflect(-viewDirWS, normalWS.xyz));
                float noh = saturate(dot(normalWS.xyz, halfDir));
                float nol = saturate(dot(normalWS.xyz, mainLight.direction));
                float nov = saturate(dot(normalWS.xyz, viewDirWS));
                float voh = max(0, dot(viewDirWS, halfDir));

                // ----------------------- direct diffuse start -----------------------
                half halfLambert = dot(normalWS, lightDir) * 0.5 + 0.5;
                half3 brdfDiffuse = albedoColor * OneMinusReflectivityMetallic(_Metallic);
                half3 baseDiffuseLighting = brdfDiffuse * halfLambert * mainLight.color * shadow;

                // ----------------------- direct specular start ----------------------
                half energyConservation = (shininess + 2.0) / (8.0 * 3.1415926);
                half3 brdfSpecular = lerp(half3(0.04, 0.04, 0.04), albedoColor, _Metallic);
                half3 fresnelTerm = brdfSpecular + (1.0 - brdfSpecular) * pow(1.0 - voh, 5.0);
                half specular = pow(noh, shininess) * energyConservation;
                half3 baseSpecularLighting = fresnelTerm * mainLight.color * _SpecularColor.rgb * wetSpecIntensity * specular * halfLambert * shadow;

                // ----------------------- indirect diffuse start -----------------------
                real3 radianceSH = SampleSH(normalWS.xyz);
                half3 indirectDiffuseLighting = saturate(radianceSH * brdfDiffuse) * 0.5;
                
                // ---------------------- indirect specular start -----------------------
                float mip = wetRoughness * 6.0;
                float3 specularLD = SAMPLE_TEXTURECUBE_LOD(_EnvCube, sampler_EnvCube, reflectDir, mip).rgb * ssao * saturate(finalRainMask+0.05);
                real3 specularDFG = EnvBRDFApprox_Endfield(brdfSpecular, wetRoughness, nov);
                float3 indirectSpecularLighting = clamp(0.0, 10.0, specularLD) * specularDFG * _EnvColor.rgb * _EnvLightStrength;

                float ssprMask = pow(1.0 - nov, 2.0);
                float2 ssprUV = (input.shadowCoord.xy / input.shadowCoord.w) + ssprDistortion;
                half4 ssprColor = SAMPLE_TEXTURE2D(_ReflectionRT, sampler_ReflectionRT, ssprUV);
                ssprColor.rgb = pow(ssprColor.rgb, 1.5) * _SSRPStrength * puddleMask * ssprMask;

                half3 color = (baseDiffuseLighting + baseSpecularLighting + indirectDiffuseLighting + indirectSpecularLighting) + ssprColor;
                color = lerp(color, color + ssprColor.rgb, ssprColor.a);
                
                outColor.rgb = MixFog(color, input.fogCoord);
                //outColor = half4(ssprColor.rgb * ssprColor.a, 1);
                //outColor = ssprMask;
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
