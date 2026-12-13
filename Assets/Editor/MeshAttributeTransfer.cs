using UnityEngine;
using UnityEditor;
using System.Collections.Generic;
using System.Linq;

/// <summary>
/// Mesh 属性传递工具 - 在两个 Mesh 之间传递指定属性数据
/// 支持传递：法线、切线、顶点色、UV0~UV7
/// 核心算法：通过三角面匹配建立顶点对应关系，必要时拆分顶点以保证 UV 接缝正确
/// 不破坏未选择的属性数据
/// </summary>
public class MeshAttributeTransfer : EditorWindow
{
    // ========== 匹配模式 ==========
    private enum MatchMode
    {
        TriangleMatch = 0,      // 三角面匹配 + 自动拆分顶点（最精确，推荐）
        PositionOnly = 1,       // 仅位置匹配（不拆分顶点）
        DirectCopy = 2          // 直接复制（要求顶点数相同）
    }

    // ========== Mesh 引用 ==========
    private Mesh sourceMesh;
    private Mesh targetMesh;

    // ========== 匹配模式 ==========
    private MatchMode matchMode = MatchMode.TriangleMatch;

    // ========== 传递选项 ==========
    private bool transferNormals = false;
    private bool transferTangents = false;
    private bool transferColors = false;
    private bool transferUV0 = false;
    private bool transferUV1 = false;
    private bool transferUV2 = false;
    private bool transferUV3 = false;
    private bool transferUV4 = false;
    private bool transferUV5 = false;
    private bool transferUV6 = false;
    private bool transferUV7 = false;

    // ========== 预览相关 ==========
    private PreviewRenderUtility sourcePreview;
    private PreviewRenderUtility targetPreview;
    private Vector2 sourcePreviewDir = new Vector2(120f, -20f);
    private Vector2 targetPreviewDir = new Vector2(120f, -20f);
    private float sourcePreviewZoom = 3f;
    private float targetPreviewZoom = 3f;
    private Material previewMaterial;

    // ========== 滚动位置 ==========
    private Vector2 scrollPosition;

    // ========== 日志 ==========
    private string logMessage = "";
    private MessageType logType = MessageType.None;

    [MenuItem("Tools/Mesh Attribute Transfer（Mesh属性传递工具）")]
    public static void ShowWindow()
    {
        var window = GetWindow<MeshAttributeTransfer>("Mesh 属性传递");
        window.minSize = new Vector2(600, 750);
    }

    private void OnEnable() { InitPreviewMaterial(); }
    private void OnDisable()
    {
        CleanupPreviews();
        if (previewMaterial != null) DestroyImmediate(previewMaterial);
    }

    private void InitPreviewMaterial()
    {
        if (previewMaterial == null)
        {
            // 尝试多种 Shader，兼容不同渲染管线
            Shader shader = null;
            if (shader == null) shader = Shader.Find("Universal Render Pipeline/Lit");
            if (shader == null) shader = Shader.Find("Standard");
            if (shader == null) shader = Shader.Find("Hidden/Internal-Colored");

            if (shader != null)
            {
                previewMaterial = new Material(shader);
                if (shader.name.Contains("Universal"))
                {
                    previewMaterial.SetFloat("_Smoothness", 0.3f);
                    previewMaterial.SetFloat("_Metallic", 0f);
                    previewMaterial.SetColor("_BaseColor", new Color(0.8f, 0.8f, 0.8f, 1f));
                }
                else if (shader.name == "Standard")
                {
                    previewMaterial.SetFloat("_Glossiness", 0.3f);
                    previewMaterial.SetFloat("_Metallic", 0f);
                    previewMaterial.color = new Color(0.8f, 0.8f, 0.8f, 1f);
                }
            }
        }
    }

    private void CleanupPreviews()
    {
        if (sourcePreview != null) { sourcePreview.Cleanup(); sourcePreview = null; }
        if (targetPreview != null) { targetPreview.Cleanup(); targetPreview = null; }
    }

    private void OnGUI()
    {
        scrollPosition = EditorGUILayout.BeginScrollView(scrollPosition);
        DrawHeader();
        EditorGUILayout.Space(5);
        DrawMeshFields();
        EditorGUILayout.Space(5);
        DrawMatchModeSelection();
        EditorGUILayout.Space(5);
        DrawPreviewArea();
        EditorGUILayout.Space(5);
        DrawTransferOptions();
        EditorGUILayout.Space(5);
        DrawMeshInfo();
        EditorGUILayout.Space(5);
        DrawTransferButton();
        DrawLog();
        EditorGUILayout.EndScrollView();
    }

    private void DrawHeader()
    {
        EditorGUILayout.Space(5);
        var headerStyle = new GUIStyle(EditorStyles.boldLabel) { fontSize = 16, alignment = TextAnchor.MiddleCenter };
        EditorGUILayout.LabelField("Mesh 属性传递工具", headerStyle, GUILayout.Height(30));
        EditorGUILayout.HelpBox(
            "将源 Mesh 的指定属性数据传递到目标 Mesh。\n仅修改选中的属性，不破坏其他数据。\n传递结果会保存为新的 Mesh 资产文件。",
            MessageType.Info);
    }

    private void DrawMeshFields()
    {
        EditorGUILayout.BeginVertical("box");
        EditorGUILayout.LabelField("Mesh 设置", EditorStyles.boldLabel);

        // 增加标签宽度，防止 ObjectField 遮挡标签文字
        float oldLabelWidth = EditorGUIUtility.labelWidth;
        EditorGUIUtility.labelWidth = 180;

        EditorGUI.BeginChangeCheck();
        var newSource = (Mesh)EditorGUILayout.ObjectField("源 Mesh（有数据的）", sourceMesh, typeof(Mesh), false);
        if (EditorGUI.EndChangeCheck() && newSource != sourceMesh)
        { sourceMesh = newSource; sourcePreviewZoom = CalculateAutoZoom(sourceMesh); }

        EditorGUI.BeginChangeCheck();
        var newTarget = (Mesh)EditorGUILayout.ObjectField("目标 Mesh（接收数据的）", targetMesh, typeof(Mesh), false);
        if (EditorGUI.EndChangeCheck() && newTarget != targetMesh)
        { targetMesh = newTarget; targetPreviewZoom = CalculateAutoZoom(targetMesh); }

        EditorGUIUtility.labelWidth = oldLabelWidth;
        EditorGUILayout.EndVertical();
    }

    private void DrawMatchModeSelection()
    {
        EditorGUILayout.BeginVertical("box");
        EditorGUILayout.LabelField("匹配模式", EditorStyles.boldLabel);
        matchMode = (MatchMode)EditorGUILayout.EnumPopup("顶点匹配方式", matchMode);

        switch (matchMode)
        {
            case MatchMode.TriangleMatch:
                EditorGUILayout.HelpBox(
                    "【推荐】三角面匹配 + 自动拆分顶点：\n" +
                    "通过三角面重心匹配对应面，然后按面内顶点位置建立逐面映射。\n" +
                    "如果目标 Mesh 的一个顶点在不同三角面中需要不同的源数据，\n" +
                    "会自动拆分该顶点以保证数据正确（类似 Unity 导入时的顶点拆分）。\n" +
                    "结果 Mesh 的顶点数可能会增加。\n\n" +
                    "适用于：同一模型不同版本，顶点数不同但三角面数相同。",
                    MessageType.Info);
                break;
            case MatchMode.PositionOnly:
                EditorGUILayout.HelpBox("仅基于位置匹配，不拆分顶点。UV 接缝处可能不精确。", MessageType.Info);
                break;
            case MatchMode.DirectCopy:
                EditorGUILayout.HelpBox("直接按数组顺序复制，要求顶点数相同。", MessageType.Info);
                break;
        }
        EditorGUILayout.EndVertical();
    }

    private float CalculateAutoZoom(Mesh mesh)
    {
        if (mesh == null) return 3f;
        float maxExtent = Mathf.Max(mesh.bounds.extents.x, mesh.bounds.extents.y, mesh.bounds.extents.z);
        return Mathf.Max(maxExtent * 2.5f, 1f);
    }

    private void DrawPreviewArea()
    {
        EditorGUILayout.BeginVertical("box");
        EditorGUILayout.LabelField("模型预览（鼠标拖拽旋转，滚轮缩放）", EditorStyles.boldLabel);
        EditorGUILayout.BeginHorizontal();

        EditorGUILayout.BeginVertical();
        EditorGUILayout.LabelField("源 Mesh", EditorStyles.centeredGreyMiniLabel);
        Rect r1 = GUILayoutUtility.GetRect(280, 200, GUILayout.ExpandWidth(true));
        DrawMeshPreview(r1, sourceMesh, ref sourcePreviewDir, ref sourcePreviewZoom, ref sourcePreview);
        EditorGUILayout.EndVertical();
        GUILayout.Space(5);
        EditorGUILayout.BeginVertical();
        EditorGUILayout.LabelField("目标 Mesh", EditorStyles.centeredGreyMiniLabel);
        Rect r2 = GUILayoutUtility.GetRect(280, 200, GUILayout.ExpandWidth(true));
        DrawMeshPreview(r2, targetMesh, ref targetPreviewDir, ref targetPreviewZoom, ref targetPreview);
        EditorGUILayout.EndVertical();

        EditorGUILayout.EndHorizontal();
        EditorGUILayout.EndVertical();
    }

    private void DrawMeshPreview(Rect rect, Mesh mesh, ref Vector2 dir, ref float zoom, ref PreviewRenderUtility preview)
    {
        if (Event.current.type == EventType.Repaint)
            EditorGUI.DrawRect(rect, new Color(0.2f, 0.2f, 0.2f, 1f));
        if (mesh == null) { EditorGUI.LabelField(rect, "拖入 Mesh", new GUIStyle(EditorStyles.centeredGreyMiniLabel) { normal = { textColor = Color.gray }, alignment = TextAnchor.MiddleCenter }); return; }

        int id = GUIUtility.GetControlID(FocusType.Passive);
        HandleInput(rect, ref dir, ref zoom, id);

        if (Event.current.type == EventType.Repaint)
        {
            if (preview == null) { preview = new PreviewRenderUtility(); preview.camera.fieldOfView = 30f; preview.camera.nearClipPlane = 0.01f; preview.camera.farClipPlane = 100f; }
            InitPreviewMaterial();
            preview.BeginPreview(rect, GUIStyle.none);
            var cam = preview.camera;
            cam.transform.position = Quaternion.Euler(-dir.y, -dir.x, 0) * new Vector3(0, 0, -zoom) + mesh.bounds.center;
            cam.transform.LookAt(mesh.bounds.center);

            if (preview.lights != null && preview.lights.Length > 0)
            {
                preview.lights[0].intensity = 1.0f;
                preview.lights[0].transform.rotation = Quaternion.Euler(50f, 50f, 0f);
            }

            for (int i = 0; i < mesh.subMeshCount; i++)
                preview.DrawMesh(mesh, Vector3.zero, Quaternion.identity, previewMaterial, i);

            preview.camera.Render();
            GUI.DrawTexture(rect, preview.EndPreview());
        }
    }

    private void HandleInput(Rect rect, ref Vector2 dir, ref float zoom, int id)
    {
        Event e = Event.current;
        switch (e.type)
        {
            case EventType.MouseDown: if (rect.Contains(e.mousePosition) && e.button == 0) { GUIUtility.hotControl = id; e.Use(); } break;
            case EventType.MouseDrag: if (GUIUtility.hotControl == id) { dir -= e.delta * 0.5f; dir.y = Mathf.Clamp(dir.y, -89f, 89f); e.Use(); Repaint(); } break;
            case EventType.MouseUp: if (GUIUtility.hotControl == id) { GUIUtility.hotControl = 0; e.Use(); } break;
            case EventType.ScrollWheel: if (rect.Contains(e.mousePosition)) { zoom += e.delta.y * 0.1f * zoom; zoom = Mathf.Clamp(zoom, 0.1f, 50f); e.Use(); Repaint(); } break;
        }
    }

    private void DrawTransferOptions()
    {
        EditorGUILayout.BeginVertical("box");
        EditorGUILayout.LabelField("传递属性选择", EditorStyles.boldLabel);
        EditorGUILayout.BeginHorizontal();
        EditorGUILayout.BeginVertical(GUILayout.Width(200));
        transferNormals = EditorGUILayout.ToggleLeft("法线（Normals）", transferNormals);
        transferTangents = EditorGUILayout.ToggleLeft("切线（Tangents）", transferTangents);
        transferColors = EditorGUILayout.ToggleLeft("顶点色（Vertex Colors）", transferColors);
        transferUV0 = EditorGUILayout.ToggleLeft("UV0（主纹理坐标）", transferUV0);
        transferUV1 = EditorGUILayout.ToggleLeft("UV1", transferUV1);
        transferUV2 = EditorGUILayout.ToggleLeft("UV2", transferUV2);
        EditorGUILayout.EndVertical();
        EditorGUILayout.BeginVertical(GUILayout.Width(200));
        transferUV3 = EditorGUILayout.ToggleLeft("UV3", transferUV3);
        transferUV4 = EditorGUILayout.ToggleLeft("UV4", transferUV4);
        transferUV5 = EditorGUILayout.ToggleLeft("UV5", transferUV5);
        transferUV6 = EditorGUILayout.ToggleLeft("UV6", transferUV6);
        transferUV7 = EditorGUILayout.ToggleLeft("UV7", transferUV7);
        EditorGUILayout.EndVertical();
        EditorGUILayout.EndHorizontal();
        EditorGUILayout.Space(3);
        EditorGUILayout.BeginHorizontal();
        if (GUILayout.Button("全选", GUILayout.Width(80))) SetAll(true);
        if (GUILayout.Button("全不选", GUILayout.Width(80))) SetAll(false);
        EditorGUILayout.EndHorizontal();
        EditorGUILayout.EndVertical();
    }

    private void SetAll(bool v) { transferNormals = v; transferTangents = v; transferColors = v; transferUV0 = v; transferUV1 = v; transferUV2 = v; transferUV3 = v; transferUV4 = v; transferUV5 = v; transferUV6 = v; transferUV7 = v; }

    private void DrawMeshInfo()
    {
        EditorGUILayout.BeginVertical("box");
        EditorGUILayout.LabelField("Mesh 信息", EditorStyles.boldLabel);
        EditorGUILayout.BeginHorizontal();
        EditorGUILayout.BeginVertical("helpbox", GUILayout.ExpandWidth(true));
        EditorGUILayout.LabelField("源 Mesh", EditorStyles.boldLabel);
        if (sourceMesh != null) ShowInfo(sourceMesh); else EditorGUILayout.LabelField("未指定");
        EditorGUILayout.EndVertical();
        GUILayout.Space(5);
        EditorGUILayout.BeginVertical("helpbox", GUILayout.ExpandWidth(true));
        EditorGUILayout.LabelField("目标 Mesh", EditorStyles.boldLabel);
        if (targetMesh != null) ShowInfo(targetMesh); else EditorGUILayout.LabelField("未指定");
        EditorGUILayout.EndVertical();
        EditorGUILayout.EndHorizontal();
        EditorGUILayout.EndVertical();
    }

    private void ShowInfo(Mesh m)
    {
        EditorGUILayout.LabelField($"名称: {m.name}");
        EditorGUILayout.LabelField($"顶点数: {m.vertexCount}");
        EditorGUILayout.LabelField($"三角面数: {m.triangles.Length / 3}");
        EditorGUILayout.LabelField($"子网格数: {m.subMeshCount}");
        EditorGUILayout.LabelField($"法线: {(m.normals != null && m.normals.Length > 0 ? "✓" : "✗")}");
        EditorGUILayout.LabelField($"切线: {(m.tangents != null && m.tangents.Length > 0 ? "✓" : "✗")}");
        EditorGUILayout.LabelField($"顶点色: {(m.colors != null && m.colors.Length > 0 ? "✓" : "✗")}");
        var uv = new List<Vector4>();
        for (int i = 0; i < 8; i++) { uv.Clear(); m.GetUVs(i, uv); if (uv.Count > 0) EditorGUILayout.LabelField($"UV{i}: ✓ ({uv.Count})"); }
    }

    private void DrawTransferButton()
    {
        bool has = transferNormals || transferTangents || transferColors || transferUV0 || transferUV1 || transferUV2 || transferUV3 || transferUV4 || transferUV5 || transferUV6 || transferUV7;
        bool ok = sourceMesh != null && targetMesh != null && has;

        EditorGUI.BeginDisabledGroup(!ok);
        if (GUILayout.Button("▶ 执行属性传递", new GUIStyle(GUI.skin.button) { fontSize = 14, fontStyle = FontStyle.Bold, fixedHeight = 35 }))
            Execute();
        EditorGUI.EndDisabledGroup();
        if (!ok)
        {
            string r = "";
            if (sourceMesh == null) r += "• 请指定源 Mesh\n";
            if (targetMesh == null) r += "• 请指定目标 Mesh\n";
            if (!has) r += "• 请至少选择一个属性\n";
            EditorGUILayout.HelpBox(r.TrimEnd('\n'), MessageType.Warning);
        }
    }

    private void DrawLog()
    {
        if (!string.IsNullOrEmpty(logMessage)) { EditorGUILayout.Space(3); EditorGUILayout.HelpBox(logMessage, logType); }
    }

    // ==================== 执行传递 ====================

    private void Execute()
    {
        logMessage = ""; logType = MessageType.Info;
        var errors = Validate();
        if (errors.Count > 0) { logMessage = string.Join("\n", errors); logType = MessageType.Error; return; }

        string tPath = AssetDatabase.GetAssetPath(targetMesh);
        string dir = string.IsNullOrEmpty(tPath) ? "Assets" : System.IO.Path.GetDirectoryName(tPath);
        string savePath = EditorUtility.SaveFilePanelInProject("保存传递后的 Mesh",
            (targetMesh.name ?? "Mesh") + "_Transferred", "asset", "选择保存位置", dir);
        if (string.IsNullOrEmpty(savePath)) { logMessage = "已取消。"; logType = MessageType.Warning; return; }

        try
        {
            Mesh result;
            if (matchMode == MatchMode.TriangleMatch)
            {
                result = BuildMeshWithTriangleMapping(savePath);
            }
            else
            {
                result = Instantiate(targetMesh);
                result.name = System.IO.Path.GetFileNameWithoutExtension(savePath);
                int[] mapping = (matchMode == MatchMode.DirectCopy) ? BuildDirect() : BuildPosMapping();
                ApplyTransfers(sourceMesh, result, mapping);
            }

            EditorUtility.DisplayProgressBar("Mesh 属性传递", "保存...", 0.95f);
            var existing = AssetDatabase.LoadAssetAtPath<Mesh>(savePath);
            if (existing != null) { EditorUtility.CopySerialized(result, existing); DestroyImmediate(result); }
            else AssetDatabase.CreateAsset(result, savePath);
            AssetDatabase.SaveAssets(); AssetDatabase.Refresh();
            EditorUtility.ClearProgressBar();

            var saved = AssetDatabase.LoadAssetAtPath<Mesh>(savePath);
            Selection.activeObject = saved; EditorGUIUtility.PingObject(saved);

            logMessage = $"✓ 传递完成！\n  模式: {matchMode}\n  结果顶点数: {saved.vertexCount}\n  保存路径: {savePath}";
            logType = MessageType.Info;
        }
        catch (System.Exception ex)
        {
            EditorUtility.ClearProgressBar();
            logMessage = $"✗ 失败: {ex.Message}"; logType = MessageType.Error;
            Debug.LogError($"[Mesh属性传递] {ex}");
        }
    }

    /// <summary>
    /// 核心算法：基于三角面的逐面映射 + 顶点拆分
    /// 
    /// 原理：
    /// 由于源和目标的三角面数相同（同一模型），我们通过重心匹配每对三角面。
    /// 对于每个三角面，建立源→目标的顶点对应关系。
    /// 
    /// 关键：一个目标顶点可能在不同三角面中需要不同的源顶点数据（UV接缝）。
    /// 解决方案：以源 Mesh 的拓扑为基准，重建目标 Mesh 的顶点结构。
    /// 即：结果 Mesh 的顶点数 = 源 Mesh 的顶点数，三角面索引 = 源 Mesh 的三角面索引。
    /// 目标 Mesh 的非传递属性（如位置、法线等）通过三角面对应关系从目标 Mesh 获取。
    /// </summary>
    private Mesh BuildMeshWithTriangleMapping(string savePath)
    {
        EditorUtility.DisplayProgressBar("Mesh 属性传递", "构建三角面映射...", 0.05f);

        Vector3[] srcVerts = sourceMesh.vertices;
        Vector3[] tgtVerts = targetMesh.vertices;
        int[] srcTris = sourceMesh.triangles;
        int[] tgtTris = targetMesh.triangles;

        int srcVertCount = srcVerts.Length;
        int tgtVertCount = tgtVerts.Length;
        int srcTriCount = srcTris.Length / 3;
        int tgtTriCount = tgtTris.Length / 3;

        if (srcTriCount != tgtTriCount)
        {
            Debug.LogWarning($"[Mesh属性传递] 三角面数不同（源:{srcTriCount} 目标:{tgtTriCount}），退回到位置匹配");
            var result = Instantiate(targetMesh);
            result.name = System.IO.Path.GetFileNameWithoutExtension(savePath);
            ApplyTransfers(sourceMesh, result, BuildPosMapping());
            return result;
        }

        // 步骤1：构建源三角面的重心哈希表
        float cellSize = 0.001f;
        var srcTriHash = new Dictionary<long, List<int>>();
        for (int t = 0; t < srcTriCount; t++)
        {
            Vector3 c = (srcVerts[srcTris[t * 3]] + srcVerts[srcTris[t * 3 + 1]] + srcVerts[srcTris[t * 3 + 2]]) / 3f;
            long key = HashPos(c, cellSize);
            if (!srcTriHash.ContainsKey(key)) srcTriHash[key] = new List<int>();
            srcTriHash[key].Add(t);
        }

        // 步骤2：对每个源三角面，找到匹配的目标三角面
        // srcToTgt[srcTriIdx] = tgtTriIdx
        int[] srcToTgtTri = new int[srcTriCount];
        for (int i = 0; i < srcTriCount; i++) srcToTgtTri[i] = -1;

        // 构建目标三角面的重心哈希
        var tgtTriHash = new Dictionary<long, List<int>>();
        for (int t = 0; t < tgtTriCount; t++)
        {
            Vector3 c = (tgtVerts[tgtTris[t * 3]] + tgtVerts[tgtTris[t * 3 + 1]] + tgtVerts[tgtTris[t * 3 + 2]]) / 3f;
            long key = HashPos(c, cellSize);
            if (!tgtTriHash.ContainsKey(key)) tgtTriHash[key] = new List<int>();
            tgtTriHash[key].Add(t);
        }

        // 对每个源三角面找匹配的目标三角面
        var usedTgtTris = new HashSet<int>();
        for (int st = 0; st < srcTriCount; st++)
        {
            if (st % 5000 == 0)
                EditorUtility.DisplayProgressBar("Mesh 属性传递", $"匹配三角面... ({st}/{srcTriCount})", 0.05f + 0.3f * ((float)st / srcTriCount));

            Vector3 srcCentroid = (srcVerts[srcTris[st * 3]] + srcVerts[srcTris[st * 3 + 1]] + srcVerts[srcTris[st * 3 + 2]]) / 3f;

            int bestTgt = -1;
            float bestDist = float.MaxValue;

            for (int dx = -1; dx <= 1; dx++)
            for (int dy = -1; dy <= 1; dy++)
            for (int dz = -1; dz <= 1; dz++)
            {
                long nKey = HashPosOffset(srcCentroid, cellSize, dx, dy, dz);
                if (!tgtTriHash.ContainsKey(nKey)) continue;
                foreach (int tt in tgtTriHash[nKey])
                {
                    if (usedTgtTris.Contains(tt)) continue;
                    Vector3 tc = (tgtVerts[tgtTris[tt * 3]] + tgtVerts[tgtTris[tt * 3 + 1]] + tgtVerts[tgtTris[tt * 3 + 2]]) / 3f;
                    float d = (tc - srcCentroid).sqrMagnitude;
                    if (d < bestDist) { bestDist = d; bestTgt = tt; }
                }
            }

            if (bestTgt >= 0 && bestDist < 0.0001f)
            {
                srcToTgtTri[st] = bestTgt;
                usedTgtTris.Add(bestTgt);
            }
        }

        int matchedCount = srcToTgtTri.Count(x => x >= 0);
        Debug.Log($"[Mesh属性传递] 三角面匹配: {matchedCount}/{srcTriCount}");

        // 步骤3：建立逐面的源顶点→目标顶点映射
        // 对于源 Mesh 的每个顶点，找到它在对应目标三角面中的对应目标顶点
        // srcVertToTgtVert[srcVertIdx] = tgtVertIdx
        int[] srcVertToTgtVert = new int[srcVertCount];
        for (int i = 0; i < srcVertCount; i++) srcVertToTgtVert[i] = -1;

        EditorUtility.DisplayProgressBar("Mesh 属性传递", "建立顶点映射...", 0.4f);

        for (int st = 0; st < srcTriCount; st++)
        {
            int tt = srcToTgtTri[st];
            if (tt < 0) continue;

            int si0 = srcTris[st * 3], si1 = srcTris[st * 3 + 1], si2 = srcTris[st * 3 + 2];
            int ti0 = tgtTris[tt * 3], ti1 = tgtTris[tt * 3 + 1], ti2 = tgtTris[tt * 3 + 2];

            Vector3 sp0 = srcVerts[si0], sp1 = srcVerts[si1], sp2 = srcVerts[si2];
            Vector3 tp0 = tgtVerts[ti0], tp1 = tgtVerts[ti1], tp2 = tgtVerts[ti2];

            // 用最优排列匹配三角面内的顶点
            int m0, m1, m2;
            MatchTriVerts(sp0, sp1, sp2, ti0, tp0, ti1, tp1, ti2, tp2, out m0, out m1, out m2);

            // 源顶点 si0 对应目标顶点 m0
            srcVertToTgtVert[si0] = m0;
            srcVertToTgtVert[si1] = m1;
            srcVertToTgtVert[si2] = m2;
        }

        // 对未匹配的源顶点，用最近位置回退
        int fallback = 0;
        for (int i = 0; i < srcVertCount; i++)
        {
            if (srcVertToTgtVert[i] < 0)
            {
                srcVertToTgtVert[i] = FindNearest(srcVerts[i], tgtVerts);
                fallback++;
            }
        }
        if (fallback > 0) Debug.Log($"[Mesh属性传递] {fallback} 个源顶点使用位置回退");

        // 步骤4：构建结果 Mesh
        // 结果 Mesh 的顶点数 = 源 Mesh 的顶点数
        // 结果 Mesh 的三角面 = 源 Mesh 的三角面（保持源的拓扑）
        // 对于要传递的属性：直接从源 Mesh 复制
        // 对于不传递的属性：从目标 Mesh 通过 srcVertToTgtVert 映射获取

        EditorUtility.DisplayProgressBar("Mesh 属性传递", "构建结果 Mesh...", 0.6f);

        Mesh resultMesh = new Mesh();
        resultMesh.name = System.IO.Path.GetFileNameWithoutExtension(savePath);
        if (srcVertCount > 65535) resultMesh.indexFormat = UnityEngine.Rendering.IndexFormat.UInt32;

        // 位置：从目标 Mesh 获取（通过映射）
        Vector3[] resultVerts = new Vector3[srcVertCount];
        for (int i = 0; i < srcVertCount; i++)
            resultVerts[i] = tgtVerts[srcVertToTgtVert[i]];
        resultMesh.vertices = resultVerts;

        // 三角面：使用源 Mesh 的三角面索引
        resultMesh.triangles = srcTris;

        // 子网格
        resultMesh.subMeshCount = sourceMesh.subMeshCount;
        for (int i = 0; i < sourceMesh.subMeshCount; i++)
            resultMesh.SetSubMesh(i, sourceMesh.GetSubMesh(i));

        // 法线
        if (transferNormals)
        {
            resultMesh.normals = sourceMesh.normals;
        }
        else
        {
            Vector3[] tgtNormals = targetMesh.normals;
            if (tgtNormals != null && tgtNormals.Length > 0)
            {
                Vector3[] rn = new Vector3[srcVertCount];
                for (int i = 0; i < srcVertCount; i++) rn[i] = tgtNormals[srcVertToTgtVert[i]];
                resultMesh.normals = rn;
            }
        }

        // 切线
        if (transferTangents)
        {
            resultMesh.tangents = sourceMesh.tangents;
        }
        else
        {
            Vector4[] tgtTangents = targetMesh.tangents;
            if (tgtTangents != null && tgtTangents.Length > 0)
            {
                Vector4[] rt = new Vector4[srcVertCount];
                for (int i = 0; i < srcVertCount; i++) rt[i] = tgtTangents[srcVertToTgtVert[i]];
                resultMesh.tangents = rt;
            }
        }

        // 顶点色
        if (transferColors)
        {
            resultMesh.colors = sourceMesh.colors;
        }
        else
        {
            Color[] tgtColors = targetMesh.colors;
            if (tgtColors != null && tgtColors.Length > 0)
            {
                Color[] rc = new Color[srcVertCount];
                for (int i = 0; i < srcVertCount; i++) rc[i] = tgtColors[srcVertToTgtVert[i]];
                resultMesh.colors = rc;
            }
        }

        // UV 通道
        bool[] uvFlags = { transferUV0, transferUV1, transferUV2, transferUV3, transferUV4, transferUV5, transferUV6, transferUV7 };
        for (int ch = 0; ch < 8; ch++)
        {
            EditorUtility.DisplayProgressBar("Mesh 属性传递", $"处理 UV{ch}...", 0.6f + ch * 0.04f);

            if (uvFlags[ch])
            {
                // 从源 Mesh 直接复制
                CopyUVChannel(sourceMesh, resultMesh, ch, srcVertCount);
            }
            else
            {
                // 从目标 Mesh 通过映射获取
                MapUVChannel(targetMesh, resultMesh, ch, srcVertCount, srcVertToTgtVert);
            }
        }

        // 骨骼权重
        var boneWeights = targetMesh.boneWeights;
        if (boneWeights != null && boneWeights.Length > 0)
        {
            BoneWeight[] rw = new BoneWeight[srcVertCount];
            for (int i = 0; i < srcVertCount; i++) rw[i] = boneWeights[srcVertToTgtVert[i]];
            resultMesh.boneWeights = rw;
        }

        // 绑定姿势
        resultMesh.bindposes = targetMesh.bindposes;

        // 包围盒
        resultMesh.RecalculateBounds();

        Debug.Log($"[Mesh属性传递] 结果: {resultMesh.vertexCount} 顶点, {resultMesh.triangles.Length / 3} 三角面");
        return resultMesh;
    }

    private void CopyUVChannel(Mesh src, Mesh dst, int ch, int vertCount)
    {
        var attr = GetUVAttr(ch);
        if (!src.HasVertexAttribute(attr)) return;
        int dim = src.GetVertexAttributeDimension(attr);

        switch (dim)
        {
            case 2: { var l = new List<Vector2>(); src.GetUVs(ch, l); if (l.Count == vertCount) dst.SetUVs(ch, l); } break;
            case 3: { var l = new List<Vector3>(); src.GetUVs(ch, l); if (l.Count == vertCount) dst.SetUVs(ch, l); } break;
            case 4: { var l = new List<Vector4>(); src.GetUVs(ch, l); if (l.Count == vertCount) dst.SetUVs(ch, l); } break;
        }
    }

    private void MapUVChannel(Mesh src, Mesh dst, int ch, int dstVertCount, int[] vertMap)
    {
        var attr = GetUVAttr(ch);
        if (!src.HasVertexAttribute(attr)) return;
        int dim = src.GetVertexAttributeDimension(attr);

        switch (dim)
        {
            case 2:
            {
                var s = new List<Vector2>(); src.GetUVs(ch, s); if (s.Count == 0) return;
                var r = new List<Vector2>(dstVertCount);
                for (int i = 0; i < dstVertCount; i++) { int idx = vertMap[i]; r.Add(idx >= 0 && idx < s.Count ? s[idx] : Vector2.zero); }
                dst.SetUVs(ch, r);
                break;
            }
            case 3:
            {
                var s = new List<Vector3>(); src.GetUVs(ch, s); if (s.Count == 0) return;
                var r = new List<Vector3>(dstVertCount);
                for (int i = 0; i < dstVertCount; i++) { int idx = vertMap[i]; r.Add(idx >= 0 && idx < s.Count ? s[idx] : Vector3.zero); }
                dst.SetUVs(ch, r);
                break;
            }
            case 4:
            {
                var s = new List<Vector4>(); src.GetUVs(ch, s); if (s.Count == 0) return;
                var r = new List<Vector4>(dstVertCount);
                for (int i = 0; i < dstVertCount; i++) { int idx = vertMap[i]; r.Add(idx >= 0 && idx < s.Count ? s[idx] : Vector4.zero); }
                dst.SetUVs(ch, r);
                break;
            }
        }
    }

    private void MatchTriVerts(Vector3 sp0, Vector3 sp1, Vector3 sp2,
        int ti0, Vector3 tp0, int ti1, Vector3 tp1, int ti2, Vector3 tp2,
        out int m0, out int m1, out int m2)
    {
        // 计算距离矩阵并找最优排列
        float d00 = (sp0 - tp0).sqrMagnitude, d01 = (sp0 - tp1).sqrMagnitude, d02 = (sp0 - tp2).sqrMagnitude;
        float d10 = (sp1 - tp0).sqrMagnitude, d11 = (sp1 - tp1).sqrMagnitude, d12 = (sp1 - tp2).sqrMagnitude;
        float d20 = (sp2 - tp0).sqrMagnitude, d21 = (sp2 - tp1).sqrMagnitude, d22 = (sp2 - tp2).sqrMagnitude;

        int[] tis = { ti0, ti1, ti2 };
        float best = float.MaxValue;
        int bp = 0;

        // 6 种排列
        float[] totals = {
            d00 + d11 + d22, // 0,1,2
            d00 + d12 + d21, // 0,2,1
            d01 + d10 + d22, // 1,0,2
            d01 + d12 + d20, // 1,2,0
            d02 + d10 + d21, // 2,0,1
            d02 + d11 + d20  // 2,1,0
        };
        int[,] perms = { {0,1,2}, {0,2,1}, {1,0,2}, {1,2,0}, {2,0,1}, {2,1,0} };

        for (int p = 0; p < 6; p++) { if (totals[p] < best) { best = totals[p]; bp = p; } }

        m0 = tis[perms[bp, 0]];
        m1 = tis[perms[bp, 1]];
        m2 = tis[perms[bp, 2]];
    }

    // ==================== 简单模式的映射 ====================

    private void ApplyTransfers(Mesh src, Mesh tgt, int[] map)
    {
        if (transferNormals) Transfer(src.normals, tgt, map, (m, d) => m.normals = d, Vector3.up);
        if (transferTangents) Transfer(src.tangents, tgt, map, (m, d) => m.tangents = d, new Vector4(1, 0, 0, 1));
        if (transferColors) Transfer(src.colors, tgt, map, (m, d) => m.colors = d, Color.white);
        bool[] f = { transferUV0, transferUV1, transferUV2, transferUV3, transferUV4, transferUV5, transferUV6, transferUV7 };
        for (int i = 0; i < 8; i++) if (f[i]) TransferUVSimple(src, tgt, i, map);
    }

    private void Transfer<T>(T[] src, Mesh tgt, int[] map, System.Action<Mesh, T[]> set, T def) where T : struct
    {
        if (src == null || src.Length == 0) return;
        int c = tgt.vertexCount; T[] r = new T[c];
        for (int i = 0; i < c; i++) { int idx = map[i]; r[i] = (idx >= 0 && idx < src.Length) ? src[idx] : def; }
        set(tgt, r);
    }

    private void TransferUVSimple(Mesh src, Mesh tgt, int ch, int[] map)
    {
        var attr = GetUVAttr(ch);
        if (!src.HasVertexAttribute(attr)) return;
        int dim = src.GetVertexAttributeDimension(attr);
        int c = tgt.vertexCount;

        switch (dim)
        {
            case 2: { var s = new List<Vector2>(); src.GetUVs(ch, s); if (s.Count == 0) return; var r = new List<Vector2>(c); for (int i = 0; i < c; i++) { int idx = map[i]; r.Add(idx >= 0 && idx < s.Count ? s[idx] : Vector2.zero); } tgt.SetUVs(ch, r); break; }
            case 3: { var s = new List<Vector3>(); src.GetUVs(ch, s); if (s.Count == 0) return; var r = new List<Vector3>(c); for (int i = 0; i < c; i++) { int idx = map[i]; r.Add(idx >= 0 && idx < s.Count ? s[idx] : Vector3.zero); } tgt.SetUVs(ch, r); break; }
            default: { var s = new List<Vector4>(); src.GetUVs(ch, s); if (s.Count == 0) return; var r = new List<Vector4>(c); for (int i = 0; i < c; i++) { int idx = map[i]; r.Add(idx >= 0 && idx < s.Count ? s[idx] : Vector4.zero); } tgt.SetUVs(ch, r); break; }
        }
    }

    private int[] BuildPosMapping()
    {
        Vector3[] sv = sourceMesh.vertices, tv = targetMesh.vertices;
        int tc = tv.Length; int[] map = new int[tc];
        float cs = 0.01f;
        var h = new Dictionary<long, List<int>>();
        for (int i = 0; i < sv.Length; i++) { long k = HashPos(sv[i], cs); if (!h.ContainsKey(k)) h[k] = new List<int>(); h[k].Add(i); }
        for (int i = 0; i < tc; i++)
        {
            Vector3 p = tv[i]; int best = -1; float bd = float.MaxValue;
            for (int dx = -1; dx <= 1; dx++) for (int dy = -1; dy <= 1; dy++) for (int dz = -1; dz <= 1; dz++)
            { long nk = HashPosOffset(p, cs, dx, dy, dz); if (!h.ContainsKey(nk)) continue; foreach (int idx in h[nk]) { float d = (sv[idx] - p).sqrMagnitude; if (d < bd) { bd = d; best = idx; } } }
            map[i] = best >= 0 ? best : FindNearest(p, sv);
        }
        return map;
    }

    private int[] BuildDirect()
    {
        int c = targetMesh.vertexCount, sc = sourceMesh.vertexCount;
        int[] m = new int[c]; for (int i = 0; i < c; i++) m[i] = Mathf.Min(i, sc - 1); return m;
    }

    private int FindNearest(Vector3 pos, Vector3[] verts)
    {
        float min = float.MaxValue; int idx = 0;
        for (int i = 0; i < verts.Length; i++) { float d = (verts[i] - pos).sqrMagnitude; if (d < min) { min = d; idx = i; } }
        return idx;
    }

    private List<string> Validate()
    {
        var e = new List<string>();
        if (transferNormals && (sourceMesh.normals == null || sourceMesh.normals.Length == 0)) e.Add("• 源缺少法线");
        if (transferTangents && (sourceMesh.tangents == null || sourceMesh.tangents.Length == 0)) e.Add("• 源缺少切线");
        if (transferColors && (sourceMesh.colors == null || sourceMesh.colors.Length == 0)) e.Add("• 源缺少顶点色");
        bool[] f = { transferUV0, transferUV1, transferUV2, transferUV3, transferUV4, transferUV5, transferUV6, transferUV7 };
        for (int i = 0; i < 8; i++) { if (f[i]) { var attr = GetUVAttr(i); if (!sourceMesh.HasVertexAttribute(attr)) e.Add($"• 源缺少UV{i}"); } }
        return e;
    }

    // ==================== 工具方法 ====================

    private long HashPos(Vector3 p, float cs)
    {
        int x = Mathf.RoundToInt(p.x / cs), y = Mathf.RoundToInt(p.y / cs), z = Mathf.RoundToInt(p.z / cs);
        return (long)x * 73856093L ^ (long)y * 19349663L ^ (long)z * 83492791L;
    }

    private long HashPosOffset(Vector3 p, float cs, int dx, int dy, int dz)
    {
        int x = Mathf.RoundToInt(p.x / cs) + dx, y = Mathf.RoundToInt(p.y / cs) + dy, z = Mathf.RoundToInt(p.z / cs) + dz;
        return (long)x * 73856093L ^ (long)y * 19349663L ^ (long)z * 83492791L;
    }

    private UnityEngine.Rendering.VertexAttribute GetUVAttr(int ch)
    {
        return (UnityEngine.Rendering.VertexAttribute)((int)UnityEngine.Rendering.VertexAttribute.TexCoord0 + ch);
    }
}
