# 《Mutant Fighting Cup 2》试炼命中音效

用户说明已取得原型音效的使用授权。此目录的 MP3 从本地 `Mutant Fighting Cup 2/index.swf` 的 `DefineSound` 资源导出，直接使用导出的 MP3，未重编码。

源 SWF 的 SHA-256 为 `0879CFB022CF93C24D6EE6A3F6425A637E0AEEAA8D9460A45E22698A7BCE4164`。 JPEXS FFDec 26.6.0 导出的原始标识为 `EmbeddedAssets_arm1_sfx` 至 `arm6_sfx` 以及 `EmbeddedAssets_leg1_sfx` 至 `leg9_sfx`。

| 试炼命中 | 第一声 | 约 0.2 秒后的第二声 |
| --- | --- | --- |
| 抓挠、湿地蹼足、碎壳夹击 | 前肢组随机 | 前肢组随机 |
| 蹬腿、摆尾回旋、弹跃踢击 | 后肢组随机 | 后肢组随机 |
| 撕咬、浅滩突刺、敌方探喙与重刺 | 前肢组随机 | 后肢组随机 |

撕咬、爪击、原版巨螯和蹬腿的两段组合取自原型 `scenes.BattleScene.addEffect`，各组的随机选取取自 `SoundManager.playSound`。本项目新增招式按部位映射，第一声从本项目的命中帧开始。播放器使用 `Effects` 音量总线。
