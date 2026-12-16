using OWML.Common;
using OWML.ModHelper;
using UnityEngine;

namespace BotWCelShader
{

public class BotWCelShader : ModBehaviour
{
    private AssetBundle _bundle;
    private Shader _shader;
    private BotWCelEffect _effect;
    private bool _effectEnabled = true;
    private int _bands = 4;
    private float _outlineStrength = 0.35f;
    private float _celStrength = 1f;
    private float _smoothing;

    public override void Configure(IModConfig config)
    {
        _effectEnabled = config.GetSettingsValue<bool>("Effect enabled");
        _bands = Mathf.Clamp(config.GetSettingsValue<int>("Cel bands"), 2, 6);
        _outlineStrength = Mathf.Clamp01(config.GetSettingsValue<float>("Outline strength"));
        _celStrength = Mathf.Clamp01(config.GetSettingsValue<float>("Cel strength"));
        _smoothing = Mathf.Clamp01(config.GetSettingsValue<float>("Cel smoothing"));
        _effect?.Configure(_effectEnabled, _bands, _outlineStrength, _celStrength, _smoothing);
    }

    public void Start()
    {
        _bundle = ModHelper.Assets.LoadBundle("assets/botw-cel");
        _shader = _bundle.LoadAsset<Shader>("Assets/BotWCel.shader");
        if (_shader == null)
        {
            throw new System.InvalidOperationException("BotWCel.shader is missing from assets/botw-cel.");
        }

        LoadManager.OnCompleteSceneLoad += OnCompleteSceneLoad;
        ApplyToMainCamera();
        ModHelper.Console.WriteLine("Breath of the Wild cel shading loaded.", MessageType.Success);
    }

    private void OnCompleteSceneLoad(OWScene previousScene, OWScene newScene)
    {
        ApplyToMainCamera();
    }

    private void ApplyToMainCamera()
    {
        var camera = Camera.main;
        if (camera == null) return;

        if (_effect != null && _effect.gameObject != camera.gameObject)
        {
            Destroy(_effect);
            _effect = null;
        }

        _effect = camera.GetComponent<BotWCelEffect>() ?? camera.gameObject.AddComponent<BotWCelEffect>();
        _effect.Initialize(_shader, _effectEnabled, _bands, _outlineStrength, _celStrength, _smoothing);
    }

    public void OnDestroy()
    {
        LoadManager.OnCompleteSceneLoad -= OnCompleteSceneLoad;
        if (_effect != null) Destroy(_effect);
        _bundle?.Unload(false);
    }
}

public sealed class BotWCelEffect : MonoBehaviour
{
    private Material _material;
    private bool _effectEnabled = true;

    public void Initialize(Shader shader, bool effectEnabled, int bands, float outlineStrength, float celStrength, float smoothing)
    {
        if (_material == null) _material = new Material(shader) { hideFlags = HideFlags.HideAndDontSave };
        Configure(effectEnabled, bands, outlineStrength, celStrength, smoothing);
    }

    public void Configure(bool effectEnabled, int bands, float outlineStrength, float celStrength, float smoothing)
    {
        _effectEnabled = effectEnabled;
        if (_material == null) return;
        _material.SetFloat("_Bands", bands);
        _material.SetFloat("_OutlineStrength", outlineStrength);
        _material.SetFloat("_Strength", celStrength);
        _material.SetFloat("_Smoothing", smoothing);
    }

    private void OnRenderImage(RenderTexture source, RenderTexture destination)
    {
        if (!_effectEnabled || _material == null) Graphics.Blit(source, destination);
        else Graphics.Blit(source, destination, _material);
    }

    private void OnDestroy()
    {
        if (_material != null) Destroy(_material);
    }
}
}
