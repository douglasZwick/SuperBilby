---Base HUD widget class. As a soft requirement (a suggestion even), widgets should have high priority so that they draw atop other graphicals. Derived classes should override DrawContent, which is called from Widget:Draw between graphics context push and pop.
---@class Widget : Graphical
Widget = {
  Name = "Widget",
  HudPriority = 100,
}
Widget.__index = setmetatable(Widget, Graphical)

---Constructs a new Widget component
---@param owner Cog
---@return Widget
function Widget.New(owner)
  local base = Graphical.New(owner)
  ---@class Widget
  local inst = setmetatable(base, Widget)

  inst.Offset.x = 0
  inst.Offset.y = Cam.Size.y

  return inst
end


---@return integer
function Widget:GetEffectivePriority()
  return self.Priority + Widget.HudPriority
end


function Widget:Draw()
  -- Push the default draw target. This effectively just resets the camera.
  Graphics:PushDrawContext(Graphics.DefaultDrawTarget)
  self:DrawContent()
  -- Restores the previous draw context, i.e. the camera
  Graphics:PopDrawContext()
end


function Widget:DrawContent() end


---@class Cog
---@field Widget? Widget
