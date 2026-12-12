using UnityEngine;
using UnityEditor;
using System.IO;

/// <summary>
/// 将 FBX 模型中嵌入的 Animation Clip 提取为独立的 .anim 文件。
/// 使用方式：
///   1. 在 Project 窗口中右键点击 FBX 文件 → "Extract Animation Clips"
///   2. 或者选中 FBX 文件后，通过菜单栏 Assets → Extract Animation Clips
/// 提取后的 .anim 文件会保存在 FBX 同目录下的 "Animations" 子文件夹中。
/// </summary>
public static class AnimationClipExtractor
{
    [MenuItem("Assets/Extract Animation Clips", false, 50)]
    private static void ExtractAnimationClips()
    {
        Object[] selectedObjects = Selection.objects;

        if (selectedObjects == null || selectedObjects.Length == 0)
        {
            EditorUtility.DisplayDialog("提示", "请先在 Project 窗口中选择一个或多个 FBX 文件。", "确定");
            return;
        }

        int totalExtracted = 0;

        foreach (Object selectedObject in selectedObjects)
        {
            string assetPath = AssetDatabase.GetAssetPath(selectedObject);

            if (string.IsNullOrEmpty(assetPath))
                continue;

            string extension = Path.GetExtension(assetPath).ToLower();
            if (extension != ".fbx" && extension != ".dae" && extension != ".blend" && extension != ".obj")
            {
                Debug.LogWarning($"[AnimationClipExtractor] 跳过非模型文件: {assetPath}");
                continue;
            }

            totalExtracted += ExtractClipsFromAsset(assetPath);
        }

        AssetDatabase.SaveAssets();
        AssetDatabase.Refresh();

        if (totalExtracted > 0)
        {
            EditorUtility.DisplayDialog("完成", $"成功提取了 {totalExtracted} 个 Animation Clip。", "确定");
        }
        else
        {
            EditorUtility.DisplayDialog("提示", "所选文件中未找到任何 Animation Clip。", "确定");
        }
    }

    [MenuItem("Assets/Extract Animation Clips", true)]
    private static bool ExtractAnimationClipsValidation()
    {
        if (Selection.objects == null || Selection.objects.Length == 0)
            return false;

        foreach (Object obj in Selection.objects)
        {
            string path = AssetDatabase.GetAssetPath(obj);
            if (!string.IsNullOrEmpty(path))
            {
                string ext = Path.GetExtension(path).ToLower();
                if (ext == ".fbx" || ext == ".dae" || ext == ".blend")
                    return true;
            }
        }

        return false;
    }

    private static int ExtractClipsFromAsset(string assetPath)
    {
        // 获取 FBX 中所有子资产
        Object[] subAssets = AssetDatabase.LoadAllAssetsAtPath(assetPath);

        if (subAssets == null || subAssets.Length == 0)
        {
            Debug.LogWarning($"[AnimationClipExtractor] 无法加载资产: {assetPath}");
            return 0;
        }

        // 创建输出目录：FBX 同级目录下的 Animations 文件夹
        string directory = Path.GetDirectoryName(assetPath);
        string fbxName = Path.GetFileNameWithoutExtension(assetPath);
        string outputDir = Path.Combine(directory, "Animations");

        int extractedCount = 0;

        foreach (Object subAsset in subAssets)
        {
            // 只处理 AnimationClip，跳过 Unity 内置的 __preview__ 开头的预览动画
            if (subAsset is AnimationClip clip && !clip.name.StartsWith("__preview__"))
            {
                // 确保输出目录存在
                if (!AssetDatabase.IsValidFolder(outputDir))
                {
                    CreateFolderRecursive(outputDir);
                }

                // 复制 AnimationClip 为独立的 .anim 文件
                AnimationClip newClip = new AnimationClip();
                EditorUtility.CopySerialized(clip, newClip);
                newClip.name = clip.name;

                // 生成输出路径，避免文件名冲突
                string sanitizedName = SanitizeFileName(clip.name);
                string outputPath = Path.Combine(outputDir, $"{sanitizedName}.anim");
                outputPath = AssetDatabase.GenerateUniqueAssetPath(outputPath);

                AssetDatabase.CreateAsset(newClip, outputPath);
                extractedCount++;

                Debug.Log($"[AnimationClipExtractor] 已提取: {clip.name} → {outputPath}");
            }
        }

        if (extractedCount > 0)
        {
            Debug.Log($"[AnimationClipExtractor] 从 {assetPath} 中提取了 {extractedCount} 个动画片段到 {outputDir}");
        }
        else
        {
            Debug.Log($"[AnimationClipExtractor] {assetPath} 中没有找到可提取的 Animation Clip");
        }

        return extractedCount;
    }

    /// <summary>
    /// 递归创建文件夹（AssetDatabase.CreateFolder 只能创建一级）
    /// </summary>
    private static void CreateFolderRecursive(string folderPath)
    {
        // 将路径标准化为 Unity 使用的正斜杠
        folderPath = folderPath.Replace("\\", "/");

        if (AssetDatabase.IsValidFolder(folderPath))
            return;

        string parent = Path.GetDirectoryName(folderPath).Replace("\\", "/");
        if (!AssetDatabase.IsValidFolder(parent))
        {
            CreateFolderRecursive(parent);
        }

        string folderName = Path.GetFileName(folderPath);
        AssetDatabase.CreateFolder(parent, folderName);
    }

    /// <summary>
    /// 清理文件名中的非法字符
    /// </summary>
    private static string SanitizeFileName(string fileName)
    {
        char[] invalidChars = Path.GetInvalidFileNameChars();
        foreach (char c in invalidChars)
        {
            fileName = fileName.Replace(c, '_');
        }
        return fileName;
    }
}
