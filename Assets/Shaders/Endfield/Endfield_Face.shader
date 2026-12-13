Shader "Custom/Endfield_Face"
{
     Properties
     {
         [Header(RenderingMode)]
         [Enum(UnityEngine.Rendering.CullMode)]_Cull("CullType：剔除模式", int) = 0
         
         _AlbedoColor   ("基础色", Color) = (1.0, 1.0, 1.0, 1.0)
         [NoScaleOffset]
         [NoScaleOffset]_AlbedoMap   ("基础色贴图", 2D) = "white" {}
         _AlbedoStrength           ("基础色亮部强度", Range(0.0, 10.0)) = 1.0
         _AlbedoDarkStrength           ("基础色暗部强度", Range(0.0, 1.0)) = 1.0
         _AlbedoDarkSaturation           ("基础色暗饱和度", Range(0.0, 1.0)) = 1.0
         
         [Space(10)]
         _SSSColor     ("SSS颜色", Color) = (0.0, 0.0, 0.0, 0.0)
         _SSSRange        ("SSS范围", Range(0.0, 1.0)) = 1.0
         
         [Space(10)]
         [NoScaleOffset]_FaceMask   ("脸部遮罩", 2D) = "white" {}
         
         [Space(10)]
         [NoScaleOffset]_SDFMap   ("SDF贴图", 2D) = "white" {}
         _SDFSoftness           ("SDF硬度", Range(0.0, 1.0)) = 1.0
         
         [Space(10)]
         [NoScaleOffset]_RampMap  ("Ramp贴图", 2D) = "white" {}
         _RampStrength           ("Ramp强度", Range(0.0, 1.0)) = 1.0
         
         [Space(10)]
         [NoScaleOffset]_EmissionMap  ("自发光贴图", 2D) = "white" {}
         [HDR]_EmissionColor     ("自发光颜色", Color) = (0.0, 0.0, 0.0, 0.0)
         
         [Space(10)]
         [NoScaleOffset]_LipSpecularMap  ("嘴唇高光贴图", 2D) = "white" {}
         [HDR]_SpecularColor     ("高光颜色", Color) = (0.0, 0.0, 0.0, 0.0)
         _SpecularIntensity       ("高光强度", Range(0.0, 10.0)) = 1.0
         
         [Space(10)]
         [Toggle]_ApplyLutEnable   ("应用Lut开关", int) = 0
         [NoScaleOffset]_LutMap  ("LutMap", 2D) = "white" {}
         _LutStrength       ("Lut强度", Range(0.0, 1.0)) = 1.0
         
         [Space(10)]
         _ShadowStrength           ("阴影强度", Range(0.0, 1.0)) = 1.0
         
         [Space(10)]
         _OutLineMask    ("描边遮罩", 2D) = "white"{}
         _OutlineColor                       ("描边颜色", Color) = (0.0, 0.0, 0.0, 1.0)
         _OutlineWidthMapStrength                     ("描边遮罩强度", Range(0 ,1)) = 1.0
         _OutlineWidth                     ("描边宽度", Float) = 0.01
         _OutlineFarScale                     ("镜头拉近描边缩放", Range(0.0, 1.0)) = 0.5
         _OutlineZOffset                     ("描边Z轴偏移", Range(-1 ,1)) = 0.0
         
         [Space(10)]
         _RainMask    ("雨滴遮罩", 2D) = "white"{}
         _RainMaskStrength                     ("雨滴遮罩强度", Range(0.0, 1.0)) = 1.0
         _RainStrength       ("雨滴强度", Range(0.0, 1.0)) = 1.0
         _WetnessStrength       ("潮湿强度", Range(0.0, 1.0)) = 1.0
         _RainScaleCorrect                     ("雨滴缩放矫正", Vector) = (1, 1, 0, 0)
         
         [HideInInspector] _FaceForward ("FaceForward", Vector) = (0, 0, 1, 0)
         [HideInInspector] _FaceRight ("FaceRight", Vector) = (1, 0, 0, 0)
         [HideInInspector] _FaceUp ("FaceUp", Vector) = (0, 1, 0, 0)
         [HideInInspector] _FacePositionOS ("FaceOS", Vector) = (0, 1, 0, 0)
         [HideInInspector] _StencilRef("Stencil Ref", Float) = 1
         
     }
    
     SubShader
     {
         Tags       
         { 
            "RenderPipeline"="UniversalPipeline"
            "RenderType"="Opaque" 
            "Queue"="Geometry"
         }

         Cull [_Cull]
        
         Pass
         {
            Name "Outline"
            Tags { "LightMode" = "SRPDefaultUnlit" }
            
            Cull Front  // 剔除正面，只渲染背面（外扩部分）
            ZWrite On
            ZTest LEqual
            
            //Blend SrcAlpha OneMinusSrcAlpha
            
            HLSLPROGRAM
            #pragma vertex OutlineVertex
            #pragma fragment OutlineFragment
            
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            
            struct Attributes
            {
                float4 positionOS : POSITION;
                float3 normalOS   : NORMAL;
                float4 color      : COLOR;
                float2 texcoord0         : TEXCOORD0;
                half4 texcoord1   : TEXCOORD1;
            };
            
            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float4 color      : COLOR;
                float2 uv0         : TEXCOORD0;
                float4 uv1         : TEXCOORD2;
            };
            
            CBUFFER_START(UnityPerMaterial)
            half4 _AlbedoColor;
            half _AlbedoStrength;
            half _AlbedoDarkStrength;
            half _AlbedoDarkSaturation;
            half _NormalStrength;
            half _NormalStrength_HL;
            half _RampStrength;

            half4 _AnisotropicMap_ST;
            half4 _HairLine_ST;
            half4 _HairLineColor;
            half _AnisotropicStrength;
            half _AnisotropicOffset;
            half _AnisotropicRange;
            half _CutOffset;

            half4 _SpecularColor;
            half _SpecularRefineOffset_U;
            half _SpecularRefineOffset_V;
            
            half4 _DepthRimColor;
            float _DepthRimOffset;
            float _DepthRimIntensity;
            half _DepthRimLerp;
            half4 _RimLightColor;
            half _FresnelRimOffset;
            float _FresnelRimPower;
            float _FresnelRimIntensity;
            float _RimMaskSoftness;
            float _RimMaskOffset;
            float4 _RimLightDirection;

            half _LutStrength;

            half _AOStrength;
            
            half4 _EnvColor;
            half _EnvLightStrength;
            half4 _EnvRotation;
            half _SpecularRefineRamp;
            half _SpecularRefineIntensity;
            half4 _DoubleSpecularColor;
            half _DoubleSpecularRange;

            half4 _OutlineColor;
            half _OutlineWidth;
            half _OutlineWidthMapStrength;
            half _OutlineFarScale;
            half _OutlineZOffset;

            half _Alpha;
            half _Test;

            float3 _FaceForward;
            float3 _FaceRight;
            float3 _FaceUp;
            float4 _HeadPosition;
            CBUFFER_END
            
            TEXTURE2D(_AlbedoMap);        SAMPLER(sampler_AlbedoMap);
            TEXTURE2D(_OutLineMask);      SAMPLER(sampler_OutLineMask);
            
            Varyings OutlineVertex(Attributes input)
            {
                Varyings output = (Varyings)0;
                
                half widthMap = SAMPLE_TEXTURE2D_LOD(_OutLineMask, sampler_OutLineMask, input.texcoord0, 0).r;
                
                float4 positionCS = TransformObjectToHClip(input.positionOS.xyz);
                
                // 计算屏幕空间的描边方向
                float3 normalVS = mul((float3x3)UNITY_MATRIX_IT_MV, input.normalOS);
                float2 clipNormal2D = mul((float2x3)UNITY_MATRIX_P, normalVS);
                float2 normal2D = normalize(clipNormal2D);
                
                // 宽高比修正
                float aspectRatio = _ScreenParams.x / _ScreenParams.y;
                normal2D.x /= aspectRatio;
                
                //深度修正 钳制最大深度(10) 防止远处描边过粗  smoothstep(0.0, 1.0, positionCS.w - 1.5): 通过展示界面相机最远最近距离值去限制到0~1
                float depthScale = lerp(_OutlineFarScale, 1.0, smoothstep(0.0, 1.0, positionCS.w - 1.5));
                
                // 计算描边宽度(乘以 w 做透视补偿 保证屏幕等宽)
                half outlineWidth = _OutlineWidth * lerp(1.0, widthMap, _OutlineWidthMapStrength);
                float2 offset = normal2D * (outlineWidth * depthScale * 0.001);

                // 应用偏移
                positionCS.xy += offset;
                positionCS.z += _OutlineZOffset * 0.001;
                
                output.positionCS = positionCS;
                output.uv0.xy = input.texcoord0;
                output.color = input.color;
                
                return output;
            }
            
            half4 OutlineFragment(Varyings input) : SV_Target
            {
                half4 albedoColor = SAMPLE_TEXTURE2D(_AlbedoMap, sampler_AlbedoMap, input.uv0.xy);
                return half4(_OutlineColor.rgb * albedoColor.rgb, max(albedoColor.a, _Alpha));
            }
            ENDHLSL
        }

         Pass
         {
             Tags { "LightMode" = "UniversalForward" }
             
             Stencil
             {
                 Ref [_StencilRef]
                 Comp Always
                 Pass Replace
             }
             
             HLSLPROGRAM
             #pragma vertex vert
             #pragma fragment frag
             #pragma multi_compile _ _MAIN_LIGHT_SHADOWS
             #pragma multi_compile _ _MAIN_LIGHT_SHADOWS_CASCADE
             #pragma multi_compile _ _SHADOWS_SOFT
             #pragma shader_feature _ _APPLYLUTENABLE_ON
             #pragma shader_feature _ _EFFECTSENABLE_ON
             #pragma multi_compile _ _DEBUG_ALBEDO _DEBUG_NORMAL _DEBUG_METALLIC _DEBUG_ROUGHNESS _DEBUG_EMISSIVE _DEBUG_DIRECT_DIFFUSE _DEBUG_DIRECT_SPECULAR _DEBUG_INDIRECT_DIFFUSE _DEBUG_INDIRECT_SPECULAR _DEBUG_RIMLIGHT _DEBUG_AO _DEBUG_SHADOW
             #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
             #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
             #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Shadows.hlsl"
             #include "EndfieldCommon.hlsl"
             #include "EndfieldRain.hlsl"
 
             struct Attributes
             {
                 float4 positionOS : POSITION;
                 half4 normalOS    : NORMAL;
                 half4 tangentOS   : TANGENT;
                 half2 texcoord0   : TEXCOORD0;
                 half2 texcoord1   : TEXCOORD1;
                 float3 texcoord2  : TEXCOORD2; // 烘焙 rest-pose 物体空间坐标
                 float3 texcoord3  : TEXCOORD3; // 烘焙 rest-pose 物体空间法线
             };
 
             struct Varyings
             {
                 float4 positionCS : SV_POSITION;
                 float4 positionWS : TEXCOORD0;
                 float4 positionOS : TEXCOORD1;
                 float3 positionVS : TEXCOORD2;
                 half4 normalWS    : TEXCOORD3;
                 half3 tangentWS   : TEXCOORD4;
                 half4 uv0         : TEXCOORD5;
                 float3x3 TBN      : TEXCOORD6;
                 float4 shadowCoord : TEXCOORD9;
                 float3 bakedPosOS    : TEXCOORD10; // 烘焙 rest-pose 物体空间坐标
                 float3 bakedNormalOS : TEXCOORD11; // 烘焙 rest-pose 物体空间法线
             };
 
             CBUFFER_START(UnityPerMaterial)
             half4 _AlbedoColor;
             half _AlbedoStrength;
             half _AlbedoDarkStrength;
             half _AlbedoDarkSaturation;
             half _NormalStrength;
             half _SDFSoftness;
             half4 _SSSColor;
             half _SSSRange;
             half _RampStrength;
             half3 _EmissionColor;

             half4 _SpecularColor;
             half _SpecularIntensity;

             half _LutStrength;
             
             half4 _EnvColor;
             half _EnvLightStrength;
             half4 _EnvRotation;
             half _SpecularRefineRamp;
             half _SpecularRefineIntensity;

             half _ShadowStrength;

             half _RainMaskStrength;
             half4 _RainScaleCorrect;
             half _RainStrength;
             half _WetnessStrength;

             float3 _FaceForward;
             float3 _FaceRight;
             float3 _FaceUp;
             float3 _FacePositionOS;
             CBUFFER_END
             TEXTURE2D(_AlbedoMap);      SAMPLER(sampler_AlbedoMap);
             TEXTURE2D(_NormalMap);    SAMPLER(sampler_NormalMap);
             TEXTURE2D(_RMOMap);       SAMPLER(sampler_RMOMap);
             TEXTURE2D(_RampMap);      SAMPLER(sampler_RampMap);
             TEXTURE2D(_FaceMask);      SAMPLER(sampler_FaceMask);
             TEXTURE2D(_SDFMap);      SAMPLER(sampler_SDFMap);
             TEXTURE2D(_LipSpecularMap);      SAMPLER(sampler_LipSpecularMap);
             TEXTURE2D(_EmissionMap);  SAMPLER(sampler_EmissionMap);
             TEXTURE2D(_LutMap);   SAMPLER(sampler_LutMap);
             TEXTURE2D(_SpecularRefineMap);   SAMPLER(sampler_SpecularRefineMap);
             TEXTURE2D(_RainMask);
             
             
             Varyings vert(Attributes input)
             {
                 Varyings output = (Varyings)0;
                 VertexPositionInputs vertexInput = GetVertexPositionInputs(input.positionOS.xyz);
                 VertexNormalInputs normalInput = GetVertexNormalInputs(input.normalOS.xyz, input.tangentOS);
                 output.positionWS.xyz = vertexInput.positionWS;
                 output.positionVS = vertexInput.positionVS;
                 output.TBN = float3x3(normalInput.tangentWS, normalInput.bitangentWS, normalInput.normalWS);
                 output.normalWS.xyz = normalInput.normalWS;
                 output.tangentWS = normalInput.tangentWS;
                 output.positionOS = input.positionOS;
                 output.uv0.xy = input.texcoord0;
                 output.uv0.zw = input.texcoord1;
                 output.bakedPosOS = input.texcoord2;
                 output.bakedNormalOS = input.texcoord3;
                 output.positionCS = TransformWorldToHClip(output.positionWS.xyz);
                 output.shadowCoord = ComputeScreenPos(vertexInput.positionCS);
                 return output;
             }

             void frag(Varyings input, out half4 outColor : SV_Target0)
             {
                 //  mask
                 half4 var_FaceMask = SAMPLE_TEXTURE2D(_FaceMask, sampler_FaceMask, input.uv0.xy);
                 half specularMask = var_FaceMask.a;
                 half jawShadow = var_FaceMask.g;
                 half selfShadowMask = var_FaceMask.b;
                 
                 //  albedo
                 half4 var_AlbedoMap = SAMPLE_TEXTURE2D(_AlbedoMap, sampler_AlbedoMap, input.uv0.xy);
                 half3 albedoColor = var_AlbedoMap.rgb * _AlbedoColor.rgb;
 
                 //  normal
                 float3 normalWS = input.normalWS;
                 
                 //  emissive
                 half4 var_EmissionMap = SAMPLE_TEXTURE2D(_EmissionMap, sampler_EmissionMap, input.uv0.xy);
                 half3 emissiveColor = var_EmissionMap.rgb * _EmissionColor.rgb;

                 // original
                 half3 originalAlbedoColor= albedoColor;
                 float3 originalNormalWS = normalWS;
                 
                 // Permeability
                 float permeability = PermeabilityApproximation(0.5, 0.0, input.uv0.xy, 0);

                 // rain normal
                 half finalRainMask = 0.0;
                 half r = 0.5;
                 Rain_Character(input.positionWS, input.normalWS, permeability, input.uv0.xy * _RainScaleCorrect.xy + _RainScaleCorrect.zw, 1, normalWS, input.TBN,
                     0, 2, input.bakedPosOS, input.bakedNormalOS, normalWS, finalRainMask);

                 // wetness
                 ApplyWetness_Char(permeability, 0.0, input.uv0.xy, input.normalWS, 0, 0, finalRainMask, albedoColor, r,1, 1);

                 // rain mask
                 half rainMask = SAMPLE_TEXTURE2D(_RainMask, sampler_LinearRepeat, input.uv0.xy);
                 rainMask = saturate(rainMask + _RainMaskStrength);
                 albedoColor = lerp(originalAlbedoColor, albedoColor, saturate(rainMask * _WetnessStrength));
                 normalWS = lerp(originalNormalWS, normalWS, saturate(rainMask * _RainStrength));
                 
                 Light mainLight = GetMainLight(TransformWorldToShadowCoord(input.positionWS.xyz));
                 float3 lightDir = normalize(mainLight.direction);
                 float3 viewDirWS = GetWorldSpaceNormalizeViewDir(input.positionWS.xyz);
                 float3 faceForwardDir = normalize(float3(-_FaceForward.x,_FaceForward.y,-_FaceForward.z));
                 float3 faceRightDir = normalize(float3(-_FaceRight.x,_FaceRight.y,-_FaceRight.z));
                 float3 faceUpDir = normalize(float3(-_FaceUp.x,_FaceUp.y,-_FaceUp.z));
                 float3 faceDirOS = TransformObjectToWorldDir(_FacePositionOS);
                 float nol = saturate(dot(normalWS.xyz, lightDir));
                 float nov = saturate(dot(normalWS.xyz, viewDirWS));
                 half faceNoV = max(0.0, dot(faceDirOS, viewDirWS));
                 
                 // Shadow
                 half3 screenShadow = saturate(SamplePerObjectScreenSpaceShadowMap(input.shadowCoord));
                 half3 shadow = min(lerp(half3(1.0, 1.0, 1.0), screenShadow, _ShadowStrength), 1.0);
                 half faceViewBlend = smoothstep(0.0, 0.2, faceNoV); 
                 half blendedSelfShadowMask = lerp((1 - selfShadowMask), (1 - jawShadow), faceViewBlend);
                 shadow = max(shadow, blendedSelfShadowMask);

                 // sss
                 float sss_area = saturate(_SSSRange * (1.0 - nov) * var_FaceMask.r);
                 float3 sssColorEffect = lerp(float3(1.0, 1.0, 1.0), _SSSColor, sss_area);
                 albedoColor.rgb *= sssColorEffect;

                 // Albedo Color
                 half3 albedoColor_Light = pow(albedoColor, _AlbedoStrength);
                 half3 albedoColor_Dark = albedoColor_Light * _AlbedoDarkStrength;
                 #ifdef _APPLYLUTENABLE_ON
                 albedoColor_Dark = lerp(albedoColor, ApplyLut2D(TEXTURE2D_ARGS(_LutMap, sampler_LutMap), albedoColor, 32), _LutStrength) * _AlbedoDarkStrength;
                 #endif
                 float luma = dot(albedoColor_Dark, float3(0.2126, 0.7152, 0.0722));
                 albedoColor_Dark = lerp(luma.xxx, albedoColor_Dark, _AlbedoDarkSaturation);
                 
                 // ---------------------------------------------- sdf diffuse start ----------------------------------------------
                 half4 sdfRight = SAMPLE_TEXTURE2D(_SDFMap, sampler_SDFMap, input.uv0);
                 half4 sdfLeft = SAMPLE_TEXTURE2D(_SDFMap, sampler_SDFMap, float2((1.0 - input.uv0.x), input.uv0.y));
                 float3 lightOnFacePlane = lightDir - faceUpDir * dot(lightDir, faceUpDir);
                 float planeLenSq = max(dot(lightOnFacePlane, lightOnFacePlane), 1e-4);
                 float3 facePlaneLightDir = lightOnFacePlane * rsqrt(planeLenSq);
 
                 float sdf_dot = dot(facePlaneLightDir, faceForwardDir);
                 float LOR = step(dot(facePlaneLightDir, faceRightDir), 0.0);
                 float softShadow = _SDFSoftness * 0.5;
                 float4 activeSdf = lerp(sdfRight, sdfLeft, LOR);
 
                 float frontShadow = smoothstep((sdf_dot + softShadow), max((sdf_dot - softShadow), 0.0), (1.0 - activeSdf.g));
                 float dotRemap = saturate(sdf_dot + 1.0);
                 float backShadow = smoothstep(min((dotRemap + softShadow), 1.0), (dotRemap - softShadow), (1.0 - activeSdf.r));
 
                 float channelBlend = smoothstep(softShadow, -softShadow, sdf_dot);
                 float sdfShaodw = min(saturate(lerp(frontShadow, backShadow, channelBlend)), 1);
                 float rampUV_sdf = saturate(sdfShaodw * 0.5 + 0.5);
                 half4 rampColor_sdf = SamplerRampMap(_RampMap, sampler_RampMap, rampUV_sdf, _RampStrength);
                 half3 diffuseColor_sdf = lerp(albedoColor_Dark, albedoColor_Light, sdfShaodw) * rampColor_sdf.rgb;

                 // -------------------------------------------- lambert diffuse start --------------------------------------------
                 half rampUV_nol = saturate(nol * 0.5 + 0.5);
                 half4 rampColor_nol = SamplerRampMap(_RampMap, sampler_RampMap, rampUV_nol, _RampStrength);
                 half3 diffuseColor_nol = lerp(albedoColor_Dark, albedoColor_Light, rampColor_nol.a) * rampColor_nol.rgb;

                 half3 diffuseColor = lerp(diffuseColor_sdf, diffuseColor_nol, min(finalRainMask, rainMask));
                 half3 baseDiffuseLighting = diffuseColor * mainLight.color * shadow;

                 //  Specular & RimLight
                 half halfFaceMask = step(input.uv0.x, 0.5);
                 halfFaceMask = lerp(1.0 - halfFaceMask, halfFaceMask, LOR);
                 half fresnelMask = _SpecularIntensity * saturate(faceNoV - 0.75);
                 half lipSpaceOffset = dot(viewDirWS, faceRightDir) * 0.05;
                 half2 lipSpecMaskUV = half2(input.uv0.x + lipSpaceOffset, input.uv0.y);
                 half lipSpecMask = SAMPLE_TEXTURE2D(_LipSpecularMap, sampler_LipSpecularMap, lipSpecMaskUV).r;
                 lipSpecMask *= 1.0 - step(sdf_dot, 0.0);
                 specularMask = specularMask * halfFaceMask * fresnelMask * saturate(sdf_dot) + (lipSpecMask * 2.0);
                 half3 specularColor = specularMask * _SpecularColor.rgb * mainLight.color * shadow;
  
                 half3 color = baseDiffuseLighting + specularColor + emissiveColor;

                 outColor = ApplyDebugOutput(half4(color, 1.0), half4(albedoColor, 1.0), normalWS, 0.0, 0.0, 0.0,
                                            baseDiffuseLighting, 0.0, 0.0, 0.0,
                                            specularColor, 1.0, screenShadow);
                 //outColor =  min(max(var_FaceMask.g, finalRainMask), rainMask);
             }
             ENDHLSL
         }

         Pass
         {
             Tags
             { "LightMode" = "ShadowCaster" }
 
             HLSLPROGRAM
             #pragma vertex ShadowCasterVertex
             #pragma fragment ShadowCasterFragment
 
             #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
             #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
 
             struct Attributes
             {
                 float4 positionOS   : POSITION;
                 float3 normalOS     : NORMAL;
             };
 
             struct Varyings
             {
                 float4 positionCS   : SV_POSITION;
             };
             
             Varyings ShadowCasterVertex(Attributes v)
             {
                 Varyings o;
                 float3 positionWS = TransformObjectToWorld(v.positionOS.xyz);
                 float3 normalWS = TransformObjectToWorldNormal(v.normalOS);
                 o.positionCS = TransformWorldToHClip
                          (ApplyShadowBias(positionWS, normalWS, _MainLightPosition.xyz));
                 #if UNITY_REVERSED_Z
                     o.positionCS.z = min(o.positionCS.z, UNITY_NEAR_CLIP_VALUE);
                 #else
                     o.positionCS.z = max(o.positionCS.z, UNITY_NEAR_CLIP_VALUE);
                 #endif
                 return o;
             }
 
             half4 ShadowCasterFragment(Varyings i) : SV_TARGET
             {
                 return 0;
             }
             ENDHLSL
         }

         Pass
         {
            Name "DepthOnly"
            Tags { "LightMode" = "DepthOnly" }

            Stencil
            {
                Ref [_StencilRef]
                Comp Always
                Pass Replace
            }

            ZWrite On
            ZTest LEqual
            ColorMask R
            Cull Back

            HLSLPROGRAM
            #pragma target 2.0
            #pragma vertex DepthOnlyVertex
            #pragma fragment DepthOnlyFragment

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

            TEXTURE2D(_BaseColor);
            SAMPLER(sampler_BaseColor);

            CBUFFER_START(UnityPerMaterial)
                float4 _BaseColor_ST;
                half _AlphaClip;
            CBUFFER_END

            struct DepthOnlyAttributes
            {
                float4 positionOS : POSITION;
                float2 uv : TEXCOORD0;
            };

            struct DepthOnlyVaryings
            {
                float4 positionCS : SV_POSITION;
                float2 uv : TEXCOORD0;
            };

            DepthOnlyVaryings DepthOnlyVertex(DepthOnlyAttributes input)
            {
                DepthOnlyVaryings output;
                output.positionCS = TransformObjectToHClip(input.positionOS.xyz);
                output.uv = TRANSFORM_TEX(input.uv, _BaseColor);
                return output;
            }

            half DepthOnlyFragment(DepthOnlyVaryings input) : SV_TARGET
            {
                half alpha = SAMPLE_TEXTURE2D(_BaseColor, sampler_BaseColor, input.uv).a;
                clip(alpha - _AlphaClip);
                return input.positionCS.z;
            }
            ENDHLSL
        }
     } 
} 
 