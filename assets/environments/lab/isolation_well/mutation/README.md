# A01 基因改造样片

在 Godot 打开 `res://app/mutation_demo.tscn`，按 F6 自动播放完整流程。一次播放 8.2 秒，结束后点 REPLAY 或按空格重播。样片固定展示犬型原生前肢到 A01 湿地蹼足，播放所用状态保存在样片场景内。

| 时间 | 动画状态 |
| --- | --- |
| 0.00–1.04 秒 | 检查犬型第 0 帧，联锁待机 |
| 1.04–2.13 秒 | 双导杆放下舱盖，接触装配台时落锁 |
| 2.13–4.08 秒 | 密封加压。3.30 秒在舱内切换到 A01 |
| 4.08–5.74 秒 | 先从侧阀泄压，再松开密封圈并抬盖 |
| 5.74–8.20 秒 | 舱盖复位，蹼足处放出确认光效，终端显示 A01 已生效 |

舱盖图片和蒸汽图集使用内置 ImageGen 生成。蒸汽按透明区域切成三枚贴图，在阀门处发射，脱离喷口后继续扩散。液压、落锁、泄压和完成音来自独立合成的 `chamber_cycle.wav`。犬型与部件复用项目已审核的场景和帧。

## 生成提示词

<details>
<summary>舱盖</summary>

Create one new original transparent-background raster game prop for a side-view 2D cartoon industrial flooded wetland laboratory: a descending specimen mutation chamber hood, a huge OPAQUE bell-like shell that slides vertically on rails to swallow a full canine. This is a single moving drawing with no suspended gantry, no external floor, no background. Canvas landscape aspect roughly 2:1. Elevation view dead straight on, flat orthographic, shallow visible thickness on the lower lip, perfectly horizontal flat bottom so that it visibly seals onto a flat inspection deck. Silhouette should occupy almost the entire bounding box and be WIDE, shaped like a rectangular diving bell with round upper corners, shoulders beveling out on both sides, and a heavy straight gasket bar along the bottom. Body is closed opaque and dominates the artwork, allowing no sight through to the animal. Upper center has a large steel piston collar and two rounded bolt anchors, flared shoulders, armored overlapping panels, bottom 14 percent is heavy dark steel with recessed black rubber gaskets. Lower left and lower right each have a small angled steam exhaust nozzle with dark hollow mouth pointing outward, at the same lower height, big enough to read. Embed a narrow horizontal double inspection slit near the center tinted near-black teal, around it gasket and round rivets. Tiny amber lamp on one shoulder and dark unlit turquoise light bar at the upper center. A wicked machine built by a cartoon science outcast, rounded cast steel organic piping, physically plausible. Rendering old-school high quality hand painted industrial video game graphics, chunky contours, navy blue-gray and scratched slate steel, muted brass, greasy warm and cool edge highlights, black seams, scratches and neatly shaped high-detail bevels on each piece. Restrained ochre markings and angular bolt heads. Brushed and chipped, detailed but all panels legible at 570 pixels wide. Palette slate #284957, dark navy shadow #0e202c, bronze #a37348 and amber #e3aa50. Main light from top left. No text, symbols, lettering, animals, skulls, platforms, separate bolts, sparks, steam, paint splatters outside the single connected cutout, or other art. Centered with adequate clear margin. Real alpha transparent exterior.

</details>

<details>
<summary>蒸汽图集</summary>

Original steam VFX sprite sheet for an illustrated orthographic cartoon wetland lab. Transparent true alpha background, 3 separate soft off-white cold gray billowing pressure steam clusters arranged at equal spacing in one horizontal row with clear gaps. They must be independent as sprite cuts. Each looks like dense translucent steam that has just escaped a valve, billowed nebulous rolls in mid-air, illuminated with slight cyan from top edge. Rounded layered organic turbulent vapor, soft fade to actual alpha at all margins. Shape variation: first a dense compact triangular irregular frost white billow, middle a long twisting plume, last a lower spread-out collection of recirculating wisps. Small fine interior eddies and curl margins. Oriented floating above the pressure valve but no valve drawn. True translucent alpha throughout, no drop shadows, no floor, no dark or pale color card, no horizon, no hexagons, no text or graphics or frames. White steam color #dcf2f0, deep parts desaturated gray blue. This is an in-game additive-looking, painterly steam FX asset, no vector cartoon outlines.

</details>

