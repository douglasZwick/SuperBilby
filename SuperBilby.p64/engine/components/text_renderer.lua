---Renders the provided text, using the provided Font resource with the given style settings, to an offscreen buffer. Depends on a TextSprite or a HudText to make the text actually appear.
---@class TextRenderer : Component
TextRenderer = {
  Name = "TextRenderer",
  EntitySubstitutions = {
    lt = "<",
    gt = ">",
    bullet = "•",
    ndash = "–",
    mdash = "—",
    middot = "·",
    frac14 = "¼",
    frac12 = "½",
    frac34 = "¾",
    AElig = "Æ",
    ETH = "Ð",
    THORN = "Þ",
    szlig = "ß",
    aelig = "æ",
    eth = "ð",
    thorn = "þ",

    amp = "&"
  },
  ---@type table<integer, integer>
  DelayMap = {
    [utf8.codepoint(",")] = 10,
    [utf8.codepoint(".")] = 30,
    [utf8.codepoint("!")] = 30,
    [utf8.codepoint("?")] = 30,
    [utf8.codepoint("—")] = 20,
  },
  ---Maps Unicode codepoints to proprietary character IDs
  ---@type table<integer, integer>
  IdMap = {},
  Diacritics = {
    Grave = 0,
    Acute = 1,
    Circumflex = 2,
    Tilde = 3,
    Diaeresis = 4,
    Ring = 5,
    Macron = 6,
    Breve = 7,
    Ogonek = 8,
    Dot = 9,
    Caron = 10,
    DoubleAcute = 11,
    Cedilla = 12,
    Hook = 13,
    DoubleGrave = 14,
    DiagonalStroke = 15,
  },
  Placements = {
    Above = 0,
    Below = 1,
  },
  ComposeBit = 1 << 21,
  LowercaseBit = 1 << 5,  -- only guaranteed for the base ASCII range
  LetterMask = (1 << 21) - 1,
  DiacriticMask = (1 << 5) - 1,
  PlacementMask = (1 << 3) - 1,
  DiacriticBitsIndex = 22,
  PlacementBitsIndex = 27,
  LowercaseICharCode = 105,
  DotlessLowercaseICharCode = 127,
}
TextRenderer.__index = setmetatable(TextRenderer, Component)

---Constructs a new TextRenderer component
---@param owner Cog
---@return TextRenderer
function TextRenderer.New(owner)
  local base = Component.New(owner)
  ---@class TextRenderer
  local inst = setmetatable(base, TextRenderer)

  inst.Text = "ABCXYZ abcxyz 0123 ?!.,"
  ---@type integer[]
  inst.CharIds = {}
  inst.Font = Resources.Fonts.Tall
  inst.ColorIndex = 7
  inst.HalftoneIndex = 6
  inst.ShadowIndex = 35
  inst.HorizAlign = TextAlign.Left
  inst.VertAlign = TextAlign.Top
  inst.CharSpacing = 0
  inst.LineSpacing = 0  -- Added to the spacing already resulting from the font's BlockHeight
  inst.UseBuffer = false -- Should this renderer draw to a buffer (vs. directly to the screen)?
  inst.Dirty = true -- Does this renderer need to re-draw its buffer?
  ---@type Userdata | nil
  inst.Buffer = nil
  inst.Typewriter = false
  inst.TypewriterDelay = 4
  inst.TypewriterTimer = inst.TypewriterDelay
  inst.TypewriterIndex = 0
  inst.TypewriterAdvanceSpeed = 1
  ---@type TextRun[]
  inst.TextRuns = {}
  ---@type table<integer, TextEvent[]>
  inst.TextEvents = {}

  return inst
end


---Converts a Unicode codepoint to the corresponding proprietary character ID
---@param unicode integer
---@return integer
function TextRenderer.UnicodeToCharId(unicode)
  return TextRenderer.IdMap[unicode] or unicode
end


---Returns whether the given character ID has its compose bit set
---@param charId integer
---@return boolean
function TextRenderer.IsComposedId(charId)
  return (charId & TextRenderer.ComposeBit) != 0
end


---Returns whether the given character ID maps to a whitespace character
---@param charId integer
---@return boolean
function TextRenderer.IsWhitespace(charId)
  return charId == 32 or (9 <= charId and charId <= 13)
end


---Returns whether the given character ID maps to a lowercase letter, if it's an ASCII letter at all. If it's outside the ASCII range, then returns nil.
---@param charId integer
---@return boolean | nil
function TextRenderer.IsLowercase(charId)
  if charId > 127 then return nil end
  return (charId & TextRenderer.LowercaseBit) != 0
end


---Parses a string into an array of TextRuns
---@param text string
---@return TextRun[]
---@return table<integer, TextEvent>
---@return integer[]
function TextRenderer.Parse(text)
  ---@type integer[]
  local charIds = {}
  ---@type TextRun[]
  local textRuns = {}
  ---@type table<integer, TextEvent>
  local textEvents = {}
  ---@type StyleState[]
  local stack = {
    { Color = -1, Halftone = -1, Shadow = -1 },
  }

  ---@return StyleState
  local function currentStyle()
    local top = stack[#stack]
    return {
      Color = top.Color,
      Halftone = top.Halftone,
      Shadow = top.Shadow,
    }
  end

  local i = 1
  local length = #text
  while i <= length do
    local tagStartIndex, tagEndIndex, rawTag = text:find("<(.-)>", i)
    local textEndIndex = tagStartIndex and (tagStartIndex - 1) or length

    if textEndIndex >= i then
      local textFragment = text:sub(i, textEndIndex)
      textFragment = textFragment:gsub("&([%w_]+);", TextRenderer.EntitySubstitutions)
      local fragmentIds = {}

      for _, codepoint in utf8.codes(textFragment) do
        local charId = TextRenderer.UnicodeToCharId(codepoint)
        add(charIds, charId)
        add(fragmentIds, charId)
      end
      
      add(textRuns, {
        Text = textFragment,
        CharIds = fragmentIds,
        Style = currentStyle(),
      })
    end

    if not tagStartIndex then
      break
    end

    -- If the tag starts with /, then it's a closing tag. All closing tags are identical and merely restore the previous style, nothing more, regardless of their name. </color> == </b> == </> etc.
    if rawTag:sub(1, 1) == "/" then
      -- Because we hit a closing tag, we want to pop the current style
      if #stack > 1 then
        table.remove(stack) -- Omitting the index is like pop()
      else
        Debug.Log(Ansi.Yellow .. "Warning: '" .. text
        .. "' tried to pop an empty style stack. Does it have too many closing tags?")
      end
    else
      local tagName, tagVal = rawTag:match("^([%w_]+)=?(.*)$")
      tagName = tagName:lower()
      
      if tagName == "delay" and tagVal != "" then
        local delay = tonumber((tagVal:gsub('^["\'](.-)["\']$', "%1"))) --[[@as integer]]
        local delayEvent = { Delay = delay or 0 }
        local charCount = #charIds
        textEvents[charCount] = textEvents[charCount] or {}
        add(textEvents[charCount], delayEvent)
      else
        local nextStyle = currentStyle()
        local tagRecognized = true

        -- These gsub calls are wrapped in extra parens because gsub returns multiple values, and we only want to pass the first into tonumber
        if     tagName == "color" and tagVal != "" then
          local paletteIndex = tonumber((tagVal:gsub('^["\'](.-)["\']$', "%1"))) --[[@as integer]]
          nextStyle.Color = paletteIndex or -1
        elseif tagName == "halftone" and tagVal != "" then
          local paletteIndex = tonumber((tagVal:gsub('^["\'](.-)["\']$', "%1"))) --[[@as integer]]
          nextStyle.Halftone = paletteIndex or -1
        elseif tagName == "shadow" and tagVal != "" then
          local paletteIndex = tonumber((tagVal:gsub('^["\'](.-)["\']$', "%1"))) --[[@as integer]]
          nextStyle.Shadow = paletteIndex or -1
        else
          tagRecognized = false
        end

        if tagRecognized then
          add(stack, nextStyle)
        end
      end
    end

    i = tagEndIndex + 1
  end

  return textRuns, textEvents, charIds
end


---Decomposes a composed character ID into its letter code and diacritic code
---@param composedId integer
---@return integer letterCode
---@return boolean lowercase
---@return integer diacriticCode
---@return integer placementCode
function TextRenderer.Decompose(composedId)
  local letterCode = composedId & TextRenderer.LetterMask
  local lowercase = TextRenderer.IsLowercase(letterCode) or false
  local diacriticCode = (composedId >> TextRenderer.DiacriticBitsIndex) & TextRenderer.DiacriticMask
  local placementCode = (composedId >> TextRenderer.PlacementBitsIndex) & TextRenderer.PlacementMask
  return letterCode, lowercase, diacriticCode, placementCode
end


---Sets the renderer's Text property to the given string. Use this rather than setting the property directly so that rich text parsing can occur.
---@param text string
function TextRenderer:SetText(text)
  self.Text = text
  self:PrepareText()
end


function TextRenderer:PrepareText()
  self.Dirty = true
  self.TextRuns, self.TextEvents, self.CharIds = self.Parse(self.Text)
end


function TextRenderer:Init()
  self:PrepareText()
  self:GenerateBuffer()
end


---Creates a new offscreen buffer for the renderer to use, if needed (i.e., if the text to render is larger than the existing buffer)
---@return Userdata buffer
function TextRenderer:GenerateBuffer()
  local w, h = self:MeasureText()
  if w == 0 or h == 0 or self.Buffer and w <= self.Buffer:width() and h <= self.Buffer:height() then
    return self.Buffer
  end

  self.Buffer = userdata("u8", w, h)
  return self.Buffer
end


---Finds the width and height required to fit the renderer's current Text, or if one is provided, a string or char ID array, using the renderer's current font and other settings.
---@param text? string | integer[]
---@return integer
---@return integer
function TextRenderer:MeasureText(text)
  text = text or self.CharIds
  local charIds

  if type(text) == "string" then
    charIds = select(3, TextRenderer.Parse(text))
  else
    charIds = text
  end

  -- For now, height is always just the current font's block height
  -- TODO:
  --   Provide each character's bounding rectangle within the block and use that info here
  
  local length = #charIds
  local w = length > 0 and (length - 1) * self.CharSpacing or 0
  local h = self.Font.BlockHeight
  for _, charId in ipairs(charIds) do
    w += (self.Font.CharWidths[charId] or self.Font.BlockWidth) 
      + (self.Font.LeftMargins[charId] or 0)
      + (self.Font.RightMargins[charId] or 0)
  end

  if length > 0 then
    local firstCharId = charIds[1]
    local lastCharId = charIds[length]
    w -= (self.Font.LeftMargins[firstCharId] or 0)
      + (self.Font.RightMargins[lastCharId] or 0)
  end

  return w, h
end


function TextRenderer:Update()
  if not self.Typewriter then return end

  self.TypewriterTimer -= 1

  if self.TypewriterTimer > 0 then return end
  self.TypewriterTimer = self.TypewriterDelay

  if self.TypewriterIndex >= #self.CharIds then return end
  self.TypewriterIndex += self.TypewriterAdvanceSpeed
  self.Dirty = true

  local latestIndex = math.floor(self.TypewriterIndex)
  local charId = self.CharIds[latestIndex]
  self.TypewriterTimer += TextRenderer.DelayMap[charId] or 0

  local events = self.TextEvents[latestIndex] or {}
  for _, event in ipairs(events) do
    self.TypewriterTimer += event.Delay or 0
  end

  if not TextRenderer.IsWhitespace(charId) then
    Audio:PlaySfx(Audio.Sfx.Typewriter)
  end
end


---Gets the buffer. If it's dirty, generates and/or renders it as well.
---@return Userdata buffer
function TextRenderer:GetBuffer()
  if self.Dirty then
    self:GenerateBuffer()
    self:Render()
  end

  return self.Buffer
end


function TextRenderer:Render()
  local x, y = 0, self.Font.BlockHeight
  Graphics:PushDrawContext(self:GenerateBuffer())
  Graphics:Cls(0)

  local visibleCount = math.floor(self.TypewriterIndex)
  local charsRendered = 0

  for _, textRun in ipairs(self.TextRuns) do
    if self.Typewriter and charsRendered >= visibleCount then
      break
    end

    local style = textRun.Style
    local colorIndex    = style.Color    == -1 and self.ColorIndex    or style.Color
    local halftoneIndex = style.Halftone == -1 and self.HalftoneIndex or style.Halftone
    local shadowIndex   = style.Shadow   == -1 and self.ShadowIndex   or style.Shadow

    Graphics:Pal(self.Font.ColorIndex,    colorIndex)
    Graphics:Pal(self.Font.HalftoneIndex, halftoneIndex)
    Graphics:Pal(self.Font.ShadowIndex,   shadowIndex)

    for _, charId in ipairs(textRun.CharIds) do
      if self.Typewriter and charsRendered >= visibleCount then
        break
      end

      local width, leftMargin, rightMargin

      if TextRenderer.IsComposedId(charId) then
        local letterCode, lowercase, diacriticCode, placementCode = TextRenderer.Decompose(charId)

        local aboveSmallI = letterCode == TextRenderer.LowercaseICharCode
          and placementCode == TextRenderer.Placements.Above
        local dotlessLetterCode = TextRenderer.DotlessLowercaseICharCode

        local letterSprite = self.Font.Gfx[aboveSmallI and dotlessLetterCode or letterCode]
        local diacriticSprite = self.Font.Gfx[diacriticCode + 1] or self.Font.Gfx[0]

        letterSprite = letterSprite or self.Font.Gfx[0]

        width = self.Font.CharWidths[letterCode] or 16
        leftMargin = self.Font.LeftMargins[letterCode] or 0
        rightMargin = self.Font.RightMargins[letterCode] or 0
        
        x += leftMargin

        local offset = self.Font.DiacriticOverrides[charId]
        if offset == nil then
          offset = self.Font.DefaultDiacriticOffsets[placementCode][lowercase][diacriticCode]
          offset = offset or vec(0, 0)
        end

        if placementCode == TextRenderer.Placements.Above then
          Graphics:DrawSprite(diacriticSprite.bmp, x + offset.x, y - offset.y)
          Graphics:DrawSprite(letterSprite.bmp, x, y)
        else
          Graphics:DrawSprite(letterSprite.bmp, x, y)
          Graphics:DrawSprite(diacriticSprite.bmp, x + offset.x, y - offset.y)
        end
      else
        local sprite = self.Font.Gfx[charId] or self.Font.Gfx[0]
        width = self.Font.CharWidths[charId] or 16
        leftMargin = self.Font.LeftMargins[charId] or 0
        rightMargin = self.Font.RightMargins[charId] or 0

        x += leftMargin

        Graphics:DrawSprite(sprite.bmp, x, y)
      end

      x += width + rightMargin + self.CharSpacing
      
      charsRendered += 1
    end
  end

  Graphics:Pal(0)
  Graphics:PopDrawContext()
  self.Dirty = false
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


---@class StyleState
---@field Color integer
---@field Halftone integer
---@field Shadow integer

---@class TextRun
---@field Text string
---@field CharIds integer[]
---@field Style StyleState

---@alias TextEvent table<string, any>


local function countElements(tbl)
  local count = 0
  for _ in pairs(tbl) do
    count += 1
  end
  return count
end

---Creates a CharId for a decomposed accented letter and adds it to the IdMap.
--- - `precomposedLetter` must be a case-sensitive precomposed UTF-8 accented Roman letter
--- - `nakedLetter` can be any UTF-8 character
--- - `diacritic` must be an integer from TextRenderer.Diacritics
--- - `diacriticPlacement` must be an integer from TextRenderer.Placements (currently just 0 or 1)
---@param precomposedLetter string
---@param nakedLetter string
---@param diacritic integer
---@param diacriticPlacement integer
local function AddComposedId(precomposedLetter, nakedLetter, diacritic, diacriticPlacement)
  assert(utf8.len(precomposedLetter) == 1,
    "Please provide exactly one case-sensitive precomposed UTF-8 accented Roman letter")
  assert(utf8.len(nakedLetter) == 1,
    "Please provide exactly case-sensitive UTF-8 character")
  local diacriticCount = countElements(TextRenderer.Diacritics)
  assert(0 <= diacritic and diacritic <= diacriticCount - 1,
    "Unsupported diacritic code. Please select from TextRenderer.Diacritics")
  local placementCount = countElements(TextRenderer.Placements)
  assert(0 <= diacriticPlacement and diacriticPlacement <= placementCount - 1,
    "Unsupported diacritic placement. Please select from TextRenderer.Placements")
  local letterBits = TextRenderer.UnicodeToCharId(utf8.codepoint(nakedLetter))
  assert(0 <= letterBits and letterBits <= TextRenderer.LetterMask,
    "Invalid composition base. Please select a valid UTF-8 character (not a composed ID)")
  local diacriticBits = diacritic << TextRenderer.DiacriticBitsIndex
  local placementBits = diacriticPlacement << TextRenderer.PlacementBitsIndex
  local charId = letterBits | TextRenderer.ComposeBit | diacriticBits | placementBits
  TextRenderer.IdMap[utf8.codepoint(precomposedLetter)] = charId
end

AddComposedId("À", "A", TextRenderer.Diacritics.Grave, TextRenderer.Placements.Above)
AddComposedId("Á", "A", TextRenderer.Diacritics.Acute, TextRenderer.Placements.Above)
AddComposedId("Â", "A", TextRenderer.Diacritics.Circumflex, TextRenderer.Placements.Above)
AddComposedId("Ã", "A", TextRenderer.Diacritics.Tilde, TextRenderer.Placements.Above)
AddComposedId("Ä", "A", TextRenderer.Diacritics.Diaeresis, TextRenderer.Placements.Above)
AddComposedId("Å", "A", TextRenderer.Diacritics.Ring, TextRenderer.Placements.Above)

AddComposedId("Ç", "C", TextRenderer.Diacritics.Cedilla, TextRenderer.Placements.Below)

AddComposedId("È", "E", TextRenderer.Diacritics.Grave, TextRenderer.Placements.Above)
AddComposedId("É", "E", TextRenderer.Diacritics.Acute, TextRenderer.Placements.Above)
AddComposedId("Ê", "E", TextRenderer.Diacritics.Circumflex, TextRenderer.Placements.Above)
AddComposedId("Ë", "E", TextRenderer.Diacritics.Diaeresis, TextRenderer.Placements.Above)

AddComposedId("Ĝ", "G", TextRenderer.Diacritics.Circumflex, TextRenderer.Placements.Above)

AddComposedId("Ì", "I", TextRenderer.Diacritics.Grave, TextRenderer.Placements.Above)
AddComposedId("Í", "I", TextRenderer.Diacritics.Acute, TextRenderer.Placements.Above)
AddComposedId("Î", "I", TextRenderer.Diacritics.Circumflex, TextRenderer.Placements.Above)
AddComposedId("Ï", "I", TextRenderer.Diacritics.Diaeresis, TextRenderer.Placements.Above)

AddComposedId("Ñ", "N", TextRenderer.Diacritics.Tilde, TextRenderer.Placements.Above)

AddComposedId("Ò", "O", TextRenderer.Diacritics.Grave, TextRenderer.Placements.Above)
AddComposedId("Ó", "O", TextRenderer.Diacritics.Acute, TextRenderer.Placements.Above)
AddComposedId("Ô", "O", TextRenderer.Diacritics.Circumflex, TextRenderer.Placements.Above)
AddComposedId("Õ", "O", TextRenderer.Diacritics.Tilde, TextRenderer.Placements.Above)
AddComposedId("Ö", "O", TextRenderer.Diacritics.Diaeresis, TextRenderer.Placements.Above)

AddComposedId("Š", "S", TextRenderer.Diacritics.Caron, TextRenderer.Placements.Above)

AddComposedId("Ù", "U", TextRenderer.Diacritics.Grave, TextRenderer.Placements.Above)
AddComposedId("Ú", "U", TextRenderer.Diacritics.Acute, TextRenderer.Placements.Above)
AddComposedId("Û", "U", TextRenderer.Diacritics.Circumflex, TextRenderer.Placements.Above)
AddComposedId("Ü", "U", TextRenderer.Diacritics.Diaeresis, TextRenderer.Placements.Above)

AddComposedId("Ý", "Y", TextRenderer.Diacritics.Acute, TextRenderer.Placements.Above)
AddComposedId("Ÿ", "Y", TextRenderer.Diacritics.Diaeresis, TextRenderer.Placements.Above)

AddComposedId("Ž", "Z", TextRenderer.Diacritics.Caron, TextRenderer.Placements.Above)

AddComposedId("à", "a", TextRenderer.Diacritics.Grave, TextRenderer.Placements.Above)
AddComposedId("á", "a", TextRenderer.Diacritics.Acute, TextRenderer.Placements.Above)
AddComposedId("â", "a", TextRenderer.Diacritics.Circumflex, TextRenderer.Placements.Above)
AddComposedId("ã", "a", TextRenderer.Diacritics.Tilde, TextRenderer.Placements.Above)
AddComposedId("ä", "a", TextRenderer.Diacritics.Diaeresis, TextRenderer.Placements.Above)
AddComposedId("å", "a", TextRenderer.Diacritics.Ring, TextRenderer.Placements.Above)

AddComposedId("ç", "c", TextRenderer.Diacritics.Cedilla, TextRenderer.Placements.Below)

AddComposedId("è", "e", TextRenderer.Diacritics.Grave, TextRenderer.Placements.Above)
AddComposedId("é", "e", TextRenderer.Diacritics.Acute, TextRenderer.Placements.Above)
AddComposedId("ê", "e", TextRenderer.Diacritics.Circumflex, TextRenderer.Placements.Above)
AddComposedId("ë", "e", TextRenderer.Diacritics.Diaeresis, TextRenderer.Placements.Above)

AddComposedId("ĝ", "g", TextRenderer.Diacritics.Circumflex, TextRenderer.Placements.Above)

AddComposedId("ì", "i", TextRenderer.Diacritics.Grave, TextRenderer.Placements.Above)
AddComposedId("í", "i", TextRenderer.Diacritics.Acute, TextRenderer.Placements.Above)
AddComposedId("î", "i", TextRenderer.Diacritics.Circumflex, TextRenderer.Placements.Above)
AddComposedId("ï", "i", TextRenderer.Diacritics.Diaeresis, TextRenderer.Placements.Above)

AddComposedId("ñ", "n", TextRenderer.Diacritics.Tilde, TextRenderer.Placements.Above)

AddComposedId("ò", "o", TextRenderer.Diacritics.Grave, TextRenderer.Placements.Above)
AddComposedId("ó", "o", TextRenderer.Diacritics.Acute, TextRenderer.Placements.Above)
AddComposedId("ô", "o", TextRenderer.Diacritics.Circumflex, TextRenderer.Placements.Above)
AddComposedId("õ", "o", TextRenderer.Diacritics.Tilde, TextRenderer.Placements.Above)
AddComposedId("ö", "o", TextRenderer.Diacritics.Diaeresis, TextRenderer.Placements.Above)

AddComposedId("š", "s", TextRenderer.Diacritics.Caron, TextRenderer.Placements.Above)

AddComposedId("ù", "u", TextRenderer.Diacritics.Grave, TextRenderer.Placements.Above)
AddComposedId("ú", "u", TextRenderer.Diacritics.Acute, TextRenderer.Placements.Above)
AddComposedId("û", "u", TextRenderer.Diacritics.Circumflex, TextRenderer.Placements.Above)
AddComposedId("ü", "u", TextRenderer.Diacritics.Diaeresis, TextRenderer.Placements.Above)

AddComposedId("ý", "y", TextRenderer.Diacritics.Acute, TextRenderer.Placements.Above)
AddComposedId("ÿ", "y", TextRenderer.Diacritics.Diaeresis, TextRenderer.Placements.Above)

AddComposedId("ž", "z", TextRenderer.Diacritics.Caron, TextRenderer.Placements.Above)

AddComposedId("Ā", "A", TextRenderer.Diacritics.Macron, TextRenderer.Placements.Above)
AddComposedId("Ē", "E", TextRenderer.Diacritics.Macron, TextRenderer.Placements.Above)
AddComposedId("Ī", "I", TextRenderer.Diacritics.Macron, TextRenderer.Placements.Above)
AddComposedId("Ō", "O", TextRenderer.Diacritics.Macron, TextRenderer.Placements.Above)
AddComposedId("Ū", "U", TextRenderer.Diacritics.Macron, TextRenderer.Placements.Above)
AddComposedId("ā", "a", TextRenderer.Diacritics.Macron, TextRenderer.Placements.Above)
AddComposedId("ē", "e", TextRenderer.Diacritics.Macron, TextRenderer.Placements.Above)
AddComposedId("ī", "i", TextRenderer.Diacritics.Macron, TextRenderer.Placements.Above)
AddComposedId("ō", "o", TextRenderer.Diacritics.Macron, TextRenderer.Placements.Above)
AddComposedId("ū", "u", TextRenderer.Diacritics.Macron, TextRenderer.Placements.Above)

AddComposedId("Ą", "A", TextRenderer.Diacritics.Ogonek, TextRenderer.Placements.Below)
AddComposedId("Ę", "E", TextRenderer.Diacritics.Ogonek, TextRenderer.Placements.Below)
AddComposedId("Ų", "U", TextRenderer.Diacritics.Ogonek, TextRenderer.Placements.Below)
AddComposedId("ą", "a", TextRenderer.Diacritics.Ogonek, TextRenderer.Placements.Below)
AddComposedId("ę", "e", TextRenderer.Diacritics.Ogonek, TextRenderer.Placements.Below)
AddComposedId("ų", "u", TextRenderer.Diacritics.Ogonek, TextRenderer.Placements.Below)

AddComposedId("Ă", "A", TextRenderer.Diacritics.Breve, TextRenderer.Placements.Above)
AddComposedId("Ĕ", "E", TextRenderer.Diacritics.Breve, TextRenderer.Placements.Above)
AddComposedId("Ĭ", "I", TextRenderer.Diacritics.Breve, TextRenderer.Placements.Above)
AddComposedId("Ŏ", "O", TextRenderer.Diacritics.Breve, TextRenderer.Placements.Above)
AddComposedId("Ŭ", "U", TextRenderer.Diacritics.Breve, TextRenderer.Placements.Above)
AddComposedId("ă", "a", TextRenderer.Diacritics.Breve, TextRenderer.Placements.Above)
AddComposedId("ĕ", "e", TextRenderer.Diacritics.Breve, TextRenderer.Placements.Above)
AddComposedId("ĭ", "i", TextRenderer.Diacritics.Breve, TextRenderer.Placements.Above)
AddComposedId("ŏ", "o", TextRenderer.Diacritics.Breve, TextRenderer.Placements.Above)
AddComposedId("ŭ", "u", TextRenderer.Diacritics.Breve, TextRenderer.Placements.Above)

AddComposedId("Ċ", "C", TextRenderer.Diacritics.Dot, TextRenderer.Placements.Above)
AddComposedId("Ġ", "G", TextRenderer.Diacritics.Dot, TextRenderer.Placements.Above)
AddComposedId("ċ", "c", TextRenderer.Diacritics.Dot, TextRenderer.Placements.Above)
AddComposedId("ġ", "g", TextRenderer.Diacritics.Dot, TextRenderer.Placements.Above)

AddComposedId("Ḅ", "B", TextRenderer.Diacritics.Dot, TextRenderer.Placements.Below)
AddComposedId("ḅ", "b", TextRenderer.Diacritics.Dot, TextRenderer.Placements.Below)

AddComposedId("Ő", "O", TextRenderer.Diacritics.DoubleAcute, TextRenderer.Placements.Above)
AddComposedId("Ű", "U", TextRenderer.Diacritics.DoubleAcute, TextRenderer.Placements.Above)
AddComposedId("ő", "o", TextRenderer.Diacritics.DoubleAcute, TextRenderer.Placements.Above)
AddComposedId("ű", "u", TextRenderer.Diacritics.DoubleAcute, TextRenderer.Placements.Above)

AddComposedId("Ł", "L", TextRenderer.Diacritics.DiagonalStroke, TextRenderer.Placements.Above)
AddComposedId("ł", "l", TextRenderer.Diacritics.DiagonalStroke, TextRenderer.Placements.Above)


---Assigns the given glyph ID to the given character so that it can be found in the Gfx
---@param character string
---@param glyphId integer
local function AddRemappedId(character, glyphId)
  assert(utf8.len(character) == 1,
    "Please provide exactly one UTF-8 character")
  assert(0 <= glyphId and glyphId <= TextRenderer.LetterMask,
    "Invalid glyph ID. Please provide something in the 0 - 255 range")
  
  TextRenderer.IdMap[utf8.codepoint(character)] = glyphId
end

AddRemappedId("ı", 0x7F)
AddRemappedId("Œ", 0x8C)
AddRemappedId("œ", 0x9C)
