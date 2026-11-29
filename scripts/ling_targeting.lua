local CONSTANTS = require("ark_constants_ling")
local getGuardConfig = require("ling_guard_config").getGuardConfig
local Targeting = rawget(_G, "ArkTargeting")

local MUST_TAGS = {"_combat"}
local EXCLUDE_TAGS = {"playerghost", "INLIMBO", "player", "companion", "wall", "ling_summon"}

-- 领主附近扫描缓存（减少多守卫重复扫描）
local LEADER_SCAN_CACHE = {}
local CACHE_TTL = 0.25 -- 秒，足够短以保证新鲜度

local function find_ents_near_leader_cached(leader, radius)
  if leader == nil or not leader:IsValid() or radius == nil or radius <= 0 then
    return {}
  end

  local now = GetTime and GetTime() or os.clock()
  local guid = leader.GUID
  local entry = LEADER_SCAN_CACHE[guid]
  if entry == nil then
    entry = {
      radii = {},
      listener_added = false
    }
    LEADER_SCAN_CACHE[guid] = entry
  end

  if not entry.listener_added then
    leader:ListenForEvent("onremove", function()
      LEADER_SCAN_CACHE[guid] = nil
    end)
    entry.listener_added = true
  end

  local rec = entry.radii[radius]
  if rec == nil or (now - rec.time) > CACHE_TTL then
    local pos = leader:GetPosition()
    local ents = TheSim:FindEntities(pos.x, pos.y, pos.z, radius, MUST_TAGS, EXCLUDE_TAGS)
    rec = {
      time = now,
      pos = pos,
      ents = ents
    }
    entry.radii[radius] = rec
  end

  -- 取用时过滤：剔除失效、进出虚空、以及已不在范围内的实体
  local filtered = {}
  local r2 = radius * radius
  for i = 1, #rec.ents do
    local e = rec.ents[i]
    if e ~= nil and e:IsValid() and not e:IsInLimbo() then
      -- 使用当前 leader 位置做实时半径校验，避免过期位置导致误差
      if leader:GetDistanceSqToInst(e) <= r2 then
        table.insert(filtered, e)
      end
    end
  end
  return filtered
end

local function HasGuardThreat(inst, guy)
  if guy:HasAnyTag("player", "companion", "wall", "ling_summon") then
    return false
  end

  local leader = inst.components.follower and inst.components.follower.leader or nil
  local combat = guy.components.combat
  return combat:TargetIs(inst) or (leader and combat:TargetIs(leader))
    or guy:HasAnyTag("monster", "pirate", "merm", "wonkey")
end

local function IsThreatToGuard(inst, guy)
  return Targeting ~= nil and Targeting.CanAutoTarget(inst, guy, { threat = HasGuardThreat })
end

local function list_to_set(list)
  local t = {}
  for _, v in ipairs(list) do
    t[v] = true
  end
  return t
end

local function intersect_lists(a, b)
  local setb = list_to_set(b)
  local res = {}
  for _, v in ipairs(a) do
    if setb[v] then
      table.insert(res, v)
    end
  end
  return res
end

local function union_lists(a, b)
  local set = {}
  local res = {}
  for _, v in ipairs(a) do
    if not set[v] then
      set[v] = true;
      table.insert(res, v)
    end
  end
  for _, v in ipairs(b) do
    if not set[v] then
      set[v] = true;
      table.insert(res, v)
    end
  end
  return res
end

local function find_ents_at(pos, radius)
  if not pos or not radius or radius <= 0 then
    return {}
  end
  return TheSim:FindEntities(pos.x, pos.y, pos.z, radius, MUST_TAGS, EXCLUDE_TAGS)
end

-- 依据规则选取目标：不同模式下按“多个范围的交集”过滤
local function SelectTarget(inst)
  if Targeting == nil or inst == nil or inst:IsInLimbo() then
    return nil
  end
  local guardConfig = getGuardConfig(inst)
  local leader = inst.components.follower and inst.components.follower.leader or nil

  local leader_def = guardConfig.LEADER_DEFENSE_DIST
  local candidates = nil
  local mode = inst.components.ling_guard:GetBehaviorMode()
  if mode == CONSTANTS.GUARD_BEHAVIOR_MODE.GUARD then
    local guard_range = guardConfig.GUARD_RANGE
    local guard_pos = inst.components.ling_guard.guard_pos

    local list_self = find_ents_at(inst:GetPosition(), guardConfig.DEFENSE_DIST)
    candidates = list_self
    -- 守模式：候选 = 自己的防御范围 ∪ 守卫范围 ∪（若主人位于守卫范围内，则再 ∪ 主人周围的威胁半径）
    local list_guard = find_ents_at(guard_pos, guard_range)
    candidates = union_lists(candidates, list_guard)
    if leader and leader:GetDistanceSqToPoint(guard_pos:Get()) <= (guard_range * guard_range) then
      local list_leader = find_ents_near_leader_cached(leader, leader_def)
      candidates = union_lists(candidates, list_leader)
    end
  else
    -- 慎/攻：自己的防御距离 ∪ 主人的防御距离
    local list_self = find_ents_at(inst:GetPosition(), guardConfig.DEFENSE_DIST)
    local list_leader = leader and find_ents_near_leader_cached(leader, leader_def) or {}
    candidates = union_lists(list_self, list_leader)
  end

  return Targeting.FindAutoTarget(inst, {
    candidates = candidates,
    center = leader and leader:GetPosition() or inst:GetPosition(),
    threat = HasGuardThreat,
    priority = function(actor, guy)
      -- 保留对正在攻击守卫或主人的目标的优先权，再按离主人的距离选择。
      local combat = guy.components.combat
      local attacking = combat:TargetIs(actor) or (leader and combat:TargetIs(leader))
      return (attacking and 0 or -20000) - (leader or actor):GetDistanceSqToInst(guy)
    end,
  })
end

return {
  IsThreatToGuard = IsThreatToGuard,
  SelectTarget = SelectTarget
}

