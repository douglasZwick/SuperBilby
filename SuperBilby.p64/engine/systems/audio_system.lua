---@class AudioSystem : System
AudioSystem = {
  Sfx = {
    Jump = { 0 },
    AirJump = { 1 },
    Land = { 2 },
    Star = { 3, 4 },
  },
}


---Plays a sound effect via the given SfxTable. Multi-channel sounds will have all their channels
---queued up to play at the same time, so it's on you to make sure they have any proper initial
---padding they may need!
---@param sfxTable SfxTable
function AudioSystem:PlaySfx(sfxTable)
  for i = 1, #sfxTable do
    sfx(sfxTable[i])
  end
end
