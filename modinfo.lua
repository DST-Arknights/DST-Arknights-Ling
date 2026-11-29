-- 对不支持的语言兜底到英文（DST 原版 ChooseTranslationTable 只回退到 tbl[1]，
-- 但我们用字典键值而非数字索引，非 en/zh 语言会返回 nil 导致崩溃）
local function T(tbl)
    return ChooseTranslationTable(tbl) or tbl["en"]
end

name = T({
    en = "Ling",
    zh = "令"
})
version = "1.3.8"

-- 版本更新说明（由发布脚本自动维护，请勿手动编辑）
local UPDATE_EN = [[
v1.3.8 (2026-11-29)
- Fixed guards choosing allies as targets. Guards still prioritize enemies attacking them or their owner.
- Fixed Skill 2's bind and area damage, Xianjing's rock spikes, and Skill 3's aura affecting allies.
---
v1.3.7 (2026-11-28)
- Cloud Pavilion now uses physics teleportation. Updated bedroll teleport cancellation and camera, mist, and rain sound transitions.
- Updated guard slot and work mode synchronization and improved loading and resetting the Poetry badge position.
- Corrected poem cooldown checks, Skill 2 shackle targeting, and Skill 3 damage reduction.
- Updated light and smoke behavior when Ling's Lantern runs out of fuel and how it resumes after refueling.
]]

local UPDATE_ZH = [[
v1.3.8 (2026-11-29)
- 修复守卫主动索敌误选友军。守卫仍会优先对付攻击自己或主人的目标。
- 修复二技能的禁锢和范围伤害、弦惊岩刺及三技能光环误伤友军的问题。
---
v1.3.7 (2026-11-28)
- 云山亭进出改用物理传送，并调整睡袋传送的取消处理，以及镜头、云雾与雨声音效的切换。
- 调整守卫槽位与工作模式同步，改善诗意徽章位置的加载与重置。
- 修正诗卷冷却检查、二技能束缚目标判定和三技能减伤参数。
- 调整令的灯笼燃尽时的照明与烟雾状态，以及补充燃料后恢复照明的逻辑。
]]

description = T({
    en = [[The wildfire on the plains never dies; in a single night, every traveler longs for home.

Current version: ]] .. version .. "\n" .. UPDATE_EN .. [[

Feedback channels for requests and suggestions:
Issues: https://github.com/DST-Arknights/DST-Arknights-Ling/issues
QQ: 3139902761
Email: tohsakakuro@outlook.com
QQ Group: 666511586

Everyone is welcome to participate!]],
    zh = [[长风不灭原上火，一夜征夫尽望乡。

当前版本: ]] .. version .. "\n" .. UPDATE_ZH .. [[

需求与建议反馈渠道:
Issues: https://github.com/DST-Arknights/DST-Arknights-Ling/issues
QQ: 3139902761
Email: tohsakakuro@outlook.com
QQ群: 666511586

欢迎大家积极参与!]]
})
author = "让 望月心灵"
forumthread = "https://github.com/DST-Arknights/DST-Arknights-Ling/issues"

api_version = 10

dont_starve_compatible = false
reign_of_giants_compatible = false

dst_compatible = true
all_clients_require_mod = true

icon_atlas = "modicon.xml"
icon = "modicon.tex"

server_filter_tags = {"character", "Ling", "arknights", "令", "明日方舟"}
configuration_options = { {
    name = "language",
    label = T({
        en = "Text Language",
        zh = "界面文本语言"
    }),
    hover = T({
        en = "Choose the language of the mod UI text (Auto follows game language)",
        zh = "选择模组界面文本的语言 (Auto 跟随游戏语言)"
    }),
    options = {{
        description = T({
            en = "Auto (follow game)",
            zh = "自动 (跟随游戏)"
        }),
        data = "auto"
    }, {
        description = T({
            en = "Simplified Chinese",
            zh = "简体中文"
        }),
        data = "zh"
    }, {
        description = T({
            en = "English",
            zh = "英文"
        }),
        data = "en"
    }},
    default = "auto"
}, {
    name = "voice_language",
    label = T({
        en = "Choose Voice Language",
        zh = "选择角色语音语言"
    }),
    hover = T({
        en = "Choose the language of the voice",
        zh = "选择角色语音的语言"
    }),
    options = {{
        description = T({
            en = "Japanese",
            zh = "日语"
        }),
        data = "japanese"
    }, {
        description = T({
            en = "Mandarin",
            zh = "汉语-普通话"
        }),
        data = "mandarin"
    }, {
        description = T({
            en = "Dialect",
            zh = "汉语-方言"
        }),
        data = "dialect"
    }, {
        description = T({
            en = "Korean",
            zh = "韩语"
        }),
        data = "korea"
    }, {
        description = T({
            en = "Auto",
            zh = "自动"
        }),
        data = "auto"
    }},
    default = "auto"
}}
mod_dependencies = {
    {["DST-Arknights-Nexus"] = false},
}
