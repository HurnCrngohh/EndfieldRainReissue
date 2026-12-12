// Written By Chhhhhhh_R
// email: 1284971667@qq.com
// 原作者: 框Ko
// 基于对 https://zhuanlan.zhihu.com/p/508319122 的添加

using UnityEditor;
using UnityEngine;
using System.Collections.Generic;
using System.IO;

public enum WRITETYPE
{
    VertexColor = 0,
    Tangent = 1,
    UV = 2                                                                                                                          // 新增UV通道选项
}

public class SmoothNormalTools : EditorWindow
{
    public WRITETYPE wt;
    [Range(2, 7)] public int uvChannel = 2;                                                                                         // UV通道选择器

    [MenuItem("Tools/平滑法线工具")]
    public static void ShowWindow()
    {
        EditorWindow.GetWindow(typeof(SmoothNormalTools));
    }

    void OnGUI()
    {
        GUILayout.Space(5);
        GUILayout.Label("1、请在Scene中选择需要平滑法线的物体", EditorStyles.boldLabel);
        GUILayout.Space(10);
        GUILayout.Label("2、请选择需要写入的目标通道", EditorStyles.boldLabel);
        wt = (WRITETYPE)EditorGUILayout.EnumPopup("写入目标", wt);
        
        // UV通道选择
        if (wt == WRITETYPE.UV)
        {
            uvChannel = EditorGUILayout.IntSlider("UV通道号", uvChannel, 2, 7);
        }

        GUILayout.Space(10);

        switch (wt)
        {
            case WRITETYPE.Tangent:
                GUILayout.Label("  将会把平滑后的法线写入到顶点切线中", EditorStyles.boldLabel);                                     // 写入到顶点切线
                break;
            case WRITETYPE.VertexColor:
                GUILayout.Label("  将会把平滑后的法线写入到顶点色的RGB中，A保持不变", EditorStyles.boldLabel);                         // 写入到顶点色
                break;
            case WRITETYPE.UV:
                GUILayout.Label("  将会把平滑后的法线写入到当前所选UV通道(XYZ)", EditorStyles.boldLabel);                             // 写入到UV
                break;
        }

        if (GUILayout.Button("3、平滑法线(预览效果)"))
        {
            SmoothNormalPrev(wt);
        }

        GUILayout.Label("之后可能会报Null Reference错误，");
        GUILayout.Label("需要导出Mesh并在MeshFilter中覆盖，这样才能永久保存");
        GUILayout.Space(10);
        GUILayout.Label("  会将mesh保存到Assets/SmoothNormalTools/下", EditorStyles.boldLabel);
        GUILayout.Space(5);

        if (GUILayout.Button("4、导出Mesh"))
        {
            selectMesh();
        }
    }

    public void SmoothNormalPrev(WRITETYPE wt)
    {
        if (Selection.activeGameObject == null)
        {
            Debug.LogError("请选择物体");
            return;
        }

        ProcessMeshes((mesh) =>
        {
            Vector3[] averageNormals = AverageNormal(mesh);
            WriteToMesh(mesh, averageNormals);
        });
    }

    // 顶点位置容差，用于解决浮点数精度问题
    private const float PositionTolerance = 0.0001f;
    
    // 用于字典比较的位置包装结构体
    private struct PositionKey : System.IEquatable<PositionKey>
    {
        public Vector3 pos;
        
        public PositionKey(Vector3 position)
        {
            // 量化位置以解决浮点精度问题
            this.pos = new Vector3(
                Mathf.Round(position.x / PositionTolerance) * PositionTolerance,
                Mathf.Round(position.y / PositionTolerance) * PositionTolerance,
                Mathf.Round(position.z / PositionTolerance) * PositionTolerance
            );
        }
        
        public bool Equals(PositionKey other)
        {
            return pos == other.pos;
        }
        
        public override bool Equals(object obj)
        {
            return obj is PositionKey other && Equals(other);
        }
        
        public override int GetHashCode()
        {
            // 使用量化后的整数坐标计算哈希，避免浮点精度问题
            int hashX = Mathf.RoundToInt(pos.x / PositionTolerance).GetHashCode();
            int hashY = Mathf.RoundToInt(pos.y / PositionTolerance).GetHashCode();
            int hashZ = Mathf.RoundToInt(pos.z / PositionTolerance).GetHashCode();
            return hashX ^ (hashY << 2) ^ (hashZ >> 2);
        }
    }

    public Vector3[] AverageNormal(Mesh mesh)
    {
        // 第一遍：累加所有法线（不归一化）
        var normalSumHash = new Dictionary<PositionKey, Vector3>();
        for (var j = 0; j < mesh.vertexCount; j++)
        {
            PositionKey posKey = new PositionKey(mesh.vertices[j]);
            Vector3 normal = mesh.normals[j];

            if (normalSumHash.ContainsKey(posKey))
            {
                normalSumHash[posKey] += normal;
            }
            else
            {
                normalSumHash[posKey] = normal;
            }
        }
        
        // 第二遍：归一化累加后的法线
        var averageNormalHash = new Dictionary<PositionKey, Vector3>();
        foreach (var kvp in normalSumHash)
        {
            averageNormalHash[kvp.Key] = kvp.Value.normalized;
        }

        // 第三遍：为每个顶点赋值平滑法线
        var averageNormals = new Vector3[mesh.vertexCount];
        for (var j = 0; j < mesh.vertexCount; j++)
        {
            PositionKey posKey = new PositionKey(mesh.vertices[j]);
            averageNormals[j] = averageNormalHash[posKey];
        }
        return averageNormals;
    }

    public void WriteToMesh(Mesh mesh, Vector3[] averageNormals)
    {
        switch (wt)
        {
            case WRITETYPE.Tangent:                                                                                   // 写入到切线
                Vector4[] tangents = new Vector4[mesh.vertexCount];
                for (int j = 0; j < mesh.vertexCount; j++)
                {
                    tangents[j] = new Vector4(
                        averageNormals[j].x,
                        averageNormals[j].y,
                        averageNormals[j].z,
                        0
                    );
                }
                mesh.tangents = tangents;
                break;

            case WRITETYPE.VertexColor:                                                                               // 写入到顶点色
                Color[] colors = new Color[mesh.vertexCount];
                Color[] originalColors = mesh.colors;
                for (int j = 0; j < mesh.vertexCount; j++)
                {
                    colors[j] = new Color(
                        averageNormals[j].x * 0.5f + 0.5f,
                        averageNormals[j].y * 0.5f + 0.5f,
                        averageNormals[j].z * 0.5f + 0.5f,
                        (originalColors.Length > j) ? originalColors[j].a : 1
                    );
                }
                mesh.colors = colors;
                break;

            case WRITETYPE.UV:                                                                                        // 写入到UV
                List<Vector4> uvs = new List<Vector4>();
                for (int j = 0; j < mesh.vertexCount; j++)
                {
                    uvs.Add(new Vector4(
                        averageNormals[j].x,
                        averageNormals[j].y,
                        averageNormals[j].z,
                        0
                    ));
                }
                mesh.SetUVs(uvChannel - 1, uvs);                                                               // Unity的UV通道从0开始
                break;
        }
    }

    public void selectMesh()
    {
        if (Selection.activeGameObject == null)
        {
            Debug.LogError("请选择物体");
            return;
        }

        ProcessMeshes((mesh) =>
        {
            Vector3[] averageNormals = AverageNormal(mesh);
            ExportMesh(mesh, averageNormals);
        });
    }

    void ProcessMeshes(System.Action<Mesh> processAction)
    {
        foreach (var filter in Selection.activeGameObject.GetComponentsInChildren<MeshFilter>())
        {
            if (filter.sharedMesh != null)
            {
                processAction(filter.sharedMesh);
            }
        }

        foreach (var renderer in Selection.activeGameObject.GetComponentsInChildren<SkinnedMeshRenderer>())
        {
            if (renderer.sharedMesh != null)
            {
                processAction(renderer.sharedMesh);
            }
        }
    }

    public void Copy(Mesh dest, Mesh src)
    {
        dest.Clear();
        dest.vertices = src.vertices;

        // 复制所有UV通道
        List<Vector2> uvs = new List<Vector2>();
        src.GetUVs(0, uvs);
        if (uvs.Count > 0) dest.SetUVs(0, uvs);
        
        List<Vector2> uv2s = new List<Vector2>();
        src.GetUVs(1, uv2s);
        if (uv2s.Count > 0) dest.SetUVs(1, uv2s);
        
        List<Vector2> uv3s = new List<Vector2>();
        src.GetUVs(2, uv3s);
        if (uv3s.Count > 0) dest.SetUVs(2, uv3s);
        
        List<Vector2> uv4s = new List<Vector2>();
        src.GetUVs(3, uv4s);
        if (uv4s.Count > 0) dest.SetUVs(3, uv4s);

        dest.normals = src.normals;
        dest.tangents = src.tangents;
        dest.boneWeights = src.boneWeights;
        dest.colors = src.colors;
        dest.colors32 = src.colors32;
        dest.bindposes = src.bindposes;

        dest.subMeshCount = src.subMeshCount;
        for (int i = 0; i < src.subMeshCount; i++)
        {
            dest.SetIndices(src.GetIndices(i), src.GetTopology(i), i);
        }

        dest.name = src.name;
    }

    public void ExportMesh(Mesh originalMesh, Vector3[] averageNormals)
    {
        Mesh newMesh = new Mesh();
        Copy(newMesh, originalMesh);
        WriteToMesh(newMesh, averageNormals);

        // 确保目录存在
        string savePath = "Assets/SmoothNormalTools/";
        if (!Directory.Exists(savePath))
        {
            Directory.CreateDirectory(savePath);
            AssetDatabase.Refresh();
        }

        // 生成唯一文件名
        string meshName = $"{originalMesh.name}_SMNormal_{wt}";
        if (wt == WRITETYPE.UV) meshName += uvChannel;
        string fullPath = Path.Combine(savePath, meshName + ".asset");

        AssetDatabase.CreateAsset(newMesh, fullPath);
        Debug.Log($"Mesh已保存至：{fullPath}");
    }
}