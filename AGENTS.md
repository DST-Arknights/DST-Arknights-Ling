# 令项目协作约定

## 共享规范与依赖

- 通用 DST 开发规范与工作流按需遵循 `DST-Arknights-AICoding` 的对应 skill；本文件只记录令项目特有约定。
- 本项目依赖 `DST-Arknights-Nexus`（源枢）；保持 `modinfo.lua` 依赖键和源枢运行时 API 契约，不在本项目复制源枢实现或写入本机路径。

## 入口与玩法范围

- `modmain.lua` 负责角色、技能、守卫、容器、诗歌、建筑、语音和资源注册；`modworldgenmain.lua` 负责云中庭院等世界生成内容。
- `modmain/ling_skill.lua`、`ling_elite.lua`、`summon_guard.lua` 和 `ling_guard_containers.lua` 维护技能、精英化、召唤守卫和守卫容器。
- `modmain/ling_jars.lua`、`ling_poetry.lua`、`poem.lua`、`ling_desk.lua`、`ling_bookshelf.lua`、`ling_cloud_pavilion.lua` 和 `ling_dream_island.lua` 维护器物、诗歌、书桌、书架、云中庭院和梦境岛玩法。
- 令的守卫行为、召回/容器、诗歌和建筑存在跨模块联动，修改其一时需检查相关 RPC、组件与 UI 调用链，并保持 `PrefabFiles` 和图集注册一致。

## 资源、文案与发布

- 运行时资源位于 `anim/`、`images/`、`sound/` 和 `bigportraits/`；新动画与纹理直接编辑原生格式并输出 `anim/*.zip` / `images/`，临时工作放 `temp/`（不再维护额外的 `animSource/`、`imageSource/` 与 `SCML`）。
- `languages/ling_chinese_s.po`、`ling_english.po`、`speech_ling.lua`、`ling_voice.lua` 与 `docs/voicemap.md` 维护双语文本与语音事件映射；改语音需同步映射和运行时音频。
- 发布入口为 `tools/publish.ps1`（委托源枢统一发布流程）；Agent 执行发布时在 `temp/` 编写 UTF-8 双语摘要，通过 `-Bump <patch|minor|major> -ChangelogFile <路径>` 执行（先 `-DryRun`）。

## 项目专属检查

- 修改守卫、世界生成或建筑时，检查 `modmain.lua`、`modworldgenmain.lua`、Prefab 注册、地图布局、图集/语音注册与双语 PO 一致性。
