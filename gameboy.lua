-- Game Boy looks
-- A folder copied from Crystal Lens, with no gen3/ art for the running
-- game family, still works here: its art is fitted into the Gen 3 sizes
-- when the game asks for it. Nothing is written to disk, so the folder
-- stays exactly as Crystal Lens reads it. -Elvie
--
-- Such a folder's base is the folder itself (assets/sprites/<key>/),
-- where a Gen 3 look's is <key>/gen3/<family>/, which is how a base is
-- told apart. lens.lua registers each one with its meta.json. -Elvie
--
-- Overworld: the folder's own overworldWalk.png / overworldBike.png
-- (Crystal Lens's files), or with "romOverworld" in meta.json ("red",
-- "blue", "gold", "kris" or "silver"), that trainer's sprites from the
-- player's own installed Gen 1 or Gen 2 game, through mod.datasets (the
-- game's own sprite records and, for Gen 2, its overworld colours).
-- Nintendo's art is never shipped. -Elvie
--
-- Surfing: the Game Boy games show only the Pokémon (Gen 1's Seel, Gen
-- 2's Lapras), so with romOverworld that's surf.png, and the Gen 3 surf
-- blob under it is left out. R/S/E diving (underwater.png) uses the same
-- Pokémon, except Gold, Kris and Silver dive on Gen 1's Seel. A folder's own
-- overworldSurf.png (16x96, like overworldWalk.png; Emerald Lens only)
-- wins over the game's, for surfing and diving. -Elvie
--
-- Fishing: Crystal Lens's overworldFishFront/Back/Side.png (16x8, the
-- pose under the standing frame's top half) win over the game's, facing
-- by facing, and overworldFishRod.png (8x16: the rod tile for down and
-- up, then the one for left, drawn as Gen 1's, or as Gen 2's with
-- "fishRod": "gen2" in meta.json; Emerald Lens only) over the game's
-- rod. -Elvie
--
-- Field moves: overworldFieldMove.png (16 wide, one to four 16x16 poses
-- facing down, one under the next; Emerald Lens only) makes
-- fieldMove.png. The move plays the standing frame facing down, then the
-- poses in order, holding the last; FR/LG's VS Seeker raises the first
-- and the last, then swaps between them while it scans.
--
-- Full colour: every overworld file above can also come as a Color
-- version (overworldWalkColor.png and so on, Emerald Lens only), used as
-- it's drawn, with no shades or overworldColors, the way frontColor.png
-- is for the front pic. Crystal Lens keeps reading the grey ones.
--
-- Throw: backThrow.png (64x320, Emerald Lens only) is a full Gen 3 back
-- pic for the Gen 3 games: standing, then four throw frames, FR/LG's
-- order. R/S/E plays three of them. backColor.png stays the Game Boy
-- games' back pic.
--
-- File names: Crystal Lens's newer meta.json names each file instead,
-- as { "dmg": grey, "fullColor": colour } under frontSprite, backSprite,
-- player (the walk), bike, fishFront, fishBack, fishSide, card (the
-- trainer card) and rivalEarly/Late/Champion. A plain name counts as dmg.
-- Emerald Lens also reads surf, fieldMove, fishRod and backThrow the same
-- way. A name meta.json doesn't give,
-- or that isn't in the folder, is looked for under the fixed name above,
-- so older folders work as they are.
-- --------------------------------------------------

local gameboy = {}

local unpack = table.unpack or unpack

-- Battle pics: the Gen 3 file each one makes, and the Crystal Lens files
-- it's made from, colour first (the Gen 3 games are always in colour). -Elvie
local SOURCES = {
  ["front.png"] = { "frontColor.png", "front.png" },
  ["back.png"] = { "backColor.png", "back.png" },
  ["intro.png"] = { "frontColor.png", "front.png" },
}
local SIZE = {
  ["front.png"] = { 64, 64 },
  ["back.png"] = { 64, 64 },
  ["intro.png"] = { 64, 96 },
}
-- Back pic frames per family: FR/LG idle + 4 throw, R/S/E 3 throw + idle.
-- Game Boy backs have no throw, so every frame is the same pic. -Elvie
local BACK_FRAMES = { frlg = 5, rse = 4 }

-- Overworld sheets, from 16x16 frames in the Game Boy order: stand down,
-- up, left, then step down, up, left. -Elvie
local OW_FILES = {
  ["walk.png"] = "overworldWalk.png",
  ["bike.png"] = "overworldBike.png",
}
-- A folder's own file for each kind of Game Boy sheet -Elvie
local OWN_OF = { walk = "overworldWalk.png", bike = "overworldBike.png",
  surf = "overworldSurf.png", dive = "overworldSurf.png" }
local OWN_FISH = { down = "overworldFishFront.png", up = "overworldFishBack.png", left = "overworldFishSide.png" }
local OWN_FIELD_MOVE = "overworldFieldMove.png"
-- fieldMove.png per family: frame size, then each frame as the walk's
-- standing frame facing down ("stand") or a pose of the file, counted
-- from 1 (past the last one, the last; "last" is always the last). R/S/E's
-- move is frames 0-4; FR/LG adds the VS Seeker in 5-8, which plays 0, 1,
-- 5, 6, then 7 and 8 back and forth (ow_sprites.lua VS_SEEKER_SEQ,
-- object_event_anims.h:642).
local FIELD_MOVE = {
  frlg = { 16, { "stand", 1, 2, 3, 4, 1, "last", "last", 1 } },
  rse = { 32, { "stand", 1, 2, 3, 4 } },
}
local OWN_ROD = "overworldFishRod.png"
-- Each trainer's sprites: per kind, { games, sprite id, colours for a
-- game with none } in order; the first installed game is used. -Elvie
-- pokered/data/sprites/sprites.asm, pokecrystal/data/sprites/sprites.asm
-- and player_sprites.asm
local GEN1, GEN2 = { "red", "blue", "yellow" }, { "gold", "silver", "crystal" }
local ROM = {
  red  = { walk = { { GEN1, "SPRITE_RED", "red" } }, bike = { { GEN1, "SPRITE_RED_BIKE", "red" } },
           surf = { { GEN1, "SPRITE_SEEL", "blue" } } },
  -- the rival in Gen 1, the Viridian Gym Leader in Gen 2; no bike -Elvie
  blue = { walk = { { GEN1, "SPRITE_BLUE", "red" }, { GEN2, "SPRITE_BLUE", "red" } },
           surf = { { GEN1, "SPRITE_SEEL", "blue" } } },
  -- surf on Lapras, dive on Gen 1's Seel (Lapras without a Gen 1 game) -Elvie
  gold = { walk = { { GEN2, "SPRITE_CHRIS", "red" } }, bike = { { GEN2, "SPRITE_CHRIS_BIKE", "red" } },
           surf = { { GEN2, "SPRITE_SURF", "blue" } },
           dive = { { GEN1, "SPRITE_SEEL", "blue" }, { GEN2, "SPRITE_SURF", "blue" } } },
  -- the bike half a look without a bike sprite borrows (see bikeFrames):
  -- Kris's for a girl, Chris's otherwise, Red's without Gold/Silver/Crystal
  bikegirl = { bike = { { { "crystal" }, "SPRITE_KRIS_BIKE", "blue" }, { GEN2, "SPRITE_CHRIS_BIKE", "red" },
    { GEN1, "SPRITE_RED_BIKE", "red" } } },
  bikeboy = { bike = { { GEN2, "SPRITE_CHRIS_BIKE", "red" }, { GEN1, "SPRITE_RED_BIKE", "red" } } },
  kris = { walk = { { { "crystal" }, "SPRITE_KRIS", "blue" } }, bike = { { { "crystal" }, "SPRITE_KRIS_BIKE", "blue" } },
           surf = { { GEN2, "SPRITE_SURF", "blue" } },
           dive = { { GEN1, "SPRITE_SEEL", "blue" }, { GEN2, "SPRITE_SURF", "blue" } } },
  -- the Gold/Silver/Crystal rival; no bike, so he borrows Chris's like
  -- the GBC looks, and surfs and dives like Gold
  silver = { walk = { { GEN2, "SPRITE_RIVAL", "red" } },
           surf = { { GEN2, "SPRITE_SURF", "blue" } },
           dive = { { GEN1, "SPRITE_SEEL", "blue" }, { GEN2, "SPRITE_SURF", "blue" } } },
}
-- The sprite kind each mount file reads: diving has its own where a
-- trainer lists one, else it's the surf Pokémon. -Elvie
local function mountKind(which, file)
  if file == "underwater.png" and ROM[which] and ROM[which].dive then return "dive" end
  return "surf"
end
-- Gen 2 sprites come with the game's own colours. Gen 1's are grey, so
-- they get Gen 2's: pokecrystal/gfx/overworld/npc_sprites.pal, day,
-- PAL_OW_RED and PAL_OW_BLUE, as the engine draws them (the same values
-- Facets uses). Shade 0 is see-through. -Elvie
local PALETTES = {
  red  = { { 222, 255, 222 }, { 255, 156, 82 }, { 255, 58, 8 }, { 0, 0, 0 } },
  blue = { { 222, 255, 222 }, { 255, 156, 82 }, { 82, 74, 255 }, { 0, 0, 0 } },
}
-- Crystal Lens's own overworld colours, for a folder's overworld files. -Elvie
local CRYSTAL_COLORS = { { 255, 255, 255 }, { 255, 173, 99 }, { 1, 99, 198 }, { 0, 0, 0 } }
-- A file's full-colour version: overworldWalk.png -> overworldWalkColor.png
local function colourName(rel) return (rel:gsub("%.png$", "Color.png")) end
-- backThrow.png's frames for each family's back.png: FR/LG standing then
-- the throw, R/S/E three throw frames then standing
local THROW = "backThrow.png"
local THROW_FRAMES = { frlg = { 0, 1, 2, 3, 4 }, rse = { 1, 2, 4, 0 } }

-- Each Gen 3 frame: { Game Boy frame, mirrored, step }. Steps sit a row
-- lower than standing, like the game's own. Down and up step between a
-- walk frame and its mirror. Gen 3 plays stand, step, stand, step, so
-- both left steps are the walk frame; a stand frame there skips a step.
-- Right is left, mirrored by the game. -Elvie
local S, U, L, SD, SU, SL = 0, 1, 2, 3, 4, 5
local WALK = { { S }, { U }, { L }, { SD, false, true }, { SD, true, true }, { SU, false, true },
  { SU, true, true }, { SL, false, true }, { SL, false, true } }
local LAYOUT = {
  -- FR/LG: walk, then running by facing (stand, step, step), then 2 more -Elvie
  frlg = { 20, { { S }, { SD, false, true }, { SD, true, true }, { U }, { SU, false, true }, { SU, true, true },
    { L }, { SL, false, true }, { SL, false, true }, { S }, { SD, false, true } } },
  -- R/S/E: walk, then running in the walk order -Elvie
  rse = { 18, WALK },
}
local STAND_ROW, BIKE_ROW = 30, 31 -- the game's feet rows (pack_gen3 GAME_FEET) -Elvie
-- Surf and underwater: 0-8 like walking, FR/LG and R/S/E surf's 9-11 one
-- per facing. The Pokémon fills the tile the player stands on: the
-- bottom 16 rows, centred. Surf blob sizes, to leave it out. -Elvie
local MOUNT = { ["surf.png"] = { frlg = { 16, 12 }, rse = { 32, 12 } }, ["underwater.png"] = { rse = { 32, 9 } } }
local MOUNT_EXTRA = { { S }, { U }, { L } }
local BLOB = { frlg = 6, rse = 3 }

local registered = {} -- [base] = meta -Elvie

-- Each fixed file name's meta.json key and colour mode
local META_KEYS = {
  ["front.png"] = { "frontSprite", "dmg" }, ["frontColor.png"] = { "frontSprite", "fullColor" },
  ["back.png"] = { "backSprite", "dmg" }, ["backColor.png"] = { "backSprite", "fullColor" },
  ["overworldWalk.png"] = { "player", "dmg" }, ["overworldWalkColor.png"] = { "player", "fullColor" },
  ["overworldBike.png"] = { "bike", "dmg" }, ["overworldBikeColor.png"] = { "bike", "fullColor" },
  ["overworldFishFront.png"] = { "fishFront", "dmg" }, ["overworldFishFrontColor.png"] = { "fishFront", "fullColor" },
  ["overworldFishBack.png"] = { "fishBack", "dmg" }, ["overworldFishBackColor.png"] = { "fishBack", "fullColor" },
  ["overworldFishSide.png"] = { "fishSide", "dmg" }, ["overworldFishSideColor.png"] = { "fishSide", "fullColor" },
  ["overworldSurf.png"] = { "surf", "dmg" }, ["overworldSurfColor.png"] = { "surf", "fullColor" },
  ["overworldFieldMove.png"] = { "fieldMove", "dmg" }, ["overworldFieldMoveColor.png"] = { "fieldMove", "fullColor" },
  ["overworldFishRod.png"] = { "fishRod", "dmg" }, ["overworldFishRodColor.png"] = { "fishRod", "fullColor" },
  ["trainerCard.png"] = { "card", "dmg" }, ["trainerCardColor.png"] = { "card", "fullColor" },
  ["rivalEarly.png"] = { "rivalEarly", "dmg" }, ["rivalEarlyColor.png"] = { "rivalEarly", "fullColor" },
  ["rivalLate.png"] = { "rivalLate", "dmg" }, ["rivalLateColor.png"] = { "rivalLate", "fullColor" },
  ["rivalChampion.png"] = { "rivalChampion", "dmg" }, ["rivalChampionColor.png"] = { "rivalChampion", "fullColor" },
  -- one file, so either mode (or a plain name) will do
  ["backThrow.png"] = { "backThrow", "fullColor", "dmg" },
}

-- The name meta.json gives a fixed file, or nil. Only names inside the
-- folder: no "..", no leading slash.
function gameboy.declared(meta, name)
  local slot = type(meta) == "table" and META_KEYS[name]
  if not slot then return nil end
  local value = meta[slot[1]]
  local found
  if type(value) == "string" then
    found = (slot[2] == "dmg" or slot[3] == "dmg") and value or nil
  elseif type(value) == "table" then
    found = value[slot[2]]
    if found == nil and slot[3] then found = value[slot[3]] end
  end
  if type(found) ~= "string" or found == "" or found:find("..", 1, true) or found:find("^[/\\]") then return nil end
  return found
end

-- A folder file's path, through meta.json: the declared file when it's
-- there, else the fixed name. Other paths come back as they are.
local resolved = {} -- [rel] = rel to use
function gameboy.resolve(mod, rel, meta)
  if type(rel) ~= "string" then return rel end
  if resolved[rel] then return resolved[rel] end
  local base, name = rel:match("^(.*/)([^/]+)$")
  local out = rel
  local file = base and gameboy.declared(meta or registered[base], name)
  if file and file ~= name and mod.assets:info(base .. file) then out = base .. file end
  if meta == nil and base and registered[base] then resolved[rel] = out end
  return out
end
local function info(mod, rel) return mod.assets:info(gameboy.resolve(mod, rel)) end
local function pathOf(mod, rel) return mod.assets:path(gameboy.resolve(mod, rel)) end
local warned = {}
local romCache = {} -- ["kris|walk"] = { grey ImageData, the game's colours } or false -Elvie
local fromRom -- below; gameboy.has asks it whether a game has a sprite -Elvie
-- which game bike a look without one borrows the bottom half of
local function bikeOf(meta) return meta.genderMode == "girl" and "bikegirl" or "bikeboy" end
-- The player's installed games, read through mod.datasets -Elvie
local views = {} -- [game] = view or false -Elvie
local function viewOf(mod, game)
  if views[game] ~= nil then return views[game] or nil end
  local datasets = type(mod.datasets) == "table" and mod.datasets
  local view
  if datasets and type(datasets.open) == "function" then
    local ok, v = pcall(datasets.open, datasets, game)
    if ok and type(v) == "table" then view = v end
  end
  views[game] = view or false
  return view
end
local FISH, fishParts -- below, with fishing -Elvie

local function engine(name)
  local ok, m = pcall(require, name)
  return ok and m or nil
end

local function note(mod, key, fmt, ...)
  if warned[key] then return end
  warned[key] = true
  mod.log:info(fmt, ...)
end

-- Only folders lens.lua registered: other folders without /gen3/ (the
-- SURF row's assets/surfmons/<id>/<family>/) are plain Gen 3 art. -Elvie
function gameboy.isBase(base)
  return type(base) == "string" and registered[base] ~= nil and not base:find("/gen3/", 1, true)
end

function gameboy.register(base, meta)
  registered[base] = type(meta) == "table" and meta or {}
end

local function romOf(meta)
  local which = type(meta) == "table" and type(meta.romOverworld) == "string" and meta.romOverworld:lower()
  return which and ROM[which] and which or nil
end
gameboy.romOf = romOf

-- What makes a folder a Game Boy look: Crystal Lens battle art, its
-- overworld files, or a romOverworld. -Elvie
local ART = { "front.png", "frontColor.png", "back.png", "backColor.png", "overworldWalk.png", "overworldBike.png",
  "overworldSurf.png", "overworldFieldMove.png", "overworldWalkColor.png", "overworldBikeColor.png", "backThrow.png" }
function gameboy.hasArt(mod, base, meta)
  if romOf(meta) then return true end
  for _, name in ipairs(ART) do
    if mod.assets:info(gameboy.resolve(mod, base .. name, meta or {})) then return true end
  end
  return false
end

local function sourceOf(mod, base, file)
  for _, name in ipairs(SOURCES[file] or {}) do
    if info(mod, base .. name) then return base .. name end
  end
  return nil
end

local function colorsOf(meta, fallback)
  local c = type(meta) == "table" and meta.overworldColors
  if type(c) == "table" and #c == 4 then
    for _, t in ipairs(c) do
      if type(t) ~= "table" or #t ~= 3 then return fallback end
      for _, v in ipairs(t) do if type(v) ~= "number" then return fallback end end
    end
    return c
  end
  return fallback
end

-- A folder's own overworld file, grey or in colour
local function hasOwn(mod, rel)
  return info(mod, rel) ~= nil or info(mod, colourName(rel)) ~= nil
end

local romPic -- below, with the battle pics -Elvie
function gameboy.has(mod, base, file)
  local which = romOf(registered[base])
  if SOURCES[file] and sourceOf(mod, base, file) then return true end
  if file == "back.png" and info(mod, base .. THROW) then return true end
  if (SOURCES[file] or file:find("^rival%u")) and which then return romPic(mod, which, file) ~= nil end
  if SOURCES[file] then return false end
  -- surf art and the left-out blob only with something to surf on -Elvie
  if MOUNT[file] or file == "surfBlob.png" then
    if hasOwn(mod, base .. OWN_OF.surf) then return true end
    return which ~= nil and fromRom(mod, which, mountKind(which, file)) ~= nil
  end
  if file == "fishing.png" then
    local walk = hasOwn(mod, base .. OWN_OF.walk) or (which ~= nil and fromRom(mod, which, "walk") ~= nil)
    return walk and fishParts(mod, base) ~= nil
  end
  if file == "fieldMove.png" then
    local walk = hasOwn(mod, base .. OWN_OF.walk) or (which ~= nil and fromRom(mod, which, "walk") ~= nil)
    return walk and hasOwn(mod, base .. OWN_FIELD_MOVE) or false
  end
  local own = OW_FILES[file]
  if not own then return false end
  if hasOwn(mod, base .. own) then return true end
  if which ~= nil and fromRom(mod, which, file:sub(1, 4)) ~= nil then return true end
  -- no bike of its own: borrowed from the game's, with a walk to go on top
  if file == "bike.png" then
    local walk = hasOwn(mod, base .. OWN_OF.walk) or (which ~= nil and fromRom(mod, which, "walk") ~= nil)
    return walk and fromRom(mod, bikeOf(registered[base] or {}), "bike") ~= nil or false
  end
  return false
end

-- The pic in a w x h box: centred across, feet on the bottom edge. A
-- taller pic keeps its top rows, the way Gen 3 back pics stop at the
-- waist; a wider one keeps its middle. -Elvie
local function fit(mod, src, rel, w, h)
  local sw, sh = src:getDimensions()
  local cw, ch = math.min(sw, w), math.min(sh, h)
  if sw > w or sh > h then
    note(mod, rel .. w .. "x" .. h, "%s is %dx%d; the Gen 3 %dx%d pic shows %s", rel, sw, sh, w, h,
      sh > h and ("its top " .. h .. " rows") or ("its middle " .. w .. " columns"))
  end
  local out = love.image.newImageData(w, h)
  out:paste(src, math.floor((w - cw) / 2), h - ch, math.floor((sw - cw) / 2), 0, cw, ch)
  return out
end

-- Game Boy art comes in four shades. The game's own cache is grey, so
-- the shade is read off the red channel (as the Union Room does); a
-- Crystal Lens file may be tinted, so its colours are ranked by
-- brightness instead. Shade 0, or a see-through pixel, stays see-through. -Elvie
local function greyShade(r)
  if r > 0.83 then return 0 end
  if r > 0.5 then return 1 end
  if r > 0.17 then return 2 end
  return 3
end

-- datas: one ImageData, or a list ranked together (a folder's walk and
-- fishing files, so their shades agree). -Elvie
local function rankedShades(datas)
  if type(datas) ~= "table" then datas = { datas } end
  local seen, list, clear, grey = {}, {}, false, true
  for _, data in ipairs(datas) do
    data:mapPixel(function(_, _, r, g, b, a)
      if a < 0.5 then clear = true
      else
        if r ~= g or g ~= b then grey = false end
        local key = math.floor(r * 255) * 65536 + math.floor(g * 255) * 256 + math.floor(b * 255)
        if not seen[key] then
          seen[key] = 0.299 * r + 0.587 * g + 0.114 * b
          list[#list + 1] = key
        end
      end
      return r, g, b, a
    end)
  end
  -- plain greys (a Crystal Clear import, say) keep their own shade even
  -- when a picture leaves one out; only tinted art is ranked -Elvie
  if grey and #list > 0 then return function(r) return greyShade(r) end end
  table.sort(list, function(x, y) return seen[x] > seen[y] end)
  local shade = {}
  -- with no see-through pixels, the lightest colour is the backdrop -Elvie
  local first = clear and 1 or 0
  for i, key in ipairs(list) do shade[key] = math.min(3, first + i - 1) end
  return function(r, g, b)
    return shade[math.floor(r * 255) * 65536 + math.floor(g * 255) * 256 + math.floor(b * 255)] or 3
  end
end

-- ranked: true to rank this picture's own colours, a shade function
-- from rankedShades, or false for the game's grey. -Elvie
local function colourise(data, colors, ranked)
  local shadeOf = type(ranked) == "function" and ranked or ranked and rankedShades(data)
    or function(r) return greyShade(r) end
  data:mapPixel(function(_, _, r, g, b, a)
    if a < 0.5 then return 0, 0, 0, 0 end
    local s = shadeOf(r, g, b)
    if s == 0 then return 0, 0, 0, 0 end
    local c = colors[s + 1]
    return c[1] / 255, c[2] / 255, c[3] / 255, 1
  end)
  return data
end

-- A folder's full-colour file as it's drawn: half see-through pixels are
-- see-through, like the grey files. nil if it has none.
local function colourFile(mod, rel)
  local c = colourName(rel)
  if not info(mod, c) then return nil end
  local ok, data = pcall(love.image.newImageData, pathOf(mod, c))
  if not (ok and data) then
    note(mod, c, "could not load %s; skipping it", c)
    return nil
  end
  data:mapPixel(function(_, _, r, g, b, a)
    if a < 0.5 then return 0, 0, 0, 0 end
    return r, g, b, 1
  end)
  return data
end

-- A trainer's sprite sheet from an installed game: grey, plus colours
-- (the game's own for Gen 2, else Gen 2's). nil if no game has it. The
-- sprite record names its sheet and, in Gen 2, which object palette it
-- wears; the daytime set is the one the overworld uses. -Elvie
local function datasetSprite(view, id)
  local sprites = view.content and view.content.sprites
  if type(sprites) ~= "table" or type(sprites.get) ~= "function" then return nil end
  local ok, record = pcall(sprites.get, sprites, id)
  if not ok or type(record) ~= "table" or type(record.image) ~= "string" then return nil end
  local okPath, full = pcall(view.assets.path, view.assets, record.image)
  if not okPath or type(full) ~= "string" then return nil end
  local okData, data = pcall(love.image.newImageData, full)
  if not okData or not data then return nil end
  local w, h = data:getDimensions()
  if w ~= 16 or h < 96 then return nil end
  local colors
  local palettes = view.content.palettes
  local index = tonumber(record.paletteId)
  if index and type(palettes) == "table" and type(palettes.get) == "function" then
    local okPal, objects = pcall(palettes.get, palettes, "objects")
    local day = okPal and type(objects) == "table" and objects.DAY
    local set = type(day) == "table" and day[index + 1]
    if type(set) == "table" and #set == 4 then colors = set end
  end
  return data, colors
end

function fromRom(mod, which, kind)
  local key = which .. "|" .. kind
  if romCache[key] ~= nil then return unpack(romCache[key] or {}) end
  local sources = ROM[which] and ROM[which][kind] or {}
  local data, colors, games = nil, nil, {}
  for _, source in ipairs(sources) do
    for _, game in ipairs(source[1]) do
      games[#games + 1] = game
      local view = not data and viewOf(mod, game)
      if view then
        local grey, own = datasetSprite(view, source[2])
        if grey then data, colors = grey, own or PALETTES[source[3]] end
      end
    end
  end
  if not data and #sources > 0 then
    note(mod, key, "no %s sprite for %s: %s isn't installed (or hasn't been started yet)",
      kind, which:upper(), table.concat(games, "/"))
  end
  romCache[key] = data and { data, colors } or false
  return data, colors
end

-- The six Game Boy frames for a walk, bike or surf sheet, coloured. -Elvie
local function frames(mod, base, kind)
  local meta = registered[base] or {}
  local own = OWN_OF[kind] and base .. OWN_OF[kind]
  local colour = own and colourFile(mod, own)
  if colour then return colour end
  if own and info(mod, own) then
    local ok, data = pcall(love.image.newImageData, pathOf(mod, own))
    if ok and data then return colourise(data, colorsOf(meta, CRYSTAL_COLORS), true) end
    note(mod, own, "could not load %s; skipping it", own)
    return nil
  end
  local which = romOf(meta)
  if not which then return nil end
  local grey, colors = fromRom(mod, which, kind)
  if not grey then return nil end
  -- overworldColors in meta.json wins over the game's own colours, but
  -- not for the Pokémon you surf or dive on -Elvie
  if kind ~= "surf" and kind ~= "dive" then colors = colorsOf(meta, colors) end
  return colourise(grey:clone(), colors, false)
end

-- A bike sprite for a look with none: the look's own walking frames down
-- to row 10 (head and shoulders, which the games' bike sprites share
-- with their walking ones), and below that the game's own bike sprite
-- (arms, handlebars, wheel), both in the look's colours. Read from the
-- player's own game, never shipped. A look's own overworldBike.png, or a
-- romOverworld trainer's bike, always wins.
local BIKE_CUT = 10
local function bikeFrames(mod, base)
  local meta = registered[base] or {}
  local walk = frames(mod, base, "walk")
  if not walk then return nil end
  local grey = fromRom(mod, bikeOf(meta), "bike")
  if not grey then return nil end
  -- the walk's own colours, so both halves match
  local fallback = CRYSTAL_COLORS
  if not hasOwn(mod, base .. OWN_OF.walk) and romOf(meta) then
    local _, romColors = fromRom(mod, romOf(meta), "walk")
    fallback = romColors or fallback
  end
  local bike = colourise(grey:clone(), colorsOf(meta, fallback), false)
  local w, h = walk:getDimensions()
  local out = love.image.newImageData(w, h)
  for f = 0, math.floor(h / 16) - 1 do
    out:paste(walk, 0, f * 16, 0, f * 16, w, BIKE_CUT)
    out:paste(bike, 0, f * 16 + BIKE_CUT, 0, f * 16 + BIKE_CUT, w, 16 - BIKE_CUT)
  end
  return out
end
gameboy.BIKE_CUT = BIKE_CUT

local function sheet(mod, base, kind, layout)
  local src = frames(mod, base, kind)
  if not src and kind == "bike" then src = bikeFrames(mod, base) end
  if not src then return nil end
  local sw, sh = src:getDimensions()
  if sw ~= 16 or sh < 16 * 6 then
    note(mod, base .. kind, "%s's Game Boy %s sprite is %dx%d; it needs 16x96", base, kind, sw, sh)
    return nil
  end
  local bike = kind == "bike"
  local w = bike and 32 or 16
  local list, n = WALK, 9
  if not bike then n, list = LAYOUT[layout][1], LAYOUT[layout][2] end
  local out = love.image.newImageData(w, 32 * n)
  for i = 0, n - 1 do
    local f = i < 9 and WALK[i + 1] or list[i - 8]
    local row = bike and BIKE_ROW or (f[3] and STAND_ROW + 1 or STAND_ROW)
    local x0, y0 = (w - 16) / 2, i * 32 + row - 15
    for y = 0, 15 do
      for x = 0, 15 do
        local r, g, b, a = src:getPixel(f[2] and 15 - x or x, f[1] * 16 + y)
        if a > 0 then out:setPixel(x0 + x, y0 + y, r, g, b, a) end
      end
    end
  end
  return out
end

-- fieldMove.png from overworldFieldMove.png (FIELD_MOVE), each 16x16
-- frame centred with its feet on the standing row, like walking
local function fieldMove(mod, base, layout)
  local plan = FIELD_MOVE[layout]
  local rel = base .. OWN_FIELD_MOVE
  if not plan or not hasOwn(mod, rel) then return nil end
  local walk = frames(mod, base, "walk")
  local colour = colourFile(mod, rel)
  local ok, data = true, colour
  if not colour then ok, data = pcall(love.image.newImageData, pathOf(mod, rel)) end
  if not (walk and ok and data) then return nil end
  local dw, dh = data:getDimensions()
  local n = math.floor(dh / 16)
  if dw ~= 16 or dh % 16 ~= 0 or n < 1 or n > 4 then
    note(mod, rel, "%s is %dx%d; it needs 16 wide and 16, 32, 48 or 64 tall (one to four poses)", rel, dw, dh)
    return nil
  end
  local poses = colour or colourise(data, colorsOf(registered[base] or {}, CRYSTAL_COLORS), true)
  local w, list = plan[1], plan[2]
  local out = love.image.newImageData(w, 32 * #list)
  for i, which in ipairs(list) do
    local src, sy = poses, (math.min(tonumber(which) or n, n) - 1) * 16
    if which == "stand" then src, sy = walk, S * 16 end
    local x0, y0 = (w - 16) / 2, (i - 1) * 32 + STAND_ROW - 15
    for y = 0, 15 do
      for x = 0, 15 do
        local r, g, b, a = src:getPixel(x, sy + y)
        if a > 0 then out:setPixel(x0 + x, y0 + y, r, g, b, a) end
      end
    end
  end
  return out
end

-- Surfing or diving: the Pokémon in the tile at the bottom of each frame. -Elvie
local function mount(mod, base, file, layout)
  local size = MOUNT[file][layout]
  if not size then return nil end
  local which = romOf(registered[base])
  -- the folder's own surf art first, else the game's Pokémon -Elvie
  local src = frames(mod, base, hasOwn(mod, base .. OWN_OF.surf) and "surf" or mountKind(which, file))
  if not src then return nil end
  local sw, sh = src:getDimensions()
  if sw ~= 16 or sh < 16 * 6 then return nil end
  local w, n = size[1], size[2]
  local out = love.image.newImageData(w, 32 * n)
  for i = 0, n - 1 do
    local f = i < 9 and WALK[i + 1] or MOUNT_EXTRA[i - 8]
    local x0, y0 = (w - 16) / 2, i * 32 + 16
    for y = 0, 15 do
      for x = 0, 15 do
        local r, g, b, a = src:getPixel(f[2] and 15 - x or x, f[1] * 16 + y)
        if a > 0 then out:setPixel(x0 + x, y0 + y, r, g, b, a) end
      end
    end
  end
  return out
end

-- Fishing
-- On the Game Boy the fishing pose is the standing frame with its bottom
-- 8 rows swapped for hands holding a rod, plus a loose rod tile beside it.
-- Those tiles come through mod.datasets: Gen 1's from the field data's
-- overworldFx (red_fish_front/back/side and fishing_rod), Gen 2's from the
-- emotes sheet (fishing, Crystal's fishing_female for Kris: pose rows
-- down, up, left, then the two rod tiles), which gen1recomp serves as
-- field:get("emotes") from 0.3.97. On an older build, Gold and Kris fish
-- with the other looks' art. -Elvie
-- --------------------------------------------------
FISH = {
  red = { gen = 1, games = GEN1 }, blue = { gen = 1, games = GEN1 },
  gold = { gen = 2, games = GEN2, key = "fishing" }, silver = { gen = 2, games = GEN2, key = "fishing" },
  kris = { gen = 2, games = { "crystal" }, key = "fishingFemale" },
}
-- The rod tile, from the sprite's top-left: { dx, dy, tile, mirrored }.
-- Right is left mirrored by the game. -Elvie
-- src/world/OverworldController.lua ROD_OAM (Gen 1), src/world/gen2/Player.lua ROD_OAM (Gen 2)
local ROD = {
  [1] = { down = { 4, 15, 0 }, up = { 4, -8, 0 }, left = { -8, 4, 1 } },
  [2] = { down = { 0, 16, 0 }, up = { 0, -8, 0 }, left = { -8, 5, 1, true } },
}
-- Gen 3 keeps fishing left, up, down, four frames each; facing down the
-- rod hangs below the tile, so each frame gets 8 more rows and is drawn 8
-- lower (as the dive blob does). -Elvie
local FISH_ORDER = { "left", "up", "down" }
local FISH_DROP = 8
gameboy.DROP = { ["fishing.png"] = FISH_DROP }
local STAND_OF = { down = S, up = U, left = L }
local fishCache = {} -- [base] = { pose = { facing = ImageData }, rod = { [0], [1] }, gen, own } or false -Elvie

local function crop(src, x, y, w, h)
  local out = love.image.newImageData(w, h)
  out:paste(src, 0, 0, x, y, w, h)
  return out
end

-- A tile from a dataset's cache, as ImageData, or nil. -Elvie
local function datasetImage(view, path)
  if type(path) ~= "string" then return nil end
  local ok, full = pcall(view.assets.path, view.assets, path)
  if not ok or type(full) ~= "string" then return nil end
  local okData, data = pcall(love.image.newImageData, full)
  return okData and data or nil
end

local function registryGet(view, name, id)
  local registry = view.content and view.content[name]
  if type(registry) ~= "table" or type(registry.get) ~= "function" then return nil end
  local ok, value = pcall(registry.get, registry, id)
  return ok and value or nil
end

local function fromDataset(view, info)
  if info.gen == 1 then
    local fx = registryGet(view, "field", "overworldFx")
    if type(fx) ~= "table" then return nil end
    local function pathOf(name) return type(fx[name]) == "table" and fx[name].path end
    local pose = { down = datasetImage(view, pathOf("redFishFront")), up = datasetImage(view, pathOf("redFishBack")),
      left = datasetImage(view, pathOf("redFishSide")) }
    local rod = datasetImage(view, pathOf("fishingRod"))
    if not (pose.down and pose.up and pose.left and rod) then return nil end
    return { pose = pose, rod = { [0] = crop(rod, 0, 0, 8, 8), [1] = crop(rod, 0, 8, 8, 8) } }
  end
  -- Gen 2: one path per emote sheet (gen1recomp 0.3.97 and newer) -Elvie
  local emotes = registryGet(view, "field", "emotes")
  local sheet = type(emotes) == "table" and datasetImage(view, emotes[info.key])
  if not sheet then return nil end
  local w, h = sheet:getDimensions()
  if w ~= 16 or h < 32 then return nil end
  return { pose = { down = crop(sheet, 0, 0, 16, 8), up = crop(sheet, 0, 8, 16, 8), left = crop(sheet, 0, 16, 16, 8) },
    rod = { [0] = crop(sheet, 0, 24, 8, 8), [1] = crop(sheet, 8, 24, 8, 8) } }
end

-- The fishing tiles for a trainer, still grey, from the first installed
-- game that has them. -Elvie
local fishCacheOf = {} -- [which] = art or false -Elvie
local function fishArt(mod, which)
  if fishCacheOf[which] ~= nil then return fishCacheOf[which] or nil end
  local info = FISH[which]
  local art
  for _, game in ipairs(info and info.games or {}) do
    local view = viewOf(mod, game)
    if view then art = fromDataset(view, info) end
    if art then break end
  end
  if art then art.gen = info.gen end
  fishCacheOf[which] = art or false
  return art
end

local function ownImage(mod, rel)
  if not (love and love.image and info(mod, rel)) then return nil end
  local ok, data = pcall(love.image.newImageData, pathOf(mod, rel))
  if ok and data then return data end
  note(mod, rel, "could not load %s; skipping it", rel)
  return nil
end

-- A folder's fishing: each pose and the rod from its own files where it
-- has them, the rest from a game (its romOverworld trainer's, else Gen 1's,
-- else Gen 2's). Own tiles are shaded with the folder's walk, game tiles
-- from grey. The rod's offsets follow whoever drew it. nil if any part
-- is missing, so it fishes with the other looks' art. -Elvie
function fishParts(mod, base)
  if fishCache[base] ~= nil then return fishCache[base] or nil end
  local which = romOf(registered[base])
  local pose, own, rod, gen = {}, {}, nil, nil
  -- own[part] is true for a grey tile, "colour" for one drawn in colour
  for facing, name in pairs(OWN_FISH) do
    local colour = colourFile(mod, base .. name)
    local data = colour or ownImage(mod, base .. name)
    local w, h = 0, 0
    if data then w, h = data:getDimensions() end
    if data and w == 16 and h == 8 then pose[facing], own[facing] = data, colour and "colour" or true
    elseif data then note(mod, base .. name, "%s%s is %dx%d; it needs 16x8", base, name, w, h) end
  end
  local rodColour = colourFile(mod, base .. OWN_ROD)
  local rodData = rodColour or ownImage(mod, base .. OWN_ROD)
  if rodData then
    local w, h = rodData:getDimensions()
    if w == 8 and h == 16 then
      -- placed as Gen 1's rod, or Gen 2's (a Crystal Clear sheet's) -Elvie
      local meta = registered[base] or {}
      rod, gen, own.rod = { [0] = crop(rodData, 0, 0, 8, 8), [1] = crop(rodData, 0, 8, 8, 8) },
        meta.fishRod == "gen2" and 2 or 1, rodColour and "colour" or true
    else
      note(mod, base .. OWN_ROD, "%s%s is %dx%d; it needs 8x16", base, OWN_ROD, w, h)
    end
  end
  if not (pose.down and pose.up and pose.left and rod) then
    local game
    for _, who in ipairs(which and FISH[which] and { which } or { "red", "gold" }) do
      game = fishArt(mod, who)
      if game then break end
    end
    if game then
      for facing, tile in pairs(game.pose) do pose[facing] = pose[facing] or tile end
      if not rod then rod, gen = game.rod, game.gen end
    end
  end
  local art = pose.down and pose.up and pose.left and rod and { pose = pose, rod = rod, gen = gen, own = own } or nil
  if not art and (which and FISH[which] or next(own)) then
    note(mod, base .. "|fish", "no fishing art for %s yet (%s); it fishes with its other looks' art", base,
      which and FISH[which] and FISH[which].gen == 2 and "Gen 2's needs gen1recomp 0.3.97 or newer, and Gold, Silver or Crystal"
        or "no overworldFish files or rod, and Red, Blue or Yellow isn't installed")
  end
  fishCache[base] = art or false
  return art
end

local function fishing(mod, base)
  local meta = registered[base] or {}
  local which = romOf(meta)
  local art = fishParts(mod, base)
  if not art then return nil end
  local walk = frames(mod, base, "walk")
  if not walk then return nil end
  -- the same size check the walk sheet gets: a shorter own sheet would
  -- read past its bottom edge below
  local ww, wh = walk:getDimensions()
  if ww ~= 16 or wh < 16 * 6 then
    note(mod, base .. "fish", "%s's Game Boy walk sprite is %dx%d; fishing needs 16x96", base, ww, wh)
    return nil
  end
  -- the walk's colours, and the folder's own shades for its own tiles -Elvie
  local ownWalk = hasOwn(mod, base .. OWN_OF.walk)
  local colors
  if ownWalk then
    colors = colorsOf(meta, CRYSTAL_COLORS)
  else
    local _, romColors = fromRom(mod, which, "walk")
    colors = colorsOf(meta, romColors or PALETTES.red)
  end
  local mine = {}
  if info(mod, base .. OWN_OF.walk) then mine[#mine + 1] = ownImage(mod, base .. OWN_OF.walk) end
  for facing in pairs(OWN_FISH) do if art.own[facing] == true then mine[#mine + 1] = art.pose[facing] end end
  if art.own.rod == true then mine[#mine + 1] = art.rod[0]; mine[#mine + 1] = art.rod[1] end
  local shades = #mine > 0 and rankedShades(mine) or nil
  -- tiles drawn in colour stay as they are
  local function tinted(tile, own)
    if own == "colour" then return tile end
    return colourise(tile:clone(), colors, own and shades or false)
  end
  local pose, rod = {}, {}
  for facing, tile in pairs(art.pose) do pose[facing] = tinted(tile, art.own[facing]) end
  for i, tile in pairs(art.rod) do rod[i] = tinted(tile, art.own.rod) end
  local offsets = ROD[art.gen]
  local H = 32 + FISH_DROP
  local out = love.image.newImageData(32, H * 12)
  local function put(src, sx, sy, w, h, dx, dy, mirror)
    for y = 0, h - 1 do
      for x = 0, w - 1 do
        local r, g, b, a = src:getPixel(sx + (mirror and w - 1 - x or x), sy + y)
        local px, py = dx + x, dy + y
        if a > 0 and px >= 0 and px < 32 and py >= 0 then out:setPixel(px, py, r, g, b, a) end
      end
    end
  end
  for group, facing in ipairs(FISH_ORDER) do
    for k = 0, 3 do
      local fi = (group - 1) * 4 + k
      local x0, y0 = 8, fi * H + STAND_ROW - 15
      -- the standing frame's top half, the fishing pose under it -Elvie
      put(walk, 0, STAND_OF[facing] * 16, 16, 8, x0, y0)
      put(pose[facing], 0, 0, 16, 8, x0, y0 + 8)
      local o = offsets[facing]
      put(rod[o[3]], 0, 0, 8, 8, x0 + o[1], y0 + o[2], o[4])
    end
  end
  return out
end

-- Battle pics from the games
-- A romOverworld trainer with no pics of its own takes them from the
-- player's own Game Boy games, through mod.datasets (nothing shipped).
-- modkit lint wants each cache path written out where it's read, so
-- every pic has its own read. -Elvie
local PIC_READ = {
  redBack = function(view) return view.assets:path("assets/generated/battle/redb.png") end,
  rival1 = function(view) return view.assets:path("assets/generated/battle/trainers/rival1.png") end,
  rival2 = function(view) return view.assets:path("assets/generated/battle/trainers/rival2.png") end,
  rival3 = function(view) return view.assets:path("assets/generated/battle/trainers/rival3.png") end,
  red = function(view) return view.assets:path("assets/generated/battle/trainers/red.png") end,
  blue = function(view) return view.assets:path("assets/generated/battle/trainers/blue.png") end,
  chris = function(view) return view.assets:path("assets/generated/battle/trainers/chris.png") end,
  playerBack = function(view) return view.assets:path("assets/generated/battle/player_back.png") end,
}
-- Each pic's colours: pokecrystal's trainer palettes (RED, BLUE, PLAYER, RIVAL),
-- white and black around them, as the games draw them. Gen 1 pics get
-- Gen 2's, like the overworld sprites. -Elvie
local PIC_COLORS = {
  RED = { { 255, 255, 255 }, { 230, 148, 140 }, { 181, 58, 66 }, { 0, 0, 0 } },
  BLUE = { { 255, 255, 255 }, { 255, 197, 66 }, { 99, 74, 156 }, { 0, 0, 0 } },
  PLAYER = { { 255, 255, 255 }, { 206, 148, 99 }, { 181, 74, 41 }, { 0, 0, 0 } },
  RIVAL = { { 255, 255, 255 }, { 222, 148, 58 }, { 214, 33, 74 }, { 0, 0, 0 } },
}
-- Per trainer and Gen 3 file: { games, read, colours, scale } in order;
-- Gen 1 backs are 32x32, drawn twice the size. intro.png is the front
-- pic. Red's front is Gen 2's (Gen 1 has no battle pic of him). -Elvie
local ROM_PICS = {
  red = { ["front.png"] = { { GEN2, "red", "RED" } }, ["back.png"] = { { GEN1, "redBack", "RED", 2 } } },
  blue = { ["front.png"] = { { GEN1, "rival1", "BLUE" }, { GEN2, "blue", "BLUE" } },
    ["rivalEarly.png"] = { { GEN1, "rival1", "BLUE" } }, ["rivalLate.png"] = { { GEN1, "rival2", "BLUE" } },
    ["rivalChampion.png"] = { { GEN1, "rival3", "BLUE" } } },
  gold = { ["front.png"] = { { { "crystal" }, "chris", "PLAYER" } }, ["back.png"] = { { GEN2, "playerBack", "PLAYER" } } },
  -- Gen 2's rival1/rival2 are Silver (Gen 1's are Blue). He has no back
  -- pic in any game, so that falls back as usual.
  silver = { ["front.png"] = { { GEN2, "rival1", "RIVAL" } }, ["rivalEarly.png"] = { { GEN2, "rival1", "RIVAL" } },
    ["rivalLate.png"] = { { GEN2, "rival2", "RIVAL" } } },
}
for _, pics in pairs(ROM_PICS) do pics["intro.png"] = pics["front.png"] end
local PIC_SIZE = { ["rivalEarly.png"] = { 64, 64 }, ["rivalLate.png"] = { 64, 64 }, ["rivalChampion.png"] = { 64, 64 } }

-- White joined to the edge is the pic's backdrop: see-through. -Elvie
local function clearBackdrop(data)
  local w, h = data:getDimensions()
  local seen, queue = {}, {}
  local function push(x, y)
    if x < 0 or y < 0 or x >= w or y >= h or seen[y * w + x] then return end
    local r, _, _, a = data:getPixel(x, y)
    if a > 0 and r < 0.83 then return end
    seen[y * w + x] = true
    queue[#queue + 1] = { x, y }
  end
  for x = 0, w - 1 do push(x, 0); push(x, h - 1) end
  for y = 0, h - 1 do push(0, y); push(w - 1, y) end
  local i = 1
  while queue[i] do
    local x, y = queue[i][1], queue[i][2]
    data:setPixel(x, y, 0, 0, 0, 0)
    push(x + 1, y); push(x - 1, y); push(x, y + 1); push(x, y - 1)
    i = i + 1
  end
  return data
end

-- See-through pixels inside the trainer turn white, as on the Game Boy,
-- where a pic has no see-through at all. Some sheets (a Crystal Clear
-- import) clear every white pixel, so a face or shirt would show the
-- battle scene through it. Only see-through reached from the edges stays
-- clear; a back pic is cut off at the bottom, so its bottom edge doesn't
-- count. Returns how many pixels were filled. -Elvie
function gameboy.fillHoles(data, isBack)
  local w, h = data:getDimensions()
  local seen, queue = {}, {}
  local function push(x, y)
    if x < 0 or y < 0 or x >= w or y >= h or seen[y * w + x] then return end
    local _, _, _, a = data:getPixel(x, y)
    if a >= 0.5 then return end
    seen[y * w + x] = true
    queue[#queue + 1] = y * w + x
  end
  for x = 0, w - 1 do
    push(x, 0)
    if not isBack then push(x, h - 1) end
  end
  for y = 0, h - 1 do push(0, y); push(w - 1, y) end
  local i = 1
  while queue[i] do
    local x, y = queue[i] % w, math.floor(queue[i] / w)
    push(x + 1, y); push(x - 1, y); push(x, y + 1); push(x, y - 1)
    i = i + 1
  end
  local filled = 0
  data:mapPixel(function(x, y, r, g, b, a)
    if a < 0.5 and not seen[y * w + x] then
      filled = filled + 1
      return 1, 1, 1, 1
    end
    return r, g, b, a
  end)
  return filled
end

local picCache = {} -- ["red|back.png"] = ImageData or false -Elvie
function romPic(mod, which, file)
  local list = which and ROM_PICS[which] and ROM_PICS[which][file]
  if not list then return nil end
  local key = which .. "|" .. file
  if picCache[key] ~= nil then return picCache[key] or nil end
  local pic
  for _, source in ipairs(list) do
    local games, read, colors, scale = unpack(source)
    for _, game in ipairs(games) do
      local view = viewOf(mod, game)
      local ok, full = false, nil
      if view then ok, full = pcall(PIC_READ[read], view) end
      local okData, data = false, nil
      if ok and type(full) == "string" then okData, data = pcall(love.image.newImageData, full) end
      if okData and data then
        if scale and scale > 1 then
          local w, h = data:getDimensions()
          local big = love.image.newImageData(w * scale, h * scale)
          big:mapPixel(function(x, y) return data:getPixel(math.floor(x / scale), math.floor(y / scale)) end)
          data = big
        end
        local colors4 = PIC_COLORS[colors]
        clearBackdrop(data)
        data:mapPixel(function(_, _, r, g, b, a)
          if a == 0 then return r, g, b, a end
          local c = colors4[greyShade(r) + 1]
          return c[1] / 255, c[2] / 255, c[3] / 255, a
        end)
        pic = data
        break
      end
    end
    if pic then break end
  end
  picCache[key] = pic or false
  return pic
end

-- back.png from a folder's backThrow.png, frames in each family's order
local function throw(mod, base, layout)
  local rel = base .. THROW
  local order = THROW_FRAMES[layout]
  local data = order and ownImage(mod, rel)
  if not data then return nil end
  local w, h = data:getDimensions()
  if w ~= 64 or h ~= 64 * 5 then
    note(mod, rel, "%s is %dx%d; it needs 64x320 (standing, then four throw frames)", rel, w, h)
    return nil
  end
  local out = love.image.newImageData(64, 64 * #order)
  for i, f in ipairs(order) do out:paste(data, 0, (i - 1) * 64, 0, f * 64, 64, 64) end
  return out
end

-- The Gen 3 file as ImageData, or nil if the folder has no art for it.
-- layout ("frlg" or "rse") sets the frame counts. -Elvie
-- Like crossgame.retry: forget the misses (a game that wasn't imported,
-- fishing art that wasn't found) so a new setup asks again. -Elvie
function gameboy.retry()
  for _, t in ipairs({ romCache, fishCacheOf, fishCache, views, picCache }) do
    for key, value in pairs(t) do
      if value == false then t[key] = nil end
    end
  end
end

function gameboy.load(mod, base, file, layout)
  if not (love and love.image) then return nil end
  if OW_FILES[file] then return sheet(mod, base, file:sub(1, 4), layout) end
  if MOUNT[file] then return mount(mod, base, file, layout) end
  if file == "fishing.png" then return fishing(mod, base) end
  if file == "fieldMove.png" then return fieldMove(mod, base, layout) end
  if file == "back.png" then
    local thrown = throw(mod, base, layout)
    if thrown then return thrown end
  end
  if file == "surfBlob.png" then
    -- see-through: the Game Boy Pokémon is the whole picture -Elvie
    if not (BLOB[layout] and gameboy.has(mod, base, file)) then return nil end
    return love.image.newImageData(32, 32 * BLOB[layout])
  end
  local rel = sourceOf(mod, base, file)
  local src
  if rel then
    local ok
    ok, src = pcall(love.image.newImageData, pathOf(mod, rel))
    if not ok or not src then
      note(mod, rel, "could not load %s; skipping it", rel)
      return nil
    end
    gameboy.fillHoles(src, file == "back.png")
  else
    src = romPic(mod, romOf(registered[base]), file)
    if not src then return nil end
    rel = base .. file
  end
  local size = SIZE[file] or PIC_SIZE[file]
  local pic = fit(mod, src, rel, size[1], size[2])
  if file ~= "back.png" then return pic end
  local n = BACK_FRAMES[layout] or 1
  local strip = love.image.newImageData(64, 64 * n)
  for i = 0, n - 1 do strip:paste(pic, 0, i * 64, 0, 0, 64, 64) end
  return strip
end

return gameboy
