# 湿地实验室美术与场景

场景入口是主菜单的 **湿地实验室**，也可在编辑器里运行 `res://app/wetland_lab.tscn`。界面按 1280 × 720 构图。A01 和 A02 初始装配，其余四件可预览。实验室使用独立的本地装配记录。终端展示湿地规则表的参数，关卡解锁与实战扣能量仍待接入。

以全解锁审核模式启动时，在 Godot 启动参数末尾附加 `-- --wetland-review`。六件部件均可装配，审核操作仅在当前场景实例内生效。当前 Windows 安装可从项目目录用 PowerShell 启动。

```powershell
& "$env:LOCALAPPDATA/Programs/Godot/4.7.2/Godot_v4.7.2-stable_win64.exe" --path . -- --wetland-review
```

| 文件 | 场景用途 |
| --- | --- |
| `background.jpg` | 纵深背景，远端检修梯、承重柱、罐体和水雾 |
| `top_frame.png`、`floor_frame.png` | 上下画幅的成套钢梁，承载状态铭牌和底部接线 |
| `scanner.png` | 顶置扫描机，两端不同规格的线圈，配 Godot 扫描光 |
| `rack.png` | 接入回流管的左侧部件机架 |
| `terminal.png` | 琥珀色实体屏，在数值与图鉴之间切换 |
| `back_console.png` | 集成剪叉支架、护壳和管线的返回台 |
| `key_teal.png`、`key_green.png`、`key_violet.png` | 图鉴、装配、当前和预览的实体键面 |
| `coolant_hose.png`、`signal_hose.png` | 可独立偏移、翻转和旋转的管线 |
| `inspection_deck.png`、`inspection_front.png` | 审核过的装配台台面和前沿 |

犬型沿用项目自己的第 0 帧场景与 A01–A06 部件帧。场景中使用内置 ImageGen 生成的独立设备和透明图集，依据二代资源研究提取的遮挡顺序、承重结构和设备式 UI 组织画面。管线生成方向为独立透明的重型冷却软管和双股信号线，采用错落的弯折、套环和接头。

## 生成提示词

<details>
<summary>背景</summary>

Use case illustration-story. Fully rendered landscape 16:9 environment background only for a cavernous wetland genetic workshop underneath a levee, foreground empty for a separately composited animal and screens. Original richly detailed hand-inked 2D cartoon-industrial horror game art, hand-painted with chunky deep navy outline, painterly but sharp cel-painted value planes, exaggerated ROUND pipe elbows, irregular rounded steel corner radii and thick beveled edges. Cool petrol-blue steel, soot-black shadows, small rust patches, worn ivory rim highlights, concentrated turquoise, amber, or acidic lime accents. Give every major surface a front, lit bevel, recessed edge and deep side shadow. Local paint chips, grease and bolted support plates, no flat featureless blocks, no glossy 3D, NO existing game's assets, silhouettes, logos or exact layouts. Original 2D side-view game art. Key focus is DEPTH: closest wet iron gratings across lower 20% and a clear operating bay, two heavy foreground posts around x=10% and 90%, beyond them a large open dark multilevel atrium, a crooked mid-distance iron catwalk and interrupted railings, hanging branching corrugated hoses, narrow ladders and a SMALL recessed cold-lit maintenance opening far back. Staggered very dark silhouettes of rounded culture vats at multiple scales and heights, spherical mixing flasks, old gauges and irregular pipe branches disappear into almost-black shadows. Suggest damp flooding through a small distant reeds-and-water slit and damp glints, no large blocking front wall. Broad pale blue-gray fog of restrained brightness BEHIND future charcoal side-view animal between x=29% and 73%, y=34–72%, so silhouette reads. Asymmetric, active dark mechanical madness, clustered details of different scale on both sides, orderly central silhouette space. Low pools of light, strong layered atmospheric recession, painted rather than photorealistic. NO game UI, no labels, no characters, no foreground observation platform, no readable text, no icons. Draw a complete original setting.

</details>

<details>
<summary>上下钢梁</summary>

Use case stylized-concept. Make an original transparent texture atlas of exactly TWO long horizontal game hardware crossbeams, one in each row, aligned and separated by a very wide clear transparent horizontal gutter. Original richly detailed hand-inked 2D cartoon-industrial horror game art, hand-painted with chunky deep navy outline, painterly but sharp cel-painted value planes, exaggerated ROUND pipe elbows, irregular rounded steel corner radii and thick beveled edges. Cool petrol-blue steel, soot-black shadows, small rust patches, worn ivory rim highlights, concentrated turquoise, amber, or acidic lime accents. Give every major surface a front, lit bevel, recessed edge and deep side shadow. Local paint chips, grease and bolted support plates, no flat featureless blocks, no glossy 3D, NO existing game's assets, silhouettes, logos or exact layouts. Original 2D side-view game art. Landscape widest aspect possible. UPPER half holds a long dark marine blue TOP TRUSS from x=6% to 94%, roughly 11 to 1 width:height, heavy rounded beveled engineered steel with visibly non-symmetric risers, bolted thick end sockets, a drooping curved ribbed cable looping near left, several black empty sockets in center above accessory clearance, paired instrument dials on right, tiny trace of amber, chunky deep contour. Lower half holds a separately complete equally WIDE FLOOR service girder, roughly 10–1 or 11–1, compatible design but different silhouette, hollow central recessed steel channel, asymmetric kinked hose entering a pipe gland at left and three steel-collar return ports right, chipped paint, occlusion shadows where pipes bolt into sockets. Each row has one piece only, can have integral curvy props hugging beam. Two fills must not touch. No depth room, no floor, no text, no UI labels, no drop shadows outside pieces. Real alpha.

</details>

<details>
<summary>实体终端</summary>

Use case stylized-concept. One detached, thick tall ORIGINAL right-hand biological data CRT console for a cartoon wetland mutation workshop. Original richly detailed hand-inked 2D cartoon-industrial horror game art, hand-painted with chunky deep navy outline, painterly but sharp cel-painted value planes, exaggerated ROUND pipe elbows, irregular rounded steel corner radii and thick beveled edges. Cool petrol-blue steel, soot-black shadows, small rust patches, worn ivory rim highlights, concentrated turquoise, amber, or acidic lime accents. Give every major surface a front, lit bevel, recessed edge and deep side shadow. Local paint chips, grease and bolted support plates, no flat featureless blocks, no glossy 3D, NO existing game's assets, silhouettes, logos or exact layouts. Original 2D side-view game art. Portrait asset, nearly straight-on, oversized rounded protective blue-gray steel screen chassis with four visibly different bolts, dirt collected in joint recesses, hard painted reflective edge planes, amber tube glass inside. VERY LARGE UNMARKED warm muted golden phosphor display with pale scan line glass, a quiet large rectangular reading area occupying about 70 percent of whole width AND 69 percent of whole height. Face of screen is parallel to picture plane, leaves margins for legibility. Outer border detailed around the reading surface; near lower glass slightly dim. Under the monitor a thick mechanical apron with a single broad unlettered subdued lime inset control, asymmetrical near corner screw beds, one black corrugated hose emerges on upper-right in curved elbow and one sloping exposed collar at lower-right ready for external connection. No words, signs, letters or characters; absolutely no text or icons anywhere; no separate props or floor. Tough graphical shapes, three value bands, lively not a generic clean display. Actual transparent exterior alpha.

</details>

<details>
<summary>模块机架</summary>

Use case stylized-concept. One detached ORIGINAL left-side vertically oriented genetic cartridge tray for a retro cartoon horror laboratory, straight-on tall portrait. Original richly detailed hand-inked 2D cartoon-industrial horror game art, hand-painted with chunky deep navy outline, painterly but sharp cel-painted value planes, exaggerated ROUND pipe elbows, irregular rounded steel corner radii and thick beveled edges. Cool petrol-blue steel, soot-black shadows, small rust patches, worn ivory rim highlights, concentrated turquoise, amber, or acidic lime accents. Give every major surface a front, lit bevel, recessed edge and deep side shadow. Local paint chips, grease and bolted support plates, no flat featureless blocks, no glossy 3D, NO existing game's assets, silhouettes, logos or exact layouts. Original 2D side-view game art. Heavy round-edged steel housing with a wide dark smoked slate-blue central inset completely empty for a stack of five modular controls to be inserted later. This flat quiet area takes 70 percent of width and 77 percent of height. High detail around metal sides: irregular clamping hinges, screw shadows, chipped paint, an asymmetrical flange with unplugged cable port on RIGHT edge, three tiny pale green mechanical indicators off to upper left of inset and mounting tab along bottom. Thick steel not a flat thin UI outline. Lean organic curved metal side shape yet usable rectangular insert space. No text, swatches, lettering, transplants, no material beyond asset, actual transparent surroundings. One panel only, no touching extra small pieces.

</details>

<details>
<summary>按钮图集</summary>

Use case stylized-concept. Original 2D theatrical industrial laboratory hardware atlas, four panels in an EXACT 2-column × 2-row grid, COMPLETE with at least 8% transparent separation between all four cells and outer canvas. Original richly detailed hand-inked 2D cartoon-industrial horror game art, hand-painted with chunky deep navy outline, painterly but sharp cel-painted value planes, exaggerated ROUND pipe elbows, irregular rounded steel corner radii and thick beveled edges. Cool petrol-blue steel, soot-black shadows, small rust patches, worn ivory rim highlights, concentrated turquoise, amber, or acidic lime accents. Give every major surface a front, lit bevel, recessed edge and deep side shadow. Local paint chips, grease and bolted support plates, no flat featureless blocks, no glossy 3D, NO existing game's assets, silhouettes, logos or exact layouts. Original 2D side-view game art. Top-left, an asymmetric amber physical BACK controller with completely BLANK amber glass push surface and a chunky blue-metal rounded shell, mounted on a visibly independent iron two-segment X lift pedestal, integral bent black hose leads to right, clear solid base coupling. Top-right, a compact detached horizontal dull acid green glass press key in rounded dark steel with its own hinge bolts, broad strictly empty surface for runtime text. Bottom-left, a compact detached horizontal muted teal glass press key, same materials but different corner radius and small left locking bracket. Bottom-right, a compact detached horizontal intense violet glass press key, original near-circular ear corners and black undershell. Real thick beveled front, chipped cold highlights, darker recess shadow. Distinct unique shapes, entirely true transparent background, no fonts, glyphs, logos, pictograms, extra parts or labels; all facing front.

</details>

<details>
<summary>顶置扫描机</summary>

Use case stylized-concept. One detached ORIGINAL wide overhead laboratory mutation scanning rig seen in front view, wide-aspect transparent cutout, designed to hang on fixed ceiling steel. Original richly detailed hand-inked 2D cartoon-industrial horror game art, hand-painted with chunky deep navy outline, painterly but sharp cel-painted value planes, exaggerated ROUND pipe elbows, irregular rounded steel corner radii and thick beveled edges. Cool petrol-blue steel, soot-black shadows, small rust patches, worn ivory rim highlights, concentrated turquoise, amber, or acidic lime accents. Give every major surface a front, lit bevel, recessed edge and deep side shadow. Local paint chips, grease and bolted support plates, no flat featureless blocks, no glossy 3D, NO existing game's assets, silhouettes, logos or exact layouts. Original 2D side-view game art. A thin long horizontal attachment rail, under it a central squat armored scanning head made from coupled bulbous ceramic chambers in a blue shell with a single amber lens. One unexpectedly large ribbed induction coil offset near LEFT and hanging a little lower, a shorter tilted coil on RIGHT with cold teal glaze. Curved reinforced pipe bundles dip at different heights between their real welded sockets, few colored small clamps, tar-black cables, scratched ceramic trim. Foreground component should read like a mad inventor's heavy side-view device with non-symmetrical details and clear hard cuts rather than sleek 3d render. No words, no logos, no characters, no beam, no light cast outside, no floor or wall. Entire rig centered and retains alpha margin.

</details>

