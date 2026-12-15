---@enum InputMode
InputMode = {
  Default = 1,
  Record = 2,
  Replay = 3,
}


---@class Input
Input = {
  Curr = {}, ---@type boolean[]
  Prev = {}, ---@type boolean[]
  Mode = InputMode.Default, ---@type InputMode
  -- put history stuff in here too
}

IM = Input


function Input.Setup()
  for i = 1, Const.INPUT_SIZE do
    Input.Curr[i] = false
    Input.Prev[i] = false
  end
end


function Input.PreUpdate()
  for i = 1, Const.INPUT_SIZE do
    Input.Curr[i] = btn(i) != false
  end
end


function Input.Dn(key)
  return Input.Curr[key]
end


function Input.Up(key)
  return not Input.Curr[key]
end


function Input.Pr(key)
  return Input.Curr[key] and not Input.Prev[key]
end


function Input.Re(key)
  return not Input.Curr[key] and Input.Prev[key]
end


function Input.PostUpdate()
  for i = 1, Const.INPUT_SIZE do
    Input.Prev[i] = Input.Curr[i]
  end
end


---@class InputFrame
InputFrame = {}
InputFrame.__index = InputFrame

---Constructs a new InputFrame
---@return InputFrame
function InputFrame.New()
  ---@class InputFrame
  local inst = setmetatable({}, InputFrame)
  inst.Keys = {} ---@type integer[]
  return inst
end
