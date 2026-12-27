---Renders the provided text using the provided Font resource with the given style settings
---@class TextRenderer : Graphical
TextRenderer = {
  Name = "TextRenderer",
  Code = {
    Color = 1,
    ColorEnd = 2,
    Shadow = 3,
    ShadowEnd = 4,
  },
}
TextRenderer.__index = setmetatable(TextRenderer, Graphical)

---Constructs a new TextRenderer component
---@param owner Cog
---@return TextRenderer
function TextRenderer.New(owner)
  local base = Graphical.New(owner)
  ---@class TextRenderer
  local inst = setmetatable(base, TextRenderer)

  inst.Text = "ABCXYZ abcxyz 0123 ?!.,"
  inst.Font = Resources.Fonts.Tall
  inst.MainColorIndex = 7
  inst.ShadowColorIndex = 21
  inst.HorizAlign = TextAlign.Left
  inst.VertAlign = TextAlign.Top
  inst.CharSpacing = 0
  inst.LineSpacing = 0  -- Added to the spacing already resulting from the font's BlockHeight
  inst.UseBuffer = true -- Should this renderer draw to a reusable buffer or directly to the screen?
  inst.Dirty = true -- Does this renderer need to re-draw its buffer?
  ---@type Userdata | nil
  inst.Buffer = nil
  inst.Typewriter = false
  inst.TypewriterDelay = 4
  inst.TypewriterTimer = 0
  inst.TypewriterIndex = 0
  inst.TypewriterAdvanceSpeed = 1

  return inst
end


function TextRenderer:Init()
  local str = ""
  for i = 1, #self.Text do
    str ..= tostring(self.Text:sub(i, i):byte()) .. " "
  end
  Debug.Log(str)
end


---Creates a new offscreen buffer for the renderer to use, if needed (i.e., if the text to render is larger than the existing buffer)
function TextRenderer:GenerateBuffer()
  local w, h = self:MeasureText()
  if self.Buffer and w <= self.Buffer:width() and h <= self.Buffer:height() then return end

  self.Buffer = userdata("u8", w, h)
end


---Finds the width and height required to fit the renderer's current Text, or if one is provided, a string, using the renderer's current font and other settings.
---@param text? string
---@return integer
---@return integer
function TextRenderer:MeasureText(text)
  text = text or self.Text

  -- For now, height is always just the current font's block height
  -- TODO:
  --   Provide each character's bounding rectangle within the block and use that info here
  
  local length = #text
  local w = (length - 1) * self.CharSpacing
  local h = self.Font.BlockHeight
  for i = 1, length do
    local char = text:sub(i, i)
    w += self.Font.CharWidths[char]
      + (self.Font.LeftMargins[char] or 0)
      + (self.Font.RightMargins[char] or 0)
  end

  if length > 0 then
    local firstChar = text:sub(1, 1)
    local lastChar = text:sub(length, length)
    w -= (self.Font.LeftMargins[firstChar] or 0)
      + (self.Font.RightMargins[lastChar] or 0)
  end

  return w, h
end


function TextRenderer:Update()
  self.TypewriterTimer += 1

  if self.TypewriterTimer < self.TypewriterDelay then return end
  self.TypewriterTimer = 0

  if self.TypewriterIndex >= #self.Text then return end
  self.TypewriterIndex += self.TypewriterAdvanceSpeed

  local subIndex = math.floor(self.TypewriterIndex)
  if self.Text:sub(subIndex, subIndex) == " " then return end
  Audio:PlaySfx(Audio.Sfx.Typewriter)
end


---Returns whether the character with the given code point is printable
---@param code integer
---@return boolean
function TextRenderer.IsPrintable(code)
  return 32 <= code and code <= 255
end


function TextRenderer:Draw()
  local x, y = self:GetWorldXY()
  local length = self.Typewriter and min(self.TypewriterIndex, #self.Text) or #self.Text

  Graphics:Pal(self.Font.MainColorIndex, self.MainColorIndex)
  Graphics:Pal(self.Font.ShadowColorIndex, self.ShadowColorIndex)

  local i = 1
  while i <= length do
    local char = self.Text:sub(i, i)
    local code = char:byte()
    
    if self.IsPrintable(code) then
      local width = self.Font.CharWidths[char]
      local leftMargin = self.Font.LeftMargins[char] or 0
      local rightMargin = self.Font.RightMargins[char] or 0
      local sprite = self.Font.Gfx[code]
      x += leftMargin

      Graphics:DrawSprite(sprite.bmp, x, y)

      x += width + rightMargin + self.CharSpacing
    else
      if     code == TextRenderer.Code.Color then
        i += 1
        local mainColorIndex = self.Text:sub(i, i):byte()
        Graphics:Pal(self.Font.MainColorIndex, mainColorIndex)
      elseif code == TextRenderer.Code.ColorEnd then
        Graphics:Pal(self.Font.MainColorIndex, self.Font.MainColorIndex)
      elseif code == TextRenderer.Code.Shadow then
        i += 1
        local shadowColorIndex = self.Text:sub(i, i):byte()
        Graphics:Pal(self.Font.ShadowColorIndex, shadowColorIndex)
      elseif code == TextRenderer.Code.ShadowEnd then
        Graphics:Pal(self.Font.ShadowColorIndex, self.Font.ShadowColorIndex)
      end
    end

    i += 1
  end

  Graphics:Pal(0)
end


---@class Cog
---@field TextRenderer? TextRenderer


--------


---@enum TextAlign
TextAlign = {
  Left = 1,
  Center = 2,
  Right = 3,
  Top = 4,
  Bottom = 5,
  JustifyWidth = 6,
  JustifyHeight = 7,
}

---@enum OverflowOptions
Overflow = {
  Overflow = 1,
  Wrap = 2,
  Clip = 3,
  Truncate = 4,
  Ellipsis = 5,
}
