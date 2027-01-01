---@class Sprite : Graphical
Sprite = { Name = "Sprite" }
Sprite.__index = setmetatable(Sprite, Graphical)

---Constructs a new Sprite component
---@param owner Cog
---@return Sprite
function Sprite.New(owner)
  local base = Graphical.New(owner)
  ---@class Sprite
  local inst = setmetatable(base, Sprite)

  inst.TileIndex = 0

  return inst
end


function Sprite:Draw()
  local x, y = self:GetWorldXY()
  Graphics:DrawSprite(self.TileIndex, x, y)
end


---@class Cog
---@field Sprite? Sprite
