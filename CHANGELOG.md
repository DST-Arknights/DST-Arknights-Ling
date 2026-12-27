# 版本更新记录
## v1.3.10 (2026-12-27)

- 为令的二技能语音内置 30 秒冷却，避免频繁触发时重复播报。
---
- Added a built-in 30-second cooldown to Ling's Skill 2 voice line to prevent repetitive playback.

## v1.3.9 (2026-12-14)

- 修复令的角色语音不受游戏“音效”音量滑块与暂停静音控制的问题。
---
- Fixed Ling's character voices ignoring the in-game SFX volume slider and pause muting.

## v1.3.8 (2026-11-29)

- 修复守卫主动索敌误选友军。守卫仍会优先对付攻击自己或主人的目标。
- 修复二技能的禁锢和范围伤害、弦惊岩刺及三技能光环误伤友军的问题。
---
- Fixed guards choosing allies as targets. Guards still prioritize enemies attacking them or their owner.
- Fixed Skill 2's bind and area damage, Xianjing's rock spikes, and Skill 3's aura affecting allies.

## v1.3.7 (2026-11-28)

- 云山亭进出改用物理传送，并调整睡袋传送的取消处理，以及镜头、云雾与雨声音效的切换。
- 调整守卫槽位与工作模式同步，改善诗意徽章位置的加载与重置。
- 修正诗卷冷却检查、二技能束缚目标判定和三技能减伤参数。
- 调整令的灯笼燃尽时的照明与烟雾状态，以及补充燃料后恢复照明的逻辑。
---
- Cloud Pavilion now uses physics teleportation. Updated bedroll teleport cancellation and camera, mist, and rain sound transitions.
- Updated guard slot and work mode synchronization and improved loading and resetting the Poetry badge position.
- Corrected poem cooldown checks, Skill 2 shackle targeting, and Skill 3 damage reduction.
- Updated light and smoke behavior when Ling's Lantern runs out of fuel and how it resumes after refueling.

## v1.3.6 (2026-11-28)

- 进出云山亭时使用游戏的物理传送接口。
---
- Entering and leaving Cloud Pavilion now uses the game's physics teleport API.

## v1.3.5 (2026-10-05)

- 召唤物击杀现在会与玩家共享 kill currency 和经验奖励。
---
- Summon kills now share kill currency and experience rewards with the player.

## v1.3.4 (2026-09-26)

- 新增 Japanese、Mandarin、dialect、Korean 多语言随机闲聊语音，并优化为短句随机播放且多端同步
- 新增守卫消失处理，优化角色换人时的守卫管理
---
- Added Japanese, Mandarin, dialect, and Korean random chatter voices with short, synchronized playback across clients
- Added guard disappearance handling and improved guard management when switching characters


## v1.3.3 (2026-08-31)

- 禁用迷你地图实体缓存以提高性能
- 重构代码结构，提升可读性与可维护性
---
- Disabled minimap entity caching to improve performance
- Refactored the code structure to improve readability and maintainability

## v1.3.2 (2026-08-07)

- Added language selection feature | 添加语言选择功能
- Language now automatically follows the game's language | 语言自动跟随游戏语言
- Updated release script to check the project root directory | 更新发布脚本以检查项目根目录

## v1.3.1 (2026-07-28)

- Added fallback to English for unsupported languages to prevent crashes | 添加对不支持语言的处理，确保回退到英文以避免崩溃

## v1.3.0 (2026-07-28)

- Updated publishing configuration with Steam Workshop dependencies | 更新发布配置，添加工作坊依赖项

## v1.2.0 (2026-07-28)

- Internal tooling and pipeline updates | 内部工具链更新

本项目的所有重要变更。
