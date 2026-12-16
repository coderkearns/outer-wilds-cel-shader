using System.IO;
using UnityEditor;
using UnityEngine;

public static class BuildCelShaderBundle
{
    [MenuItem("Tools/Build Cel Shader AssetBundle")]
    public static void Build()
    {
        const string assetPath = "Assets/CelShader.shader";
        var importer = AssetImporter.GetAtPath(assetPath);
        if (importer == null) throw new FileNotFoundException("Shader asset not found", assetPath);

        importer.assetBundleName = "cel-shader";
        importer.SaveAndReimport();

        var unityRoot = Directory.GetParent(Application.dataPath).FullName;
        var bundleDirectory = Path.Combine(unityRoot, "AssetBundles");
        Directory.CreateDirectory(bundleDirectory);
        var manifest = BuildPipeline.BuildAssetBundles(bundleDirectory, BuildAssetBundleOptions.ChunkBasedCompression, BuildTarget.StandaloneWindows64);
        var bundlePath = Path.Combine(bundleDirectory, "cel-shader");
        if (manifest == null || !File.Exists(bundlePath))
            throw new IOException("Unity failed to build the Windows AssetBundle. Check the Console for build target errors.");

        var modAssets = Path.GetFullPath(Path.Combine(unityRoot, "..", "assets"));
        Directory.CreateDirectory(modAssets);
        File.Copy(bundlePath, Path.Combine(modAssets, "cel-shader"), true);
        Debug.Log("Cel Shader bundle copied to " + modAssets);
    }
}
