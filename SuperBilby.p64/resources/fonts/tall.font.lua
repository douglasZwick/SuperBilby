---@type Font
Resources.Fonts.Tall = {
  Name = "Tall",
  Gfx = fetch("gfx/tall.font.gfx"),
  BlockWidth = 16,
  BlockHeight = 16,
  CharWidths = {},
  LeftMargins = {},
  RightMargins = {},
  MainColorIndex = 7,
  ShadowColorIndex = 19,
}

local function CharWidth(char, width)
  Resources.Fonts.Tall.CharWidths[char] = width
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

CharWidth(string.char(150), 8)
CharWidth(string.char(151), 10)

local function LeftMargin(char, margin)
  Resources.Fonts.Tall.LeftMargins[char] = margin
end

LeftMargin(",", -1)
LeftMargin(";", -1)
LeftMargin(")", -1)
LeftMargin("]", -1)
LeftMargin("j", -2)
LeftMargin("}", -1)

local function RightMargin(char, margin)
  Resources.Fonts.Tall.RightMargins[char] = margin
end

RightMargin("(", -1)
RightMargin("[", -1)
RightMargin("{", -1)
