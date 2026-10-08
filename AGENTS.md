# 令项目协作约定

## 共享规范与依赖

- 通用的 DST Lua、Prefab、状态图、客户端/主机分层、国际化、资源处理、发布和验证规范，统一遵循共享项目 `DST-Arknights-AICoding` 中与任务匹配的 skill；本文件只补充令项目特有约定。
- 本项目依赖 `DST-Arknights-Nexus`（源枢）。源枢的位置从记忆中查找；记忆不明确时先询问用户。保持 `modinfo.lua` 的依赖键和源枢提供的运行时 API 契约，不在本项目复制源枢实现。

## 入口与玩法范围

- `modmain.lua` 负责角色、技能、守卫、容器、诗歌、建筑、语音和资源注册；`modworldgenmain.lua` 负责云中庭院等世界生成内容。
- `modmain/ling_skill.lua`、`ling_elite.lua`、`summon_guard.lua` 和 `ling_guard_containers.lua` 维护技能、精英化、召唤守卫和守卫容器。
- `modmain/ling_jars.lua`、`ling_poetry.lua`、`poem.lua`、`ling_desk.lua`、`ling_bookshelf.lua`、`ling_cloud_pavilion.lua` 和 `ling_dream_island.lua` 维护令的器物、诗歌、书桌、书架、云中庭院和梦境岛玩法。
- `scripts/` 中的角色、守卫、建筑、物品和 UI Prefab 必须与 `modmain.lua` 的 `PrefabFiles` 和图集注册保持一致。

## 资源与文案约定

- 运行时资源位于 `anim/`、`images/`、`sound/` 和 `bigportraits/`；可编辑动画和图片来源优先使用 `animSource/`、`imageSource/`，不要只改生成资源。
- `languages/ling_chinese_s.po`、`ling_english.po`、`speech_ling.lua` 和 `ling_voice.lua` 共同维护双语文本与多语言语音；新增文本时保持语言键和语音注册一致。
- `docs/voicemap.md` 记录语音事件与资源映射；修改语音时同步更新映射和对应音频工程/运行时文件。
- 令的守卫行为、召回/容器、诗歌和建筑玩法存在跨模块联动，修改其中一项时先检查相关 RPC、组件和 UI 调用链。

## 项目专属检查

- 修改守卫、世界生成或建筑时，分别检查 `modmain.lua`、`modworldgenmain.lua`、Prefab 注册、地图布局和双语文本。
- 修改动画、图片或语音时，确认来源、生成物、图集/事件注册和 `docs/voicemap.md` 仍一致；通用检查与发布流程遵循 `DST-Arknights-AICoding` 的 skill。