Resources.Prefabs.PlatformerHero = {
  Name = "PlatformerHero",
  PlacementOffset = {
    y = -Const.TILE_HALF,
  },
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
    {
      Class = AabbCollider,
      Properties = {
        Padding = {
          R = -1,
          T = -1,
          L = -1,
          B = -1,
        },
        Dynamic = true,
      }
    },
    { Class = Collector },
    { Class = CoinCollector },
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
    {
      Class = HudSprite,
      Properties = {
        Offset = {
          x = 16,
          y = 256,
        },
        TileIndex = 14,
      }
    },
    {
      Class = TextRenderer,
      Properties = {
        Text = "0",
      }
    },
    {
      Class = HudText,
      Properties = {
        Offset = {
          x = 32,
          y = 256,
        },
      }
    },
    { Class = CheckpointResponder },
  },
}
