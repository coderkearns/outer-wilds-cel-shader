Shader "Hidden/CelShader"
{
    Properties
    {
        _MainTex ("Texture", 2D) = "white" {}
        _Bands ("Cel Bands", Float) = 4
        _OutlineStrength ("Outline Strength", Float) = 0.35
        _Strength ("Cel Strength", Float) = 1
        _Smoothing ("Cel Smoothing", Float) = 0
    }
    SubShader
    {
        Cull Off
        ZWrite Off
        ZTest Always

        Pass
        {
            CGPROGRAM
            #pragma vertex vert_img
            #pragma fragment frag
            #include "UnityCG.cginc"

            sampler2D _MainTex;
            float4 _MainTex_TexelSize;
            float _Bands;
            float _OutlineStrength;
            float _Strength;
            float _Smoothing;

            float Luminance(float3 color)
            {
                return dot(color, float3(0.2126, 0.7152, 0.0722));
            }

            fixed4 frag(v2f_img input) : SV_Target
            {
                fixed4 source = tex2D(_MainTex, input.uv);
                float3 color = source.rgb;
                float luminance = Luminance(color);
                float bandCount = max(_Bands, 2.0);
                float perceptualLuminance = pow(saturate(luminance), 1.0 / 2.2);
                float bandPosition = perceptualLuminance * (bandCount - 1.0);
                float lowerBand = floor(bandPosition);
                float hardBand = floor(bandPosition + 0.5);
                float smoothedBand = lowerBand + smoothstep(0.0, 1.0, frac(bandPosition));
                float bandedPerceptual = lerp(hardBand, smoothedBand, saturate(_Smoothing)) / (bandCount - 1.0);
                float bandedLuminance = pow(bandedPerceptual, 2.2);
                float celLuminance = max(lerp(luminance, bandedLuminance, 0.65), luminance * 0.9);
                float3 celColor = saturate(color * (celLuminance / max(luminance, 0.001)));
                float3 tint = lerp(float3(0.94, 0.97, 1.02), float3(1.02, 1.02, 0.98), bandedPerceptual);
                celColor = saturate(celColor * tint);

                float2 texel = _MainTex_TexelSize.xy;
                float center = luminance;
                float contrast = max(
                    max(abs(center - Luminance(tex2D(_MainTex, input.uv + float2(texel.x, 0)).rgb)),
                        abs(center - Luminance(tex2D(_MainTex, input.uv - float2(texel.x, 0)).rgb))),
                    max(abs(center - Luminance(tex2D(_MainTex, input.uv + float2(0, texel.y)).rgb)),
                        abs(center - Luminance(tex2D(_MainTex, input.uv - float2(0, texel.y)).rgb))));
                float outline = smoothstep(0.12, 0.24, contrast) * saturate(_OutlineStrength);
                celColor = lerp(celColor, celColor * float3(0.28, 0.31, 0.39), outline);

                return fixed4(lerp(color, celColor, saturate(_Strength)), source.a);
            }
            ENDCG
        }
    }
}
