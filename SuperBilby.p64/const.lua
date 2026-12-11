--[[pod_format="raw",created="2026-12-03 01:14:41",modified="2026-12-04 23:53:46",revision=13]]
local tileW = peek(0x550e)	--[[@as integer]]

Const = {
	TILE_SIZE = tileW,
	TILE_HALF = tileW // 2,
	
	SOLID_INDEX = 0,
}
