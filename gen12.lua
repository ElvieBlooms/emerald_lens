-- Gen 3 and 4 looks in Red/Blue/Yellow and Gold/Silver/Crystal
-- A look's gen3/ sheets, laid out for the Game Boy games' player: walking
-- (both of Gen 3's steps, so art that isn't symmetrical doesn't flip
-- sides), biking, surfing on the look's (or the SURF row's) Pokemon,
-- fishing, the battle pics and the trainer card. The rival (Blue or
-- Silver) can wear a look too: battle pics and walking sprite. Nothing is
-- written to disk: each sheet is built when it's first drawn.
--
-- Gen 1/2 draw the player with a SpriteRenderer, so this swaps in its own
-- renderers while the player is drawn and puts them back after. Sheets
-- are full colour (gbaArt), so no Game Boy palette touches them. -Elvie
-- --------------------------------------------------

local gen12 = {}

-- Each family's sheets: { width, height, frames }; wide sheets (32 across
-- for a 16-wide one) are fine too. Back pics: the frame that stands
-- still (FR/LG's first, R/S/E's last). -Elvie
local SHEETS = {
  frlg = { walk = { 16, 32, 20 }, bike = { 32, 32, 9 }, surf = { 16, 32, 12 }, fishing = { 32, 32, 12 },
           front = { 64, 64, 1 }, back = { 64, 64, 5 }, surfBlob = { 32, 32, 6 }, surfOverlay = { 32, 32, 3 },
           rivalEarly = { 64, 64, 1 }, rivalLate = { 64, 64, 1 }, rivalChampion = { 64, 64, 1 } },
  rse  = { walk = { 16, 32, 18 }, bike = { 32, 32, 9 }, surf = { 32, 32, 12 }, fishing = { 32, 32, 12 },
           front = { 64, 64, 1 }, back = { 64, 64, 4 }, surfBlob = { 32, 32, 3 }, surfOverlay = { 32, 32, 3 } },
}
local BACK_IDLE = { frlg = 0, rse = 3 }
-- The blob's frame per facing (down, up, left): FR/LG has two bob frames each -Elvie
local BLOB_FRAME = { frlg = { 0, 2, 4 }, rse = { 0, 1, 2 } }

-- Game Boy order: stand down, up, left, then a step each (the engine's
-- STAND and WALK), then the other step each, which only this file draws.
-- Gen 3 order: stand down, up, left, then two steps each. -Elvie
local WALK_ORDER = { 0, 1, 2, 3, 5, 7, 4, 6, 8 }
local SECOND_STEP = { down = 6, up = 7, left = 8, right = 8 }
local STAND = { down = 0, up = 1, left = 2, right = 2 }
-- fishing.png: four frames a facing (left, up, down); the fourth has the
-- line out, so that's the one held while fishing -Elvie
local FISH_FRAME = { left = 3, right = 3, up = 7, down = 11 }

-- The rival: its battle pics per trainer record, the Gen 3 file each one
-- comes from (else front.png), and its overworld sprite. Gen 1:
-- OPP_RIVAL1-3 in data.trainers and SPRITE_BLUE; Gen 2: RIVAL1-2 in
-- data.gen2Trainers.classes and SPRITE_RIVAL, as Crystal Lens does.
local RIVAL = {
  [1] = { pics = { { "OPP_RIVAL1", "rivalEarly" }, { "OPP_RIVAL2", "rivalLate" }, { "OPP_RIVAL3", "rivalChampion" } },
          sprite = "SPRITE_BLUE" },
  [2] = { pics = { { "RIVAL1", "rivalEarly" }, { "RIVAL2", "rivalLate" } }, sprite = "SPRITE_RIVAL" },
}
-- An opponent's pic box is 7x7 tiles in both generations
local PIC_BOX = 56
-- The Gen 2 trainer card's portrait box: 5x7 tiles at tile (14, 1)
local CARD_X, CARD_Y, CARD_W, CARD_H = 14 * 8, 1 * 8, 40, 56

local function engine(name)
  local ok, m = pcall(require, name)
  return ok and m or nil
end

local function cleanKey(s)
  return (tostring(s):gsub("%W", "_"))
end

-- The fixed path a look's battle back is published at, so its scale can
-- be registered while the mod loads
function gen12.backPath(modId, key)
  return ("mods/%s/live/back/%s.png"):format(modId or "emerald_lens", cleanKey(key))
end

-- Game Boy looks' battle pics are their own files (Crystal Lens's), colour
-- first; the grey ones take the game's palette
local GB_PICS = { front = { "frontColor.png", "front.png" }, back = { "backColor.png", "back.png" } }

-- opts: lookKeys (every look this family offers, for the back scales),
-- gameBoy ([key] = true for the Game Boy looks among them) and spritesDir,
-- pikachuKit (a surf kit folder for Yellow's surfing Pikachu), ownCard
-- (draw the Gen 2 trainer card portrait; off while Crystal Lens leads,
-- since it draws the card itself), ownText (word the player's lines for
-- a girl or enby look; off while Crystal Lens leads, since it does that)
function gen12.init(mod, ctx, family, opts)
  opts = opts or {}
  local okGb, gameboy = pcall(require, "mods.emerald_lens.gameboy")
  if not okGb then gameboy = nil end
  -- A Game Boy look's file, under the name its meta.json gives it
  local function gbFile(rel)
    return gameboy and gameboy.resolve(mod, rel) or rel
  end
  local okCross, crossgame = pcall(require, "mods.emerald_lens.crossgame")
  if not okCross then crossgame = nil end
  local okG3, gen3 = pcall(require, "mods.emerald_lens.gen3")
  if not okG3 then gen3 = nil end
  if not (love and love.graphics and love.image) then return nil end
  local GameVersion = engine("src.core.GameVersion")
  local Assets = engine("src.render.Assets")
  local SpriteRenderer = engine("src.render.SpriteRenderer")
  if not (GameVersion and Assets and SpriteRenderer and type(Assets.compose) == "function") then
    mod.log:info("this gen1recomp build can't draw Gen 3 looks in Game Boy games; skipping")
    return nil
  end
  local gen = GameVersion.generation(GameVersion.get())
  local PaletteFX = engine("src.render.PaletteFX")

  local warned = {}
  local function warnOnce(key, fmt, ...)
    if warned[key] then return end
    warned[key] = true
    mod.log:info(fmt, ...)
  end

  -- The current choice -Elvie
  local bases = {} -- { dir, layout, top } in fallback order; top is the look folder itself
  local surfFolders = {} -- the SURF row's Pokemon, by layout
  local pikaFolders = {} -- Yellow's surfing Pikachu
  local slots = {} -- [gender] = true for the save genders this look replaces
  local lookKey -- the selected look, for the back pic's fixed path
  local live -- built renderers and pic paths, or nil for none
  local serial = 0

  -- A Game Boy look (Crystal Lens's files) is its folder itself, laid out
  -- for each art family by gameboy.lua, the same as in the Gen 3 games
  local function basesOf(newCtx)
    local list = {}
    local gb = type(newCtx.gameBoy) == "table" and newCtx.gameBoy or {}
    for _, key in ipairs(newCtx.folderKeys or {}) do
      local top = newCtx.spritesDir .. "/" .. key .. "/"
      for _, layout in ipairs(family.art) do
        if gb[key] then
          list[#list + 1] = { dir = top, layout = layout, top = top, gameBoy = true }
        else
          list[#list + 1] = { dir = top .. "gen3/" .. layout .. "/", layout = layout, top = top }
        end
      end
    end
    return list
  end

  -- First folder whose copy of file is the right size, sheet by sheet;
  -- the sixth value is how many rows hang below the feet (Game Boy
  -- fishing frames) -Elvie
  -- BIG: the sheets that may come with bigger frames (gen3.bigFrames)
  local BIG = { walk = true, bike = true, fishing = true, surf = true }
  local function loadSheet(name, list)
    for _, base in ipairs(list or bases) do
      local size = SHEETS[base.layout][name]
      local rel = base.dir .. name .. ".png"
      if size and base.gameBoy then
        local file = name .. ".png"
        local ok, data = false, nil
        if gameboy and gameboy.has(mod, base.dir, file) then ok, data = pcall(gameboy.load, mod, base.dir, file, base.layout) end
        if ok and data then
          local drop = gameboy.DROP and gameboy.DROP[file] or 0
          local w, h = data:getDimensions()
          if (w == size[1] or (size[1] == 16 and w == 32)) and h == (size[2] + drop) * size[3] then
            return data, base.layout, w, size[2] + drop, base.dir, drop
          end
        end
      elseif size and not mod.assets:info(rel) and crossgame and crossgame.isBase(base.dir) then
        -- a player from the Gen 3 games, read from that game (crossgame.lua)
        local file = name .. ".png"
        local ok, data = false, nil
        if crossgame.has(mod, base.dir, file, base.layout) then ok, data = pcall(crossgame.load, mod, base.dir, file, base.layout) end
        if ok and data then
          local w, h = data:getDimensions()
          if (w == size[1] or (size[1] == 16 and w == 32)) and h == size[2] * size[3] then
            return data, base.layout, w, size[2], base.dir, 0
          end
        end
      elseif size and mod.assets:info(rel) then
        local ok, data = pcall(love.image.newImageData, mod.assets:path(rel))
        if ok and data then
          local w, h = data:getDimensions()
          if (w == size[1] or (size[1] == 16 and w == 32)) and h == size[2] * size[3] then
            return data, base.layout, w, size[2], base.dir, 0
          end
          local frameH, below
          if BIG[name] and gen3 and gen3.bigFrames then
            frameH, below = gen3.bigFrames(mod, base.dir, name .. ".png", w, h, size[1], size[2], size[3])
          end
          if frameH then return data, base.layout, w, frameH, base.dir, below end
          warnOnce(rel, "%s is %dx%d but needs %dx%d; skipping it", rel, w, h, size[1], size[2] * size[3])
        else
          warnOnce(rel, "could not load %s; skipping it", rel)
        end
      end
    end
    return nil
  end

  -- frames picked from a sheet, one under another -Elvie
  local function pick(src, w, h, order)
    local out = love.image.newImageData(w, h * #order)
    for i, from in ipairs(order) do out:paste(src, 0, (i - 1) * h, 0, from * h, w, h) end
    return out
  end

  -- A virtual image path the engine loads through Assets.compose. A new
  -- path each time the look changes, so nothing cached keeps the old one. -Elvie
  local function publish(name, data, path)
    path = path or ("mods/%s/live/%d/%s.png"):format(mod.id or "emerald_lens", serial, name)
    Assets.compose(path, function() return data end)
    return path
  end

  -- frameFor(facing, walkPhase, stepFlip): which frame to draw for a pose,
  -- or nil for the engine's own choice
  local function framesBy(r, frameFor)
    local draw = SpriteRenderer.draw
    r.draw = function(self, px, py, camX, camY, facing, walkPhase, stepFlip, topHalf, forceFlip, frameOverride, oamRow)
      local frame = frameFor(facing, walkPhase, stepFlip)
      if frame then
        return draw(self, px, py, camX, camY, facing, walkPhase, stepFlip, nil, facing == "right", frame, oamRow)
      end
      return draw(self, px, py, camX, camY, facing, walkPhase, stepFlip, topHalf, forceFlip, frameOverride, oamRow)
    end
  end

  -- The Game Boy mirrors a step for the next one; Gen 3 and 4 art isn't
  -- symmetrical, so the hair and bags swap sides. The other step instead.
  local function secondStep(facing, walkPhase, stepFlip)
    if walkPhase == 1 and stepFlip then return SECOND_STEP[facing] end
    return nil
  end

  local function renderer(name, data, w, h, n, rOpts)
    rOpts = rOpts or {}
    local def = { id = "EMERALD_LENS_" .. name:upper(), image = publish(name, data), frames = n, walker = true,
      frameWidth = w, frameHeight = h, anchorX = rOpts.anchorX, anchorY = rOpts.anchorY, gbaArt = true }
    local ok, r = pcall(SpriteRenderer.new, def, "player")
    if not ok then
      warnOnce("renderer" .. name, "couldn't set up the %s sheet: %s", name, tostring(r))
      return nil
    end
    if rOpts.frameFor then framesBy(r, rOpts.frameFor) end
    -- drawTile does nothing, so the Game Boy fishing pose and rod tiles
    -- don't land on top -Elvie
    r.drawTile = function() end
    return r
  end

  -- below: rows under the feet in bigger frames, so they stand on the tile
  local function walker(name, src, w, h, below)
    return renderer(name, pick(src, w, h, WALK_ORDER), w, h, #WALK_ORDER,
      { frameFor = secondStep, anchorY = h - (below or 0) })
  end

  -- Rider offsets from surfBlob.json, read the same way as gen3.lua's -Elvie
  local function riderOffsets(folder)
    local ok, text = pcall(mod.read, mod, folder .. "surfBlob.json")
    if not ok or type(text) ~= "string" then return nil end
    local list = text:match('"player"%s*:%s*(%b[])')
    if not list then return nil end
    -- whole JSON numbers (1.5, -2.0, 1e1 too), rounded to pixels -Elvie
    local n = {}
    for v in list:gmatch("[^,%s%[%]]+") do
      local num = tonumber(v)
      if not num then n = nil; break end
      n[#n + 1] = math.floor(num + 0.5)
    end
    if n and #n == 2 then return { { n[1], n[2] }, { n[1], n[2] }, { n[1], n[2] } } end
    if n and #n == 6 then return { { n[1], n[2] }, { n[3], n[4] }, { n[5], n[6] } } end
    warnOnce(folder .. "surfBlob.json", "%ssurfBlob.json: \"player\" needs 2 or 6 numbers; ignoring it", folder)
    return nil
  end

  -- Surfing: the Pokemon (the SURF row's, else the look's surf blob) with
  -- the rider on it and its front parts over them, one frame per facing.
  -- The blob sits 8 left and 8 up of the tile as in Gen 3, so a frame is
  -- 32 wide and 40 tall with the tile's foot point at (16, 32). No blob,
  -- no surfing sheet: the game's own Seel or Lapras shows. kit: the
  -- folders to take the Pokemon from first.
  -- A bigger surf.png (gen3.bigFrames) makes the frame bigger to match,
  -- with the tile's foot point moved along.
  local SURF_W, SURF_H = 32, 40
  local function surfSheet(name, kit)
    local rider, _, rw, rh, _, rb = loadSheet("surf")
    if not rider then return nil end
    local blob, blobLayout, _, _, folder = loadSheet("surfBlob", kit)
    if not blob and kit ~= pikaFolders then blob, blobLayout, _, _, folder = loadSheet("surfBlob") end
    if not blob then return nil end
    local over = loadSheet("surfOverlay", { { dir = folder, layout = blobLayout } })
    local offsets = riderOffsets(folder) or {}
    rh, rb = rh or 32, rb or 0
    local T = math.max(0, rh - rb - 32)
    local W, H = math.max(SURF_W, rw), math.max(SURF_H, 32 + rb) + T
    local bx = (W - 32) / 2
    local out = love.image.newImageData(W, H * 3)
    -- dx, dy inside the frame; anything past its edges is cut -Elvie
    local function put(src, sx, sy, w, h, top, dx, dy)
      for y = 0, h - 1 do
        for x = 0, w - 1 do
          local r, g, b, a = src:getPixel(sx + x, sy + y)
          local px, py = dx + x, dy + y
          if a > 0 and px >= 0 and px < W and py >= 0 and py < H then out:setPixel(px, top + py, r, g, b, a) end
        end
      end
    end
    for facing = 0, 2 do
      local top = facing * H
      put(blob, 0, BLOB_FRAME[blobLayout][facing + 1] * 32, 32, 32, top, bx, 8 + T)
      local o = offsets[facing + 1] or { 0, 0 }
      put(rider, 0, facing * rh, rw, rh, top, (W - rw) / 2 + o[1], 32 + T - (rh - rb) + o[2])
      if over then put(over, 0, facing * 32, 32, 32, top, bx, 8 + T) end
    end
    return renderer(name, out, W, H, 3, { anchorX = W / 2, anchorY = 32 + T,
      frameFor = function(facing) return STAND[facing] end })
  end

  -- The opaque part of a picture: x, y, w, h (nil if it's all clear)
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
    return x0, y0, x1 - x0 + 1, y1 - y0 + 1
  end

  -- A picture fitted into a w x h box: the opaque part centred, standing
  -- on the bottom edge, made smaller only if it doesn't fit
  local function fitBox(src, w, h)
    local bx, by, bw, bh = bounds(src)
    local out = love.image.newImageData(w, h)
    if not bx then return out end
    local scale = math.min(1, w / bw, h / bh)
    local dw, dh = math.max(1, math.floor(bw * scale)), math.max(1, math.floor(bh * scale))
    local ox, oy = math.floor((w - dw) / 2), h - dh
    for y = 0, dh - 1 do
      for x = 0, dw - 1 do
        local sx = bx + math.min(bw - 1, math.floor(x / scale))
        local sy = by + math.min(bh - 1, math.floor(y / scale))
        out:setPixel(ox + x, oy + y, src:getPixel(sx, sy))
      end
    end
    return out
  end

  -- A front pic with no file of its own (a player read from the DS
  -- games) is written to the mod's cache, so it has a path to open
  local playerFiles = {}
  local function frontFile(data)
    local cache = type(mod.cache) == "table" and mod.cache or nil
    if not cache then return nil end
    for _, rel in ipairs(playerFiles) do pcall(cache.delete, cache, rel) end
    playerFiles = {}
    local okE, encoded = pcall(function() return data:encode("png"):getString() end)
    if not okE then return nil end
    local rel = ("player/%d_front.png"):format(serial)
    local ok, done = pcall(cache.write, cache, rel, encoded)
    if not (ok and done) then return nil end
    playerFiles[1] = rel
    return ("mod_cache/%s/%s"):format(mod.id or "emerald_lens", rel)
  end

  -- The front pic is the look's own front.png file: the trainer card,
  -- Oak's intro and the Hall of Fame open the path as a file. The back is
  -- one frame of a strip, so it's built (battles load through Assets), at
  -- the look's fixed path.
  -- A Game Boy look's pics are its own files, at their own size, as
  -- Crystal Lens shows them. Returns the path and whether it's in colour.
  local function picOf(name)
    for _, base in ipairs(bases) do
      if base.gameBoy then
        for _, file in ipairs(GB_PICS[name]) do
          local rel = gbFile(base.dir .. file)
          if mod.assets:info(rel) then
            local path, colour = mod.assets:path(rel), file:find("Color") ~= nil
            -- a pic with see-through inside the trainer (a Crystal Clear
            -- import) gets it filled white, as a copy
            local ok, data = pcall(love.image.newImageData, path)
            if ok and data and gameboy and gameboy.fillHoles(data, name == "back") > 0 then
              if name == "front" then return frontFile(data) or path, colour end
              return publish(name, data, lookKey and gen12.backPath(mod.id, lookKey) or nil), colour
            end
            return path, colour
          end
        end
      else
        local src, layout, _, _, dir = loadSheet(name, { base })
        if src then
          if name == "front" then
            if mod.assets:info(dir .. "front.png") then return mod.assets:path(dir .. "front.png"), true end
            local path = frontFile(src)
            if path then return path, true end
            return publish(name, src), true
          end
          local out = love.image.newImageData(64, 64)
          out:paste(src, 0, 0, 0, BACK_IDLE[layout] * 64, 64, 64)
          return publish(name, out, lookKey and gen12.backPath(mod.id, lookKey) or nil), true
        end
      end
    end
    return nil
  end

  -- The Gen 2 trainer card portrait: a folder's own Crystal Lens
  -- trainerCardColor.png or trainerCard.png (40x56) first, through the
  -- chain, else the front pic fitted into the box
  local function cardOf()
    for _, base in ipairs(bases) do
      for _, file in ipairs({ "trainerCardColor.png", "trainerCard.png" }) do
        local rel = base.gameBoy and gbFile(base.top .. file) or base.top .. file
        if mod.assets:info(rel) then
          local ok, data = pcall(love.image.newImageData, mod.assets:path(rel))
          if ok and data then return fitBox(data, CARD_W, CARD_H) end
        end
      end
    end
    local front = loadSheet("front")
    return front and fitBox(front, CARD_W, CARD_H) or nil
  end

  -- The front pic at 1/k size, in a 56x56 frame like the game's shrink
  -- pics (gfx/player/shrink1.png, shrink2.png), bottom-centred
  local function shrunk(front, k)
    local fw, fh = front:getDimensions()
    local w, h = math.floor(fw / k), math.floor(fh / k)
    local out = love.image.newImageData(56, 56)
    local ox, oy = math.floor((56 - w) / 2), 56 - h
    for y = 0, h - 1 do
      for x = 0, w - 1 do
        out:setPixel(ox + x, oy + y, front:getPixel(x * k, y * k))
      end
    end
    local img = love.graphics.newImage(out)
    img:setFilter("nearest", "nearest")
    return img
  end

  -- The standing frame facing down, with where its feet are
  local function standing(walk, w, h)
    local frame = love.image.newImageData(w, h)
    frame:paste(walk, 0, 0, 0, 0, w, h)
    local feet = h - 1
    for y = h - 1, 0, -1 do
      local found = false
      for x = 0, w - 1 do
        local _, _, _, a = frame:getPixel(x, y)
        if a > 0 then found = true break end
      end
      if found then feet = y break end
    end
    local img = love.graphics.newImage(frame)
    img:setFilter("nearest", "nearest")
    return { image = img, w = w, h = h, feet = feet }
  end

  local function build()
    if #bases == 0 then return nil end
    serial = serial + 1
    local out = {}
    local walk, _, ww, wh, _, wBelow = loadSheet("walk")
    if walk then out.walk = walker("walk", walk, ww, wh, wBelow) end
    local bike, _, bw, bh, _, bBelow = loadSheet("bike")
    if bike then out.bike = walker("bike", bike, bw, bh, bBelow) end
    out.surf = surfSheet("surf", surfFolders)
    if #pikaFolders > 0 then out.surfPika = surfSheet("surfPika", pikaFolders) end
    local fish, _, fw, fh, _, drop = loadSheet("fishing")
    if fish then
      out.fish = renderer("fishing", pick(fish, fw, fh, { FISH_FRAME.down, FISH_FRAME.up, FISH_FRAME.left }),
        fw, fh, 3, { anchorY = fh - (drop or 0), frameFor = function(facing) return STAND[facing] end })
    end
    out.front, out.frontColour = picOf("front")
    if gen == 1 then
      -- Oak's intro ends by shrinking the player's pic into the walking
      -- sprite (OakSpeech's shrink): the look's own, both steps of it
      local front = loadSheet("front")
      if front then out.shrink1, out.shrink2 = shrunk(front, 2), shrunk(front, 4) end
      if walk then out.introWalk = standing(walk, ww, wh) end
    end
    -- the naming screen's header icon (Gen 2), standing facing down
    if gen == 2 and walk then out.nameIcon = standing(walk, ww, wh) end
    out.back, out.backColour = picOf("back")
    local card = cardOf()
    if card then
      local ok, img = pcall(love.graphics.newImage, card)
      if ok and img then
        img:setFilter("nearest", "nearest")
        out.card = img
      end
    end
    return out
  end

  local function liveGame()
    local ok, g = pcall(function() return mod.game end)
    return ok and type(g) == "table" and g or nil
  end

  -- A game with a girl to play (Crystal's Kris) -Elvie
  local function hasKris()
    local game = liveGame()
    local data = game and game.data
    local sprites = type(data) == "table" and (data.gen2Sprites or data.sprites)
    return type(sprites) == "table" and sprites.SPRITE_KRIS ~= nil
  end

  -- Whether the look stands in for this save's player: always with one
  -- player to pick (Gen 1, Gold/Silver); with Kris, the look's gender, or
  -- either with GENDER on MY SAVE. female: true for a Kris save. -Elvie
  local function replaces(female)
    if not hasKris() then return true end
    return slots[female and "female" or "male"] == true
  end

  local function saveFemale()
    local game = liveGame()
    -- Gen 2 keeps it at save.player.gender (World:playerGender) -Elvie
    local save = game and type(game.save) == "table" and game.save
    local g = save and type(save.player) == "table" and save.player.gender or nil
    return g == "female"
  end

  -- Gen 1 battle backs draw at twice the size unless battle_sprite_scales
  -- says otherwise, so each look's back is registered at 1x while the mod
  -- loads, at its fixed path (Gen 2 backs are 1x already)
  if gen == 1 and mod.content and mod.content.battle_sprite_scales then
    local scales = mod.content.battle_sprite_scales
    for _, key in ipairs(opts.lookKeys or {}) do
      if opts.gameBoy and opts.gameBoy[key] then
        -- a Game Boy look's own back files, 1x as Crystal Lens has them
        for _, file in ipairs(GB_PICS.back) do
          local rel = gbFile((opts.spritesDir or "assets/sprites") .. "/" .. key .. "/" .. file)
          if mod.assets:info(rel) then
            pcall(scales.register, scales, "emerald_lens_back_" .. cleanKey(key .. "_" .. file),
              { path = mod.assets:path(rel), scale = 1 })
          end
        end
        -- and its filled copy, if it needs one
        pcall(scales.register, scales, "emerald_lens_back_" .. cleanKey(key), { path = gen12.backPath(mod.id, key), scale = 1 })
      else
        pcall(scales.register, scales, "emerald_lens_back_" .. cleanKey(key), { path = gen12.backPath(mod.id, key), scale = 1 })
      end
    end
  end

  -- Gen 1 draws the rod apart from the player, from field.overworldFx;
  -- with our fishing frames (which hold their own rod) it's left out -Elvie
  local savedFx
  local function setRod()
    if gen ~= 1 then return end
    local game = liveGame()
    local field = game and type(game.data) == "table" and game.data.field
    if type(field) ~= "table" or type(field.overworldFx) ~= "table" then return end
    if live and live.fish then
      if not savedFx then
        savedFx = field.overworldFx
        local copy = {}
        for k, v in pairs(savedFx) do copy[k] = v end
        copy.fishingRod = nil
        field.overworldFx = copy
      end
    elseif savedFx then
      field.overworldFx = savedFx
      savedFx = nil
    end
  end

  -- The rival
  -- Written into the game's own trainer and sprite records, keeping what
  -- was there to put back. Putting back then writing again is safe to
  -- repeat, and a new game's records are new tables, so nothing old is
  -- carried over. The walking sprite changes on the next map, since the
  -- game sets up who's on a map as you enter it.
  -- --------------------------------------------------
  local rivalBases = {}
  local saved = {} -- [record] = { [field] = { value } }
  local function setField(record, field, value)
    saved[record] = saved[record] or {}
    if not saved[record][field] then saved[record][field] = { value = record[field] } end
    record[field] = value
  end
  local function restoreRival()
    for record, fields in pairs(saved) do
      for field, old in pairs(fields) do record[field] = old.value end
    end
    saved = {}
  end

  -- An opponent pic: fitted into the 7x7 box if it fits as it is, else
  -- the whole 64x64 (the box's own position keeps it on screen)
  local function opponentPic(src)
    local _, _, bw, bh = bounds(src)
    if bw and bw <= PIC_BOX and bh <= PIC_BOX then return fitBox(src, PIC_BOX, PIC_BOX) end
    return src
  end

  local rivalSerial = 0
  local rivalGender -- the rival look's genderMode, for its lines
  -- The rival's walk sheet as published, so the renderer the game makes
  -- for it walks with both steps like the player
  local rivalWalk
  local rivalIcon -- standing facing down, for the naming screen
  local newRenderer = SpriteRenderer.new
  SpriteRenderer.new = function(def, ...)
    local r = newRenderer(def, ...)
    if rivalWalk and type(def) == "table" and def.image == rivalWalk and type(r) == "table" then
      framesBy(r, secondStep)
    end
    return r
  end
  -- The rival's battle pics as files in this mod's cache folder: Oak's
  -- intro opens OPP_RIVAL1's pic as a file (newImage), so a composed pic
  -- left it showing the player. A new name each time, so nothing that
  -- loaded the last one keeps it; the last ones are removed.
  local rivalFiles = {}
  local function picFile(name, data, fallback)
    local cache = type(mod.cache) == "table" and mod.cache or nil
    local okE, encoded = pcall(function() return data:encode("png"):getString() end)
    if cache and okE then
      local rel = ("rival/%d_%s.png"):format(rivalSerial, name)
      local ok, done = pcall(cache.write, cache, rel, encoded)
      if ok and done then
        rivalFiles[#rivalFiles + 1] = rel
        return ("mod_cache/%s/%s"):format(mod.id or "emerald_lens", rel)
      end
    end
    return publish(name, data, fallback)
  end
  local function applyRival()
    restoreRival()
    rivalWalk, rivalIcon = nil, nil
    if #rivalBases == 0 then return end
    local game = liveGame()
    local data = game and game.data
    local spec = RIVAL[gen]
    if type(data) ~= "table" or not spec then return end
    -- he, she or they in the lines about the rival (rival_text.lua)
    if rivalGender then
      local n = require("mods.emerald_lens.rival_text").apply(data, gen, rivalGender, setField)
      mod.log:info("rival text (%s): %d lines reworded", rivalGender, n)
    end
    rivalSerial = rivalSerial + 1
    local tag = ("mods/%s/live/rival%d/"):format(mod.id or "emerald_lens", rivalSerial)
    for _, rel in ipairs(rivalFiles) do
      if type(mod.cache) == "table" then pcall(mod.cache.delete, mod.cache, rel) end
    end
    rivalFiles = {}
    local records = gen == 2 and type(data.gen2Trainers) == "table" and data.gen2Trainers.classes or data.trainers
    local front = loadSheet("front", rivalBases)
    for _, pair in ipairs(spec.pics) do
      local record = type(records) == "table" and records[pair[1]]
      local src = loadSheet(pair[2], rivalBases) or front
      if type(record) == "table" and src then
        setField(record, "pic", picFile(pair[2], opponentPic(src), tag .. pair[2] .. ".png"))
        setField(record, "trueColor", true)
      end
    end
    local sprites = gen == 2 and data.gen2Sprites or data.sprites
    local sprite = type(sprites) == "table" and sprites[spec.sprite]
    local walk, _, ww, wh, _, below = loadSheet("walk", rivalBases)
    if type(sprite) == "table" and walk then
      if below and below > 0 then setField(sprite, "anchorY", wh - below) end
      -- the Game Boy order, then the other step each way, which the rival's
      -- own renderer draws (SpriteRenderer.new below)
      local sheet = pick(walk, ww, wh, WALK_ORDER)
      rivalWalk = publish("rivalWalk", sheet, tag .. "walk.png")
      if gen == 2 then rivalIcon = standing(walk, ww, wh) end
      setField(sprite, "image", rivalWalk)
      setField(sprite, "frames", #WALK_ORDER)
      setField(sprite, "frameWidth", ww)
      setField(sprite, "frameHeight", wh)
      setField(sprite, "gbaArt", true)
    end
  end

  -- Drawing the player
  -- -----------------------------------------------
  -- what the player is riding right now, for the achievements: "surf",
  -- "pika" (Yellow's Pikachu) or nil
  local surfNow
  -- Gen 1: { x0, y0, x1, y1 } of a tall look above its own feet this frame
  local drawingPlayer, playerBox = false, nil
  -- the same sums as TileRenderer.feetStrip, for the part above the feet
  local function upperBody(sprite, px, py)
    local fw, fh = sprite.frameWidth or 16, sprite.frameHeight or 16
    if fh <= 16 then return nil end
    local x0 = math.floor(px + 8 - (sprite.anchorX or fw / 2))
    local top = math.floor(py + 12 - (sprite.anchorY or fh))
    return { x0, top, x0 + fw, top + fh - 8 }
  end
  -- Oak's intro (src/ui/OakSpeech.lua): the pic shrinks through
  -- shrinkPic1 and shrinkPic2 into the walking sprite. With a look on, it
  -- shrinks the look's own front pic, in its own colours, and ends on the
  -- look's standing frame
  if gen == 1 then
    local OakSpeech = engine("src.ui.OakSpeech")
    if OakSpeech and type(OakSpeech.new) == "function" then
      local new, update, draw = OakSpeech.new, OakSpeech.update, OakSpeech.draw
      OakSpeech.new = function(...)
        local speech = new(...)
        if type(speech) == "table" and live and live.shrink1 then
          speech.shrinkPic1, speech.shrinkPic2 = live.shrink1, live.shrink2
          speech.emeraldLensWalk = live.introWalk
        end
        return speech
      end
      if type(update) == "function" then
        OakSpeech.update = function(self, ...)
          local result = update(self, ...)
          -- the game draws its shrink pics in the screen's shades; ours keep
          -- their colours, like the full pic before them
          if self.shrink and self.pic and live
              and (self.pic == self.shrinkPic1 or self.pic == self.shrinkPic2)
              and self.shrinkPic1 == live.shrink1 then
            self.picTrueColor = true
          end
          return result
        end
      end
      if type(draw) == "function" then
        OakSpeech.draw = function(self, ...)
          local walk = self.walkVisible and self.emeraldLensWalk
          if not walk then return draw(self, ...) end
          self.walkVisible = false
          local ok, err = pcall(draw, self, ...)
          self.walkVisible = true
          if not ok then error(err, 0) end
          -- where the game's 16x16 sprite stands (64, 60), feet on its
          -- bottom row, fading to white with the screen
          local x = 64 + 8 - math.floor(walk.w / 2)
          local y = 60 + 15 - walk.feet
          love.graphics.setColor(1, 1, 1, self.fadeLevel and math.max(0, 1 - self.fadeLevel / 3) or 1)
          love.graphics.draw(walk.image, x, y)
          love.graphics.setColor(1, 1, 1, 1)
          if not self.fadeLevel then
            local okPF, PF = pcall(require, "src.render.PaletteFX")
            if okPF and type(PF.markTrueColor) == "function" then PF.markTrueColor(x, y, walk.w, walk.h) end
          end
        end
      end
    end
  end

  local dress -- set below for the running generation
  if gen == 1 then
    local Player = engine("src.world.Player")
    if Player and type(Player.draw) == "function" then
      -- Puts the look's sprites on the player, and gives back how to take
      -- them off again
      dress = function(self)
        local s1, s2, s3, s4 = self.sprite, self.bikeSprite, self.surfSprite, self.surfPikachuSprite
        self.sprite = (self.fishing and live.fish) or live.walk or s1
        self.bikeSprite = live.bike or s2
        self.surfSprite = live.surf or s3
        -- Yellow: surfing on Pikachu, the look rides it too
        if s4 and live.surfPika then self.surfPikachuSprite = live.surfPika end
        return function()
          self.sprite, self.bikeSprite, self.surfSprite, self.surfPikachuSprite = s1, s2, s3, s4
        end
      end
      local originalDraw = Player.draw
      Player.draw = function(self, ...)
        surfNow = self.surfing and (self.surfingPikachu and "pika" or "surf") or nil
        if not live then return originalDraw(self, ...) end
        local undress = dress(self)
        drawingPlayer = true
        local ok, err = pcall(originalDraw, self, ...)
        drawingPlayer = false
        undress()
        if not ok then error(err, 0) end
      end
      -- where the player is drawn this frame, read off the pose the draw
      -- itself asks for (pose moves the surf bob, so it's never called twice)
      local originalPose = Player.pose
      if type(originalPose) == "function" then
        Player.pose = function(self, ...)
          local sprite, px, py, a, b, c, d = originalPose(self, ...)
          if drawingPlayer and type(sprite) == "table" then playerBox = upperBody(sprite, px, py) end
          return sprite, px, py, a, b, c, d
        end
      end
    end
    -- Tall grass in Gen 1 is laid over every sprite's feet after all of
    -- them are drawn. A look taller than the Game Boy's 16 pixels reaches
    -- into the square above, so whoever stands there in grass (Yellow's
    -- Pikachu, following behind as you walk down) had their grass laid over
    -- the look's head. The grass now goes around the look above its own
    -- feet; its own grass still covers its feet.
    local Overworld = engine("src.world.OverworldController")
    local TileRenderer = engine("src.render.TileRenderer")
    if Overworld and type(Overworld.drawWorld) == "function" and TileRenderer then
      local originalWorld = Overworld.drawWorld
      Overworld.drawWorld = function(...)
        playerBox = nil
        return originalWorld(...)
      end
      for _, name in ipairs({ "drawStrip", "markStripRedraw" }) do
        local original = TileRenderer[name]
        if type(original) == "function" then
          TileRenderer[name] = function(self, x0, y0, x1, y1, ...)
            local box = live and playerBox
            if not box or x1 <= box[1] or x0 >= box[3] or y1 <= box[2] or y0 >= box[4] then
              return original(self, x0, y0, x1, y1, ...)
            end
            -- the strip minus the box: above, below, left and right of it
            local my0, my1 = math.max(y0, box[2]), math.min(y1, box[4])
            if y0 < box[2] then original(self, x0, y0, x1, box[2], ...) end
            if y1 > box[4] then original(self, x0, box[4], x1, y1, ...) end
            if x0 < box[1] then original(self, x0, my0, box[1], my1, ...) end
            if x1 > box[3] then original(self, box[3], my0, x1, my1, ...) end
          end
        end
      end
    end
  else
    local Player = engine("src.world.gen2.Player")
    if Player and type(Player.draw) == "function" then
      local KIND = { SPRITE_CHRIS = "walk", SPRITE_KRIS = "walk", SPRITE_CHRIS_BIKE = "bike",
        SPRITE_KRIS_BIKE = "bike", SPRITE_SURF = "surf" }
      dress = function(self)
        local id = live and type(self.spriteDef) == "table" and self.spriteDef.id
        local kind = id and KIND[id]
        local female = type(id) == "string" and id:find("KRIS") ~= nil
        if kind == "surf" then female = self.female end
        local r = kind and replaces(female) and ((self.fishing and self.fishSheet and live.fish) or live[kind])
        if not r then return nil end
        local before = self.sprite
        self.sprite = r
        return function() self.sprite = before end
      end
      local originalDraw = Player.draw
      Player.draw = function(self, ...)
        local id = type(self.spriteDef) == "table" and self.spriteDef.id
        surfNow = id == "SPRITE_SURF" and "surf" or nil
        local undress = live and dress(self)
        if not undress then return originalDraw(self, ...) end
        local ok, err = pcall(originalDraw, self, ...)
        undress()
        if not ok then error(err, 0) end
      end
      -- remember the save's gender for the surf sheet, which both share -Elvie
      local originalSet = Player.setSprite
      if type(originalSet) == "function" then
        Player.setSprite = function(self, def, ...)
          if type(def) == "table" and type(def.id) == "string" and KIND[def.id] == "walk" then
            self.female = def.id:find("KRIS") ~= nil
          end
          return originalSet(self, def, ...)
        end
      end
    end
  end

  -- A render pipeline that draws the world itself (Supervoxel69, say)
  -- reads the player's sprite off the player rather than through its
  -- draw, so the look is put on for the whole world draw too
  -- (Pipelines.drawWorld, called from OverworldController and the Gen 2
  -- World with ctx.state the world)
  -- Pipelines is shared by every game, so it's wrapped once and handed to
  -- this session, which only acts in its own generation.
  local Pipelines = engine("src.render.Pipelines")
  if Pipelines and type(Pipelines.drawWorld) == "function" then
    local state = rawget(Pipelines, "__emeraldLensGen12")
    if not state then
      state = { original = Pipelines.drawWorld }
      rawset(Pipelines, "__emeraldLensGen12", state)
      Pipelines.drawWorld = function(...)
        if state.handler then return state.handler(state.original, ...) end
        return state.original(...)
      end
    end
    state.handler = function(original, id, ctx, ...)
      local okGen, running = pcall(function() return GameVersion.generation(GameVersion.get()) end)
      running = okGen and running
      local player = running == gen and type(ctx) == "table" and type(ctx.state) == "table" and ctx.state.player
      local undress = live and dress and type(player) == "table" and dress(player)
      if not undress then return original(id, ctx, ...) end
      local ok, a, b, c = pcall(original, id, ctx, ...)
      undress()
      if not ok then error(a, 0) end
      return a, b, c
    end
  end

  -- Battle pics, Hall of Fame, trainer card: the engine's player.sprite
  -- hook, which both generations raise -Elvie
  if mod.hooks and type(mod.hooks.wrap) == "function" then
    mod.hooks:wrap("player.sprite", function(nextFn, path, hookCtx)
      path = nextFn(path, hookCtx)
      if not live or type(hookCtx) ~= "table" or hookCtx.demo or hookCtx.oakDemo then return path end
      if not replaces(saveFemale()) then return path end
      local back = hookCtx.side == "back"
      local mine = back and live.back or (hookCtx.side == "front" and live.front)
      if mine then
        hookCtx.trueColor = (back and live.backColour or (not back and live.frontColour)) and true or false
        return mine
      end
      return path
    end)
  end

  -- The Gen 2 trainer card draws its portrait from tiles, so with a look
  -- the card's drawPortrait paints the look's portrait instead, the way
  -- Crystal Lens does it
  local function drawCard()
    local card = live and live.card
    if not card or not replaces(saveFemale()) then return false end
    local w, h = card:getDimensions()
    local x, y = CARD_X + math.floor((CARD_W - w) / 2), CARD_Y + CARD_H - h
    if PaletteFX and type(PaletteFX.markTrueColor) == "function" then pcall(PaletteFX.markTrueColor, x, y, w, h) end
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(card, x, y)
    return true
  end
  -- This used to register a Gen2TrainerCard screen of its own, but the
  -- screens registry lets only one mod register a screen, and the second
  -- one's load fails. WoobOS 0.28 registers it for its own card, which
  -- took the whole mod down. Wrapping the card's drawPortrait leaves the
  -- screen to whoever wants it, and any card built from the game's own
  -- class still gets the look
  if gen == 2 and opts.ownCard then
    local okTc, TrainerCard = pcall(require, "src.ui.gen2.TrainerCard")
    if okTc and type(TrainerCard) == "table" and type(TrainerCard.drawPortrait) == "function" then
      -- wrapped once; each load hands it this load's drawCard
      TrainerCard.emeraldLensPortrait = drawCard
      if not TrainerCard.emeraldLensWrapped then
        local own = TrainerCard.drawPortrait
        TrainerCard.emeraldLensWrapped = true
        TrainerCard.drawPortrait = function(self, ...)
          local draw = TrainerCard.emeraldLensPortrait
          if type(draw) == "function" and draw() then return end
          return own(self, ...)
        end
      end
    end
  end

  -- Gen 2's naming screen shows who's being named in its header, cut as
  -- one 16x16 Game Boy frame from the sprite's sheet, so the rival (and
  -- the player) showed only their top left corner. With a look it draws
  -- the look's standing frame whole, in its own colours, in the space
  -- left of the prompt (tiles 1-4 of the header)
  local function nameIcon(kind, gender)
    if kind == "rival" then return rivalIcon end
    if kind == "player" and live and live.nameIcon and replaces(gender == "female") then return live.nameIcon end
    return nil
  end
  if gen == 2 then
    local okNs, NamingScreen = pcall(require, "src.ui.gen2.NamingScreen")
    if okNs and type(NamingScreen) == "table" and type(NamingScreen.new) == "function"
        and type(NamingScreen.drawPanel) == "function" then
      -- (on the class, under a name of its own: a screen's fields fall back
      -- to the class's, so a screen with no icon found the finder there)
      NamingScreen.emeraldLensFindIcon = nameIcon
      if not NamingScreen.emeraldLensWrapped then
        NamingScreen.emeraldLensWrapped = true
        local new, drawPanel = NamingScreen.new, NamingScreen.drawPanel
        NamingScreen.new = function(game, opts, ...)
          local self = new(game, opts, ...)
          local find = NamingScreen.emeraldLensFindIcon
          if type(self) == "table" and type(opts) == "table" and type(find) == "function" then
            local ok, icon = pcall(find, opts.type, opts.gender)
            self.emeraldLensIcon = ok and icon or nil
          end
          return self
        end
        NamingScreen.drawPanel = function(self, ...)
          local icon = type(self) == "table" and rawget(self, "emeraldLensIcon")
          if type(icon) ~= "table" then return drawPanel(self, ...) end
          local own = self.iconImage
          self.iconImage = nil
          local ok, err = pcall(drawPanel, self, ...)
          self.iconImage = own
          if not ok then error(err, 0) end
          local x, y = 24 - math.floor(icon.w / 2), 44 - icon.feet
          if PaletteFX and type(PaletteFX.markTrueColor) == "function" then
            pcall(PaletteFX.markTrueColor, x, y, icon.w, icon.h)
          end
          love.graphics.setColor(1, 1, 1, 1)
          love.graphics.draw(icon.image, x, y)
        end
      end
    end
  end

  -- The player's lines (player_text.lua) for a girl or enby look, kept
  -- apart from the rival's so each puts back only its own
  local playerGender
  local playerSaved = {} -- [table] = { [key] = { value } }
  local function applyPlayerText()
    for texts, keys in pairs(playerSaved) do
      for key, old in pairs(keys) do texts[key] = old.value end
    end
    playerSaved = {}
    if not (opts.ownText and playerGender) then return end
    local game = liveGame()
    local data = game and game.data
    if type(data) ~= "table" then return end
    local n = require("mods.emerald_lens.player_text").apply(data, gen, playerGender, function(texts, key, value)
      playerSaved[texts] = playerSaved[texts] or {}
      if not playerSaved[texts][key] then playerSaved[texts][key] = { value = texts[key] } end
      texts[key] = value
    end)
    mod.log:info("player text (%s): %d lines reworded", playerGender, n)
  end

  -- configure: a new choice (nil for OFF) -Elvie
  local function configure(newCtx)
    -- a game imported since the last time is found now
    if crossgame and crossgame.retry then crossgame.retry() end
    bases, surfFolders, pikaFolders, slots, lookKey = {}, {}, {}, {}, nil
    if newCtx and type(newCtx.folderKeys) == "table" then
      bases = basesOf(newCtx)
      lookKey = newCtx.lookKey or newCtx.folderKeys[1]
      local mode = newCtx.fitSave and "enby" or newCtx.genderMode
      slots.male = mode ~= "girl"
      slots.female = mode ~= "boy"
    end
    if newCtx and type(newCtx.surfKit) == "string" then
      for _, layout in ipairs(family.art) do
        surfFolders[#surfFolders + 1] = { dir = newCtx.surfKit .. layout .. "/", layout = layout }
      end
    end
    if gen == 1 and type(opts.pikachuKit) == "string" then
      for _, layout in ipairs(family.art) do
        pikaFolders[#pikaFolders + 1] = { dir = opts.pikachuKit .. layout .. "/", layout = layout }
      end
    end
    live = build()
    setRod()
    playerGender = newCtx and type(newCtx.folderKeys) == "table" and newCtx.genderMode or nil
    applyPlayerText()
  end

  -- configureRival: { folderKeys, spritesDir, genderMode } for a rival, nil
  -- for the game's own
  local function configureRival(rivalCtx)
    rivalBases = (rivalCtx and type(rivalCtx.folderKeys) == "table") and basesOf(rivalCtx) or {}
    rivalGender = rivalCtx and rivalCtx.genderMode or nil
    applyRival()
  end

  configure(ctx)
  if ctx and ctx.rival then configureRival(ctx.rival) end
  if mod.events and type(mod.events.on) == "function" then
    -- the game's data comes after the mod loads -Elvie
    mod.events:on("game.ready", function()
      savedFx = nil
      setRod()
      applyRival()
      applyPlayerText()
    end)
  end
  return {
    configure = configure,
    configureRival = configureRival,
    current = function() return live end,
    surfNow = function() return surfNow end,
    -- the trainer card portrait, for Crystal Lens's card
    card = function() return live and live.card or nil end,
  }
end

return gen12
