Resources = {}

---List of paths to all .lua files in the project. Compiled in discovery, used in manifest validation.
---@type string[]
local allLuaPaths = {}
---Registry of all resource tables that we need to load. Populated manually alongside `resourcePaths` by calling `RegisterResourceType`. Keys are resource type sub-extensions (e.g., *prefab* in "XYZ.**prefab**.lua"); values are lists found inside `resourcePaths`. This exists for use in `FindLuaPathsInDirectory`, so that we can look up a table by sub-extension name.
---@type table<string, string[]>
local resourceBuckets = {}
---Ordered list of lists of paths to all the resources in the project. Kept in proper loading order; i.e., prefabs before scenes, etc. Populated manually alongside `resourceBuckets` by calling `RegisterResourceType`. This exists because order isn't guaranteed for that other table.
---@type string[][]
local resourcePaths = {}

---@class ManifestStats
---@field Total integer
---@field Excluded integer
---@field Included integer
---@field RedundantInclusions string[]
---@field Missing string[]
---@field MissingTypes string[]
local stats = {
  Total = 0,
  Excluded = 0,
  Included = 0,
  RedundantInclusions = {},
  Missing = {},
  MissingTypes = {},
}


---Registers a resource type with the project's resource registry.
---@param runtimeAccessTableName string
---@param subExtension string
function RegisterResourceType(runtimeAccessTableName, subExtension)
  assert(resourceBuckets[subExtension] == nil,
    "Duplicate registration of resource type '" .. subExtension .. "'")

  ---This is the array that all paths of this type will go into. It can be accessed through the resource types table via sub-extension key (e.g. `resourceBuckets["prefab"]`), but it will also be pushed into the resource paths list, thereby guaranteeing that that list is loaded in the order in which this function is called. For example, if we call `RegisterResourceType("prefab")` and then `RegisterResourceType("scene")`, then all prefabs will load before any scenes.
  ---@type string[]
  local pathArray = {}
  resourceBuckets[subExtension] = pathArray
  add(resourcePaths, pathArray)

  Resources[runtimeAccessTableName] = {}
end


---Recursively discovers any .lua files in the given folder and its descendants. Should be called exactly once at startup.
---@param path string
local function FindLuaPathsInDirectory(path)
  for _, name in ipairs(ls(path) --[[@as table]]) do
    local fullPath = fullpath(path .. "/" .. name)

    if fstat(fullPath) == "folder" then
      FindLuaPathsInDirectory(fullPath)
    else
      local nameSplit = split(name, ".")
      
      if nameSplit[#nameSplit] == "lua" then
        add(allLuaPaths, fullPath)
        stats.Total += 1
        
        if not IsExcluded(fullPath) and #nameSplit > 2 then
          local subExtension = nameSplit[#nameSplit - 1]
          local bucket = resourceBuckets[subExtension]

          if bucket then
            add(bucket, fullPath)
          else
            add(stats.MissingTypes, subExtension)
            -- When I write the validation logic, report on undefined resource sub-extensions
          end
        end
      end
    end
  end
end


---Discovers all .lua files in the project and catalogs them
local function FindAllLuaPaths()
	FindLuaPathsInDirectory(".")
end


---Walks the resource lists in proper inclusion order. Within each list, includes all its paths.
local function IncludeResources()
  for _, pathList in ipairs(resourcePaths) do
    for _, path in ipairs(pathList) do
      if IsIncluded(path) then
        add(stats.RedundantInclusions, path)
      end

      once(path)
    end
  end
end


---Reports statistics on file inclusion
local function ValidateManifest()
  for _, path in ipairs(allLuaPaths) do
    if IsExcluded(path) then
      stats.Excluded += 1
    elseif IsIncluded(path) then
      stats.Included += 1
    else
      add(stats.Missing, path)
    end
  end

	printh(Ansi.Blue .. Ansi.B .. "------------------------------------" .. Ansi.Reset)
	printh(Ansi.Blue .. Ansi.B .. "--    VALIDATING FILE MANIFEST    --" .. Ansi.Reset)
	printh(Ansi.Blue .. Ansi.B .. "--                                --" .. Ansi.Reset)

	local function PrintStat(label, value, color, suffix)
		printh(
			string.format("%-24s", label)
			.. color
			.. string.format("%12s", value)
			.. (suffix or "")
			.. Ansi.Reset
		)
	end

	local expected = stats.Total - stats.Excluded
	local success = stats.Included == expected

  PrintStat("Total Lua files:",
    "[ " .. stats.Total .. " ]", Ansi.White)
  PrintStat("Intentional exclusions:",
    "[ " .. stats.Excluded .. " ]", Ansi.White)
  PrintStat("Inclusions:",
    "[ " .. stats.Included .. " / " .. expected .. " ]",
    Ansi.B .. (success and Ansi.Rgb(20, 180, 100) or Ansi.Rgb(250, 10, 30)),
    Ansi.B .. (success and " OK" or " FAIL"))

	local root = fullpath(".") .. "/"

	for _, path in ipairs(stats.Missing) do
		local relative = path:sub(#root + 1)
		local dir, filename = relative:match("^(.-)([^/]+)$")

		printh(Ansi.Yellow .. "*** Unincluded Lua file: "
			.. Ansi.DYellow .. dir .. Ansi.Yellow .. Ansi.B .. filename .. Ansi.Reset)
  end

  for _, path in ipairs(stats.RedundantInclusions) do
    local relative = path:sub(#root + 1)
    local dir, filename = relative:match("^(.-)([^/]+)$")

		printh(Ansi.Yellow .. "*** Redundantly included resource file: "
			.. Ansi.DYellow .. dir .. Ansi.Yellow .. Ansi.B .. filename .. Ansi.Reset)
  end

  for _, subExtension in ipairs(stats.MissingTypes) do
    printh(Ansi.Yellow .. "*** Undeclared resource type: "
      .. Ansi.B .. "." .. subExtension .. Ansi.Reset)
  end

	printh(Ansi.Blue .. Ansi.B .. "--                                --" .. Ansi.Reset)
	printh(Ansi.Blue .. Ansi.B .. "------------------------------------" .. Ansi.Reset)
end


function FinalizeManifest()
  FindAllLuaPaths()
  IncludeResources()

  if not DEBUG then return end
  
  ValidateManifest()
end


--[[
	local stats = {
		Total = 0,
		Excluded = 0,
		Included = 0,
		Missing = {},
	}

      local fileNameParts = split(name, ".")
      
      if fileNameParts[#fileNameParts] == "lua" then
        stats.Total += 1
        
        local isResource = false
        for _, subExtension in ipairs(resourceSubExtensions) do
          if fileNameParts[#fileNameParts - 1] == subExtension then
            once(fullPath)
            stats[subExtension] = (stats[subExtension] or 0) + 1
            stats.Included += 1
            isResource = true
          end
        end

        if isResource then break end
        
        if excludedFiles[fullPath] then
          stats.Excluded += 1
        elseif includedFiles[fullPath] then
          stats.Included += 1
        else
          add(stats.Missing, fullPath)
        end
      end


]]


--[[

Useful API Stuff

ls(path?: string): string[] | nil
-- Returns the names only of immediate directory entries (not full paths). Defaults to current working directory, but a path can be specified

fstat(path: string): ("file" | "folder")?, number?, string?
-- Folder stats. Returns entry type, size, and filesystem origin (whatever that means)

fullpath(path: string): string | nil
-- Resolves a path to its canonical absolute form. Doesn't require that the file actually exist

add(tbl: table, val: any, index?: integer): who knows
Apparently equivalent to table.append. Appends an element to an array-style table, or if given an index, inserts it there. Return value not useful for my purposes here

See secs. 10.7 and 10.9 for more details:
https://www.lexaloffle.com/dl/docs/picotron_manual.html

]]
