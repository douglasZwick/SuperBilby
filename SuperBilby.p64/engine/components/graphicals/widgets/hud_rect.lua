---Draws this object's AABB as a rectangle on the HUD
---@class HudRect : Widget
HudRect = { Name = "HudRect" }
HudRect.__index = setmetatable(HudRect, Widget)

---Constructs a new HudRect component
---@param owner Cog
---@return HudRect
function HudRect.New(owner)
  local base = Widget.New(owner)
  ---@class HudRect
  local inst = setmetatable(base, HudRect)

  inst.ColorIndex = 7
  inst.Filled = true

  return inst
end


function HudRect:DrawContent()
  local x0, y0 = self.Owner:GetWorldL(), self.Owner:GetWorldT()
  local x1, y1 = self.Owner:GetWorldR(), self.Owner:GetWorldB()
  Graphics:DrawRect(x0, y0, x1, y1, self.ColorIndex, self.Filled)
end


---@class Cog
---@field HudRect? HudRect
