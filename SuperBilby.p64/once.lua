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


--[=====[
---Recursively gathers Lua file inclusion statistics
---@param path string
---@param stats { Total: integer, Excluded: integer, Included: integer, Missing: string[] }
local function ValidateDirectory(path, stats)
	for _, name in ipairs(ls(path)--[[@as table]]) do
		local fullPath = fullpath(path .. "/" .. name)

		if fstat(fullPath) == "folder" then
			ValidateDirectory(fullPath, stats)
		elseif name:sub(-4) == ".lua" then
			stats.Total += 1

			if excludedFiles[fullPath] then
				stats.Excluded += 1
			elseif includedPaths[fullPath] then
				stats.Included += 1
			else
				add(stats.Missing, fullPath)
			end
		end
	end
end


---Reports inclusion statistics and missing file inclusions 
function ValidateManifest()
	local stats = {
		Total = 0,
		Excluded = 0,
		Included = 0,
		Missing = {},
	}

	ValidateDirectory(".", stats)

	local gray   = "\27[90m"
	local green  = "\27[92m"
	local red    = "\27[91m"
	local yellow = "\27[93m"
	local dimyel = "\27[33m"
	local blue   = "\27[94m"
	local bold   = "\27[1m"
	local reset  = "\27[0m"

	printh(blue .. bold .. "------------------------------------" .. reset)
	printh(blue .. bold .. "--    VALIDATING FILE MANIFEST    --" .. reset)
	printh(blue .. bold .. "--                                --" .. reset)

	local function PrintStat(label, value, color, suffix)
		printh(
			string.format("%-24s", label)
			.. color
			.. string.format("%12s", value)
			.. (suffix or "")
			.. reset
		)
	end

	local expected = stats.Total - stats.Excluded
	local success = stats.Included == expected

	PrintStat("Total Lua files:",
		"[ " .. stats.Total .. " ]", gray)
	PrintStat("Intentional exclusions:",
		"[ " .. stats.Excluded .. " ]", gray)
	PrintStat("Inclusions:",
    "[ " .. stats.Included .. " / " .. expected .. " ]",
		success and green or red,
		success and " OK" or " FAIL")
	
	local root = fullpath(".") .. "/"
	for _, path in ipairs(stats.Missing) do
		local relative = path:sub(#root + 1)
		local dir, filename = relative:match("^(.-)([^/]+)$")

		printh(yellow .. "*** Unincluded Lua file: "
			.. dimyel .. dir .. yellow .. bold .. filename .. reset)
	end

	printh(blue .. bold .. "--                                --" .. reset)
	printh(blue .. bold .. "------------------------------------" .. reset)
end
]=====]
