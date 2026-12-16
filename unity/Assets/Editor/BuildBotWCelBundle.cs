using System.IO;
using UnityEditor;
using UnityEngine;

public static class BuildBotWCelBundle
{
    [MenuItem("Tools/Build BotW Cel Shader AssetBundle")]
    public static void Build()
    {
        const string assetPath = "Assets/BotWCel.shader";
        var importer = AssetImporter.GetAtPath(assetPath);
        if (importer == null) throw new FileNotFoundException("Shader asset not found", assetPath);

        importer.assetBundleName = "botw-cel";
        importer.SaveAndReimport();

        var unityRoot = Directory.GetParent(Application.dataPath).FullName;
        var bundleDirectory = Path.Combine(unityRoot, "AssetBundles");
        Directory.CreateDirectory(bundleDirectory);
        var manifest = BuildPipeline.BuildAssetBundles(bundleDirectory, BuildAssetBundleOptions.ChunkBasedCompression, BuildTarget.StandaloneWindows64);
        var bundlePath = Path.Combine(bundleDirectory, "botw-cel");
        if (manifest == null || !File.Exists(bundlePath))
            throw new IOException("Unity failed to build the Windows AssetBundle. Check the Console for build target errors.");

        var modAssets = Path.GetFullPath(Path.Combine(unityRoot, "..", "assets"));
        Directory.CreateDirectory(modAssets);
        File.Copy(bundlePath, Path.Combine(modAssets, "botw-cel"), true);
        Debug.Log("BotW cel shader bundle copied to " + modAssets);
    }
}
