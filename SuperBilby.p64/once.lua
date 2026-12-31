--[[
--
-- Thanks to ChatGPT for most of the contents of this file
--
--]]


---@type table<string, boolean>
local includedPaths = {}
---@type table<string, boolean>
local excludedPaths = {}

---Includes the given filename if it hasn't already been included
---@param path string
function once(path)
	path = fullpath(path)
	
	if not includedPaths[path] then
		includedPaths[path] = true
		include(path)
	end
end


---Returns whether the given file path has been included via `once`
---@param path string
---@return boolean
function IsIncluded(path)
	return includedPaths[fullpath(path)] == true
end


---Adds the file to the exclusions list. This means it won't count as a "missing inclusion", but also it will prevent a resource file from being included automatically.
---@param path string
function exclude(path)
	excludedPaths[fullpath(path)] = true
end


---Returns whether the given file path has been excluded via `exclude`
---@param path string
---@return boolean
function IsExcluded(path)
	return excludedPaths[fullpath(path)] == true
end
