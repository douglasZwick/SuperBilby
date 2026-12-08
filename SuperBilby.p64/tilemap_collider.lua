--[[pod_format="raw",created="2026-12-03 00:55:37",modified="2026-12-07 19:05:22",revision=97]]
once "const.lua"
once "maps.lua"

local tile = const.tile_size
local half = const.tile_half
local e = 1e-3	-- small epsilon, applied to keep hotspots inside this object
local corner = 4

tilemap_collider = {
	name = "tilemap_collider",
}
tilemap_collider.__index = tilemap_collider
function tilemap_collider.new()
	local inst = {
		hotspots = {	-- px relative to the owner's origin
			rb = { x = half - e, y = corner, triggered = false },
			rt = { x = half - e, y = tile - corner, triggered = false },
			tr = { x = half - corner, y = tile - e, triggered = false },
			tl = { x = corner - half, y = tile - e, triggered = false },
			lt = { x = e - half, y = tile - corner, triggered = false },
			lb = { x = e - half, y = corner, triggered = false },
			bl = { x = corner - half, y = e, triggered = false },
			br = { x = half - corner, y = e, triggered = false },
		},
		cancel_upward_velocity_on_snap_down = true,
		debug_draw_hotspots = false,
	}
	return setmetatable(inst, tilemap_collider)
end


function tilemap_collider:init()
	-- Intentionally an alias of the owner's position, NOT a copy!
	self.pos = self.owner.pos
end


function tilemap_collider:get_world_l()
	return self.pos.x - const.tile_half
end
function tilemap_collider:get_world_r()
	return self.pos.x + const.tile_half
end
function tilemap_collider:get_world_b()
	return self.pos.y
end
function tilemap_collider:get_world_t()
	return self.pos.y + const.tile_size
end


function tilemap_collider:get_right_hotspots()
	return self.hotspots.rb, self.hotspots.rt
end
function tilemap_collider:get_top_hotspots()
	return self.hotspots.tr, self.hotspots.tl
end
function tilemap_collider:get_left_hotspots()
	return self.hotspots.lt, self.hotspots.lb
end
function tilemap_collider:get_bottom_hotspots()
	return self.hotspots.bl, self.hotspots.br
end


function tilemap_collider:x_collision_update()
	self:check_rl()
end


function tilemap_collider:y_collision_update()
	self:check_tb()
end


function tilemap_collider:get_hotspot_world_x(hs)
	return self.pos.x + hs.x
end


function tilemap_collider:get_hotspot_world_y(hs)
	return self.pos.y + hs.y
end


function tilemap_collider:check_rl()
	local tileA, tileB
	local solidA, solidB
	local hs_world_x
	local solid_index = const.solid_index
	
	-- Check the right!
	tileA = self:check_hotspot(self.hotspots.rb)
	tileB = self:check_hotspot(self.hotspots.rt)
	
	-- TODO:
	--   Slopes will come into play here
	solidA = fget(tileA, solid_index)
	solidB = fget(tileB, solid_index)
	self.hotspots.rb.triggered = solidA
	self.hotspots.rt.triggered = solidB
	
	if solidA or solidB then
		hs_world_x = self:get_hotspot_world_x(self.hotspots.rb)
		local col_l = get_col_world_l_from_world_x(hs_world_x)
		self:snap_l(col_l)
	end
	
	-- Check the left!
	tileA = self:check_hotspot(self.hotspots.lt)
	tileB = self:check_hotspot(self.hotspots.lb)
	
	solidA = fget(tileA, solid_index)
	solidB = fget(tileB, solid_index)
	self.hotspots.lt.triggered = solidA
	self.hotspots.lb.triggered = solidB
	
	if solidA or solidB then
		hs_world_x = self:get_hotspot_world_x(self.hotspots.lt)
		local col_r = get_col_world_r_from_world_x(hs_world_x)
		self:snap_r(col_r)
	end
end


function tilemap_collider:check_tb()
	local tileA, tileB
	local solidA, solidB
	local hs_world_y
	local solid_index = const.solid_index
	
	-- Check the top!
	tileA = self:check_hotspot(self.hotspots.tr)
	tileB = self:check_hotspot(self.hotspots.tl)
	
	solidA = fget(tileA, solid_index)
	solidB = fget(tileB, solid_index)
	self.hotspots.tr.triggered = solidA
	self.hotspots.tl.triggered = solidB
	
	if solidA or solidB then
		hs_world_y = self:get_hotspot_world_y(self.hotspots.tr)
		local row_b = get_row_world_b_from_world_y(hs_world_y)
		self:snap_d(row_b)
	end
	
	-- Check the bottom!
	tileA = self:check_hotspot(self.hotspots.bl)
	tileB = self:check_hotspot(self.hotspots.br)
	
	solidA = fget(tileA, solid_index)
	solidB = fget(tileB, solid_index)
	self.hotspots.bl.triggered = solidA
	self.hotspots.br.triggered = solidB
	
	if solidA or solidB then
		hs_world_y = self:get_hotspot_world_y(self.hotspots.bl)
		local row_t = get_row_world_t_from_world_y(hs_world_y)
		self:snap_u(row_t)
	end
end


function tilemap_collider:snap_l(tile_l)
	local snap_distance = tile_l - self:get_world_r()
	self.pos.x += snap_distance
	
	local body = self.owner.body
	if (body) body:set_x(min(0, body:get_x()))
end
function tilemap_collider:snap_r(tile_r)
	local snap_distance = tile_r - self:get_world_l()
	self.pos.x += snap_distance
	
	local body = self.owner.body
	if (body) body:set_x(max(0, body:get_x()))
end
function tilemap_collider:snap_d(tile_b)
	local snap_distance = tile_b - self:get_world_t()
	self.pos.y += snap_distance
	
	if (not self.cancel_upward_velocity_on_snap_down) return
	
	local body = self.owner.body
	if (body) body:set_y(min(0, body:get_y()))
end
function tilemap_collider:snap_u(tile_t)
	local snap_distance = tile_t - self:get_world_b()
	self.pos.y += snap_distance
	
	local body = self.owner.body
	if (body) body:set_y(max(0, body:get_y()))
end


function tilemap_collider:check_hotspot(hs)
	-- get the world position of the hotspot by adding its XY offset to its owner's
	--   XY position
	local world_x = self:get_hotspot_world_x(hs)
	local world_y = self:get_hotspot_world_y(hs)
	-- return the tile at that world position
	return world_mget(world_x, world_y)
end


local function draw_hotspot(pos, hs)
	local x = pos.x + hs.x
	local y = pos.y + hs.y
	local flag = hs.triggered
	local circ_col = 2
	local dot_col = 12
	if flag then
		circ_col = 8
		dot_col = 10
	end
	
	-- Invert y for the API call
	y = current_map.height - y
	circ(x, y, 1, circ_col)
	pset(x, y, dot_col)
end


function tilemap_collider:draw_hotspots()
	for _, hs in pairs(self.hotspots) do
		draw_hotspot(self.pos, hs)
	end
end


function tilemap_collider:draw()
	if self.debug_draw_hotspots then
		self:draw_hotspots()
	end
end
