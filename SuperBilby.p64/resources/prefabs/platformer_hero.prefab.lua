Prefabs.PlatformerHero = {
  Name = "PrefabHero",
  Aabb = {
    T = Const.TILE_SIZE,
    B = 0,
  },
  Components = {
    { Class = Body },
    { Class = TilemapCollider },
    {
      Class = Mover,
      Properties = {
        AirJumpNumberAllowed = 2,
      }
    },
    { Class = Health },
    { Class = Facer },
    { Class = PlayerController },
    {
      Class = CameraTarget,
      Properties = {
        TrackOwnerOnUpdate = false,
      }
    },
    { Class = CameraController },
    {
      Class = Sprite,
      Properties = {
        Offset = {
          x = -Const.TILE_HALF,
          y = Const.TILE_SIZE,
        },
        TileIndex = 1,
      }
    },
    {
      Class = Eyes,
      Properties = {
        Offset = {
          x = -Const.TILE_HALF,
          y = Const.TILE_SIZE,
        },
        DefaultFrameIndex = 2,
        BlinkingFrameIndex = 3,
        DeadFrameIndex = 4,
      }
    },
  },
}