# 基因图鉴 · 首轮审核

从主菜单进入 **湿地实验室**，点击 **GENES**。切换分类和卡槽，使用 **PREV / NEXT** 或左右键翻页，使用 **BACK** 或 Esc 回到当前装配界面。右侧的「来源」可以打开照片原页、许可与独立的生物资料。

A01 有完整三页。A02–A06 已接入现有部件图和单页文字档案，照片与扩展章节待补。各分类的空卡槽是未来部件的占位。

## 美术与场景

- `reader.png` 是右侧的实体阅片屏，`archive_rack.png` 是样本架外壳，`cartridge.png` 是重复使用的样本卡槽。
- 背景、钢梁、管线与实体按键沿用实验室原有贴图。生成的设备图由内置 ImageGen 制作。图鉴照片取自实拍素材。
- 页面场景位于 `res://app/gene_codex.tscn`。照片、文字、分类和署名在 `res://content/wetland_codex_catalog.gd` 对应到同一个部件编号。

| 文件 | 摄影者与来源 | 本地处理 |
| --- | --- | --- |
| `photos/mallard_habitat.jpg` | [Ray Bilcliff](https://www.pexels.com/photo/duck-swimming-in-the-pond-17648607/) · [Pexels License](https://www.pexels.com/license/) | 为阅片窗缩放，裁切少量两侧 |
| `photos/mallard_foot.jpg` | [Elien](https://www.pexels.com/photo/mallard-duck-standing-on-concrete-surface-outdoors-29379466/) · [Pexels License](https://www.pexels.com/license/) | 从明确标识为绿头鸭的全身照裁出真实脚掌区域，图中引线在 Godot 单独绘制 |
| `photos/mallard_swim.jpg` | [Chris F](https://www.pexels.com/photo/a-mallard-duck-on-water-11798057/) · [Pexels License](https://www.pexels.com/license/) | 裁切到阅片窗比例，移动方向箭头在 Godot 单独绘制 |

## 美术生成提示词

<details>
<summary>阅片终端</summary>

Premium hand-painted 2D game UI sprite, original equipment for a mad-science wetland field lab. Dark oxidized desaturated petrol-blue and navy steel, subtly scratched bevels, muted antique bronze, very readable chunky inked silhouette, polished illustrated retro Flash-era machinery style. 1:1 orthographic straight elevation, perfectly front-facing with no perspective rotation. Isolated transparent background, generous alpha margin, no words, numerals, logos, icons, status indicators pretending to be text, or extraneous disconnected items. One large wide rectangular physical photographic light-table terminal bezel, 16:11 proportions including the silhouette. Wide central rectangular DARK FLAT NEUTRAL DISPLAY APERTURE (about 79% of width, 80% of height) with near-square inner corners, completely blank, no tall bevels crossing into the aperture. A narrow heavy front rim, irregular rusty bronze corner supports, four actual small screws, slim greenish illuminated outer gaskets, one narrow amber lamp at top left, two cable ports leading out to right at different heights, short welded retention feet. Device face broad, like a wall-mounted photo archive reader and film scanner. Nothing on the central screen. Rim stays near edges.

</details>

<details>
<summary>样本架</summary>

Premium hand-painted 2D game UI sprite, original equipment for a mad-science wetland field lab. Dark oxidized desaturated petrol-blue and navy steel, subtly scratched bevels, muted antique bronze, very readable chunky inked silhouette, polished illustrated retro Flash-era machinery style. 1:1 orthographic straight elevation, perfectly front-facing with no perspective rotation. Isolated transparent background, generous alpha margin, no words, numerals, logos, icons, status indicators pretending to be text, or extraneous disconnected items. One tall narrow standing wetland archive rack chassis for games, ~3:4 overall proportions. Wide single empty matte deep-charcoal rectangle inside (about 81% width / 83% height), with vertical stamped grooves ONLY at the very edges, no shelves inside, no controls in the screen area. A narrow engine frame with four offset corner brass braces, two thin bright amber glass tubes near its top shoulders, lower foot welded to the base, physical thick cable entering from lower left. Strongly rounded outer corners, shopbuilt asymmetric outer seam and tubing on side. Empty center is meant for numbered clickable cartridges added later. No text.

</details>

<details>
<summary>卡槽</summary>

Premium hand-painted 2D game UI sprite, original equipment for a mad-science wetland field lab. Dark oxidized desaturated petrol-blue and navy steel, subtly scratched bevels, muted antique bronze, very readable chunky inked silhouette, polished illustrated retro Flash-era machinery style. 1:1 orthographic straight elevation, perfectly front-facing with no perspective rotation. Isolated transparent background, generous alpha margin, no words, numerals, logos, icons, status indicators pretending to be text, or extraneous disconnected items. A single wide shallow rectangular specimen cartridge socket, 4:3 ratio, bezel enclosing a large flat midnight teal insert, tiny recessed screw heads in corners, shaped dark steel edges with muted iridescent green worn metal, vacant center. Keep the border narrow (around 11% of the asset), generous blank space for actual icons and labels to be added later. Very accurate orthographic, centered silhouette. No cables, devices or artwork inside the socket.

</details>

