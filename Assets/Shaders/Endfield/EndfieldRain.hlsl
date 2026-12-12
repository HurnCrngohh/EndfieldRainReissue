#ifndef ENDFIELD_RAIN_INCLUDED
#define ENDFIELD_RAIN_INCLUDED

#define RAIN_PI 3.14159265
#define FLAT_NORMAL half3(0.0, 0.0, 1.0)

#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
#include "EndfieldCommon.hlsl"
// 雨水纹理  由 GlobalRainSceneController / GlobalRainCharacterController 脚本绑定
// == 场景纹理 ==
TEXTURE2D(_WetnessMap); SAMPLER(sampler_WetnessMap);
TEXTURE2D(_RainDropMap); SAMPLER(sampler_RainDropMap);
TEXTURE2D(_RainDripMap); SAMPLER(sampler_RainDripMap);
TEXTURE2D(_RainDripMask); SAMPLER(sampler_RainDripMask);
TEXTURE2D(_PuddleMask); SAMPLER(sampler_PuddleMask);
TEXTURE2D(_PuddleWindMap); SAMPLER(sampler_PuddleWindMap);
TEXTURE2D(_PuddleRippleMap); SAMPLER(sampler_PuddleRippleMap);
TEXTURE2D(_RainFlowingWallMap); SAMPLER(sampler_RainFlowingWallMap);

// == 角色纹理 ==
TEXTURE2D(_CharacterWetnessMap01); SAMPLER(sampler_CharacterWetnessMap01);
TEXTURE2D(_CharacterWetnessMap02); SAMPLER(sampler_CharacterWetnessMap02);
TEXTURE2D(_Char_PermeabilityTex); SAMPLER(sampler_Char_PermeabilityTex);

// == MatCap ==
TEXTURE2D(_MatCap); SAMPLER(sampler_MatCap);


// ====================================================================== 场景参数 (_Global_Scene_) ======================================================================
// 场景雨滴参数
uniform int _Global_Scene_RainDrop_EnableDrops;
uniform half _Global_Scene_RainDrop_Tiling;
uniform half _Global_Scene_RainDrop_Intensity;
uniform half _Global_Scene_RainDrop_Speed;
uniform half _Global_Scene_RainDrop_EdgeRoughness;
uniform half _Global_Scene_RainDrop_NormalIntensity;
uniform half _Global_Scene_RainDrop_NormalYOffset;
uniform half _Global_Scene_RainDrop_PermeabilityOffset;
uniform half _Global_Scene_RainDrop_Roughness;

// 场景雨痕参数
uniform int _Global_Scene_RainDrip_EnableDrips;
uniform half _Global_Scene_RainDrip_Tiling;
uniform half _Global_Scene_RainDrip_Intensity;
uniform half _Global_Scene_RainDrip_Speed;
uniform half _Global_Scene_RainDrip_NormalYOffset;
uniform half _Global_Scene_RainDrip_EdgeRoughness;
uniform half _Global_Scene_RainDrip_Layer;
uniform half _Global_Scene_RainDrip_NormalIntensity;
uniform half _Global_Scene_RainDrip_PermeabilityOffset;
uniform half _Global_Scene_RainDrip_Roughness;

// 场景积水洼区域参数
uniform int _Global_Scene_EnablePuddle;
uniform int _Global_Scene_Puddle_EnableSlope;
uniform half _Global_Scene_Puddle_Tiling;
uniform half2 _Global_Scene_Puddle_Offset;
uniform half _Global_Scene_Puddle_Size;
uniform half _Global_Scene_Puddle_FlatThreshold;
uniform half _Global_Scene_Puddle_FlatSharpness;
uniform half _Global_Scene_Puddle_NormalStrength;
uniform half _Global_Scene_Puddle_Roughness;

// 场景积水洼风力参数
uniform int _Global_Scene_EnablePuddleWind;
uniform half _Global_Scene_Puddle_WindTiling;
uniform half _Global_Scene_Puddle_WindSpeed;
uniform half _Global_Scene_Puddle_WindStrength;

// 场景积水洼涟漪参数
uniform half _Global_Scene_EnablePuddleRipple;
uniform half _Global_Scene_Puddle_RippleTiling;
uniform half _Global_Scene_Puddle_RippleLayer;
uniform half _Global_Scene_Puddle_RippleIntensity;
uniform half _Global_Scene_Puddle_RippleSpeed;

// 场景墙壁流淌雨水参数
uniform half _Global_Rain_Scene_EnableFlowingWalls;
uniform half _Global_Scene_RainFlowingWall_Tiling;
uniform half _Global_Scene_RainFlowingWall_Speed;
uniform half _Global_Scene_RainFlowingWall_Intensity;
uniform half _Global_Scene_RainFlowingWall_NormalIntensity;
uniform half _Global_Scene_RainFlowingWall_MaskStrength;
uniform half _Global_Scene_RainFlowingWall_TopBottomContrast;
uniform half _Global_Scene_RainFlowingWall_Roughness;

// 场景潮湿区域参数
uniform int _Global_Scene_Wetness_EnableWetness;
uniform half _Global_Scene_Wetness_Tiling;
uniform half _Global_Scene_Wetness_Intensity;
uniform half _Global_Scene_Wetness_Offset;
uniform half _Global_Scene_Wetness_Contrast;
uniform half _Global_Scene_Wetness_DarkenIntensity;
uniform half _Global_Scene_Wetness_PermeabilityOffset;
uniform half _Global_Scene_Wetness_Shininess;
uniform half _Global_Scene_Wetness_EnvRoughness;
uniform half _Global_Scene_Wetness_SpecularIntensity;

// ====================================================================== 角色参数 (_Global_Char_) ======================================================================
// 角色雨滴参数
uniform int _Global_Char_RainDrop_EnableDrops;
uniform half _Global_Char_RainDrop_Tiling;
uniform half _Global_Char_RainDrop_Intensity;
uniform half _Global_Char_RainDrop_Speed;
uniform half _Global_Char_RainDrop_PermeabilityOffset;
uniform half _Global_Char_RainDrop_NormalYOffset;
uniform half _Global_Char_RainDrop_NormalIntensity;
uniform half _Global_Char_RainDrop_EdgeSmoothness;
uniform half _Global_Char_RainDrop_Roughness;

// 角色雨痕参数
uniform int _Global_Char_RainDrip_EnableDrips;
uniform half _Global_Char_RainDrip_Tiling;
uniform half _Global_Char_RainDrip_Intensity;
uniform half _Global_Char_RainDrip_Speed;
uniform half _Global_Char_RainDrip_NormalYOffset;
uniform half _Global_Char_RainDrip_EdgeRoughness;
uniform half _Global_Char_RainDrip_Layer;
uniform half _Global_Char_RainDrip_NormalIntensity;
uniform half _Global_Char_RainDrip_PermeabilityOffset;
uniform half _Global_Char_RainDrip_Roughness;
uniform half _Global_Char_RainDrip_TriplanarSharpness;

// 角色潮湿区域参数
uniform int _Global_Char_Wetness_Enable;
uniform half _Global_Char_Wetness_Tiling;
uniform half _Global_Char_Wetness_Intensity;
uniform half _Global_Char_Wetness_Contrast;
uniform half _Global_Char_Wetness_DarkenIntensity;
uniform half _Global_Char_Wetness_Roughness;

uniform half _Global_Char_Wetness_Shininess;
uniform half _Global_Char_Wetness_EnvRoughness;
uniform half _Global_Char_Rain_SpecularIntensity;

// == 角色 MatCap ==
uniform half _Global_Char_MatCap_Enable;
uniform half _Global_Char_MatCap_Intensity;
uniform half _Global_Char_MatCap_Tiling;

// ===== 共享参数 =====
uniform half _Global_Rain_WetnessInvert;
uniform half _Global_Rain_Character_WetnessInvert;
uniform half _Global_Rain_Character_EnablePermeabilityTex;


/// <summary>
/// 估算材质渗透率 (光滑/金属材质渗透率低(水珠滚落),粗糙材质渗透率高(被吸收))
/// @param isChar  0=场景（基于光滑度与金属度公式）
///                1=角色（采样 _Char_PermeabilityTex 为null回退公式）
/// </summary>
float PermeabilityApproximation(half roughness, half metallic, half2 uv, half isChar)
{
    float permeability;
    if (isChar && _Global_Rain_Character_EnablePermeabilityTex != 0)
        permeability = SAMPLE_TEXTURE2D(_Char_PermeabilityTex, sampler_Char_PermeabilityTex, uv).r;
    else
    {
        // 场景始终用公式，角色回退也用公式
        float contrasted = (0.5 - roughness) * 1.5 + 0.5;
        permeability = 1.0 - saturate(max(contrasted, metallic));
    }
    return permeability;
}

/// <summary>
/// MatCap 效果
/// 使用视角空间法线采样球体贴图，以湿气遮罩控制加法叠加
/// @param wetMask   湿气遮罩（or_wm），控制 MatCap 出现区域
/// @param tiling    法线→UV 缩放，<1 放大中心，>1 平铺环绕
/// </summary>
half3 ApplyMatCap(half3 baseColor, half3 normalWS, half wetMask)
{
    if (_Global_Char_MatCap_Enable == 0)
        return baseColor;
    half3 viewNormal = mul((half3x3)UNITY_MATRIX_V, normalWS);
    half2 matcapUV = viewNormal.xy * _Global_Char_MatCap_Tiling * 0.5 + 0.5;
    half3 matcapColor = SAMPLE_TEXTURE2D(_MatCap, sampler_MatCap, matcapUV).rgb;
    return baseColor + matcapColor * wetMask * _Global_Char_MatCap_Intensity;
}

/// <summary>
/// 受潮效果核心函数
/// 采样湿气贴图 → 颜色变暗 → 光滑度提升 → 高光增强
/// @param isChar  0=场景 (_WetnessMap / _Global_Scene_Wetness_EnableWetness)
///                1=角色 (_CharWetnessMap / _Global_Char_Wetness_Enable)
/// </summary>
void ApplyWetness(half permeability, float2 wetnessUV, float3 positionWS, half3 normalWS, inout half wetnessMask, inout half3 baseColor, inout half roughness,
     inout half shininess, inout half specularIntensity,
     half wetnessTiling, half wetnessIntensity, half wetnessOffset, half wetnessContrast, half darkenIntensity,
     half envSmoothMul, half shininessMul, half specularMul, half permOffset,
     half isChar, half applyroughness, half useTex2)
{
    half enableWetness = isChar ? _Global_Char_Wetness_Enable : _Global_Scene_Wetness_EnableWetness;
    if (enableWetness != 0)
    {
        half wSample;
        if (isChar)
        {
            if (useTex2 == 0)
            {
                wSample = SAMPLE_TEXTURE2D(_CharacterWetnessMap01, sampler_CharacterWetnessMap01, wetnessUV * wetnessTiling).r;
            }
            else
            {
                half wSample01 = SAMPLE_TEXTURE2D(_CharacterWetnessMap01, sampler_CharacterWetnessMap01, wetnessUV * wetnessTiling).r;
                half wSample02 = SAMPLE_TEXTURE2D(_CharacterWetnessMap02, sampler_CharacterWetnessMap02, wetnessUV * wetnessTiling).r;
                wSample = max(wSample01, wSample02);
            }
        }
        else
            wSample = SampleTriplanar(_WetnessMap, sampler_WetnessMap, positionWS, normalWS, wetnessTiling, 64).r;
        wSample = Contrast(wSample, wetnessContrast);
        wSample = saturate(wSample + wetnessOffset + permOffset);
        wetnessMask = max(wetnessMask, wSample * wetnessIntensity);
    }
    float wet = saturate(permeability * wetnessMask);
    //half wet = saturate(wetnessMask);
    if (wet > 0)
    {
        half3 saturatedColor = lerp(dot(baseColor, half3(0.299, 0.587, 0.114)), baseColor, 1.5);
        saturatedColor = saturate(saturatedColor);
        half3 darkened = saturatedColor * darkenIntensity;
        baseColor = lerp(baseColor, darkened, wet);
        if (applyroughness)
            roughness = lerp(roughness, min(roughness * envSmoothMul, 1.0), 1-wetnessMask);
        //roughness = wetnessMask;
        shininess = lerp(shininess, shininess * shininessMul, wetnessMask);
        specularIntensity = lerp(specularIntensity, specularIntensity * specularMul, wetnessMask);
    }
}

void ApplyWetness(half permeability, float2 wetnessUV, float metallic, half rainMask, inout half3 baseColor, inout half roughness,
    half wetnessTiling, half wetnessIntensity, half contrast, half darkenIntensity, half rainRoughness, half wetnessRoughness, half isSkin, half useTex2)
{
    rainMask = saturate(1.0 - smoothstep(0.0, 1.0, rainMask));
    float noMetallicPermeability = saturate(1.0 - metallic);

    // ---- 雨滴/雨痕粗糙度：由 _Global_Char_RainDrop_EnableDrops 控制 ----
    if (_Global_Char_RainDrop_EnableDrops != 0)
    {
        roughness = saturate(lerp(roughness, rainMask, rainRoughness * noMetallicPermeability));
    }

    // ---- 潮湿：由 _Global_Char_Wetness_Enable 控制（变暗 + 粗糙度）----
    if (_Global_Char_Wetness_Enable != 0)
    {
        half wSample = 1.0;
        if (isSkin == 0)
        {
            if (useTex2 == 0)
                wSample = SAMPLE_TEXTURE2D(_CharacterWetnessMap01, sampler_CharacterWetnessMap01, wetnessUV * wetnessTiling).r;
            else
            {
                half wSample01 = SAMPLE_TEXTURE2D(_CharacterWetnessMap01, sampler_CharacterWetnessMap01, wetnessUV * wetnessTiling).r;
                half wSample02 = SAMPLE_TEXTURE2D(_CharacterWetnessMap02, sampler_CharacterWetnessMap02, wetnessUV * wetnessTiling).r;
                wSample = saturate(min(1.0 - wSample01, 1.0 - wSample02));
            }
            wSample = Contrast(wSample, contrast);
        }

        // 颜色变暗
        float wetnessMask = saturate(permeability * saturate(1.0 - min(rainMask, wSample)));
        half3 saturatedColor = saturate(lerp(dot(baseColor, half3(0.299, 0.587, 0.114)), baseColor, 1.5));
        half3 darkened = saturatedColor * darkenIntensity;
        baseColor = lerp(baseColor, darkened, wetnessMask * wetnessIntensity);

        // 潮湿粗糙度（与已算的 roughness 取 min，两效果叠加时取更光滑者）
        roughness = saturate(min(roughness, lerp(roughness, wSample, wetnessRoughness * noMetallicPermeability)));
    }
}


void ApplyWetness_Scene(half permeability, float3 positionWS, half3 normalWS,
    inout half finalRainMask, inout half3 baseColor, inout half roughness, inout half shininess, inout half specularIntensity)
{
    ApplyWetness(permeability, positionWS.xz, positionWS, normalWS, finalRainMask, baseColor, roughness, shininess, specularIntensity,
        _Global_Scene_Wetness_Tiling, _Global_Scene_Wetness_Intensity, _Global_Scene_Wetness_Offset,
        _Global_Scene_Wetness_Contrast, _Global_Scene_Wetness_DarkenIntensity, _Global_Scene_Wetness_EnvRoughness,
        _Global_Scene_Wetness_Shininess, _Global_Scene_Wetness_SpecularIntensity, _Global_Scene_Wetness_PermeabilityOffset,
        0, 1, 0);
}

void ApplyWetness_Char(float permeability, float metallic, half2 uv, float3 normalWS, half rainRoughness, half wetnessRoughness, half rainMask, inout half3 baseColor, inout half roughness, half isSkin, half useTex2)
{
    baseColor = ApplyMatCap(baseColor, normalWS, rainMask);
    ApplyWetness(permeability, uv, metallic, rainMask, baseColor, roughness, _Global_Char_Wetness_Tiling, _Global_Char_Wetness_Intensity,
        _Global_Char_Wetness_Contrast, _Global_Char_Wetness_DarkenIntensity, rainRoughness, wetnessRoughness, isSkin, useTex2);
}

/// <summary>
/// 计算场景潮湿区 (积水区(puddleMask > 0.85)强制 roughness = 0 模拟水面镜面效果)
/// </summary>
void ApplyWetness_ScenePuddle(half permeability, float3 positionWS, half3 normalWS,
    half dropMask, half dripMask, half puddleMask, half flowingWallMask, inout half finalRainMask,
    inout half3 baseColor, inout half roughness, inout half shininess, inout half specularIntensity)
{
    if (_Global_Scene_RainDrop_EnableDrops != 0)
        roughness = lerp(roughness, _Global_Scene_RainDrop_Roughness, dropMask);
    if (_Global_Scene_RainDrip_EnableDrips != 0)
        roughness = lerp(roughness, _Global_Scene_RainDrip_Roughness, dripMask);
    if (_Global_Scene_EnablePuddle != 0)
        roughness = lerp(roughness, _Global_Scene_Puddle_Roughness, puddleMask);
    if (_Global_Rain_Scene_EnableFlowingWalls != 0)
        roughness = lerp(roughness, _Global_Scene_RainFlowingWall_Roughness, flowingWallMask);

    ApplyWetness_Scene(permeability, positionWS, normalWS, finalRainMask, baseColor, roughness, shininess, specularIntensity);
}

/// <summary>
/// 计算水坑区域
/// @param puddleMask [out] 输出的水坑遮罩, 1 = 完全是水坑, 0 = 无水坑
/// </summary>
void RainPuddles(float3 positionWS, half3 geometryNormalWS,
                 out half puddleMask)
{
    half2 puddleUV = positionWS.xz * _Global_Scene_Puddle_Tiling + _Global_Scene_Puddle_Offset.xy;
    half4 puddleSample = SAMPLE_TEXTURE2D(_PuddleMask, sampler_PuddleMask, puddleUV);

    half puddleNoise = saturate(puddleSample.r - _Global_Scene_Puddle_Size);
    half puddleContrast = saturate(puddleNoise * 5.0);
    half puddlePower = pow(puddleContrast, 6.0);

    // 防止垂直面和斜面出现积水坑
    half flatMask = 1.0;
    if (_Global_Scene_Puddle_EnableSlope != 0)
    {
        flatMask = saturate((geometryNormalWS.y - _Global_Scene_Puddle_FlatThreshold) * _Global_Scene_Puddle_FlatSharpness);
    }
    puddleMask = (1.0 - puddlePower) * flatMask;
}

/// <summary>
/// 计算积水坑风纹法线(通过对两种不同流速方向的法线贴图进行叠加获得)
/// </summary>
half3 PuddleWind(float3 positionWS)
{
    half2 puddleNormUV = positionWS.xz * _Global_Scene_Puddle_WindTiling;
    half2 windUV1 = puddleNormUV * half2(1.8, 1.3) + _Time.y * _Global_Scene_Puddle_WindSpeed * half2(0.4, 0.02);
    half2 windUV2 = puddleNormUV * half2(0.7, 1.7) + _Time.y * _Global_Scene_Puddle_WindSpeed * half2(-0.1, 0.4);

    half4 windSample1 = SAMPLE_TEXTURE2D(_PuddleWindMap, sampler_PuddleWindMap, windUV1);
    half4 windSample2 = SAMPLE_TEXTURE2D(_PuddleWindMap, sampler_PuddleWindMap, windUV2);

    half3 n1 = UnpackNormal(windSample1);
    half3 n2 = UnpackNormal(windSample2);
    half3 windNormalTS = WhiteoutBlendTS(n1, n2);

    windNormalTS.xy *= _Global_Scene_Puddle_WindStrength;
    windNormalTS = PackNormal(windNormalTS.xy);
    return windNormalTS;
}

/// <summary>
/// 计算积水坑涟漪法线(多层环状波纹叠加 模拟雨滴落水产生的同心圆涟漪)
/// 强度 < 0.01 时提前退出(性能优化)
/// </summary>
float3 PuddleRipple(float3 positionWS)
{
    if (_Global_Scene_Puddle_RippleLayer < 0.01)
        return FLAT_NORMAL;

    float2 rippleUV = positionWS.xz * _Global_Scene_Puddle_RippleTiling;
    float2 rippleAccumRG = 0;

    int rippleLayerCount = _Global_Scene_Puddle_RippleLayer;
    [loop]
    for (int i = 0; i < rippleLayerCount; i++)
    {
        float seed = frac(i * 0.73234 + 0.51749);
        float2 offset = half2(frac(seed * 1.3759), frac(seed * 2.1497)) * 2.0 - 1.0;
        float2 multiplier = lerp(0.15, 0.45, frac(seed * 3.8271)).xx;
        float layerWeight = (half)i / (half)rippleLayerCount;

        float rippleTme = (float)_Time.y;
        float2 drift = float2(
            sin(rippleTme * 0.07 + i * 2.094 + offset.x * 0.5) * 0.25,
            cos(rippleTme * 0.05 + i * 1.374 + offset.y * 0.5) * 0.25
        );

        float2 uv = (rippleUV + offset + drift) * multiplier;
        float4 sample = SAMPLE_TEXTURE2D(_PuddleRippleMap, sampler_PuddleRippleMap, uv);
        float rippleWeight = saturate((_Global_Scene_Puddle_RippleLayer - layerWeight) * 4);

        float phase = frac((sample.a + rippleTme) * _Global_Scene_Puddle_RippleSpeed);
        float phase2 = phase - 1;
        float weight = saturate(rippleWeight + 0.2 - phase) * sample.b;
        float ring = sin(clamp((phase2 + sample.b) * 16, 0, 3) * RAIN_PI);
        ring *= weight;

        rippleAccumRG += UnpackNormalRG(sample) * ring * _Global_Scene_Puddle_RippleIntensity;
    }

    float3 rippleNormalTS;
    rippleNormalTS.xy = rippleAccumRG;
    rippleNormalTS = PackNormal(rippleNormalTS.xy);
    return rippleNormalTS;
}

/// <summary>
/// 计算积滴落雨滴法线与遮罩(RG→法线 B→下落动画 A→遮罩(渗透率控制强度))
/// </summary>
void RainDrops(float3 positionWS, float3 normalWS, half permeability, float2 uv, half useUV,
               half tiling, half intensity, float speed, half normalYOffset, half edgeroughness, half permeabilityOffset, half dropNormalIntensity,
               out float3 normalTS, out float dropMask, out float staticDropMask)
{
    float4 rainSample;
    if (useUV != 0)
        rainSample = SAMPLE_TEXTURE2D(_RainDropMap, sampler_RainDropMap, uv * tiling);
    else
        rainSample = SampleTriplanar(_RainDropMap, sampler_RainDropMap, positionWS, normalWS, tiling, 64);
    half sideMask = saturate(normalWS.y + normalYOffset);
    sideMask = saturate((sideMask - 0.5) * edgeroughness + 0.5);
    float dropTime = _Time.y * speed;
    float dropPhase = frac(rainSample.b - dropTime);
    float dropMaskSigned = rainSample.a * 2.0 - 1.0;
    float posPart = saturate(dropMaskSigned);
    float negPart = saturate(-dropMaskSigned);
    dropMask = (posPart * dropPhase + negPart) * intensity * sideMask;
    staticDropMask = (posPart + negPart) * intensity * sideMask;
    float adjustedPermeability = saturate(permeability + permeabilityOffset);
    float permeabilityFactor = 1.0 - adjustedPermeability;
    dropMask *= permeabilityFactor;
    staticDropMask *= permeabilityFactor;
    normalTS.xy = UnpackNormalRG(rainSample) * dropMask * dropNormalIntensity;
    normalTS = PackNormal(normalTS.xy);
}

/// <summary>
/// 调用场景计算积滴落雨滴法线与遮罩
/// </summary>
void RainDrops_Scene(float3 positionWS, half3 geometryNormalWS, half permeability, out half3 normalTS, out half dropMask, out half staticDropMask)
{
    RainDrops(positionWS, geometryNormalWS, permeability, 0, 0, _Global_Scene_RainDrop_Tiling, _Global_Scene_RainDrop_Intensity,
        _Global_Scene_RainDrop_Speed, _Global_Scene_RainDrop_NormalYOffset, _Global_Scene_RainDrop_EdgeRoughness,
        _Global_Scene_RainDrop_PermeabilityOffset, _Global_Scene_RainDrop_NormalIntensity, normalTS, dropMask, staticDropMask);
}

/// <summary>
/// 调用角色计算积滴落雨滴法线与遮罩
/// </summary>
void RainDrops_Char(float3 positionWS, float3 geometryNormalWS, half permeability, half2 uv, out float3 normalTS, out half dropMask, out half staticDropMask)
{
    RainDrops(positionWS, geometryNormalWS, permeability, uv, 1, _Global_Char_RainDrop_Tiling, _Global_Char_RainDrop_Intensity,
        _Global_Char_RainDrop_Speed, _Global_Char_RainDrop_NormalYOffset, _Global_Char_RainDrop_EdgeSmoothness,
        _Global_Char_RainDrop_PermeabilityOffset, _Global_Char_RainDrop_NormalIntensity, normalTS, dropMask, staticDropMask);
}

/// <summary>
/// 计算积滑落雨痕法线与遮罩(RG→法线 B→雨痕形状 A→相位偏移)
/// </summary>
void RainDrips(float3 positionWS, float3 normalWS, half permeability, int triplanarSpace,
               float3 bakedPosOS, float3 bakedNormalOS,
               half tiling, half intensity, half speed, half normalYOffset, half edgeroughness,
               half sharpness, half density, half permeabilityOffset, half dripNormalIntensity,
               out float3 normalTS, out float dripMask, out float staticDripMask)
{
    float3 triplanarPos = positionWS;
    // sampleNormal 用于三面映射 blend 权重与 sideMask，需与取样坐标处于同一空间
    float3 sampleNormal = normalWS;
    if (triplanarSpace == 1)
    {
        // 世界轴对齐 + 角色根节点锚定：Y 仍是世界向下(雨竖直流)，减平移消除移动游动
        float3 anchor = float3(unity_ObjectToWorld._m03, unity_ObjectToWorld._m13, unity_ObjectToWorld._m23);
        triplanarPos = positionWS - anchor;
    }
    else if (triplanarSpace == 2)
    {
        // 烘焙 rest-pose 物体空间：坐标与法线都用预烘焙数据(不受蒙皮影响)
        // 雨痕牢牢粘在模型表面、随动画一起动、方向稳定
        // 该模型 rest-pose 物体空间为 Z-up(DCC 惯例)，而雨痕流动/sideMask 逻辑按 Y-up 设计，
        // 因此交换 Y、Z 分量，把模型的竖直轴(Z)对齐到函数使用的 Y 轴
        triplanarPos = bakedPosOS.xzy;
        sampleNormal = normalize(bakedNormalOS.xzy);
    }

    float sideMask = saturate((1.0 - abs(normalWS.y) - normalYOffset) * edgeroughness);
    int layerCount = density;
    float adjustedPermeability = saturate(permeability + permeabilityOffset);
    float permeabilityFactor = 1.0 - adjustedPermeability;
    float effectiveSpeed = speed * permeabilityFactor;
    float3 normalAccum = 0;
    float maxDripMask = 0;
    float maxStaticDripMask = 0;
    [loop]
    for (int i = 0; i < layerCount; i++)
    {
        float seed = frac(i * 0.61803 + 0.41367);
        float2 uvOffset = half2(frac(seed * 1.5731), frac(seed * 2.8473)) * 2.0 - 1.0;
        float timeShift = seed * 2.0;
        float maskPhase = frac(seed * 3.7149);
        float3 samplePos = triplanarPos + float3(uvOffset * 0.3, uvOffset.x * 0.15);
        float4 dripSample = SampleTriplanar(_RainDripMap, sampler_RainDripMap, samplePos, sampleNormal, tiling, sharpness);
        float dripTime = dripSample.a + timeShift;
        float2 maskUV = (samplePos).yx * tiling + ((_Time.y * effectiveSpeed + dripTime)).xx;
        maskUV += maskPhase * 0.5;
        float maskValue = SAMPLE_TEXTURE2D(_RainDripMask, sampler_RainDripMask, maskUV).r;
        float layerIntensity = dripSample.b * maskValue * intensity * sideMask;
        maxDripMask = max(maxDripMask, layerIntensity);
        maxStaticDripMask = max(maxStaticDripMask, dripSample.b * intensity * sideMask);
        float2 layerNormal = UnpackNormalRG(dripSample) * layerIntensity;
        normalAccum += float3(layerNormal, layerIntensity);
    }
    dripMask = maxDripMask;
    staticDripMask = maxStaticDripMask;
    half invTotalWeight = 1.0 / max(normalAccum.z, 1e-6);
    normalTS.xy = normalAccum.xy * invTotalWeight * permeabilityFactor * dripNormalIntensity;
    normalTS = PackNormal(normalTS.xy);
}

/// <summary>
/// 调用场景计算积滑落雨痕法线与遮罩
/// </summary>
void RainDrips_Scene(float3 positionWS, half3 normalWS, half permeability, int triplanarSpace, out half3 normalTS, out half dripMask, out half staticDripMask)
{
    // 场景无烘焙数据，baked 参数传占位值(triplanarSpace 不会取 2)
    RainDrips(positionWS, normalWS, permeability, triplanarSpace, float3(0,0,0), float3(0,1,0),
        _Global_Scene_RainDrip_Tiling, _Global_Scene_RainDrip_Intensity,
        _Global_Scene_RainDrip_Speed, _Global_Scene_RainDrip_NormalYOffset, _Global_Scene_RainDrip_EdgeRoughness,
        64, _Global_Scene_RainDrip_Layer, _Global_Scene_RainDrip_PermeabilityOffset,
        _Global_Scene_RainDrip_NormalIntensity,normalTS, dripMask, staticDripMask);
}

/// <summary>
/// 调用角色计算积滑落雨痕法线与遮罩
/// @param bakedPosOS / bakedNormalOS  烘焙的 rest-pose 物体空间坐标/法线(triplanarSpace==2 时使用)
/// </summary>
void RainDrips_Char(float3 positionWS, half3 normalWS, half permeability, int triplanarSpace,
                    float3 bakedPosOS, float3 bakedNormalOS, out half3 normalTS, out half dripMask, out half staticDripMask)
{
    RainDrips(positionWS, normalWS, permeability, triplanarSpace, bakedPosOS, bakedNormalOS,
        _Global_Char_RainDrip_Tiling, _Global_Char_RainDrip_Intensity,
        _Global_Char_RainDrip_Speed, _Global_Char_RainDrip_NormalYOffset, _Global_Char_RainDrip_EdgeRoughness,
        16, _Global_Char_RainDrip_Layer, _Global_Char_RainDrip_PermeabilityOffset,
        _Global_Char_RainDrip_NormalIntensity,normalTS, dripMask, staticDripMask);
}


/// <summary>
/// 计算墙壁流淌的雨水法线与遮罩(RG→法线 B→噪波 A→扰动)
/// </summary>
void RainFlowingWall(float3 positionWS, float3 normalWS,
               half tiling, half speed, half intensity, half normalIntensity,
               half maskStrength, half triplanarSharpness, half topBottomContrast,
               out float3 flowingWallNormalTS, out float flowingWallMask)
{
    float sideMask = 1.0 - abs(normalWS.y);
    sideMask = saturate(pow(max(sideMask, 0.0) * maskStrength, max(topBottomContrast, 0.01)));

    float3 normalScroll = float3(-0.015, 0.1, 0) * speed;
    float3 noiseScroll  = float3(0.01, 0.2, 0) * speed;

    // Noise B：主层 + 细节层
    float3 noisePosBase = positionWS + noiseScroll * _Time.y;
    float4 noiseSampleBase = SampleTriplanar(_RainFlowingWallMap, sampler_RainFlowingWallMap, noisePosBase, normalWS, tiling, triplanarSharpness);
    float baseNoise = noiseSampleBase.b;
    float uvJitterBase = noiseSampleBase.a * 0.03;

    float3 noisePosDetail = positionWS + noiseScroll * (_Time.y * 1.5);
    float4 noiseSampleDetail = SampleTriplanar(_RainFlowingWallMap, sampler_RainFlowingWallMap, noisePosDetail, normalWS, tiling / 1.5, triplanarSharpness);
    float detailNoise = noiseSampleDetail.b;
    float uvJitterDetail = noiseSampleDetail.a * 0.04;

    float noiseModulation = saturate(baseNoise * detailNoise + 0.2);

    // Normal RG：主层 + 细节层(UV 被 A 通道扰动)
    float3 normalPosBase = (positionWS + normalScroll * _Time.y) + uvJitterBase;
    float4 normalBase = SampleTriplanar(_RainFlowingWallMap, sampler_RainFlowingWallMap, normalPosBase, normalWS, tiling, triplanarSharpness);
    normalBase.xy = UnpackNormalRG(normalBase);
    float3 n1 = PackNormal(normalBase.xy);

    float3 normalPosDetail = (positionWS + normalScroll * (_Time.y * 1.5)) + uvJitterDetail;
    float4 normalDetail = SampleTriplanar(_RainFlowingWallMap, sampler_RainFlowingWallMap, normalPosDetail, normalWS, tiling / 1.5, triplanarSharpness);
    normalDetail.xy = UnpackNormalRG(normalDetail);
    float3 n2 = PackNormal(normalDetail.xy);

    float3 blendedNormal = WhiteoutBlendTS(n1, n2);

    // 遮罩合成 + 法线打包
    flowingWallMask = saturate(sideMask * intensity);
    flowingWallNormalTS.xy = blendedNormal.xy * normalIntensity * noiseModulation;
    flowingWallNormalTS = PackNormal(flowingWallNormalTS.xy);
}

/// <summary>
/// 调用场景计算墙壁流淌的雨水法线与遮罩
/// </summary>
void RainFlowingWalls_Scene(float3 positionWS, float3 normalWS, out float3 flowingWallNormalTS, out float flowingWallMask)
{
    RainFlowingWall(positionWS, normalWS, _Global_Scene_RainFlowingWall_Tiling, _Global_Scene_RainFlowingWall_Speed, _Global_Scene_RainFlowingWall_Intensity,
      _Global_Scene_RainFlowingWall_NormalIntensity, _Global_Scene_RainFlowingWall_MaskStrength,  64, _Global_Scene_RainFlowingWall_TopBottomContrast,
      flowingWallNormalTS, flowingWallMask);
}

/// <summary>
/// 混合积水风纹 涟漪法线
/// </summary>
void BlendPuddleEffects(half puddleMask,half3 windNormalTS, half3 rippleNormalTS,
                        out half3 puddleDetailNormalTS)
{
    puddleDetailNormalTS = FLAT_NORMAL;

    if (_Global_Scene_EnablePuddleWind != 0)
    {
        half3 n1 = puddleDetailNormalTS + FLAT_NORMAL;
        half3 n2 = windNormalTS * half3(-1, -1, 1);
        puddleDetailNormalTS = n1 * dot(n1, n2) / n1.z - n2;
    }

    if (_Global_Scene_EnablePuddleRipple != 0)
    {
        half3 n1 = puddleDetailNormalTS + FLAT_NORMAL;
        half3 n2 = rippleNormalTS * half3(-1, -1, 1);
        puddleDetailNormalTS = n1 * dot(n1, n2) / n1.z - n2;
    }
}

/// <summary>
/// 混合雨滴/雨痕/墙壁流淌雨水 法线与遮罩
/// </summary>
void BlendRainEffects(
    half3 dropNormalTS, half dropMask, half staticDropMask,
    half3 dripNormalTS, half dripMask, half staticDripMask,
    half enableDrops, half enableDrips,
    half3 leakNormalTS, half flowingWallMask, half enableFlowingWall,
    out half3 dropDripNormalTS,
    out half staticMask, out half dropDripMask, out half finalRainMask)
{
    // Leak 模式下 caller 会跳过 drops/drips 计算，直接走 leak 分支
    dropDripNormalTS = FLAT_NORMAL;

    if (enableDrops != 0)
        dropDripNormalTS = dropNormalTS;

    if (enableDrips != 0)
    {
        // 融合混合: 水滴汇集成水流
        half dripWeight = saturate((1 - dropMask));
        if (dripWeight > 0.001)
            dropDripNormalTS = normalize(lerp(dropDripNormalTS, dripNormalTS, dripWeight));
    }

    // flowingWall法线: flowingWallMask 混合 drop drip flowingWall时 flowingWall 优先级更高
    if (enableFlowingWall != 0)
        dropDripNormalTS = lerp(dropDripNormalTS, leakNormalTS, flowingWallMask);

    dropDripMask = 0;
    staticMask = 0;
    if (enableDrops != 0 || enableDrips != 0)
    {
        staticMask = saturate(staticDropMask + staticDripMask);
        dropDripMask = saturate(dropMask + dripMask);
    }

    finalRainMask = dropDripMask;
    if (enableFlowingWall != 0)
    {
        finalRainMask = lerp(dropDripMask, flowingWallMask, flowingWallMask);
    }
}

/// <summary>
/// 场景雨水效果主入口
/// 计算雨滴+水流+积水（风纹+涟漪）法线，转换到世界空间后与法线贴图混合
/// @param puddleMask [out] 积水遮罩 (用于 ApplyWetness_ScenePuddle)
/// </summary>
void Rain_Scene(float3 positionWS, float3 geometryNormalWS, float pa, float3 mapNormalWS, float3x3 TBN, out float3 finalNormalWS, out float dropMask,
    out float dripMask, out float puddleMask, out float flowingWallMask, out float finalRainMask, out float2 ssprDistortion)
{
    float useFlowingWalls = _Global_Rain_Scene_EnableFlowingWalls != 0;

    float3 dropNormalTS = FLAT_NORMAL, dripNormalTS = FLAT_NORMAL;
    float staticDropMask = 0, staticDripMask = 0, staticMask = 0; dropMask = 0, dripMask = 0, flowingWallMask = 0, puddleMask = 0;
    
    float3 flowingWallNormalTS = FLAT_NORMAL;
    float enableDrops = 0;
    float enableDrips = 0;
    float3 dropDripNormalTS = FLAT_NORMAL;
    float3 puddleDetailNormalTS = FLAT_NORMAL;
    float dropDripMask = 0;
    
    if (_Global_Scene_EnablePuddle != 0)
        RainPuddles(positionWS, geometryNormalWS, puddleMask);

    half3 windNormalTS = FLAT_NORMAL;
    if (_Global_Scene_EnablePuddleWind != 0)
        windNormalTS = PuddleWind(positionWS);

    half3 rippleNormalTS = FLAT_NORMAL;
    if (_Global_Scene_EnablePuddleRipple != 0)
        rippleNormalTS = PuddleRipple(positionWS);

    if (useFlowingWalls)
    {
        if (_Global_Scene_RainDrop_EnableDrops != 0)
        {
            RainDrops_Scene(positionWS, geometryNormalWS, pa, dropNormalTS, dropMask, staticDropMask);
            enableDrops = 1;
        }
        if (_Global_Scene_RainDrip_EnableDrips != 0)
        {
            RainDrips_Scene(positionWS, geometryNormalWS, pa, 0, dripNormalTS, dripMask, staticDripMask);
            enableDrips = 1;
        }

        RainFlowingWalls_Scene(positionWS, geometryNormalWS, flowingWallNormalTS, flowingWallMask);
        
        BlendPuddleEffects(puddleMask, windNormalTS, rippleNormalTS, puddleDetailNormalTS);

        BlendRainEffects(dropNormalTS, dropMask, staticDropMask,
                         dripNormalTS, dripMask, staticDripMask,
                         enableDrops, enableDrips,
                         flowingWallNormalTS, flowingWallMask, useFlowingWalls,
                         dropDripNormalTS,
                         staticMask, dropDripMask, finalRainMask);

        if (_Global_Scene_EnablePuddle != 0)
        {
            finalRainMask = lerp(finalRainMask, puddleMask, puddleMask);
        }
    }
    else
    {
        if (_Global_Scene_RainDrop_EnableDrops != 0)
        {
            RainDrops_Scene(positionWS, geometryNormalWS, pa, dropNormalTS, dropMask, staticDropMask);
            enableDrops = 1;
        }
        if (_Global_Scene_RainDrip_EnableDrips != 0)
        {
            RainDrips_Scene(positionWS, geometryNormalWS, pa, 0, dripNormalTS, dripMask, staticDripMask);
            enableDrips = 1;
        }
        
        BlendPuddleEffects(puddleMask, windNormalTS, rippleNormalTS, puddleDetailNormalTS);

        BlendRainEffects(dropNormalTS, dropMask, staticDropMask,
                         dripNormalTS, dripMask, staticDripMask,
                         enableDrops, enableDrips,
                         flowingWallNormalTS, flowingWallMask, useFlowingWalls,
                         dropDripNormalTS,
                         staticMask, dropDripMask, finalRainMask);

        if (_Global_Scene_EnablePuddle != 0)
        {
            finalRainMask = lerp(finalRainMask, puddleMask, puddleMask);
        }
    }

    half puddleBlend = smoothstep(0.9, 1.0, puddleMask);
    float3 rainNormalWS = normalize(mul(dropDripNormalTS, TBN));
    float3 puddleNormalWS = normalize(mul(puddleDetailNormalTS, TBN));

    float rainBlend = (enableDrops != 0 || enableDrips != 0) ? dropDripMask : 0;
    if (useFlowingWalls)
        rainBlend = lerp(dropDripMask, flowingWallMask, flowingWallMask);

    float3 baseRainNormalWS = WhiteoutBlendWS(mapNormalWS, rainNormalWS, geometryNormalWS, rainBlend);
    half puddleNormalFactor = _Global_Scene_Puddle_NormalStrength * puddleBlend;
    half3 puddleBlendedNormal = lerp(mapNormalWS, puddleNormalWS, puddleNormalFactor);

    half puddleLerp = _Global_Scene_EnablePuddle != 0 ? puddleBlend : 0;
    finalNormalWS = normalize(lerp(baseRainNormalWS, puddleBlendedNormal, smoothstep(0.9, 1.0, puddleLerp)));

    // SSPR UV 扰动：涟漪+风纹法线的 xy 分量，强度由积水遮罩控制
    ssprDistortion = puddleDetailNormalTS.xy * saturate(puddleBlend * 0.2);
}

/// <summary>
/// 角色雨水效果入口
/// @param rainMode 1=衣物（雨滴+水流） 2=身体（仅水流） 3=头发（跳过）
/// </summary>
void Rain_Character(float3 positionWS, half3 geometryNormalWS, half pa, half2 rainUV, int rainMode,
          half3 mapNormalWS, half3x3 TBN, half flipXY, int triplanarSpace,
          float3 bakedPosOS, float3 bakedNormalOS,
          out half3 finalNormalWS, out half finalRainMask)
{
    if (rainMode >= 3)
    {
        finalNormalWS = mapNormalWS;
        finalRainMask = 0;
        return;
    }

    half3 dropNormalTS = FLAT_NORMAL, dripNormalTS = FLAT_NORMAL;
    half dropMask = 0, staticDropMask = 0, dripMask = 0, staticDripMask = 0;

    if (_Global_Char_RainDrop_EnableDrops != 0 && rainMode < 2)
        RainDrops_Char(positionWS, geometryNormalWS, pa, rainUV, dropNormalTS, dropMask, staticDropMask);

    if (_Global_Char_RainDrip_EnableDrips != 0 && rainMode < 3)
        RainDrips_Char(positionWS, geometryNormalWS, pa, triplanarSpace, bakedPosOS, bakedNormalOS, dripNormalTS, dripMask, staticDripMask);

    if (flipXY != 0)
        dripNormalTS.xy *= -1.0;

    half3 dropDripNormalTS;
    half dropDripMask;
    half animMask;
    BlendRainEffects(dropNormalTS, dropMask, staticDropMask,
                     dripNormalTS, dripMask, staticDripMask,
                     _Global_Char_RainDrop_EnableDrops, _Global_Char_RainDrip_EnableDrips,
                     half3(0,0,1), 0, 0,
                     dropDripNormalTS,
                     dropDripMask, animMask, finalRainMask);

    float3 rainNormalWS = normalize(mul(dropDripNormalTS, TBN));
    half rainBlend = (_Global_Char_RainDrop_EnableDrops != 0 || _Global_Char_RainDrip_EnableDrips != 0)
        ? animMask : 0;
    finalNormalWS = normalize(lerp(mapNormalWS, rainNormalWS, rainBlend));
}

#endif
