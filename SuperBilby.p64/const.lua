--[[pod_format="raw",created="2026-12-03 01:14:41",modified="2026-12-04 23:53:46",revision=13]]
local tile_w = peek(0x550e)

const = {
	tile_size = tile_w,
	tile_half = tile_w / 2,
	
	solid_index = 0,
}
