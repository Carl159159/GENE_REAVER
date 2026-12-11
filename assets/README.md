# 《适应者图鉴》资源目录与制作顺序

参考《Mutant Fighting Cup 2》发行包的资源分工，为 Godot 项目组织原创素材。当前项目使用 1280 × 720 的逻辑画布。湿地首版用犬形模拟体贯穿芦苇浅滩和泥岸回湾两个遭遇。[湿地首版设定集](../docs/适应者图鉴-湿地首版设定集.md) · [二代资源清点](../docs/Mutant%20Fighting%20Cup%202%20网页版技术与美术解析.md)

## 目录用途

| 目录 | 对应二代类别 | 本项目收录内容 |
| --- | --- | --- |
| `presentation/cover` | 封面、标题标志 | 首屏插画、独立标题字标。开始按钮和界面文字由 Godot 渲染 |
| `presentation/intro` | 开场动画库 | 分镜、图层和开场动画素材。复用封面背景和犬形部件 |
| `creatures/dog/base` | 玩家生物基础分件 | 犬形侧视基底、头、躯干、前后肢、尾巴和装配定位图 |
| `creatures/dog/modules` | 可替换部位 | 头、前肢、体表、后肢和尾部的适应模块。资源 ID 与玩法配置一致 |
| `creatures/dog/animations` | 角色动画剪辑 | 待机、施放、受击、防守和回位。包含各动作的基准姿态与事件点 |
| `creatures/opponents` | 地区对手动画库 | 对手造型、分件和动画，按对手 ID 组织 |
| `environments/lab` | 实验室和设备 | 生物展示台、背景、装配台和环境分层 |
| `environments/map` | 世界地图与节点 | 生境地图、区域缩略图和遭遇节点样式 |
| `environments/arenas` | 对战场景位图 | 战场景深分层、落脚区、可观察的生境特征 |
| `ui/shared` | 通用窗口和暂停界面 | 按钮、面板框、弹窗、导航和交互状态 |
| `ui/battle` | 战斗界面 | 生命、行动点、行动候选、状态与环境提示 |
| `ui/results` | 结算、奖杯和成就 | 胜负、奖励、进度反馈和后续出口 |
| `ui/codex` | 收藏和信息面板 | 图鉴插图、物种观察卡及其状态 |
| `ui/icons` | 基因、技能、状态和道具图标 | 能力、护盾、环境标签、观察物和奖励图标 |
| `effects/particles`、`effects/textures` | 粒子配置和贴图 | 粒子场景与可复用效果贴图，如涟漪、泥点和护盾 |
| `audio/music`、`audio/sfx`、`audio/ambience` | 音乐及音效 | 开场和战斗音乐、界面和动作音效、生境环境声 |
| `typography/fonts` | 字体 | 项目使用的字体与随字体附带的授权文件 |

湿地规则以项目的三张规则表和设定集为准，现有 Godot 原型的玩法目录仍是旧版示例数据。接入湿地原型时按稳定 ID 对照三张表迁移。[湿地玩法规则表](../docs/适应者图鉴-玩法规则表.xlsx) · [原型玩法目录](../content/field_catalog.gd)

## 已审核的犬型基底

九张透明分件已归档到 `creatures/dog/base/frame_0`。首轮湿地部件用它做装配和轮廓审核。湿地部件、场景和展示区留有早期美术稿，其状态为历史风格草稿。[犬型基底资源记录](creatures/dog/base/frame_0/README.md) · [第 0 帧场景](creatures/dog/base/frame_0/frame_0.tscn)

A01–A06 已通过审核并归档。前肢、体表、头部和尾部各有一个变体，后肢有两个。各目录以规则 ID 对应的模块 ID 和外观帧号组织，保存审核稿的透明分件和装配坐标。[槽位与帧号表](creatures/dog/base/frame_0/README.md#湿地变体)

## 早期草稿索引

| 顺序 | 交付物 | 索引 |
| --- | --- | --- |
| 1 | 犬形基底侧视图、分件图集与八张透明分件 | [侧视图](creatures/dog/base/dog_v1_profile.png) · [分件图集](creatures/dog/base/dog_v1_rig_atlas.png) |
| 2 | 湿地封面主插画，为标题和按钮留出左栏 | [封面](presentation/cover/wetland_cover.png) |
| 3 | 三镜开场分镜，依次观察、装配和验证 | [开场分镜](presentation/intro/wetland_intro_storyboard.png) |
| 4 | 观测站与六件透明湿地部件 | [观测站](environments/lab/wet_field_station.png) · [部件总览](creatures/dog/modules/wetland_modules_atlas.png) |
| 5 | 污染湿地战场和变异对手 | [芦苇浅滩](environments/arenas/wet_reed_shoal_polluted.png) · [孢蚀长喙鹭分件](creatures/opponents/infected_wader_parts.png) · [孢蚀长喙鹭装配](creatures/opponents/infected_wader.tscn) · [泥岸回湾草案](environments/arenas/wet_muddy_bend.png) |

当前出图排期优先安排生物和可替换部件。先审核单件方案，再审透明分件与第 0 帧装配对照。

## 交接约定

- 可换部件用透明底、统一的角色尺度和装配基准。先用 Godot 分件及动画资源验收，批量图集随规模需要再组织。
- 封面图、字标、开场分层分别交付，方便标题页、开场和演示材料复用。
- 文件名使用小写英文和下划线。对应规则的素材使用湿地 ID，例如 `wet_webbed_paw` 和 `wet_mussel_guard`。已审核的九张基底分件在 `creatures/dog/base/frame_0/parts`。
