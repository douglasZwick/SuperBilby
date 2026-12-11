--[[pod_format="raw",created="2026-12-03 01:12:01",modified="2026-12-04 16:44:42",revision=0]]local current = {}

---Includes the given filename if it hasn't already been included
---@param filename string
function once(filename)
	local path = fullpath(filename)
	
	if not current[path] then
		current[path] = true
		include(path)
	end
end
