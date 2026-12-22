---@class Cam
Cam = {
	Name = "cam",
	Pos = vec(0, 0),
	Offset = vec(0, 0),
	Size = vec(-1, -1),
	Half = vec(-1, -1),
}


---Initializes the camera. Necessary in order to get its Size and Half values set up.
---
---Preconditions:
---
--- - window() has been called
---@param x number?
---@param y number?
function Cam:Init(x, y)
	-- We used to call window() here, because that ensures that the display exists, and we need to use
	--   that here. Now we operate under the contract that window() having been called is a
	--   precondition of using the camera system

	local display = get_display()
	local w = display:width()
	local h = display:height()
	self.Size.x = w
	self.Size.y = h
	self.Half.x = w / 2
	self.Half.y = h / 2
	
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
	
	local x = self.Pos.x * plxX + self.Offset.x - self.Half.x + plxOffsetX
	local y = self.Pos.y * plxY + self.Offset.y + self.Half.y + plxOffsetY
	y = Maps.Current.Height - y
	camera(x, y)
end


function Cam:GetX() return self.Pos.x end
function Cam:GetY() return self.Pos.y end
function Cam:GetXY() return self.Pos.x, self.Pos.y end

---Sets the camera's X position
---@param x number
function Cam:SetX(x)
	self.Pos.x = x
end
---Sets the camera's Y position
---@param y number
function Cam:SetY(y)
	self.Pos.y = y
end

---Sets the camera's X position, bounded by the current map's width
---@param x number
function Cam:SetXBounded(x)
	local lo = self.Half.x
	local hi = Maps.Current.Width - lo
	x = mid(lo, x, hi)
	self:SetX(x)
end
---Sets the camera's Y position, bounded by the current map's height
---@param y number
function Cam:SetYBounded(y)
	local lo = self.Half.y
	local hi = Maps.Current.Height - lo
	y = mid(lo, y, hi)
	self:SetY(y)
end

---Sets the camera's position
---@param x number | Userdata
---@param y? number
function Cam:Set(x, y)
	-- If one argument is passed, assume it's a table; otherwise, it's XY world coords
	if y == nil then
		---@cast x Userdata
		y = x.y
		x = x.x
	end
	---@cast x number
	
	self:SetX(x)
	self:SetY(y)
end

---Sets the camera's position, bounded by the current map's size
---@param x number | Userdata
---@param y? number
function Cam:SetBounded(x, y)
	-- If one argument is passed, assume it's a table; otherwise, it's XY world coords
	if y == nil then
		---@cast x Userdata
		y = x.y
		x = x.x
	end
	---@cast x number
	
	self:SetXBounded(x)
	self:SetYBounded(y)
end

---Adds onto the camera's X position
---@param x number
function Cam:AddX(x)
	self.Pos.x += x
end
---Adds onto the camera's Y position
---@param y number
function Cam:AddY(y)
	self.Pos.y += y
end

---Adds onto the camera's X position, bounded by the current map's size
---@param x number
function Cam:AddXBounded(x)
	self:SetXBounded(self.Pos.x + x)
end
---Adds onto the camera's Y position, bounded by the current map's size
---@param y number
function Cam:AddYBounded(y)
	self:SetYBounded(self.Pos.y + y)
end

---Adds onto the camera's position
---@param x number | Userdata
---@param y? number
function Cam:Add(x, y)
	-- If one argument is passed, assume it's a table; otherwise, it's XY world coords
	if y == nil then
		---@cast x Userdata
		y = x.y
		x = x.x
	end
	---@cast x number

	self:AddX(x)
	self:AddY(y)
end

---Adds onto the camera's position, bounded by the current map's size
---@param x number | Userdata
---@param y? number
function Cam:AddBounded(x, y)
	-- If one argument is passed, assume it's a table; otherwise, it's XY world coords
	if y == nil then
		---@cast x Userdata
		y = x.y
		x = x.x
	end
	---@cast x number

	self:AddXBounded(x)
	self:AddYBounded(y)
end
