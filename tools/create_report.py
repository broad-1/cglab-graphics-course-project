from pathlib import Path

from docx import Document
from docx.enum.section import WD_SECTION
from docx.enum.table import WD_CELL_VERTICAL_ALIGNMENT
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Inches, Pt, RGBColor


ROOT = Path(__file__).resolve().parents[1]
IMAGE = ROOT / "docs" / "images"
DOCX = ROOT / "CGLab_课程项目汇报与使用说明.docx"


def shade(cell, fill):
    properties = cell._tc.get_or_add_tcPr()
    shading = OxmlElement("w:shd")
    shading.set(qn("w:fill"), fill)
    properties.append(shading)


def set_cell_text(cell, text, *, bold=False, color=None, size=9):
    cell.text = ""
    paragraph = cell.paragraphs[0]
    paragraph.paragraph_format.space_after = Pt(3)
    run = paragraph.add_run(text)
    run.bold = bold
    run.font.name = "Microsoft YaHei"
    run._element.rPr.rFonts.set(qn("w:eastAsia"), "Microsoft YaHei")
    run.font.size = Pt(size)
    if color:
        run.font.color.rgb = RGBColor.from_string(color)
    cell.vertical_alignment = WD_CELL_VERTICAL_ALIGNMENT.CENTER


def table(doc, headers, rows):
    result = doc.add_table(rows=1, cols=len(headers))
    result.style = "Table Grid"
    result.autofit = True
    for index, heading in enumerate(headers):
        set_cell_text(result.rows[0].cells[index], heading, bold=True, color="FFFFFF")
        shade(result.rows[0].cells[index], "193B4B")
    for row_index, row in enumerate(rows):
        cells = result.add_row().cells
        for index, text in enumerate(row):
            set_cell_text(cells[index], text)
            if row_index % 2 == 1:
                shade(cells[index], "F1F5F6")
    doc.add_paragraph().paragraph_format.space_after = Pt(1)
    return result


def setup_document():
    doc = Document()
    sec = doc.sections[0]
    sec.top_margin = Inches(0.68)
    sec.bottom_margin = Inches(0.68)
    sec.left_margin = Inches(0.78)
    sec.right_margin = Inches(0.78)
    styles = doc.styles
    for name in ["Normal", "Title", "Subtitle", "Heading 1", "Heading 2", "Heading 3"]:
        style = styles[name]
        style.font.name = "Microsoft YaHei"
        style._element.rPr.rFonts.set(qn("w:eastAsia"), "Microsoft YaHei")
    styles["Normal"].font.size = Pt(10.5)
    styles["Normal"].paragraph_format.line_spacing = 1.12
    styles["Normal"].paragraph_format.space_after = Pt(5)
    styles["Title"].font.size = Pt(25)
    styles["Title"].font.color.rgb = RGBColor(25, 55, 70)
    styles["Title"].paragraph_format.space_after = Pt(4)
    styles["Heading 1"].font.size = Pt(17)
    styles["Heading 1"].font.color.rgb = RGBColor(25, 70, 87)
    styles["Heading 2"].font.size = Pt(12.5)
    styles["Heading 2"].font.color.rgb = RGBColor(43, 111, 127)
    return doc


def picture(doc, filename, caption, width=6.55):
    image = doc.add_picture(str(IMAGE / filename), width=Inches(width))
    doc.paragraphs[-1].alignment = WD_ALIGN_PARAGRAPH.CENTER
    paragraph = doc.add_paragraph(caption)
    paragraph.alignment = WD_ALIGN_PARAGRAPH.CENTER
    paragraph.paragraph_format.space_after = Pt(8)
    paragraph.runs[0].italic = True
    paragraph.runs[0].font.color.rgb = RGBColor(95, 108, 115)
    paragraph.runs[0].font.size = Pt(8.5)
    return image


def add_field(paragraph, instruction):
    run = paragraph.add_run()
    begin = OxmlElement("w:fldChar")
    begin.set(qn("w:fldCharType"), "begin")
    text = OxmlElement("w:instrText")
    text.set(qn("xml:space"), "preserve")
    text.text = instruction
    separate = OxmlElement("w:fldChar")
    separate.set(qn("w:fldCharType"), "separate")
    display = OxmlElement("w:t")
    display.text = "1"
    end = OxmlElement("w:fldChar")
    end.set(qn("w:fldCharType"), "end")
    run._r.extend([begin, text, separate, display, end])


def build():
    doc = setup_document()
    doc.core_properties.title = "CGLab Minecraft 实时光影项目汇报与使用说明"
    doc.core_properties.subject = "计算机图形学课程项目提交材料"
    doc.add_paragraph("计算机图形学课程项目", style="Subtitle")
    doc.add_paragraph("CGLab 主世界实时光影包", style="Title")
    p = doc.add_paragraph("项目汇报、画面证据与安装操作手册")
    p.runs[0].font.size = Pt(14)
    p.runs[0].font.color.rgb = RGBColor(70, 94, 105)
    table(doc, ["项目资料", "内容"], [
        ["最终版本", "CGLab_v1.1.zip"],
        ["已验证环境", "Minecraft Java 1.21.1、Forge 52.0.16、OptiFine HD U J1、Java 21"],
        ["提交内容", "独立编写的 GLSL 源码、可直接加载的光影包、实测截图、演示视频、编译验证和使用说明"],
        ["成员信息", "组员姓名、学号与课程班级由项目组补填"],
    ])
    doc.add_heading("项目简介", level=1)
    doc.add_paragraph(
        "CGLab 是面向 Minecraft 主世界制作的实时光影实验项目。项目从空白着色器结构出发，"
        "使用 GLSL 编写延迟渲染和多阶段后处理，让课程中的光照、材质、阴影、反射和空间采样"
        "可以直接在可观察的三维场景中运行、对照和检查。"
    )
    picture(doc, "项目截图总览.jpg", "图 1　白天、黄昏、夜景、雨天、水面与间接光的实机截图总览")
    doc.add_heading("目录", level=1)
    for entry in [
        "一、项目背景与设计目标",
        "二、故事线与演示安排",
        "三、系统结构与核心算法",
        "四、功能截图与项目验收证据",
        "五、项目分工与复盘感想",
        "六、安装和使用说明",
        "七、编译验证、限制和参考",
        "附录　提交目录与提交前填写项",
    ]:
        doc.add_paragraph(entry, style="List Bullet")

    doc.add_heading("一、项目背景与设计目标", level=1)
    doc.add_heading("选题背景", level=2)
    doc.add_paragraph(
        "Minecraft 方块场景结构清楚，白天、夜晚、雨天、洞穴、火把和水面之间的照明差异直观，"
        "适合把计算机图形学内容转成可以实时观察的实验。原版照明能说明基本亮度变化，却较难单独观察"
        "阴影过滤、粗糙度控制、反射方向及屏幕空间采样带来的变化。"
    )
    doc.add_heading("项目目标", level=2)
    doc.add_paragraph(
        "项目以可运行、可比较、可解释为目标。运行方面，针对明确的 Forge 与 OptiFine 版本制作"
        "可以直接加载的 ZIP。比较方面，固定场景和机位展示原版与光影效果，并单独检查手持光照。"
        "解释方面，保留 GLSL 源码、算法参考、独立编译记录和可选的单人演示数据包。"
    )
    doc.add_heading("项目范围", level=2)
    doc.add_paragraph(
        "当前正式调试和画面验证集中于主世界。下界与末地入口包含专用基础环境色处理，"
        "但未作为本次验收中的完整维度效果进行实机验证。"
    )

    doc.add_heading("二、故事线与演示安排", level=1)
    doc.add_paragraph(
        "演示从白天出发，先用固定画面说明阴影和直接光，再沿同一村庄场景进入黄昏、夜间和雨天，"
        "让环境光照方向与天空变化成为可见条件。接着切换到水边展示波纹、折射与屏幕空间反射。"
        "最后进入无环境光的封闭空间，以空手、主手火把和副手火把对照手持动态光，并展示遮挡修复前后的截图。"
        "讲解时可补充反射和间接光只使用屏幕已有的深度信息这一限制。"
    )
    doc.add_heading("演示视频", level=2)
    doc.add_paragraph(
        "提交文件夹保留现有的《CGLab_实机光影对比_雨景修正版.mp4》。该视频为 "
        "1920 × 1080、30 fps、106 秒，原版与光影各占一半画面，视频记录为无音轨。"
        "已有验收记录显示视频共 3180 帧，抽样检查没有空画面，也没有解码错误。"
    )
    doc.add_paragraph(
        "视频验收记录来自 CGLab v1.0 实机采集，现随 CGLab v1.1 最终源码和光影包一起提交。"
        "它作为项目效果演示，不表述为 v1.1 专门重录的视频。"
    )

    doc.add_heading("三、系统结构与核心算法", level=1)
    table(doc, ["模块", "实现与课程对应内容"], [
        ["几何与 G-buffer", "几何着色阶段变换顶点和法线，保存线性基础颜色、八面体编码法线、粗糙度、反射率、发光和光照贴图信息，供之后的延迟阶段使用。"],
        ["延迟光照与 BRDF", "由深度重建观察空间位置，分开累加太阳直射、天空及方块补光；实现 GGX、Smith 与 Schlick 微表面模型，也提供 Phong 实验切换。"],
        ["实时软阴影", "以 shadow map 测试遮挡，采用加权 PCF 过滤。更高档位根据遮挡者深度估计采样宽度，形成近似 PCSS 软阴影。"],
        ["屏幕空间间接光和反射", "基于投影深度沿屏幕射线步进并细化交点，估计一次可见间接光和 SSR。间接光通过半分辨率缓冲、双边滤波、历史重投影和边缘感知上采样处理。"],
        ["水面与雾", "水面对法线进行波动采样，以 Fresnel 项混合折射背景与屏幕空间反射。体积雾以分段采样累计散射和透射率。"],
        ["第一人称手持光", "主手和副手分别读取物品发光等级，计算范围衰减、表面朝向和屏幕深度近似遮挡。将第一人称手部标记为独立类别，避免遮挡检测把手模型再投影为世界遮挡物。"],
        ["实验性 AI 滤波", "提供默认关闭的 10–8–1 小网络混合权重。训练集为合成邻域，测试结果 MSE 为 0.12479，双边基线为 0.12388，当前实验未证明网络优于双边滤波。"],
    ])

    doc.add_heading("四、功能截图与项目验收证据", level=1)
    picture(doc, "day.jpg", "图 2　封闭石砖空间内的火把局部照明实机截图")
    picture(doc, "sunset.jpg", "图 3　室外测试区明亮环境的实机截图")
    picture(doc, "night.jpg", "图 4　室外夜间环境光照实机截图")
    picture(doc, "rain.jpg", "图 5　室外测试区的全局光照实机截图")
    picture(doc, "water.jpg", "图 6　水池场景实机截图")
    picture(doc, "gi.jpg", "图 7　室内展示场景与照明效果实机截图")
    picture(doc, "handlight_comparison.jpg", "图 8　主手和副手火把遮挡修复前后的同机位对比")
    doc.add_heading("手持遮挡修复的量化对照", level=2)
    doc.add_paragraph(
        "项目记录的原始游戏截图为 2560 × 1494。同一暗室地面选区中，主手火把修复前后加权 sRGB"
        "码值均值为 84.46 和 84.43，副手为 84.42 和 84.38。原异常暗影边缘选区，主手修复前后为"
        "15.98 和 45.47，副手为 14.95 和 39.88。这些值是截图 sRGB 码值统计，不代表物理亮度或照度。"
    )

    doc.add_heading("五、项目分工与复盘感想", level=1)
    doc.add_paragraph(
        "现有材料没有提供组员名单和个人实际工作记录。下表按照项目目录中能核对的交付物列出建议职责，"
        "用于提交前核对和填写。请只保留与实际情况一致的行，并补入真实姓名和学号。"
    )
    table(doc, ["姓名与学号", "建议职责", "交付依据"], [
        ["待项目组填写", "项目统筹与算法整合", "CGLab/shaders/、CGLab/README.md、整体版本与技术路线"],
        ["待项目组填写", "渲染实现与质量修复", "BRDF、阴影、屏幕空间效果、G-buffer 与手持光 GLSL"],
        ["待项目组填写", "实机测试与截图", "tests/screenshots/、tests/handlight_report.json 与画面核对记录"],
        ["待项目组填写", "演示视频与展示场景", "video/、dist/CGLab_Showcase_Datapack.zip 与视频验收记录"],
        ["待项目组填写", "文档整理与提交打包", "使用说明、课程项目汇报、构建和验证记录"],
    ])
    doc.add_heading("个人与小组感想草稿", level=2)
    doc.add_paragraph(
        "这次项目让我们把图形学概念变成了可以观察和逐步排查的程序。最有价值的过程不是增加效果数量，"
        "而是在固定画面里比较预期和实际结果。手持光照测试中，环境地面的测量值基本稳定，"
        "但火把附近的暗影边缘明显改善，使我们能够进一步定位问题与屏幕深度遮挡检测有关。"
        "屏幕空间反射和间接光实现成本较低，适合课程演示，但它们受到视野范围和深度缓冲信息限制。"
        "后续测试会记录运行帧率、显卡型号、分辨率、画质档和逐个选项的效果，以便让不同设备上的结果更可复现。"
    )
    doc.add_paragraph(
        "以上为待成员按真实体验修改的汇总草稿。提交前请由组员分别补充自己的具体工作、遇到的问题和收获。"
    )

    doc.add_heading("六、安装和使用说明", level=1)
    doc.add_heading("游戏环境", level=2)
    table(doc, ["项目", "本项目已验证值"], [
        ["Minecraft Java", "1.21.1"],
        ["Forge", "52.0.16"],
        ["OptiFine", "HD U J1"],
        ["Java", "21"],
        ["材质与显卡", "原版材质用于基线测试。编译检查在 Intel OpenGL 3.3 上下文完成，游戏加载画面核对包含 NVIDIA 游戏显卡。"],
    ])
    doc.add_heading("安装光影", level=2)
    for text in [
        "确认已启动名为 1.21.1-Forge_52.0.16-OptiFine_J1 的游戏配置。",
        "将 dist/CGLab_v1.1.zip 复制到该配置的 .minecraft/shaderpacks 文件夹，保留 ZIP 格式。",
        "在游戏中依次打开“选项 → 视频设置 → 光影”，选择 CGLab_v1.1.zip。",
        "首次使用建议选择均衡画质。按 F3 查看当前实际渲染设备。",
        "如覆盖同名文件，先在游戏内切换到关闭光影，然后重新选择 CGLab_v1.1.zip。",
    ]:
        doc.add_paragraph(text, style="List Number")
    doc.add_heading("画质选项", level=2)
    table(doc, ["档位", "作用"], [
        ["快速 FAST", "降低阴影分辨率并关闭屏幕空间间接光、反射和泛光。"],
        ["均衡 BALANCED", "项目默认体验。开启 2048 级阴影、4 射线间接光、屏幕空间反射和中等步数体积雾。"],
        ["高画质 QUALITY", "提高阴影分辨率和距离、软阴影估计与反射采样步数。显卡负载相应增加。"],
        ["实验 LAB", "使用实验采样设置并可打开调试视图。"],
    ])
    doc.add_heading("光影菜单", level=2)
    doc.add_paragraph(
        "光照与阴影菜单可切换软阴影、环境补光、SSGI、PBR 和手持光。水面与反射菜单控制 SSR、"
        "水面波纹和风动。大气菜单控制体积雾。后处理菜单控制曝光、饱和度和泛光。实验菜单提供"
        "调试视图和 AI 滤波开关。AI 滤波默认关闭。FXAA 默认关闭以保留方块纹理细节。"
    )
    doc.add_heading("调试视图", level=2)
    table(doc, ["编号", "观察内容"], [
        ["0", "正常成像"],
        ["1–6", "基础颜色、法线、阴影可见性、天光和方块光、粗糙度、发光"],
        ["7", "屏幕空间间接光"],
        ["8", "时域历史累积年龄"],
        ["9", "体积雾散射"],
    ])
    doc.add_heading("演示数据包", level=2)
    doc.add_paragraph(
        "dist/CGLab_Showcase_Datapack.zip 是可选的单人创造模式展示场景。仅在允许命令的全新测试世界使用。"
        "将 ZIP 放入该世界的 datapacks 目录，在世界内运行 /reload，再运行 /datapack list 检查加载。"
        "创建命令会覆盖指定测试区块内的方块并更改时间、天气、游戏规则与玩家位置。手持实验命令也会替换手上物品。"
        "请勿在已有正式存档运行。"
    )
    table(doc, ["测试环节", "操作", "重点观察"], [
        ["明暗与光照", "/function cglab:day 后运行 /function cglab:gi", "查看无遮挡面、背光面和间接光变化。"],
        ["暗室和主手", "/function cglab:dark，再运行 /function cglab:empty 和 /function cglab:torch", "对照黑暗地面、手持照明和近处遮挡。"],
        ["副手切换", "按 F 切换主副手后重复 empty 与 torch", "比较两个手持光位置和遮挡边缘。"],
        ["水池", "运行 /function cglab:water，选择调试视图 0 或 9", "观察水面反射及雾调试结果。"],
    ])

    doc.add_heading("七、编译验证、限制和参考", level=1)
    doc.add_heading("最终版本验证", level=2)
    doc.add_paragraph(
        "本提交包逐文件取自用户指定的最终版 CGLab_v1.1.zip。最终 ZIP 与工作区源码只在 "
        "CGLab/shaders/lib/sky.glsl 发现差异。提交目录中的 CGLab 源码因此从最终 ZIP 直接提取。"
        "对提取后的源码重新编译和链接，Intel(R) RaptorLake-S Mobile Graphics Controller、OpenGL 3.3.0 "
        "环境下检查 168 个 shader program，168 项通过，0 项失败。此项验证属于编译和链接检查，不等同于每个"
        "配置和游戏维度的长时间压力测试。"
    )
    doc.add_paragraph(
        "最终光影 ZIP SHA-256：9f66a28a74171da0e2f4f89b3870649cd8e8224708211fc4bf616254625ae5d5"
    )
    doc.add_heading("功能限制", level=2)
    for item in [
        "屏幕空间反射和间接光只访问当前屏幕深度缓冲中的可见表面。屏幕外、被遮挡或尚未写入深度的物体无法提供有效交点。",
        "手持光的遮挡检测基于屏幕空间深度近似，视野外遮挡几何可能导致漏光。",
        "AI 滤波实验使用合成数据。测试集结果没有证明它优于传统双边滤波，因此默认关闭。",
        "测试记录未提供统一场景下的帧率基准或长期稳定性结论。请不要把特定电脑的流畅程度表述成所有设备的性能保证。",
        "已有雨景演示视频、游戏截图和验收日志来自 CGLab v1.0 实机采集。视频文件与最终 CGLab v1.1 光影包分开保存，报告已说明采集版本。",
    ]:
        doc.add_paragraph(item, style="List Bullet")
    doc.add_heading("原创性与参考", level=2)
    doc.add_paragraph(
        "项目 GLSL、缓冲规划、材质分类、展示场景及测试工具由项目独立编写。参考其他光影包的效果"
        "分项和画质档组织方式不代表复制其源代码。GGX、Smith、Schlick、PCF、PCSS 和屏幕空间射线步进"
        "属于公开图形学模型，本项目不将公开算法宣称为原创发明。参考资料列于 CGLab/REFERENCES.md。"
    )
    doc.add_heading("复现编译检查", level=2)
    doc.add_paragraph(
        "安装 Python 3 与 tools/requirements.txt 中的可选依赖后，在项目根目录执行："
    )
    code = doc.add_paragraph()
    code.paragraph_format.left_indent = Inches(0.22)
    run = code.add_run("python tools/validate.py")
    run.font.name = "Consolas"
    run.font.size = Pt(9)

    doc.add_heading("附录　提交目录与提交前填写项", level=1)
    table(doc, ["目录", "用途"], [
        ["CGLab/", "与指定最终 ZIP 完全一致的 190 个文件源码和光影配置。"],
        ["dist/", "最终 CGLab_v1.1.zip 和可选单人演示数据包。"],
        ["docs/images/", "用于项目汇报的实机截图。"],
        ["video/", "已有雨景对比视频及验收记录。"],
        ["tests/、ai/", "最终版编译报告、历史画面测试记录和 AI 合成数据评估。"],
        ["tools/", "生成 GLSL 入口、运行最终源码编译检查和创建汇报的脚本。"],
    ])
    for item in [
        "补上课程名称、班级、组员真实姓名、学号和提交日期。",
        "复核建议职责表与每位组员的真实贡献，增删行并修改感想草稿。",
        "如课程要求最终版本演示录像，请确认 v1.0 实拍视频可用于说明；当前随包的最终版为 v1.1。",
        "检查 GitHub 仓库中的视频是否以 Git LFS 指针和对应 LFS 对象一并提交。",
    ]:
        doc.add_paragraph(item, style="List Bullet")

    for section in doc.sections:
        footer = section.footer.paragraphs[0]
        footer.alignment = WD_ALIGN_PARAGRAPH.CENTER
        footer.add_run("CGLab 计算机图形学课程项目汇报与使用说明　")
        add_field(footer, "PAGE")
    doc.save(DOCX)
    print(DOCX)


if __name__ == "__main__":
    build()
