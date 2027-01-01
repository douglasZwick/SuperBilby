---Draws a TextRenderer's buffer to the world (as opposed to drawing to the HUD)
---@class TextSprite : Graphical
TextSprite = { Name = "TextSprite" }
TextSprite.__index = setmetatable(TextSprite, Graphical)

---Constructs a new TextSprite component
---@param owner Cog
---@return TextSprite
function TextSprite.New(owner)
  local base = Graphical.New(owner)
  ---@class TextSprite
  ---@field TextRenderer TextRenderer
  local inst = setmetatable(base, TextSprite)

  inst.Dependencies = {
    "TextRenderer",
  }

  return inst
end


function TextSprite:Draw()
  local buffer = self.TextRenderer:GetBuffer()
  local x, y = self:GetWorldXY()
  Graphics:DrawSprite(buffer, x, y)
end
  

---@class Cog
---@field TextSprite? TextSprite
