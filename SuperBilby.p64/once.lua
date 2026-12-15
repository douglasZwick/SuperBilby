local current = {}

---Includes the given filename if it hasn't already been included
---@param filename string
function once(filename)
	local path = fullpath(filename)
	
	if not current[path] then
		current[path] = true
		include(path)
	end
end
