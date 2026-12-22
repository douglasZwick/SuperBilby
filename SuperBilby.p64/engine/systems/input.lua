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
  DebugPrintEnabled = false,
}

IM = Input


function Input.Setup()
  for i = 0, Const.INPUT_SIZE - 1 do
    Input.Curr[i] = false
    Input.Prev[i] = false
  end
end


function Input.PreUpdate()
  for i = 0, Const.INPUT_SIZE - 1 do
    Input.Curr[i] = btn(i) != false
  end

  if Input.DebugPrintEnabled then
    Input.DebugPrint()
  end
end


---Returns true if the given button is down
---@param key Button
---@return boolean
function Input.Dn(key)
  return Input.Curr[key]
end


---Returns true if the given button is up
---@param key Button
---@return boolean
function Input.Up(key)
  return not Input.Curr[key]
end


---Returns true if the given button was just pressed this frame
---@param key Button
---@return boolean
function Input.Pr(key)
  return Input.Curr[key] and not Input.Prev[key]
end


---Returns true if the given button was just released this frame
---@param key Button
---@return boolean
function Input.Re(key)
  return not Input.Curr[key] and Input.Prev[key]
end


function Input.PostUpdate()
  for i = 0, Const.INPUT_SIZE - 1 do
    Input.Prev[i] = Input.Curr[i]
  end
end


function Input.DebugPrint()
  Debug.Log("-------------------------")
  Debug.Log("Curr:")
  for i = 1, Const.INPUT_SIZE do
    local key = i - 1
    local value = IM.Curr[key]
    Debug.Log("  " .. tostring(key) .. " : " .. tostring(value))
  end
  Debug.Log("-------------------------")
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
