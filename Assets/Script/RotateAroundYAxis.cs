using UnityEngine;

public class RotateAroundYAxis : MonoBehaviour
{
    [Header("自转速度")]
    public float autoRotateSpeed = 30f;

    [Header("拖拽灵敏度")]
    public float dragSensitivity = 0.2f;

    [Header("是否反转方向")]
    public bool invertDrag = false;

    private bool isDragging = false;
    private Vector3 lastMousePosition;

    void Update()
    {
        if (Input.GetMouseButtonDown(0))
        {
            isDragging = true;
            lastMousePosition = Input.mousePosition;
        }

        if (Input.GetMouseButtonUp(0))
        {
            isDragging = false;
        }

        if (isDragging)
        {
            float deltaX = Input.mousePosition.x - lastMousePosition.x;

            // 根据是否反转来控制方向
            float direction = invertDrag ? -1f : 1f;
            float rotateY = deltaX * dragSensitivity * direction;

            transform.Rotate(Vector3.up, rotateY, Space.World);

            lastMousePosition = Input.mousePosition;
        }
        else
        {
            // 自转（只绕Y轴）
            transform.Rotate(Vector3.up, autoRotateSpeed * Time.deltaTime, Space.World);
        }
    }
}