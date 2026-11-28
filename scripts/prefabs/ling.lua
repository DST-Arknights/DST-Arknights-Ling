local MakePlayerCharacter = require "prefabs/player_common"
local CONSTANTS = require "ark_constants_ling"

local assets = {
  Asset("ANIM", "anim/ling.zip"),
  Asset("ATLAS", "images/map_icons/ling.xml"),
  Asset("SOUNDPACKAGE", "sound/ling.fev"),
  Asset("FILE", "sound/ling.fsb"),
}
local prefabs = {
  "ling_lantern",
  -- "silence_glass",
  -- "silence_coat",
  -- "silence_remote_control",
}
local start_inv = {
  "ling_lantern"
}


local function OnAttacked(inst, data)
  local attacker = data.attacker
  if attacker == nil then
    return
  end
  inst.components.combat:ShareTarget(attacker, 30, function(dude)
    return dude:HasTag("ling_summon") and dude.components.follower and dude.components.follower.leader == inst
  end, 10)
end

local function OnNewTarget(inst, data)
  local target = data.target
  if target == nil or target:HasTag("ling_summon") then
    ArkLogger:Debug("OnNewTarget: target is ling_summon", target)
    return
  end
  inst.components.combat:ShareTarget(target, 30, function(dude)
    return dude:HasTag("ling_summon") and dude.components.follower and dude.components.follower.leader == inst
  end, 10)
end

local function OnApplyElite(inst, elite, level)
  if inst.components.ling_poetry and elite then
    inst.components.ling_poetry:SetElite(elite)
  end
  local data = TUNING.LING.ELITE[elite]
  if not data then
    return
  end
  -- 更新基础属性
  inst.components.health.maxhealthaddmodifiers:SetModifier(inst, data.MAX_HEALTH_MODIFIED, "ling_elite_health")
  local currentHunger = inst.components.hunger.current
  inst.components.hunger:SetMax(data.MAX_HUNGER)
  inst.components.hunger:SetCurrent(currentHunger)
  local sanityPercent = inst.components.sanity:GetPercent()
  inst.components.sanity:SetMax(data.MAX_SANITY)
  inst.components.sanity:SetPercent(sanityPercent)
  -- 应用移动速度
  inst.components.locomotor:SetExternalSpeedMultiplier(inst, "ling_elite_speed", data.SPEED_MULTIPLIER)
  inst.components.combat.externaldamagemultipliers:SetModifier(inst, data.DAMAGE_MULTIPLIER, "ling_elite_damage")
  -- 应用睡眠抗性 (组件死亡会删除)
  if inst.components.grogginess then
    local mult = TUNING.CHANNELCAST_SPEED_MOD * data.SPEED_MULTIPLIER
    inst.components.grogginess:SetSpeedModMultiplier(1 / math.max(TUNING.MAX_GROGGY_SPEED_MOD, mult))
  end
  -- 应用召唤管理器槽位
  if inst.components.ling_summon_manager then
    ArkLogger:Debug("SetMaxSlots", data.MAX_GUARDS)
    inst.components.ling_summon_manager:SetMaxSlots(data.MAX_GUARDS)
  end
  -- 解锁书桌
  if elite == 2 and inst.components.builder then
    inst.components.builder:UnlockRecipe("ling_desk")
  end
  -- 所有召唤兽同步等级
  if inst.components.ling_summon_manager then
    inst.components.ling_summon_manager:OptionalAllGuard(function(guard)
      if guard.components.ling_guard then
        guard.components.ling_guard:SetLevel(elite)
      end
    end)
  end
end

local function OnReroll(inst)
  -- 移除所有的召唤物
  if inst.components.ling_summon_manager then
    inst.components.ling_summon_manager:DespawnAllGuards()
  end
end

local function OnPoetryChanged(inst, data)
  if inst.components.ark_elite then
    -- 取绝对值
    local exp = math.abs(data.diff)
    inst.components.ark_elite:AddExp(exp * 5)
  end
end

local function AddTimeExp(inst)
  if inst.components.ark_elite then
    inst.components.ark_elite:AddExp(1)
  end
end

-- ========== 养成类经验获取 ==========

-- 进食经验: 饱食度 ÷ 2
local function OnEat(inst, data)
  if inst.components.ark_elite and data.food and data.food.components.edible then
    local hunger_value = data.food.components.edible.hungervalue or 0
    local exp = math.floor(hunger_value / 2)
    if exp > 0 then
      inst.components.ark_elite:AddExp(exp)
    end
  end
end

-- 采摘经验: 固定10
local function OnPickSomething(inst, data)
  if inst.components.ark_elite then
    inst.components.ark_elite:AddExp(10)
  end
end

-- 完成劳动经验: 固定20 (砍树/挖矿/铲除等)
local function OnFinishedWork(inst, data)
  if inst.components.ark_elite then
    inst.components.ark_elite:AddExp(20)
  end
end

-- 烹饪经验: 固定50 (收获锅中食物时触发)
local function OnHarvestCooking(inst, data)
  if inst.components.ark_elite then
    inst.components.ark_elite:AddExp(50)
  end
end

-- 制作物品经验: 固定30
local function OnBuildItem(inst, data)
  if inst.components.ark_elite then
    inst.components.ark_elite:AddExp(30)
  end
end

-- 建造建筑经验: 固定50
local function OnBuildStructure(inst, data)
  if inst.components.ark_elite then
    inst.components.ark_elite:AddExp(50)
  end
end

-- ========================================

local function OnChangeArea(inst, area)
  local on_ling_island = area ~= nil and area.tags and table.contains(area.tags, "ling_dream_island")
  if on_ling_island or IsEntityInCloudPavilion(inst) then
    inst:AddDebuff("ling_dream_island_buff", "ling_dream_island_buff")
  else
    inst:RemoveDebuff("ling_dream_island_buff")
  end
  if on_ling_island and not inst._visited_dream_island then
    inst._visited_dream_island = true
    inst:DoTaskInTime(7, function()
      SayAndVoice(inst, "ANNOUNCE_ENTER_DREAM_ISLAND")
    end)
  end
end

local function IsIdleBasicGuardForNerd(guard)
  if guard == nil or not guard:IsValid() then
    return false
  end
  if guard.prefab ~= "ling_guard_basic" then
    return false
  end
  if guard.components == nil or guard.components.health == nil or guard.components.health:IsDead() then
    return false
  end
  if guard.components.combat ~= nil and guard.components.combat.target ~= nil then
    return false
  end
  if guard.sg:HasStateTag("busy") or guard.sg:HasStateTag("sleeping") then
    return false
  end
  return guard.sg:HasStateTag("idle")
end

local function OnEmote(inst, data)
  if inst.components == nil or inst.components.ling_summon_manager == nil then
    return
  end
  inst.components.ling_summon_manager:OptionalAllGuard(function(guard)
    if IsIdleBasicGuardForNerd(guard) then
      guard:PushEvent("ling_guard_do_nerd", {
        leader = inst,
        emote = data,
      })
    end
  end)
end

local function OnTalk(inst, data)
  -- local idleVoices = { "IDLE1", "IDLE2" }
  -- local voiceIndex = math.random(1, #idleVoices)
  -- SayAndVoice(inst, idleVoices[voiceIndex], { text = false }) -- 只语音不出文字气泡
end

local DEFAULT_SKILL_IDS = {
  "ling_skill1",
  "ling_skill2",
  "ling_skill3",
}

local function InstallDefaultSkills(inst)
  if inst._compatibility_skills then
    return
  end
  for _, skill_id in ipairs(DEFAULT_SKILL_IDS) do
    if inst.components.ark_skill:GetSkill(skill_id) == nil then
      inst.components.ark_skill:AddSkill(skill_id)
    end
  end
  inst._compatibility_skills = true
end

local function OnSave(inst, data)
  data._visited_dream_island = inst._visited_dream_island
  data._visited_cloud_pavilion = inst._visited_cloud_pavilion
  data._compatibility_skills = inst._compatibility_skills
end

local function OnLoad(inst, data)
  if data == nil then
    return
  end
  if data._visited_dream_island then
    inst._visited_dream_island = data._visited_dream_island
  end
  if data._visited_cloud_pavilion then
    inst._visited_cloud_pavilion = data._visited_cloud_pavilion
  end
  inst._compatibility_skills = data._compatibility_skills == true
  -- 兼容历史存档, 补装一次默认技能
  if not inst._compatibility_skills then
    InstallDefaultSkills(inst)
  end
end

local function OnNewSpawn(inst)
  InstallDefaultSkills(inst)
end

local function common_post_init(inst)
  inst:AddTag("ling")
  inst:AddTag("reader")
  inst:AddTag("ark_character")
  -- 随机闲聊语音: 随机说话状态可能只在客户端副本执行,
  -- 必须放 common_postinit 让服务端与客户端都能看到 (同 Wang/Mon3tr 做法)
  inst.talksoundoverride = TUNING.LING.VOICE_TALK_PATH
end

local function master_post_init(inst)
  inst.MiniMapEntity:SetIcon("ling.tex")
  inst.components.health:SetMaxHealth(50)
  -- 添加组件
  -- inst:AddComponent("ark_currency")
  inst:AddComponent("ling_poetry")
  inst:AddComponent("planarentity")
  inst:AddComponent("reader")
  inst:AddComponent("ling_summon_manager")
  inst:AddComponent("fader")
  inst:AddComponent("ling_cloud_pavilion_transfer")
  inst:AddComponent("knownlocations")
  inst:ListenForEvent("ling_poetry_changed", OnPoetryChanged)
  inst:AddComponent("ark_elite")
  inst.components.ark_elite:SetRarity(6)
  inst.components.ark_elite:SetOnApplyElite(OnApplyElite)
  inst.components.ark_elite:SetMaxHealthBonus(105)
  inst.components.ark_elite:SetMaxDamageBonus(21)

  inst:AddComponent("ark_skill")
  inst.components.ark_skill:DeclareBuiltin("ling_skill1", {
    requiredElite = 1,
    eliteLevelMap = { [1] = 1, [2] = 2, [3] = 3 },
  })
  inst.components.ark_skill:DeclareBuiltin("ling_skill2", {
    requiredElite = 2,
    eliteLevelMap = { [2] = 1, [3] = 2 },
  })
  inst.components.ark_skill:DeclareBuiltin("ling_skill3", {
    requiredElite = 3,
    eliteLevelMap = { [3] = 1 },
  })
  BindVoice(inst, "ling")

  inst.components.sanity.dapperness = 0.33

  -- 设置leader组件的回调函数
  inst.components.leader.onfolloweradded = function(leader, follower)
    inst:DoTaskInTime(0, function()
      if inst.components.ling_summon_manager then
        inst.components.ling_summon_manager:OnFollowerAdded(follower)
      end
    end)
  end

  inst.components.leader.onremovefollower = function(leader, follower)
    if inst.components.ling_summon_manager then
      inst.components.ling_summon_manager:OnFollowerLost(follower)
    end
  end

  -- 移除尸体
  inst.skeleton_prefab = nil

  -- 保存和加载由组件自动处理

  -- 添加催眠抗性
  inst.components.grogginess:SetResistance(10) -- 设置催眠抗性为10
  inst:ListenForEvent("attacked", OnAttacked)
  inst:ListenForEvent("newcombattarget", OnNewTarget)
  inst.components.petleash.IsFull = function(self)
    local count = 0
    for k, v in pairs(self.pets) do
      if not v:HasTag("ling_summon") then
        count = count + 1
      end
    end
    ArkLogger:Debug("ling:petleash:IsFull", count, self.maxpets)
    return count >= self.maxpets
  end

  inst.OnDespawn = function(inst, migrationdata)
    if migrationdata ~= nil then
      inst.components.ling_summon_manager.ready_to_migrate = true
      -- 非守状态的加入到petleash中
      local slots = inst.components.ling_summon_manager:GetAllSlots()
      for i, slot_data in ipairs(slots) do
        local guard = slot_data.inst
        if guard and guard:IsValid() then
          if guard.components.ling_guard and not (guard.components.ling_guard:GetBehaviorMode() == CONSTANTS.GUARD_BEHAVIOR_MODE.GUARD) then
            inst.components.petleash:AttachPet(guard)
            guard._ling_skip_remove_container_transfer = true
          end
        end
      end
    end
  end
  inst:ListenForEvent("ms_playerreroll", OnReroll)
  -- c_despawn / 月岩门换人走的是 ms_playerdespawnanddelete，不会触发 ms_playerreroll，
  -- 需要单独处理，否则守卫会失去主人留在世界上
  inst:ListenForEvent("ms_playerdespawnanddelete", function(world, player)
    if player == inst and inst.components.ling_summon_manager then
      inst.components.ling_summon_manager:DespawnAllGuards()
    end
  end, TheWorld)
  inst:ListenForEvent("changearea", OnChangeArea)
  inst:ListenForEvent("emote", OnEmote)

  inst:ListenForEvent("ontalk", OnTalk)

  -- 养成类经验事件监听
  inst:ListenForEvent("oneat", OnEat)                          -- 进食
  inst:ListenForEvent("picksomething", OnPickSomething)        -- 采摘
  inst:ListenForEvent("finishedwork", OnFinishedWork)          -- 完成劳动
  inst:ListenForEvent("builditem", OnBuildItem)                -- 制作物品
  inst:ListenForEvent("buildstructure", OnBuildStructure)      -- 建造建筑
  inst:ListenForEvent("learncookbookrecipe", OnHarvestCooking) -- 烹饪收获

  -- 复活后重新应用睡眠抗性
  inst:ListenForEvent("ms_respawnedfromghost", function()
    if inst.components.grogginess then
      local elite = inst.components.ark_elite and inst.components.ark_elite.elite or 1
      local data = TUNING.LING.ELITE[elite]
      local mult = TUNING.CHANNELCAST_SPEED_MOD * data.SPEED_MULTIPLIER
      inst.components.grogginess:SetSpeedModMultiplier(1 / math.max(TUNING.MAX_GROGGY_SPEED_MOD, mult))
    end
    if IsEntityInDreamIsland(inst) or IsEntityInCloudPavilion(inst) then
      inst:AddDebuff("ling_dream_island_buff", "ling_dream_island_buff")
    end
  end)
  inst:ListenForEvent("death", function()
    if IsEntityInDreamIsland(inst) then
      inst:DoTaskInTime(6, function()
        -- 复活
        if inst:HasTag("playerghost") then
          inst:DoTaskInTime(5, function()
            SayAndVoice(inst, "ANNOUNCE_REVIVE_IN_DREAM_ISLAND")
          end)
          inst:PushEvent("respawnfromghost", { source = inst })
        end
      end)
    end
  end)

  -- 免疫诅咒
  inst.components.cursable.IsCursable = function(self, item)
    return false
  end
  -- inst:DoPeriodicTask(60, AddTimeExp)
  -- 记录是否登陆过梦岛
  inst._visited_dream_island = false
  -- 记录是否登陆过云山亭
  inst._visited_cloud_pavilion = false
  inst.OnSave = OnSave
  inst.OnLoad = OnLoad
  inst.OnNewSpawn = OnNewSpawn
end

return MakePlayerCharacter("ling", prefabs, assets, common_post_init, master_post_init, start_inv)
