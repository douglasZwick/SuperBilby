---Draws a TextRenderer's buffer to the HUD (as opposed to drawing to the world)
---@class HudText : Widget
HudText = { Name = "HudText" }
HudText.__index = setmetatable(HudText, Widget)

---Constructs a new HudText component
---@param owner Cog
---@return HudText
function HudText.New(owner)
  local base = Widget.New(owner)
  ---@class HudText
  ---@field TextRenderer TextRenderer
  local inst = setmetatable(base, HudText)

  inst.Dependencies = {
    "TextRenderer",
  }

  return inst
end


function HudText:DrawContent()
  local buffer = self.TextRenderer:GetBuffer()
  local x, y = self:GetOffsetXY()
  Graphics:DrawSprite(buffer, x, y)
end


---@class Cog
---@field HudText? HudText
