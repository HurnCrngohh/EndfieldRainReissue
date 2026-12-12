Shader "Custom/L02_OutLine1"
{
    Properties
    {
        _MainTex      ("BaseMap：基础贴图", 2D) = "white" {}
        _OutLineColor ("OutLineColor：描边颜色", Color) = (1,1,1,1)
        _OutLineWidth ("OutLineWidth：描边粗细", Range(0, 1)) = 1
    }
    
    SubShader
    {
        Tags       
        { 
            "RenderPipeline"="UniversalPipeline"
            "RenderType"="Opaque" 
            "Queue"="Transparent"
        }
        LOD 100
        
        Pass
        {
            Tags{"LightMode" = "UniversalForward"}
            Stencil
            {
                Ref 2              // 给模板刷值
                Comp Always        // 始终渲染
                Pass Replace       // 通过Comp测试，且把当前的Ref值2写入Stencil Buffer中
            }

            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag

            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
            
            struct Attributes
            {
                float4 positionOS : POSITION;
                float4 color : COLOR;
                float3 normalOS   : NORMAL;
                float2 uv         : TEXCOORD0;
                float4 uv1         : TEXCOORD1;
            };
            
            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float3 normalWS   : NORMAL;
                float4 color : COLOR;
                float2 uv         : TEXCOORD0;
                float4 uv1         : TEXCOORD1;
            };
            
            CBUFFER_START(UnityPerMaterial)
            float4 _MainTex_ST;
            half4 _OutLineColor;
            float _OutLineWidth;
            CBUFFER_END
            TEXTURE2D(_MainTex); SAMPLER(sampler_MainTex);
            
            Varyings vert (Attributes v)
            {
                Varyings o;
                o.positionCS = TransformObjectToHClip(v.positionOS.xyz);
                o.normalWS = TransformObjectToWorldNormal(v.normalOS);
                o.uv = TRANSFORM_TEX(v.uv, _MainTex);
                o.uv1 = v.uv1;
                o.color = v.color;
                return o;
            }
            
            half4 frag (Varyings i) : SV_Target
            {
                float3 lightDir = normalize(_MainLightPosition.xyz);
                half halfLambert = max(0.0, dot(i.normalWS, lightDir) * 0.5 + 0.5);
                i.uv = float2(halfLambert, 0.5);
                half4 col = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, i.uv);
                return i.uv1;
            }
            ENDHLSL
        }
        
        //描边pass
        Pass
        {
            Cull Front
        
            Tags{"LightMode" = "SRPDefaultUnlit"}
             Stencil
             {
                Ref 2
                Comp NotEqual // 不相等才通过，那么相等的都会被pass，所以着色区域不会做任何渲染，因为前面着色区域Ref都是2
                Pass Keep
             }
             
            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag

            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
            
            struct Attributes
            {
                float4 positionOS : POSITION;
                float3 normalOS   : NORMAL;
                float4 color : COLOR;
            };
            
            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float4 color : COLOR;
            };
            
            CBUFFER_START(UnityPerMaterial)
            float4 _MainTex_ST;
            half4 _OutLineColor;
            float _OutLineWidth;
            CBUFFER_END
            
            Varyings vert (Attributes v)
            {
                Varyings o;
                o.color = v.color;
                //偏移顶点位置 沿着法线方向偏移
                float3 newVertex = v.positionOS.xyz + normalize(v.color * 2-1) * _OutLineWidth;
                o.positionCS = TransformObjectToHClip(newVertex);
                return o;
            }
            
            half4 frag (Varyings i) : SV_Target
            {
                //返回描边颜色
                return _OutLineColor;
            }
            ENDHLSL
        }
    }
    Fallback "Diffuse"
}
