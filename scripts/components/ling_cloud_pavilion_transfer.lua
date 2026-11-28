local CONSTANTS = require "ark_constants_ling"

local function GetEnterKnownLocationKey()
  return "cloudpavilion_enter_" .. tostring(TheShard:GetShardId())
end

local function GetEnterEntityKey()
  return "cloudpavilion_enter_" .. tostring(TheShard:GetShardId())
end

local LingCloudPavilionTransfer = Class(function(self, inst)
    self.inst = inst
    if not self.inst.components.knownlocations then
      self.inst:AddComponent("knownlocations")
    end
    if not self.inst.components.entitytracker then
      self.inst:AddComponent("entitytracker")
    end
end)

function LingCloudPavilionTransfer:CanEnterCloudPavilion(enterInst)
  -- 只有主世界才能进入云山亭
  return TheWorld.ismastershard and not self._teleporting and not IsEntityInCloudPavilion(self.inst)
end

local function Teleport(self, targetPos, onteleport)
  if not targetPos or self._teleporting then
    return false
  end
  local inst = self.inst
  self._teleporting = true
  inst:SnapCamera()
  inst:ScreenFade(false, CONSTANTS.LING_TRANSFER_FADE_TIME)
  if inst.components.fader then
    inst.components.fader:Fade(1, 0, CONSTANTS.LING_TRANSFER_FADE_TIME, function(val)
      inst.AnimState:SetMultColour(1, 1, 1, val)
    end)
  end
  inst:DoTaskInTime(CONSTANTS.LING_TRANSFER_FADE_TIME, function()
    inst.Physics:Teleport(targetPos.x, targetPos.y, targetPos.z)
    self._teleporting = nil
    if onteleport then
      onteleport()
    end
    inst:SnapCamera()
    inst:ScreenFade(true, CONSTANTS.LING_TRANSFER_FADE_TIME)
    if inst.components.fader then
      inst.components.fader:Fade(0, 1, CONSTANTS.LING_TRANSFER_FADE_TIME, function(val)
        inst.AnimState:SetMultColour(1, 1, 1, val)
      end)
    end
  end)
  return true
end

function LingCloudPavilionTransfer:EnterCloudPavilion(enterInst)
  if not self:CanEnterCloudPavilion(enterInst) then
    return
  end
  local target = TheWorld.components.ling_interiorspawner:GetGlobalInstance()
  if not target or not target:IsValid() then
    return
  end
  local enterPos
  if enterInst then
    self.inst.components.entitytracker:TrackEntity(GetEnterEntityKey(), enterInst)
    enterPos = enterInst:GetPosition()
  else
    self.inst.components.entitytracker:ForgetEntity(GetEnterEntityKey())
    enterPos = self.inst:GetPosition()
  end
  self.inst.components.knownlocations:RememberLocation(GetEnterKnownLocationKey(), enterPos)
  return Teleport(self, target:GetPosition())
end

function LingCloudPavilionTransfer:ExitCloudPavilion()
  local enterPos = self.inst.components.knownlocations:GetLocation(GetEnterKnownLocationKey())
  if not enterPos then
    return
  end
  return Teleport(self, enterPos, function()
    self.inst.components.knownlocations:ForgetLocation(GetEnterKnownLocationKey())
    self.inst.components.entitytracker:ForgetEntity(GetEnterEntityKey())
  end)
end

return LingCloudPavilionTransfer
