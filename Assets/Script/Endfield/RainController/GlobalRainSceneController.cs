using System.Collections;
using System.Collections.Generic;
using UnityEngine;

[ExecuteAlways]
public class GlobalRainSceneController : MonoBehaviour
{
    private static class ShaderIDs
    {
        public static readonly int _RainDropMap = Shader.PropertyToID("_RainDropMap");
        public static readonly int _RainDripMap = Shader.PropertyToID("_RainDripMap");
        public static readonly int _RainDripMask = Shader.PropertyToID("_RainDripMask");
        public static readonly int _PuddleMask = Shader.PropertyToID("_PuddleMask");
        public static readonly int _PuddleWindMap = Shader.PropertyToID("_PuddleWindMap");
        public static readonly int _PuddleRippleMap = Shader.PropertyToID("_PuddleRippleMap");
        public static readonly int _RainFlowingWallMap = Shader.PropertyToID("_RainFlowingWallMap");
        public static readonly int _WetnessMap = Shader.PropertyToID("_WetnessMap");
        
        
        public static readonly int _Global_Scene_RainDrop_EnableDrops = Shader.PropertyToID("_Global_Scene_RainDrop_EnableDrops");
        public static readonly int _Global_Scene_RainDrop_Tiling = Shader.PropertyToID("_Global_Scene_RainDrop_Tiling");
        public static readonly int _Global_Scene_RainDrop_Intensity = Shader.PropertyToID("_Global_Scene_RainDrop_Intensity");
        public static readonly int _Global_Scene_RainDrop_Speed = Shader.PropertyToID("_Global_Scene_RainDrop_Speed");
        public static readonly int _Global_Scene_RainDrop_EdgeRoughness = Shader.PropertyToID("_Global_Scene_RainDrop_EdgeRoughness");
        public static readonly int _Global_Scene_RainDrop_NormalIntensity = Shader.PropertyToID("_Global_Scene_RainDrop_NormalIntensity");
        public static readonly int _Global_Scene_RainDrop_NormalYOffset = Shader.PropertyToID("_Global_Scene_RainDrop_NormalYOffset");
        public static readonly int _Global_Scene_RainDrop_PermeabilityOffset = Shader.PropertyToID("_Global_Scene_RainDrop_PermeabilityOffset");
        public static readonly int _Global_Scene_RainDrop_Roughness = Shader.PropertyToID("_Global_Scene_RainDrop_Roughness");
        
        public static readonly int _Global_Scene_RainDrip_EnableDrips = Shader.PropertyToID("_Global_Scene_RainDrip_EnableDrips");
        public static readonly int _Global_Scene_RainDrip_Tiling = Shader.PropertyToID("_Global_Scene_RainDrip_Tiling");
        public static readonly int _Global_Scene_RainDrip_Intensity = Shader.PropertyToID("_Global_Scene_RainDrip_Intensity");
        public static readonly int _Global_Scene_RainDrip_Layer = Shader.PropertyToID("_Global_Scene_RainDrip_Layer");
        public static readonly int _Global_Scene_RainDrip_Speed = Shader.PropertyToID("_Global_Scene_RainDrip_Speed");
        public static readonly int _Global_Scene_RainDrip_NormalIntensity = Shader.PropertyToID("_Global_Scene_RainDrip_NormalIntensity");
        public static readonly int _Global_Scene_RainDrip_NormalYOffset = Shader.PropertyToID("_Global_Scene_RainDrip_NormalYOffset");
        public static readonly int _Global_Scene_RainDrip_EdgeRoughness = Shader.PropertyToID("_Global_Scene_RainDrip_EdgeRoughness");
        public static readonly int _Global_Scene_RainDrip_PermeabilityOffset = Shader.PropertyToID("_Global_Scene_RainDrip_PermeabilityOffset");
        public static readonly int _Global_Scene_RainDrip_Roughness = Shader.PropertyToID("_Global_Scene_RainDrip_Roughness");
        
        public static readonly int _Global_Scene_EnablePuddle = Shader.PropertyToID("_Global_Scene_EnablePuddle");
        public static readonly int _Global_Scene_Puddle_Tiling = Shader.PropertyToID("_Global_Scene_Puddle_Tiling");
        public static readonly int _Global_Scene_Puddle_Offset = Shader.PropertyToID("_Global_Scene_Puddle_Offset");
        public static readonly int _Global_Scene_Puddle_Size = Shader.PropertyToID("_Global_Scene_Puddle_Size");
        public static readonly int _Global_Scene_Puddle_NormalStrength = Shader.PropertyToID("_Global_Scene_Puddle_NormalStrength");
        public static readonly int _Global_Scene_Puddle_EnableSlope = Shader.PropertyToID("_Global_Scene_Puddle_EnableSlope");
        public static readonly int _Global_Scene_Puddle_FlatThreshold = Shader.PropertyToID("_Global_Scene_Puddle_FlatThreshold");
        public static readonly int _Global_Scene_Puddle_FlatSharpness = Shader.PropertyToID("_Global_Scene_Puddle_FlatSharpness");
        public static readonly int _Global_Scene_Puddle_Roughness = Shader.PropertyToID("_Global_Scene_Puddle_Roughness");
        
        public static readonly int _Global_Scene_EnablePuddleWind = Shader.PropertyToID("_Global_Scene_EnablePuddleWind");
        public static readonly int _Global_Scene_Puddle_WindTiling = Shader.PropertyToID("_Global_Scene_Puddle_WindTiling");
        public static readonly int _Global_Scene_Puddle_WindSpeed = Shader.PropertyToID("_Global_Scene_Puddle_WindSpeed");
        public static readonly int _Global_Scene_Puddle_WindStrength = Shader.PropertyToID("_Global_Scene_Puddle_WindStrength");
        
        public static readonly int _Global_Scene_EnablePuddleRipple = Shader.PropertyToID("_Global_Scene_EnablePuddleRipple");
        public static readonly int _Global_Scene_Puddle_RippleTiling = Shader.PropertyToID("_Global_Scene_Puddle_RippleTiling");
        public static readonly int _Global_Scene_Puddle_RippleLayer = Shader.PropertyToID("_Global_Scene_Puddle_RippleLayer");
        public static readonly int _Global_Scene_Puddle_RippleSpeed = Shader.PropertyToID("_Global_Scene_Puddle_RippleSpeed");
        public static readonly int _Global_Scene_Puddle_RippleIntensity = Shader.PropertyToID("_Global_Scene_Puddle_RippleIntensity");
        
        
        public static readonly int _Global_Rain_Scene_EnableFlowingWalls = Shader.PropertyToID("_Global_Rain_Scene_EnableFlowingWalls");
        public static readonly int _Global_Scene_RainFlowingWall_Tiling = Shader.PropertyToID("_Global_Scene_RainFlowingWall_Tiling");
        public static readonly int _Global_Scene_RainFlowingWall_Intensity = Shader.PropertyToID("_Global_Scene_RainFlowingWall_Intensity");
        public static readonly int _Global_Scene_RainFlowingWall_Speed = Shader.PropertyToID("_Global_Scene_RainFlowingWall_Speed");
        public static readonly int _Global_Scene_RainFlowingWall_NormalIntensity = Shader.PropertyToID("_Global_Scene_RainFlowingWall_NormalIntensity");
        public static readonly int _Global_Scene_RainFlowingWall_MaskStrength = Shader.PropertyToID("_Global_Scene_RainFlowingWall_MaskStrength");
        public static readonly int _Global_Scene_RainFlowingWall_Roughness = Shader.PropertyToID("_Global_Scene_RainFlowingWall_Roughness");
        public static readonly int _Global_Scene_RainFlowingWall_TopBottomContrast = Shader.PropertyToID("_Global_Scene_RainFlowingWall_TopBottomContrast");
        
        public static readonly int _Global_Scene_Wetness_EnableWetness = Shader.PropertyToID("_Global_Scene_Wetness_EnableWetness");
        public static readonly int _Global_Scene_Wetness_Tiling = Shader.PropertyToID("_Global_Scene_Wetness_Tiling");
        public static readonly int _Global_Scene_Wetness_Intensity = Shader.PropertyToID("_Global_Scene_Wetness_Intensity");
        public static readonly int _Global_Scene_Wetness_Offset = Shader.PropertyToID("_Global_Scene_Wetness_Offset");
        public static readonly int _Global_Scene_Wetness_Contrast = Shader.PropertyToID("_Global_Scene_Wetness_Contrast");
        public static readonly int _Global_Scene_Wetness_DarkenIntensity = Shader.PropertyToID("_Global_Scene_Wetness_DarkenIntensity");
        public static readonly int _Global_Scene_Wetness_PermeabilityOffset = Shader.PropertyToID("_Global_Scene_Wetness_PermeabilityOffset");
        public static readonly int _Global_Scene_Wetness_Shininess = Shader.PropertyToID("_Global_Scene_Wetness_Shininess");
        public static readonly int _Global_Scene_Wetness_EnvRoughness = Shader.PropertyToID("_Global_Scene_Wetness_EnvRoughness");
        public static readonly int _Global_Scene_Wetness_SpecularIntensity = Shader.PropertyToID("_Global_Scene_Wetness_SpecularIntensity");
    }

    [Header("雨天相关贴图")]
    public Texture2D rianDropsMap;
    public Texture2D rianDripsMap;
    public Texture2D rianDripsMask;
    public Texture2D puddleMask;
    public Texture2D puddleWindMap;
    public Texture2D puddleRippleMap;
    public Texture2D rainFlowingWallMap;
    public Texture2D wetnessMap;
    
    [Header("潮湿区域设置")]
    [Tooltip("启用 场景潮湿")] public bool enableWetness = true;
    [Tooltip("潮湿密度")] [Range(0.01f, 10f)] public float wetnessTiling = 1.0f;
    [Tooltip("潮湿强度")] [Range(0f, 1f)] public float wetnessIntensity = 1.0f;
    [Tooltip("潮湿偏移")] [Range(-1f, 1f)] public float wetnessOffset = 0.0f;
    [Tooltip("潮湿饱和度")] [Range(0f, 10f)] public float wetnessContrast = 1.0f;
    [Tooltip("潮湿暗部强度")] [Range(0f, 1f)] public float darkenIntensity = 0.2f;
    [Tooltip("潮湿渗透偏移")] [Range(-1f, 1f)] public float wetnessPermeabilityOffset = 0f;
    [Tooltip("潮湿反光度")] [Range(1f, 20f)] public float shininessMultiplier = 5f;
    [Tooltip("潮湿粗糙度")] [Range(1f, 2f)] public float envSmoothnessMultiplier = 2f;
    [Tooltip("潮湿高光强度")] [Range(1f, 10f)] public float specularIntensityMultiplier = 3f;
    
    [Header("雨滴设置")]
    [Tooltip("启用 场景雨滴")] public bool enableRainDrops = true;
    [Tooltip("雨滴密度")] [Range(0.01f, 10f)] public float dropTiling = 1.0f;
    [Tooltip("雨滴强度")] [Range(0f, 1f)] public float dropIntensity = 1.0f;
    [Tooltip("雨滴速度")] [Range(0f, 2f)] public float dropSpeed = 0.5f;
    [Tooltip("雨滴边缘硬度")] [Range(0.1f, 20f)] public float dropEdgeSmoothness = 5.0f;
    [Tooltip("雨滴渗透偏移")] [Range(-1f, 1f)] public float dropPermeabilityOffset = 0f;
    [Tooltip("雨滴粗糙度")] [Range(0f, 1f)] public float dropRoughness = 0f;
    [Tooltip("雨滴法线强度")] [Range(0f, 3f)] public float dropNormalIntensity = 1.0f;
    [Tooltip("雨滴法线偏移")] [Range(-1f, 1f)] public float dropNormalYOffset = 0.0f;
    
    [Header("雨痕设置")]
    [Tooltip("启用 场景雨痕")] public bool enableRainDrips = true;
    [Tooltip("雨痕密度")] [Range(0.01f, 10f)] public float dripTiling = 1.0f;
    [Tooltip("雨痕渗透层数(越大性能越差)")] [Range(1, 5)] public int dripLayer = 1;
    [Tooltip("雨痕强度")] [Range(0f, 1f)] public float dripIntensity = 1.0f;
    [Tooltip("雨痕速度")] [Range(0f, 20f)] public float dripSpeed = 1.0f;
    [Tooltip("雨痕法线强度")] [Range(0f, 3f)] public float dripNormalIntensity = 1.0f;
    [Tooltip("雨痕法线偏移")] [Range(-1f, 1f)] public float dripNormalYOffset = 0.0f;
    [Tooltip("雨痕边缘硬度")] [Range(0.1f, 20f)] public float dripEdgeRoughness = 5.0f;
    [Tooltip("雨痕渗透偏移")] [Range(-1f, 1f)] public float dripPermeabilityOffset = 0f;
    [Tooltip("雨痕粗糙度")] [Range(0f, 1f)] public float dripRoughness = 0f;
    
    [Header("积水洼设置")]
    [Tooltip("启用 积水洼")] public bool enablePuddle = true;
    [Tooltip("积水洼密度")] [Range(0.01f, 10f)] public float puddleTiling = 1.0f;
    [Tooltip("积水洼偏移")] public Vector2 puddleOffset = new Vector2(1.0f, 1.0f);
    [Tooltip("积水洼范围")] [Range(-1.0f, 1.0f)] public float puddleSize = 0f;
    [Tooltip("积水洼强度")] [Range(0.01f, 10f)] public float puddleStrength = 1.0f;
    [Tooltip("斜坡积水洼粗糙度")] [Range(0f, 1f)] public float puddleRoughness = 1.0f;
    [Tooltip("启用 场景斜坡影响积水量")] public bool enableSlopePuddle = true;
    [Tooltip("斜坡积水洼消隐")] [Range(0.0f, 1.0f)] public float puddleFlatThreshold = 0.5f;
    [Tooltip("斜坡积水洼强度")] [Range(0.5f, 32f)] public float puddleFlatSharpness = 8.0f;
    
    [Header("积水洼风场设置")]
    [Tooltip("启用 场景积水洼风场")] public bool enablePuddleWind = true;
    [Tooltip("积水洼风场密度")] [Range(0.01f, 10f)] public float puddleWindTiling = 1.0f;
    [Tooltip("积水洼风场速度")] [Range(-5.0f, 5.0f)] public float puddleWindSpeed = 1.0f;
    [Tooltip("积水洼风场强度")] [Range(0.0f, 2.0f)] public float puddleWindStrength = 1.0f;
    
    [Header("积水洼涟漪设置")]
    [Tooltip("启用 场景积水洼涟漪")] public bool enablePuddleRipple = true;
    [Tooltip("积水洼涟漪密度")] [Range(0.01f, 10.0f)] public float puddleRippleTiling = 1.0f;
    [Tooltip("积水洼涟漪层数(越大性能越差)")] [Range(1, 30)] public int puddleRippleLayer = 1;
    [Tooltip("积水洼涟漪速度")] [Range(0.1f, 5.0f)] public float puddleRippleSpeed = 1.0f;
    [Tooltip("积水洼涟漪强度")] [Range(0.0f, 2.0f)] public float puddleRippleIntensity = 1.0f;
    
    [Header("墙壁流淌雨水设置")]
    [Tooltip("启用 墙壁流淌雨水")] public bool enableFlowingWalls = true;
    [Tooltip("墙壁流淌雨水密度")] [Range(0.01f, 10f)] public float rainFlowingWallTiling = 1.0f;
    [Tooltip("墙壁流淌雨水强度")] [Range(0f, 1f)] public float rainFlowingWallIntensity = 1.0f;
    [Tooltip("墙壁流淌雨水速度")] [Range(0f, 20f)] public float rainFlowingWallSpeed = 1.5f;
    [Tooltip("墙壁流淌雨水法线强度")] [Range(0f, 3f)] public float rainFlowingWallNormalIntensity = 1.0f;
    [Tooltip("墙壁流淌雨水对比度")] [Range(0.1f, 10f)] public float rainFlowingWallTopBottomContrast = 2.0f;
    [Tooltip("墙壁流淌雨水遮罩强度")] [Range(0f, 2f)] public float rainFlowingWallMaskStrength = 1.0f;
    [Tooltip("墙壁流淌雨水光滑度")] [Range(0f, 1f)] public float rainFlowingWallSmoothness = 1.0f;
    
    private bool _valuesDirty = true;
    
    private void OnValidate() { _valuesDirty = true; }
    
    private void OnDestroy()
    {
        Shader.SetGlobalFloat(ShaderIDs._Global_Scene_Puddle_Tiling, 0);
        Shader.SetGlobalFloat(ShaderIDs._Global_Scene_Puddle_Size, 0);
        Shader.SetGlobalFloat(ShaderIDs._Global_Scene_Puddle_FlatThreshold, 0);
        Shader.SetGlobalFloat(ShaderIDs._Global_Scene_Puddle_FlatSharpness, 0);
    }

    private void Update()
    {
        if (!_valuesDirty) return;
        _valuesDirty = false;

        // 场景独立开关


        // 场景纹理
        Shader.SetGlobalTexture(ShaderIDs._RainDropMap, rianDropsMap);
        Shader.SetGlobalTexture(ShaderIDs._RainDripMap, rianDripsMap);
        Shader.SetGlobalTexture(ShaderIDs._RainDripMask, rianDripsMask);
        Shader.SetGlobalTexture(ShaderIDs._PuddleMask, puddleMask);
        Shader.SetGlobalTexture(ShaderIDs._PuddleWindMap, puddleWindMap);
        Shader.SetGlobalTexture(ShaderIDs._PuddleRippleMap, puddleRippleMap);
        Shader.SetGlobalTexture(ShaderIDs._RainFlowingWallMap, rainFlowingWallMap);
        Shader.SetGlobalTexture(ShaderIDs._WetnessMap, wetnessMap);

        // 场景潮湿参数
        Shader.SetGlobalInt(ShaderIDs._Global_Scene_Wetness_EnableWetness, enableWetness ? 1 : 0);
        Shader.SetGlobalFloat(ShaderIDs._Global_Scene_Wetness_Tiling, wetnessTiling);
        Shader.SetGlobalFloat(ShaderIDs._Global_Scene_Wetness_Intensity, wetnessIntensity);
        Shader.SetGlobalFloat(ShaderIDs._Global_Scene_Wetness_Offset, wetnessOffset);
        Shader.SetGlobalFloat(ShaderIDs._Global_Scene_Wetness_Contrast, wetnessContrast);
        Shader.SetGlobalFloat(ShaderIDs._Global_Scene_Wetness_DarkenIntensity, darkenIntensity);
        Shader.SetGlobalFloat(ShaderIDs._Global_Scene_Wetness_PermeabilityOffset, wetnessPermeabilityOffset);
        Shader.SetGlobalFloat(ShaderIDs._Global_Scene_Wetness_Shininess, shininessMultiplier);
        Shader.SetGlobalFloat(ShaderIDs._Global_Scene_Wetness_EnvRoughness, envSmoothnessMultiplier);
        Shader.SetGlobalFloat(ShaderIDs._Global_Scene_Wetness_SpecularIntensity, specularIntensityMultiplier);

        // 场景雨滴参数
        Shader.SetGlobalInt(ShaderIDs._Global_Scene_RainDrop_EnableDrops, enableRainDrops ? 1 : 0);
        Shader.SetGlobalFloat(ShaderIDs._Global_Scene_RainDrop_Tiling, dropTiling);
        Shader.SetGlobalFloat(ShaderIDs._Global_Scene_RainDrop_Intensity, dropIntensity);
        Shader.SetGlobalFloat(ShaderIDs._Global_Scene_RainDrop_Speed, dropSpeed);
        Shader.SetGlobalFloat(ShaderIDs._Global_Scene_RainDrop_EdgeRoughness, dropEdgeSmoothness);
        Shader.SetGlobalFloat(ShaderIDs._Global_Scene_RainDrop_NormalIntensity, dropNormalIntensity);
        Shader.SetGlobalFloat(ShaderIDs._Global_Scene_RainDrop_NormalYOffset, dropNormalYOffset);
        Shader.SetGlobalFloat(ShaderIDs._Global_Scene_RainDrop_PermeabilityOffset, dropPermeabilityOffset);
        Shader.SetGlobalFloat(ShaderIDs._Global_Scene_RainDrop_Roughness, dropRoughness);
        
        // 场景雨痕参数
        Shader.SetGlobalInt(ShaderIDs._Global_Scene_RainDrip_EnableDrips, enableRainDrips ? 1 : 0);
        Shader.SetGlobalFloat(ShaderIDs._Global_Scene_RainDrip_Tiling, dripTiling);
        Shader.SetGlobalFloat(ShaderIDs._Global_Scene_RainDrip_Intensity, dripIntensity);
        Shader.SetGlobalFloat(ShaderIDs._Global_Scene_RainDrip_Speed, dripSpeed);
        Shader.SetGlobalInt(ShaderIDs._Global_Scene_RainDrip_Layer, dripLayer);
        Shader.SetGlobalFloat(ShaderIDs._Global_Scene_RainDrip_EdgeRoughness, dripEdgeRoughness);
        Shader.SetGlobalFloat(ShaderIDs._Global_Scene_RainDrip_NormalIntensity, dripNormalIntensity);
        Shader.SetGlobalFloat(ShaderIDs._Global_Scene_RainDrip_NormalYOffset, dripNormalYOffset);
        Shader.SetGlobalFloat(ShaderIDs._Global_Scene_RainDrip_PermeabilityOffset, dripPermeabilityOffset);
        Shader.SetGlobalFloat(ShaderIDs._Global_Scene_RainDrip_Roughness, dripRoughness);

        // 积水洼参数
        Shader.SetGlobalInt(ShaderIDs._Global_Scene_EnablePuddle, enablePuddle ? 1 : 0);
        Shader.SetGlobalFloat(ShaderIDs._Global_Scene_Puddle_Tiling, puddleTiling);
        Shader.SetGlobalVector(ShaderIDs._Global_Scene_Puddle_Offset, puddleOffset);
        Shader.SetGlobalFloat(ShaderIDs._Global_Scene_Puddle_Size, puddleSize);
        Shader.SetGlobalFloat(ShaderIDs._Global_Scene_Puddle_NormalStrength, puddleStrength);
        Shader.SetGlobalFloat(ShaderIDs._Global_Scene_Puddle_Roughness, puddleRoughness);
        Shader.SetGlobalInt(ShaderIDs._Global_Scene_Puddle_EnableSlope, enableSlopePuddle ? 1 : 0);
        Shader.SetGlobalFloat(ShaderIDs._Global_Scene_Puddle_FlatThreshold, puddleFlatThreshold);
        Shader.SetGlobalFloat(ShaderIDs._Global_Scene_Puddle_FlatSharpness, puddleFlatSharpness);
        
        // 积水洼风场参数
        Shader.SetGlobalInt(ShaderIDs._Global_Scene_EnablePuddleWind, enablePuddleWind ? 1 : 0);
        Shader.SetGlobalFloat(ShaderIDs._Global_Scene_Puddle_WindTiling, puddleWindTiling);
        Shader.SetGlobalFloat(ShaderIDs._Global_Scene_Puddle_WindSpeed, puddleWindSpeed);
        Shader.SetGlobalFloat(ShaderIDs._Global_Scene_Puddle_WindStrength, puddleWindStrength);
        
        // 积水洼涟漪参数
        Shader.SetGlobalInt(ShaderIDs._Global_Scene_EnablePuddleRipple, enablePuddleRipple ? 1 : 0);
        Shader.SetGlobalFloat(ShaderIDs._Global_Scene_Puddle_RippleTiling, puddleRippleTiling);
        Shader.SetGlobalFloat(ShaderIDs._Global_Scene_Puddle_RippleSpeed, puddleRippleSpeed);
        Shader.SetGlobalInt(ShaderIDs._Global_Scene_Puddle_RippleLayer, puddleRippleLayer);
        Shader.SetGlobalFloat(ShaderIDs._Global_Scene_Puddle_RippleIntensity, puddleRippleIntensity);
        
        // 墙壁流淌雨水参数
        Shader.SetGlobalInt(ShaderIDs._Global_Rain_Scene_EnableFlowingWalls, enableFlowingWalls ? 1 : 0);
        Shader.SetGlobalFloat(ShaderIDs._Global_Scene_RainFlowingWall_Tiling, rainFlowingWallTiling);
        Shader.SetGlobalFloat(ShaderIDs._Global_Scene_RainFlowingWall_Intensity, rainFlowingWallIntensity);
        Shader.SetGlobalFloat(ShaderIDs._Global_Scene_RainFlowingWall_Speed, rainFlowingWallSpeed);
        Shader.SetGlobalFloat(ShaderIDs._Global_Scene_RainFlowingWall_NormalIntensity, rainFlowingWallNormalIntensity);
        Shader.SetGlobalFloat(ShaderIDs._Global_Scene_RainFlowingWall_Roughness, rainFlowingWallSmoothness);
        Shader.SetGlobalFloat(ShaderIDs._Global_Scene_RainFlowingWall_MaskStrength, rainFlowingWallTopBottomContrast);
        Shader.SetGlobalFloat(ShaderIDs._Global_Scene_RainFlowingWall_TopBottomContrast, rainFlowingWallMaskStrength);
    }
    
}
