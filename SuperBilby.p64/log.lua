Debug = {
	EnableLogging = true,
	IncludeFrameNumber = false,
	IncludeTrace = true,
	PrintToScreen = false,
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
	message = tostring(message)
	
	stackDepth = (stackDepth or 0) + 2
	colorIndex = colorIndex or 7 -- white
	
	if Debug.IncludeFrameNumber then
		message = ("%8d | %s"):format(Engine.FrameCount, message)
	end
	
	if Debug.IncludeTrace then
		local info = debug.getinfo(stackDepth)
		local fnStr = info.name or "?"
		local k, v = debug.getlocal(stackDepth, 1)
		
		if k == "self" and type(v) == "table" and v.Name then
			fnStr = v.Name .. ":" .. fnStr
		end
		
		message = ("%40s"):format(fnStr) .. " | " .. message
	end
	
	if Debug.PrintToScreen then
		camera()
		-- Pass nil for x and y to preserve default placement
		print(message, nil, nil, colorIndex)
	end
	if Debug.PrintToLogFile then
		local path = Debug.LogFilePath
		store(path, (fetch(path) or "") .. message .. "\n")
	end
	if Debug.PrintToConsole then
		printh(message)
	end
end
