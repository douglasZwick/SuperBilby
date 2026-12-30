---@type Font
Resources.Fonts.Tall = {
  Name = "Tall",
  Gfx = fetch("gfx/tall.font.gfx"),
  BlockWidth = 16,
  BlockHeight = 16,
  CharWidths = {},
  LeftMargins = {},
  RightMargins = {},
  ColorIndex = 7,
  HalftoneIndex = 6,
  ShadowIndex = 19,
  DefaultDiacriticOffsets = {
    [TextRenderer.Placements.Above] = {
      [false] = {}, -- uppercase
      [true] = {},  -- lowercase
    },
    [TextRenderer.Placements.Below] = {
      [false] = {}, -- uppercase
      [true] = {},  -- lowercase
    },
  },
  DiacriticOverrides = {},
}

local function CharWidth(char, width)
  Resources.Fonts.Tall.CharWidths[TextRenderer.UnicodeToCharId(utf8.codepoint(char))] = width
end

CharWidth(" ", 3)
CharWidth("!", 2)
CharWidth("\"", 4)
CharWidth("#", 9)
CharWidth("$", 6)
CharWidth("%", 10)
CharWidth("&", 9)
CharWidth("'", 2)
CharWidth("(", 4)
CharWidth(")", 4)
CharWidth("*", 6)
CharWidth("+", 6)
CharWidth(",", 3)
CharWidth("-", 6)
CharWidth(".", 2)
CharWidth("/", 7)

CharWidth("0", 6)
CharWidth("1", 6)
CharWidth("2", 6)
CharWidth("3", 6)
CharWidth("4", 6)
CharWidth("5", 6)
CharWidth("6", 6)
CharWidth("7", 6)
CharWidth("8", 6)
CharWidth("9", 6)
CharWidth(":", 2)
CharWidth(";", 3)
CharWidth("<", 5)
CharWidth("=", 6)
CharWidth(">", 5)
CharWidth("?", 6)
CharWidth("@", 9)

CharWidth("A", 6)
CharWidth("B", 6)
CharWidth("C", 6)
CharWidth("D", 6)
CharWidth("E", 6)
CharWidth("F", 6)
CharWidth("G", 6)
CharWidth("H", 6)
CharWidth("I", 4)
CharWidth("J", 6)
CharWidth("K", 7)
CharWidth("L", 6)
CharWidth("M", 8)
CharWidth("N", 6)
CharWidth("O", 6)
CharWidth("P", 6)
CharWidth("Q", 6)
CharWidth("R", 6)
CharWidth("S", 6)
CharWidth("T", 6)
CharWidth("U", 6)
CharWidth("V", 6)
CharWidth("W", 8)
CharWidth("X", 6)
CharWidth("Y", 6)
CharWidth("Z", 6)

CharWidth("[", 4)
CharWidth("\\", 7)
CharWidth("]", 4)
CharWidth("^", 6)
CharWidth("_", 6)
CharWidth("`", 4)

CharWidth("a", 5)
CharWidth("b", 5)
CharWidth("c", 5)
CharWidth("d", 5)
CharWidth("e", 5)
CharWidth("f", 5)
CharWidth("g", 5)
CharWidth("h", 5)
CharWidth("i", 2)
CharWidth("j", 4)
CharWidth("k", 5)
CharWidth("l", 3)
CharWidth("m", 8)
CharWidth("n", 5)
CharWidth("o", 5)
CharWidth("p", 5)
CharWidth("q", 5)
CharWidth("r", 5)
CharWidth("s", 5)
CharWidth("t", 4)
CharWidth("u", 5)
CharWidth("v", 6)
CharWidth("w", 8)
CharWidth("x", 5)
CharWidth("y", 5)
CharWidth("z", 5)

CharWidth("{", 5)
CharWidth("|", 2)
CharWidth("}", 5)
CharWidth("~", 8)

CharWidth("•", 3)  -- bullet
CharWidth("–", 8)  -- en dash
CharWidth("—", 10) -- em dash
CharWidth("·", 2)  -- middle dot
CharWidth("¼", 6)  -- fraction 1/4
CharWidth("½", 6)  -- fraction 1/2
CharWidth("¾", 6)  -- fraction 3/4

CharWidth("Æ", 8)  -- capital ae ligature
CharWidth("Ð", 7)  -- capital eth
CharWidth("Þ", 6)  -- capital thorn
CharWidth("ß", 6)  -- eszett (sz ligature)
CharWidth("æ", 8)  -- lowercase ae ligature
CharWidth("ð", 5)  -- lowercase eth
CharWidth("þ", 5)  -- lowercase thorn

CharWidth("Œ", 8)  -- capital oe ligature
CharWidth("œ", 8)  -- lowercase oe ligature

local function LeftMargin(char, margin)
  Resources.Fonts.Tall.LeftMargins[utf8.codepoint(char)] = margin
end

LeftMargin(",", -1)
LeftMargin(";", -1)
LeftMargin(")", -1)
LeftMargin("]", -1)
LeftMargin("j", -2)
LeftMargin("}", -1)

LeftMargin("Ð", -1)

local function RightMargin(char, margin)
  Resources.Fonts.Tall.RightMargins[utf8.codepoint(char)] = margin
end

RightMargin("(", -1)
RightMargin("[", -1)
RightMargin("{", -1)


local TR = TextRenderer

---Sets the default x, y offset values for the given diacritic with the given placement
--- - `placement` should be from TextRenderer.Placements
--- - `lowercase` should be true or false if setting an offset for an Above diacritic; leaving it `nil` sets the given offset for both upper- and lowercase values
--- - `diacritic` should be from TextRenderer.Diacritics
--- - `x` and `y` should be integers measuring pixels from the top-left corner, Y-down (for once!)
---@param placement integer
---@param lowercase boolean?
---@param diacritic integer
---@param x integer
---@param y integer
local function DefaultDiacriticOffset(placement, lowercase, diacritic, x, y)
  if lowercase == nil then
    DefaultDiacriticOffset(placement, true, diacritic, x, y)
    DefaultDiacriticOffset(placement, false, diacritic, x, y)
  else
    Resources.Fonts.Tall.DefaultDiacriticOffsets[placement][lowercase][diacritic] = vec(x, y)
  end
end

DefaultDiacriticOffset(TR.Placements.Above, false, TR.Diacritics.Grave, 1, 0)
DefaultDiacriticOffset(TR.Placements.Above, false, TR.Diacritics.Acute, 1, 0)
DefaultDiacriticOffset(TR.Placements.Above, false, TR.Diacritics.Circumflex, 1, 0)
DefaultDiacriticOffset(TR.Placements.Above, false, TR.Diacritics.Tilde, 0, 0)
DefaultDiacriticOffset(TR.Placements.Above, false, TR.Diacritics.Diaeresis, 1, 1)
DefaultDiacriticOffset(TR.Placements.Above, false, TR.Diacritics.Ring, 1, 0)
DefaultDiacriticOffset(TR.Placements.Above, false, TR.Diacritics.Macron, 1, 1)
DefaultDiacriticOffset(TR.Placements.Above, false, TR.Diacritics.Breve, 0, 0)
DefaultDiacriticOffset(TR.Placements.Above, false, TR.Diacritics.Dot, 2, 1)
DefaultDiacriticOffset(TR.Placements.Above, false, TR.Diacritics.Caron, 1, 0)
DefaultDiacriticOffset(TR.Placements.Above, false, TR.Diacritics.DoubleAcute, 0, 0)
DefaultDiacriticOffset(TR.Placements.Above, false, TR.Diacritics.Hook, 2, 0)
DefaultDiacriticOffset(TR.Placements.Above, false, TR.Diacritics.DoubleGrave, 0, 0)
DefaultDiacriticOffset(TR.Placements.Above, false, TR.Diacritics.DiagonalStroke, -1, 6)

DefaultDiacriticOffset(TR.Placements.Above, true, TR.Diacritics.Grave, 0, 2)
DefaultDiacriticOffset(TR.Placements.Above, true, TR.Diacritics.Acute, 1, 2)
DefaultDiacriticOffset(TR.Placements.Above, true, TR.Diacritics.Circumflex, 1, 2)
DefaultDiacriticOffset(TR.Placements.Above, true, TR.Diacritics.Tilde, 0, 2)
DefaultDiacriticOffset(TR.Placements.Above, true, TR.Diacritics.Diaeresis, 1, 3)
DefaultDiacriticOffset(TR.Placements.Above, true, TR.Diacritics.Ring, 1, 2)
DefaultDiacriticOffset(TR.Placements.Above, true, TR.Diacritics.Macron, 1, 3)
DefaultDiacriticOffset(TR.Placements.Above, true, TR.Diacritics.Breve, 0, 2)
DefaultDiacriticOffset(TR.Placements.Above, true, TR.Diacritics.Dot, 2, 3)
DefaultDiacriticOffset(TR.Placements.Above, true, TR.Diacritics.Caron, 1, 2)
DefaultDiacriticOffset(TR.Placements.Above, true, TR.Diacritics.DoubleAcute, 0, 2)
DefaultDiacriticOffset(TR.Placements.Above, true, TR.Diacritics.Hook, 1, 2)
DefaultDiacriticOffset(TR.Placements.Above, true, TR.Diacritics.DoubleGrave, 0, 2)
DefaultDiacriticOffset(TR.Placements.Above, true, TR.Diacritics.DiagonalStroke, -1, 6)

DefaultDiacriticOffset(TR.Placements.Below, false, TR.Diacritics.Ogonek, 4, 0)
DefaultDiacriticOffset(TR.Placements.Below, true, TR.Diacritics.Ogonek, 3, 0)
DefaultDiacriticOffset(TR.Placements.Below, false, TR.Diacritics.Cedilla, 1, 0)
DefaultDiacriticOffset(TR.Placements.Below, true, TR.Diacritics.Cedilla, 1, 0)
DefaultDiacriticOffset(TR.Placements.Below, false, TR.Diacritics.Dot, 2, 13)
DefaultDiacriticOffset(TR.Placements.Below, true, TR.Diacritics.Dot, 1, 13)

---Sets override x, y offset values for the given precomposed accented letter
---@param char string
---@param x integer
---@param y integer
local function DiacriticOffsetOverride(char, x, y)
  local charId = TextRenderer.UnicodeToCharId(utf8.codepoint(char))
  Resources.Fonts.Tall.DiacriticOverrides[charId] = vec(x, y)
end

DiacriticOffsetOverride("Ì", 0, 0)
DiacriticOffsetOverride("Í", 0, 0)
DiacriticOffsetOverride("Î", 0, 0)
DiacriticOffsetOverride("Ï", 0, 1)
DiacriticOffsetOverride("Ī", 0, 1)
DiacriticOffsetOverride("Ĭ", -1, 0)

DiacriticOffsetOverride("ì", -2, 2)
DiacriticOffsetOverride("í", 0, 2)
DiacriticOffsetOverride("î", -1, 2)
DiacriticOffsetOverride("ï", -1, 3)
DiacriticOffsetOverride("ī", -1, 3)
DiacriticOffsetOverride("ĭ", -2, 2)

DiacriticOffsetOverride("Ų", 3, 0)
DiacriticOffsetOverride("ę", 2, 0)
