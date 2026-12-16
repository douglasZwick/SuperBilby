---@class Sprite : Graphical
Sprite = {}
Sprite.__index = Sprite
setmetatable(Sprite, Graphical)

---Constructs a new Sprite component
---@param owner Cog
---@return Sprite
function Sprite.New(owner)
  local base = Graphical.New("Sprite", owner)
  ---@class Sprite
  local inst = setmetatable(base, Sprite)

  inst.TileIndex = 0

  return inst
end


function Sprite:Draw()
  local x = self.Owner.Pos.x + self.Offset.x
  local y = self.Owner.Pos.y + self.Offset.y
  local worldPos = self.Owner.Pos + self.Offset
  GraphicsSystem:DrawSprite(self.TileIndex, worldPos.x, worldPos.y)
end
