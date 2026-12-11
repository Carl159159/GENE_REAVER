# 全局 UI 字体验收

适用本轮 UI 字体源码。Godot 4.7.2 Windows，1280×720 和 960×540。

## 根因与修复

- 原战斗字体为字符子集。雪林标题缺「雪、林、径」，说明缺「灰、狼、踢、给」。原来的位图与系统回退会在同一行混排。战斗动态文本改用与其他页面共用的打包中文字体。
- 枯河床、雪林兽径、芦苇浅滩的标题、说明和对手绑定在对应关卡。验收分别断言三场标题与说明、检查实际可见行数。开战牌增加了留白，悬停说明增加了换行空间。
- 战斗悬停绑定本场实际规则。高脚涉步只说明已实现的 8 点护盾，避免把图鉴中的泥滞设计写进战斗；浅滩突刺说明正常结算的 16 点伤害。
- 存档标题、槽号和摘要按各自字重排版，存档摘要按五个可装备槽计数。结构躯干属于基底数据。

## 字体角色与授权

| 角色 | 资源 |
| --- | --- |
| 中文标题和按钮 | Noto Sans SC 固定字重 720 |
| 中文正文、提示与动态状态 | Noto Sans SC 固定字重 450 |
| 英文设备铭牌 | Barlow Condensed SemiBold，缺字优先回落到打包的 Noto Sans SC 标题字 |
| 槽号、音量和能量数字 | Barlow Condensed SemiBold，启用等宽数字。战斗伤害使用已有白色描边数字字库。 |

中文打包字体优先，扩展字依照 Microsoft YaHei UI、Microsoft YaHei、PingFang SC、Noto Sans CJK SC 的平台可用顺序回退。无需安装额外字体即可显示本轮核验的文字。已绘字的首页按钮、标题和返回键作为原图保留。

Noto Sans SC 两个固定字重从上游可变字体实例化，保留其字符集。两套上游为 SIL Open Font License 1.1，许可随字体入库，Windows 导出包含许可。[Noto Sans SC 许可](../assets/ui/fonts/NotoSansSC-OFL.txt) · [Barlow Condensed 许可](../assets/ui/fonts/BarlowCondensed-OFL.txt) · [原战斗数字字库许可](../assets/ui/battle/reed_battle_lettering-OFL.txt)

## 实景与日志

| 画面 | 1280×720 | 960×540 |
| --- | --- | --- |
| 存档页 | [已装五件](../build/creature-review/font-save-filled-1280.png) | [已装五件](../build/creature-review/font-save-filled-960.png) |
| 雪林开战说明 | [开战](../build/creature-review/font-snow-briefing-1280.png) | [开战](../build/creature-review/font-snow-briefing-960.png) |
| 雪林 HUD | [HUD](../build/creature-review/font-snow-hud-1280.png) | [HUD](../build/creature-review/font-snow-hud-960.png) |
| 技能悬停和伤害 | [悬停](../build/creature-review/font-snow-hover-1280.png) · [伤害](../build/creature-review/font-snow-damage-1280.png) | [悬停](../build/creature-review/font-snow-hover-960.png) · [伤害](../build/creature-review/font-snow-damage-960.png) |
| 图鉴 | [图鉴](../build/creature-review/font-codex-1280.png) | [图鉴](../build/creature-review/font-codex-960.png) |

补充 [主页](../build/creature-review/font-home-1280.png) · [设置](../build/creature-review/font-settings-1280.png) · [退出](../build/creature-review/font-quit-1280.png) · [雪林结算](../build/creature-review/font-snow-result-1280.png) · [1280 日志](../build/creature-review/font-1280x720.log) · [960 日志](../build/creature-review/font-960x540.log)

验收脚本为 [wetland_trial_acceptance.gd](../tests/wetland_trial_acceptance.gd)，传入用户参数 `--font-evidence` 保存字体证据。共用入口为 [ui_typography.gd](../app/ui_typography.gd)。
