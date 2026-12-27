local defaultDrawTarget = get_draw_target() --[[@as Userdata]]

---@class Graphics : System
Graphics = {
  ---@type Graphical[]
  Graphicals = {},
  Dirty = false,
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
  ---@type Userdata
  DefaultDrawTarget = defaultDrawTarget,
  CurrentDrawTarget = defaultDrawTarget,
}


---Adds the given graphical to the system
---@param graphical Graphical
function Graphics:Add(graphical)
  self.Dirty = true
  add(self.Graphicals, graphical)
end


---Removes the given graphical from the system
---@param graphical Graphical
function Graphics:Remove(graphical)
  local count = #self.Graphicals
  for i = 1, count do
    if self.Graphicals[i].Id == graphical.Id then
      self.Dirty = true
      self.Graphicals[i] = self.Graphicals[count]
      self.Graphicals[count] = nil
      return
    end
  end

  -- If we don't find the graphical, go ahead and throw. This function shouldn't ever be called with a graphical that isn't present
  error("Failed to find graphical that was to be removed")
end


---Clears the screen with the color specified by the given index
function Graphics:Cls()
  cls(self.ClearColorIndex)
end


function Graphics:Sort()
  table.sort(self.Graphicals, function(a, b)
    return a.Priority < b.Priority
  end)
  self.Dirty = false
end


---Sets up the Graphics system to draw to the given target
---@param drawTarget Userdata
function Graphics:SetDrawTarget(drawTarget)
  self.CurrentDrawTarget = drawTarget
end


---Resets the Graphics system so that it will draw to the default target
function Graphics:ResetDrawTarget()
  self.CurrentDrawTarget = self.DefaultDrawTarget
end


---Adjusts Picotron palettes accordingly. See manual for details:
---https://www.lexaloffle.com/dl/docs/picotron_manual.html#pal
---@overload fun(self:Graphics)
---@overload fun(self:Graphics, p: integer)
---@overload fun(self:Graphics, c0: integer, c1: integer, p?: integer)
---@param ... integer
function Graphics:Pal(...)
  pal(...)
end


---Politely asks each graphical to draw itself
function Graphics:Draw()
  Maps.Draw()

  if self.Dirty then
    self:Sort()
  end

  for _, graphical in ipairs(self.Graphicals) do
    graphical:Draw()
  end
end


---Converts a world-space point to Picotron-specific Y-down XY integers
---@param x number
---@param y number
---@return integer
---@return integer
function Graphics.WorldToScreenXY(x, y)
  local screenX = math.floor(x) --[[@as integer]]
  -- CONSIDER:
  --   Maybe math.ceil would be more correct here
  local screenY = math.floor(y) --[[@as integer]]

  screenY = Maps.Current.Height - screenY

  return screenX, screenY
end


---Draws a sprite with the given index at the given world-space coordinates
---@param sprite number | Userdata
---@param x number
---@param y number
function Graphics:DrawSprite(sprite, x, y)
  local screenX, screenY = Graphics.WorldToScreenXY(x, y)
  spr(sprite, screenX, screenY)
end


---Draws a single pixel at the given world-space coordinates with the given color index
---@param x number
---@param y number
---@param colorIndex ColorIndex
function Graphics:DrawPoint(x, y, colorIndex)
  local screenX, screenY = Graphics.WorldToScreenXY(x, y)
  pset(screenX, screenY, colorIndex)
end


-- function GraphicsSystem:DrawModulatingBox(x0, y0, x1, y1)
--   for y = y0, y1 do
--     for x = x0, x1 do
--       local screenX, screenY = GraphicsSystem.WorldToScreenXY(x, y)

--     end
--   end
-- end


function Graphics:DrawRect(x0, y0, x1, y1, colorIndex, filled)
  local screenX0, screenY0 = Graphics.WorldToScreenXY(x0, y0)
  local screenX1, screenY1 = Graphics.WorldToScreenXY(x1, y1)
  if filled then
    rectfill(screenX0, screenY0, screenX1, screenY1, colorIndex)
  else
    rect(screenX0, screenY0, screenX1, screenY1, colorIndex)
  end
end


function Graphics:DrawCircle(x, y, r, colorIndex, filled)
  local screenX, screenY = Graphics.WorldToScreenXY(x, y)
  if filled then
    circfill(screenX, screenY, r, colorIndex)
  else
    circ(screenX, screenY, r, colorIndex)
  end
end


function Graphics:IncrementCyclingColorIndex()
  self.CyclingColorIndex = (self.CyclingColorIndex + 1) % Const.PALETTE_HALF
end


function Graphics:IncrementPausableColorIndex()
  self.PausableColorIndex = (self.PausableColorIndex + 1) % Const.PALETTE_HALF
end
