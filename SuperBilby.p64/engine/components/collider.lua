---@class Collider : Component
Collider = { Name = "Collider" }
Collider.__index = setmetatable(Collider, Component)

---Constructs a new Collider component
---@param owner Cog
---@return Collider
function Collider.New(owner)
  local base = Component.New(owner)
  ---@class Collider
  local inst = setmetatable(base, Collider)

  inst.Offset = vec(0, 0)
  -- **DO NOT SET DIRECTLY.** Call SetDynamic instead, so that this collider can be re-placed in the physics system's lists.
  inst.Dynamic = false

  ---@type table<Collider, boolean>
  inst.Contacts = {}
  inst.DebugDrawEnabled = true

  return inst
end


function Collider:IsDynamic()
  if self.Owner.Body == nil then return false end
  return self.Dynamic
end


function Collider:SetDynamic(dynamic)
  if dynamic == self:IsDynamic() then return end
  self.Dynamic = dynamic
  Physics:ReregisterCollider(self)
end


function Collider:Attached()
  Physics:AddCollider(self)
end


function Collider:Detached()
  Physics:RemoveCollider(self)
end


---Adds a new collision contact with another collider
---@param other Collider
function Collider:AddContactWith(other)
  self.Contacts[other] = true
end


---Checks whether this collider is in contact with another given collider
---@param other Collider
---@return boolean
function Collider:ContactExistsWith(other)
  return self.Contacts[other]
end


---Removes any contact that may exist with the given collider, and returns whether it did
---@param other Collider
---@return boolean
function Collider:RemoveContactWith(other)
  local contactExisted = self.Contacts[other] or false
  self.Contacts[other] = nil
  return contactExisted
end


function Collider:RemoveAllContacts()
  for other in pairs(self.Contacts) do
    other.Contacts[self] = nil
    self.Contacts[other] = nil
  end
end
