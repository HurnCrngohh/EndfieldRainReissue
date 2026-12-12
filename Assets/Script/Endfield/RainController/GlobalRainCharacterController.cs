using System.Collections;
using System.Collections.Generic;
using UnityEngine;

[ExecuteAlways]
public class GlobalRainCharacterController : MonoBehaviour
{
    private static class ShaderIDs
    {
        public static readonly int _RainDropMap = Shader.PropertyToID("_RainDropMap");
        public static readonly int _RainDripMap = Shader.PropertyToID("_RainDripMap");
        public static readonly int _RainDripMask = Shader.PropertyToID("_RainDripMask");
        public static readonly int _CharacterWetnessMap01 = Shader.PropertyToID("_CharacterWetnessMap01");
        public static readonly int _CharacterWetnessMap02 = Shader.PropertyToID("_CharacterWetnessMap02");
        public static readonly int _MatCap = Shader.PropertyToID("_MatCap");
        
        public static readonly int _Global_Char_Wetness_Enable = Shader.PropertyToID("_Global_Char_Wetness_Enable");
        public static readonly int _Global_Char_Wetness_Tiling = Shader.PropertyToID("_Global_Char_Wetness_Tiling");
        public static readonly int _Global_Char_Wetness_Intensity = Shader.PropertyToID("_Global_Char_Wetness_Intensity");
        public static readonly int _Global_Char_Wetness_Contrast = Shader.PropertyToID("_Global_Char_Wetness_Contrast");
        public static readonly int _Global_Char_Wetness_wetnessDarkenIntensity = Shader.PropertyToID("_Global_Char_Wetness_wetnessDarkenIntensity");
        public static readonly int _Global_Char_Wetness_Roughness = Shader.PropertyToID("_Global_Char_Wetness_Roughness");
        
        public static readonly int _Global_Char_RainDrop_EnableDrops = Shader.PropertyToID("_Global_Char_RainDrop_EnableDrops");
        public static readonly int _Global_Char_RainDrop_Tiling = Shader.PropertyToID("_Global_Char_RainDrop_Tiling");
        public static readonly int _Global_Char_RainDrop_Intensity = Shader.PropertyToID("_Global_Char_RainDrop_Intensity");
        public static readonly int _Global_Char_RainDrop_Speed = Shader.PropertyToID("_Global_Char_RainDrop_Speed");
        public static readonly int _Global_Char_RainDrop_EdgeSmoothness = Shader.PropertyToID("_Global_Char_RainDrop_EdgeSmoothness");
        public static readonly int _Global_Char_RainDrop_PermeabilityOffset = Shader.PropertyToID("_Global_Char_RainDrop_PermeabilityOffset");
        public static readonly int _Global_Char_RainDrop_NormalYOffset = Shader.PropertyToID("_Global_Char_RainDrop_NormalYOffset");
        public static readonly int _Global_Char_RainDrop_NormalIntensity = Shader.PropertyToID("_Global_Char_RainDrop_NormalIntensity");
        public static readonly int _Global_Char_RainDrop_Roughness = Shader.PropertyToID("_Global_Char_RainDrop_Roughness");
        
        public static readonly int _Global_Char_RainDrip_EnableDrips = Shader.PropertyToID("_Global_Char_RainDrip_EnableDrips");
        public static readonly int _Global_Char_RainDrip_Tiling = Shader.PropertyToID("_Global_Char_RainDrip_Tiling");
        public static readonly int _Global_Char_RainDrip_Intensity = Shader.PropertyToID("_Global_Char_RainDrip_Intensity");
        public static readonly int _Global_Char_RainDrip_Layer = Shader.PropertyToID("_Global_Char_RainDrip_Layer");
        public static readonly int _Global_Char_RainDrip_Speed = Shader.PropertyToID("_Global_Char_RainDrip_Speed");
        public static readonly int _Global_Char_RainDrip_NormalIntensity = Shader.PropertyToID("_Global_Char_RainDrip_NormalIntensity");
        public static readonly int _Global_Char_RainDrip_NormalYOffset = Shader.PropertyToID("_Global_Char_RainDrip_NormalYOffset");
        public static readonly int _Global_Char_RainDrip_EdgeRoughness = Shader.PropertyToID("_Global_Char_RainDrip_EdgeRoughness");
        public static readonly int _Global_Char_RainDrip_PermeabilityOffset = Shader.PropertyToID("_Global_Char_RainDrip_PermeabilityOffset");
        public static readonly int _Global_Char_RainDrip_Roughness = Shader.PropertyToID("_Global_Char_RainDrip_Roughness");
        
        public static readonly int _Global_Char_MatCap_Enable = Shader.PropertyToID("_Global_Char_MatCap_Enable");
        public static readonly int _Global_Char_MatCap_Tiling = Shader.PropertyToID("_Global_Char_MatCap_Tiling");
        public static readonly int _Global_Char_MatCap_Intensity = Shader.PropertyToID("_Global_Char_MatCap_Intensity");
    }

    [Header("雨天相关贴图")]
    public Texture2D rianDropsMap;
    public Texture2D rianDripsMap;
    public Texture2D rianDripsMask;
    public Texture2D wetnessMap01;
    public Texture2D wetnessMap02;
    public Texture2D matCap;
    
    [Header("潮湿区域设置")]
    [Tooltip("启用 角色潮湿")] public bool enableWetness = true;
    [Tooltip("潮湿密度")] [Range(0.01f, 10f)] public float wetnessTiling = 1.0f;
    [Tooltip("潮湿强度")] [Range(0f, 1f)] public float wetnessIntensity = 1.0f;
    [Tooltip("潮湿饱和度")] [Range(0.1f, 10f)] public float wetnessContrast = 1.0f;
    [Tooltip("潮湿暗部强度")] [Range(0f, 1f)] public float wetnessDarkenIntensity = 0.2f;
    [Tooltip("潮湿粗糙度")] [Range(0f, 1f)] public float wetnessRoughness = 0.0f;
    
    [Header("雨滴设置")]
    [Tooltip("启用 角色雨滴")] public bool enableRainDrops = true;
    [Tooltip("雨滴密度")] [Range(0.01f, 10f)] public float dropTiling = 1.0f;
    [Tooltip("雨滴强度")] [Range(0f, 1f)] public float dropIntensity = 1.0f;
    [Tooltip("雨滴速度")] [Range(0f, 2f)] public float dropSpeed = 0.5f;
    [Tooltip("雨滴边缘硬度")] [Range(0.1f, 20f)] public float dropEdgeSmoothness = 5.0f;
    [Tooltip("雨滴渗透偏移")] [Range(-1f, 1f)] public float dropPermeabilityOffset = 0.0f;
    [Tooltip("雨滴法线强度")] [Range(0f, 3f)] public float dropNormalIntensity = 1.0f;
    [Tooltip("雨滴法线偏移")] [Range(-1f, 1f)] public float dropNormalYOffset = 0.0f;
    [Tooltip("雨滴粗糙度")] [Range(0f, 1f)] public float dropRoughness = 0.0f;
    
    [Header("雨痕设置")]
    [Tooltip("启用 角色雨痕")] public bool enableRainDrips = true;
    [Tooltip("雨痕密度")] [Range(0.01f, 10f)] public float dripTiling = 1.0f;
    [Tooltip("雨痕强度")] [Range(0f, 1f)] public float dripIntensity = 1.0f;
    [Tooltip("雨痕速度")] [Range(0f, 20f)] public float dripSpeed = 1.0f;
    [Tooltip("雨痕渗透层数(越大性能越差)")] [Range(1, 5)] public int dripLayer = 1;
    [Tooltip("雨痕法线强度")] [Range(0f, 3f)] public float dripNormalIntensity = 1.0f;
    [Tooltip("雨痕法线偏移")] [Range(-1f, 1f)] public float dripNormalYOffset = 0.0f;
    [Tooltip("雨痕边缘硬度")] [Range(0.1f, 20f)] public float dripEdgeRoughness = 5.0f;
    [Tooltip("雨痕渗透偏移")] [Range(-1f, 1f)] public float dripPermeabilityOffset = 0f;
    //[Tooltip("雨痕粗糙度")] [Range(0f, 1f)] public float dripRoughness = 0f;
    
    [Header("MatCap设置")]
    [Tooltip("启用 MatCap")] public bool enableMatCap = true;
    [Tooltip("MatCap缩放")] [Range(0.01f, 10f)] public float matCapTiling = 1.0f;
    [Tooltip("MatCap强度")] [Range(0f, 1f)] public float matCapIntensity = 1.0f;
    
    private bool _valuesDirty = true;
    
    private void OnValidate() { _valuesDirty = true; }
    
    private void OnDestroy()
    {
        Shader.SetGlobalInt(ShaderIDs._Global_Char_Wetness_Enable, 0);
        Shader.SetGlobalFloat(ShaderIDs._Global_Char_Wetness_Tiling, 0);
        Shader.SetGlobalFloat(ShaderIDs._Global_Char_Wetness_Intensity, 0);
        Shader.SetGlobalFloat(ShaderIDs._Global_Char_Wetness_Contrast, 0);
        Shader.SetGlobalFloat(ShaderIDs._Global_Char_Wetness_wetnessDarkenIntensity, 0);
        Shader.SetGlobalFloat(ShaderIDs._Global_Char_Wetness_Roughness, 0);
        
        Shader.SetGlobalInt(ShaderIDs._Global_Char_RainDrop_EnableDrops, 0);
        Shader.SetGlobalFloat(ShaderIDs._Global_Char_RainDrop_Tiling, 0);
        Shader.SetGlobalFloat(ShaderIDs._Global_Char_RainDrop_Intensity, 0);
        Shader.SetGlobalFloat(ShaderIDs._Global_Char_RainDrop_Speed, 0);
        Shader.SetGlobalFloat(ShaderIDs._Global_Char_RainDrop_EdgeSmoothness, 0);
        Shader.SetGlobalFloat(ShaderIDs._Global_Char_RainDrop_PermeabilityOffset, 0);
        Shader.SetGlobalFloat(ShaderIDs._Global_Char_RainDrop_NormalYOffset, 0);
        Shader.SetGlobalFloat(ShaderIDs._Global_Char_RainDrop_NormalIntensity, 0);
        Shader.SetGlobalFloat(ShaderIDs._Global_Char_RainDrop_Roughness, 0);
        
        
        Shader.SetGlobalInt(ShaderIDs._Global_Char_RainDrip_EnableDrips, 0);
        Shader.SetGlobalFloat(ShaderIDs._Global_Char_RainDrip_Tiling, 0);
        Shader.SetGlobalFloat(ShaderIDs._Global_Char_RainDrip_Intensity, 0);
        Shader.SetGlobalFloat(ShaderIDs._Global_Char_RainDrip_Layer, 0);
        Shader.SetGlobalFloat(ShaderIDs._Global_Char_RainDrip_Speed, 0);
        Shader.SetGlobalFloat(ShaderIDs._Global_Char_RainDrip_NormalIntensity, 0);
        Shader.SetGlobalFloat(ShaderIDs._Global_Char_RainDrip_NormalYOffset, 0);
        Shader.SetGlobalFloat(ShaderIDs._Global_Char_RainDrip_EdgeRoughness, 0);
        Shader.SetGlobalFloat(ShaderIDs._Global_Char_RainDrip_PermeabilityOffset, 0);
        Shader.SetGlobalFloat(ShaderIDs._Global_Char_RainDrip_Roughness, 0);
        
        Shader.SetGlobalFloat(ShaderIDs._Global_Char_MatCap_Enable, 0);
        Shader.SetGlobalFloat(ShaderIDs._Global_Char_MatCap_Tiling, 0);
        Shader.SetGlobalFloat(ShaderIDs._Global_Char_MatCap_Intensity, 0);
    }

    private void Update()
    {
        if (!_valuesDirty) return;
        _valuesDirty = false;
        
        // 角色纹理
        Shader.SetGlobalTexture(ShaderIDs._RainDropMap, rianDropsMap);
        Shader.SetGlobalTexture(ShaderIDs._RainDripMap, rianDripsMap);
        Shader.SetGlobalTexture(ShaderIDs._RainDripMask, rianDripsMask);
        Shader.SetGlobalTexture(ShaderIDs._CharacterWetnessMap01, wetnessMap01);
        Shader.SetGlobalTexture(ShaderIDs._CharacterWetnessMap02, wetnessMap02);
        Shader.SetGlobalTexture(ShaderIDs._MatCap, matCap);
        
        // 角色潮湿参数
        Shader.SetGlobalInt(ShaderIDs._Global_Char_Wetness_Enable, enableWetness ? 1 : 0);
        Shader.SetGlobalFloat(ShaderIDs._Global_Char_Wetness_Tiling, wetnessTiling);
        Shader.SetGlobalFloat(ShaderIDs._Global_Char_Wetness_Intensity, wetnessIntensity);
        Shader.SetGlobalFloat(ShaderIDs._Global_Char_Wetness_Contrast, wetnessContrast);
        Shader.SetGlobalFloat(ShaderIDs._Global_Char_Wetness_wetnessDarkenIntensity, wetnessDarkenIntensity);
        Shader.SetGlobalFloat(ShaderIDs._Global_Char_Wetness_Roughness, wetnessRoughness);
        
        // 角色雨滴参数
        Shader.SetGlobalInt(ShaderIDs._Global_Char_RainDrop_EnableDrops, enableRainDrops ? 1 : 0);
        Shader.SetGlobalFloat(ShaderIDs._Global_Char_RainDrop_Tiling, dropTiling);
        Shader.SetGlobalFloat(ShaderIDs._Global_Char_RainDrop_Intensity, dropIntensity);
        Shader.SetGlobalFloat(ShaderIDs._Global_Char_RainDrop_Speed, dropSpeed);
        Shader.SetGlobalFloat(ShaderIDs._Global_Char_RainDrop_EdgeSmoothness, dropEdgeSmoothness);
        Shader.SetGlobalFloat(ShaderIDs._Global_Char_RainDrop_PermeabilityOffset, dropPermeabilityOffset);
        Shader.SetGlobalFloat(ShaderIDs._Global_Char_RainDrop_NormalYOffset, dropNormalYOffset);
        Shader.SetGlobalFloat(ShaderIDs._Global_Char_RainDrop_NormalIntensity, dropNormalIntensity);
        Shader.SetGlobalFloat(ShaderIDs._Global_Char_RainDrop_Roughness, dropRoughness);
        
        // 角色雨痕参数
        Shader.SetGlobalInt(ShaderIDs._Global_Char_RainDrip_EnableDrips, enableRainDrips ? 1 : 0);
        Shader.SetGlobalFloat(ShaderIDs._Global_Char_RainDrip_Tiling, dripTiling);
        Shader.SetGlobalFloat(ShaderIDs._Global_Char_RainDrip_Intensity, dripIntensity);
        Shader.SetGlobalFloat(ShaderIDs._Global_Char_RainDrip_Layer, dripLayer);
        Shader.SetGlobalFloat(ShaderIDs._Global_Char_RainDrip_Speed, dripSpeed);
        Shader.SetGlobalFloat(ShaderIDs._Global_Char_RainDrip_NormalIntensity, dripNormalIntensity);
        Shader.SetGlobalFloat(ShaderIDs._Global_Char_RainDrip_NormalYOffset, dripNormalYOffset);
        Shader.SetGlobalFloat(ShaderIDs._Global_Char_RainDrip_EdgeRoughness, dripEdgeRoughness);
        Shader.SetGlobalFloat(ShaderIDs._Global_Char_RainDrip_PermeabilityOffset, dripPermeabilityOffset);
        //Shader.SetGlobalFloat(ShaderIDs._Global_Char_RainDrip_Roughness, dripRoughness);
        
        // 角色MatCap参数
        Shader.SetGlobalInt(ShaderIDs._Global_Char_MatCap_Enable, enableMatCap ? 1 : 0);
        Shader.SetGlobalFloat(ShaderIDs._Global_Char_MatCap_Tiling, matCapTiling);
        Shader.SetGlobalFloat(ShaderIDs._Global_Char_MatCap_Intensity, matCapIntensity);
    }
    
}
