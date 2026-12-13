using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.Rendering;

public class PlanarReflection : MonoBehaviour
{
    public enum RTResolution
    {
        Resolution256  = 256,
        Resolution512  = 512,
        Resolution1024 = 1024,
        Resolution2048 = 2048,
    }

    [Header("Reflection Settings")]
    [Tooltip("启用 HDR 反射（RT 格式升为 ARGBHalf，反射相机开启 HDR）")]
    public bool enableHDR = false;
    [Tooltip("反射 RT 分辨率（枚举值作为高度，宽度按屏幕宽高比自动计算）")]
    public RTResolution rtResolution = RTResolution.Resolution512;

    [Header("Blur Settings")]
    [Tooltip("启用高斯模糊")]
    public bool blurEnabled = false;
    [Tooltip("模糊半径（值越大采样偏移越大，模糊越强）")]
    [Range(0f, 10f)] public float blurRadius = 2.0f;
    [Tooltip("迭代次数（每次迭代执行一轮水平+垂直模糊，次数越多越模糊）")]
    [Range(1, 8)] public int blurIterations = 2;


    private Camera reflectionCamera;
    private RenderTexture reflectionRT;   // 反射相机渲染目标
    private RenderTexture m_BlurTempRT;   // 模糊 ping-pong 中间 RT

    private Material m_BlurMaterial;      // 高斯模糊材质

    // 记录上一帧的配置，用于检测变化后重建 RT
    private bool m_LastHDR;
    private RTResolution m_LastResolution;

    private static readonly int s_BlurRadiusID = Shader.PropertyToID("_BlurRadius");

    void Start()
    {
        if (!Application.isPlaying) return;
        GameObject planarReflection = new GameObject("ReflectionCamera", new System.Type[] { typeof(Camera) });   // 实例化反射相机
        reflectionCamera = planarReflection.GetComponent<Camera>();                                                // 获取相机组件并存储

        // 初始化模糊材质
        Shader blurShader = Shader.Find("Hidden/PlanarReflectionBlur");
        if (blurShader != null)
            m_BlurMaterial = new Material(blurShader) { hideFlags = HideFlags.HideAndDontSave };
        else
            Debug.LogWarning("PlanarReflection: 找不到 Hidden/PlanarReflectionBlur Shader，模糊功能将不可用");

        CreateRT();                                                                                                // 创建 RT

        RenderPipelineManager.beginCameraRendering += OnBeginCameraRendering;                                      // 添加 OnBeginCameraRendering 事件
        RenderPipelineManager.endCameraRendering += OnEndCameraRendering;                                          // 添加 OnEndCameraRendering 事件
    }

    /// <summary>
    /// 根据当前配置创建/重建 RT，并将其注册到全局 Shader 属性
    /// </summary>
    private void CreateRT()
    {
        // 释放旧 RT
        ReleaseRT();

        int height = (int)rtResolution;
        // 以枚举值作为高度，按屏幕宽高比计算宽度，避免正方形 RT 在宽屏下产生横向拉伸
        int width = Mathf.RoundToInt(height * (float)Screen.width / Screen.height);
        RenderTextureFormat format = enableHDR ? RenderTextureFormat.DefaultHDR : RenderTextureFormat.Default;    // HDR 开启则使用 ARGBHalf（fp16），否则 ARGB32

        reflectionRT = RenderTexture.GetTemporary(width, height, 0, format);                                      // 创建反射相机 RT
        reflectionRT.name = "ReflectionRT";

        // 模糊中间 RT（无深度，同格式）
        m_BlurTempRT = RenderTexture.GetTemporary(width, height, 0, format);
        m_BlurTempRT.name = "ReflectionBlurTempRT";

        // 初始将 reflectionRT 注册到全局，模糊启用后会在 endCameraRendering 中更新
        reflectionRT.SetGlobalShaderProperty("_ReflectionRT");

        // 记录当前配置
        m_LastHDR = enableHDR;
        m_LastResolution = rtResolution;
    }

    private void ReleaseRT()
    {
        if (reflectionRT != null)
        {
            RenderTexture.ReleaseTemporary(reflectionRT);
            reflectionRT = null;
        }
        if (m_BlurTempRT != null)
        {
            RenderTexture.ReleaseTemporary(m_BlurTempRT);
            m_BlurTempRT = null;
        }
    }

    void OnBeginCameraRendering(ScriptableRenderContext context, Camera camera)
    {
        if (!Application.isPlaying) return;
        if (camera == reflectionCamera)
        {
            // 检测 Inspector 参数变化，实时重建 RT
            if (m_LastHDR != enableHDR || m_LastResolution != rtResolution)
            {
                CreateRT();
            }

            camera.CopyFrom(Camera.main);                                                                          // 复制主相机参数
            camera.allowHDR = enableHDR;                                                                           // 根据开关决定反射相机是否启用 HDR
            camera.clearFlags = CameraClearFlags.SolidColor;                                                       // 设置天空盒背景为纯色
            camera.backgroundColor = Color.clear;                                                                  // 强制设置天空盒背景为 0000
            camera.targetTexture = reflectionRT;                                                                   // 将 RT 赋予相机
            camera.cullingMask = LayerMask.GetMask("Reflection");                                                  // 设置相机渲染层级
            GL.invertCulling = true;                                                                               // 反射相机开启剔除翻转

            // 构建平面反射矩阵（沿 Y 轴镜像）
            Matrix4x4 reflectionMatrix = Matrix4x4.identity;
            Vector3 N = new Vector3(0, 1, 0);                                                                      // 平面法线方向
            float ODotN = 2 * Vector3.Dot(transform.forward, N);                                                   // 2*dot(O,N)
            reflectionMatrix.m00 = 1 - 2 * N.x * N.x;
            reflectionMatrix.m01 = -2 * N.x * N.y;
            reflectionMatrix.m02 = -2 * N.x * N.z;
            reflectionMatrix.m03 = ODotN * N.x;
            reflectionMatrix.m10 = -2 * N.x * N.y;
            reflectionMatrix.m11 = 1 - 2 * N.y * N.y;
            reflectionMatrix.m12 = -2 * N.y * N.z;
            reflectionMatrix.m13 = ODotN * N.y;
            reflectionMatrix.m20 = -2 * N.x * N.z;
            reflectionMatrix.m21 = -2 * N.y * N.z;
            reflectionMatrix.m22 = 1 - 2 * N.z * N.z;
            reflectionMatrix.m23 = ODotN * N.z;
            reflectionMatrix.m30 = 0;
            reflectionMatrix.m31 = 0;
            reflectionMatrix.m32 = 0;
            reflectionMatrix.m33 = 1;
            camera.worldToCameraMatrix = Camera.main.worldToCameraMatrix * reflectionMatrix;                       // 将反射矩阵加入变换
        }
    }

    void OnEndCameraRendering(ScriptableRenderContext context, Camera camera)
    {
        if (!Application.isPlaying) return;
        if (camera != reflectionCamera) return;

        // 还原剔除翻转，避免状态泄漏到后续相机（包括主相机的 Shadow Pass）
        GL.invertCulling = false;

        // 高斯模糊：反射相机渲染完毕后对 reflectionRT 执行 ping-pong 模糊
        if (blurEnabled && m_BlurMaterial != null && reflectionRT != null && m_BlurTempRT != null && blurRadius > 0f)
        {
            m_BlurMaterial.SetFloat(s_BlurRadiusID, blurRadius);

            RenderTexture src = reflectionRT;
            RenderTexture dst = m_BlurTempRT;

            for (int i = 0; i < blurIterations; i++)
            {
                // 水平模糊：src -> dst（Pass 0）
                Graphics.Blit(src, dst, m_BlurMaterial, 0);

                // 垂直模糊：dst -> src（Pass 1），结果写回 src
                Graphics.Blit(dst, src, m_BlurMaterial, 1);
            }

        // 最终结果在 reflectionRT（即 src），直接注册到全局 Shader 属性
            reflectionRT.SetGlobalShaderProperty("_ReflectionRT");
        }
        else
        {
        // 模糊关闭时直接注册原始 RT
            reflectionRT.SetGlobalShaderProperty("_ReflectionRT");
        }

    }

    void OnDestroy()
    {
        RenderPipelineManager.beginCameraRendering -= OnBeginCameraRendering;
        RenderPipelineManager.endCameraRendering -= OnEndCameraRendering;

        ReleaseRT();

        if (m_BlurMaterial != null)
        {
            CoreUtils.Destroy(m_BlurMaterial);
            m_BlurMaterial = null;
        }
    }
}