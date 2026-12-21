# CGLab

独立编写的 Minecraft 计算机图形学实验光影包。精确目标环境为 Minecraft Java 1.21.1、Forge 52.0.16、OptiFine HD U J1。

默认使用原版材质，包含延迟光照、GGX PBR、PCF/近似 PCSS 阴影、屏幕空间间接光、双边滤波与时域累积、SSR、水面、体积雾、HDR 后处理，以及主副手动态光。

ZIP 顶层 shaders 目录可直接由 OptiFine 加载。完整源码、算法说明、引用、构建工具和实测记录请查阅项目根目录文档。

AI_DENOISE 是默认关闭的合成数据实验，尚未证明优于传统双边滤波。

请保留来源说明。没有打包 Bliss、Complementary、BSL、Photon 或 MakeUp 的代码、材质和图片。
