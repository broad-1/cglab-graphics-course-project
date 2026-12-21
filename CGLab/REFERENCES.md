# 参考与原创性说明

本包的 GLSL 程序、缓冲规划、材质分类、展示场景、构建工具与测试工具在本项目中独立编写。未使用其他光影包作为代码底包。

## 对其他光影的参考范围

- 本机 Bliss v2.1.2 和 Complementary Reimagined r5.10.1。查看压缩包目录、菜单配置、混合状态以及必要的兼容接口写法，借鉴效果分项和画质档位的组织。未导入其渲染函数、图像、噪声贴图或材质数据。
- BSL 官方项目介绍。参考明亮色彩、体积光、水面、泛光等功能组合。其项目声明保留权利，本项目未使用其源代码。
- Photon 官方项目介绍。参考软阴影、SSR、体积雾与 labPBR 等模块划分。未读取或复制其算法源码。
- MakeUp Ultra Fast 官方项目介绍。参考效果可选和不同设备的性能档位设计。未使用其源码。

项目功能描述仅用于了解既有技术，不能据此宣称相关算法为研究首创。

## 公开规范和经典算法

- OptiFine Shader Documentation  
  https://github.com/sp614x/optifine/blob/master/OptiFineDoc/doc/shaders.txt
- OptiFine shaders.properties specification  
  https://github.com/sp614x/optifine/blob/master/OptiFineDoc/doc/shaders.properties
- labPBR Material Standard 1.3  
  https://shaderlabs.org/wiki/LabPBR_Material_Standard
- Cook and Torrance, A Reflectance Model for Computer Graphics, 1982
- Walter et al., Microfacet Models for Refraction through Rough Surfaces, 2007
- Schlick, An Inexpensive BRDF Model for Physically-based Rendering, 1994
- Reeves et al., Rendering Antialiased Shadows with Depth Maps, 1987
- Fernando, Percentage-Closer Soft Shadows, 2005
- McGuire and Mara, Efficient GPU Screen-Space Ray Tracing, 2014
- Henyey and Greenstein, Diffuse Radiation in the Galaxy, 1941
- Narkowicz, ACES Filmic Tone Mapping Curve, 2016  
  https://knarkowicz.wordpress.com/2016/01/06/aces-filmic-tone-mapping-curve/
- BSL  
  https://modrinth.com/shader/bsl-shaders
- Photon  
  https://modrinth.com/shader/photon-shader
- MakeUp Ultra Fast  
  https://modrinth.com/shader/makeup-ultra-fast-shaders

GGX、菲涅耳、阴影比较、透射率和色调映射等使用公开数学模型。labPBR 编码与金属光学参数来自公开规范。Shader 入口名称、uniform、DRAWBUFFERS/RENDERTARGETS 和配置属性来自加载器接口。
