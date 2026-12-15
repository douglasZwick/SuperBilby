---@class GraphicsSystem : System
GraphicsSystem = {
  Graphicals = {}, ---@type Graphical[]
  DebugShapes = {}, ---@type DebugShape[]
  -- What color to use to clear the screen.
  -- TODO:
  --   find a way to put this in a Level object or in the LoadedMap data somehow
  ClearColorIndex = 3,
}


---Adds the given graphical to the system
---@param graphical Graphical
function GraphicsSystem:Add(graphical)
  add(self.Graphicals, graphical)
end


---Removes the given graphical from the system
---@param graphical Graphical
function GraphicsSystem:Remove(graphical)
  local count = #self.Graphicals
  for i = 1, count do
    if self.Graphicals[i].Id == graphical.Id then
      self.Graphicals[i] = self.Graphicals[count]
      self.Graphicals[count] = nil
      return
    end
  end
end


---Adds the given debug shape to the system
---@param shape DebugShape
function GraphicsSystem:AddDebugShape(shape)
  add(self.DebugShapes, shape)
end


---Clears the screen with the color specified by the given index
function GraphicsSystem:Cls()
  cls(self.ClearColorIndex)
end


---Politely asks each graphical to draw itself
function GraphicsSystem:Draw()
  Maps.Draw()

  for _, graphical in ipairs(self.Graphicals) do
    graphical:Draw()
  end
end


---Converts a world-space point to Picotron-specific Y-down XY integers
---@param worldPos Userdata
---@return integer
---@return integer
function GraphicsSystem.WorldToScreenXY(worldPos)
  local x = math.floor(worldPos.x) --[[@as integer]]
  local y = math.floor(worldPos.y) --[[@as integer]]

  y = Maps.Current.Height - y

  return x, y
end


---Draws a sprite with the given index at the given world-space coordinates
---@param tileIndex integer
---@param worldPos Userdata
function GraphicsSystem:Spr(tileIndex, worldPos)
  local x, y = GraphicsSystem.WorldToScreenXY(worldPos)
  spr(tileIndex, x, y)
end
