--[[pod_format="raw",created="2026-12-04 02:06:00",modified="2026-12-08 08:14:16",revision=133]]
once "const.lua"
once "utils.lua"
once "tiles.lua"
once "camera.lua"


maps = {
	print_on_load = false,
}

map_data = {}
map_data.__index = map_data
function map_data.new(path, name)
	name = name or "untitled_map"
	
	local inst = {
		path = path,
		name = name,
	}
	return setmetatable(inst, map_data)
end


function maps.new(...)
	local new_map = map_data.new(...)
	table.insert(maps, new_map)
	return new_map
end


maps.current = {
	name = "",
	main_layer_index = -1,
	layers = {},
	visible_layers = {},
	cols = -1,
	rows = -1,
	width = -1,
	height = -1,
	start_col = -1,
	start_row = -1,
}


local main_prefix = "main"
local invisible_prefix = "inv"
local obj_prefix = "obj"

local function is_main_layer(layer)
	local prefix = layer.name:sub(1, #main_prefix):lower()
	return prefix == main_prefix
end

local function is_visible_layer(layer)
	local prefix = layer.name:sub(1, #invisible_prefix):lower()
	return prefix != invisible_prefix and prefix != obj_prefix
end

local function is_obj_layer(layer)
	local prefix = layer.name:sub(1, #obj_prefix):lower()
	return prefix == obj_prefix
end


local function find_start_col_row()
	for k, layer in ipairs(maps.current.layers) do
		if is_obj_layer(layer) then
			local data = layer.bmp
			local cols, rows = data:width(), data:height()
			
			for row = 0, rows - 1 do
				for col = 0, cols - 1 do
					local tile_id = data:get(col, row)
					
					if tile_types[tile_id] == "start" then
						return col, row
					end
				end
			end
		end
	end
	
	return 0, 0
end

local parallax_token = "plx "
local function set_layer_metadata_from_name(layer)
	local plx_x, plx_y = 1, 1
	local plx_offset_x, plx_offset_y = 0, 0
	local start_i, end_i = layer.name:find(parallax_token)
	if start_i then
		local end_str = sub(layer.name, end_i + 1)
		if end_str then
			local parts = split(end_str, " ", true)
			local part_count = #parts
			if part_count >= 2 then
				local p1 = parts[1]
				local p2 = parts[2]
				if type(p1) == "number" and type(p2) == "number" then
					plx_x, plx_y = p1, p2
				end
				
				if part_count >= 4 then
					local p3 = parts[3]
					local p4 = parts[4]
					if type(p3) == "number" and type(p4) == "number" then
						plx_offset_x, plx_offset_y = p3, p4
					end
				end
			end
		end
	end
	
	layer.plx = {
		x = plx_x, y = plx_y,
		offset_x = plx_offset_x, offset_y = plx_offset_y
	}
end


function maps.load(map_data)
	local name = map_data.name
	local path = assert(map_data.path,
		"Missing required parameter")
	
	maps.current.name = name
	local ud = fetch(path)
	maps.current.layers = ud
	maps.current.visible_layers = {}
	local main_layer_index = nil
	for index, layer in ipairs(ud) do
		if is_visible_layer(layer) then
			table.insert(maps.current.visible_layers, layer)
		end
		
		if is_main_layer(layer) then
			assert(main_layer_index == nil,
				"Too many main layers! Mark exactly one as main")
			main_layer_index = index
		end
		
		set_layer_metadata_from_name(layer)
	end
	assert(main_layer_index,
		"No main layer found! Exactly one layer name must begin with 'main'")
	
	local bmp = ud[main_layer_index].bmp
	maps.current.cols = bmp:width()
	maps.current.rows = bmp:height()
	maps.current.width = const.tile_size * maps.current.cols
	maps.current.height = const.tile_size * maps.current.rows
	maps.current.main_layer_index = main_layer_index
	
	local start_col, start_row = find_start_col_row()
	maps.current.start_col = start_col
	maps.current.start_row = start_row
	
	if (not maps.print_on_load) return
	
	dbug.log("Loaded map:")
	print_table(maps.current)
end


local function draw_layer(layer_index, include_invisible)
	local layers = maps.current.visible_layers
	if include_invisible then
		layers = maps.current.layers
	end
		
	map(layers[layer_index].bmp)
end


local function draw_all_layers(include_invisible)
	local layers = maps.current.visible_layers
	if include_invisible then
		layers = maps.current.layers
	end
	
	for i = #layers, 1, -1 do
		local bmp = layers[i].bmp
		local plx = layers[i].plx
		cam:pre_draw(plx)
		map(bmp)
	end
end


function maps.draw(layer_index)
	if layer_index == nil then
		draw_all_layers(false)
	else
		draw_layer(layer_index, false)
	end
end


function maps.draw_include_invisible(layer_index)
	if layer_index == nil then
		draw_all_layers(true)
	else
		draw_layer(layer_index, true)
	end
end


function world_to_native_tile_indices(world_x, world_y)
	local col = world_x // const.tile_size
	local row = maps.current.rows - 1 - world_y // const.tile_size
	
	return col, row
end

function native_tile_indices_to_world(col, row, offset_x, offset_y)
	offset_x = offset_x or 0
	offset_y = offset_y or 0
	
	local x = col * const.tile_size + offset_x
	local y = maps.current.height - (row * const.tile_size + offset_y)
	
	return x, y
end


function world_mget(world_x, world_y, layer_index)
	layer_index = layer_index or maps.current.main_layer_index
	
	local col, row = world_to_native_tile_indices(world_x, world_y)
	local layer = maps.current.layers[layer_index]
	
	return layer.bmp:get(col, row)
end


function get_world_start_pos()
	local col, row = maps.current.start_col, maps.current.start_row
	local x, y = native_tile_indices_to_world(col, row)
	return x + const.tile_half, y - const.tile_size
end


function get_col_world_l(col)
	return col * const.tile_size
end
function get_col_world_r(col)
	return (col + 1) * const.tile_size
end
function get_row_world_b(row)
	return row * const.tile_size
end
function get_row_world_t(row)
	return (row + 1) * const.tile_size
end
function get_col_world_l_from_world_x(world_x)
	local col = world_x // const.tile_size
	return get_col_world_l(col)
end
function get_col_world_r_from_world_x(world_x)
	local col = world_x // const.tile_size
	return get_col_world_r(col)
end
function get_row_world_t_from_world_y(world_y)
	local row = world_y // const.tile_size
	return get_row_world_t(row)
end
function get_row_world_b_from_world_y(world_y)
	local row = world_y // const.tile_size
	return get_row_world_b(row)
end
