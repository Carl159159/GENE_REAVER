# 适应者图鉴 · Adaptation Atlas

**一款用物种部件组装嵌合体的 2D 单机回合制游戏。** 从一具犬型基底开始，在图鉴里观察真实物种，在隔离舱里改造身体，再带着新配装挑战三个生境。

[下载 Windows 试玩版](https://github.com/Carl159159/-/releases/download/v0.1.0/AdaptationAtlas-Windows-x64.exe) · [观看宣传片](https://github.com/Carl159159/-/releases/download/v0.1.0/AdaptationAtlas-Trailer-1080p.mp4) · [查看发布文件](https://github.com/Carl159159/-/releases/tag/v0.1.0)

![《适应者图鉴》宣传片封面](docs/images/cover.jpg)

> 世界毁了，所有人都想修好它。我只想造一个王。

大崩塌之后，废土上的物种开始互相借用身体。玩家扮演一名被研究院除名的生物学家，在湿地实验室中研究一册来历不明的图鉴。灰狼的头、北极狐的冬绒、河狸的舵尾，都可以成为同一具身体的一部分。图鉴以照片、学名和观察提示介绍真实动物，部件装配、适应评分与跨物种变身是游戏中的幻想设定。

## 开始游玩

1. 启动 Windows x64 免安装包，点 **START GAME**，选择三个本地存档位之一。
2. 在实验室点击 **GENES**，按身体部位和物种类别查找标本。查看「技能效果」与常驻适应值，或切到「图鉴」看实拍和科普。
3. 确认装备后回到实验室，观察进舱、闭盖、蒸汽排放和出舱。右侧屏幕会显示部件详情或整只生物的适应值。
4. 点 **TRIAL** 进入关卡。每回合先看敌方意图，再安排攻击、防守和能量。胜利结算会保存观察记录与后续关卡进度。

| 图鉴与部件筛选 | 实验室中的犬型配装 |
| --- | --- |
| ![灰狼首图鉴示例](docs/images/codex.jpg) | ![鬣狗首、冬绒和赤狐尾配装](docs/images/lab.jpg) |
| **森林适应达标后的虎型** | **三关中的回合制试炼** |
| ![原生虎出舱和林中霸主成就](docs/images/tiger.jpg) | ![灰狼改造体和斑鬣狗的战斗](docs/images/battle.jpg) |

## 改造系统

| 部位 | 部件示例与用途 |
| --- | --- |
| 头部 | 灰狼首、斑鬣狗首、鸟喙和鳄首。上下颚独立活动，异型头部可使用专属的鸣叫或攻击。 |
| 前肢 | 狼獾宽爪、湿地蹼足、巨螯。爪击、划水突进和夹击对应不同的动作。 |
| 体表 | 北极狐冬绒、虎纹短毛、合壳护甲。装备可以改变外观、适应评分或提供防守手段。 |
| 后肢 | 犬型重蹬后肢、高脚涉步、跃岸后腿、弹跃腿。不同部件可提供重蹬、涉步或跳跃攻击。 |
| 尾部 | 赤狐长扫尾、卷枝尾、河狸舵尾。舵尾可发动摆尾回旋。 |

犬型同类部件共用基础动作和骨架，特殊部件保留自己的转轴、挂点和动作分流。实验室的舱盖与部件变化按同一时间轴运行，机械收合、泄压、蒸汽和亮相都有独立反馈。

### 生境适应与虎型变身

每个部件有自己的**森林、湿地、荒漠、寒地、荒原**评分。当前躯干和五个部位按类别求和，一对肢体算一个槽位。图鉴在装备前显示分数变化，实验室总览显示当前结果。

森林适应值达到 **9 点**时，隔离舱将犬型躯干切换为原生虎型。林地伏击宽爪、虎纹短毛和美洲狮强劲后腿各提供 3 点森林适应。闭盖完成变异后，原生虎抬头吼叫，首次达标解锁 **「林中霸主」**。拆件导致森林适应值跌破门槛时，下一次装配会恢复犬型。成就记录留在存档中。

当前原型在实验室提供虎型变身与展示，虎型存档进入试炼时使用犬型战斗演示，返回实验室后恢复虎型。其他四类适应值可以查看，当前的基底变化由森林路线触发。

## 三个试炼

| 顺序 | 场景 | 对手与战术 |
| --- | --- | --- |
| 1 | **枯河床** | 斑鬣狗会在撕咬和重蹬之间架盾。抓住它护盾已被消耗的回合出手。 |
| 2 | **雪林兽径** | 灰狼交替使用抓挠、弹跃踢击和撕咬，弹跃后会获得护盾。 |
| 3 | **芦苇浅滩** | 孢蚀长喙鹭交替试探和蓄力重刺。重刺预告显示 18 点伤害，可以提前准备防御。 |

战斗 HUD 显示血量、护盾、能量与敌方意图。伤害和受击动作在接触帧同步，普通命中、完全格挡和部分格挡使用各自的视觉反馈。基础撕咬、抓挠、普通蹬腿、鸟喙啄击与舵尾摆尾都有对应特效。

## 游戏宣传片

56 秒动态漫画版以犬型改造、五槽装配和原生虎变身为主。漫画中的灰狼与斑鬣狗对峙后切入实机。音乐采用游戏中的实验室和战斗配乐。

[下载 1080p 宣传片](https://github.com/Carl159159/-/releases/download/v0.1.0/AdaptationAtlas-Trailer-1080p.mp4) · [下载制作文件和 1440p 实机原录压制版](https://github.com/Carl159159/-/releases/download/v0.1.0/AdaptationAtlas-Trailer-Production.zip) · [查看动态漫画分镜](docs/images/storyboard.jpg)

## 从源码运行

- 使用 **Godot 4.7.2 标准版**，语言为 **GDScript**，渲染器为 **GL Compatibility**。工程使用 1280×720 基准视口。
- 克隆后在 Godot 项目管理器导入 [project.godot](project.godot)，打开工程并按 **F5**。
- 本地存档位于 Godot 的 `user://` 目录。工程的 `playtest/unlock_all_genes=true` 便于测试一部分部件。要按标准解锁路线测试，将该开关设为 `false`，并使用新存档。
- 安装匹配版本的 Godot 导出模板后，使用 [Windows Desktop 导出预设](export_presets.cfg)构建 Windows 包。命令中的 `godot` 指向本机的 Godot 可执行文件。

```powershell
git clone https://github.com/Carl159159/-.git AdaptationAtlas
cd AdaptationAtlas
godot --editor --path .
# 安装导出模板后
New-Item -ItemType Directory -Force build
godot --headless --path . --export-release "Windows Desktop" build/AdaptationAtlas.exe
```

### 工程入口

| 目录或文件 | 职责 |
| --- | --- |
| [app/main.tscn](app/main.tscn) · [app/field_app.gd](app/field_app.gd) | 标题页、存档选择、实验室与试炼流程 |
| [app/wetland_lab.gd](app/wetland_lab.gd) · [app/mutation_cycle.gd](app/mutation_cycle.gd) | 五槽装配、适应值面板、隔离舱和虎型亮相 |
| [app/gene_codex.gd](app/gene_codex.gd) · [content/wetland_codex_catalog.gd](content/wetland_codex_catalog.gd) | 图鉴界面、筛选、标本数据和照片署名 |
| [content/habitat_adaptation.gd](content/habitat_adaptation.gd) · [save/wetland_save.gd](save/wetland_save.gd) | 生境评分、基底切换、观察记录和成就持久化 |
| [battle/wetland_trial.gd](battle/wetland_trial.gd) · [app/wetland_trial_view.gd](app/wetland_trial_view.gd) | 回合规则、AI 意图、角色演出和反馈 |
| [assets](assets) · [art](art) · [tests](tests) | 游戏美术与音频、绘制素材与工具、验收脚本 |

## 项目文档与来源

- 世界观、场景、部件与生境设计。[湿地首版设定集](docs/适应者图鉴-湿地首版设定集.md) · [原生虎变身与虎啸验收](docs/原生虎变身与虎啸验收.md)
- 关卡规则、命中反馈与特效设计。[玩法规则表](docs/适应者图鉴-玩法规则表.xlsx) · [战斗层级与受击反馈](docs/战斗层级与受击反馈验收.md) · [五招冲击特效验收](docs/五招冲击特效对照与重绘验收.md)
- 观察、评分、图鉴与素材索引。[部件适应值与基因库](docs/部件适应值与基因库验收.md) · [资源索引](docs/资源索引.md) · [项目进度](docs/项目进度与续作.md)
- 动物照片的作者、出处和许可按条目记录。界面及战斗字库保留各自的 OFL 许可。音乐、部分打击声和虎吼的来源随资源一同记录。[照片目录](content/wetland_codex_catalog.gd) · [字体目录](assets/ui/fonts) · [音乐来源](assets/audio/music/mfc2/README.md) · [打击声来源](assets/audio/battle/mfc2/README.md) · [虎吼署名](assets/creatures/tiger/TIGER-ROAR-CREDITS.txt)

这是一个可玩的课程原型。源码与游戏项目资源在仓库中，免安装包、宣传片和宣传制作文件在 Release 中。
