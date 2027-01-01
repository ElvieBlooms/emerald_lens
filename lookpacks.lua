-- Look packs
-- Looks imported as a .zip from the launcher's mod menu, so they don't
-- need putting in the mod's folder by hand and an update doesn't wipe
-- them. The zip is the manifest's "looks" import; the launcher keeps it
-- across updates. Each new zip is unpacked into mod.cache once, and the
-- look folders inside show up under assets/sprites/ as if they came with
-- the mod. A later zip wins over an earlier one, and an imported look
-- wins over a built-in one with the same folder name. Removing the import
-- in the launcher clears them all.
--
-- Mods get a stand-in love.filesystem that refuses to mount anything
-- (src/mods/LegacyCompat.lua), so the zip is read here, with love.data
-- doing the inflating. Pictures are then loaded from the cache by path,
-- which LÖVE can only do when the cache is in its own save folder: in a
-- portable install the import is skipped, with a note in the log.
--
-- Mods only see their own folder, so this works by wrapping mod.assets
-- (path, info, list, image) and mod:read for paths under assets/sprites/.
-- Nothing else is touched. Emerald Lens and Crystal Lens each carry a
-- copy of this file; keep them in step.
-- --------------------------------------------------

local lookpacks = {}

local IMPORT = "looks"          -- the optional_imports id in manifest.json
local DIR = "lookpacks/"        -- in mod.cache
local LIST = DIR .. "list.txt"  -- one stamp per line, oldest first
local MAX_BYTES = 64 * 1024 * 1024 -- the import's max_size
local CHUNK = 8 * 1024 * 1024      -- mod.imports:read's limit
local DEPTH = 4                    -- how deep in a zip to look for looks
-- Only what a look folder holds is unpacked
local KEEP = { png = true, json = true, txt = true }

-- Files that make a folder a look, besides meta.json and gen3/
local LOOK_FILES = {}
for _, name in ipairs({ "front.png", "frontColor.png", "back.png", "backColor.png",
    "overworldWalk.png", "overworldWalkColor.png", "overworldBike.png", "overworldBikeColor.png",
    "overworldSurf.png", "overworldFieldMove.png", "trainerCard.png", "trainerCardColor.png",
    "backThrow.png", "rivalEarly.png", "rivalEarlyColor.png" }) do
  LOOK_FILES[name] = true
end

local function lines(text)
  local out = {}
  for line in tostring(text or ""):gmatch("[^\r\n]+") do out[#out + 1] = line end
  return out
end

-- A stamp for the attached zip without reading all of it: its size and
-- the hash of its last 64 KiB, where a zip keeps its directory, so any
-- change to its files changes the stamp
local function stampOf(mod, size)
  local tailLength = math.min(size, 65536)
  local tail = mod.imports:read(IMPORT, size - tailLength, tailLength)
  if not tail then return nil end
  local okHash, digest = pcall(love.data.hash, "md5", tail)
  if not okHash then return nil end
  return ("%d_%s"):format(size, love.data.encode("string", "hex", digest))
end

local function readAll(mod, size)
  local parts, offset = {}, 0
  while offset < size do
    local length = math.min(CHUNK, size - offset)
    local part = mod.imports:read(IMPORT, offset, length)
    if not part then return nil end
    parts[#parts + 1] = part
    offset = offset + length
  end
  return table.concat(parts)
end

-- Little-endian numbers out of the zip's headers
local function u16(s, at)
  local a, b = s:byte(at, at + 1)
  return (a or 0) + (b or 0) * 256
end
local function u32(s, at)
  return u16(s, at) + u16(s, at + 2) * 65536
end

-- A path inside the zip, cleaned up, or nil for one to skip: folders,
-- macOS junk, hidden files, anything climbing out with "..", and files
-- a look doesn't use
local function keptName(name)
  name = name:gsub("\\", "/"):gsub("^/+", "")
  if name == "" or name:sub(-1) == "/" or name:find("..", 1, true) then return nil end
  for part in name:gmatch("[^/]+") do
    if part:sub(1, 1) == "." or part == "__MACOSX" then return nil end
  end
  local ext = name:match("%.([%w]+)$")
  if not (ext and KEEP[ext:lower()]) then return nil end
  return name
end

-- The zip's files, from its central directory: { name, data }. Stored and
-- deflated entries only, which is every zip a computer or phone makes.
function lookpacks.unzip(data)
  local from = math.max(1, #data - 65557)
  local eocd
  for at = #data - 21, from, -1 do
    if data:sub(at, at + 3) == "PK\5\6" then eocd = at; break end
  end
  if not eocd then return nil, "no zip directory" end
  local count, at = u16(data, eocd + 10), u32(data, eocd + 16) + 1
  local files = {}
  for _ = 1, count do
    if data:sub(at, at + 3) ~= "PK\1\2" then return nil, "broken zip directory" end
    local method, packed, size = u16(data, at + 10), u32(data, at + 20), u32(data, at + 24)
    local nameLength, extraLength, commentLength = u16(data, at + 28), u16(data, at + 30), u16(data, at + 32)
    local header = u32(data, at + 42) + 1
    local name = keptName(data:sub(at + 46, at + 45 + nameLength))
    at = at + 46 + nameLength + extraLength + commentLength
    if name and data:sub(header, header + 3) == "PK\3\4" then
      local start = header + 30 + u16(data, header + 26) + u16(data, header + 28)
      local raw = data:sub(start, start + packed - 1)
      local body
      if method == 0 then
        body = raw
      elseif method == 8 then
        local ok, out = pcall(love.data.decompress, "string", "deflate", raw)
        body = ok and out or nil
      end
      if body and #body == size then files[#files + 1] = { name = name, data = body } end
    end
  end
  return files
end

-- Unpacks a zip into the cache under its stamp and writes its index:
-- one "size<TAB>path" line per file. Gives back how many files it kept.
local function unpack(mod, stamp, data)
  local files, err = lookpacks.unzip(data)
  if not files then return nil, err end
  local index = {}
  for _, file in ipairs(files) do
    local ok = mod.cache:write(DIR .. stamp .. "/f/" .. file.name, file.data)
    if ok then index[#index + 1] = #file.data .. "\t" .. file.name end
  end
  mod.cache:write(DIR .. stamp .. "/index.txt", table.concat(index, "\n") .. "\n")
  return #index
end

local function indexOf(mod, stamp)
  local out = {}
  for _, line in ipairs(lines(mod.cache:read(DIR .. stamp .. "/index.txt"))) do
    local size, name = line:match("^(%d+)\t(.+)$")
    if size then out[#out + 1] = { name = name, size = tonumber(size) } end
  end
  return out
end

local function forget(mod, stamp)
  for _, file in ipairs(indexOf(mod, stamp)) do mod.cache:delete(DIR .. stamp .. "/f/" .. file.name) end
  mod.cache:delete(DIR .. stamp .. "/index.txt")
  mod.cache:delete(DIR .. stamp .. ".zip")
end

local function writeList(mod, list)
  if #list == 0 then return mod.cache:delete(LIST) end
  mod.cache:write(LIST, table.concat(list, "\n") .. "\n")
end

-- Unpacks a newly attached zip, or clears everything when the import was
-- removed. Gives back the stamps to use, oldest first.
local function refresh(mod, say)
  local list = lines(mod.cache:read(LIST))
  -- Emerald Lens 1.3.2 kept the zip itself: unpack those once
  for _, stamp in ipairs(list) do
    if not mod.cache:read(DIR .. stamp .. "/index.txt") then
      local zip = mod.cache:read(DIR .. stamp .. ".zip")
      if zip then unpack(mod, stamp, zip) end
      mod.cache:delete(DIR .. stamp .. ".zip")
    end
  end
  local info, err = mod.imports:info(IMPORT)
  if not info then
    if err == "file is missing" and #list > 0 then
      for _, stamp in ipairs(list) do forget(mod, stamp) end
      writeList(mod, {})
      say("info", "look pack import removed, so the imported looks are cleared")
      return {}
    end
    return list
  end
  local size = tonumber(info.size) or 0
  if size > MAX_BYTES then
    say("warn", "look pack is %d MiB; the most it can be is 64 MiB", math.floor(size / 1048576))
    return list
  end
  local stamp = size > 0 and stampOf(mod, size)
  if not stamp then return list end
  -- the zip attached now wins, even one imported before
  for i, have in ipairs(list) do
    if have == stamp then
      if i < #list then
        table.remove(list, i)
        list[#list + 1] = stamp
        writeList(mod, list)
      end
      return list
    end
  end
  local data = readAll(mod, size)
  if not data or data:sub(1, 2) ~= "PK" then
    say("warn", "the look pack isn't a .zip file")
    return list
  end
  local kept, unzipErr = unpack(mod, stamp, data)
  if not kept then
    say("warn", "couldn't read the look pack: %s", tostring(unzipErr))
    return list
  end
  list[#list + 1] = stamp
  writeList(mod, list)
  say("info", "look pack imported, %d files", kept)
  return list
end

-- A zip's folders and files as a tree: [path] = { dir = true, items } or
-- { size }
local function treeOf(files)
  local tree = { [""] = { dir = true, items = {} } }
  local function add(path, node)
    if tree[path] then return end
    tree[path] = node
    local parent, name = path:match("^(.*)/([^/]+)$")
    if not parent then parent, name = "", path end
    add(parent, { dir = true, items = {} })
    table.insert(tree[parent].items, name)
  end
  for _, file in ipairs(files) do add(file.name, { size = file.size }) end
  return tree
end

local function isLook(tree, dir)
  for _, name in ipairs(tree[dir].items) do
    local node = tree[dir == "" and name or dir .. "/" .. name]
    if name == "meta.json" or LOOK_FILES[name] or (name == "gen3" and node.dir) then return true end
  end
  return false
end

-- Every look folder in a zip: [folder name] = its path in the zip ("" for
-- files right at the top, which are one look named after the import)
local function findLooks(tree, fallbackKey, found, stamp)
  local function walk(dir, name, depth)
    if isLook(tree, dir) then
      found[name] = { stamp = stamp, dir = dir, tree = tree }
      return
    end
    if depth >= DEPTH then return end
    local items = {}
    for _, item in ipairs(tree[dir].items) do items[#items + 1] = item end
    table.sort(items)
    for _, item in ipairs(items) do
      local path = dir == "" and item or dir .. "/" .. item
      if tree[path].dir then walk(path, item, depth + 1) end
    end
  end
  walk("", fallbackKey, 0)
end

-- Sets it all up. opts.root is the sprites folder (default
-- "assets/sprites"). Gives back the imported looks, [folder] = where they
-- came from, or nil when this build or install can't import.
function lookpacks.install(mod, opts)
  opts = opts or {}
  local root = (opts.root or "assets/sprites"):gsub("/+$", "")
  local function say(level, fmt, ...)
    if mod.log and mod.log[level] then pcall(mod.log[level], mod.log, fmt, ...) end
  end
  if not (mod.imports and mod.cache and love and love.data and love.data.hash
      and love.data.decompress and love.graphics) then
    return nil
  end
  -- The cache is only somewhere LÖVE can open pictures from in a normal
  -- install. A portable one keeps it outside the save folder.
  local okSave, SaveData = pcall(require, "src.core.SaveData")
  if okSave and type(SaveData) == "table" and type(SaveData.portableFs) == "function" and SaveData.portableFs() then
    if mod.imports:info(IMPORT) then
      say("warn", "look packs can't be imported in a portable install; put the folders in assets/sprites instead")
    end
    return nil
  end

  local okList, list = pcall(refresh, mod, say)
  if not okList then
    say("warn", "look packs: %s", tostring(list))
    list = lines(mod.cache:read(LIST))
  end

  local found = {}
  for i, stamp in ipairs(list) do
    local files = indexOf(mod, stamp)
    if #files > 0 then findLooks(treeOf(files), "IMPORTED" .. (i > 1 and i or ""), found, stamp) end
  end
  if next(found) == nil then return found end

  -- assets/sprites/<folder>/rest, for an imported folder: its look, the
  -- path inside the zip, and that path in the cache. Nothing with ".."
  local prefix = root .. "/"
  local cacheRoot = "mod_cache/" .. tostring(mod.id) .. "/"
  local function mapped(rel)
    if type(rel) ~= "string" or rel:find("..", 1, true) then return nil end
    rel = rel:gsub("\\", "/"):gsub("/+$", "")
    if rel:sub(1, #prefix) ~= prefix then return nil end
    local key, rest = rel:sub(#prefix + 1):match("^([^/]+)(.*)$")
    local look = key and found[key]
    if not look then return nil end
    local inner = look.dir .. rest
    if look.dir == "" then inner = rest:gsub("^/", "") end
    local cacheRel = DIR .. look.stamp .. "/f/" .. inner
    return look, inner, cacheRel, cacheRoot .. cacheRel
  end
  local function isRoot(rel)
    return type(rel) == "string" and rel:gsub("\\", "/"):gsub("/+$", "") == root
  end

  local function infoOf(look, inner)
    local node = look.tree[inner]
    if not node then return nil end
    return node.dir and { type = "directory" } or { type = "file", size = node.size }
  end
  local function listOf(look, inner)
    local node = look.tree[inner]
    local out = {}
    for _, name in ipairs(node and node.items or {}) do out[#out + 1] = name end
    table.sort(out)
    return out
  end

  local assets = mod.assets
  local own = { path = assets.path, info = assets.info, list = assets.list, image = assets.image,
    read = mod.read, modInfo = mod.info, modList = mod.list }
  local images = {}

  assets.path = function(self, rel)
    local look, _, _, real = mapped(rel)
    if look then return real end
    return own.path(self, rel)
  end
  assets.info = function(self, rel)
    local look, inner = mapped(rel)
    if look then return infoOf(look, inner) end
    return own.info(self, rel)
  end
  local function list(self, rel, ownList)
    local look, inner = mapped(rel)
    if look then return listOf(look, inner) end
    local out = ownList(self, rel) or {}
    if isRoot(rel) then
      local seen = {}
      for _, name in ipairs(out) do seen[name] = true end
      for name in pairs(found) do
        if not seen[name] then out[#out + 1] = name end
      end
      table.sort(out)
    end
    return out
  end
  assets.list = function(self, rel) return list(self, rel, own.list) end
  if own.image then
    assets.image = function(self, rel)
      local look, _, _, real = mapped(rel)
      if not look then return own.image(self, rel) end
      images[real] = images[real] or love.graphics.newImage(real)
      return images[real]
    end
  end
  if own.read then
    mod.read = function(self, rel)
      local look, inner, cacheRel = mapped(rel)
      if look then
        if not infoOf(look, inner) then return nil end
        return mod.cache:read(cacheRel)
      end
      return own.read(self, rel)
    end
  end
  if own.modInfo then
    mod.info = function(self, rel)
      local look, inner = mapped(rel)
      if look then return infoOf(look, inner) end
      return own.modInfo(self, rel)
    end
  end
  if own.modList then
    mod.list = function(self, rel) return list(self, rel, own.modList) end
  end

  local names = {}
  for name in pairs(found) do names[#names + 1] = name end
  table.sort(names)
  say("info", "imported looks: %s", table.concat(names, ", "))
  return found
end

return lookpacks
