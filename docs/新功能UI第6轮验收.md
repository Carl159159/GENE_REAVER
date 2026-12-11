# 新功能 UI 第 6 轮验收

使用 Godot 4.7.2 Windows 检查实际画面。布局在 1280×720 普通档、960×540 跨进程重读和 1152×648 测试模式运行。

| 界面 | 实机验证 | 截图 |
| --- | --- | --- |
| 林中霸主 | 虎首林叶徽章、独立钢制面板及青绿机械按钮。面板在右侧终端，断言其矩形与虎型画幅不相交。首次可领取，未领取的旧状态重读会恢复，领取后重读不再弹出。 | [首次](../build/creature-review/ui6-first-achievement.png) · [未领取重读](../build/creature-review/ui6-pending-reload.png) · [已领取重读](../build/creature-review/ui6-claimed-reload.png) |
| 实验室仪表 | 四类独立描边图标、八格森林青绿灯条、实时数值及小徽章。 | [实验室总览](../build/creature-review/ui6-lab-meter.png) |
| 图鉴 | 预计变化嵌入钢制读数带。分别检查未解锁及领取条件、即将达到 8 点、已达标并装备三种状态。 | [未解锁](../build/creature-review/ui6-codex-locked.png) · [预估](../build/creature-review/ui6-codex-forecast.png) · [已达标](../build/creature-review/ui6-codex-attained.png) |
| 试炼选择 | 三个入口统一使用蓝钢标题和卡框、已绘制机械按钮。锁定状态有暗化画面、锁图标及解锁条件，键盘选中的卡片可见青绿色焦点和三角指示。 | [普通新档](../build/creature-review/ui6-selection-locked.png) · [选择雪林兽径](../build/creature-review/ui6-selection-unlocked.png) · [重读后](../build/creature-review/ui6-selection-reload.png) |

普通存档通过了三个关卡、森林配装、闭盖换虎、降分回犬及成就不重复；复跑了测试模式的芦苇浅滩。[普通档日志](../build/creature-review/ui6-campaign.log) · [跨进程重读日志](../build/creature-review/ui6-reload.log) · [验收脚本](../tests/wetland_trial_acceptance.gd)

第 6 轮新绘素材有[钢制面板](../assets/ui/habitat/steel_panel.png)与[虎首林叶徽章](../assets/ui/habitat/forest_badge.png)，配合原有机械按键图。采用内置图像生成工具，原始提示词见[绘制记录](../build/creature-review/第6轮UI绘制记录.md)。

Windows x86‑64 免安装包为 [AdaptationAtlas-HabitatUI.exe](../build/AdaptationAtlas-HabitatUI.exe)。成品普通主页和测试实验室均启动并以退出码 0 结束。运行环境仍输出日志文件、根证书存储和退出时音频资源清理提示。完整界面与对局回归使用同版本 Godot 从工程运行。战斗继续使用犬型动作。[主页启动日志](../build/creature-review/ui6-windows-title.log) · [测试实验室启动日志](../build/creature-review/ui6-windows-lab.log)
