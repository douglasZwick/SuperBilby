---@class Cog : CountedObject
Cog = {}
Cog.__index = Cog

---Constructs a new Cog
---@param space Space
---@return Cog
function Cog.New(space)
  local base = CountedObject.New()
  ---@class Cog
  ---@field [string] Component
  local inst = setmetatable(base, Cog)
  inst.Space = space
  inst.Name = "Cog"
  inst.Persistent = false
  inst.Marked = false
  inst.Components = {} ---@type Component[]
  inst.Aabb = { R = 0, T = 0, L = 0, B = 0 }

  inst.Pos = vec(0, 0)

  -- Specifically for the cog itself; debug draw must be toggled individually
  --   for each component, and that all happens independently of this flag
  inst.DebugDrawEnabled = false

  return inst
end


function Cog:__tostring()
  return ("[Cog %s|%d]"):format(self.Name, self.Id)
end


function Cog.__concat(a, b)
  return tostring(a) .. tostring(b)
end


function Cog:GetWorldR() return self.Pos.x + self.Aabb.R end
function Cog:GetWorldT() return self.Pos.y + self.Aabb.T end
function Cog:GetWorldL() return self.Pos.x + self.Aabb.L end
function Cog:GetWorldB() return self.Pos.y + self.Aabb.B end


---Adds the given component to this cog
---@generic T : Component
---@param component T
---@return T
function Cog:Add(component)
  -- This isn't necessary right now, since the owner is injected in Component.New
  -- component.Owner = self
  -- Gippity suggested I do this, though
  assert(component.Owner == self)
  self[component.Name] = component
  add(self.Components, component)
  component:Attached()

  return component
end


---Initializes the cog and all its components
function Cog:Init()
  for _, component in ipairs(self.Components) do
    component:Init()
  end
end


---Calls all the cog's components' Update methods
function Cog:Update()
  for _, component in ipairs(self.Components) do
    component:Update()
  end
end


---Calls all the cog's components' PostUpdate methods
function Cog:PostUpdate()
  for _, component in ipairs(self.Components) do
    component:PostUpdate()
  end
end


---Calls all the cog's components' FinalUpdate methods
function Cog:FinalUpdate()
  for _, component in ipairs(self.Components) do
    component:FinalUpdate()
  end
end


---Calls all the cog's components' DebugDraw methods
function Cog:DebugDraw()
  if self.DebugDrawEnabled then
    local x0 = self:GetWorldL()
    local y0 = self:GetWorldT()
    local x1 = self:GetWorldR()
    local y1 = self:GetWorldB()
    GraphicsSystem:DrawRect(x0, y0, x1, y1, GraphicsSystem.PausableColorIndex)
    GraphicsSystem:DrawPoint(self.Pos.x, self.Pos.y, GraphicsSystem.PausableColorIndex)
  end

  for _, component in ipairs(self.Components) do
    if component.DebugDrawEnabled then
      component:DebugDraw()
    end
  end
end


---Called the first frame that this cog is in contact with another
---@param collider Collider
function Cog:CollisionStarted(collider)
  for _, component in ipairs(self.Components) do
    component:CollisionStarted(collider)
  end
end


---Called each frame after the first that this cog is in continued contact with another.
---ONLY used if PhysicsSystem.DispatchPersistedEvents is true.
---@param collider Collider
function Cog:CollisionPersisted(collider)
  for _, component in ipairs(self.Components) do
    component:CollisionPersisted(collider)
  end
end


---Called the first frame that this cog is NOT in contact with another after it previously was
---@param collider Collider
---@param terminated boolean Whether this collision ended because the other collider was detached
function Cog:CollisionEnded(collider, terminated)
  for _, component in ipairs(self.Components) do
    component:CollisionEnded(collider, terminated)
  end
end


---"Destroys" this cog by marking it for destruction, which comes at the end of the current frame
function Cog:Destroy()
  if self.Marked then return end

  self.Marked = true

  for _, component in ipairs(self.Components) do
    component:Destroyed()
  end
end


---Last chance to do any life cycle management before the object's last reference is lost
function Cog:Pruned()
  for _, component in ipairs(self.Components) do
    component:Detached()
  end
end
