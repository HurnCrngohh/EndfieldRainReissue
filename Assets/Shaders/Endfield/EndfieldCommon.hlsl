#ifndef ENDFIELD_COMMON_INCLUDED
#define ENDFIELD_COMMON_INCLUDED

#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

TEXTURE2D_FLOAT(_CameraDepthTexture);
SAMPLER(sampler_CameraDepthTexture);
TEXTURE2D_X_FLOAT(_PerObjectTransparentDepthTexture);
SAMPLER(sampler_PerObjectTransparentDepthTexture);

TEXTURE2D(_PerObjectScreenSpaceShadowMap);

// ==================================================================================================================================================== //
//                                                                         BRDF                                                                         //
// ==================================================================================================================================================== //
float D_DistributionGGX_Endfield(float NDotH, float roughness)
{
    float a2 = roughness * roughness;
    float NDotH2 = NDotH * NDotH;
    float numerator = a2;
    float denominator = NDotH2 * (a2 - 1.0) + 1.0;
    denominator = PI * denominator * denominator;
    return numerator / max(denominator, 0.001);
}

float GeometrySchlickGGX_Endfield(float NDotV, float roughness)
{
    float r = roughness + 1.0;
    float k = r * r / 8.0;
    float numerator = NDotV;
    float denominator = NDotV * (1.0 - k) + k;
    return numerator / max(denominator, 0.001);
}

float G_GeometrySmith_Endfield(float NDotV, float NDotL, float roughness)
{
    float ggx1 = GeometrySchlickGGX_Endfield(NDotV, roughness);
    float ggx2 = GeometrySchlickGGX_Endfield(NDotL, roughness);
    return ggx1 * ggx2;
}

float3 F_FrenelSchlick_Direct_Endfield(float NDotV, float3 F0)
{
    return F0 + (1.0 - F0) * pow(1.0 - NDotV, 5.0);
}

half3 EnvBRDFApprox_Endfield( half3 SpecularColor, half Roughness, half NoV )
{
    // [ Lazarov 2013, "Getting More Physical in Call of Duty: Black Ops II" ]
    // Adaptation to fit our G term.
    const half4 c0 = { -1, -0.0275, -0.572, 0.022 };
    const half4 c1 = { 1, 0.0425, 1.04, -0.04 };
    half4 r = Roughness * c0 + c1;
    half a004 = min( r.x * r.x, exp2( -9.28 * NoV ) ) * r.x + r.y;
    half2 AB = half2( -1.04, 1.04 ) * a004 + r.zw;

    // Anything less than 2% is physically impossible and is instead considered to be shadowing
    // Note: this is needed for the 'specular' show flag to work, since it uses a SpecularColor of 0
    AB.y *= saturate( 50.0 * SpecularColor.g );

    return SpecularColor * AB.x + AB.y;
}

float GetAnisotropicSpecular(float3 sphereNormalWS, float3 halfDir, float3 anisotropicOffset, float anisotropicRange)
{
    float3 fakeTangent = normalize(cross(float3(0.0, 1.0, 0.0), sphereNormalWS));
    float3 hairBitangent = cross(sphereNormalWS, fakeTangent);
    hairBitangent = normalize(hairBitangent + anisotropicOffset);
    float bDoth = dot(hairBitangent, halfDir);
    float specularRange = pow(sqrt(saturate(1.0 - bDoth * bDoth)), anisotropicRange);
    return specularRange;
}

// IBL高光计算
float3 GetIBL(TEXTURECUBE_PARAM(_EnvMap, sampler_EnvMap), float roughness, float roughness2, float NoV, float3 F0, float3 reflectDir, half3 envColor, float envRotation, float envLightStrength)
{
    float roughness4 = roughness2 * roughness2;
    float roughness6 = roughness4 * roughness2;
    float NoV2 = NoV * NoV;
    float NoV3 = NoV2 * NoV;
    float fit_A = 3.32707 * NoV + 0.0365463;
    float fit_B = -9.04755 * NoV + 9.0632;
    float IBLspecular_brdf1 = fit_A + fit_B * roughness2;

    float fitX = 3.59685 * NoV2 - 1.36772 * NoV3 + 1.0;
    float fitY = 9.22949 * NoV3 - 16.3174 * NoV2 + 9.04401;
    float fitZ = -20.2123 * NoV3 + 19.7886 * NoV2 + 5.56589;
    float3 nvFactors = float3(fitX, fitY, fitZ);
    float IBLspecular_brdf2 = dot(nvFactors, float3(1, roughness2, roughness6));

    float IBLspecular_brdf = IBLspecular_brdf1/IBLspecular_brdf2; 

    // IBL高光函数计算继续 拟合Lut图查找部分 DFG拟合板块
    float scale_fit_part1 = dot(float2(-1.28514, 1.0), float2(NoV, 0.990440011));
    float scale_fit_part2 = dot(float2(1.0, -0.75591), float2(1.29678, NoV));
    float env_scale = dot(float2(scale_fit_part1, scale_fit_part2), float2(1, roughness2));
    float bias_fit_x = dot(float3(2.92338, 59.4188, 1.0), float3(NoV, NoV3, 1.0));
    float bias_fit_y = dot(float3(1.0, -27.0302, 222.592), float3(20.3225, NoV, NoV3));
    float bias_fit_z = dot(float3(626.130, 316.627, 1.0), float3(NoV, NoV3, 121.563004));
    float bias_denominator = dot(float3(bias_fit_x, bias_fit_y, bias_fit_z), float3(1,roughness2,roughness6));
    float env_bias = env_scale / bias_denominator;

    float3 IBLspecular_brdf_final = IBLspecular_brdf * F0 + env_bias;
    float IBLspecular_brdf_final_noF0 = IBLspecular_brdf  + env_bias;
    // 把IBL的传统预积分过程，拟合成了一个标准数学函数
    

    // IBL高光补充项 多级弹射补偿 前面是单次弹射的函数拟合
    float directionalAlbedo = IBLspecular_brdf_final_noF0;
    // 计算多级弹射补偿因子 (Kulla-Conty Approximation)
    // 目的：找回在微表面缝隙中经过多次弹射后才射出的光线
    float energyLossFactor = (1.0 - directionalAlbedo) / directionalAlbedo;
    // 补偿颜色主要受 F0 影响
    float3 ms_compensation = F0 * energyLossFactor;
    // 最终的 IBL BRDF = 基础项 + 补偿项
    // 这能显著提升粗糙材质在高光下的饱和度和亮度
    float3 final_ibl_brdf = IBLspecular_brdf_final * (1.0 + ms_compensation);

    // IBL高光 light部分获取
    reflectDir.x = -reflectDir.x;
    // reflectDir.y = -reflectDir.y;
    reflectDir.z = -reflectDir.z;

    // 旋转环境贴图
    float angle = envRotation * 0.0174532925; // 将角度转换为弧度 (PI/180)
    float s, c;
    sincos(angle, s, c); // 同时获得正弦和余弦

    float3 rotatedDir;
    rotatedDir.x = reflectDir.x * c - reflectDir.z * s; // 旋转 X
    rotatedDir.y = reflectDir.y;                       // Y 保持不变
    rotatedDir.z = reflectDir.x * s + reflectDir.z * c; // 旋转 Z
    
    float envMap_level = log2(max(0.01, roughness));
    envMap_level = envMap_level * 1.2 + 5.0;
    half3 envMap_color = SAMPLE_TEXTURECUBE_LOD(_EnvMap, sampler_EnvMap, rotatedDir, envMap_level).rgb;
    envMap_color *= envColor;
    
    // IBL高光结果获取
    return  envMap_color * final_ibl_brdf * envLightStrength ;
}

// ==================================================================================================================================================== //
//                                                                       RimLight                                                                       //
// ==================================================================================================================================================== //
float GetRimLightMask(float maskOffset, float maskSoftness, float positionWS_X, float3 normalWS, float3 rimLightDir)
{
    float rimNdotL = dot(normalWS, normalize(rimLightDir));
    float rimPosMask = smoothstep(maskOffset - maskSoftness, maskOffset + maskSoftness, positionWS_X);
    float rimDirMask = smoothstep(maskOffset - maskSoftness, maskOffset + maskSoftness, rimNdotL);
    float combinedRimMask = rimPosMask * rimDirMask;
    return combinedRimMask;
}

float GetRimLightMask(float maskOffset, float maskSoftness, float positionWS_X, float3 normalWS, float3 rimLightDir, float mask)
{
    float rimNdotL = dot(normalWS, normalize(rimLightDir));
    float rimPosMask = smoothstep(maskOffset - maskSoftness, maskOffset + maskSoftness, positionWS_X);
    float rimDirMask = smoothstep(maskOffset - maskSoftness, maskOffset + maskSoftness, rimNdotL);
    float combinedRimMask = rimPosMask * rimDirMask * mask;
    return combinedRimMask;
}

half3 GetRimLightColor(float fresnelRimOffset, float fresnelRimPower, float fresnelRimIntensity, float3 normalWS, float3 viewDirWS,
                       float depthRimOffset,  float depthRimIntensity, float depthRimLerp, float3 positionVS, float4 positionCS, half3 albedoColor, half3 rimColor,
                       float ao, float shadowAtten, float combinedRimMask)
{
    float rimLight_Fresnel = saturate(pow(saturate(1.0 - saturate(dot(normalWS.xyz, half3(viewDirWS.x + fresnelRimOffset, viewDirWS.y, viewDirWS.z)))), fresnelRimPower)) * fresnelRimIntensity;

    float3 normalVS = TransformWorldToViewDir(normalWS, true);
    float3 normalVSOffset = float3(positionVS.xy + normalVS.xy * depthRimOffset, positionVS.z);
    float4 samplePositionCS = mul(UNITY_MATRIX_P, float4(normalVSOffset, 1.0));
    float4 samplePositionVP = ComputeScreenPos(samplePositionCS);
    samplePositionVP /= samplePositionVP.w;
    float depth = positionCS.z / positionCS.w;
    float linearEyeDepth = LinearEyeDepth(depth, _ZBufferParams);
    #ifdef TRANSPARENT_HAIR
        float offsetDepth = SAMPLE_TEXTURE2D_X(_PerObjectTransparentDepthTexture, sampler_PerObjectTransparentDepthTexture, samplePositionVP.xy).r;
    #else
        float offsetDepth = SAMPLE_TEXTURE2D(_CameraDepthTexture, sampler_CameraDepthTexture, samplePositionVP.xy).r;
    #endif
    float linearEyeOffsetDepth = LinearEyeDepth(offsetDepth, _ZBufferParams);
    float rimLight_Depth = step(0.9, saturate(linearEyeOffsetDepth - linearEyeDepth)) * depthRimIntensity;

    half3 rimLight_albedo = lerp(0.25, albedoColor, depthRimLerp);
    float rimLightRange = saturate(rimLight_Depth + rimLight_Fresnel) * saturate(shadowAtten * ao) * combinedRimMask;
    half3 rimLightColor = rimLight_albedo * rimLightRange * rimColor.rgb;

    return rimLightColor;
}

// ==================================================================================================================================================== //
//                                                                        Color                                                                         //
// ==================================================================================================================================================== //
half4 SamplerRampMap(TEXTURE2D_PARAM(_RampMap, sampler_RampMap), float rampUV_U, float rampStrength)
{
    float4 rampColor_nol = SAMPLE_TEXTURE2D(_RampMap, sampler_RampMap, float2(rampUV_U, 0.5));
    float rampColor_max = max(max(rampColor_nol.x, rampColor_nol.y), rampColor_nol.z);
    float rampColor_min = min(min(rampColor_nol.x, rampColor_nol.y), rampColor_nol.z);
    float rampColor_Strength = rampColor_max - rampColor_min;
    rampColor_nol.rgb = rampColor_nol.rgb * rampColor_Strength + 1 - rampColor_Strength;
    rampColor_nol.rgb =  lerp(half3(1.0, 1.0, 1.0), rampColor_nol.rgb, rampStrength);
    return rampColor_nol;
}
// 柔光叠加
half3 BlendSoftLight(half3 base, half3 blend)
{
    return (1.0 - 2.0 * blend) * base * base + 2.0 * blend * base;
}

// 对比度调节 (中值 0.5，范围为 c)
half Contrast(half v, half c)
{
    return saturate((v - 0.5) * c + 0.5);
}

half3 GetSpecularRefine(TEXTURE2D_PARAM(_SpecularRefineMap, sampler_SpecularRefineMap), half3 brdfSpecular, float metallic, float roughness, float noh)
{
    float roughness2 = max(roughness * roughness, HALF_MIN_SQRT);
    float denom = noh * noh * (roughness2 - 1.0) + 1.0;
    float tempU = roughness2 / (denom * denom);
    float specRampPartial = tempU * (roughness2 + 1e-4);
    float specRampU = specRampPartial;
    float specRampV = (1.0 - metallic) * roughness;
    half3 var_SpecularRefineMap = SAMPLE_TEXTURE2D(_SpecularRefineMap, sampler_SpecularRefineMap, float2(specRampU, specRampV)).rgb;
    brdfSpecular *= var_SpecularRefineMap;
    return brdfSpecular;
}

// LUT采样函数 - 适用于水平条状(Strip) 3D LUT
// originalColor: 原始颜色 (线性空间或Gamma空间，取决于LUT制作方式)
// lutSize: LUT每个维度的大小 (例如32表示32x32x32的LUT)
half3 ApplyLut2D(TEXTURE2D_PARAM(_LutMap, sampler_LutMap), half3 originalColor, int lutSize)
{
    half3 color = saturate(originalColor);
    
    // LUT贴图的实际尺寸: 宽度 = lutSize * lutSize, 高度 = lutSize  (例如32x32x32的LUT -> 贴图尺寸为 1024 x 32)
    float maxIndex = (float)lutSize - 1.0;
    
    // Blue通道决定在哪两个切片之间插值
    float blueIndex = color.b * maxIndex;
    float blueFloor = floor(blueIndex);
    float blueCeil = min(blueFloor + 1.0, maxIndex);
    float blueFrac = blueIndex - blueFloor; // 两个切片之间的插值因子
    
    // 计算像素中心偏移，避免边缘采样问题  每个小格子在UV空间中的大小
    float2 texelSize = 1.0 / float2((float)lutSize * (float)lutSize, (float)lutSize);
    half2 halfTexel = 0.5 * texelSize;
    
    // 在每个切片内部，R对应X轴，G对应Y轴  UV范围需要从半个像素开始，到(1 - 半个像素)结束
    float innerU = halfTexel.x + color.r * (1.0 / (float)lutSize - texelSize.x);
    float v = halfTexel.y + color.g * (1.0 - texelSize.y);
    
    // 第一个切片的U坐标（加上切片偏移）
    float u1 = innerU + blueFloor / (float)lutSize;
    // 第二个切片的U坐标
    float u2 = innerU + blueCeil / (float)lutSize;
    
    // 采样两个相邻的Blue切片
    half3 color1 = SAMPLE_TEXTURE2D_LOD(_LutMap, sampler_LutMap, float2(u1, v), 0).rgb;
    half3 color2 = SAMPLE_TEXTURE2D_LOD(_LutMap, sampler_LutMap, float2(u2, v), 0).rgb;
    
    // 在两个切片之间线性插值
    half3 lutColor = lerp(color1, color2, blueFrac);
    
    return lutColor;
}

half3 SamplePerObjectScreenSpaceShadowMap(float4 shadowCoord)
{
    if (shadowCoord.w <= 0.0)
        return half3(1.0, 1.0, 1.0);

    shadowCoord.xy /= max(0.00001, shadowCoord.w);
    shadowCoord.xy = UnityStereoTransformScreenSpaceTex(shadowCoord.xy);
    return half3(SAMPLE_TEXTURE2D(_PerObjectScreenSpaceShadowMap, sampler_LinearClamp, shadowCoord.xy).rgb);
}

half3 SamplePerObjectScreenSpaceShadowMap(float4 shadowCoord, float2 distortion)
{
    if (shadowCoord.w <= 0.0)
        return half3(1.0, 1.0, 1.0);

    shadowCoord.xy /= max(0.00001, shadowCoord.w);
    shadowCoord.xy = UnityStereoTransformScreenSpaceTex(shadowCoord.xy) + distortion;
    return half3(SAMPLE_TEXTURE2D(_PerObjectScreenSpaceShadowMap, sampler_LinearClamp, shadowCoord.xy).rgb);
}

// ==================================================================================================================================================== //
//                                                                        Tools                                                                         //
// ==================================================================================================================================================== //
float2 GetSDFShadow(TEXTURE2D_PARAM(_SDFMap, sampler_SDFMap), half2 uv, float3 lightDir, float3 faceForwardDir, float3 faceUpDir, float3 faceRightDir, float sDFSoftness)
{
    half4 sdfRight = SAMPLE_TEXTURE2D(_SDFMap, sampler_SDFMap, uv);
    half4 sdfLeft = SAMPLE_TEXTURE2D(_SDFMap, sampler_SDFMap, float2((1.0 - uv.x), uv.y));
    float3 lightOnFacePlane = lightDir - faceUpDir * dot(lightDir, faceUpDir);
    float planeLenSq = max(dot(lightOnFacePlane, lightOnFacePlane), 1e-4);
    float3 facePlaneLightDir = lightOnFacePlane * rsqrt(planeLenSq);

    float sdf_dot = dot(facePlaneLightDir, faceForwardDir);
    float LOR = step(dot(facePlaneLightDir, faceRightDir), 0.0);
    float softShadow = sDFSoftness * 0.5;
    float4 activeSdf = lerp(sdfRight, sdfLeft, LOR);

    float frontShadow = smoothstep((sdf_dot + softShadow), max((sdf_dot - softShadow), 0.0), (1.0 - activeSdf.g));
    float dotRemap = saturate(sdf_dot + 1.0);
    float backShadow = smoothstep(min((dotRemap + softShadow), 1.0), (dotRemap - softShadow), (1.0 - activeSdf.r));

    float channelBlend = smoothstep(softShadow, -softShadow, sdf_dot);
    float sdfShaodw = min(saturate(lerp(frontShadow, backShadow, channelBlend)), 1);
    return float2(sdfShaodw, LOR);
}
half3 RotateDirection(half3 R, half degrees)
{
    float3 reflUVW = R;
    half theta = degrees * PI / 180.0f;
    half costha = cos(theta);
    half sintha = sin(theta);
    reflUVW = half3(reflUVW.x * costha - reflUVW.z * sintha, reflUVW.y, reflUVW.x * sintha + reflUVW.z * costha);
    return reflUVW;
}
 
half3 RotateDirection(half3 R, half3 degrees)
{
    float3 dir = R;
    half3 rad = degrees * PI / 180.0f;
 
    // 绕 X 轴旋转
    half cosX = cos(rad.x);
    half sinX = sin(rad.x);
    dir = half3(dir.x, dir.y * cosX - dir.z * sinX, dir.y * sinX + dir.z * cosX);
 
    // 绕 Y 轴旋转
    half cosY = cos(rad.y);
    half sinY = sin(rad.y);
    dir = half3(dir.x * cosY + dir.z * sinY, dir.y, -dir.x * sinY + dir.z * cosY);
 
    // 绕 Z 轴旋转
    half cosZ = cos(rad.z);
    half sinZ = sin(rad.z);
    dir = half3(dir.x * cosZ - dir.y * sinZ, dir.x * sinZ + dir.y * cosZ, dir.z);
 
    return dir;
}

// RG通道作为法线使用时归一化
half2 UnpackNormalRG(half4 c)
{
    return c.rg * 2.0 - 1.0;
}

// 通过法线XY通道计算Z 重建法线
half3 PackNormal(half2 xy)
{
    return half3(xy, sqrt(saturate(1.0 - dot(xy, xy))));
}

// 混合两个切线空间法线
half3 WhiteoutBlendTS(half3 n1, half3 n2)
{
    return normalize(half3(n1.xy + n2.xy, n1.z * n2.z));
}

// 混合两个世界空间法线
half3 WhiteoutBlendWS(half3 n1, half3 n2, half3 refNormal, half t)
{
    // 以 refNormal 为 Z 轴建立正交局部坐标系
    half3 upVec = abs(refNormal.y) < 0.99 ? half3(0, 1, 0) : half3(1, 0, 0);
    half3 tangent = normalize(cross(upVec, refNormal));
    half3 bitangent = cross(refNormal, tangent);

    // 转换到局部空间
    half3 n1l = half3(dot(n1, tangent), dot(n1, bitangent), dot(n1, refNormal));
    half3 n2l = half3(dot(n2, tangent), dot(n2, bitangent), dot(n2, refNormal));

    // 加权 Whiteout: n1 为基础，n2 以强度 t 作为细节层混入
    half3 blend;
    blend.xy = n1l.xy + n2l.xy * t;
    blend.z = n1l.z * lerp(1.0, n2l.z, t);
    blend = normalize(blend);

    // 转回世界空间
    return blend.x * tangent + blend.y * bitangent + blend.z * refNormal;
}

// 三面映射采样
half4 SampleTriplanar(Texture2D tex, SamplerState samp, float3 posWS, half3 normalWS, half tiling, half sharpness)
{
    half3 blendWeights = pow(abs(normalWS), sharpness);
    blendWeights = blendWeights / (blendWeights.x + blendWeights.y + blendWeights.z);

    // 显式梯度：基于世界空间位置导数选 mip，不受 _Time 偏移影响，避免纹理流动时模糊
    half3 ddxPos = ddx(posWS) * tiling;
    half3 ddyPos = ddy(posWS) * tiling;

    half4 colX = tex.SampleGrad(samp, posWS.zy * tiling, ddxPos.zy, ddyPos.zy);
    half4 colY = tex.SampleGrad(samp, posWS.xz * tiling, ddxPos.xz, ddyPos.xz);
    half4 colZ = tex.SampleGrad(samp, posWS.xy * tiling, ddxPos.xy, ddyPos.xy);

    return colX * blendWeights.x + colY * blendWeights.y + colZ * blendWeights.z;
}

// 三面映射法线采样(输出切线空间法线)
// 修复三面交界处的法线切割：分别对三个平面 unpack 并重建 Z (得到各自的切线空间法线)，
// 再用 Whiteout 方式混合(累加 xy、相乘 z)，而不是"先线性混合 RGBA、再 unpack RG"
// (后者在交界处 dot(xy,xy)>1 会被 saturate 成 Z=0，出现暗色裂缝)。
// 返回：混合后的切线空间法线(可直接 mul(TBN) 使用)；B/A(形状/相位)由 out 参数按权重混合返回。
half3 SampleTriplanarNormal(Texture2D tex, SamplerState samp, float3 posWS, half3 normalWS, half tiling, half sharpness,
                            out half shapeB, out half phaseA)
{
    half3 w = pow(abs(normalWS), sharpness);
    w = w / (w.x + w.y + w.z);

    half3 ddxPos = ddx(posWS) * tiling;
    half3 ddyPos = ddy(posWS) * tiling;

    half4 cX = tex.SampleGrad(samp, posWS.zy * tiling, ddxPos.zy, ddyPos.zy);
    half4 cY = tex.SampleGrad(samp, posWS.xz * tiling, ddxPos.xz, ddyPos.xz);
    half4 cZ = tex.SampleGrad(samp, posWS.xy * tiling, ddxPos.xy, ddyPos.xy);

    // 各平面分别 unpack 并重建 Z，得到各自的切线空间法线(每个都单位化)
    half3 nX = PackNormal(UnpackNormalRG(cX));
    half3 nY = PackNormal(UnpackNormalRG(cY));
    half3 nZ = PackNormal(UnpackNormalRG(cZ));

    // Whiteout 混合：xy 按权重累加、z 作为强度基准，最后单位化
    // 在切线空间内混合，交界处法线连续，不会出现 Z=0 的暗色裂缝
    half2 blendedXY = nX.xy * w.x + nY.xy * w.y + nZ.xy * w.z;
    half blendedZ  = nX.z * w.x + nY.z * w.y + nZ.z * w.z;
    half3 tsNormal = normalize(half3(blendedXY, max(blendedZ, 1e-3)));

    // 形状/相位为标量，按普通权重混合无接缝问题
    shapeB = cX.b * w.x + cY.b * w.y + cZ.b * w.z;
    phaseA = cX.a * w.x + cY.a * w.y + cZ.a * w.z;

    return tsNormal;
}

// ==================================================================================================================================================== //
//                                                                   Debug Output                                                                       //
// ==================================================================================================================================================== //

// 统一的调试输出函数
half4 ApplyDebugOutput(half4 finalColor, half4 albedo, half3 normal, half4 metallic, half4 roughness, half3 emissive, half3 baseDiffuse, half3 baseSpecular, half3 indirectDiffuse, half3 indirectSpecular, half3 rimlight,  half ao, half3 shadow)
{
    #ifdef _DEBUG_ALBEDO
    return albedo;
    #elif _DEBUG_NORMAL
    return half4(normal, 1.0);
    #elif _DEBUG_METALLIC
    return metallic;
    #elif _DEBUG_ROUGHNESS
    return roughness;
    #elif _DEBUG_EMISSIVE
    return half4(emissive, 1.0);
    #elif _DEBUG_DIRECT_DIFFUSE
    return half4(baseDiffuse, 1.0);
    #elif _DEBUG_DIRECT_SPECULAR
    return half4(baseSpecular, 1.0);
    #elif _DEBUG_INDIRECT_DIFFUSE
    return half4(indirectDiffuse, 1.0);
    #elif _DEBUG_INDIRECT_SPECULAR
    return half4(indirectSpecular, 1.0);
    #elif _DEBUG_RIMLIGHT
    return half4(rimlight, 1.0);
    #elif _DEBUG_AO
    return ao.rrrr;
    #elif _DEBUG_SHADOW
    return half4(shadow.rgb, 1.0);
    #else
    return finalColor;
    #endif
}

#endif
