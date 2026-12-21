---Specifies this cog as the thing the camera should focus on. It maintains a vec called TargetWorldPos that, by default, tracks its owner's world position. This default tracking can be toggled via TrackOwnerOnUpdate, in case something else wants manual control over tracking (such as a Mover). There should generally always be at most one of these active at a time, but I want to make it so that it can change from one moment to the next.
---@class CameraTarget : Component
CameraTarget = {}
CameraTarget.__index = CameraTarget
setmetatable(CameraTarget, Component)

---Constructs a new CameraTarget component
---@param owner Cog
---@return CameraTarget
function CameraTarget.New(owner)
  local base = Component.New("CameraTarget", owner)
  ---@class CameraTarget
  local inst = setmetatable(base, CameraTarget)

  inst.TargetWorldPos = vec(0, 0)
  inst.TrackOwnerOnUpdate = true
  
  return inst
end


function CameraTarget:Update()
  if not self.TrackOwnerOnUpdate then return end
  self:Set(self.Owner.Pos)
end


function CameraTarget:Get() return self.TargetWorldPos end
function CameraTarget:GetX() return self.TargetWorldPos.x end
function CameraTarget:GetY() return self.TargetWorldPos.y end
function CameraTarget:GetXY() return self.TargetWorldPos.x, self.TargetWorldPos.y end

function CameraTarget:Set(worldPos)
  self.TargetWorldPos.x, self.TargetWorldPos.y = worldPos.x, worldPos.y
end
function CameraTarget:SetX(worldX)
  self.TargetWorldPos.x = worldX
end
function CameraTarget:SetY(worldY)
  self.TargetWorldPos.y = worldY
end
function CameraTarget:SetXY(worldX, worldY)
  self.TargetWorldPos.x, self.TargetWorldPos.y = worldX, worldY
end


---@class Cog
---@field CameraTarget? CameraTarget
