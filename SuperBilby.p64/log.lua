--[[pod_format="raw",created="2026-12-05 18:41:56",modified="2026-12-08 08:16:01",revision=55]]
dbug = {
	enable_logging = true,
	include_frame_number = false,
	include_trace = true,
	print_to_screen = true,
	print_to_log_file = false,
	print_to_console = true,
	log_file_path = "/desktop/debug.txt"
}

if dbug.print_to_log_file then
	store (dbug.log_file_path, "")
end


function dbug.log(message, depth, color_index)
	if (not dbug.enable_logging) return
	
	depth = (depth or 0) + 2
	color_index = color_index or 7 -- white
	
	if dbug.include_frame_number then
		message = ("%8d | %s"):format(main.frame, message)
	end
	
	camera()
	if dbug.include_trace then
		local info = debug.getinfo(depth)
		local fn_str = info.name or "?"
		local k, v = debug.getlocal(depth, 1)
		
		if k == "self" and type(v) == "table" and v.name then
			fn_str = v.name .. ":" .. fn_str
		end
		
		message = fn_str .. " | " .. message
	end
	
	if dbug.print_to_screen then
		-- Pass nil for x and y to preserve default placement
		print(message, nil, nil, color_index)
	end
	if dbug.print_to_log_file then
		local path = dbug.log_file_path
		store(path, (fetch(path) or "") .. message .. "\n")
	end
	if dbug.print_to_console then
		-- I don't think there's a way to specify a color for printh to use :\
		printh(message)
	end
end
