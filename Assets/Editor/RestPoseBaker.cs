using UnityEngine;
using UnityEditor;
using System.Collections.Generic;

/// <summary>
/// Rest-Pose 数据烘焙工具（多 Mesh 统一尺度版）
/// 将蒙皮网格在静止姿势(rest pose / bind pose)下的物体空间坐标与法线，
/// 烘焙进 UV 通道，供雨痕等三面映射(triplanar)着色器在运行时使用。
///
/// 原理：
/// 蒙皮网格在顶点着色器阶段拿到的 positionOS 已经是骨骼变换后的坐标，
/// 无法在运行时还原出静止姿势坐标。而 UV 通道是静态顶点属性，不受骨骼影响，
/// 会牢牢"粘"在每个顶点上随蒙皮一起运动。
/// 因此把 rest-pose 的 mesh.vertices / mesh.normals 预烘焙进 UV，
/// 运行时读取即可获得"跟随模型、不游动、方向稳定"的三面映射坐标。
///
/// 统一尺度：
/// 角色通常由多个 Mesh(身体/头发/衣服)组成，共享同一套骨骼与物体空间。
/// 通过对所有 Mesh 计算统一的包围盒，得到一个共享的归一化尺度，
/// 使所有 Mesh 烘焙后的坐标尺度一致 → 单一 tiling 值即可覆盖全角色，
/// 且 tiling 与模型绝对大小解耦(不同体型角色可复用同一套参数)。
///
/// 默认写入：
///   UV2 (xyz) = rest-pose 物体空间坐标 (归一化后)
///   UV3 (xyz) = rest-pose 物体空间法线
/// </summary>
public class RestPoseBaker : EditorWindow
{
    // 输入 Mesh 列表
    private List<Mesh> sourceMeshes = new List<Mesh>();
    private GameObject collectRoot;

    // 通道
    private int posUVChannel = 2;
    private int normalUVChannel = 3;
    private bool bakePosition = true;
    private bool bakeNormal = true;

    // 统一尺度
    private bool normalizeScale = true;   // 归一化到统一尺度
    private bool centerToBounds = false;  // 平移到统一包围盒中心
    private float targetSize = 2.0f;      // 归一化目标尺寸(最长边映射到该值)

    private Vector2 scroll;
    private string logMessage = "";
    private MessageType logType = MessageType.None;

    [MenuItem("Tools/Rest Pose Baker（静止姿势数据烘焙）")]
    public static void ShowWindow()
    {
        var window = GetWindow<RestPoseBaker>("Rest Pose 烘焙");
        window.minSize = new Vector2(500, 640);
    }

    private void OnGUI()
    {
        scroll = EditorGUILayout.BeginScrollView(scroll);

        EditorGUILayout.Space(5);
        var headerStyle = new GUIStyle(EditorStyles.boldLabel) { fontSize = 15, alignment = TextAnchor.MiddleCenter };
        EditorGUILayout.LabelField("Rest-Pose 数据烘焙工具（多 Mesh 统一尺度）", headerStyle, GUILayout.Height(28));
        EditorGUILayout.HelpBox(
            "将蒙皮网格静止姿势(rest pose)下的物体空间坐标与法线烘焙进 UV 通道。\n" +
            "支持一次拖入多个 Mesh / 拖入角色根节点自动收集，计算统一尺度，\n" +
            "使全角色所有部件共享一套 tiling 参数。会另存为新 Mesh，不改原始资产。",
            MessageType.Info);

        DrawCollectRoot();
        DrawMeshList();
        DrawChannelOptions();
        DrawScaleOptions();
        DrawBakeButton();

        if (!string.IsNullOrEmpty(logMessage))
        {
            EditorGUILayout.Space(4);
            EditorGUILayout.HelpBox(logMessage, logType);
        }

        EditorGUILayout.EndScrollView();
    }

    private void DrawCollectRoot()
    {
        EditorGUILayout.Space(5);
        EditorGUILayout.BeginVertical("box");
        EditorGUILayout.LabelField("从节点收集 Mesh", EditorStyles.boldLabel);

        float old = EditorGUIUtility.labelWidth;
        EditorGUIUtility.labelWidth = 200;
        collectRoot = (GameObject)EditorGUILayout.ObjectField("角色根节点(可选)", collectRoot, typeof(GameObject), true);
        EditorGUIUtility.labelWidth = old;

        EditorGUILayout.BeginHorizontal();
        EditorGUI.BeginDisabledGroup(collectRoot == null);
        if (GUILayout.Button("收集所有 Mesh（含子物体）"))
            CollectMeshesFromRoot();
        EditorGUI.EndDisabledGroup();
        if (GUILayout.Button("清空列表", GUILayout.Width(90)))
            sourceMeshes.Clear();
        EditorGUILayout.EndHorizontal();

        EditorGUILayout.EndVertical();
    }

    private void CollectMeshesFromRoot()
    {
        var set = new HashSet<Mesh>();

        foreach (var smr in collectRoot.GetComponentsInChildren<SkinnedMeshRenderer>(true))
            if (smr.sharedMesh != null) set.Add(smr.sharedMesh);

        foreach (var mf in collectRoot.GetComponentsInChildren<MeshFilter>(true))
            if (mf.sharedMesh != null) set.Add(mf.sharedMesh);

        sourceMeshes = new List<Mesh>(set);
        logMessage = $"从 '{collectRoot.name}' 收集到 {sourceMeshes.Count} 个 Mesh。";
        logType = MessageType.Info;
    }

    private void DrawMeshList()
    {
        EditorGUILayout.Space(5);
        EditorGUILayout.BeginVertical("box");
        EditorGUILayout.LabelField($"Mesh 列表 ({sourceMeshes.Count})", EditorStyles.boldLabel);

        int removeIndex = -1;
        for (int i = 0; i < sourceMeshes.Count; i++)
        {
            EditorGUILayout.BeginHorizontal();
            sourceMeshes[i] = (Mesh)EditorGUILayout.ObjectField(sourceMeshes[i], typeof(Mesh), false);
            if (GUILayout.Button("✕", GUILayout.Width(24)))
                removeIndex = i;
            EditorGUILayout.EndHorizontal();
        }
        if (removeIndex >= 0)
            sourceMeshes.RemoveAt(removeIndex);

        EditorGUILayout.Space(2);
        if (GUILayout.Button("+ 添加空槽"))
            sourceMeshes.Add(null);

        EditorGUILayout.HelpBox("提示：可从 Project 窗口一次拖多个 Mesh 到空槽；重复/空项在烘焙时会自动忽略。", MessageType.None);
        EditorGUILayout.EndVertical();
    }

    private void DrawChannelOptions()
    {
        EditorGUILayout.Space(5);
        EditorGUILayout.BeginVertical("box");
        EditorGUILayout.LabelField("烘焙通道", EditorStyles.boldLabel);

        float old = EditorGUIUtility.labelWidth;
        EditorGUIUtility.labelWidth = 200;
        bakePosition = EditorGUILayout.Toggle("烘焙物体空间坐标", bakePosition);
        if (bakePosition)
            posUVChannel = EditorGUILayout.IntSlider("  坐标写入 UV 通道", posUVChannel, 1, 7);

        bakeNormal = EditorGUILayout.Toggle("烘焙物体空间法线", bakeNormal);
        if (bakeNormal)
            normalUVChannel = EditorGUILayout.IntSlider("  法线写入 UV 通道", normalUVChannel, 1, 7);
        EditorGUIUtility.labelWidth = old;

        if (bakePosition && bakeNormal && posUVChannel == normalUVChannel)
            EditorGUILayout.HelpBox("坐标与法线不能写入同一个 UV 通道！", MessageType.Error);

        EditorGUILayout.EndVertical();
    }

    private void DrawScaleOptions()
    {
        EditorGUILayout.Space(5);
        EditorGUILayout.BeginVertical("box");
        EditorGUILayout.LabelField("统一尺度（关键）", EditorStyles.boldLabel);

        float old = EditorGUIUtility.labelWidth;
        EditorGUIUtility.labelWidth = 200;
        normalizeScale = EditorGUILayout.Toggle("归一化到统一尺度", normalizeScale);
        if (normalizeScale)
        {
            centerToBounds = EditorGUILayout.Toggle("  平移到包围盒中心", centerToBounds);
            targetSize = EditorGUILayout.FloatField("  目标尺寸(最长边)", targetSize);
            targetSize = Mathf.Max(0.0001f, targetSize);
        }
        EditorGUIUtility.labelWidth = old;

        EditorGUILayout.HelpBox(
            "开启后：对列表内所有 Mesh 求统一包围盒，用同一缩放因子把坐标归一化。\n" +
            "所有部件因此共享一致的坐标尺度，全角色只需一个 tiling 值，\n" +
            "且与模型绝对大小无关(不同体型角色可复用同一套雨痕参数)。",
            MessageType.None);

        // 预览统一尺度信息
        if (normalizeScale && GetValidMeshes().Count > 0)
        {
            Bounds b = ComputeUnifiedBounds(GetValidMeshes());
            float maxExtent = Mathf.Max(b.size.x, b.size.y, b.size.z);
            float scale = maxExtent > 1e-6f ? targetSize / maxExtent : 1f;
            EditorGUILayout.LabelField($"统一包围盒尺寸: {b.size.x:F3} x {b.size.y:F3} x {b.size.z:F3}");
            EditorGUILayout.LabelField($"缩放因子: {scale:F4}");
        }

        EditorGUILayout.EndVertical();
    }

    private void DrawBakeButton()
    {
        EditorGUILayout.Space(8);

        var valid = GetValidMeshes();
        bool ok = valid.Count > 0 &&
                  (bakePosition || bakeNormal) &&
                  !(bakePosition && bakeNormal && posUVChannel == normalUVChannel);

        EditorGUI.BeginDisabledGroup(!ok);
        if (GUILayout.Button($"▶ 烘焙全部 ({valid.Count} 个 Mesh)",
            new GUIStyle(GUI.skin.button) { fontSize = 14, fontStyle = FontStyle.Bold, fixedHeight = 34 }))
            ExecuteAll(valid);
        EditorGUI.EndDisabledGroup();

        if (!ok && valid.Count == 0)
            EditorGUILayout.HelpBox("请至少添加一个有效 Mesh。", MessageType.Warning);
    }

    // ==================== 工具 ====================

    private List<Mesh> GetValidMeshes()
    {
        var result = new List<Mesh>();
        var seen = new HashSet<Mesh>();
        foreach (var m in sourceMeshes)
            if (m != null && seen.Add(m))
                result.Add(m);
        return result;
    }

    /// <summary>
    /// 对所有 Mesh 的 rest-pose 顶点计算统一包围盒。
    /// 直接用 mesh.bounds 合并即可(bounds 是 rest-pose 物体空间的)。
    /// </summary>
    private Bounds ComputeUnifiedBounds(List<Mesh> meshes)
    {
        Bounds b = meshes[0].bounds;
        for (int i = 1; i < meshes.Count; i++)
            b.Encapsulate(meshes[i].bounds);
        return b;
    }

    // ==================== 执行 ====================

    private void ExecuteAll(List<Mesh> meshes)
    {
        logMessage = "";
        logType = MessageType.Info;

        // 校验法线
        if (bakeNormal)
        {
            foreach (var m in meshes)
            {
                if (m.normals == null || m.normals.Length == 0)
                {
                    logMessage = $"Mesh '{m.name}' 没有法线数据，无法烘焙法线。请取消勾选法线，或检查该 Mesh。";
                    logType = MessageType.Error;
                    return;
                }
            }
        }

        // 计算统一尺度
        float scale = 1f;
        Vector3 center = Vector3.zero;
        if (normalizeScale)
        {
            Bounds b = ComputeUnifiedBounds(meshes);
            float maxExtent = Mathf.Max(b.size.x, b.size.y, b.size.z);
            scale = maxExtent > 1e-6f ? targetSize / maxExtent : 1f;
            if (centerToBounds) center = b.center;
        }

        // 选择保存目录
        string firstPath = AssetDatabase.GetAssetPath(meshes[0]);
        string defaultDir = string.IsNullOrEmpty(firstPath) ? "Assets" : System.IO.Path.GetDirectoryName(firstPath);
        string saveDir = EditorUtility.OpenFolderPanel("选择烘焙结果保存目录", defaultDir, "");
        if (string.IsNullOrEmpty(saveDir))
        {
            logMessage = "已取消。";
            logType = MessageType.Warning;
            return;
        }

        // 目录必须在工程内
        string projectPath = System.IO.Path.GetFullPath(Application.dataPath + "/..").Replace('\\', '/');
        string fullSaveDir = System.IO.Path.GetFullPath(saveDir).Replace('\\', '/');
        if (!fullSaveDir.StartsWith(projectPath))
        {
            logMessage = "保存目录必须在当前工程内。";
            logType = MessageType.Error;
            return;
        }
        string relDir = "Assets" + fullSaveDir.Substring(projectPath.Length + "/Assets".Length);

        int success = 0;
        try
        {
            for (int idx = 0; idx < meshes.Count; idx++)
            {
                Mesh src = meshes[idx];
                EditorUtility.DisplayProgressBar("Rest-Pose 烘焙",
                    $"处理 {src.name} ({idx + 1}/{meshes.Count})", (float)idx / meshes.Count);

                Mesh result = BakeSingle(src, scale, center);
                string savePath = AssetDatabase.GenerateUniqueAssetPath($"{relDir}/{src.name}_RestPoseBaked.asset");

                AssetDatabase.CreateAsset(result, savePath);
                success++;
            }

            AssetDatabase.SaveAssets();
            AssetDatabase.Refresh();
            EditorUtility.ClearProgressBar();

            string scaleInfo = normalizeScale ? $"统一缩放因子 {scale:F4}" : "未归一化(原始尺度)";
            logMessage = $"✓ 烘焙完成！共 {success} 个 Mesh\n" +
                         $"  {scaleInfo}\n" +
                         (bakePosition ? $"  坐标 → UV{posUVChannel}\n" : "") +
                         (bakeNormal ? $"  法线 → UV{normalUVChannel}\n" : "") +
                         $"  保存目录: {relDir}\n\n" +
                         "请把生成的 *_RestPoseBaked 逐个赋给对应的 SkinnedMeshRenderer。\n" +
                         "由于所有部件共享统一尺度，全角色只需一个 tiling 值。";
            logType = MessageType.Info;
        }
        catch (System.Exception ex)
        {
            EditorUtility.ClearProgressBar();
            logMessage = $"✗ 失败: {ex.Message}";
            logType = MessageType.Error;
            Debug.LogError($"[RestPoseBaker] {ex}");
        }
    }

    /// <summary>
    /// 对单个 Mesh 执行烘焙，返回新 Mesh(不修改原始)。
    /// </summary>
    private Mesh BakeSingle(Mesh src, float scale, Vector3 center)
    {
        Mesh result = Instantiate(src);
        result.name = src.name + "_RestPoseBaked";

        int vertCount = src.vertexCount;

        if (bakePosition)
        {
            Vector3[] verts = src.vertices;
            var uv = new List<Vector3>(vertCount);
            for (int i = 0; i < vertCount; i++)
            {
                // 统一尺度：先减去统一中心(可选)，再乘统一缩放因子
                Vector3 p = verts[i];
                if (normalizeScale)
                    p = (p - center) * scale;
                uv.Add(p);
            }
            result.SetUVs(posUVChannel, uv);
        }

        if (bakeNormal)
        {
            Vector3[] normals = src.normals;
            var uv = new List<Vector3>(vertCount);
            // 法线只表方向，不受缩放/平移影响(均匀缩放不改变方向)
            for (int i = 0; i < vertCount; i++) uv.Add(normals[i]);
            result.SetUVs(normalUVChannel, uv);
        }

        return result;
    }
}
