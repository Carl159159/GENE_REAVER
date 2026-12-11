# 犬型基底 · 第 0 帧

此目录收录通过组装审核的朝右站姿。导入 Godot 时可实例化 `frame_0.tscn`，根节点所在点为角色地面基准。资源文件可用于搭建实验室和战斗显示；当前记录覆盖静态装配。

| 文件 | 用途 |
| --- | --- |
| [frame_0.tscn](frame_0.tscn) | 九张透明贴图组成的可实例化 Godot 场景，根节点元数据 `appearance_frame` 为 0 |
| [frame_0_layout.json](frame_0_layout.json) | 已审核站姿的组件坐标、尺寸、叠放顺序、挂点及空槽位置 |
| [approved_pose.png](approved_pose.png) | 已审核站姿的透明合成图，用于美术对照 |
| [A01 湿地蹼足](../../modules/wet_webbed_paw/frame_1/wet_webbed_paw.png) | 已审核的前肢第 1 帧，近远侧共用一张透明贴图 |

绘制坐标画布是 1400 × 770，场景原点对应画布 `(700, 651)`。各 `pivot_normalized` 以对应透明图的左上角为原点，在 0 到 1 之间描述挂点。Godot 根据这个挂点设置纹理偏移和节点位置。近远肢体复用贴图，远侧副本降低亮度。

| 从背面到前面的绘制顺序 | 节点 | 图片 |
| ---: | --- | --- |
| 1 | `tail` | [tail](parts/tail.png) |
| 2 | `leg2` | [hind_leg](parts/hind_leg.png) |
| 3 | `arm2` | [fore_leg](parts/fore_leg.png) |
| 4 | `body` | [body](parts/body.png) |
| 5 | `leg1` | [hind_leg](parts/hind_leg.png) |
| 6 | `arm1` | [fore_leg](parts/fore_leg.png) |
| 7 | `head` 的五层 | [远耳](parts/far_ear.png)、[下颚](parts/lower_jaw.png)、[上颚](parts/upper_jaw.png)、[近耳](parts/near_ear.png)、[眼睛](parts/eye.png) |
| 8 | `on_head`、`in_front_of_all`、`above_of_all` | 空挂点 |

第 0 帧表示部件的默认外观。后续替换件应沿用挂点坐标和地面基准，各自在同一槽位下登记外观编号。动作剪辑使用独立的时间轴；此目录的第 0 帧可作为静态对位样本。

## 湿地变体

在 Godot 检查器中选中场景根节点，各属性按本表选择外观帧。各槽可同时装备一个变体，后肢的两项共用同一个帧索引。

| 检查器属性 | 第 0 帧 | 第 1 帧 | 第 2 帧 |
| --- | --- | --- | --- |
| `foreleg_frame` | 原生前肢 | [A01 湿地蹼足](../../modules/wet_webbed_paw/frame_1/layout.json) | |
| `coat_frame` | 原生躯干 | [A02 合壳护甲](../../modules/wet_mussel_guard/frame_1/layout.json) | |
| `hind_leg_frame` | 原生后肢 | [A03 高脚涉步](../../modules/wet_heron_stride/frame_1/layout.json) | [A06 跃岸后腿](../../modules/wet_frog_leap/frame_2/layout.json) |
| `head_frame` | 原生头部 | [A04 触须探流](../../modules/wet_otter_whisker/frame_1/layout.json) | |
| `tail_frame` | 原生尾巴 | [A05 舵尾](../../modules/wet_beaver_tail/frame_1/layout.json) | |

前后肢的变体分别同步应用到各自的近远两层，尾巴复用原尾根。壳瓣挂到 `body/coat`，在躯干上方并受近侧肢体遮挡。颊垫与须束挂到 `head/whisker_addon`，跟随头部，并在头部原有画面之后绘制。部件贴图沿用审核稿，装配坐标从各自的 `layout.json` 核对。
