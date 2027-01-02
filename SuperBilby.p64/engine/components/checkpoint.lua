---Holds a position for a CheckpointResponder to return to when respawning
---@class Checkpoint : Component
Checkpoint = { Name = "Checkpoint" }
Checkpoint.__index = setmetatable(Checkpoint, Component)

---Constructs a new Checkpoint component
---@param owner Cog
---@return Checkpoint
function Checkpoint.New(owner)
  local base = Component.New(owner)
  ---@class Checkpoint
  ---@field Sprite Sprite
  local inst = setmetatable(base, Checkpoint)

  inst.Dependencies = {
    "Sprite",
  }

  inst.Offset = vec(0, 0)
  inst.Active = false
  inst.BounceTimer = 0
  inst.BounceDuration = 10
  inst.BounceHeight = 4
  inst.DefaultPalette = {}
  inst.ActivePalette = {
    [7] = 10,
    [6] = 9,
  }
  inst.DefaultOffsetY = 0

  return inst
end


function Checkpoint:Init()
  self.DefaultPalette = self.Sprite.Palette
  self.DefaultOffsetY = self.Sprite:GetOffsetY()
end


---@return number x
---@return number y
function Checkpoint:GetPosXY()
  return self.Owner.Pos.x + self.Offset.x, self.Owner.Pos.y + self.Offset.y
end


---@param checkpointResponder CheckpointResponder
---@return number x
---@return number y
function Checkpoint:OnResponded(checkpointResponder)
  if not self.Active then self:Activate() end

  return self:GetPosXY()
end


function Checkpoint:Activate()
  self.Active = true
  self.Sprite.Palette = self.ActivePalette
end


function Checkpoint:Deactivate()
  self.Active = false
  self.Sprite.Palette = self.DefaultPalette
end


function Checkpoint:Bounce()
  self.BounceTimer = self.BounceDuration
end


function Checkpoint:Update()
  self.BounceTimer -= 1
  if self.BounceTimer <= 0 then
    self.Sprite:SetOffsetY(self.DefaultOffsetY)
    return
  end
  local t = 1 - self.BounceTimer / self.BounceDuration
  local inner = 2 * t - 1
  local outer = 1 - inner * inner
  local y = outer * self.BounceHeight
  self.Sprite:SetOffsetY(self.DefaultOffsetY + y)
end


---@class Cog
---@field Checkpoint? Checkpoint
