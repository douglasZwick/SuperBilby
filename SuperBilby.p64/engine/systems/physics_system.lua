---@class PhysicsSystem : System
PhysicsSystem = {
  StaticList = {}, ---@type Collider[]
  DynamicList = {}, ---@type Collider[]
  BodyList = {}, ---@type Body[]
  TilemapColliderList = {}, ---@type TilemapCollider[]
  Gravity = -6.0 / 16.0, -- pixels per frame per frame
}
setmetatable(PhysicsSystem, System)


---Adds the given collider to the system
---@param collider Collider
function PhysicsSystem:AddCollider(collider)
  local list = collider:IsDynamic() and self.DynamicList or self.StaticList
  add(list, collider)
end


---Finds the given collider and removes it from its list
---@param collider Collider
function PhysicsSystem:RemoveCollider(collider)
  local list = collider:IsDynamic() and self.DynamicList or self.StaticList
  local count = #list
  for i = 1, count do
    if list[i].Id == collider.Id then
      list[i] = list[count]
      list[count] = nil
      return
    end
  end
end


---Adds the given body to the system
---@param body Body
function PhysicsSystem:AddBody(body)
  add(self.BodyList, body)
end


function PhysicsSystem:RemoveBody(body)
  local count = #self.BodyList
  for i = 1, count do
    if self.BodyList[i].Id == body.Id then
      self.BodyList[i] = self.BodyList[count]
      self.BodyList[count] = nil
      return
    end
  end
end


function PhysicsSystem:AddTilemapCollider(tilemapCollider)
  add(self.TilemapColliderList, tilemapCollider)
end


function PhysicsSystem:RemoveTilemapCollider(tilemapCollider)
  local count = #self.TilemapColliderList
  for i = 1, count do
    if self.TilemapColliderList[i].Id == tilemapCollider.Id then
      self.TilemapColliderList[i] = self.TilemapColliderList[count]
      self.TilemapColliderList[count] = nil
      return
    end
  end
end


function PhysicsSystem:Update()
  self:ApplyGravity()
  self:IntegrateHorizontally()
  self:TilemapXUpdate()
  self:IntegrateVertically()
  self:TilemapYUpdate()
  self:CheckCollisions()
end


function PhysicsSystem:ApplyGravity()
  for _, body in ipairs(self.BodyList) do
    local gravity = self.Gravity * body.GravityScale
    body.Vel.y = max(body.Vel.y + gravity, body.TerminalVel)
  end
end


function PhysicsSystem:IntegrateHorizontally()
  for _, body in ipairs(self.BodyList) do
    body.Owner.Pos.x += body.Vel.x
  end
end


function PhysicsSystem:TilemapXUpdate()
  for _, tilemapCollider in ipairs(self.TilemapColliderList) do
    tilemapCollider:CollisionXUpdate()
  end
end


function PhysicsSystem:IntegrateVertically()
  for _, body in ipairs(self.BodyList) do
    body.Owner.Pos.y += body.Vel.y
  end
end


function PhysicsSystem:TilemapYUpdate()
  for _, tilemapCollider in ipairs(self.TilemapColliderList) do
    tilemapCollider:CollisionYUpdate()
  end
end


function PhysicsSystem:CheckCollisions()

end


----------------------------------------------------

---@class Collision
Collision = {}
Collision.__index = Collision

---Constructs a new Collision
---@return Collision
function Collision.New()
  ---@class Collision
  local inst = setmetatable({}, Collision)
  inst.Other = nil ---@type Cog | nil
  return inst
end
