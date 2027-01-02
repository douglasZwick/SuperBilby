---@class Graphical : Component
Graphical = { Name = "Graphical" }
Graphical.__index = setmetatable(Graphical, Component)

---Constructs a new Graphical component
---@param owner Cog
---@return Graphical
function Graphical.New(owner)
  local base = Component.New(owner)
  ---@class Graphical
  local inst = setmetatable(base, Graphical)

  -- **DO NOT SET DIRECTLY.** Call SetPriority instead, so that this graphical can set the graphics system's Dirty flag in response.
  inst.Priority = 0
  inst.Offset = vec(-Const.TILE_HALF, Const.TILE_HALF)
  ---@type PaletteMap
  inst.Palette = {}

  return inst
end


function Graphical:GetWorldX() return self.Owner.Pos.x + self.Offset.x end
function Graphical:GetWorldY() return self.Owner.Pos.y + self.Offset.y end
function Graphical:GetWorldXY()
  return self.Owner.Pos.x + self.Offset.x, self.Owner.Pos.y + self.Offset.y
end
function Graphical:GetOffsetX() return self.Offset.x end
function Graphical:GetOffsetY() return self.Offset.y end
function Graphical:GetOffsetXY() return self.Offset.x, self.Offset.y end
---@param x number
function Graphical:SetOffsetX(x)
  self.Offset.x = x
end
---@param y number
function Graphical:SetOffsetY(y)
  self.Offset.y = y
end
---@param x number
---@param y number
function Graphical:SetOffsetXY(x, y)
  self.Offset.x = x
  self.Offset.y = y
end


function Graphical:SetPriority(priority)
  self.Priority = priority
  Graphics.Dirty = true
end


---@return integer
function Graphical:GetEffectivePriority()
  return self.Priority
end


function Graphical:Attached()
  Graphics:Add(self)
end


function Graphical:Detached()
  Graphics:Remove(self)
end


function Graphical:Draw() end


--------


---@alias PaletteMap table<integer, integer>
