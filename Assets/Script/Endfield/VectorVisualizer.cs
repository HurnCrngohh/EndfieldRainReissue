using UnityEngine;

/// <summary>
/// 可视化当前物体的向量方向 (前向、右向、上向及自定义方向)
/// 在Scene视图中以彩色箭头显示，支持编辑模式和运行时。
/// </summary>
[ExecuteAlways]          // 确保在编辑模式下也执行
public class VectorVisualizer : MonoBehaviour
{
    [Header("基本轴向")]
    public bool showForward = true;
    public bool showRight = true;
    public bool showUp = true;

    [Header("显示设置")]
    public float vectorLength = 1.0f;      // 箭头长度
    public float arrowHeadSize = 0.2f;     // 箭头头部大小（相对于总长度的比例）
    public bool drawAlways = true;         // 始终绘制(true) 或 仅选中时绘制(false)

    [Header("自定义向量")]
    public CustomVector[] customVectors;   // 可添加任意方向向量

    [System.Serializable]
    public class CustomVector
    {
        public string label = "自定义";
        public Vector3 direction = Vector3.forward;
        public Color color = Color.white;
        public bool localDirection = true;  // 是否相对于物体本地坐标系
    }

    // 始终绘制（当 drawAlways = true）
    private void OnDrawGizmos()
    {
        if (!drawAlways) return;
        DrawAllVectors();
    }

    // 仅选中时绘制（当 drawAlways = false）
    private void OnDrawGizmosSelected()
    {
        if (drawAlways) return;
        DrawAllVectors();
    }

    private void DrawAllVectors()
    {
        // 如果组件未启用或物体未激活，可选：根据需求决定是否绘制
        if (!enabled) return;

        // 绘制基本轴向
        if (showForward)
            DrawArrow(transform.position, transform.forward, vectorLength, Color.blue);

        if (showRight)
            DrawArrow(transform.position, transform.right, vectorLength, Color.red);

        if (showUp)
            DrawArrow(transform.position, transform.up, vectorLength, Color.green);

        // 绘制所有自定义向量
        if (customVectors == null) return;
        foreach (var cv in customVectors)
        {
            if (cv == null) continue;
            if (cv.direction == Vector3.zero) continue;

            // 计算世界方向
            Vector3 worldDir = cv.localDirection ?
                transform.TransformDirection(cv.direction.normalized) :
                cv.direction.normalized;

            DrawArrow(transform.position, worldDir, vectorLength, cv.color);
        }
    }

    /// <summary>
    /// 绘制带箭头的线段
    /// </summary>
    /// <param name="start">起点（世界坐标）</param>
    /// <param name="direction">方向（单位向量）</param>
    /// <param name="length">线段长度</param>
    /// <param name="color">颜色</param>
    private void DrawArrow(Vector3 start, Vector3 direction, float length, Color color)
    {
        if (length <= 0.01f) return;
        if (direction == Vector3.zero) return;

        direction.Normalize();
        Vector3 end = start + direction * length;

        // 设置Gizmos颜色并画主线
        Gizmos.color = color;
        Gizmos.DrawLine(start, end);

        // 计算箭头头部大小，不超过总长度的一半（避免怪异）
        float headLen = Mathf.Min(length * arrowHeadSize, length * 0.5f);
        float wingSpan = headLen * 0.5f;

        // 计算一个与方向不平行的参考向量，用于确定箭头的侧向伸展方向
        Vector3 side = Vector3.Cross(direction, Vector3.up);
        if (side == Vector3.zero)    // 方向向上或向下时，改用 right 作为参考
            side = Vector3.Cross(direction, Vector3.right);
        side.Normalize();

        Vector3 arrowBase = end - direction * headLen;   // 箭头根部位置

        // 画两个侧翼构成 V 形箭头
        Gizmos.DrawLine(end, arrowBase + side * wingSpan);
        Gizmos.DrawLine(end, arrowBase - side * wingSpan);
    }
}