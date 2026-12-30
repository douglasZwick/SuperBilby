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
---@field DefaultDiacriticOffsets table<integer, table<boolean, DiacriticOffset>>
---@field DiacriticOverrides ComposedIdOffset

---Keyed by values in TextRenderer.Diacritics
---@alias DiacriticOffset table<integer, Userdata>
---Keyed by values composed via AddComposedId
---@alias ComposedIdOffset table<integer, Userdata>
