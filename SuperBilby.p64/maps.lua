--[[pod_format="raw",created="2026-12-04 02:06:00",modified="2026-12-08 08:14:16",revision=133]]
once "const.lua"
once "utils.lua"
once "tiles.lua"
once "camera.lua"


---@class ParallaxData
---@field x number
---@field y number
---@field offset_x number
---@field offset_y number

---@class MapLayer
---@field name string
---@field bmp Userdata
---@field hidden boolean
---@field plx ParallaxData

---@class LoadedMap
---@field Name string
---@field MainLayerIndex integer
---@field Layers MapLayer[]
---@field VisibleLayers MapLayer[]
---@field Cols integer
---@field Rows integer
---@field Width integer
---@field Height integer
---@field StartCol integer
---@field StartRow integer

---@class Maps
---@field PrintOnLoad boolean
---@field Current LoadedMap
Maps = {
	PrintOnLoad = false,
	Current = {
		Name = "",
		MainLayerIndex = -1,
		Layers = {},
		VisibleLayers = {},
		Cols = -1,
		Rows = -1,
		Width = -1,
		Height = -1,
		StartCol = -1,
		StartRow = -1,
	},
}

---@class MapData
---@field path string
---@field name string
---@return MapData
MapData = {}
MapData.__index = MapData
function MapData.New(path, name)
	name = name or "UntitledMap"
	
	local inst = setmetatable({}, MapData) --[[@as MapData]]
	inst.path = path
	inst.name = name

	return inst
end


---Constructs a new MapData
---@param path string
---@param name string
---@return MapData
function Maps.New(path, name)
	local newMap = MapData.New(path, name)
	add(Maps, newMap)
	return newMap
end


local mainPrefix = "main"
local invisiblePrefix = "inv"
local objPrefix = "obj"

---Returns whether the given map layer is its map's main layer
---@param layer MapLayer
---@return boolean
local function IsMainLayer(layer)
	local prefix = layer.name:sub(1, #mainPrefix):lower()
	return prefix == mainPrefix
end

---Returns whether the given map layer should be visible in the game
---@param layer MapLayer
---@return boolean
local function IsVisibleLayer(layer)
	local prefix = layer.name:sub(1, #invisiblePrefix):lower()
	return not layer.hidden and prefix != invisiblePrefix and prefix != objPrefix
end

---Returns whether the given map layer is an object layer
---@param layer MapLayer
---@return boolean
local function IsObjLayer(layer)
	local prefix = layer.name:sub(1, #objPrefix):lower()
	return prefix == objPrefix
end


---Finds and returns the column and row indices of the current map's Start tile
---@return integer
---@return integer
local function FindStartColRow()
	for k, layer in ipairs(Maps.Current.Layers) do
		if IsObjLayer(layer) then
			local data = layer.bmp
			local cols, rows = data:width(), data:height()
			
			for row = 0, rows - 1 do
				for col = 0, cols - 1 do
					local tileId = data:get(col, row)	--[[@as integer]]
					
					if TileTypes[tileId] == "start" then
						return col, row
					end
				end
			end
		end
	end
	
	return 0, 0
end

local parallaxToken = "plx "
---Adds metadata to the given MapLayer by extracting it from the layer's name
---@param layer MapLayer
local function SetLayerMetadataFromName(layer)
	local x, y = 1, 1
	local offsetX, offsetY = 0, 0
	local startIndex, endIndex = layer.name:find(parallaxToken)
	if startIndex then
		local endStr = sub(layer.name, endIndex + 1)
		if endStr then
			local parts = split(endStr, " ", true)
			local partCount = #parts
			if partCount >= 2 then
				local p1 = parts[1]
				local p2 = parts[2]
				if type(p1) == "number" and type(p2) == "number" then
					x, y = p1, p2
				end
				
				if partCount >= 4 then
					local p3 = parts[3]
					local p4 = parts[4]
					if type(p3) == "number" and type(p4) == "number" then
						offsetX, offsetY = p3, p4
					end
				end
			end
		end
	end
	
	layer.plx = {
		x = x,
		y = y,
		offset_x = offsetX,
		offset_y = offsetY
	}
end


---Loads the given MapData so that it's the new Maps.Current
---@param mapData MapData
function Maps.Load(mapData)
	local name = mapData.name
	local path = assert(mapData.path,
		"Missing MapData path")
	assert(#path > 0,
    "Invalid MapData path")
	
	Maps.Current.Name = name
	---@type MapLayer[]
	local layers = fetch(path)
	Maps.Current.Layers = layers
	Maps.Current.VisibleLayers = {}
	---@type integer | nil
	local mainLayerIndex = nil
	for index, layer in ipairs(layers) do
		if IsVisibleLayer(layer) then
			add(Maps.Current.VisibleLayers, layer)
		end
		
		if IsMainLayer(layer) then
			assert(mainLayerIndex == nil,
				"Too many main layers! Mark exactly one as main")
			mainLayerIndex = index
		end
		
		SetLayerMetadataFromName(layer)
	end
	assert(mainLayerIndex,
		"No main layer found! Exactly one layer name must begin with 'main'")
	
	local bmp = layers[mainLayerIndex].bmp
	Maps.Current.Cols = bmp:width()   --[[@as integer]]
	Maps.Current.Rows = bmp:height()	--[[@as integer]]
	Maps.Current.Width = Const.TILE_SIZE * Maps.Current.Cols
	Maps.Current.Height = Const.TILE_SIZE * Maps.Current.Rows
	Maps.Current.MainLayerIndex = mainLayerIndex
	
	local startCol, startRow = FindStartColRow()
	Maps.Current.StartCol = startCol
	Maps.Current.StartRow = startRow
	
	if not Maps.PrintOnLoad then return end
	
	Debug.Log("Loaded map:")
	PrintTable(Maps.Current)
end


---Draws the current map's layer by the given index, even if it's invisible (if that flag is passed)
---@param layerIndex integer
---@param includeInvisible boolean?
local function DrawLayer(layerIndex, includeInvisible)
	local layers = Maps.Current.VisibleLayers
	if includeInvisible then
		layers = Maps.Current.Layers
	end
	
	local bmp = layers[layerIndex].bmp --[[@as userdata]]
	local plx = layers[layerIndex].plx
	Cam:PreDraw(plx)
	map(bmp)
end


---Draws all the current map's layers, even the invisible ones (if that flag is passed)
---@param includeInvisible boolean?
local function DrawAllLayers(includeInvisible)
	local layers = Maps.Current.VisibleLayers
	if includeInvisible then
		layers = Maps.Current.Layers
	end
	
	-- I don't wanna just call DrawLayer in this loop, because this function and that one both filter
	--   by visibility, so it would be redundant
	for i = #layers, 1, -1 do
		local bmp = layers[i].bmp	--[[@as userdata]]
		local plx = layers[i].plx
		Cam:PreDraw(plx)
		map(bmp)
	end
end


---Draws the current map's layer by the given index
---@param layerIndex integer?
function Maps.Draw(layerIndex)
	if layerIndex == nil then
		DrawAllLayers(false)
	else
		DrawLayer(layerIndex, false)
	end
end


---Draws all the current map's layers, even the invisible ones
---@param layerIndex integer?
function Maps.DrawIncludeInvisible(layerIndex)
	if layerIndex == nil then
		DrawAllLayers(true)
	else
		DrawLayer(layerIndex, true)
	end
end


---Converts world XY to the Y-down (col, row) indices of the tile that contains that point
---@param worldX number
---@param worldY number
---@return integer
---@return integer
function WorldToNativeTileIndices(worldX, worldY)
	local col = worldX // Const.TILE_SIZE
	local row = Maps.Current.Rows - 1 - worldY // Const.TILE_SIZE
	
	return col, row
end


---Converts Y-down (col, row) indices of a tile to the world coords of that tile. Measured from the
---bottom-left corner of the tile, but can optionally be further offset by (offsetX, offsetY)
---relative to that corner
---@param col integer
---@param row integer
---@param offsetX number?
---@param offsetY number?
---@return number
---@return number
function NativeTileIndicesToWorld(col, row, offsetX, offsetY)
	offsetX = offsetX or 0
	offsetY = offsetY or 0
	
	local x = col * Const.TILE_SIZE + offsetX
	local y = Maps.Current.Height - (row * Const.TILE_SIZE + offsetY)
	
	return x, y
end
-- TODO:
--   Confirm that this does, in fact, measure from the bottom left


---Gets the type index of the tile that contains the given world point. If layerIndex is given,
---then it gets the tile from that layer; otherwise, it uses the current map's main layer
---@param worldX number
---@param worldY number
---@param layerIndex integer?
---@return integer
function WorldMGet(worldX, worldY, layerIndex)
	layerIndex = layerIndex or Maps.Current.MainLayerIndex
	
	local col, row = WorldToNativeTileIndices(worldX, worldY)
	local layer = Maps.Current.Layers[layerIndex]
	
	return layer.bmp:get(col, row)
end


---Gets the world space starting (x, y) world position
---@return number
---@return number
function GetWorldStartPos()
	local col, row = Maps.Current.StartCol, Maps.Current.StartRow
	local x, y = NativeTileIndicesToWorld(col, row)
	return x + Const.TILE_HALF, y - Const.TILE_SIZE
end


---Gets the world-space X coordinate of the left edge of the given column index
---@param col integer
---@return number
function GetColWorldL(col)
	return col * Const.TILE_SIZE
end
---Gets the world-space X coordinate of the right edge of the given column index
---@param col integer
---@return number
function GetColWorldR(col)
	return (col + 1) * Const.TILE_SIZE
end
---Gets the world-space Y coordinate of the bottom edge of the given row index
---@param row integer
---@return number
function GetRowWorldB(row)
	return row * Const.TILE_SIZE
end
---Gets the world-space Y coordinate of the top edge of the given row index
---@param row integer
---@return number
function GetRowWorldT(row)
	return (row + 1) * Const.TILE_SIZE
end
---Gets the world-space X coordinate of the left edge of the column containing the given world X
---@param worldX number
---@return number
function GetColWorldLFromWorldX(worldX)
	local col = worldX // Const.TILE_SIZE
	return GetColWorldL(col)
end
---Gets the world-space X coordinate of the right edge of the column containing the given world X
---@param worldX number
---@return number
function GetColWorldRFromWorldX(worldX)
	local col = worldX // Const.TILE_SIZE
	return GetColWorldR(col)
end
---Gets the world-space Y coordinate of the top edge of the column containing the given world Y
---@param worldY number
---@return number
function GetRowWorldTFromWorldY(worldY)
	local row = worldY // Const.TILE_SIZE
	return GetRowWorldT(row)
end
---Gets the world-space Y coordinate of the bottom edge of the column containing the given world Y
---@param worldY number
---@return number
function GetRowWorldBFromWorldY(worldY)
	local row = worldY // Const.TILE_SIZE
	return GetRowWorldB(row)
end
