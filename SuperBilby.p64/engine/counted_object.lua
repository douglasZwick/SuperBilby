---@class CountedObject
CountedObject = {}
CountedObject.__index = CountedObject

---Constructs a new CountedObject
---@return CountedObject
function CountedObject.New()
  ---@class CountedObject
  local inst = setmetatable({}, CountedObject)
  inst.Id = Engine.NextId()
  return inst
end
