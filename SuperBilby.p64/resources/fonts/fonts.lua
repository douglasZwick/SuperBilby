---@meta


---@class Font
---@field Name string
---@field Gfx Sprite[]
---@field BlockWidth integer
---@field BlockHeight integer
---@field CharWidths table<integer, integer>
---@field LeftMargins table<integer, integer>
---@field RightMargins table<integer, integer>
---@field ColorIndex integer
---@field HalftoneIndex integer
---@field ShadowIndex integer
---@field DefaultDiacriticOffets DiacriticOffsetTable
---@field DiacriticOverrides table<integer, Userdata>

---@class DiacriticOffsetTable
---@field [1] table<integer, Userdata>
---@field [2] table<integer, Userdata>
---@field [3] table<integer, Userdata>
