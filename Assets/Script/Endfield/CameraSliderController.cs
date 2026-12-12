using UnityEngine;

/// <summary>
/// 相机滑动控制器
/// 挂载在相机节点上，通过Inspector面板上的两个滑动条控制相机移动：
/// 滑条1：将相机从起始位置拉近到目标位置
/// 滑条2：在拉近基础上，沿Y轴上下移动展示细节
/// </summary>
public class CameraSliderController : MonoBehaviour
{
    [Header("终点位置")]
    [Tooltip("拉近时相机的目标X/Z位置（Y轴由下方区间控制）")]
    public Vector3 targetPosition;
    [Range(0f, 1f)]
    [Tooltip("滑条1：拉近相机 (0 = 起始位置, 1 = 终点位置)")]
    public float slider = 0f;

    [Header("垂直移动区间")]
    [Tooltip("垂直滑条为0时的Y轴位置（原终点Y值）")]
    public float targetPositionYMin = 0f;
    [Tooltip("垂直滑条为1时的Y轴位置")]
    public float targetPositionYMax = 0f;
    [Range(0f, 1f)]
    [Tooltip("滑条2：上下移动展示细节 (0=YMin, 1=YMax)，在拉近基础上叠加")]
    public float verticalSlider = 0f;

    [Header("滑动速度")]
    [Tooltip("平滑移动速度，数值越大移动越快")]
    public float smoothSpeed = 5f;

    private Vector3 startPosition;   // 起始位置（自动获取相机当前位置）
    private Vector3 currentVelocity; // 用于SmoothDamp的速度缓存
    private Vector3 destination;     // 当前目标位置

    void Start()
    {
        // 自动获取相机当前位置作为起始位置
        startPosition = transform.position;

        // 初始化目标位置为起点
        destination = startPosition;
    }

    void Update()
    {
        // 滑条1：计算拉近后的基础位置（使用 targetPositionYMin 作为终点Y）
        Vector3 targetWithYMin = new Vector3(targetPosition.x, targetPositionYMin, targetPosition.z);
        Vector3 baseDestination = Vector3.Lerp(startPosition, targetWithYMin, slider);

        // 滑条2：在基础位置Y轴上叠加垂直偏移（仅在拉近后生效，与slider成比例）
        float verticalOffset = Mathf.Lerp(0f, targetPositionYMax - targetPositionYMin, verticalSlider) * slider;

        destination = new Vector3(baseDestination.x, baseDestination.y + verticalOffset, baseDestination.z);

        // 使用SmoothDamp实现丝滑移动效果
        transform.position = Vector3.SmoothDamp(
            transform.position,
            destination,
            ref currentVelocity,
            1f / smoothSpeed
        );
    }
}