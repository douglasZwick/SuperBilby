---@meta


USERDATA = {}

---An index used to specify a slot in Picotron's color palette. Valid values: [0..63]
---@alias ColorIndex integer

---A controller button index
---@alias Button integer

---@alias SfxTable integer[]

---@alias Aabb { R: number, T: number, L: number, B: number }
---@alias Circle { X: number, Y: number, R: number }
---@alias Prefab table
---@alias Scene table

---@class Sprite
---@field bmp Userdata
---@field flags integer
