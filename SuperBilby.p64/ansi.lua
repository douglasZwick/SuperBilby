---ANSI Select Graphic Rendition escape sequences. Strew these about a string bound for the console and watch it turn all pretty :3
Ansi = {}
---Reset all formatting
Ansi.Reset = "\27[0m"

-- Style formatting

---**Bold** text
Ansi.B = "\27[1m"
---Dim text
Ansi.Dim = "\27[2m"
---*Italic* text
Ansi.I = "\27[3m"
---<u>Underlined</u> text
Ansi.U = "\27[4m"
---<blink>Slow-blinking</blink> text
Ansi.Blink = "\27[5m"
---<blink>Fast-blinking</blink> text
Ansi.FastBlink = "\27[6m"
---Inverse-color text
Ansi.Inverse = "\27[7m"
---Concealed text?
Ansi.Hide = "\27[8m"
---~~Strikethrough~~ text
Ansi.Strike = "\27[9m"
---Fraktur text?
Ansi.Fraktur = "\27[20m"
---<u style="text-decoration: underline double;">Double-underlined</u> text
Ansi.Uu = "\27[21m"
---<span style="text-decoration: overline;">Double-underlined</span> text
Ansi.Over = "\27[53m"

---Codes for disabling individual formatting settings
Ansi.Disable = {}
---Disable bold and dim
Ansi.Disable.B = "\27[22m"
---Disable bold and dim
Ansi.Disable.Dim = "\27[22m"
---Disable italic
Ansi.Disable.I = "\27[23m"
---Disable underline
Ansi.Disable.U = "\27[24m"
---Disable blink
Ansi.Disable.Blink = "\27[25m"
---Disable fast blink
Ansi.Disable.FastBlink = "\27[26m"
---Disable inverse
Ansi.Disable.Inverse = "\27[27m"
---Disable concealment
Ansi.Disable.Hide = "\27[28m"
---Disable strikethrough
Ansi.Disable.Strike = "\27[29m"
---Disable overline
Ansi.Disable.Over = "\27[55m"

-- Color formatting

---Reset color
Ansi.ResetColor = "\27[39m"

---"Dark black", i.e. just black (as opposed to "bright black", i.e. gray)
Ansi.Black = "\27[30m"
---Dark red
Ansi.DRed = "\27[31m"
---Dark green
Ansi.DGreen = "\27[32m"
---Dark yellow
Ansi.DYellow = "\27[33m"
---Dark blue
Ansi.DBlue = "\27[34m"
---Dark magenta
Ansi.DMagenta = "\27[35m"
---Dark cyan
Ansi.DCyan = "\27[36m"
---"Dark white", i.e. light gray
Ansi.LGray = "\27[37m"

---"Bright black", i.e. gray
Ansi.Gray = "\27[90m"
---Bright red
Ansi.Red = "\27[91m"
---Bright green
Ansi.Green = "\27[92m"
---Bright yellow
Ansi.Yellow = "\27[93m"
---Bright blue
Ansi.Blue = "\27[94m"
---Bright magenta
Ansi.Magenta = "\27[95m"
---Bright cyan
Ansi.Cyan = "\27[96m"
---"Bright white", i.e. just white (as opposed to "dark white", i.e. light gray)
Ansi.White = "\27[97m"

---Returns an ANSI control string to format text in the given RGB color FG
---@param r integer
---@param g integer
---@param b integer
---@return string
function Ansi.Rgb(r, g, b)
  return ("\27[38;2;%d;%d;%dm"):format(r, g, b)
end

-- Background color formatting

Ansi.BG = {}
---Reset color
Ansi.BG.ResetColor = "\27[49m"

---"Dark black", i.e. just black (as opposed to "bright black", i.e. gray)
Ansi.BG.Black = "\27[40m"
---Dark red
Ansi.BG.DRed = "\27[41m"
---Dark green
Ansi.BG.DGreen = "\27[42m"
---Dark yellow
Ansi.BG.DYellow = "\27[43m"
---Dark blue
Ansi.BG.DBlue = "\27[44m"
---Dark magenta
Ansi.BG.DMagenta = "\27[45m"
---Dark cyan
Ansi.BG.DCyan = "\27[46m"
---"Dark white", i.e. light gray
Ansi.BG.LGray = "\27[47m"

---"Bright black", i.e. gray
Ansi.BG.Gray = "\27[100m"
---Bright red
Ansi.BG.Red = "\27[101m"
---Bright green
Ansi.BG.Green = "\27[102m"
---Bright yellow
Ansi.BG.Yellow = "\27[103m"
---Bright blue
Ansi.BG.Blue = "\27[104m"
---Bright magenta
Ansi.BG.Magenta = "\27[105m"
---Bright cyan
Ansi.BG.Cyan = "\27[106m"
---"Bright white", i.e. just white (as opposed to "dark white", i.e. light gray)
Ansi.BG.White = "\27[107m"

---Returns an ANSI control string to format text in the given RGB color BG
---@param r integer
---@param g integer
---@param b integer
---@return string
function Ansi.BG.Rgb(r, g, b)
  return ("\27[48;2;%d;%d;%dm"):format(r, g, b)
end
