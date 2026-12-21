# CGLab Minecraft 实时光影课程项目

面向 Minecraft Java 1.21.1、Forge 52.0.16 和 OptiFine HD U J1 的计算机图形学光影包项目。

## 下载和提交内容

- `dist/CGLab_v1.1.zip` 是最终可加载版本，SHA-256 为 `9f66a28a74171da0e2f4f89b3870649cd8e8224708211fc4bf616254625ae5d5`。
- `CGLab/` 是从指定最终 ZIP 提取的 190 个源码与配置文件。
- `CGLab_课程项目汇报与使用说明.docx` 是可编辑的项目汇报和安装手册。
- `CGLab_课程项目汇报与使用说明.pdf` 是对应的预览稿。
- `docs/images/` 保存项目实机截图和截图总览。
- `video/` 保存既有的雨景对比演示视频和验收记录。视频历史采集版本是 v1.0，这点已在汇报中注明。
- `dist/CGLab_Showcase_Datapack.zip` 是可选的单人创造测试场景。
- `tests/`、`ai/` 和 `tools/` 保存相应验证记录、AI 实验评估和复现脚本。

## 安装

将 `dist/CGLab_v1.1.zip` 原样复制到 Forge 1.21.1 OptiFine J1 的 `shaderpacks` 目录，在游戏“选项 → 视频设置 → 光影”中选择该 ZIP。首次使用建议选择均衡画质。

演示数据包仅用于允许命令的全新单人测试世界。它会改写特定区域方块和世界状态，不能在正式存档运行。详细操作、算法说明和限制见 Word 汇报与 PDF 预览。

## 编译检查

安装 `tools/requirements.txt` 中的编译检查依赖，在仓库根目录运行：

```powershell
python tools/validate.py
```

最终 v1.1 ZIP 对应的报告为 `tests/compile_report_final_v1.1.json`。168 组 GLSL 程序编译与链接全部通过。

## 归属与参考

项目源代码和测试工具独立编写。公开算法、着色器接口、引用及其他项目的有限参考范围见 `CGLab/REFERENCES.md`。

