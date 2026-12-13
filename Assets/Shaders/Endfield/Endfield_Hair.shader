Shader "Custom/Endfield_Hair"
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
         _UpLightColor   ("顶光颜色", Color) = (1.0, 1.0, 1.0, 1.0)
         _UpLightOffset           ("顶光偏移", Range(-2.0, 2.0)) = 1.0
         
         [Space(10)]
         [NoScaleOffset]_NormalMap ("法线贴图", 2D) = "bump" {}
         _NormalStrength           ("法线强度", Range(0.0, 2.0)) = 1.0
         _NormalStrength_HL           ("平滑法线强度", Range(0.0, 1.0)) = 1.0
         
         [Space(10)]
         _MetallicStrength        ("金属度", Range(0.0, 1.0)) = 1.0
         _RoughnessStrength       ("粗糙度", Range(0.0, 1.0)) = 1.0
         _OcclusionStrength       ("AO强度", Range(0.0, 1.0)) = 1.0
         
         [Space(10)]
         [NoScaleOffset]_RampMap  ("Ramp贴图", 2D) = "white" {}
         _RampStrength           ("Ramp强度", Range(0.0, 1.0)) = 1.0
         
         [Space(10)]
         _HairMask    ("头发遮罩", 2D) = "white"{}
         _HairLine    ("头发线条贴图", 2D) = "white"{}
         _HairLineColor                      ("头发线条颜色", Color) = (1.0, 1.0, 1.0, 1.0)
         
         [Space(10)]
         _AnisotropicMap    ("各向异性贴图", 2D) = "white"{}
         _AnisotropicStrength       ("各向异性强度", Float) = 1.0
         _AnisotropicOffset       ("前向各向异性偏移", Float) = 0.0
         _AnisotropicOffsetBack       ("后向各向异性偏移", Float) = 0.0
         _AnisotropicRange ("各向异性范围", Range(0, 1000)) = 400
         _CutOffset       ("各向异性硬边偏移", Range(-1.0, 1.0)) = 1.0
         _CutOffsetBack       ("后向各向异性硬边偏移", Range(-1.0, 1.0)) = 1.0
         
         _DoubleAnisotropicOffset       ("双层前向各向异性偏移", Float) = 0.0
         _DoubleAnisotropicRange ("双层各向异性范围", Range(0, 1000)) = 400
         _DoubleCutOffset       ("双层各向异性硬边偏移", Range(0, 1)) = 1
         
         [Space(10)]
         [HDR] _OuterSpecularColor     ("外圈高光颜色", Color) = (0.0, 0.0, 0.0, 0.0)
         [HDR] _InsideSpecularColor     ("内圈高光颜色", Color) = (0.0, 0.0, 0.0, 0.0)
         [Toggle]_SpecularRefineEnable   ("高光修正开关", int) = 0
         _SpecularRefineMap  ("高光修正贴图", 2D) = "white" {}
         _SpecularRefineOffset_U       ("高光修正U轴偏移", Range(-1.0, 1.0)) = 1.0
         _SpecularRefineOffset_V       ("高光修正V轴偏移", Range(-1.0, 1.0)) = 1.0
         _SpecularRefineRange       ("高光修正范围", Range(0.0, 1.0)) = 1.0
         [HDR] _DoubleSpecularColor     ("第二层高光颜色", Color) = (0.0, 0.0, 0.0, 0.0)
         
         [Space(10)]
         [HDR]_RimLightColor     ("边缘光颜色", Color) = (0.0, 0.0, 0.0, 0.0)
         _DepthRimOffset       ("边缘光偏移", Range(-2.0, 2.0)) = 1.0
         _DepthRimIntensity       ("边缘光强度", Range(0.0, 1.0)) = 1.0
         _FresnelRimOffset       ("边缘补光偏移", Range(-2.0, 2.0)) = 1.0
         _FresnelRimPower       ("边缘补光范围", Range(0.0, 100.0)) = 1.0
         _FresnelRimIntensity       ("边缘补光强度", Range(0.0, 1.0)) = 1.0
         _DepthRimLerp       ("边缘光混合基础色", Range(0.0, 1.0)) = 1.0
         _RimLightDirection       ("边缘光方向", Vector) = (0.0, 0.0, 0.0, 0.0)
         _RimMaskSoftness       ("遮罩软硬", Range(0.0, 1.0)) = 1.0
         _RimMaskOffset       ("遮罩偏移", Range(-1.0, 1.0)) = 1.0
         
         [Space(10)]
         [Toggle]_ApplyLutEnable   ("应用Lut开关", int) = 0
         [NoScaleOffset]_LutMap  ("LutMap", 2D) = "white" {}
         _LutStrength       ("Lut强度", Range(0.0, 1.0)) = 1.0
         
         [Space(10)]
         [HDR] _EnvColor     ("环境光颜色", Color) = (0.0, 0.0, 0.0, 0.0)
         _EnvLightStrength       ("环境强度", Range(0.0, 1.0)) = 1.0
         _EnvRotation       ("环境光旋转", Vector) = (0.0, 0.0, 0.0, 0.0)
         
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
         _RainScaleCorrect                     ("雨滴缩放矫正", Range(0.0, 1.0)) = 1.0
         _WetnessStrength       ("潮湿强度", Range(0.0, 1.0)) = 1.0
         
          _Alpha       ("透明度", Range(0.0, 10.0)) = 1.0
         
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
            
            Blend SrcAlpha OneMinusSrcAlpha
            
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
            half _AnisotropicOffsetBack;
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

            
            half4 _EnvColor;
            half _EnvLightStrength;
            half4 _EnvRotation;
            half _SpecularRefineRamp;
            half _SpecularRefineIntensity;
            half4 _DoubleSpecularColor;

            half4 _OutlineColor;
            half _OutlineWidth;
            half _OutlineWidthMapStrength;
            half _OutlineFarScale;
            half _OutlineZOffset;

            half _Alpha;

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
             
             Blend SrcAlpha OneMinusSrcAlpha
             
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
             #pragma shader_feature _ _SPECULARREFINEENABLE_ON
             #pragma multi_compile _ _DEBUG_ALBEDO _DEBUG_NORMAL _DEBUG_METALLIC _DEBUG_ROUGHNESS _DEBUG_EMISSIVE _DEBUG_DIRECT_DIFFUSE _DEBUG_DIRECT_SPECULAR _DEBUG_INDIRECT_DIFFUSE _DEBUG_INDIRECT_SPECULAR _DEBUG_RIMLIGHT _DEBUG_AO _DEBUG_SHADOW
             #define TRANSPARENT_HAIR
             #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
             #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
             #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Shadows.hlsl"
             #include "EndfieldCommon.hlsl"
             #include "EndfieldRain.hlsl"
 
             struct Attributes
             {
                 float4 positionOS : POSITION;
                 float4 normalOS    : NORMAL;
                 float4 color       : COLOR;
                 float4 tangentOS   : TANGENT;
                 float2 texcoord0   : TEXCOORD0;
                 float4 texcoord1   : TEXCOORD1;
                float3 texcoord2  : TEXCOORD2; // 烘焙 rest-pose 物体空间坐标
                 float3 texcoord3  : TEXCOORD3; // 烘焙 rest-pose 物体空间法线
             };
 
             struct Varyings
             {
                 float4 positionCS : SV_POSITION;
                 half4 color       : COLOR;
                 float4 positionWS : TEXCOORD0;
                 float4 positionOS : TEXCOORD1;
                 float3 positionVS : TEXCOORD2;
                 float4 normalWS    : TEXCOORD3;
                 float3 tangentWS   : TEXCOORD4;
                 float3 bitangentWS : TEXCOORD11;
                 float4 uv0         : TEXCOORD5;
                 float4 uv1         : TEXCOORD12;
                 float3 softNormalWS : TEXCOORD9;
                 float3 sphereBitangentWS : TEXCOORD10;
                 float4 shadowCoord : TEXCOORD13;
                 float3 bakedPosOS    : TEXCOORD6; // 烘焙 rest-pose 物体空间坐标
                 float3 bakedNormalOS : TEXCOORD7; // 烘焙 rest-pose 物体空间法线
             };
 
             CBUFFER_START(UnityPerMaterial)
             half4 _AlbedoColor;
             half _AlbedoStrength;
             half _AlbedoDarkStrength;
             half _AlbedoDarkSaturation;
             half4 _UpLightColor;
             half _UpLightOffset;
             half _NormalStrength;
             half _NormalStrength_HL;
             half _MetallicStrength;
             half _RoughnessStrength;
             half _OcclusionStrength;
             half _RampStrength;

             half4 _AnisotropicMap_ST;
             half4 _HairLine_ST;
             half4 _HairLineColor;
             float _AnisotropicStrength;
             float _AnisotropicOffset;
             float _AnisotropicOffsetBack;
             float _AnisotropicRange;
             float _CutOffset;
             float _CutOffsetBack;
             float _DoubleAnisotropicOffset;
             float _DoubleAnisotropicRange;
             float _DoubleCutOffset;

             half4 _OuterSpecularColor;
             half4 _InsideSpecularColor;
             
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
             
             half4 _EnvColor;
             half _EnvLightStrength;
             half4 _EnvRotation;
             half _SpecularRefineRamp;
             half _SpecularRefineIntensity;
             half _SpecularRefineRange;
             half4 _DoubleSpecularColor;

             half _Alpha;

             half _ShadowStrength;

             half _RainMaskStrength;
             half _RainScaleCorrect;
             half _RainStrength;
             half _WetnessStrength;

             float3 _FaceForward;
             float3 _FaceRight;
             float3 _FaceUp;
             float4 _HeadPosition;
             float4 _FacePositionOS;
             CBUFFER_END
             
             TEXTURE2D(_AlbedoMap);
             TEXTURE2D(_NormalMap);
             TEXTURE2D(_RampMap);      SAMPLER(sampler_RampMap);
             TEXTURE2D(_HairMask);     SAMPLER(sampler_HairMask);
             TEXTURE2D(_HairLine);     SAMPLER(sampler_HairLine);
             TEXTURE2D(_AnisotropicMap);   SAMPLER(sampler_AnisotropicMap);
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
                 output.normalWS.xyz = normalInput.normalWS;
                 output.bitangentWS = normalInput.bitangentWS;
                 output.tangentWS = normalInput.tangentWS;
                 output.positionOS = input.positionOS;
                 output.uv0.xy = input.texcoord0;
                 output.uv1 = input.texcoord1;
                 output.bakedPosOS = input.texcoord2;
                 output.bakedNormalOS = input.texcoord3;
                 output.color = input.color;
                 output.positionCS = TransformWorldToHClip(output.positionWS.xyz);
                 
                 float3 softNormalWS = normalize(vertexInput.positionWS - (_HeadPosition.xyz + float3(0, 0.1, 0)));
                 float3 cameraRightWS = UNITY_MATRIX_V[0].xyz; // 等价于视图空间的 (1,0,0) 转换到世界空间
                 float3 sphereBitangentWS = normalize(cross(softNormalWS, cameraRightWS));
                 output.softNormalWS = softNormalWS;
                 output.sphereBitangentWS = sphereBitangentWS;
                 output.shadowCoord = ComputeScreenPos(vertexInput.positionCS);
                 return output;
             }

             void frag(Varyings input, out half4 outColor : SV_Target0)
             {
                 // mask
                 half4 maskMap = SAMPLE_TEXTURE2D(_HairMask, sampler_HairMask, input.uv0.xy);
                 half hairLine = SAMPLE_TEXTURE2D(_HairLine, sampler_HairLine, input.uv0.xy * _HairLine_ST.xy + _HairLine_ST.zw).r;
                 half frontHair = maskMap.r;
                 half specularMask = maskMap.g;
                 half ao = lerp(half3(1.0,1.0,1.0), max(maskMap.b, maskMap.a), _OcclusionStrength);
                 
                 //  albedo
                 half4 var_AlbedoMap = SAMPLE_TEXTURE2D(_AlbedoMap, sampler_LinearRepeat, input.uv0.xy);
                 half3 albedoColor = var_AlbedoMap.rgb * _AlbedoColor.rgb;
                 half albedoAlpha = var_AlbedoMap.a;
 
                 //  normal
                 float3x3 TBN = float3x3(input.tangentWS, input.bitangentWS, input.normalWS.xyz);
                 float4 var_NormalMap = SAMPLE_TEXTURE2D(_NormalMap, sampler_LinearRepeat, input.uv0.xy);
                 float3 softNormalTS;
                 softNormalTS.xy = (var_NormalMap.ba * 2.0 - 1.0) * _NormalStrength;
                 softNormalTS.z = sqrt(saturate(1.0 - dot(softNormalTS.xy, softNormalTS.xy)));
                 float3 softNormalWS =  TransformTangentToWorld(softNormalTS, TBN);
                 //softNormalWS = input.normalWS;

                 half3 normalTS;
                 normalTS.xy = (var_NormalMap.rg * 2.0 - 1.0) * _NormalStrength;
                 normalTS.z = sqrt(saturate(1.0 - dot(normalTS.xy, normalTS.xy)));
                 float3 normalWS = TransformTangentToWorld(normalTS, TBN);

                 // original
                 half3 originalAlbedoColor= albedoColor;
                 float3 originalNormalWS = normalWS;
                 
                 // Permeability
                 float permeability = PermeabilityApproximation(0.5, 0.0, input.uv0.xy, 0);

                 // rain normal
                 half finalRainMask = 0.0;
                 half r = 0.5;
                 Rain_Character(input.positionWS, input.normalWS, permeability, input.uv0.xy * _RainScaleCorrect, 1, normalWS, TBN,
                     0, 2, input.bakedPosOS, input.bakedNormalOS, normalWS, finalRainMask);

                 // wetness
                 ApplyWetness_Char(permeability, 0.0, input.uv0.xy, input.normalWS, 0, 0, finalRainMask, albedoColor, r,0, 1);

                 // rain mask
                 half rainMask = SAMPLE_TEXTURE2D(_RainMask, sampler_LinearRepeat, input.uv0.xy);
                 rainMask = saturate(rainMask + _RainMaskStrength);
                 albedoColor = lerp(originalAlbedoColor, albedoColor, saturate(rainMask * _WetnessStrength));
                 normalWS = lerp(originalNormalWS, normalWS, saturate(rainMask * _RainStrength));
                 
                 Light mainLight = GetMainLight(TransformWorldToShadowCoord(input.positionWS.xyz));
                 float3 cameraRight = UNITY_MATRIX_V[0].xyz;
                 float3 cameraForward = UNITY_MATRIX_V[2].xyz;
                 float3 viewDirWS = GetWorldSpaceNormalizeViewDir(input.positionWS.xyz);
                 float3 halfDir = normalize(viewDirWS + mainLight.direction);
                 float3 reflectDir = normalize(reflect(-viewDirWS, normalWS.xyz));
                 float3 faceDirOS = TransformObjectToWorldDir(_FacePositionOS);
                 float noh = saturate(dot(normalWS.xyz, halfDir));
                 float loh = saturate(dot(mainLight.direction, halfDir));
                 float voh = saturate(dot(viewDirWS, halfDir));
                 float nol = saturate(dot(input.normalWS.xyz, mainLight.direction));
                 float nov = saturate(dot(normalWS.xyz, viewDirWS));
                 float nof = dot(normalWS, cameraForward);
                 half faceNoV = max(0.0, dot(-faceDirOS, viewDirWS));
                 
                 // Shadow
                 half3 screenShadow = saturate(SamplePerObjectScreenSpaceShadowMap(input.shadowCoord));
                 half3 shadow = min(lerp(half3(1.0, 1.0, 1.0), screenShadow, _ShadowStrength), 1.0);
 
                 //  ramp
                 half rampUV_nol = nol * 0.5 + 0.5;
                 float4 rampColor_nol = SAMPLE_TEXTURE2D(_RampMap, sampler_RampMap, float2(rampUV_nol, 0.5));
                 //half4 rampColor_nol = SamplerRampMap(_RampMap, sampler_RampMap, rampUV_nol, _RampStrength);
                  
                 // ----------------------- direct diffuse start -----------------------
                 albedoColor = lerp(albedoColor, albedoColor * _HairLineColor.rgb, hairLine);
                 half3 albedoColor_Light = pow(albedoColor, _AlbedoStrength);
                 half3 albedoColor_Dark = albedoColor * _AlbedoDarkStrength;
                 #ifdef _APPLYLUTENABLE_ON
                 albedoColor_Dark = lerp(albedoColor, ApplyLut2D(TEXTURE2D_ARGS(_LutMap, sampler_LutMap), albedoColor, 32), _LutStrength) * _AlbedoDarkStrength;
                 #endif
                 float luma = dot(albedoColor_Dark, float3(0.2126, 0.7152, 0.0722));
                 albedoColor_Dark = lerp(luma.xxx, albedoColor_Dark, _AlbedoDarkSaturation);

                 half upNdotL = dot(normalWS, _FaceUp.xyz);
                 half upLambert = saturate(upNdotL * 0.5 + 0.5 + _UpLightOffset);
                 half3 upLightColor = albedoColor * _UpLightColor.rgb;
                  
                 half3 diffuseColor = lerp(lerp(albedoColor_Dark, albedoColor_Light * rampColor_nol.rgb, rampColor_nol.a), upLightColor, upLambert);
                 half3 baseDiffuseLighting = diffuseColor * mainLight.color * shadow;
                 
                 // ----------------------- direct specular start ----------------------
                 half3 baseSpecularLighting = 0.0;

                 float fresnelMask = saturate(max(0, dot(softNormalWS, viewDirWS)));
                 fresnelMask = fresnelMask * fresnelMask * fresnelMask;
                 
                 //fresnelMask2 = fresnelMask2 * fresnelMask2 * fresnelMask2;
                 //fresnelMask = lerp(min(fresnelMask, fresnelMask2), fresnelMask, frontHair);
                 float var_AnisotropicMap = SAMPLE_TEXTURE2D(_AnisotropicMap, sampler_AnisotropicMap, input.uv0.xy * _AnisotropicMap_ST.xy + _AnisotropicMap_ST.zw).r;
                 float anisotropicNoise = var_AnisotropicMap * 2.0 - 1.0;

                 float cutOffsetLerp = lerp(_CutOffset, _CutOffsetBack, frontHair);
                 float anisotropicOffsetLerp = lerp(_AnisotropicOffset, _AnisotropicOffsetBack, frontHair);
                 
                 float3 anisotropicCutOffset = softNormalWS * (anisotropicNoise * _AnisotropicStrength + anisotropicOffsetLerp + cutOffsetLerp);
                 float specularCutRange = GetAnisotropicSpecular(softNormalWS, halfDir, anisotropicCutOffset, _AnisotropicRange);
                 float cutSpecularMask = 1.0 - smoothstep(0.0, 0.1, specularCutRange);
                 specularMask = saturate(cutSpecularMask * fresnelMask * specularMask * (1.0 - hairLine));
                 
                 float3 anisotropicOffset = softNormalWS * (anisotropicNoise * _AnisotropicStrength + anisotropicOffsetLerp);
                 float specularRange = GetAnisotropicSpecular(softNormalWS, halfDir, anisotropicOffset, _AnisotropicRange);
                 

                 float2 viewDirProj = float2(dot(viewDirWS, cameraRight), dot(viewDirWS, cameraForward));
                 float2 softNormalWSProj = float2(dot(softNormalWS, cameraRight), dot(softNormalWS, cameraForward));
                 float vDotHN_horizontal = saturate(dot(viewDirProj, softNormalWSProj));
                 vDotHN_horizontal = pow(vDotHN_horizontal, _SpecularRefineRange);
                 float4 specularRefineColor = SAMPLE_TEXTURE2D(_SpecularRefineMap, sampler_SpecularRefineMap, float2(vDotHN_horizontal, specularRange));
                 baseSpecularLighting = specularMask* specularRange * specularRefineColor.rgb * lerp(_OuterSpecularColor.rgb, _InsideSpecularColor.rgb, frontHair);
                 //baseSpecularLighting += doubleSpecularColor * shadow;

                 // ----------------------- indirect diffuse start -----------------------
                 real3 radianceSH = SampleSH(normalWS.xyz);
                 half3 indirectDiffuseLighting = saturate(radianceSH * diffuseColor) * 0.5;
                 
                 // ---------------------- indirect specular start -----------------------
                 half3 specularLD = GlossyEnvironmentReflection(RotateDirection(reflectDir, _EnvRotation.xyz), _RoughnessStrength, ao);
                 half3 specularDFG = EnvBRDFApprox_Endfield(specularMask * specularRange * specularRefineColor.rgb, _RoughnessStrength, nov);
                 float3 indirectSpecularLighting = clamp(0.0, 10.0, specularLD) * specularDFG * _EnvColor.rgb * _EnvLightStrength;
                 
                 // RimLight
                 float combinedRimMask = GetRimLightMask(_RimMaskOffset, _RimMaskSoftness, input.positionWS.x, normalWS, _RimLightDirection.xyz);
                 float rimLightMask = saturate(max(0, dot(input.softNormalWS, viewDirWS)));
                 half3 rimLighColor = GetRimLightColor(_FresnelRimOffset, _FresnelRimPower, _FresnelRimIntensity, normalWS, viewDirWS,
                     _DepthRimOffset, _DepthRimIntensity, _DepthRimLerp, input.positionVS, input.positionCS, albedoColor_Light, _RimLightColor.rgb,
                     ao, shadow, min(combinedRimMask, smoothstep(0.3, 0.6 ,1.0 - rimLightMask)));
                
                 half3 color = (baseDiffuseLighting + baseSpecularLighting + indirectDiffuseLighting + indirectSpecularLighting + rimLighColor) * ao;

                 outColor = ApplyDebugOutput(half4(color, max(albedoAlpha, _Alpha)), half4(albedoColor, 1.0), normalWS, half4(0.0, 0.0, 0.0, 1.0), half4(_RoughnessStrength, _RoughnessStrength, _RoughnessStrength, 1.0), half4(0.0, 0.0, 0.0, 1.0),
                                            baseDiffuseLighting, baseSpecularLighting, indirectDiffuseLighting, indirectSpecularLighting,
                                            rimLighColor, ao, screenShadow);
                 //outColor = half4(diffuseColor,1);
             }
             ENDHLSL
         }
         
         Pass
         {
            Name "DepthOnly"
            Tags { "LightMode" = "TransparentDepthPrepass" }

            Blend Off
            ZWrite On
            ColorMask 0
            Cull Back

            Stencil
            {
                Ref [_StencilRef]
                Comp Always
                Pass Replace
            }
            
            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

            struct Attributes
            {
                float4 positionOS : POSITION;
            };

            struct Varyings
            {
                float4 positionCS : SV_POSITION;
            };

            Varyings vert(Attributes input)
            {
                Varyings output;
                output.positionCS = TransformObjectToHClip(input.positionOS.xyz);
                return output;
            }

            half4 frag(Varyings input) : SV_Target
            {
                return 0;
            }
            ENDHLSL
        }
     } 
} 
 