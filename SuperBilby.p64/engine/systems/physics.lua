---@class Physics : System
Physics = {
  StaticList = {}, ---@type Collider[]
  DynamicList = {}, ---@type Collider[]
  BodyList = {}, ---@type Body[]
  TilemapColliderList = {}, ---@type TilemapCollider[]
  Gravity = -6.0 / 16.0, -- pixels per frame per frame
  DispatchPersistedEvents = false,

  CurrentEvents = {},  ---@type CollisionEvent[]
  PendingEvents = {},  ---@type CollisionEvent[]

  ---@type table<ClassTable, InnerTestGroup>
  CollisionTestFunctions = {},
}
setmetatable(Physics, System)


---@alias TestFunction fun(self: Physics, a: Collider, b: Collider): boolean
---@alias ClassTable table
---@alias InnerTestGroup table<ClassTable, TestFunction>


--#region Setup Functions

---Registers a test function to use for a collider-collider pairing. Automatically generates a mirror image test for the lower half of the table.
---@param classA ClassTable
---@param classB ClassTable
---@param testFunction TestFunction
function Physics:RegisterTestFunction(classA, classB, testFunction)
  local testFunctions = self.CollisionTestFunctions

  testFunctions[classA] = testFunctions[classA] or {}
  testFunctions[classA][classB] = testFunction

  if classA == classB then return end

  testFunctions[classB] = testFunctions[classB] or {}
  testFunctions[classB][classA] = function(self, a, b)
    return testFunction(self, b, a)
  end
end


function Physics:Init()
  self:RegisterTestFunction(PointCollider,  PointCollider,  self.PointColliderVsPointCollider)
  self:RegisterTestFunction(PointCollider,  AabbCollider,   self.PointColliderVsAabbCollider)
  self:RegisterTestFunction(PointCollider,  CircleCollider, self.PointColliderVsCircleCollider)
  self:RegisterTestFunction(AabbCollider,   AabbCollider,   self.AabbColliderVsAabbCollider)
  self:RegisterTestFunction(AabbCollider,   CircleCollider, self.AabbColliderVsCircleCollider)
  self:RegisterTestFunction(CircleCollider, CircleCollider, self.CircleColliderVsCircleCollider)
end


---Adds the given collider to the system
---@param collider Collider
---@return Collider
function Physics:AddCollider(collider)
  local list = collider:IsDynamic() and self.DynamicList or self.StaticList
  add(list, collider)
  return collider
end


---Finds the given collider and removes it from its list
---@param collider Collider
---@return Collider
function Physics:RemoveCollider(collider)
  local list = collider:IsDynamic() and self.DynamicList or self.StaticList
  local count = #list
  for i = 1, count do
    if list[i].Id == collider.Id then
      list[i] = list[count]
      list[count] = nil
      return collider
    end
  end
  return collider
end


---Pulls the given collider from the system and re-registers it. Used when a collider's dynamic state changes so that it can be moved into the correct list.
---@param collider Collider
function Physics:ReregisterCollider(collider)
  self:AddCollider(self:RemoveCollider(collider))
  return collider
end


---Adds the given body to the system
---@param body Body
function Physics:AddBody(body)
  add(self.BodyList, body)
end


function Physics:RemoveBody(body)
  local count = #self.BodyList
  for i = 1, count do
    if self.BodyList[i].Id == body.Id then
      self.BodyList[i] = self.BodyList[count]
      self.BodyList[count] = nil
      return
    end
  end
end


function Physics:AddTilemapCollider(tilemapCollider)
  add(self.TilemapColliderList, tilemapCollider)
end


function Physics:RemoveTilemapCollider(tilemapCollider)
  local count = #self.TilemapColliderList
  for i = 1, count do
    if self.TilemapColliderList[i].Id == tilemapCollider.Id then
      self.TilemapColliderList[i] = self.TilemapColliderList[count]
      self.TilemapColliderList[count] = nil
      return
    end
  end
end

--#endregion


function Physics:Update()
  self:ApplyGravity()

  self:IntegrateHorizontally()
  self:TilemapXUpdate()
  self:IntegrateVertically()
  self:TilemapYUpdate()

  self:CheckCollisions()
  self:ProcessEvents()
end


--#region Dynamics

function Physics:ApplyGravity()
  for _, body in ipairs(self.BodyList) do
    local gravity = self.Gravity * body.GravityScale
    body.Vel.y = max(body.Vel.y + gravity, body.TerminalVel)
  end
end

--#endregion


--#region Kinematics

function Physics:IntegrateHorizontally()
  for _, body in ipairs(self.BodyList) do
    body.Owner.Pos.x += body.Vel.x
  end
end


function Physics:TilemapXUpdate()
  for _, tilemapCollider in ipairs(self.TilemapColliderList) do
    tilemapCollider:CollisionXUpdate()
  end
end


function Physics:IntegrateVertically()
  for _, body in ipairs(self.BodyList) do
    body.Owner.Pos.y += body.Vel.y
  end
end


function Physics:TilemapYUpdate()
  for _, tilemapCollider in ipairs(self.TilemapColliderList) do
    tilemapCollider:CollisionYUpdate()
  end
end

--#endregion


--#region Collision Checking

function Physics:CheckCollisions()
  local dynamicCount = #self.DynamicList
  
  for i = 1, dynamicCount do
    local a = self.DynamicList[i]
    
    for staticIndex = 1, #self.StaticList do
      self:CheckCollisionBetween(a, self.StaticList[staticIndex])
    end

    for j = i + 1, dynamicCount do
      self:CheckCollisionBetween(a, self.DynamicList[j])
    end
  end
end


---Checks for collision between two colliders, taking any appropriate action
---@param a Collider
---@param b Collider
function Physics:CheckCollisionBetween(a, b)
  if self:Test(a, b) then
    if a:ContactExistsWith(b) then
      if self.DispatchPersistedEvents then
        self:AddCurrentEvent(a, b, Physics.PersistCollision)
        self:AddCurrentEvent(b, a, Physics.PersistCollision)
      end
    else
      a:AddContactWith(b)
      b:AddContactWith(a)
      self:AddCurrentEvent(a, b, Physics.StartCollision)
      self:AddCurrentEvent(b, a, Physics.StartCollision)
    end
  else
    a:RemoveContactWith(b)
    if b:RemoveContactWith(a) then
      self:AddCurrentEvent(a, b, Physics.EndCollision)
      self:AddCurrentEvent(b, a, Physics.EndCollision)
    end
  end
end


---Checks whether colliders A and B overlap
---@param a Collider
---@param b Collider
---@return boolean
function Physics:Test(a, b)
  local classA, classB = getmetatable(a), getmetatable(b)
  local testFunction = self.CollisionTestFunctions[classA][classB]
  return testFunction(self, a, b)
end


---Returns true if the two points are touching (i.e., they're the same), false otherwise
---@param ax number
---@param ay number
---@param bx number
---@param by number
---@param epsilon? number
---@return boolean
function Physics:PointVsPoint(ax, ay, bx, by, epsilon)
  epsilon = epsilon or 1e-4
  if abs(ax - bx) > epsilon then return false end
  return abs(ay - by) <= epsilon
end


---Returns true if the point is inside the AABB, false otherwise
---@param ax number
---@param ay number
---@param br number
---@param bt number
---@param bl number
---@param bb number
---@return boolean
function Physics:PointVsAabb(ax, ay, br, bt, bl, bb)
  if ax > br then return false end
  if ax < bl then return false end
  if ay > bt then return false end
  if ay < bb then return false end
  return true
end


---Returns true if the two AABBs are touching, false otherwise
---@param ar number
---@param at number
---@param al number
---@param ab number
---@param br number
---@param bt number
---@param bl number
---@param bb number
---@return boolean
function Physics:AabbVsAabb(ar, at, al, ab, br, bt, bl, bb)
  if al > br then return false end
  if ar < bl then return false end
  if ab > bt then return false end
  if at < bb then return false end
  return true
end


---Returns true if the point is inside the circle, false otherwise
---@param ax number
---@param ay number
---@param bx number
---@param by number
---@param br number
---@return boolean
function Physics:PointVsCircle(ax, ay, bx, by, br)
  local dx = bx - ax
  local dy = by - ay
  local dSq = dx * dx + dy * dy
  
  return dSq <= br * br
end


---Returns true if the AABB and circle overlap, false otherwise
---@param ar number
---@param at number
---@param al number
---@param ab number
---@param bx number
---@param by number
---@param br number
---@return boolean
function Physics:AabbVsCircle(ar, at, al, ab, bx, by, br)
  if self:PointVsAabb(bx, by, ar, at, al, ab) then return true end

  local px, py = bx, by -- projection point
  if bx > ar then px = ar
  elseif bx < al then px = al end
  if by > at then py = at
  elseif by < ab then py = ab end

  return self:PointVsCircle(px, py, bx, by, br)
end


---Returns true if the circles overlap, false otherwise
---@param ax number
---@param ay number
---@param ar number
---@param bx number
---@param by number
---@param br number
---@return boolean
function Physics:CircleVsCircle(ax, ay, ar, bx, by, br)
  local dx = bx - ax
  local dy = by - ay
  local dSq = dx * dx + dy * dy
  local rSum = ar + br
  
  return dSq <= rSum * rSum
end


---Returns whether the two colliders are touching (i.e. their points are the same)
---@param a PointCollider
---@param b PointCollider
---@return boolean
function Physics:PointColliderVsPointCollider(a, b)
  return self:PointVsPoint(a:GetWorldX(), a:GetWorldY(), b:GetWorldX(), b:GetWorldY())
end


---Returns whether the two colliders are touching (i.e. if the point is in the AABB)
---@param a PointCollider
---@param b AabbCollider
---@return boolean
function Physics:PointColliderVsAabbCollider(a, b)
  return self:PointVsAabb(a:GetWorldX(), a:GetWorldY(),
                          b:GetWorldR(), b:GetWorldT(), b:GetWorldL(), b:GetWorldB())
end


---Returns whether the two colliders are touching
---@param a AabbCollider
---@param b AabbCollider
---@return boolean
function Physics:AabbColliderVsAabbCollider(a, b)
  return self:AabbVsAabb(a:GetWorldR(), a:GetWorldT(), a:GetWorldL(), a:GetWorldB(),
                         b:GetWorldR(), b:GetWorldT(), b:GetWorldL(), b:GetWorldB())
end


---Returns whether the two colliders are touching (i.e. if the point is in the circle)
---@param a PointCollider
---@param b CircleCollider
---@return boolean
function Physics:PointColliderVsCircleCollider(a, b)
  return self:PointVsCircle(a:GetWorldX(), a:GetWorldY(),
                            b:GetWorldCenterX(), b:GetWorldCenterY(), b.Radius)
end


---Returns whether the two colliders are touching
---@param a AabbCollider
---@param b CircleCollider
---@return boolean
function Physics:AabbColliderVsCircleCollider(a, b)
  return self:AabbVsCircle(a:GetWorldR(), a:GetWorldT(), a:GetWorldL(), a:GetWorldB(),
                           b:GetWorldCenterX(), b:GetWorldCenterY(), b.Radius)
end


---Returns whether the two colliders are touching
---@param a CircleCollider
---@param b CircleCollider
---@return boolean
function Physics:CircleColliderVsCircleCollider(a, b)
  return self:CircleVsCircle(a:GetWorldCenterX(), a:GetWorldCenterY(), a.Radius,
                             b:GetWorldCenterX(), b:GetWorldCenterY(), b.Radius)
end


---Pushes a new CollisionEvent onto the back of the queue for the current frame
---@param this Collider
---@param that Collider
---@param handler CollisionEventHandler
function Physics:AddCurrentEvent(this, that, handler)
  add(self.CurrentEvents, { This = this, That = that, Handler = handler })
end

--#endregion


--#region Collision Handling

---Adds a pending CollisionEnded event for each contact held by the **given collider
---that has been detached this frame**
---@param detachedCollider Collider
function Physics:IdentifyPendingEvents(detachedCollider)
  for other, _ in pairs(detachedCollider.Contacts) do
    self:AddPendingEvent(other, detachedCollider)
  end
end


---Pushes a new CollisionEnded event onto the back of the queue for the previous frame. **Should be used only for destruction or detachment.**
---@param this Collider
---@param that Collider
function Physics:AddPendingEvent(this, that)
  add(self.PendingEvents, { This = this, That = that, Handler = Physics.EndCollision })
end
-- CONSIDER:
--   Currently it seems that the only valid route to getting an event pushed into the Pending queue
--   is if it's a CollisionEnded event, but at present I'm only like 98% confident of that.


function Physics:ProcessEvents()
  -- First proccess any pending events that were generated by
  --   destruction or detachment in the previous frame
  self:ProcessEventsForQueue(self.PendingEvents, true)
  self.PendingEvents = {}
  -- Then process any events from this frame
  self:ProcessEventsForQueue(self.CurrentEvents, false)
  self.CurrentEvents = {}
end


---Process all collision events that are present in the given queue
---@param queue CollisionEvent[]
---@param terminated boolean
function Physics:ProcessEventsForQueue(queue, terminated)
  for i = 1, #queue do
    local event = queue[i]
    event.Handler(self, event.This, event.That, terminated)
  end
end


---Begins a new collision between the two colliders. Calls CollisionStarted for each
---@param this Collider
---@param that Collider
function Physics:StartCollision(this, that)
  this.Owner:CollisionStarted(that)
end


---Maintains an existing collision between the two colliders. Calls CollisionPersisted for each
---@param this Collider
---@param that Collider
function Physics:PersistCollision(this, that)
  this.Owner:CollisionPersisted(that)
end


---Ends the collision between the two colliders. Calls CollisionEnded for each
---@param this Collider
---@param that Collider
---@param terminated boolean Whether this collision ended because the other collider was detached
function Physics:EndCollision(this, that, terminated)
  this.Owner:CollisionEnded(that, terminated)
end

--#endregion


----------------------------------------------------


---@enum CollisionEventType
CollisionEventType = {
  Started = 1,
  Persisted = 2,
  Ended = 3,
}


---@class Contact
Contact = {}
Contact.__index = Contact

---Constructs a new Contact
---@return Contact
function Contact.New()
  ---@class Contact
  local inst = setmetatable({}, Contact)
  inst.Other = nil ---@type Cog | nil
  return inst
end


---@class CollisionEvent
---@field This Collider
---@field That Collider
---@field Handler CollisionEventHandler

---@alias CollisionEventHandler fun(self: Physics, a: Collider, b: Collider, terminated: boolean?)
