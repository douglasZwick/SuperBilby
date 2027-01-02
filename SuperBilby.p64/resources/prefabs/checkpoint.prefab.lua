Resources.Prefabs.Checkpoint = {
  Name = "Checkpoint",
  PlacementOffset = {
    y = -Const.TILE_HALF,
  },
  Aabb = {
    T = Const.TILE_SIZE,
    B = 0,
  },
  Components = {
    { Class = AabbCollider },
    { Class = Checkpoint },
    {
      Class = Sprite,
      Properties = {
        Offset = {
          x = -Const.TILE_HALF,
          y = Const.TILE_SIZE,
        },
        Priority = -10,
        TileIndex = 61,
      }
    },
  },
}
