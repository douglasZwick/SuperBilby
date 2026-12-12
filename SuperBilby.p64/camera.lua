--[[pod_format="raw",created="2026-12-05 07:55:16",modified="2026-12-08 04:08:04",revision=70]]
once "log.lua"
once "maps.lua"


---@class Cam
---@field Name string
---@field Pos { X: number, Y: number }
---@field Offset { X: number, Y: number }
---@field Size { X: number, Y: number }
---@field Half { X: number, Y: number }
Cam = {
	Name = "cam",
	Pos = { X = 0, Y = 0 },
	Offset = { X = 0, Y = 20 },
	Size = { X = -1, Y = -1 },
	Half = { X = -1, Y = -1 },
}


---Initializes the camera. Necessary in order to get its Size and Half values set up
---@param x number?
---@param y number?
function Cam:Init(x, y)
	window()
	local display = get_display()
	local w = display:width()
	local h = display:height()
	self.Size.X = w
	self.Size.Y = h
	self.Half.X = w / 2
	self.Half.Y = h / 2
	
	self:Set(x or 0, y or 0)
end


---Puts the Picotron-internal camera in the right place. This should be called just before drawing
---@param plx ParallaxData?
function Cam:PreDraw(plx)
	local plxX, plxY = 1, 1
	local plxOffsetX, plxOffsetY = 0, 0
	if plx then
		plxX, plxY = plx.x, plx.y
		plxOffsetX, plxOffsetY = plx.offset_x, plx.offset_y
	end
	
	local x = self.Pos.X * plxX + self.Offset.X - self.Half.X + plxOffsetX
	local y = self.Pos.Y * plxY + self.Offset.Y + self.Half.Y + plxOffsetY
	y = Maps.Current.Height - y
	camera(x, y)
end


function Cam:GetX() return self.Pos.X end
function Cam:GetY() return self.Pos.Y end
function Cam:GetXY() return self.Pos.X, self.Pos.Y end

---Sets the camera's X position
---@param x number
function Cam:SetX(x)
	self.Pos.X = x
end
---Sets the camera's Y position
---@param y number
function Cam:SetY(y)
	self.Pos.Y = y
end

---Sets the camera's X position, bounded by the current map's width
---@param x number
function Cam:SetXBounded(x)
	local lo = self.Half.X
	local hi = Maps.Current.Width - lo
	x = mid(lo, x, hi)
	self:SetX(x)
end
---Sets the camera's Y position, bounded by the current map's height
---@param y number
function Cam:SetYBounded(y)
	local lo = self.Half.Y
	local hi = Maps.Current.Height - lo
	y = mid(lo, y, hi)
	self:SetY(y)
end

---Sets the camera's position
---@param x number | { X: number, Y: number }
---@param y? number
function Cam:Set(x, y)
	-- If one argument is passed, assume it's a table; otherwise, it's XY world coords
	if y == nil then
		---@cast x { X: number, Y: number }
		y = x.Y
		x = x.X
	end
	---@cast x number
	
	self:SetX(x)
	self:SetY(y)
end

---Sets the camera's position, bounded by the current map's size
---@param x number | { X: number, Y: number }
---@param y? number
function Cam:SetBounded(x, y)
	-- If one argument is passed, assume it's a table; otherwise, it's XY world coords
	if y == nil then
		---@cast x { X: number, Y: number }
		y = x.Y
		x = x.X
	end
	---@cast x number
	
	self:SetXBounded(x)
	self:SetYBounded(y)
end
