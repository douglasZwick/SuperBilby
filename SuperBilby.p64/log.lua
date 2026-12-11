--[[pod_format="raw",created="2026-12-05 18:41:56",modified="2026-12-08 08:16:01",revision=55]]
Debug = {
	EnableLogging = true,
	IncludeFrameNumber = false,
	IncludeTrace = true,
	PrintToScreen = true,
	PrintToLogFile = false,
	PrintToConsole = true,
	LogFilePath = "/desktop/debug.txt"
}

if Debug.PrintToLogFile then
	store(Debug.LogFilePath, "")
end


---Logs the given message
---@param message any
---@param stackDepth integer?
---@param colorIndex integer?
function Debug.Log(message, stackDepth, colorIndex)
	if not Debug.EnableLogging then return end
	
	stackDepth = (stackDepth or 0) + 2
	colorIndex = colorIndex or 7 -- white
	
	if Debug.IncludeFrameNumber then
		message = ("%8d | %s"):format(main.frame, message)
	end
	
	camera()
	if Debug.IncludeTrace then
		local info = debug.getinfo(stackDepth)
		local fnStr = info.name or "?"
		local k, v = debug.getlocal(stackDepth, 1)
		
		if k == "self" and type(v) == "table" and v.name then
			fnStr = v.name .. ":" .. fnStr
		end
		
		message = fnStr .. " | " .. message
	end
	
	if Debug.PrintToScreen then
		-- Pass nil for x and y to preserve default placement
		print(message, nil, nil, colorIndex)
	end
	if Debug.PrintToLogFile then
		local path = Debug.LogFilePath
		store(path, (fetch(path) or "") .. message .. "\n")
	end
	if Debug.PrintToConsole then
		-- I don't think there's a way to specify a color for printh to use :\
		printh(message)
	end
end
