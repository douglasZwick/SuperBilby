---@class Cog : CountedObject
Cog = {}
Cog.__index = Cog

---Constructs a new Cog
---@param space Space
---@return Cog
function Cog.New(space)
  local base = CountedObject.New()
  ---@class Cog
  local inst = setmetatable(base, Cog)
  inst.Space = space
  inst.Name = "Cog"
  inst.Initialized = false
  inst.Persistent = false
  inst.Marked = false
  inst.Components = {} ---@type Component[]
  inst.Aabb = { R =  Const.TILE_HALF, T =  Const.TILE_HALF,
                L = -Const.TILE_HALF, B = -Const.TILE_HALF }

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


---Resolves all this cog's components' dependencies, then initializes all of them
function Cog:Init()
  if self.Initialized then return end
  
  local allEqualPriority = true
  local latestPriority = self.Components[1].InitPriority
  for _, component in ipairs(self.Components) do
    allEqualPriority = allEqualPriority and component.InitPriority == latestPriority
    component:ResolveDependencies()
  end

  if allEqualPriority then
    -- Debug.Log(self .. ": all components have equal InitPriority. Skipping Init sort")
  else
    table.sort(self.Components, function(a, b) return a.InitPriority > b.InitPriority end)
  end
  
  allEqualPriority = true
  latestPriority = self.Components[1].UpdatePriority
  for _, component in ipairs(self.Components) do
    allEqualPriority = allEqualPriority and component.UpdatePriority == latestPriority
    component:Init()
    component.Initialized = true
  end

  if allEqualPriority then
    -- Debug.Log(self .. ": all components have equal UpdatePriority. Skipping Update sort")
  else
    table.sort(self.Components, function(a, b) return a.UpdatePriority > b.UpdatePriority end)
  end

  self.Initialized = true
end


---Calls all the cog's components' Update methods
function Cog:Update()
  for _, component in ipairs(self.Components) do
    if component.Enabled then
      component:Update()
    end
  end
end


---Calls all the cog's components' PostUpdate methods
function Cog:PostUpdate()
  for _, component in ipairs(self.Components) do
    if component.Enabled then
      component:PostUpdate()
    end
  end
end


---Calls all the cog's components' FinalUpdate methods
function Cog:FinalUpdate()
  for _, component in ipairs(self.Components) do
    if component.Enabled then
      component:FinalUpdate()
    end
  end
end


---Calls all the cog's components' DebugDraw methods
function Cog:DebugDraw()
  if self.DebugDrawEnabled then
    local x0 = self:GetWorldL()
    local y0 = self:GetWorldT()
    local x1 = self:GetWorldR()
    local y1 = self:GetWorldB()
    Graphics:DrawRect(x0, y0, x1, y1, 12)
    Graphics:DrawPoint(self.Pos.x, self.Pos.y, Graphics.PausableColorIndex)
  end

  for _, component in ipairs(self.Components) do
    if component.Enabled and component.DebugDrawEnabled then
      component:DebugDraw()
    end
  end
end


---Called the first frame that this cog is in contact with another
---@param collider Collider
function Cog:CollisionStarted(collider)
  for _, component in ipairs(self.Components) do
    if component.Enabled then
      component:CollisionStarted(collider)
    end
  end
end


---Called each frame after the first that this cog is in continued contact with another.
---ONLY used if PhysicsSystem.DispatchPersistedEvents is true.
---@param collider Collider
function Cog:CollisionPersisted(collider)
  for _, component in ipairs(self.Components) do
    if component.Enabled then
      component:CollisionPersisted(collider)
    end
  end
end


---Called the first frame that this cog is NOT in contact with another after it previously was
---@param collider Collider
---@param terminated boolean Whether this collision ended because the other collider was detached
function Cog:CollisionEnded(collider, terminated)
  for _, component in ipairs(self.Components) do
    if component.Enabled then
      component:CollisionEnded(collider, terminated)
    end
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
