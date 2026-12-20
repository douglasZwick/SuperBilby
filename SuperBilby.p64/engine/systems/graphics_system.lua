---@class GraphicsSystem : System
GraphicsSystem = {
  Graphicals = {}, ---@type Graphical[]
  DebugShapes = {}, ---@type DebugShape[]
  -- What color to use to clear the screen.
  -- TODO:
  --   find a way to put this in a Level object or in the LoadedMap data somehow
  ---@type ColorIndex
  ClearColorIndex = 3,
  -- Increments by one every frame. Useful for things that need to be visible against any color.
  ---@type ColorIndex
  CyclingColorIndex = 0,
  -- Increments by one every frame, but can be paused. Preferred in non-debugging use cases.
  ---@type ColorIndex
  PausableColorIndex = 0,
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
---@param x number
---@param y number
---@return integer
---@return integer
function GraphicsSystem.WorldToScreenXY(x, y)
  local screenX = math.floor(x) --[[@as integer]]
  -- CONSIDER:
  --   Maybe math.ceil would be more correct here
  local screenY = math.floor(y) --[[@as integer]]

  screenY = Maps.Current.Height - screenY

  return screenX, screenY
end


---Draws a sprite with the given index at the given world-space coordinates
---@param tileIndex integer
---@param x number
---@param y number
function GraphicsSystem:DrawSprite(tileIndex, x, y)
  local screenX, screenY = GraphicsSystem.WorldToScreenXY(x, y)
  spr(tileIndex, screenX, screenY)
end


---Draws a single pixel at the given world-space coordinates with the given color index
---@param x number
---@param y number
---@param colorIndex ColorIndex
function GraphicsSystem:DrawPoint(x, y, colorIndex)
  local screenX, screenY = GraphicsSystem.WorldToScreenXY(x, y)
  pset(screenX, screenY, colorIndex)
end


-- function GraphicsSystem:DrawModulatingBox(x0, y0, x1, y1)
--   for y = y0, y1 do
--     for x = x0, x1 do
--       local screenX, screenY = GraphicsSystem.WorldToScreenXY(x, y)

--     end
--   end
-- end


function GraphicsSystem:DrawRect(x0, y0, x1, y1, colorIndex, filled)
  local screenX0, screenY0 = GraphicsSystem.WorldToScreenXY(x0, y0)
  local screenX1, screenY1 = GraphicsSystem.WorldToScreenXY(x1, y1)
  if filled then
    rectfill(screenX0, screenY0, screenX1, screenY1, colorIndex)
  else
    rect(screenX0, screenY0, screenX1, screenY1, colorIndex)
  end
end


function GraphicsSystem:DrawCircle(x, y, r, colorIndex, filled)
  local screenX, screenY = GraphicsSystem.WorldToScreenXY(x, y)
  if filled then
    circfill(screenX, screenY, r, colorIndex)
  else
    circ(screenX, screenY, r, colorIndex)
  end
end


function GraphicsSystem:IncrementCyclingColorIndex()
  self.CyclingColorIndex = (self.CyclingColorIndex + 1) % Const.PALETTE_HALF
end


function GraphicsSystem:IncrementPausableColorIndex()
  self.PausableColorIndex = (self.PausableColorIndex + 1) % Const.PALETTE_HALF
end
