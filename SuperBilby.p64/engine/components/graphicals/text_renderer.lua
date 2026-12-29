---Renders the provided text using the provided Font resource with the given style settings
---@class TextRenderer : Graphical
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
  },
  Placements = {
    Top = 0,
    Bottom = 1,
    Middle = 2,
  }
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
  inst.Typewriter = true
  inst.TypewriterDelay = 4
  inst.TypewriterTimer = inst.TypewriterDelay
  inst.TypewriterIndex = 0
  inst.TypewriterAdvanceSpeed = 1
  ---@type (TextRun | TextEvent)[]
  inst.TextRuns = {}

  return inst
end


---Converts a Unicode codepoint to the corresponding proprietary character ID
---@param unicode integer
---@return integer
function TextRenderer.UnicodeToCharId(unicode)
  return TextRenderer.IdMap[unicode] or unicode
end


---Sets the renderer's Text property to the given string. Use this rather than setting the property directly so that rich text parsing can occur.
---@param text string
function TextRenderer:SetText(text)
  self.Text = text
  self:PrepareTextRuns()
end


function TextRenderer:PrepareTextRuns()
  self.TextRuns, self.CharIds = self:Parse(self.Text)
end


function TextRenderer:Init()
  self:PrepareTextRuns()
end


---Commented out because it calls the function below it that I also commented out, and I won't need this one until I can use that one anyway.
--[=[
---Creates a new offscreen buffer for the renderer to use, if needed (i.e., if the text to render is larger than the existing buffer)
function TextRenderer:GenerateBuffer()
  local w, h = self:MeasureText()
  if self.Buffer and w <= self.Buffer:width() and h <= self.Buffer:height() then return end

  self.Buffer = userdata("u8", w, h)
end
]=]

---Commented out until I have time to figure out what to do with it. The problem is that I want a method that can measure any old text, and that should naturally take a string as a parameter. But then I want a method that will measure the *current* text, and that measurement should be done on the CharIds array, not on text at all. So now suddenly I want to write this function to work with two different underlying representations, and I need to work out how to reconcile that.
--[=[
---Finds the width and height required to fit the renderer's current Text, or if one is provided, a string, using the renderer's current font and other settings.
---@param text? string
---@return integer
---@return integer
function TextRenderer:MeasureText(text)
  text = text or self.CharIds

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
]=]


function TextRenderer:Update()
  if not self.Typewriter then return end

  self.TypewriterTimer -= 1

  if self.TypewriterTimer > 0 then return end
  self.TypewriterTimer = self.TypewriterDelay

  if self.TypewriterIndex >= #self.CharIds then return end
  self.TypewriterIndex += self.TypewriterAdvanceSpeed

  local subIndex = math.floor(self.TypewriterIndex)
  local charId = self.CharIds[subIndex]
  self.TypewriterTimer += TextRenderer.DelayMap[charId] or 0

  if charId != 32 then
    Audio:PlaySfx(Audio.Sfx.Typewriter)
  end
end


---Parses a string into an array of TextRuns
---@param text string
---@return (TextRun | TextEvent)[]
---@return integer[]
function TextRenderer:Parse(text)
  ---@type integer[]
  local charIds = {}
  ---@type (TextRun | TextEvent)[]
  local textRuns = {}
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
        printh(Ansi.Yellow .. "Warning: " .. self.Owner
        .. "'s TextRenderer tried to pop an empty style stack. "
        .. "Does its Text have too many closing tags?")
      end
    else
      local tagName, tagVal = rawTag:match("^([%w_]+)=?(.*)$")
      
      if tagName == "delay" and tagVal != "" then
        local delay = tonumber((tagVal:gsub('^["\'](.-)["\']$', "%1")))
        add(textRuns, {
          Delay = delay,
        })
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

  return textRuns, charIds
end


function TextRenderer:Draw()
  local x, y = self:GetWorldXY()

  local charsRendered = 0
  for _, textRun in ipairs(self.TextRuns) do
    if textRun.CharIds then
      ---@cast textRun TextRun
      local style = textRun.Style
      local colorIndex    = style.Color    == -1 and self.ColorIndex    or style.Color
      local halftoneIndex = style.Halftone == -1 and self.HalftoneIndex or style.Halftone
      local shadowIndex   = style.Shadow   == -1 and self.ShadowIndex   or style.Shadow

      Graphics:Pal(self.Font.ColorIndex,    colorIndex)
      Graphics:Pal(self.Font.HalftoneIndex, halftoneIndex)
      Graphics:Pal(self.Font.ShadowIndex,   shadowIndex)

      for _, charId in ipairs(textRun.CharIds) do
        local width = self.Font.CharWidths[charId]
        local leftMargin = self.Font.LeftMargins[charId] or 0
        local rightMargin = self.Font.RightMargins[charId] or 0
        local sprite = self.Font.Gfx[charId]
        x += leftMargin

        Graphics:DrawSprite(sprite.bmp, x, y)

        x += width + rightMargin + self.CharSpacing
        
        charsRendered += 1
        if charsRendered >= self.TypewriterIndex then
          break
        end
      end

      if charsRendered >= self.TypewriterIndex then
        break
      end
    else
      if textRun.Delay then
        self.TypewriterTimer += textRun.Delay
        textRun.Delay = 0
      end
    end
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


---@class StyleState
---@field Color integer
---@field Halftone integer
---@field Shadow integer

---@class TextRun
---@field Text string
---@field CharIds integer[]
---@field Style StyleState

---@alias TextEvent table<string, number>


---Creates a CharId for a decomposed accented letter and adds it to the IdMap.
--- - `precomposedLetter` must be a case-sensitive precomposed UTF-8 accented Roman letter
--- - `nakedLetter` must be a case-sensitive ASCII Roman letter
--- - `diacritic` must be an integer from TextRenderer.Diacritics
--- - `diacriticPlacement` must be an integer from TextRenderer.Placements
---@param precomposedLetter string
---@param nakedLetter string
---@param diacritic integer
---@param diacriticPlacement integer
local function AddComposedId(precomposedLetter, nakedLetter, diacritic, diacriticPlacement)
  assert(utf8.len(precomposedLetter) == 1,
    "Please provide exactly one case-sensitive precomposed UTF-8 accented Roman letter")
  assert(nakedLetter:match("^[A-Za-z]$"),
    "Please provide exactly case-sensitive ASCII Roman letter")
  assert(0 <= diacritic and diacritic <= 14,
    "Unsupported diacritic code. Please select from TextRenderer.Diacritics")
  assert(0 <= diacriticPlacement and diacriticPlacement <= 2,
    "Unsupported diacritic placement. Please select from TextRenderer.Placements")
  local letterBits = nakedLetter:byte()
  local composeBit = 1 << 8
  local diacriticBits = diacritic << 9
  local placementBits = diacriticPlacement << 13
  local charId = letterBits | composeBit | diacriticBits | placementBits
  TextRenderer.IdMap[utf8.codepoint(precomposedLetter)] = charId
end

AddComposedId("Š", "S", TextRenderer.Diacritics.Caron, TextRenderer.Placements.Top)
AddComposedId("Ž", "Z", TextRenderer.Diacritics.Caron, TextRenderer.Placements.Top)
AddComposedId("š", "s", TextRenderer.Diacritics.Caron, TextRenderer.Placements.Top)
AddComposedId("ž", "z", TextRenderer.Diacritics.Caron, TextRenderer.Placements.Top)

AddComposedId("Ÿ", "Y", TextRenderer.Diacritics.Diaeresis, TextRenderer.Placements.Top)

AddComposedId("À", "A", TextRenderer.Diacritics.Grave, TextRenderer.Placements.Top)
AddComposedId("Á", "A", TextRenderer.Diacritics.Acute, TextRenderer.Placements.Top)
AddComposedId("Â", "A", TextRenderer.Diacritics.Circumflex, TextRenderer.Placements.Top)
AddComposedId("Ã", "A", TextRenderer.Diacritics.Tilde, TextRenderer.Placements.Top)
AddComposedId("Ä", "A", TextRenderer.Diacritics.Diaeresis, TextRenderer.Placements.Top)
AddComposedId("Å", "A", TextRenderer.Diacritics.Ring, TextRenderer.Placements.Top)

AddComposedId("Ç", "C", TextRenderer.Diacritics.Cedilla, TextRenderer.Placements.Bottom)

AddComposedId("È", "E", TextRenderer.Diacritics.Grave, TextRenderer.Placements.Top)
AddComposedId("É", "E", TextRenderer.Diacritics.Acute, TextRenderer.Placements.Top)
AddComposedId("Ê", "E", TextRenderer.Diacritics.Circumflex, TextRenderer.Placements.Top)
AddComposedId("Ë", "E", TextRenderer.Diacritics.Diaeresis, TextRenderer.Placements.Top)

AddComposedId("Ì", "I", TextRenderer.Diacritics.Grave, TextRenderer.Placements.Top)
AddComposedId("Í", "I", TextRenderer.Diacritics.Acute, TextRenderer.Placements.Top)
AddComposedId("Î", "I", TextRenderer.Diacritics.Circumflex, TextRenderer.Placements.Top)
AddComposedId("Ï", "I", TextRenderer.Diacritics.Diaeresis, TextRenderer.Placements.Top)

AddComposedId("Ñ", "N", TextRenderer.Diacritics.Tilde, TextRenderer.Placements.Top)

AddComposedId("Ò", "O", TextRenderer.Diacritics.Grave, TextRenderer.Placements.Top)
AddComposedId("Ó", "O", TextRenderer.Diacritics.Acute, TextRenderer.Placements.Top)
AddComposedId("Ô", "O", TextRenderer.Diacritics.Circumflex, TextRenderer.Placements.Top)
AddComposedId("Õ", "O", TextRenderer.Diacritics.Tilde, TextRenderer.Placements.Top)
AddComposedId("Ö", "O", TextRenderer.Diacritics.Diaeresis, TextRenderer.Placements.Top)

AddComposedId("Ù", "U", TextRenderer.Diacritics.Grave, TextRenderer.Placements.Top)
AddComposedId("Ú", "U", TextRenderer.Diacritics.Acute, TextRenderer.Placements.Top)
AddComposedId("Û", "U", TextRenderer.Diacritics.Circumflex, TextRenderer.Placements.Top)
AddComposedId("Ü", "U", TextRenderer.Diacritics.Diaeresis, TextRenderer.Placements.Top)

AddComposedId("Ý", "Y", TextRenderer.Diacritics.Acute, TextRenderer.Placements.Top)

AddComposedId("à", "a", TextRenderer.Diacritics.Grave, TextRenderer.Placements.Top)
AddComposedId("á", "a", TextRenderer.Diacritics.Acute, TextRenderer.Placements.Top)
AddComposedId("â", "a", TextRenderer.Diacritics.Circumflex, TextRenderer.Placements.Top)
AddComposedId("ã", "a", TextRenderer.Diacritics.Tilde, TextRenderer.Placements.Top)
AddComposedId("ä", "a", TextRenderer.Diacritics.Diaeresis, TextRenderer.Placements.Top)
AddComposedId("å", "a", TextRenderer.Diacritics.Ring, TextRenderer.Placements.Top)

AddComposedId("ç", "c", TextRenderer.Diacritics.Cedilla, TextRenderer.Placements.Bottom)

AddComposedId("è", "e", TextRenderer.Diacritics.Grave, TextRenderer.Placements.Top)
AddComposedId("é", "e", TextRenderer.Diacritics.Acute, TextRenderer.Placements.Top)
AddComposedId("ê", "e", TextRenderer.Diacritics.Circumflex, TextRenderer.Placements.Top)
AddComposedId("ë", "e", TextRenderer.Diacritics.Diaeresis, TextRenderer.Placements.Top)

AddComposedId("ì", "i", TextRenderer.Diacritics.Grave, TextRenderer.Placements.Top)
AddComposedId("í", "i", TextRenderer.Diacritics.Acute, TextRenderer.Placements.Top)
AddComposedId("î", "i", TextRenderer.Diacritics.Circumflex, TextRenderer.Placements.Top)
AddComposedId("ï", "i", TextRenderer.Diacritics.Diaeresis, TextRenderer.Placements.Top)

AddComposedId("ñ", "n", TextRenderer.Diacritics.Tilde, TextRenderer.Placements.Top)

AddComposedId("ò", "o", TextRenderer.Diacritics.Grave, TextRenderer.Placements.Top)
AddComposedId("ó", "o", TextRenderer.Diacritics.Acute, TextRenderer.Placements.Top)
AddComposedId("ô", "o", TextRenderer.Diacritics.Circumflex, TextRenderer.Placements.Top)
AddComposedId("õ", "o", TextRenderer.Diacritics.Tilde, TextRenderer.Placements.Top)
AddComposedId("ö", "o", TextRenderer.Diacritics.Diaeresis, TextRenderer.Placements.Top)

AddComposedId("ù", "u", TextRenderer.Diacritics.Grave, TextRenderer.Placements.Top)
AddComposedId("ú", "u", TextRenderer.Diacritics.Acute, TextRenderer.Placements.Top)
AddComposedId("û", "u", TextRenderer.Diacritics.Circumflex, TextRenderer.Placements.Top)
AddComposedId("ü", "u", TextRenderer.Diacritics.Diaeresis, TextRenderer.Placements.Top)

AddComposedId("ÿ", "y", TextRenderer.Diacritics.Diaeresis, TextRenderer.Placements.Top)
