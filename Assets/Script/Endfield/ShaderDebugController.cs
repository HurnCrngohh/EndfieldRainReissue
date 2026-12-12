using UnityEngine;

/// <summary>
/// Shader调试输出模式
/// </summary>
public enum DebugOutputMode
{
    None = 0,
    Albedo,           // 基础色
    Normal,           // 法线
    Metallic,         // 金属度
    Roughness,        // 粗糙度
    Emissive,         // 自发光
    DirectDiffuse,    // 直接光漫反射
    DirectSpecular,   // 直接光高光
    IndirectDiffuse,  // 间接光漫反射
    IndirectSpecular, // 间接光高光
    DimLight,         // 边缘光
    AO,               // 环境遮蔽
    Shadow            // 阴影
}

/// <summary>
/// 统一控制所有Endfield Shader的调试输出
/// 挂载到场景中任意GameObject上即可生效
/// </summary>
[ExecuteAlways]
public class ShaderDebugController : MonoBehaviour
{
    [Header("调试模式")]
    [SerializeField] private DebugOutputMode debugMode = DebugOutputMode.None;
    
    private static readonly string[] DebugKeywords = {
        "_DEBUG_NONE",
        "_DEBUG_ALBEDO",
        "_DEBUG_NORMAL",
        "_DEBUG_METALLIC",
        "_DEBUG_ROUGHNESS",
        "_DEBUG_EMISSIVE",
        "_DEBUG_DIRECT_DIFFUSE",
        "_DEBUG_DIRECT_SPECULAR",
        "_DEBUG_INDIRECT_DIFFUSE",
        "_DEBUG_INDIRECT_SPECULAR",
        "_DEBUG_RIMLIGHT",
        "_DEBUG_AO",
        "_DEBUG_SHADOW"
    };
    
    private void OnValidate()
    {
        UpdateDebugMode();
    }
    
    private void OnEnable()
    {
        UpdateDebugMode();
    }
    
    private void OnDisable()
    {
        ClearAllKeywords();
    }
    
    /// <summary>
    /// 设置调试模式（可在运行时调用）
    /// </summary>
    public void SetDebugMode(DebugOutputMode mode)
    {
        debugMode = mode;
        UpdateDebugMode();
    }
    
    private void UpdateDebugMode()
    {
        // 清除所有调试keyword
        ClearAllKeywords();
        
        // 启用当前模式的keyword
        if ((int)debugMode >= 0 && (int)debugMode < DebugKeywords.Length)
        {
            Shader.EnableKeyword(DebugKeywords[(int)debugMode]);
        }
    }
    
    private void ClearAllKeywords()
    {
        foreach (var keyword in DebugKeywords)
        {
            Shader.DisableKeyword(keyword);
        }
    }
}