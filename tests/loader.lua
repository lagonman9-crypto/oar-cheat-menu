-- the loader must start the menu, survive a broken one, and always start the updater
local real_open, FILES, ran, launched, delay = io.open, {}, {}, nil, nil
local base = LOADER:match("^(.*/)[^/]+$")
local function key(p) return p:gsub("\\", "/"):gsub("^.*/menu/Scripts/", ""):gsub("^.*/menu/", "UP/"):gsub("^.*/", function(d) return d:find("UP/") and d or "" end) end
io.open = function(p, m) local n = p:gsub("\\", "/"):match("[^/]+$"); return FILES[n] and { close = function() end, lines = function() return function() end end } or nil end
local real_dofile = dofile
local src = real_open(LOADER):read("a")
local LOG = {}; print = function(s) LOG[#LOG + 1] = s end
function ExecuteInGameThreadWithDelay(ms, f) delay = ms; f() end
function StaticFindObject() return { IsValid = function() return true end, LaunchURL = function(_, u, extra) assert(extra == nil, "LaunchURL got a second argument"); launched = u end } end
local function start(folder, files, broken)
  FILES, ran, launched, LOG = files, {}, nil, {}
  dofile = function(p) local n = p:match("[^/\\]+$"); ran[#ran + 1] = n; if broken[n] then error("boom in " .. n) end end
  assert(load(src, "@" .. folder .. "Scripts\\main.lua"))()
end
local F = "C:\\Program Files (x86)\\Steam\\100% games\\OARCheatMenu\\"
start(F, { ["Updater.exe"] = true }, {})
assert(#ran == 1 and ran[1] == "menu.lua"); assert(launched == "file:///C:/Program%20Files%20(x86)/Steam/100%25%20games/OARCheatMenu/Updater.exe", launched); assert(delay >= 5000)
start(F, { ["Updater.exe"] = true, ["menu.previous.lua"] = true }, { ["menu.lua"] = true })
assert(ran[2] == "menu.previous.lua" and launched, "no fallback"); assert(table.concat(LOG):find("previous version instead"))
start(F, { ["Updater.exe"] = true }, { ["menu.lua"] = true }); assert(#ran == 1 and launched, "updater must start even when the menu is broken")
start(F, {}, {}); assert(launched == nil and ran[1] == "menu.lua")
start("D:\\Games #1\\OARCheatMenu\\", { ["Updater.exe"] = true }, {}); assert(launched == "file:///D:/Games%20%231/OARCheatMenu/Updater.exe", launched)
-- the loader tells the menu which version wouldn't start, and retires the failed copy
local real_lines = io.lines
io.lines = function(p) local t = { "-- x", 'local VERSION = "1.0.1"' }; local i = 0; return function() i = i + 1; return t[i] end end
OARCheatMenuBroken, OARCheatMenuRun = nil, 1; start(F, { ["menu.previous.lua"] = true }, { ["menu.lua"] = true }); io.lines = real_lines
assert(OARCheatMenuBroken == "1.0.1" and OARCheatMenuRun == 2)
RESULT = "loader"
