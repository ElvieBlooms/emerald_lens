-- Emerald Lens
-- Player sprites for the Gen 3 games first, and the others after, using
-- the same character folder format as Crystal Lens. Mods are sandboxed to
-- their own files, so each keeps its own copy; one folder can carry Game
-- Boy art and gen3/ art and be copied into both. -Elvie
return function(mod)
  -- looks imported as a zip from the launcher, before anything reads
  -- assets/sprites
  local ok, err = pcall(function() require("mods.emerald_lens.lookpacks").install(mod) end)
  if not ok and mod.log then mod.log:warn("look packs: %s", tostring(err)) end
  local lens = require("mods.emerald_lens.lens")
  -- HeartGold, SoulSilver, Black and White have their own file
  local okVersion, GameVersion = pcall(require, "src.core.GameVersion")
  local generation = mod.generation or (okVersion and GameVersion.generation())
  if type(generation) == "number" and generation >= 4 then
    require("mods.emerald_lens.ds").init(mod, { decodeJson = lens.decodeJson })
    return
  end
  lens.init(mod)
end
