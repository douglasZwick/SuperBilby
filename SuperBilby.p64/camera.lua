--[[pod_format="raw",created="2026-12-05 07:55:16",modified="2026-12-08 04:08:04",revision=70]]
once "log.lua"
once "maps.lua"


cam = {
	name = "cam",
	pos = { x = 0, y = 0 },
	offset = { x = 0, y = 20 },
	size = { x = -1, y = -1 },
	half = { x = -1, y = -1 },
}


function cam:init(x, y)
	window()
	local display = get_display()
	local w = display:width()
	local h = display:height()
	self.size.x = w
	self.size.y = h
	self.half.x = w / 2
	self.half.y = h / 2
	
	self:set(x or 0, y or 0)
end


function cam:pre_draw(plx)
	local plx_x, plx_y = 1, 1
	local plx_offset_x, plx_offset_y = 0, 0
	if plx then
		plx_x, plx_y = plx.x, plx.y
		plx_offset_x, plx_offset_y = plx.offset_x, plx.offset_y
	end
	
	local x = self.pos.x * plx_x + self.offset.x - self.half.x + plx_offset_x
	local y = self.pos.y * plx_y + self.offset.y + self.half.y + plx_offset_y
	y = maps.current.height - y
	camera(x, y)
end


function cam:set_x(x)
	self.pos.x = x
end


function cam:set_y(y)
	self.pos.y = y
end


function cam:set_x_bounded(x)
	local lo = self.half.x
	local hi = maps.current.width - lo
	x = mid(lo, x, hi)
	self:set_x(x)
end


function cam:set_y_bounded(y)
	local lo = self.half.y
	local hi = maps.current.height - lo
	y = mid(lo, y, hi)
	self:set_y(y)
end


function cam:set(x, y)
	-- If one argument is passed, assume it's a table; otherwise, it's XY world coords
	if y == nil then
		y = x.y
		x = x.x
	end
	
	self:set_x(x)
	self:set_y(y)
end


function cam:set_bounded(x, y)
	-- If one argument is passed, assume it's a table; otherwise, it's XY world coords
	if y == nil then
		y = x.y
		x = x.x
	end
	
	self:set_x_bounded(x)
	self:set_y_bounded(y)
end
