---Draws a sprite to the HUD
---@class HudSprite : Widget
HudSprite = { Name = "HudSprite" }
HudSprite.__index = setmetatable(HudSprite, Widget)

---Constructs a new HudSprite component
---@param owner Cog
---@return HudSprite
function HudSprite.New(owner)
  local base = Widget.New(owner)
  ---@class HudSprite
  local inst = setmetatable(base, HudSprite)

  inst.TileIndex = 0

  return inst
end


function HudSprite:DrawContent()
  local x, y = self:GetOffsetXY()
  Graphics:DrawSprite(self.TileIndex, x, y)
end


---@class Cog
---@field HudSprite? HudSprite
