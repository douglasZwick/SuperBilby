---@type string[]
TileTypes = {}
TileTypes[13] = "Start"
TileTypes[14] = "YellowStar"
TileTypes[22] = "RedStar"
TileTypes[30] = "BlueStar"


---@type table<string, Prefab>
TilePrefabs = {}


---Adds a given prefab to the TilePrefabs table by the given name
---@param name string
---@param prefab Prefab
function RegisterTilePrefab(name, prefab)
  assert(TilePrefabs[name] == nil, "Duplicate registry of a prefab named " .. name)
  TilePrefabs[name] = prefab
end
