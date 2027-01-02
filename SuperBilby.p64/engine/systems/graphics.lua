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
  ---@type PaletteMap
  CurrentPalette = {},
  ---@type PaletteMap[]
  PaletteStack = {},
  ---@type Userdata
  DefaultDrawTarget = nil, --[[@as Userdata]]
  ---@type DrawContext[]
  DrawContextStack = {},
  ---@type number
  ReferenceHeight = -1,

  CameraAddress = 0x5510,
  ClipAddress = 0x5528,
}


function Graphics:Init()
  self.DefaultDrawTarget = get_draw_target()
end


---Called in Maps.Load when a new map is loaded
---@param map LoadedMap
function Graphics:OnMapLoaded(map)
  self.ReferenceHeight = map.Height
end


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


---Clears the screen with the color specified by the given index, or Graphics.ClearColorIndex by default
---@param colorIndex? integer
function Graphics:Cls(colorIndex)
  cls(colorIndex or self.ClearColorIndex)
end


function Graphics:Sort()
  table.sort(self.Graphicals, function(a, b)
    return a:GetEffectivePriority() < b:GetEffectivePriority()
  end)
  self.Dirty = false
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


---Gets the current draw context (draw target and internal camera values)
---@return DrawContext
function Graphics:GetDrawContext()
  ---@type DrawContext
  return {
    Target = get_draw_target(),
    CamState = peek8(Graphics.CameraAddress),
    ClipState = peek8(Graphics.ClipAddress),
    ReferenceHeight = self.ReferenceHeight,
  }
end


---Sets the draw context (draw target and internal camera values) to the given values
---@param drawContext DrawContext
function Graphics:SetDrawContext(drawContext)
  set_draw_target(drawContext.Target)
  poke8(Graphics.CameraAddress, drawContext.CamState)
  poke8(Graphics.ClipAddress, drawContext.ClipState)
  self.ReferenceHeight = drawContext.ReferenceHeight
end


---Pushes a palette onto the stack
---@param palette PaletteMap
function Graphics:PushPalette(palette)
  add(self.PaletteStack, self.CurrentPalette)
  self.CurrentPalette = palette
  self:ApplyCurrentPalette()
end


---Pops a palette off the stack
function Graphics:PopPalette()
  assert(#self.PaletteStack > 0, "Attempted to pop an empty PaletteStack")
  self.CurrentPalette = deli(self.PaletteStack)
  self:ApplyCurrentPalette()
end


function Graphics:ApplyCurrentPalette()
  self:Pal(0)
  for key, value in pairs(self.CurrentPalette) do
    self:Pal(key, value)
  end
end


---Pushes a draw target onto the stack, creating a new context for it and pushing the camera position along with it
---@param drawTarget Userdata
function Graphics:PushDrawContext(drawTarget)
  add(self.DrawContextStack, self:GetDrawContext())
  set_draw_target(drawTarget)
  camera()
  clip()
  self.ReferenceHeight = drawTarget:height()
end


function Graphics:PopDrawContext()
  assert(#self.DrawContextStack > 0, "Attempted to pop an empty DrawContextStack")
  self:SetDrawContext(deli(self.DrawContextStack))
end


---Politely asks each graphical to go draw itself
function Graphics:Draw()
  Maps.Draw()

  if self.Dirty then
    self:Sort()
  end

  Cam:PreDraw()

  for _, graphical in ipairs(self.Graphicals) do
    local shouldSwitch = next(graphical.Palette) != nil
      or next(self.CurrentPalette) != nil
    if shouldSwitch then
      self:PushPalette(graphical.Palette)
    end

    graphical:Draw()

    if shouldSwitch then
      self:PopPalette()
    end
  end
end


---Converts a non-native point to Picotron-specific Y-down XY integers
---@param x number
---@param y number
---@return integer nativeX
---@return integer nativeY
function Graphics.ToNativeXY(x, y)
  return math.floor(x), math.floor(Graphics.ReferenceHeight - y)
end


---Draws a sprite with the given index at the given world-space coordinates
---@param sprite number | Userdata
---@param x number
---@param y number
function Graphics:DrawSprite(sprite, x, y)
  local screenX, screenY = Graphics.ToNativeXY(x, y)
  spr(sprite, screenX, screenY)
end


---Draws a single pixel at the given world-space coordinates with the given color index
---@param x number
---@param y number
---@param colorIndex ColorIndex
function Graphics:DrawPoint(x, y, colorIndex)
  local screenX, screenY = Graphics.ToNativeXY(x, y)
  pset(screenX, screenY, colorIndex)
end


-- function GraphicsSystem:DrawModulatingBox(x0, y0, x1, y1)
--   for y = y0, y1 do
--     for x = x0, x1 do
--       local screenX, screenY = GraphicsSystem.WorldToScreenXY(x, y)

--     end
--   end
-- end


---Draws an axis-aligned rectangle
---@param x0 number
---@param y0 number
---@param x1 number
---@param y1 number
---@param colorIndex integer
---@param filled? boolean
function Graphics:DrawRect(x0, y0, x1, y1, colorIndex, filled)
  local screenX0, screenY0 = Graphics.ToNativeXY(x0, y0)
  local screenX1, screenY1 = Graphics.ToNativeXY(x1, y1)
  if filled then
    rectfill(screenX0, screenY0, screenX1, screenY1, colorIndex)
  else
    rect(screenX0, screenY0, screenX1, screenY1, colorIndex)
  end
end


function Graphics:DrawCircle(x, y, r, colorIndex, filled)
  local screenX, screenY = Graphics.ToNativeXY(x, y)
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


--------


---@class DrawContext
---@field Target Userdata
---@field CamState integer
---@field ClipState integer
---@field ReferenceHeight number
