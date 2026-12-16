local tileW = peek(0x550e)	--[[@as integer]]

Const = {
	TILE_SIZE = tileW,
	TILE_HALF = tileW // 2,
	
	SOLID_INDEX = 0,

	INPUT_SIZE = 16,
	PALETTE_SIZE = 64,
	PALETTE_HALF = 32,
}
