using UnityEngine;

[ExecuteAlways]
public class EndfieldRimLightController : MonoBehaviour
{
    [Header("Endfield RimLight Settings")]
    public bool enableRimLight = true;

    [Header("Depth Offset Rim")]
    [Range(0, 0.1f)] public float depthRimOffset = 0.012f;
    [Range(0, 1f)] public float threshold = 0.09f;
    [Range(0, 1f)] public float smooth = 0.05f;
    public Color rimLightColor = Color.white;
    [Range(0, 5f)] public float rimIntensity = 1.0f;
    [Range(0, 10f)] public float rimLightBrightness = 1.0f;

    [Header("Fresnel Rim")]
    public Color fresnelRimColor = Color.white;
    [Range(0.1f, 10f)] public float fresnelRimPower = 3.0f;
    [Range(0f, 5f)] public float fresnelRimIntensity = 1.0f;
    [Range(0f, 10f)] public float fresnelRimBrightness = 1.0f;
    [Range(-1f, 1f)] public float fresnelRimBias = 0.0f;

    [Header("Rim Light Mask (Pos X & NdotL)")]
    public Vector3 rimLightDirection = new Vector3(1f, 0f, 0f);
    [Range(0.001f, 1f)] public float rimLightSoftness = 0.1f;
    [Range(-1f, 1f)] public float rimLightOffset = 0.0f;

    // Shader Property IDs - 使用静态字段初始化器确保在域重载后也能正确初始化
    private static readonly int _EnableRimLightID = Shader.PropertyToID("_EnableRimLight");
    private static readonly int _DepthRimOffsetID = Shader.PropertyToID("_DepthRimOffset");
    private static readonly int _ThresholdID = Shader.PropertyToID("_Threshold");
    private static readonly int _SmoothID = Shader.PropertyToID("_Smooth");
    private static readonly int _DepthRimColorID = Shader.PropertyToID("_DepthRimColor");
    private static readonly int _DepthRimIntensityID = Shader.PropertyToID("_DepthRimIntensity");
    private static readonly int _DepthRimLightBrightnessID = Shader.PropertyToID("_DepthRimLightBrightness");
    private static readonly int _FresnelRimColorID = Shader.PropertyToID("_FresnelRimColor");
    private static readonly int _FresnelRimPowerID = Shader.PropertyToID("_FresnelRimPower");
    private static readonly int _FresnelRimIntensityID = Shader.PropertyToID("_FresnelRimIntensity");
    private static readonly int _FresnelRimBrightnessID = Shader.PropertyToID("_FresnelRimBrightness");
    private static readonly int _FresnelRimBiasID = Shader.PropertyToID("_FresnelRimBias");
    private static readonly int _RimLightDirectionID = Shader.PropertyToID("_RimLightDirection");
    private static readonly int _MaskSoftnessID = Shader.PropertyToID("_MaskSoftness");
    private static readonly int _MaskOffsetID = Shader.PropertyToID("_MaskOffset");

    private void Update()
    {
        Shader.SetGlobalFloat(_EnableRimLightID, enableRimLight ? 1f : 0f);

        Shader.SetGlobalFloat(_DepthRimOffsetID, depthRimOffset);
        Shader.SetGlobalFloat(_ThresholdID, threshold);
        Shader.SetGlobalFloat(_SmoothID, smooth);
        Shader.SetGlobalColor(_DepthRimColorID, rimLightColor);
        Shader.SetGlobalFloat(_DepthRimIntensityID, rimIntensity);
        Shader.SetGlobalFloat(_DepthRimLightBrightnessID, rimLightBrightness);

        Shader.SetGlobalColor(_FresnelRimColorID, fresnelRimColor);
        Shader.SetGlobalFloat(_FresnelRimPowerID, fresnelRimPower);
        Shader.SetGlobalFloat(_FresnelRimIntensityID, fresnelRimIntensity);
        Shader.SetGlobalFloat(_FresnelRimBrightnessID, fresnelRimBrightness);
        Shader.SetGlobalFloat(_FresnelRimBiasID, fresnelRimBias);

        Shader.SetGlobalVector(_RimLightDirectionID, rimLightDirection);
        Shader.SetGlobalFloat(_MaskSoftnessID, rimLightSoftness);
        Shader.SetGlobalFloat(_MaskOffsetID, rimLightOffset);
    }
}
