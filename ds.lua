-- The DS games: HeartGold, SoulSilver, Black and White
-- Draws a look over the player in the DS games, from the same folders as
-- everywhere else. A look needs nothing new: its gen3/ sheets are read as
-- they are (a Gen 3 walking frame is about the size of a DS one). A look
-- can also carry a ds/ folder with sheets drawn for the DS games, in the
-- R/S/E sheets' frame order and any frame size, and those are used first,
-- sheet by sheet, like everything else.
--
-- Game Boy looks and the looks read from other games (the Gen 3
-- players, and the DS players and rivals from a Prism Importer dump or
-- the installed DS game) are offered too, through gameboy.lua and
-- crossgame.lua, the same as in the other games.
--
-- What it covers:
--   overworld: walking, running (HG/SS), the Bicycle, surfing, fishing,
--     and the field move pose (HG/SS);
--   battle: the player's back pic and throw;
--   the trainer card's portrait.
--
-- How: the DS mod API has no hook for the player's own art, so, as on the
-- Gen 3 games, engine functions are wrapped (engine_internals):
--   HG/SS  src.mods.DSSprites.picture (game4/Scene.lua:1056), by the
--          player's sprite numbers; src.core.game4.battle.Trainer.back;
--          src.core.game4.TrainerCard.drawLower
--   B/W    src.mods.DSSprites.look and .picture (game5/field/Scene.lua:851),
--          by the player's textures; src.core.game5.field.Fishing.sprite;
--          src.core.game5.battle.Art.sprite; src.core.game5.menu.TrainerCard.draw
-- The engine keeps those modules loaded between games, so each wrapper is
-- put on once and hands over to whichever session runs this mod.
-- mod.options_changed isn't raised in the DS games, so the options are
-- read again as the pictures are asked for.
-- --------------------------------------------------

local ds = {}

local SPRITES_DIR = "assets/sprites"
local OFF = "__off"
local DEFAULT_GENDER_MODE = "girl"
local VALID_GENDER_MODES = { boy = true, girl = true, enby = true }

local FAMILIES = {
  { id = "hgss", suffix = "Hgss", label = "HG/SS", generation = 4, art = { "frlg", "rse" } },
  { id = "bw",   suffix = "Bw",   label = "B/W",   generation = 5, art = { "rse", "frlg" } },
}

-- Frames in each sheet, per layout. ds/ sheets use R/S/E's.
local COUNT = {
  frlg = { walk = 20, bike = 9, surf = 12, fishing = 12, fieldMove = 9, back = 5, front = 1 },
  rse  = { walk = 18, bike = 9, surf = 12, fishing = 12, fieldMove = 5, back = 4, front = 1 },
}
COUNT.ds = COUNT.rse

-- walk.png and bike.png: stand down, up, left, then two steps each
local STAND = { down = 0, up = 1, left = 2, right = 2 }
local STEP1 = { down = 3, up = 5, left = 7, right = 7 }
local STEP2 = { down = 4, up = 6, left = 8, right = 8 }
-- Running, in walk.png after the walking frames
local RUN = {
  frlg = { stand = { down = 9, up = 12, left = 15 }, step1 = { down = 10, up = 13, left = 16 },
           step2 = { down = 11, up = 14, left = 17 } },
  rse  = { stand = { down = 9, up = 10, left = 11 }, step1 = { down = 12, up = 14, left = 16 },
           step2 = { down = 13, up = 15, left = 17 } },
}
RUN.ds = RUN.rse
-- fishing.png: four frames a facing, left, up, down; the fourth has the
-- line out
local FISH = { left = 0, right = 0, up = 4, down = 8 }
-- back.png: the still frame, then each throw frame with its length in
-- 60ths of a second (the games' own back_anims)
local BACK = {
  frlg = { idle = 0, throw = { { 1, 20 }, { 2, 6 }, { 3, 6 }, { 4, 24 } } },
  rse  = { idle = 3, throw = { { 0, 24 }, { 1, 9 }, { 2, 24 } } },
}
BACK.ds = BACK.rse

-- HG/SS sprite numbers (src/core/game4/Actors.lua, field/Travel.lua):
-- walking, SPRITE_CYCLEHERO, SPRITE_SWIMHERO, fishing, the field move
local HGSS_SPRITES = {
  male   = { [0] = "walk", [21] = "bike", [178] = "surf", [188] = "fishing", [176] = "fieldMove" },
  female = { [97] = "walk", [98] = "bike", [179] = "surf", [189] = "fishing", [177] = "fieldMove" },
}
-- B/W textures (game5/field/Scene.lua:982, field/Ride.lua)
local BW_TEXTURES = {
  male   = { [6] = "walk", [7] = "bike", [8] = "surf" },
  female = { [9] = "walk", [10] = "bike", [11] = "surf" },
}
local SENTINEL = "emerald_lens:" -- B/W look ids for the player's sheets

local floor, min = math.floor, math.min

local function engine(name)
  local ok, m = pcall(require, name)
  return ok and type(m) == "table" and m or nil
end

-- Wraps M[name] once for good, then points it at this session's handler.
-- handler(original, ...) does the work; with no handler it's the
-- engine's own function.
local function hook(M, name, handler)
  if type(M) ~= "table" then return false end
  local key = "__emeraldLens_" .. name
  local state = rawget(M, key)
  if not state then
    local original = M[name]
    if type(original) ~= "function" then return false end
    state = { original = original }
    rawset(M, key, state)
    M[name] = function(...)
      local h = state.handler
      if h then return h(state.original, ...) end
      return state.original(...)
    end
  end
  state.handler = handler
  return true
end

function ds.init(mod, opts)
  opts = opts or {}
  local decodeJson = opts.decodeJson
  local generation = mod.generation
  local family
  for _, f in ipairs(FAMILIES) do
    if f.generation == generation then family = f end
  end
  local warned = {}
  local function warnOnce(key, fmt, ...)
    if warned[key] then return end
    warned[key] = true
    mod.log:warn(fmt, ...)
  end

  -- Looks
  -- A folder is a look in the DS games when it has gen3/ or ds/ art.
  -- meta.json as everywhere else: label, character, genderMode,
  -- generation. Every folder of a character is in its fallback chain.
  -- --------------------------------------------------
  local function isDirectory(rel)
    local info = mod.assets:info(rel)
    return info and info.type == "directory"
  end
  local function readMeta(key)
    local rel = SPRITES_DIR .. "/" .. key .. "/meta.json"
    if decodeJson and mod.assets:info(rel) then
      local ok, decoded = pcall(decodeJson, mod:read(rel))
      if ok and type(decoded) == "table" then return decoded end
    end
    return {}
  end
  local function text(v) return type(v) == "string" and v ~= "" and v or nil end

  -- Besides drawn art, the same kinds of looks as in the other games:
  -- Game Boy looks (gameboy.lua fits them to the Gen 3 sheets), the other
  -- Gen 3 games' players ("fromGame") and the DS players and rivals
  -- ("fromDS", read from a Prism Importer dump or the installed DS game;
  -- crossgame.lua). The running game's own players aren't offered, as
  -- Red and Leaf aren't in FR/LG, but their character falls back to them.
  local okGameboy, gameboy = pcall(require, "mods.emerald_lens.gameboy")
  if not okGameboy or type(gameboy) ~= "table" then gameboy = nil end
  local okCross, crossgame = pcall(require, "mods.emerald_lens.crossgame")
  if not okCross or type(crossgame) ~= "table" then crossgame = nil end
  local OWN = { hgss = { ethan = true, lyra = true }, bw = { hilbert = true, hilda = true } }

  local metaFor, allFolders, looksOf = {}, {}, {}
  local kindOf = {} -- [key] = "gameBoy" or "cross" for looks that aren't drawn files
  for _, key in ipairs(mod.assets:list(SPRITES_DIR) or {}) do
    local root = SPRITES_DIR .. "/" .. key
    if isDirectory(root) then
      local meta = readMeta(key)
      metaFor[key] = meta
      local label = text(meta.label) or text(meta.packLabel) or key:upper()
      local character = text(meta.character) or label
      local entry = { key = key, label = label }
      allFolders[character] = allFolders[character] or {}
      table.insert(allFolders[character], entry)
      local drawn = isDirectory(root .. "/ds") or isDirectory(root .. "/gen3/frlg") or isDirectory(root .. "/gen3/rse")
      local offered = drawn
      if not drawn and gameboy and gameboy.hasArt(mod, root .. "/", meta) then
        gameboy.register(root .. "/", meta)
        kindOf[key], offered = "gameBoy", true
      end
      if not drawn and crossgame then
        local player, dsPlayer = crossgame.playerOf(meta), crossgame.dsOf(meta)
        if player or dsPlayer then
          for _, layout in ipairs({ "frlg", "rse" }) do
            crossgame.register(root .. "/gen3/" .. layout .. "/", meta)
          end
          kindOf[key] = "cross"
          local own = family and dsPlayer and OWN[family.id][dsPlayer]
          offered = (player ~= nil or crossgame.dsReady(mod, meta)) and not own
        end
      end
      if offered then
        looksOf[character] = looksOf[character] or {}
        table.insert(looksOf[character], entry)
      end
    end
  end
  local function byLabel(a, b) return a.label < b.label end
  for _, list in pairs(allFolders) do table.sort(list, byLabel) end
  local characters = {}
  for character, list in pairs(looksOf) do
    table.sort(list, byLabel)
    characters[#characters + 1] = { key = character, label = character }
  end
  table.sort(characters, byLabel)
  if #characters == 0 then
    mod.log:info("no looks with gen3 or ds art in %s; nothing to draw in the DS games", SPRITES_DIR)
    return nil
  end

  local function genderModeOf(key)
    local mode = metaFor[key] and metaFor[key].genderMode
    return VALID_GENDER_MODES[mode] and mode or DEFAULT_GENDER_MODE
  end
  local function generationOf(key)
    return tonumber(metaFor[key] and metaFor[key].generation) or 3
  end
  local function cleanKey(s) return (tostring(s):gsub("%W", "_")) end

  -- Options
  -- Per DS family: a heading, CHARACTER (OFF first, so the game's own
  -- player stays until one is picked), LOOK for a character with more
  -- than one, and GENDER: the look's own, or MY SAVE, where it replaces
  -- whichever player the save picked.
  -- --------------------------------------------------
  local function pairsOf(list)
    local out = {}
    for _, e in ipairs(list) do out[#out + 1] = { e.label, e.key } end
    return out
  end
  local function lookKey(f, character) return "look" .. f.suffix .. "_" .. cleanKey(character) end
  local rows = {}
  for _, f in ipairs(FAMILIES) do
    local characterKey = "character" .. f.suffix
    rows[#rows + 1] = { key = "section" .. f.suffix, type = "choice", label = f.label,
      choices = { { "", "_" } }, default = "_" }
    local list = pairsOf(characters)
    table.insert(list, 1, { "OFF", OFF })
    rows[#rows + 1] = { key = characterKey, type = "choice", label = "  CHARACTER", choices = list, default = OFF }
    for _, c in ipairs(characters) do
      if #looksOf[c.key] > 1 then
        rows[#rows + 1] = { key = lookKey(f, c.key), type = "choice", label = "  LOOK",
          choices = pairsOf(looksOf[c.key]), default = looksOf[c.key][1].key,
          visible_if = { key = characterKey, equals = c.key } }
      end
    end
    rows[#rows + 1] = { key = "gender" .. f.suffix, type = "choice", label = "  GENDER",
      choices = { { "LOOK", "look" }, { "MY SAVE", "save" } }, default = "look" }
  end
  mod.options:define(rows)
  if not family then return nil end

  -- The selected look and its chain: the look, then the character's other
  -- folders of the same generation, then the rest, in menu order.
  local function selection()
    local character = mod.options:get("character" .. family.suffix)
    if not looksOf[character] then return nil end
    local wanted = mod.options:get(lookKey(family, character))
    local key = looksOf[character][1].key
    for _, e in ipairs(looksOf[character]) do
      if e.key == wanted then key = wanted end
    end
    local chain, seen = { key }, { [key] = true }
    for pass = 1, 2 do
      for _, e in ipairs(allFolders[character] or {}) do
        local same = generationOf(e.key) == generationOf(key)
        if not seen[e.key] and (pass == 1) == same then
          chain[#chain + 1] = e.key
          seen[e.key] = true
        end
      end
    end
    return { key = key, chain = chain, genderMode = genderModeOf(key),
      fitSave = mod.options:get("gender" .. family.suffix) == "save" }
  end

  -- Sheets
  -- For a sheet, the first folder in the chain that has it: ds/ first,
  -- then gen3/ in the family's art order. Pictures are cut into one image
  -- a frame, with right made by mirroring left, as the games do.
  -- --------------------------------------------------
  local current, currentId -- the selection in use, and its fingerprint
  local sheets, poses = {}, {}

  -- A sheet made at load for a Game Boy or cross-game look, or nil
  local function made(key, layout, name)
    local file = name .. ".png"
    if kindOf[key] == "gameBoy" and gameboy then
      local ok, data = pcall(gameboy.load, mod, SPRITES_DIR .. "/" .. key .. "/", file, layout)
      return ok and data or nil
    end
    if kindOf[key] == "cross" and crossgame then
      local base = SPRITES_DIR .. "/" .. key .. "/gen3/" .. layout .. "/"
      local okHas, has = pcall(crossgame.has, mod, base, file, layout)
      if not (okHas and has) then return nil end
      local ok, data = pcall(crossgame.load, mod, base, file, layout)
      return ok and data or nil
    end
    return nil
  end

  local function loadSheet(name)
    if sheets[name] ~= nil then return sheets[name] or nil end
    sheets[name] = false
    local layouts = { "ds" }
    for _, art in ipairs(family.art) do layouts[#layouts + 1] = art end
    for _, key in ipairs(current.chain) do
      for _, layout in ipairs(layouts) do
        local rel = SPRITES_DIR .. "/" .. key .. "/" .. (layout == "ds" and "ds" or "gen3/" .. layout) .. "/" .. name .. ".png"
        local data, where = nil, rel
        if mod.assets:info(rel) then
          local ok, loaded = pcall(love.image.newImageData, mod.assets:path(rel))
          data = ok and loaded or nil
        elseif layout ~= "ds" then
          data, where = made(key, layout, name), key .. " (" .. layout .. " " .. name .. ")"
        end
        local count = COUNT[layout][name]
        if data then
          local w, h = data:getDimensions()
          if h % count == 0 then
            sheets[name] = { data = data, layout = layout, w = w, h = h / count, count = count }
            return sheets[name]
          end
          warnOnce(where, "%s isn't %d frames high; skipped", where, count)
        end
      end
    end
    return nil
  end

  local function pose(name, index, mirror)
    local sheet = loadSheet(name)
    if not sheet or index >= sheet.count then return nil end
    local key = name .. ":" .. index .. (mirror and "m" or "")
    if poses[key] then return poses[key] end
    local w, h = sheet.w, sheet.h
    local data = love.image.newImageData(w, h)
    data:paste(sheet.data, 0, 0, 0, index * h, w, h)
    if mirror then
      local flipped = love.image.newImageData(w, h)
      flipped:mapPixel(function(x, y) return data:getPixel(w - 1 - x, y) end)
      data = flipped
    end
    local image = love.graphics.newImage(data)
    image:setFilter("nearest", "nearest")
    poses[key] = { image = image, width = w, height = h, data = data }
    return poses[key]
  end

  -- Walking and the Bicycle: frame 1 and 2 are the two steps; a running
  -- tick plays stand, step, stand, step, four ticks each
  local function stepFrame(frame, tick)
    if tick then
      local quarter = floor(tick / 4) % 4
      return quarter == 1 and 1 or quarter == 3 and 2 or 0
    end
    return (frame == 1 or frame == 2) and frame or 0
  end

  local function walkPose(kind, dir, frame, tick, running)
    dir = dir or "down"
    local mirror = dir == "right"
    if kind == "surf" then return pose("surf", STAND[dir] or 0, mirror) end
    local step = stepFrame(frame, tick)
    if kind == "walk" and running then
      local sheet = loadSheet("walk")
      local run = sheet and RUN[sheet.layout]
      if run then
        local d = dir == "right" and "left" or dir
        local index = (step == 0 and run.stand or step == 1 and run.step1 or run.step2)[d]
        local p = index and pose("walk", index, mirror)
        if p then return p end
      end
    end
    local index = (step == 0 and STAND or step == 1 and STEP1 or STEP2)[dir] or 0
    return pose(kind == "bike" and "bike" or "walk", index, mirror)
  end

  local function fishPose(dir, at)
    dir = dir or "down"
    return pose("fishing", FISH[dir] + min(3, math.max(0, at)), dir == "right")
  end

  local function fieldMovePose(tick)
    local sheet = loadSheet("fieldMove")
    if not sheet then return nil end
    return pose("fieldMove", min(sheet.count - 1, floor((tick or 0) * sheet.count / 11)), false)
  end

  -- The back pic frame for a throw that started `seconds` ago (nil: not
  -- throwing), or the still frame
  local function backPose(seconds)
    local sheet = loadSheet("back")
    if not sheet then return nil end
    local anim = BACK[sheet.layout]
    if not seconds then return pose("back", anim.idle, false) end
    local at, t = anim.throw[#anim.throw][1], seconds * 60
    for _, step in ipairs(anim.throw) do
      if t < step[2] then at = step[1]; break end
      t = t - step[2]
    end
    return pose("back", at, false)
  end

  -- The trainer card portrait: the look's front pic in the box the game's
  -- own portrait fills, feet on its bottom edge, centred on its drawing
  local function bounds(data)
    local w, h = data:getDimensions()
    local x0, y0, x1, y1 = w, h, -1, -1
    for y = 0, h - 1 do
      for x = 0, w - 1 do
        local _, _, _, a = data:getPixel(x, y)
        if a > 0 then
          if x < x0 then x0 = x end
          if x > x1 then x1 = x end
          if y < y0 then y0 = y end
          if y > y1 then y1 = y end
        end
      end
    end
    if x1 < 0 then return nil end
    return x0, y0, x1, y1
  end
  local function portrait(native)
    local front = loadSheet("front")
    if not front then return nil end
    local w, h = native:getDimensions()
    local canvas = love.graphics.newCanvas(w, h)
    love.graphics.push("all")
    love.graphics.reset()
    love.graphics.setCanvas(canvas)
    love.graphics.clear(0, 0, 0, 0)
    love.graphics.draw(native)
    love.graphics.pop()
    local nativeData = canvas:newImageData()
    canvas:release()
    local bx0, by0, bx1, by1 = bounds(nativeData)
    local fx0, fy0, fx1, fy1 = bounds(front.data)
    if not bx0 or not fx0 then return nil end
    local out = love.image.newImageData(w, h)
    local left = floor((bx0 + bx1) / 2) - floor((fx0 + fx1) / 2)
    local top = by1 - fy1
    for y = fy0, fy1 do
      for x = fx0, fx1 do
        local tx, ty = left + x, top + y
        if tx >= bx0 and tx <= bx1 and ty >= by0 and ty <= by1 then
          local r, g, b, a = front.data:getPixel(x, y)
          if a > 0 then out:setPixel(tx, ty, r, g, b, a) end
        end
      end
    end
    local image = love.graphics.newImage(out)
    image:setFilter("nearest", "nearest")
    return image
  end

  -- Is this look drawn over this player? A boy or girl look only over
  -- that player, unless GENDER is MY SAVE; an enby look over both.
  local function refresh()
    local sel = selection()
    local id = sel and (sel.key .. "|" .. table.concat(sel.chain, ",") .. "|" .. tostring(sel.fitSave)) or ""
    if id ~= currentId then
      currentId, current, sheets, poses = id, sel, {}, {}
      if sel then mod.log:info("DS: %s for %s", sel.key, family.label) end
    end
    return current
  end
  local function replaces(female)
    local sel = refresh()
    if not sel then return false end
    if sel.fitSave or sel.genderMode == "enby" then return true end
    return (sel.genderMode == "girl") == (female == true)
  end

  -- Only while this mod runs in the game on screen
  local DSHost = engine("src.mods.DSHost")
  local function game()
    local g = DSHost and DSHost.game()
    local loader = g and g.mods
    if not (loader and type(loader.mods) == "table" and loader.mods[mod.id]) then return nil end
    return g
  end

  local DSSprites = engine("src.mods.DSSprites")

  -- HeartGold and SoulSilver
  -- --------------------------------------------------
  if family.id == "hgss" then
    local function female(g) return g.player and g.player.sprite == 97 end
    hook(DSSprites, "picture", function(original, id, dir, frame, tick)
      local g = game()
      if g and g.player then
        local kind = HGSS_SPRITES[female(g) and "female" or "male"][tonumber(id)]
        if kind and replaces(female(g)) then
          local p
          if kind == "fishing" then p = fishPose(dir, floor((tick or 0) / 4))
          elseif kind == "fieldMove" then p = fieldMovePose(tick)
          else p = walkPose(kind, dir, frame, tick, kind == "walk" and tick ~= nil) end
          if p then return p end
        end
      end
      return original(id, dir, frame, tick)
    end)

    local Trainer = engine("src.core.game4.battle.Trainer")
    -- Trainer.back(cart, trainer, time, slide, following): the player's
    -- pose is class 0 for Ethan, 1 for Lyra (battle/Encounter.lua:206).
    -- The game's 80x80 pic stands centred on x 64 (+ slide, - 5 a tick
    -- while throwing), feet at y 152.
    hook(Trainer, "back", function(original, cart, trainer, time, slide, following)
      local g = game()
      if g and g.player and type(trainer) == "table"
          and trainer.class == (female(g) and 1 or 0) and replaces(female(g)) then
        local p = backPose(trainer.throw and time or nil)
        if p then
          local ticks = floor((time or 0) * 30 + 1e-6)
          local x = 64 + (slide or 0) - 5 * ticks
          love.graphics.draw(p.image, floor(x - p.width / 2), 152 - p.height)
          return
        end
      end
      return original(cart, trainer, time, slide, following)
    end)

    local TrainerCard = engine("src.core.game4.TrainerCard")
    hook(TrainerCard, "drawLower", function(original, self, ...)
      local g = game()
      local card = type(self) == "table" and type(self.art) == "table" and self.art.card
      if g and card and self.player == g.player and card.portrait and replaces(female(g)) then
        if card.emeraldLens ~= currentId then
          card.nativePortrait = card.nativePortrait or card.portrait
          card.portrait = portrait(card.nativePortrait) or card.nativePortrait
          card.emeraldLens = currentId
        end
      elseif card and card.nativePortrait and card.emeraldLens then
        card.portrait, card.emeraldLens = card.nativePortrait, nil
      end
      return original(self, ...)
    end)
  end

  -- Black and White
  -- --------------------------------------------------
  if family.id == "bw" then
    local function female(g) return g.player and g.player.gender == "girl" end
    hook(DSSprites, "look", function(original, texture, ...)
      local g = game()
      if g and g.player then
        local kind = BW_TEXTURES[female(g) and "female" or "male"][tonumber(texture)]
        if kind and replaces(female(g)) and loadSheet(kind == "surf" and "surf" or kind == "bike" and "bike" or "walk") then
          return SENTINEL .. kind
        end
      end
      return original(texture, ...)
    end)
    hook(DSSprites, "picture", function(original, id, dir, frame, tick)
      if type(id) == "string" and id:sub(1, #SENTINEL) == SENTINEL then
        local p = walkPose(id:sub(#SENTINEL + 1), dir, frame, nil, false)
        if p then return p end
        return nil
      end
      return original(id, dir, frame, tick)
    end)

    local Fishing = engine("src.core.game5.field.Fishing")
    hook(Fishing, "sprite", function(original, scene, p, time, ...)
      local a, b = original(scene, p, time, ...)
      local g = game()
      if a and g and replaces(female(g)) and scene and scene.field and scene.field.fishing then
        local frame = Fishing.frame(scene.field.fishing, time) or 0
        local art = fishPose(p.dir, frame)
        if art then
          a.picture = function() return art end
        end
      end
      return a, b
    end)

    local Art = engine("src.core.game5.battle.Art")
    -- Art:sprite(id, x, y, scale, time, back, bottom, ...): the player's
    -- back is "boy" or "girl" (battle/View.lua:94), drawn from its feet;
    -- time counts from the throw. Twice the Gen 3 size, as the DS pics
    -- are bigger.
    hook(Art, "sprite", function(original, self, id, x, y, scale, time, back, bottom, ...)
      local g = game()
      if g and back and (id == "boy" or id == "girl") and id == (female(g) and "girl" or "boy")
          and replaces(female(g)) then
        local p = backPose((time or 0) > 0 and time or nil)
        if p then
          local s = (scale or 1) * 2
          love.graphics.draw(p.image, floor(x + 0.5), floor(y + 0.5), 0, s, s,
            p.width / 2, bottom and p.height or p.height / 2)
          return
        end
      end
      return original(self, id, x, y, scale, time, back, bottom, ...)
    end)

    local Card = engine("src.core.game5.menu.TrainerCard")
    hook(Card, "draw", function(original, g2, ...)
      local g = game()
      local a = type(g2) == "table" and type(g2.service) == "table" and g2.service.art
      if g and a and a.portrait and replaces(female(g)) then
        if a.emeraldLens ~= currentId then
          a.nativePortrait = a.nativePortrait or a.portrait
          a.portrait = portrait(a.nativePortrait) or a.nativePortrait
          a.emeraldLens = currentId
        end
      elseif a and a.nativePortrait and a.emeraldLens then
        a.portrait, a.emeraldLens = a.nativePortrait, nil
      end
      return original(g2, ...)
    end)
  end

  return { refresh = refresh }
end

return ds
