--[[
    OAR Cheat Menu  -  One-armed robber (UE 4.27)  -  UE4SS Lua mod

    INSERT          open / close the menu (click things, drag the top bar to move it; change the key in Settings)
    UP / DOWN       move selection
    LEFT / RIGHT    toggle / change value / run action
    F5..F9          quick toggles (see menu)
    F10             spawn the selected item
    F1              heal, or get back up
    F2              ESP on/off
    PAUSE           all cheats off
    E, Q, Z         gravity gun, push and zoom, when switched on
    F3              teleport to crosshair
    F4              spawn the selected NPCs

    Gameplay cheats run on whoever owns the logic: they work solo and when YOU host.
    As a client in someone else's lobby most of them will be overridden by the host.
]]

local VERSION = "1.3.0"

-- If a copy of this file fails halfway, the loader starts the previous version in the same Lua
-- engine. Whatever the failed copy had already set up must go quiet then.
OARCheatMenuRun = (OARCheatMenuRun or 0) + 1
local RUN = OARCheatMenuRun
local function retired() return RUN ~= OARCheatMenuRun end

local MOD = "[OARCheatMenu] "
local function log(msg) print(MOD .. tostring(msg) .. "\n") end

---------------------------------------------------------------------------
-- Key config
---------------------------------------------------------------------------
local KEY_UP     = Key.UP_ARROW
local KEY_DOWN   = Key.DOWN_ARROW
local KEY_LEFT   = Key.LEFT_ARROW
local KEY_RIGHT  = Key.RIGHT_ARROW

---------------------------------------------------------------------------
-- Class name lists (from the game's blueprint hierarchy)
---------------------------------------------------------------------------
local CONTROLLER_CLASSES = { "RobberController_C", "RobberController_TestMap_C", "RobberController_Tutorial_Stealth_C" }
local LOCKPICK_CLASSES   = { "Lock_pick_C", "Lock_pick_Advanced_C", "Lock_pick_Expert_C", "Lock_pick_Tutorial_C", "BP_Pad_Lock_Key_C" }
local DOOR_CLASSES       = { "DoorBP_C", "DoorBP_Locked_C", "DoorBP_Locked_Alarm_C" }
local PADLOCK_CLASSES    = { "Lock_C" }
local CAMERA_CLASSES     = { "CameraBP_C" }
local ENEMY_CLASSES      = {
    "NPC_Guard_C", "NPC_Police_base_C", "NPC_Police_regular_C", "NPC_Police_Swat_C", "NPC_Police_Shield_C",
    "NPC_Police_Helmet_C", "NPC_Police_Juggernaut_C", "NPC_Police_BlindingShield_C", "NPC_Interceptor_C",
    "NPC_PowerboxDefuser_C", "BP_NPC_GhoulPolice_C", "BP_NPC_HalloweenGuard_C", "BP_NPC_HalloweenGuard_Butcher_C",
}
local CIVILIAN_CLASSES   = { "Civilian_NPC_C", "NPC_Civilian_CustomClothes_C", "NPC_Cinema_C" }

---------------------------------------------------------------------------
-- Item spawner catalogue  { menu label, blueprint class path }
---------------------------------------------------------------------------
local V = "/Game/BP/Items/Valuables/"
local SPAWNABLE = {
    -- loot (value = default payout per piece)
    { "Circuit board ($40,000)",      V .. "Military/Valuable_CircuitBoard.Valuable_CircuitBoard_C" },
    { "Rocket launcher ($20,000)",    V .. "Military/BP_Valuable_Rocketlauncher.BP_Valuable_Rocketlauncher_C" },
    { "Specimen jar ($15,000)",       V .. "Horror_Mansion/Valuable_Specimen.Valuable_Specimen_C" },
    { "Bonds ($10,000)",              V .. "Valuable_Bonds.Valuable_Bonds_C" },
    { "SSD ($10,000)",                V .. "Valuable_SSD.Valuable_SSD_C" },
    { "Skull ($8,000)",               V .. "Horror_Mansion/Valuable_Skull.Valuable_Skull_C" },
    { "Crystal ball ($7,500)",        V .. "Horror_Mansion/Valuable_CrystalBall.Valuable_CrystalBall_C" },
    { "Gold bar ($5,000)",            V .. "Goldbar.Goldbar_C" },
    { "Golden bible ($5,000)",        V .. "Horror_Mansion/Valuable_GoldenBible.Valuable_GoldenBible_C" },
    { "Rocket ($5,000)",              V .. "Military/Valuable_Rocket.Valuable_Rocket_C" },
    { "Cuvee Eclat wine ($5,000)",   V .. "Wines/Valuable_wine_CuveeEclat.Valuable_wine_CuveeEclat_C" },
    { "Golden cross ($3,000)",        V .. "Horror_Mansion/Valuable_GoldenCross.Valuable_GoldenCross_C" },
    { "Drug package ($2,500)",        V .. "package_drug.package_drug_C" },
    { "Riserva wine ($2,500)",       V .. "Wines/Valuable_wine_RiservaNebbia.Valuable_wine_RiservaNebbia_C" },
    { "RAM ($2,000)",                 V .. "Valuable_RAM.Valuable_RAM_C" },
    { "Holy water ($2,000)",          V .. "Horror_Mansion/Valuable_HolyWater.Valuable_HolyWater_C" },
    { "Goblet ($1,500)",              V .. "Horror_Mansion/Valuable_Goblet.Valuable_Goblet_C" },
    { "Diamond ring ($1,432)",        V .. "Jewelry/DiamondRing.DiamondRing_C" },
    { "Watch ($1,428)",               V .. "Jewelry/Jewelry_Watch.Jewelry_Watch_C" },
    { "Cash stack ($1,000)",          V .. "Money_base.Money_base_C" },
    { "Casino chips ($1,000)",            V .. "Casino/Valueable_CasinoChips1000.Valueable_CasinoChips1000_C" },
    { "Museum statue",                V .. "Statue_museum.Statue_museum_C" },
    -- bags & tools
    { "Duffel bag",                   "/Game/BP/Items/Duffelbag.Duffelbag_C" },
    { "Drill",                        "/Game/BP/Items/Tools/BreachTools/DrillBP.DrillBP_C" },
    { "Sticky drill",                 "/Game/BP/Items/Tools/BreachTools/Tool_StickyDrill.Tool_StickyDrill_C" },
    { "Angle grinder",                "/Game/BP/Items/Tools/BreachTools/Tool_AngleGrinder.Tool_AngleGrinder_C" },
    { "Battering ram",                "/Game/BP/Items/Tools/BreachTools/Tool_BatteringRam.Tool_BatteringRam_C" },
    { "Concrete breaker",             "/Game/BP/Items/Tools/BreachTools/ConcreteBreaker.ConcreteBreaker_C" },
    { "C4",                           "/Game/BP/Items/C4.C4_C" },
    { "Expert lockpick",              "/Game/BP/Items/Lock_pick_Expert.Lock_pick_Expert_C" },
    { "Hacking device",               "/Game/BP/Items/HackingDevice.HackingDevice_C" },
    { "Camera hack tool",             "/Game/BP/Items/Tools/Stealth/Tool_Camerahack.Tool_Camerahack_C" },
    { "EMP grenade",                  "/Game/BP/Items/Tools/MiscTools/Tool_Grenade_EMP.Tool_Grenade_EMP_C" },
    { "Distraction grenade",          "/Game/BP/Items/Tools/MiscTools/Tool_Grenade_Distraction.Tool_Grenade_Distraction_C" },
    { "Keycard",                      "/Game/BP/Hacking/Item_Keycard.Item_Keycard_C" },
    { "Box cutter",                   "/Game/BP/Setups/CardboardBoxes/Tool_Boxcutter.Tool_Boxcutter_C" },
}
local SPAWN_LABELS = {}
for i, e in ipairs(SPAWNABLE) do SPAWN_LABELS[i] = e[1] end
local SPAWN_COUNTS = { 1, 5, 10, 25, 50, 100 }

-- every Money_base_C subclass (for the loot value multiplier)
local LOOT_CLASSES = {
    "Money_base_C", "Goldbar_C", "DiamondRing_C", "Statue_museum_C", "Valuable_Bonds_C", "Valuable_SSD_C", "Valuable_RAM_C",
    "Valuable_beaker_C", "Valuable_beaker2_C", "Valuable_CircuitBoard_C", "Valuable_Rocket_C", "BP_Valuable_Rocketlauncher_C",
    "Valuable_CrystalBall_C", "Valuable_Goblet_C", "Valuable_GoldenBible_C", "Valuable_GoldenCross_C", "Valuable_HolyWater_C",
    "Valuable_Skull_C", "Valuable_Specimen_C", "Jewelry_Rings_C", "Jewelry_Watch_C", "Jewelry_bracelets_C",
    "Jewelry_necklace_01_C", "Jewelry_necklace_02_C", "Valueable_CasinoChips100_C", "Valueable_CasinoChips500_C",
    "Valueable_CasinoChips1000_C", "package_drug_C", "packet_drug_C", "Valuable_wine_AmaroneRossoSegreto_C",
    "Valuable_wine_ChateauMirage_C", "Valuable_wine_CuveeEclat_C", "Valuable_wine_RiservaNebbia_C",
    "Valuable_wine_VinoRossoIncantato_C", "BP_CarValueOverlapper_C",
}
local LOOT_MULTS = { 1, 2, 5, 10, 50 }

---------------------------------------------------------------------------
-- State
---------------------------------------------------------------------------
local S = {
    god = false, ammo = false, norecoil = false, rapid = false, onehit = false,
    noclip = false, ghost = false, freeze = false, lockpick = false, drill = false, hack = false,
    speedIdx = 1, jumpIdx = 1,
    spawnIdx = 8, spawnCountIdx = 1, lootIdx = 1,
    reload = false, multijump = false, esp = false, lootEsp = false, timeIdx = 3,
    share = true, autoRevive = false, levelIdx = 1,
    boom = false, boomAll = false, boomIdx = 1,
    noFall = false, easy = false, reach = false, third = false, zoom = false, fovIdx = 1, brightIdx = 1,
    aim = false, magic = false, bulletsIdx = 1, gunIdx = 1,
    friendEsp = false, thingEsp = false, staff = false, lasers = false, noAlarm = false, noPolice = false,
    friendGod = false, friendUp = false, friendAmmo = false,
    gravIdx = 1, sizeIdx = 1, slowAim = false, push = false, grab = false, party = false,
    npcIdx = 1, sideIdx = 1, npcGunIdx = 1, npcCountIdx = 2, orderIdx = 1, guardGod = false,
}
local SPEEDS = { 1.0, 1.5, 2.0, 3.0, 5.0 }
local JUMPS  = { 1.0, 1.5, 2.0, 3.0 }

local tickLootValue      -- forward declaration (defined in the spawner section)
local orig = {}          -- orig[key] = original value, for restoring
local speedTrack = {}    -- last speed we wrote / base speed the game wanted
local toast, toastUntil = nil, 0
local startTime = os.clock()

-- map-change safety: while paused, the mod touches no game objects at all
local paused, resumeAt = true, os.clock() + 3.0
local function worldPaused() return paused end

local TIMES = { 0.25, 0.5, 1.0, 2.0 }
local FPS_CAPS = { 60, 100, 144, 0 }   -- 0 = leave the game's own setting alone
local FPS_LABELS = { "60", "100", "144", "Off" }

-- spawned NPCs (see the NPC spawner section). Only addresses are kept, never objects.
local Squad = { members = {}, duels = {}, fighting = {}, aimable = {}, typeLabels = {}, nextStep = 0 }
local SIDES = {
    { key = "enemy",  label = "Enemy", as = " as an enemy" },
    { key = "hunter", label = "Enemy, but leaves me alone", as = " to hunt your friends" },
    { key = "guard",  label = "Bodyguard", as = " as a bodyguard" },
}
local ORDERS = {
    { key = "fight", label = "Follow me and fight" },
    { key = "hold",  label = "Follow me, hold fire" },
    { key = "stay",  label = "Stay here and fight" },
}
local GUN_CHOICE = { { label = "Whatever they carry" }, { label = "Pistol", gun = 1 }, { label = "M4 rifle", gun = 2 }, { label = "Machine gun", gun = 3 } }
local NPC_COUNTS = { 1, 3, 5, 10, 20 }
local function labelsOf(list) local r = {}; for i, e in ipairs(list) do r[i] = e.label end; return r end

-- lobby gifts (host): bonus items placed in the escape truck, see giveCash/giveXP
local bonus = {}                       -- [address] = true, never multiplied or moved
local giftedCash, giftedXP, heistEnded = 0, 0, false
local GIFT_CASH_MAX, GIFT_XP_MAX = 100000000, 1000000  -- per heist; keeps everyone's 32-bit cash from overflowing

-- Your settings (Settings tab). Kept in settings.txt next to this script; delete it to start over.
local Cfg = {
    defaults = { accent = 1, background = 2, size = 2, menuKey = 1, showList = true,
                 enemyColor = 2, guardColor = 5, lootColor = 4, espBoxes = true, espRange = 4, fpsIdx = 4, autoUpdate = true, tellMenu = true, seeMenus = true },
    colors = { -- for the menu: deep enough for white text to stay readable on them
        { R = 0.547, G = 0.499, B = 0.0 },  { R = 0.52, G = 0.02, B = 0.02 }, { R = 0.70, G = 0.20, B = 0.0 },
        { R = 0.03, G = 0.33, B = 0.05 },   { R = 0.02, G = 0.16, B = 0.62 }, { R = 0.22, G = 0.04, B = 0.55 },
        { R = 0.62, G = 0.04, B = 0.27 },   { R = 0.80, G = 0.80, B = 0.80 },
    },
    colorNames = { "Yellow", "Red", "Orange", "Green", "Blue", "Purple", "Pink", "White" },
    backgrounds = { 0.55, 0.80, 0.92, 1.0 }, backgroundNames = { "Clear", "Normal", "Dark", "Solid" },
    sizes = { 0.85, 1.0, 1.2 }, sizeNames = { "Small", "Normal", "Big" },
    keys = { Key.INS or Key.INSERT, Key.HOME, Key.DEL or Key.DELETE, Key.END }, keyNames = { "Insert", "Home", "Delete", "End" },
    ranges = { 25, 50, 100, math.huge }, rangeNames = { "25 m", "50 m", "100 m", "No limit" },
}
for k, v in pairs(Cfg.defaults) do Cfg[k] = v end
do
    local here = debug.getinfo(1, "S").source:match("^@?(.*[/\\])")
    Cfg.file = here and (here .. "settings.txt")
    local limits = { accent = #Cfg.colors, enemyColor = #Cfg.colors, guardColor = #Cfg.colors, lootColor = #Cfg.colors,
                     background = #Cfg.backgrounds, size = #Cfg.sizes, menuKey = #Cfg.keys, espRange = #Cfg.ranges, fpsIdx = 4 }

    function Cfg.load()
        local f = Cfg.file and io.open(Cfg.file, "r")
        if not f then return end
        for line in f:lines() do
            local k, v = line:match("^%s*(%w+)%s*=%s*(%w+)")
            local default = Cfg.defaults[k]
            if type(default) == "boolean" then
                if v == "true" or v == "false" then Cfg[k] = v == "true" end
            elseif default then
                local n = math.tointeger(tonumber(v))
                if n and n >= 1 and n <= limits[k] then Cfg[k] = n end -- anything odd keeps the normal value
            end
        end
        f:close()
    end

    function Cfg.save()
        local f = Cfg.file and io.open(Cfg.file, "w")
        if not f then
            if not Cfg.saveWarned then Cfg.saveWarned = true; log("could not save settings to " .. tostring(Cfg.file)) end
            return
        end
        local names = {}
        for k in pairs(Cfg.defaults) do names[#names + 1] = k end
        table.sort(names)
        for _, k in ipairs(names) do f:write(k, " = ", tostring(Cfg[k]), "\n") end
        f:close()
    end

    -- Updater.exe leaves a note after looking on GitHub. Returns the newer version that's waiting, if any
    function Cfg.waitingUpdate()
        local f = Cfg.file and io.open((Cfg.file:gsub("settings%.txt$", "update.txt")), "r")
        if not f then return nil end
        local v
        for line in f:lines() do v = v or line:match("^version = ([%d.]+)") end
        f:close()
        if not v or v == OARCheatMenuBroken then return nil end -- that one is here already, it just won't start
        local function parts(x) local t = {}; for n in x:gmatch("%d+") do t[#t + 1] = tonumber(n) end; return t end
        local a, b = parts(v), parts(VERSION)
        for i = 1, 3 do
            local x, y = a[i] or 0, b[i] or 0
            if x ~= y then return x > y and v or nil end
        end
        return nil
    end

    -- tells the updater that this version runs, so it may keep it as the one to fall back on
    function Cfg.itWorks()
        local f = Cfg.file and not Cfg.saidItWorks and io.open((Cfg.file:gsub("settings%.txt$", "works.txt")), "w")
        if not f then return end
        Cfg.saidItWorks = true
        f:write(VERSION)
        f:close()
    end

    -- the same hue, bright enough to read against the game world
    function Cfg.bright(i)
        local c = Cfg.colors[i]
        local top = math.max(c.R, c.G, c.B)
        local function lift(v) return 0.12 + 0.88 * v / top end
        return { R = lift(c.R), G = lift(c.G), B = lift(c.B), A = 1.0 }
    end
end

-- UMG widgets we build (menu + ESP); filled in by buildUI()
local Gui = { want = false, flashUntil = 0 }
local UI = { open = false, widget = nil, status = nil, nextBuild = 0, espLabels = nil, espBoxes = nil }
local appliedTime = 1.0

---------------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------------
local function ok(o) return o ~= nil and type(o) == "userdata" and o:IsValid() end

local lastErr = {}
local function try(fn, ...)
    local good, err = pcall(fn, ...)
    if not good then
        local msg = tostring(err)
        local now = os.clock()
        if not lastErr[msg] or now - lastErr[msg] > 30 then -- don't spam the log every tick
            lastErr[msg] = now
            log("error: " .. msg)
        end
    end
    return good, err
end

local function notify(msg)
    toast = msg
    toastUntil = os.clock() + 3.5
    log(msg)
end

local function shortName(label) return (label:gsub("%s*%(.-%)$", "")) end -- drops the price

local function commas(n)
    local s = tostring(math.floor(n))
    local out = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
    if out:sub(1, 1) == "," then out = out:sub(2) end
    return out
end

local function addr(o) return tostring(o:GetAddress()) end

local function findAll(classList)
    local result = {}
    for _, cls in ipairs(classList) do
        local list = FindAllOf(cls)
        if list then
            for _, o in ipairs(list) do
                if ok(o) then result[#result + 1] = o end
            end
        end
    end
    return result
end

-- remember original value once, then write the cheat value.
-- NOTE: we never keep the object itself (it may be destroyed later and touching a
-- destroyed object crashes the game) - only its class name + address.
local function setWithOrig(obj, prop, value)
    local a = addr(obj)
    local k = a .. "|" .. prop
    if orig[k] == nil then
        orig[k] = { cls = obj:GetClass():GetFName():ToString(), prop = prop, value = obj[prop] }
    end
    obj[prop] = value
end

-- restore every original value whose prop is in the given set,
-- by looking the objects up fresh (only live objects get touched)
local function restore(props)
    local classes = {}
    for _, e in pairs(orig) do
        if props[e.prop] then classes[e.cls] = true end
    end
    for cls in pairs(classes) do
        local list = FindAllOf(cls)
        if list then
            for _, o in ipairs(list) do
                if ok(o) then
                    local a = addr(o)
                    for prop in pairs(props) do
                        local e = orig[a .. "|" .. prop]
                        if e then pcall(function() o[prop] = e.value end) end
                    end
                end
            end
        end
    end
    for k, e in pairs(orig) do
        if props[e.prop] then orig[k] = nil end
    end
end

local function getPC()
    for _, pc in ipairs(findAll(CONTROLLER_CLASSES)) do
        local good, isLocal = pcall(function() return pc:IsLocalController() end)
        if good and isLocal then return pc end
    end
    return nil
end

local function getPlayer(pc)
    pc = pc or getPC()
    if not pc then return nil, nil end
    local pawn = pc.Pawn
    if ok(pawn) then
        local cname = pawn:GetClass():GetFName():ToString()
        if cname:find("PlayerCharacter") then return pawn, pc end
    end
    return nil, pc
end

pcall(Cfg.load)

local function keyDown(pc, name)
    if UI.open then return false end -- typing/clicking in the menu shouldn't fly you around
    local good, res = pcall(function() return pc:IsInputKeyDown({ KeyName = FName(name) }) end)
    return good and res
end

---------------------------------------------------------------------------
-- Economy (uses the game's own functions so the anti-tamper check stays happy)
---------------------------------------------------------------------------
local function addCash(amount)
    local pc = getPC()
    if not pc then return notify("No player controller found") end
    local had = pc.Cash
    local new = math.min(math.floor(had + amount), 2000000000) -- the game can't count past 2.1 billion
    if new <= had and amount > 0 then return notify("You already have the most cash the game can hold") end
    pc.Cash = new
    -- keeps RandomMultiplier/MultipliedValue in sync (the shop checks this before buying)
    pcall(function() pc["Set Multiply Value"](pc, new) end)
    pcall(function() pc:SaveCash() end)
    notify(amount < 0 and "Cash set back to $2,000,000,000, the most the game can hold" or string.format("$%s added", commas(new - had)))
end

local function addXP(amount)
    local pc = getPC()
    if not pc then return notify("No player controller found") end
    -- the game goes up one level per call inside itself (level x 160 XP each), so a big
    -- amount goes in as portions of 50 levels at most
    try(function()
        local left = amount
        while left > 0 do
            local part = math.min(left, 4000.0 * (2 * pc.Level + 50))
            pc:AddEXP(part, {})
            left = left - part
        end
    end)
    pcall(function() pc:SaveLevel() end)
    notify(string.format("%s XP added, you're level %d", commas(amount), pc.Level))
end

---------------------------------------------------------------------------
-- God mode hooks (zero out incoming damage on the local player)
---------------------------------------------------------------------------
local hooked = {}
local function isLocalPlayer(ctx)
    local p = getPlayer()
    if not p then return false end
    local good, same = pcall(function() return ctx:get():GetAddress() == p:GetAddress() end)
    return good and same
end

local DAMAGE_HOOKS = {
    "/Game/BP/Player/PlayerCharacter.PlayerCharacter_C:TakeDamage",
    "/Game/BP/Player/PlayerCharacter.PlayerCharacter_C:TakeDamageInterface",
    "/Game/BP/Player/PlayerCharacter.PlayerCharacter_C:FallDamage",
}

local Boom = { queue = {}, last = {}, safe = {}, marks = 0 } -- explosive bullets, further down
local Mods = { hits = 0 }                         -- and the rest of the newer mods

-- your own body. At the security cameras you control a camera instead, and it knows whose body that was
function Mods.body(pc)
    local p
    p, pc = getPlayer(pc)
    if p or not pc then return p, pc end
    pcall(function() p = pc.Pawn["Possessed Player"] end)
    return ok(p) and p or nil, pc
end

local function ensureHooks()
    for _, path in ipairs(DAMAGE_HOOKS) do
        local f = StaticFindObject(path)
        if ok(f) then
            local a = addr(f)
            if hooked[path] ~= a then
                local good, err = pcall(RegisterHook, path, function(ctx, dmg)
                    if retired() or worldPaused() or not dmg then return end
                    if not S.god then return end
                    pcall(function()
                        if type(dmg:get()) == "number" and isLocalPlayer(ctx) then dmg:set(0) end
                    end)
                end)
                if good then
                    hooked[path] = a
                    log("hooked " .. path)
                else
                    hooked[path] = a -- don't spam retries for the same function object
                    log("could not hook " .. path .. ": " .. tostring(err))
                end
            end
        end
    end
    local f = StaticFindObject(Boom.SHOT)
    if ok(f) and hooked[Boom.SHOT] ~= addr(f) then
        hooked[Boom.SHOT] = addr(f)
        local good, err = pcall(RegisterHook, Boom.SHOT, function(ctx, hit)
            if retired() or worldPaused() or not hit then return end
            if S.magic and isLocalPlayer(ctx) then Mods.hits = math.min(Mods.hits + 1, 10) end
            if S.boom then pcall(Boom.shot, ctx, hit) end
        end)
        log(good and "hooked " .. Boom.SHOT or "could not hook " .. Boom.SHOT .. ": " .. tostring(err))
    end
end

---------------------------------------------------------------------------
-- Per-tick: player
---------------------------------------------------------------------------
local NOCLIP_SPEED = 1400.0
local KML = nil

-- The game reads gun stats (recoil, accuracy, damage, reload) from the gun TYPE's
-- defaults (class default object), not from the gun you hold - so we edit those.
-- Stored by path so we can restore them safely later.
local cdoOrig = {}   -- [cdoPath] = { [prop] = originalValue }
local cdoCache = {}  -- [classAddr] = { obj = cdo, path = path }

local function getCDO(obj)
    local cls = obj:GetClass()
    local ca = addr(cls)
    local c = cdoCache[ca]
    if c then
        local cdo = StaticFindObject(c.path)
        if ok(cdo) then return cdo, c.path end
    end
    local cdo
    local good = pcall(function() cdo = cls:GetCDO() end)
    if not (good and ok(cdo)) then
        -- "BlueprintGeneratedClass /Game/BP/Guns/IM1.IM1_C" -> "/Game/BP/Guns/IM1.Default__IM1_C"
        local full = cls:GetFullName()
        local path = full:match("%s(%S+)$")
        local pkg, name = path:match("^(.*)%.([^%.]+)$")
        cdo = StaticFindObject(pkg .. ".Default__" .. name)
    end
    if not ok(cdo) then return nil end
    local path = cdo:GetFullName():match("%s(%S+)$")
    cdoCache[ca] = { path = path }
    return cdo, path
end

local function setCDO(obj, prop, value)
    local cdo, path = getCDO(obj)
    if not cdo then return end
    cdoOrig[path] = cdoOrig[path] or {}
    if cdoOrig[path][prop] == nil then cdoOrig[path][prop] = cdo[prop] end
    if cdo[prop] ~= value then cdo[prop] = value end
end

local function restoreCDO(props)
    for path, t in pairs(cdoOrig) do
        local cdo = StaticFindObject(path)
        for prop, v in pairs(t) do
            if props[prop] then
                if ok(cdo) then pcall(function() cdo[prop] = v end) end
                t[prop] = nil
            end
        end
    end
end

-- write a gun stat on both the held gun and its type defaults
local function gunSet(gun, prop, value)
    pcall(setCDO, gun, prop, value)
    pcall(setWithOrig, gun, prop, value)
end

-- A gun you take out while a cheat is on is made from the changed type defaults, so what it
-- has now isn't its own. Note the type's real value for those, before anything gets written.
local function newGun(gun)
    local a = addr(gun)
    if Mods.gun == a then return end
    Mods.gun = a
    for k in pairs(orig) do if k:sub(1, #a + 1) == a .. "|" then orig[k] = nil end end -- was another gun's
    local cdo, path = getCDO(gun)
    for prop, real in pairs(cdo and cdoOrig[path] or {}) do
        local now, cheat = gun[prop], cdo[prop]
        if now == cheat or type(now) == "number" and math.abs(now - cheat) < 0.0001 then
            orig[a .. "|" .. prop] = { cls = gun:GetClass():GetFName():ToString(), prop = prop, value = real }
        end
    end
end

local function tickPlayer(p, pc)
    -- God mode backup: keep health topped up
    if S.god then
        local maxHp = p.MaxHealth
        if maxHp == nil or maxHp <= 0 then maxHp = 100 end
        if p.Health < maxHp then p.Health = maxHp end
    end

    local gun = p.HoldingGun
    local hasGun = ok(gun)
    if hasGun then pcall(newGun, gun) end

    if S.ammo then
        if hasGun and gun.MagSize > 0 and gun.BulletsLeft < gun.MagSize then gun.BulletsLeft = gun.MagSize end
        pcall(function()
            p.ReserveAmmo:ForEach(function(_, e) if e:get() < 300 then e:set(300) end end)
        end)
    end

    if hasGun then
        if S.norecoil then
            gunSet(gun, "RecoilStrength", 0.0)
            gunSet(gun, "GunKickMultiplier", 0.0)
            gunSet(gun, "AddedSpread", 0.0)
            gunSet(gun, "Accuracy", 1.0)        -- 0..1, 1 = perfectly accurate
            gunSet(gun, "BurstMulitplier", 0.0) -- (sic) spread growth while spraying
            pcall(function() p.BurstAmount = 0.0 end)
        end
        if S.rapid then
            gunSet(gun, "CooldownTime", 0.06)
            gunSet(gun, "Auto?", true)
        end
        if S.onehit then
            gunSet(gun, "Damage", 10000)
        end
        if S.reload then
            gunSet(gun, "Reload time", 0.05)
            pcall(setWithOrig, gun, "CalculatedReloadTime", 0.05)
        end
    end

    if S.multijump then
        pcall(setWithOrig, p, "JumpMaxCount", 1000)
    end

    if S.ghost then
        p["Sus?"] = false
        p["IsSpotted?"] = false
        p.CurrentWarningTime = 0.0
        setWithOrig(p, "AddedGuardSpotTime%", 100000.0)
        setWithOrig(p, "AddedCamSpotTime%", 100000.0)
    end

    if S.hack then
        setWithOrig(p, "AddedHacking%", 5000.0)
        setWithOrig(p, "AddedPowerboxSpeed%", 5000.0)
        setWithOrig(p, "AddedHealSpeed%", 5000.0)
        setWithOrig(p, "ReviveTime", 0.1)
    end

    local cm = p.CharacterMovement
    if ok(cm) then
        -- Speed multiplier that survives the game changing speed for sprint/crouch
        local mult = SPEEDS[S.speedIdx]
        local key = addr(cm)
        local t = speedTrack[key]
        local cur = cm.MaxWalkSpeed
        if not t or math.abs(cur - t.written) > 0.5 then
            t = { base = cur, written = cur }
            speedTrack[key] = t
        end
        -- aiming, barbed wire and heavy things make the game pick something below the normal 350
        local want = (S.easy and t.base > 0 and math.max(t.base, 350.0) or t.base) * mult
        -- never exactly one of the game's own speeds (350 * 1.5 is its sprint), or its changes go unnoticed
        if want ~= t.base then want = want + 1 end
        if math.abs(cur - want) > 0.5 then
            cm.MaxWalkSpeed = want
            t.written = want
        end

        local jmult = JUMPS[S.jumpIdx]
        if jmult ~= 1.0 then
            local k = addr(cm) .. "|JumpZVelocity"
            local base = orig[k] and orig[k].value or cm.JumpZVelocity
            setWithOrig(cm, "JumpZVelocity", base * jmult)
        end

        if S.noclip then
            if cm.MovementMode ~= 5 then cm:SetMovementMode(5, 0) end
            p:SetActorEnableCollision(false)
            cm.BrakingDecelerationFlying = 0.0
            local rot = pc:GetControlRotation()
            if not ok(KML) then KML = StaticFindObject("/Script/Engine.Default__KismetMathLibrary") end
            local fwd = KML:GetForwardVector(rot)
            local right = KML:GetRightVector(rot)
            local x, y, z = 0.0, 0.0, 0.0
            if keyDown(pc, "W") then x = x + fwd.X; y = y + fwd.Y; z = z + fwd.Z end
            if keyDown(pc, "S") then x = x - fwd.X; y = y - fwd.Y; z = z - fwd.Z end
            if keyDown(pc, "D") then x = x + right.X; y = y + right.Y end
            if keyDown(pc, "A") then x = x - right.X; y = y - right.Y end
            if keyDown(pc, "SpaceBar") then z = z + 1.0 end
            if keyDown(pc, "LeftControl") then z = z - 1.0 end
            local len = math.sqrt(x * x + y * y + z * z)
            local spd = NOCLIP_SPEED
            if keyDown(pc, "LeftShift") then spd = spd * 2.5 end
            if len > 0.001 then
                cm.Velocity = { X = x / len * spd, Y = y / len * spd, Z = z / len * spd }
            else
                cm.Velocity = { X = 0.0, Y = 0.0, Z = 0.0 }
            end
        end
    end
end

local function disableNoclip()
    local p = Mods.body()
    if not p then return end
    pcall(function()
        p:SetActorEnableCollision(true)
        local cm = p.CharacterMovement
        cm.Velocity = { X = 0.0, Y = 0.0, Z = 0.0 }
        cm:SetMovementMode(3, 0) -- falling -> lands into walking
    end)
    -- inside a wall or under the map: back to where you last stood
    pcall(function()
        if Mods.safe and not (p:K2_TeleportTo(p:K2_GetActorLocation(), p:K2_GetActorRotation()) and Mods.floorBelow(p)) then
            p:K2_SetActorLocation(Mods.safe, false, {}, true)
        end
    end)
end

---------------------------------------------------------------------------
-- Slower tick: world objects
---------------------------------------------------------------------------
local function tickWorld()
    if S.lockpick then
        for _, lp in ipairs(findAll(LOCKPICK_CLASSES)) do
            pcall(function()
                setWithOrig(lp, "PickMultiplier", 100.0)
                setWithOrig(lp, "PickMaxChange", 1.0)
            end)
        end
    end

    if S.drill then
        local tools = FindAllOf("ToolComponent_C")
        if tools then
            for _, t in ipairs(tools) do
                if ok(t) then pcall(setWithOrig, t, "ToolDamage", 1000) end
            end
        end
    end

    if S.ghost then
        local senses = FindAllOf("PawnSensingComponent")
        if senses then
            for _, s in ipairs(senses) do
                if ok(s) then
                    pcall(function()
                        setWithOrig(s, "bSeePawns", false)
                        setWithOrig(s, "bHearNoises", false)
                    end)
                end
            end
        end
        for _, cam in ipairs(findAll(CAMERA_CLASSES)) do
            pcall(setWithOrig, cam, "Ignored?", true)
        end
    end

    tickLootValue()

    if S.freeze then
        for _, n in ipairs(findAll(ENEMY_CLASSES)) do
            if not Squad.isGuard(n) then pcall(setWithOrig, n, "CustomTimeDilation", 0.0) end
        end
        for _, n in ipairs(findAll(CIVILIAN_CLASSES)) do pcall(setWithOrig, n, "CustomTimeDilation", 0.0) end
    end
end

---------------------------------------------------------------------------
-- One-shot actions
---------------------------------------------------------------------------
local function unlockDoors()
    local n = 0
    for _, d in ipairs(findAll(DOOR_CLASSES)) do
        if d["Locked?"] or d["PowerLocked?"] then
            if pcall(function() d:UnlockDoor(true) end) then n = n + 1 end
        end
    end
    notify(n == 0 and "No locked doors left" or "Doors unlocked: " .. n)
end

local function unlockPadlocks()
    local n = 0
    for _, l in ipairs(findAll(PADLOCK_CLASSES)) do
        if not l["Unlocked?"] and not l["Triggers alarm?"] then
            if pcall(function() l:Unlock() end) then n = n + 1 end
        end
    end
    notify(n == 0 and "No padlocks to open" or "Padlocks opened: " .. n)
end

local function empCameras()
    local n = 0
    for _, c in ipairs(findAll(CAMERA_CLASSES)) do
        if pcall(function() c:OnEMP(600.0) end) then n = n + 1 end
    end
    notify(n == 0 and "No cameras here" or "Cameras knocked out: " .. n)
end

local function killEnemies()
    local p = getPlayer()
    local n = 0
    for _, e in ipairs(findAll(ENEMY_CLASSES)) do
        if not e["Dead?"] and not Squad.isGuard(e) then
            if pcall(function() e:TakeDamage(100000, p) end) then n = n + 1 end
        end
    end
    notify(n == 0 and "Nobody left to kill" or "Guards and cops killed: " .. n)
end

---------------------------------------------------------------------------
-- Getting back up (only when this game is the host's, the others just copy it)
--
-- Going down empties your hands half a second later, and every 5 seconds the game checks
-- whether everybody is down. If so it shows the game over screen, which doesn't go away
-- again by itself.
---------------------------------------------------------------------------
local Revive = {}

local function isHost(p)
    local good, host = pcall(function() return p:HasAuthority() end)
    return good and host == true
end

function Revive.friends(p) -- is anybody else here, and is one of them still standing
    local any, standing = false, false
    for _, o in ipairs(findAll({ "PlayerCharacter_C", "PlayerCharacter_Rain_C" })) do
        if addr(o) ~= addr(p) then any = true; standing = standing or not o["Downed?"] end
    end
    return any, standing
end

function Revive.now(p)
    p:ReviveClient() -- what the game does when a friend has picked you up
    pcall(function() p:GiveImmunityLevel(3.0) end) -- seconds, or you're down again straight away
    Revive.downSince = nil
    Revive.gunAt = os.clock() + 0.7                 -- once the game has finished emptying your hands
    Revive.watchUntil = os.clock() + 1.5
end

-- the check can come just before you're up again: take the game over screen away
function Revive.clearGameOver(pc)
    for _, w in ipairs(findAll({ "GameOverUI_C" })) do
        if w:IsInViewport() then
            w:RemoveFromParent()
            Revive.screenGone = true
            if UI.open then
                Gui.took = addr(pc) -- closing the window gives the mouse back to the game
            else
                pc.bShowMouseCursor = false
                StaticFindObject("/Script/UMG.Default__WidgetBlueprintLibrary"):SetInputMode_GameOnly(pc)
            end
        end
    end
end

function Revive.step(p, pc)
    local now, down = os.clock(), p["Downed?"] == true
    if down then
        if not isHost(p) then return end
        if not S.autoRevive then
            -- the game only ever shows its game over screen once per level, so after taking it
            -- away there's no restart button any more
            if Revive.screenGone and not Revive.told then
                Revive.told = true
                notify("Press F1 to get back up")
            end
            return
        end
        if not Revive.downSince then
            Revive.downSince = now
            -- with friends around, stay down for a moment so their games notice both the fall and
            -- getting up. When nobody is left standing that has to be quick.
            local any, standing = Revive.friends(p)
            Revive.wait = standing and 0.5 or any and 0.12 or 0
            if any then pcall(function() p:ForceNetUpdate() end) end
        end
        if now - Revive.downSince >= Revive.wait then Revive.now(p) end
        return
    end
    Revive.downSince, Revive.told = nil, nil
    if Revive.watchUntil then
        if now < Revive.watchUntil then try(Revive.clearGameOver, pc) else Revive.watchUntil = nil end
    end
    if Revive.gunAt then
        if now >= Revive.gunAt and not p["SwitchingGun?"] then
            Revive.gunAt = nil
            -- slot 2 is empty hands. Leave it if you've already grabbed something yourself
            if (Revive.slot or 2) ~= 2 and p.EquippedSlot == 2 and not ok(p.HoldingActor) then
                pcall(function() p:SwitchGunEvent(Revive.slot) end)
            end
        end
    elseif not p["SwitchingGun?"] then
        Revive.slot = p.EquippedSlot -- what to put back in your hands
    end
end

function Revive.forget()
    Revive.slot, Revive.downSince, Revive.gunAt, Revive.watchUntil = nil, nil, nil, nil
    Revive.screenGone, Revive.told = nil, nil
end

local function healSelf()
    local p = getPlayer()
    if not p then return notify("Not in a heist") end
    if p["Downed?"] then
        if not isHost(p) then return notify("You're not the host, so a friend has to pick you up") end
        Revive.now(p)
        return notify("Back on your feet")
    end
    pcall(function() p.Health = p.MaxHealth end)
    notify("Healed")
end

local function winHeist()
    local p = getPlayer()
    if not p then return notify("Not in a heist") end
    local good, host = pcall(function() return p:HasAuthority() end)
    local button = findAll({ "LeaveButton_C", "SetupLeaveButton_C" })[1]
    if good and host and button then
        -- the game's own "everyone is in the truck" ending: pays cash + XP to every player
        if heistEnded then return notify("This heist is already over") end
        local truck = button["As Robber Truck"]
        if not ok(truck) then return notify("The heist is still starting, try again in a moment") end
        heistEnded = true
        truck["CanEndGame?"] = true
        button:EndGame()
        notify("Heist won for everyone")
    else
        p:WinGame()
        notify("Heist won (only for you, you're not the host)")
    end
end

---------------------------------------------------------------------------
-- Item spawner
---------------------------------------------------------------------------
local GS = nil
local function loadClass(path)
    local cls = StaticFindObject(path)
    if ok(cls) then return cls end
    -- "/Game/X/Goldbar.Goldbar_C" -> load blueprint asset "/Game/X/Goldbar.Goldbar"
    local pkg = path:match("^(.-)%.")
    local assetName = pkg and pkg:match("([^/]+)$")
    if pkg and assetName then
        local good, err = pcall(function() LoadAsset(pkg .. "." .. assetName) end)
        if not good then log("LoadAsset failed for " .. pkg .. ": " .. tostring(err)) end
    end
    cls = StaticFindObject(path)
    if ok(cls) then return cls end
    return nil
end

local function spawnSelected()
    if paused then return notify("Wait for the level to finish loading") end
    local p, pc = getPlayer()
    if not p then return notify("Item spawning works once you're in a heist") end
    local entry = SPAWNABLE[S.spawnIdx]
    local cls = loadClass(entry[2])
    if not cls then return notify("Could not load " .. entry[1]) end
    if not ok(GS) then GS = StaticFindObject("/Script/Engine.Default__GameplayStatics") end
    if not ok(KML) then KML = StaticFindObject("/Script/Engine.Default__KismetMathLibrary") end

    local camLoc = pc.PlayerCameraManager:GetCameraLocation()
    local rot = pc:GetControlRotation()
    local yawOnly = { Pitch = 0.0, Yaw = rot.Yaw, Roll = 0.0 }
    local fwd = KML:GetForwardVector(yawOnly)
    local right = KML:GetRightVector(yawOnly)
    local count = SPAWN_COUNTS[S.spawnCountIdx]
    local spawned = 0

    for i = 1, count do
        local col = (i - 1) % 10 - 4.5         -- 10 side by side
        local row = math.floor((i - 1) / 10)   -- further rows go away from you
        local x = camLoc.X + fwd.X * (160 + row * 35) + right.X * col * 30
        local y = camLoc.Y + fwd.Y * (160 + row * 35) + right.Y * col * 30
        local z = camLoc.Z - 20
        local tr = {
            Rotation = { X = 0.0, Y = 0.0, Z = 0.0, W = 1.0 },
            Translation = { X = x, Y = y, Z = z },
            Scale3D = { X = 1.0, Y = 1.0, Z = 1.0 },
        }
        local good, err = pcall(function()
            -- 2 = AdjustIfPossibleButAlwaysSpawn
            local a = GS:BeginDeferredActorSpawnFromClass(p, cls, tr, 2, nil)
            if ok(a) then
                GS:FinishSpawningActor(a, tr)
                spawned = spawned + 1
            end
        end)
        if not good then
            log("spawn error: " .. tostring(err))
            break
        end
    end
    notify(string.format("%s x%d spawned", shortName(entry[1]), spawned))
end

function tickLootValue()
    local mult = LOOT_MULTS[S.lootIdx]
    if mult == 1 then return end
    for _, o in ipairs(findAll(LOOT_CLASSES)) do
        if not bonus[addr(o)] then pcall(function()
            local k = addr(o) .. "|Value"
            local base = orig[k] and orig[k].value or o.Value
            local want = math.min(math.floor(base * mult), 2000000000)
            if o.Value ~= want then setWithOrig(o, "Value", want) end
        end) end
    end
end

---------------------------------------------------------------------------
-- Lobby gifts (host only)
-- Every player's cash and XP live in THEIR save, and the game has no "give cash"
-- network call. What it does have: at the end of a heist each player's own game
-- pays them the truck's total take + the XP of the loot inside it. So a gift is a
-- bonus item inside the truck; the normal payout then gives it to everyone.
---------------------------------------------------------------------------
local function lobbyInfo()
    local pc = getPC()
    if not pc then return nil, false, 0 end
    local good, auth = pcall(function() return pc:HasAuthority() end)
    local n = 0
    for _, c in ipairs(findAll(CONTROLLER_CLASSES)) do
        pcall(function() if ok(c.PlayerState) then n = n + 1 end end)
    end
    return pc, good and auth == true, n
end

local function findTruck()
    local t = findAll({ "RobberTruck_C", "SetupRobberTruck_C" })[1]
    if t and ok(t.MoneyOverlapper) then return t end
    return nil
end

local function putGiftInTruck(p, cash, xp)
    local truck = findTruck()
    if not truck then return false, "no escape truck on this map" end
    local cls = loadClass(V .. "Money_base.Money_base_C")
    if not cls then return false, "could not load the money item" end
    if not ok(GS) then GS = StaticFindObject("/Script/Engine.Default__GameplayStatics") end
    local c = truck.MoneyOverlapper:K2_GetComponentLocation()
    local tr = {
        Rotation = { X = 0.0, Y = 0.0, Z = 0.0, W = 1.0 },
        Translation = { X = c.X, Y = c.Y, Z = c.Z },
        Scale3D = { X = 1.0, Y = 1.0, Z = 1.0 },
    }
    local a = GS:BeginDeferredActorSpawnFromClass(p, cls, tr, 1, nil) -- 1 = always spawn, exactly here
    if not ok(a) then return false, "spawn failed" end
    a.Value, a.EXP = cash, xp
    GS:FinishSpawningActor(a, tr)
    if not ok(a) then return false, "item vanished" end
    bonus[addr(a)] = true
    a.Value, a.EXP = cash, xp   -- the item randomises its value by 1% when it spawns
    pcall(function() a.StaticMeshComponent:SetSimulatePhysics(false) end) -- stay put in the truck
    return true, truck.TotalTake
end

-- returns true if the gift went to the whole lobby
local function giftLobby(cash, xp)
    if not S.share then return false end
    local pc, host, players = lobbyInfo()
    if not pc or not host or players < 2 then return false end
    local p = getPlayer(pc)
    if not p or not findTruck() then return false end
    if heistEnded then notify("This heist is already over"); return true end
    local asked = cash + xp
    cash, xp = math.min(cash, GIFT_CASH_MAX - giftedCash), math.min(xp, GIFT_XP_MAX - giftedXP) + 0.0
    if cash + xp <= 0 then
        notify("That's the limit for one heist: $100,000,000 and 1,000,000 XP")
        return true
    end
    local good, done, info = pcall(putGiftInTruck, p, cash, xp)
    if not good or not done then
        notify("Lobby gift failed: " .. tostring(good and info or done))
        return true
    end
    giftedCash, giftedXP = giftedCash + cash, giftedXP + xp
    log("truck total take is now $" .. commas(info or 0))
    notify(string.format("%s%s%s for each of you when the heist ends%s",
        giftedCash > 0 and "$" .. commas(giftedCash) or "", giftedCash > 0 and giftedXP > 0 and " and " or "",
        giftedXP > 0 and commas(giftedXP) .. " XP" or "", cash + xp < asked and ", the most for one heist" or ""))
    return true
end

local function giveCash(amount) if not giftLobby(amount, 0.0) then addCash(amount) end end
local function giveXP(amount)   if not giftLobby(0, amount) then addXP(amount) end end

---------------------------------------------------------------------------
-- Level loader (host only: the host's game takes everyone along)
---------------------------------------------------------------------------
local KSL = nil
local Levels = { list = {}, groups = {}, names = {}, owned = {} }
do
    local H, S_, M, A = "/Game/Maps/HeistMaps/", "/Game/Maps/SetupMaps/", "/Game/Maps/", "/Game/Assets/Polygon"
    -- name, map, the game's own entry for it. item: sold for Heist Coins, this is its Steam item.
    -- fly: made as scenery, there's nowhere to stand when you arrive
    -- alone: would go wrong for friends (no floor for them either, or it throws them out of the lobby)
    local function group(title, rows)
        local first = #Levels.list + 1
        for _, l in ipairs(rows) do Levels.list[#Levels.list + 1] = l; Levels.names[#Levels.list] = l[1] end
        Levels.groups[title] = { first, #Levels.list }
    end
    group("heists", {
        { "Jewellery Store",      H .. "JewelleryStore",    "JewelleryStore" },
        { "Liberty Hawk Bank",    H .. "Small_Bank",        "Small_Bank" },
        { "Lundenburg Liquors",   H .. "Map_WineStore",     "WineShop" },
        { "Pegasus Museum",       H .. "Museum_night",      "Museum" },
        { "Orbital Bank",         H .. "Knightsbridge_day", "OrbitalBank" },
        { "Mansion",              H .. "Mansion_Car",       "CarMansion" },
        { "Postal Office",        H .. "Map_PostalOffice",  "PostOffice" },
        { "Haunted Mansion",      H .. "Halloween_Mansion", "Halloween" },
        { "Esco Bar",             H .. "Bar_drugs",         "EscoBar",            item = 201 },
        { "Black Diamond Casino", H .. "Casino",            "BlackDiamondCasino", item = 200 },
        { "FIA Offices",          H .. "CIA_Base",          "FIA",                item = 203 },
        { "Harbour",              H .. "Map_Harbour",       "Harbour",            item = 204 },
        { "Rodman Research",      H .. "Map_Sciencelab",    "Sciencelab",         item = 202 },
        { "Data Center",          H .. "Map_AIDataCenter",  "Datacenter",         item = 205 },
    })
    group("jobs", {
        { "Tutorial, loud",       H .. "Tutorial_Loud" },
        { "Tutorial, quiet",      H .. "Tutorial_Stealth", alone = true },
        { "Delivery schedule",    S_ .. "Setup_Jewellery/Map_Setup_jewellery_1" },
    })
    group("unfinished", {
        { "Old bank",             M .. "Bank" },
        { "Bank cut in half",     M .. "BankCutInHalf" },
        { "High-rise",            M .. "HighRise" },
        { "News station",         M .. "Map_NewsStation" },
        { "Construction site",    S_ .. "SetupBaseMaps/Setup_ConstructionSite" },
        { "Underground site",     S_ .. "SetupBaseMaps/Setup_UndergroundConstructionSite", fly = true, alone = true },
        { "Military base",        S_ .. "SetupBaseMaps/Setup_MilitaryBase" },
        { "Mail depot",           S_ .. "SetupBaseMaps/Setup_PostalOffice" },
        { "Shady warehouse",      S_ .. "SetupBaseMaps/Setup_ShadyWarehouse" },
        { "Small map",            M .. "Small_Map_Presset" },
        { "Example map",          M .. "ExampleMap" },
        { "Test map",             M .. "TestMap" },
        { "Empty test map",       M .. "TestMap_empty" },
        { "Job test map",         S_ .. "SetupTestMap" },
    })
    group("photo", {
        { "Photo set",            M .. "ImageScene" },
        { "Photo set, Halloween", M .. "ImageScene_Halloween" },
        { "Photo set, outfits",   M .. "ImageScene_Skins" },
        { "Steam picture",        M .. "SteamUpdateImage" },
        { "TikTok set",           M .. "TikTokScene" },
    })
    group("scenery", {
        { "City",                 A .. "City/Maps/Demonstration", fly = true, alone = true },
        { "City in the evening",  A .. "City/Maps/Demonstration_Evening", fly = true, alone = true },
        { "Casino street",        A .. "Casino/Maps/Demo_Scene", fly = true, alone = true },
        { "Building site",        A .. "Construction/Maps/Demonstration" },
        { "Gang town",            A .. "GangWarfare/Maps/Demonstation" },
        { "War zone",             A .. "Military/Scenes/Demo" },
        { "Office",               A .. "Office/Maps/Demonstration", fly = true, alone = true },
        { "Night club",           A .. "NightClubs/Maps/Demo_NightClub_01", fly = true, alone = true },
        { "Dance club",           A .. "NightClubs/Maps/Demo_DanceClub_01", fly = true, alone = true },
        { "Dive bar",             A .. "NightClubs/Maps/Demo_Dive_Bar_01", fly = true, alone = true },
        { "Rooftop bar",          A .. "NightClubs/Maps/Demo_Rooftop_Bar_01", fly = true, alone = true },
        { "City parts",           A .. "City/Maps/Overview", fly = true, alone = true },
        { "Casino parts",         A .. "Casino/Maps/Overview", fly = true, alone = true },
        { "Club parts",           A .. "NightClubs/Maps/Overview", fly = true, alone = true },
    })
end

-- Which coin maps are yours. Same rule as the game's map list: in your Steam inventory, or in the
-- maps saved with your profile. The game only fetches the inventory in the main menu, so remember it.
function Levels.look(pc)
    local function each(list, fn) pcall(function() list:ForEach(function(_, e) pcall(fn, e:get()) end) end) end
    each(pc.InventoryResultItems, function(d) if d.Quantity > 0 then Levels.owned[d.Definition.Value] = true end end)
    each(pc.UnlockedMaps, function(c)
        local n = c:GetFName():ToString()
        for _, l in ipairs(Levels.list) do if l.item and n == "ShopItem_Map_" .. l[3] .. "_C" then Levels.owned[l.item] = true end end
    end)
end

function Levels.locked(i) local l = Levels.list[i]; return l.item ~= nil and not Levels.owned[l.item] end

local function mayTravel()
    if paused or Levels.go then return false, "Wait for the level to finish loading" end
    local pc, host, players = lobbyInfo()
    if not pc then return false, "Wait for the level to finish loading" end
    if not host then return false, "Only the host can load a level" end
    return true, nil, math.max(players, 1)
end

function Levels.load()
    local l = Levels.list[S.levelIdx]
    if Levels.locked(S.levelIdx) then return notify(l[1] .. " costs Heist Coins. Buy it in the game's map list first") end
    local good, why, players = mayTravel()
    if not good then return notify(why) end
    if l.alone and players > 1 then return notify(l[1] .. " doesn't work with friends. Load it when you're alone") end
    notify("Loading " .. l[1])
    Levels.go, Gui.want = { map = l[2], level = l, players = players }, false -- leaves once the window is closed
end

function Levels.menu()
    local good, why = mayTravel()
    if not good then return notify(why) end
    notify("Going to the main menu")
    Levels.go, Gui.want = { map = "/Game/Maps/Menu/MainMenu" }, false
end

-- the map we're on, like "/Game/Maps/TestMap"
function Levels.here(pc)
    local good, name = pcall(function() return pc:GetFullName():match("%s(/[^%.]+)%.") end)
    return good and name or ""
end

function Levels.step(pc)
    local lobby = Levels.here(pc) == "/Game/Maps/Menu/MainMenu"
    if lobby or not getPlayer(pc) then Levels.look(pc) end
    if Levels.arriving and getPlayer(pc) then Levels.arrived(pc) end
    local go = Levels.go
    if not go or go.left or UI.open then return end
    local gi = findAll({ "RobberGI_C" })[1]
    if lobby and go.level and not go.closed then
        -- like the game's own Start button: no strangers joining halfway, then a moment for Steam
        go.closed, go.at = true, os.clock() + 1
        pcall(function() gi:SetLobbyType("Private", false) end)
    end
    if go.at and os.clock() < go.at then return end
    go.left = true
    if go.level then
        -- some maps wait for as many players as the last heist had, unless told otherwise
        pcall(function() gi.ConnectedPlayers = go.players end)
        pcall(function() -- the game's own note of which heist this is
            local entry = go.level[3] and "/Game/Maps/Menu/BP/Shop/Maps/ShopItem_Map_" .. go.level[3]
            local cls = entry and loadClass(entry .. ".ShopItem_Map_" .. go.level[3] .. "_C")
            if cls then gi.SelectedMap = cls end
        end)
    end
    if not ok(KSL) then KSL = StaticFindObject("/Script/Engine.Default__KismetSystemLibrary") end
    KSL:ExecuteConsoleCommand(pc, "servertravel " .. go.map, pc) -- how the game starts a heist too
    Levels.giveUpAt = os.clock() + 20
end

-- still here after 20 seconds: a slow computer, or it didn't work. Let them try again
function Levels.stuck()
    if Levels.go and Levels.go.left and os.clock() > Levels.giveUpAt then
        Levels.go = nil
        notify("Still loading. If nothing happens, try another level")
    end
end

-- called when a level has finished loading, also after the game's own restart
function Levels.arrived(pc)
    Levels.go, Levels.arriving = nil, true
    local p, here = getPlayer(pc), Levels.here(pc)
    if not p then return end -- not put into the level yet: Levels.step tries again
    Levels.arriving = nil
    if not isHost(p) then return end
    for _, l in ipairs(Levels.list) do
        if l.fly and l[2] == here then
            Levels.flying = not S.noclip
            S.noclip = true
            pcall(function() p:K2_SetActorLocation({ X = 0.0, Y = 0.0, Z = 300.0 }, false, {}, true) end) -- you've been falling
            return notify("There's no floor to start on here, so you can fly")
        end
    end
end

function Levels.forget()
    Levels.arriving = nil
    if Levels.flying then S.noclip, Levels.flying = false, nil end
end

---------------------------------------------------------------------------
-- Teleport / loot movement
---------------------------------------------------------------------------
local LOOT_ITEM_CLASSES = {}
for _, c in ipairs(LOOT_CLASSES) do
    if c ~= "BP_CarValueOverlapper_C" then LOOT_ITEM_CLASSES[#LOOT_ITEM_CLASSES + 1] = c end
end

local function teleportCrosshair()
    local p, pc = getPlayer()
    if not p then return notify("Teleport works once you're in a heist") end
    if not ok(KSL) then KSL = StaticFindObject("/Script/Engine.Default__KismetSystemLibrary") end
    if not ok(KML) then KML = StaticFindObject("/Script/Engine.Default__KismetMathLibrary") end
    local cam = pc.PlayerCameraManager:GetCameraLocation()
    local crot = pc:GetControlRotation()
    local fwd = KML:GetForwardVector(crot)
    local far = { X = cam.X + fwd.X * 10000, Y = cam.Y + fwd.Y * 10000, Z = cam.Z + fwd.Z * 10000 }
    local hit, dest = {}, nil
    local good, res = pcall(function()
        return KSL:LineTraceSingle(p, cam, far, 0, false, {}, 0, hit, true,
            { R = 1.0, G = 0.0, B = 0.0, A = 1.0 }, { R = 0.0, G = 1.0, B = 0.0, A = 1.0 }, 0.0)
    end)
    if good and res then
        pcall(function()
            local h = hit.OutHit or hit
            local loc = h.ImpactPoint or h.Location
            if loc and loc.X then
                -- step back from the wall a bit and lift up so we land standing
                dest = { X = loc.X - fwd.X * 60, Y = loc.Y - fwd.Y * 60, Z = loc.Z + 100 }
            end
        end)
    elseif not good then
        log("crosshair trace failed, using blink: " .. tostring(res))
    end
    if not dest then -- nothing hit / trace unavailable: blink 15 m forward
        dest = { X = cam.X + fwd.X * 1500, Y = cam.Y + fwd.Y * 1500, Z = cam.Z + fwd.Z * 1500 }
    end
    local rot = { Pitch = 0.0, Yaw = crot.Yaw, Roll = 0.0 }
    local moved = false
    pcall(function() moved = p:K2_TeleportTo(dest, rot) end)
    if not moved then
        pcall(function() p:K2_SetActorLocation(dest, false, {}, true); moved = true end)
    end
    notify(moved and "Teleported" or "Teleport blocked (no room there)")
end

-- loot lying around (not carried, not already in a bag)
local function freeLoot()
    local res = {}
    for _, o in ipairs(findAll(LOOT_ITEM_CLASSES)) do
        local free = not bonus[addr(o)]
        pcall(function()
            if ok(o:GetAttachParentActor()) then free = false end
            local pic = o.PickupItemComponent
            if ok(pic) and pic["Picked up?"] then free = false end
        end)
        if free then res[#res + 1] = o end
    end
    return res
end

local function moveActor(o, x, y, z)
    pcall(function() o:K2_SetActorLocation({ X = x, Y = y, Z = z }, false, {}, true) end)
    pcall(function()
        local r = o.RootComponent
        if ok(r) then r:SetPhysicsLinearVelocity({ X = 0.0, Y = 0.0, Z = 0.0 }, false, FName("None")) end
    end)
end

local function lootMagnet()
    local p, pc = getPlayer()
    if not p then return notify("Loot magnet works once you're in a heist") end
    if not ok(KML) then KML = StaticFindObject("/Script/Engine.Default__KismetMathLibrary") end
    local loc = p:K2_GetActorLocation()
    local yaw = { Pitch = 0.0, Yaw = pc:GetControlRotation().Yaw, Roll = 0.0 }
    local fwd, right = KML:GetForwardVector(yaw), KML:GetRightVector(yaw)
    local n = 0
    for i, o in ipairs(freeLoot()) do
        local col = (i - 1) % 10 - 4.5
        local row = math.floor((i - 1) / 10)
        moveActor(o, loc.X + fwd.X * (150 + row * 35) + right.X * col * 30,
                     loc.Y + fwd.Y * (150 + row * 35) + right.Y * col * 30,
                     loc.Z + 20)
        n = n + 1
    end
    notify(n == 0 and "No loose loot on the map" or "Loot brought to you: " .. n)
end

local function secureAllLoot()
    local truck = FindFirstOf("RobberTruck_C")
    if not ok(truck) then return notify("No escape truck found on this map") end
    local box = truck.MoneyOverlapper
    if not ok(box) then return notify("Truck loot area not found") end
    local c = box:K2_GetComponentLocation()
    local r = 40.0
    pcall(function()
        local e = box:GetScaledBoxExtent()
        r = math.max(20.0, math.min(e.X, e.Y) * 0.6)
    end)
    local perRow = math.max(1, math.floor(2 * r / 25) + 1)
    local perLayer = perRow * perRow
    local n = 0
    for i, o in ipairs(freeLoot()) do
        local k = (i - 1) % perLayer
        local layer = math.floor((i - 1) / perLayer)
        local gx = (k % perRow) * 25 - r
        local gy = math.floor(k / perRow) * 25 - r
        moveActor(o, c.X + gx, c.Y + gy, c.Z + layer * 25)
        n = n + 1
    end
    notify(n == 0 and "No loose loot on the map" or "Loot put in the truck: " .. n)
end

---------------------------------------------------------------------------
-- NPC spawner, enemies and bodyguards (host only)
--
-- Everything is built on the game's own cops: they walk, aim and fire by themselves at
-- whatever "TargetPlayer" is. The game makes their bullets harmless to other NPCs though,
-- so for NPC-vs-NPC fights this code picks the targets and applies the damage.
---------------------------------------------------------------------------
do
local N = "/Game/BP/NPC/"
local NPC_TYPES = {
    { "Cop",                    N .. "Police/NPC_Police_regular.NPC_Police_regular_C",                 police = true },
    { "Cop with helmet",        N .. "Police/NPC_Police_Helmet.NPC_Police_Helmet_C",                   police = true },
    { "SWAT",                   N .. "Police/NPC_Police_Swat.NPC_Police_Swat_C",                       police = true },
    { "Shield cop",             N .. "Police/NPC_Police_Shield.NPC_Police_Shield_C",                   police = true },
    { "Blinding shield cop",    N .. "Police/NPC_Police_BlindingShield.NPC_Police_BlindingShield_C",   police = true },
    { "Juggernaut (2500 HP)",   N .. "Police/NPC_Police_Juggernaut.NPC_Police_Juggernaut_C",           police = true },
    { "Interceptor",            N .. "Police/NPC_Interceptor.NPC_Interceptor_C" },
    { "Security guard", N .. "NPC_Guard.NPC_Guard_C", alert = true },
    { "Halloween guard",        N .. "Halloween/BP_NPC_HalloweenGuard.BP_NPC_HalloweenGuard_C", alert = true },
    { "Butcher",                N .. "Halloween/BP_NPC_HalloweenGuard_Butcher.BP_NPC_HalloweenGuard_Butcher_C", alert = true },
    { "Ghoul cop",              N .. "Halloween/BP_NPC_GhoulPolice.BP_NPC_GhoulPolice_C", alert = true },
    { "Civilian",    N .. "Civilian_NPC.Civilian_NPC_C", civ = true },
}
for i, t in ipairs(NPC_TYPES) do Squad.typeLabels[i] = t[1] end
Squad.types = NPC_TYPES
local NPC_GUNS = {
    { "PoliceGun_Glock_C", N .. "PoliceGuns/PoliceGun_Glock.PoliceGun_Glock_C", dmg = 8 },
    { "PoliceGun_m4_C",    N .. "PoliceGuns/PoliceGun_m4.PoliceGun_m4_C",       dmg = 11 },
    { "PoliceGun_m245_C",  N .. "PoliceGuns/PoliceGun_m245.PoliceGun_m245_C",   dmg = 15 },
}
local POLICE_CLASSES, POLICE_SET = {}, {}
for _, c in ipairs(ENEMY_CLASSES) do
    if c:find("^NPC_Police_") then POLICE_CLASSES[#POLICE_CLASSES + 1] = c; POLICE_SET[c] = true end
end

local SQUAD_MAX_ALIVE   = 60      -- each one thinks and path-finds every moment
local SQUAD_STEP        = 0.25    -- seconds between decisions
local GUARD_SIGHT       = 3500    -- how far bodyguards look for trouble (35 m)
local GUARD_LEASH       = 4500    -- further than this from you: they get brought back
local GUARD_FOLLOW      = 600
local GUARD_HIT_CHANCE  = 0.55    -- per decision
local GUARD_HP_FACTOR   = 4       -- tougher than a normal cop, they fight whole waves

local function className(o) return o:GetClass():GetFName():ToString() end
local function dist2(a, b) local x, y, z = a.X - b.X, a.Y - b.Y, a.Z - b.Z; return x * x + y * y + z * z end
local function sameObj(a, b) return ok(a) and ok(b) and addr(a) == addr(b) end

function Squad.isGuard(o)
    local m = Squad.members[addr(o)]
    return m ~= nil and m.team == "guard"
end

-- a spot people can actually walk on, near the given one
local function walkableNear(ctx, loc, radius)
    local spot
    pcall(function()
        if not ok(Squad.nav) then Squad.nav = StaticFindObject("/Script/NavigationSystem.Default__NavigationSystemV1") end
        local out = {}
        if Squad.nav:K2_GetRandomReachablePointInRadius(ctx, loc, out, radius, nil, nil) then
            local v = out.RandomLocation or out
            if type(v.X) == "number" then spot = { X = v.X, Y = v.Y, Z = v.Z + 100 } end
        end
    end)
    return spot
end

-- where you're looking (first thing hit), at most maxDist away
local function aimPoint(p, pc, maxDist)
    if not ok(KSL) then KSL = StaticFindObject("/Script/Engine.Default__KismetSystemLibrary") end
    if not ok(KML) then KML = StaticFindObject("/Script/Engine.Default__KismetMathLibrary") end
    local cam, f = pc.PlayerCameraManager:GetCameraLocation(), KML:GetForwardVector(pc:GetControlRotation())
    local far = { X = cam.X + f.X * maxDist, Y = cam.Y + f.Y * maxDist, Z = cam.Z + f.Z * maxDist }
    local hit, spot = {}, nil
    pcall(function()
        if KSL:LineTraceSingle(p, cam, far, 0, false, {}, 0, hit, true,
            { R = 1.0, G = 0.0, B = 0.0, A = 1.0 }, { R = 0.0, G = 1.0, B = 0.0, A = 1.0 }, 0.0) then
            local h = hit.OutHit or hit
            local v = h.ImpactPoint or h.Location
            if type(v.X) == "number" then spot = { X = v.X, Y = v.Y, Z = v.Z } end
        end
    end)
    if spot then return spot end
    local me = p:K2_GetActorLocation()
    return { X = me.X + f.X * 800, Y = me.Y + f.Y * 800, Z = me.Z }
end

-- cops can only aim at something carrying a "Head" marker; players have one, NPCs don't
local function makeAimable(npc)
    local a = addr(npc)
    if Squad.aimable[a] then return end
    Squad.aimable[a] = true
    local good, err = pcall(function()
        local head
        pcall(function() head = npc.Head end)
        if not ok(head) then head = npc.Arrow1 end
        head.ComponentTags = { FName("Head") }
    end)
    if not good then try(function() error("could not mark an NPC as a target: " .. tostring(err)) end) end
end

-- "Sensing?" = currently firing; tell the other players' games too so they see them aim
local function setFiring(npc, on)
    if npc["Sensing?"] == on then return end
    npc["Sensing?"] = on
    pcall(function()
        if not ok(Squad.push) then Squad.push = StaticFindObject("/Script/Engine.Default__NetPushModelHelpers") end
        Squad.push:MarkPropertyDirtyFromRepIndex(npc, 29, FName("Sensing?"))
    end)
end

local function setFocus(npc, target)
    pcall(function() local c = npc.Controller; if ok(c) then c:K2_SetFocus(target) end end)
end

local function canSee(npc, target)
    local good, res = pcall(function() return npc.Controller:LineOfSightTo(target, { X = 0.0, Y = 0.0, Z = 0.0 }, false) end)
    return good and res == true
end

local function stunned(npc) return npc["HeadStunned?"] or npc["BodyStunned?"] end

local function gunDamage(npc)
    local d = 10
    pcall(function()
        local g = className(npc.PoliceGun)
        for _, e in ipairs(NPC_GUNS) do if e[1] == g then d = e.dmg end end
    end)
    return d
end

-- npc shoots at target (another NPC); returns true if this step landed a hit
local function fightStep(npc, target, chance, damage)
    makeAimable(target)
    if not sameObj(npc.TargetPlayer, target) then npc:SetTarget(target) end
    setFocus(npc, target)
    if stunned(npc) then return false end
    setFiring(npc, true)
    npc:Shoot() -- the game's own gun loop; ignored if it's already running
    if math.random() < chance then
        target:TakeDamage(damage, npc)
        return true
    end
    return false
end

-- let players walk straight through an NPC. Players' bodies are on the game's "Vehicle"
-- channel (6), not "Pawn". Bullets use another channel, so you can still shoot them.
local function makeWalkThrough(npc, p)
    for _, part in ipairs({ "CapsuleComponent", "Mesh" }) do
        pcall(function() npc[part]:SetCollisionResponseToChannel(6, 0) end)
    end
    pcall(function() p.CapsuleComponent:IgnoreActorWhenMoving(npc, true) end)
    pcall(function() npc.CapsuleComponent:IgnoreActorWhenMoving(p, true) end)
end

-- turn a freshly spawned cop into a bodyguard: it must never notice or hurt players
local function makeGuard(npc)
    pcall(function() npc.PawnSensing:SetSensingUpdatesEnabled(false) end)
    pcall(function() npc.PawnSensing:K2_DestroyComponent(npc) end)
    pcall(function() npc.Sphere:SetGenerateOverlapEvents(false) end)
    pcall(function() npc.Sphere:SetCollisionEnabled(0) end)
    npc.HitChance = 0.0
    npc["canGoCover?"] = false
    npc.DroppedAmmo = 0
    setFiring(npc, false)
    local hp = npc.Health * GUARD_HP_FACTOR
    npc.Health = hp
    return hp
end

function Squad.alive()
    local n, g = 0, 0
    for _, m in pairs(Squad.members) do n = n + 1; if m.team == "guard" then g = g + 1 end end
    return n, g
end

function Squad.spawn()
    local pc, host = lobbyInfo()
    local p = pc and getPlayer(pc)
    if not p then return notify("NPC spawning works once you're in a heist") end
    if not host then return notify("Only the host can spawn NPCs") end
    local kind, side = NPC_TYPES[S.npcIdx], SIDES[S.sideIdx].key
    if kind.civ then side = "civ"
    elseif side ~= "enemy" and not kind.police then
        return notify(shortName(kind[1]) .. " can only be an enemy. Pick a cop instead")
    end
    local cls = loadClass(kind[2])
    if not cls then return notify("Could not load " .. kind[1]) end
    local gun = GUN_CHOICE[S.npcGunIdx].gun
    gun = gun and kind.police and loadClass(NPC_GUNS[gun][2]) or nil
    if not ok(GS) then GS = StaticFindObject("/Script/Engine.Default__GameplayStatics") end

    local me = p:K2_GetActorLocation()
    local center = side == "guard" and me or aimPoint(p, pc, 6000)
    local want, made = NPC_COUNTS[S.npcCountIdx], 0
    local room = SQUAD_MAX_ALIVE - Squad.alive()
    for i = 1, math.min(want, room) do
        local good, err = pcall(function()
            local a = i * 2.4
            local spot = walkableNear(p, center, 350)
                or { X = center.X + math.cos(a) * (150 + i * 12), Y = center.Y + math.sin(a) * (150 + i * 12), Z = center.Z + 100 }
            local tr = {
                Rotation = { X = 0.0, Y = 0.0, Z = 0.0, W = 1.0 },
                Translation = spot,
                Scale3D = { X = 1.0, Y = 1.0, Z = 1.0 },
            }
            local npc = GS:BeginDeferredActorSpawnFromClass(p, cls, tr, 2, nil)
            if not ok(npc) then return end
            if gun then npc.Gun = gun end
            if kind.civ then pcall(function() npc["CausesPenalty?"] = false end) end
            GS:FinishSpawningActor(npc, tr)
            if not ok(npc) then return end
            makeWalkThrough(npc, p)
            local m = { team = side, cls = className(npc) }
            if side == "guard" then m.hp = makeGuard(npc) end
            if kind.alert then npc:AlertGuardSelf() end
            Squad.members[addr(npc)] = m
            made = made + 1
        end)
        if not good then log("NPC spawn error: " .. tostring(err)); break end
    end
    if made < want and room < want then
        notify(string.format("%s x%d spawned. No more than %d can be alive at once", shortName(kind[1]), made, SQUAD_MAX_ALIVE))
    else
        notify(string.format("%s x%d spawned%s", shortName(kind[1]), made, kind.civ and "" or SIDES[S.sideIdx].as))
    end
end

-- every live NPC we spawned, as { npc, member }
local function squadList(team)
    local classes, seen, res = {}, {}, {}
    for _, m in pairs(Squad.members) do
        if not seen[m.cls] then seen[m.cls] = true; classes[#classes + 1] = m.cls end
    end
    for _, o in ipairs(findAll(classes)) do
        local m = Squad.members[addr(o)]
        if m and (not team or m.team == team) then res[#res + 1] = { o, m } end
    end
    return res
end

function Squad.removeAll()
    local n = 0
    for _, e in ipairs(squadList()) do
        if pcall(function() e[1]:K2_DestroyActor() end) then n = n + 1 end
    end
    Squad.members, Squad.duels = {}, {}
    notify(n == 0 and "Nobody to remove" or "Removed: " .. n)
end

function Squad.callGuards()
    local p = getPlayer()
    if not p then return notify("Not in a heist") end
    local me, n = p:K2_GetActorLocation(), 0
    for _, e in ipairs(squadList("guard")) do
        local spot = walkableNear(p, me, 300) or { X = me.X, Y = me.Y, Z = me.Z + 50 }
        if not e[1]["Dead?"] and pcall(function() e[1]:K2_TeleportTo(spot, { Pitch = 0.0, Yaw = 0.0, Roll = 0.0 }) end) then n = n + 1 end
    end
    notify(n > 0 and "Bodyguards called over: " .. n or "You have no bodyguards")
end

-- security guards only count as hostile once they've been alarmed, so bodyguards don't ruin stealth
local function isHostile(o, cls)
    if o["Dead?"] or Squad.isGuard(o) then return false end
    if cls == "NPC_Guard_C" then return o["Armed?"] == true or o["Alert?"] == true end
    return true
end

local function stepGuards(p, me, guards, foes)
    local orders = ORDERS[S.orderIdx].key
    for _, g in ipairs(guards) do
        try(function()
            local npc, m = g.o, g.m
            if S.guardGod or npc.Health > m.hp then npc.Health = m.hp end
            if not stunned(npc) then
                local cm = npc.CharacterMovement
                if orders == "stay" then
                    if cm.MaxWalkSpeed ~= 0 then cm.MaxWalkSpeed = 0.0 end
                elseif cm.MaxWalkSpeed == 0 then cm.MaxWalkSpeed = 400.0 end
            end

            local target
            if orders ~= "hold" then
                local near = {}
                for _, f in ipairs(foes) do
                    local d = dist2(g.loc, f.loc)
                    if d < GUARD_SIGHT * GUARD_SIGHT then near[#near + 1] = { f = f, d = d } end
                end
                -- stay on the current opponent while it can be seen, don't flip between targets
                table.sort(near, function(a, b)
                    local ca, cb = addr(a.f.o) == m.foe, addr(b.f.o) == m.foe
                    if ca ~= cb then return ca end
                    return a.d < b.d
                end)
                for i = 1, math.min(4, #near) do -- line of sight is the expensive part
                    if canSee(npc, near[i].f.o) then target = near[i].f; break end
                end
            end

            local far = dist2(g.loc, me)
            if orders ~= "stay" and far > GUARD_LEASH * GUARD_LEASH then
                local spot = walkableNear(p, me, 400)
                if spot then npc:K2_TeleportTo(spot, { Pitch = 0.0, Yaw = 0.0, Roll = 0.0 }) end
                target = nil
            end

            if target and target.dead then target = nil end
            m.foe = target and addr(target.o) or nil
            if target then
                if fightStep(npc, target.o, GUARD_HIT_CHANCE, gunDamage(npc)) and POLICE_SET[target.cls] then
                    Squad.duels[addr(target.o)] = { guard = addr(npc), untilT = os.clock() + 4 } -- it will shoot back
                end
                if target.o["Dead?"] then target.dead = true end
            else
                setFiring(npc, false)
                if not sameObj(npc.TargetPlayer, p) then
                    setFocus(npc, nil)
                    npc:SetTarget(p) -- the game keeps walking them to whoever this is = following you
                elseif far > GUARD_FOLLOW * GUARD_FOLLOW and orders ~= "stay" and os.clock() > (m.nudge or 0) then
                    m.nudge = os.clock() + 4 -- they normally keep following by themselves; this is for when they get stuck
                    npc:MoveNearTarget(250.0)
                end
            end
        end)
    end
end

-- cops shoot back at a bodyguard that hits them, or one standing closer than their player
local function stepCops(guards, foes)
    local byAddr = {}
    for _, g in ipairs(guards) do byAddr[addr(g.o)] = g end
    local now = os.clock()
    for _, f in ipairs(foes) do
        if POLICE_SET[f.cls] and not f.dead then
            try(function()
                local cop, ca = f.o, addr(f.o)
                local duel, pick = Squad.duels[ca], nil
                if duel and now < duel.untilT then pick = byAddr[duel.guard] end
                if not pick then
                    local best = 1800 * 1800
                    local t = cop.TargetPlayer
                    if ok(t) and not (Squad.fighting[ca]) then best = math.min(best, dist2(f.loc, t:K2_GetActorLocation()) * 0.5) end
                    for _, g in ipairs(guards) do
                        local d = dist2(f.loc, g.loc)
                        if d < best then best, pick = d, g end
                    end
                end
                if pick and not pick.o["Dead?"] and canSee(cop, pick.o) then
                    Squad.fighting[ca] = true
                    fightStep(cop, pick.o, (cop.HitChance or 0.5) * 0.6, math.floor(gunDamage(cop) * 0.6))
                elseif Squad.fighting[ca] then
                    Squad.fighting[ca] = nil -- lost the bodyguard: back to hunting players
                    setFiring(cop, false)
                    cop:SetTarget(nil)
                end
            end)
        end
    end
end

-- "ignores you" enemies: whenever they pick you, point them at a friend instead
local function stepHunters(p)
    local hunters = squadList("hunter")
    if #hunters == 0 then return end
    local friends = {}
    for _, o in ipairs(findAll({ "PlayerCharacter_C", "PlayerCharacter_Rain_C" })) do
        if not sameObj(o, p) and not o["Downed?"] then friends[#friends + 1] = { o = o, loc = o:K2_GetActorLocation() } end
    end
    for _, e in ipairs(hunters) do
        try(function()
            local npc = e[1]
            if npc["Dead?"] or Squad.fighting[addr(npc)] then return end
            local atMe = sameObj(npc.TargetPlayer, p)
            npc.HitChance = atMe and 0.0 or 0.5
            if not atMe then return end
            setFiring(npc, false)
            local loc, best, pick = npc:K2_GetActorLocation(), math.huge, nil
            for _, f in ipairs(friends) do
                local d = dist2(loc, f.loc)
                if d < best then best, pick = d, f.o end
            end
            if pick then setFocus(npc, pick); npc:SetTarget(pick) end
        end)
    end
end

-- the police wave director counts our NPCs as its own; give it that many extra slots
local function keepWavesComing(count)
    if S.noPolice then Squad.waveWritten = nil; return end
    for _, w in ipairs(findAll({ "PoliceWaveSpawner_C" })) do
        local cur = w.MaxPoliceAmount
        if cur ~= Squad.waveWritten then Squad.waveBase = Mods.policeBase or cur end
        local want = math.max(Squad.waveBase + count, Mods.policeBase and 30 or 0)
        if cur ~= want then w.MaxPoliceAmount = want end
        Squad.waveWritten = want
        local now, others = os.clock(), -count
        local seen = {}
        for _, o in ipairs(findAll(POLICE_CLASSES)) do
            if not seen[addr(o)] and not o["Dead?"] then seen[addr(o)] = true; others = others + 1 end
        end
        if count < 2 or others > 1 or not w["CopsAlerted?"] or w["WavePause?"] or (w.CurrentWaveRemain or 0) > 0 then Squad.quietSince = nil
        elseif not Squad.quietSince then Squad.quietSince = now
        elseif now - Squad.quietSince > 35 then Squad.quietSince = nil; w:ForceNewWave() end
    end
end

function Squad.tick(p)
    if next(Squad.members) == nil then
        if Squad.waveWritten then keepWavesComing(0); Squad.waveWritten = nil end
        return
    end
    if os.clock() < Squad.nextStep then return end
    Squad.nextStep = os.clock() + SQUAD_STEP
    if os.clock() > (Squad.nextAimReset or 0) then Squad.aimable, Squad.nextAimReset = {}, os.clock() + 15 end
    local _, host = lobbyInfo()
    if not host then return end

    -- forget the dead and the removed; only objects found alive right now get touched
    local guards, live, count = {}, {}, 0
    for _, e in ipairs(squadList()) do
        local o, m = e[1], e[2]
        if not o["Dead?"] then
            live[addr(o)] = m
            if POLICE_SET[m.cls] then count = count + 1 end
            if m.team == "guard" then guards[#guards + 1] = { o = o, m = m, loc = o:K2_GetActorLocation() } end
        end
    end
    for a, m in pairs(Squad.members) do
        if not live[a] and m.team == "guard" then notify("A bodyguard went down") end
    end
    Squad.members = live
    keepWavesComing(count)

    if #guards > 0 then
        local foes = {}
        for _, cls in ipairs(ENEMY_CLASSES) do
            for _, o in ipairs(findAll({ cls })) do
                if isHostile(o, cls) then foes[#foes + 1] = { o = o, cls = cls, loc = o:K2_GetActorLocation() } end
            end
        end
        stepGuards(p, p:K2_GetActorLocation(), guards, foes)
        stepCops(guards, foes)
    elseif next(Squad.fighting) then
        for _, o in ipairs(findAll(POLICE_CLASSES)) do -- last bodyguard died: cops go back to players
            if Squad.fighting[addr(o)] and not o["Dead?"] then pcall(function() setFiring(o, false); o:SetTarget(nil) end) end
        end
        Squad.fighting = {}
    end
    stepHunters(p)
end
end -- NPC spawner

---------------------------------------------------------------------------
-- ESP (boxes + labels drawn with UMG, visible through walls)
---------------------------------------------------------------------------
local ESP_LABELS, ESP_BOXES = 70, 30
local WLL = nil
local espTargets, espNextScan, espShown, espWarned = {}, 0, false, false
local ESP_COL = {
    enemy = { R = 1.0,  G = 0.25, B = 0.25, A = 1.0 },
    guard = { R = 0.25, G = 0.7,  B = 1.0,  A = 1.0 },
    civ   = { R = 0.85, G = 0.85, B = 0.85, A = 1.0 },
    cam   = { R = 1.0,  G = 0.85, B = 0.1,  A = 1.0 },
    loot  = { R = 0.3,  G = 1.0,  B = 0.4,  A = 1.0 },
    friend = { R = 0.45, G = 0.95, B = 0.95, A = 1.0 }, friendDown = { R = 1.0, G = 0.1, B = 0.1, A = 1.0 },
    thing = { R = 1.0,  G = 0.55, B = 0.95, A = 1.0 },
}

local NAMES = {
    NPC_Police_base_C = "Cop", NPC_PowerboxDefuser_C = "Cop at a power box", NPC_Guard_C = "Guard",
    Valueable_CasinoChips100_C = "Casino chips", Valueable_CasinoChips500_C = "Casino chips", packet_drug_C = "Drug packet",
    Jewelry_Rings_C = "Rings", Jewelry_bracelets_C = "Bracelet", Jewelry_necklace_01_C = "Necklace", Jewelry_necklace_02_C = "Necklace",
    Valuable_beaker_C = "Beaker", Valuable_beaker2_C = "Beaker",
}
for _, list in ipairs({ SPAWNABLE, Squad.types }) do
    for _, e in ipairs(list) do
        local cls = e[2]:match("%.([^%.]+)$")
        NAMES[cls] = NAMES[cls] or shortName(e[1])
    end
end
-- called at start and whenever a colour changes
function Cfg.paintEsp()
    ESP_COL.enemy, ESP_COL.guard, ESP_COL.loot = Cfg.bright(Cfg.enemyColor), Cfg.bright(Cfg.guardColor), Cfg.bright(Cfg.lootColor)
    for _, l in ipairs(UI.espLabels or {}) do l.kind = nil end -- forces a repaint
    for _, b in ipairs(UI.espBoxes or {}) do for _, side in ipairs(b) do side.kind = nil end end
end
Cfg.paintEsp()

local function prettyName(o)
    local n = o:GetClass():GetFName():ToString()
    return NAMES[n] or (n:find("^Valuable_wine") and "Wine") or (n:gsub("_C$", ""):gsub("_", " "))
end

local function project(pc, loc)
    if not ok(WLL) then WLL = StaticFindObject("/Script/UMG.Default__WidgetLayoutLibrary") end
    local out = {}
    local good, res = pcall(function() return WLL:ProjectWorldLocationToWidgetPosition(pc, loc, out, false) end)
    if not good then
        if not espWarned then espWarned = true; log("ESP projection error: " .. tostring(res)) end
        return nil
    end
    if not res then return nil end -- behind the camera
    local x, y
    pcall(function()
        local sp = out.ScreenPosition or out
        x, y = sp.X, sp.Y
    end)
    if type(x) ~= "number" then
        if not espWarned then espWarned = true; log("ESP projection returned no position") end
        return nil
    end
    return x, y
end

local function scanEsp()
    local t = {}
    if S.esp then
        for _, o in ipairs(findAll(ENEMY_CLASSES)) do 
            local friendly = Squad.isGuard(o)
            t[#t + 1] = { o = o, kind = friendly and "guard" or "enemy", name = friendly and "Bodyguard" or prettyName(o) }
        end
        for _, o in ipairs(findAll(CIVILIAN_CLASSES)) do t[#t + 1] = { o = o, kind = "civ", name = "Civilian" } end
        for _, o in ipairs(findAll(CAMERA_CLASSES)) do t[#t + 1] = { o = o, kind = "cam", name = "Camera" } end
    end
    if S.lootEsp then
        for _, o in ipairs(findAll(LOOT_ITEM_CLASSES)) do
            if not bonus[addr(o)] then t[#t + 1] = { o = o, kind = "loot", name = prettyName(o) } end
        end
    end
    if S.friendEsp then
        local p = getPlayer()
        if p then Mods.scanFriends(p, function(o, name) t[#t + 1] = { o = o, kind = "friend", name = name } end) end
    end
    if S.thingEsp then
        if os.clock() >= (Mods.thingsAt or 0) then -- many kinds of objects: not as often as people
            Mods.thingsAt, Mods.things = os.clock() + 1, {}
            Mods.scanThings(function(o, name) Mods.things[#Mods.things + 1] = { o = o, kind = "thing", name = name } end)
        end
        for _, e in ipairs(Mods.things) do t[#t + 1] = e end
    end
    espTargets = t
end

local function espWidgetSet(w, visible)
    if w.vis ~= visible then
        w.widget:SetVisibility(visible and 3 or 1)
        w.vis = visible
    end
end

local function hideEsp()
    for _, l in ipairs(UI.espLabels or {}) do pcall(espWidgetSet, l, false) end
    for _, b in ipairs(UI.espBoxes or {}) do
        for _, side in ipairs(b) do pcall(espWidgetSet, side, false) end
    end
    espShown = false
end

local function placeLabel(l, x, y, text, kind)
    if l.text ~= text then l.widget:SetText(FText(text)); l.text = text end
    if l.kind ~= kind then
        l.widget:SetColorAndOpacity({ SpecifiedColor = ESP_COL[kind], ColorUseRule = 0 })
        l.kind = kind
    end
    l.slot:SetPosition({ X = x, Y = y - 2 })
    espWidgetSet(l, true)
end

local function placeBox(b, cx, top, bottom, kind)
    local h = math.max(6, bottom - top)
    local w = h * 0.45
    local left = cx - w / 2
    local rects = {
        { left, top, w, 2 }, { left, bottom - 2, w, 2 },   -- top, bottom
        { left, top, 2, h }, { left + w - 2, top, 2, h },  -- left, right
    }
    for i, side in ipairs(b) do
        if side.kind ~= kind then
            side.widget:SetBrushColor(ESP_COL[kind])
            side.kind = kind
        end
        local r = rects[i]
        side.slot:SetPosition({ X = r[1], Y = r[2] })
        side.slot:SetSize({ X = r[3], Y = r[4] })
        espWidgetSet(side, true)
    end
end

local function drawEsp(p, pc)
    if not (S.esp or S.lootEsp or S.friendEsp or S.thingEsp) or not UI.espLabels then
        if espShown then hideEsp() end
        return
    end
    if os.clock() >= espNextScan then
        scanEsp()
        espNextScan = os.clock() + 0.25
    end
    local cam = pc.PlayerCameraManager:GetCameraLocation()
    local list, me = {}, p:K2_GetActorLocation()
    for _, t in ipairs(espTargets) do
        if ok(t.o) then
            local skip = false
            pcall(function()
                if (t.kind == "enemy" or t.kind == "civ" or t.kind == "guard") and t.o["Dead?"] then skip = true end
                if t.kind == "cam" and (t.o["Destroyed?"] or t.o["Ignored?"]) then skip = true end
            end)
            if not skip then
                local loc = t.o:K2_GetActorLocation()
                local dx, dy, dz = loc.X - cam.X, loc.Y - cam.Y, loc.Z - cam.Z
                t.dist = math.sqrt(dx * dx + dy * dy + dz * dz) / 100
                t.loc = loc
                -- friends always, and nothing for the keycard in your own hand
                if t.kind == "friend" or t.dist <= Cfg.ranges[Cfg.espRange] and not (t.kind == "thing"
                    and (loc.X - me.X) ^ 2 + (loc.Y - me.Y) ^ 2 + (loc.Z - me.Z) ^ 2 < 150 ^ 2) then list[#list + 1] = t end
            end
        end
    end
    table.sort(list, function(a, b)
        -- there's only room for so many labels: friends and keycards before all the loot
        local ra, rb = a.kind == "friend" and 1 or a.kind == "thing" and 2 or 3, b.kind == "friend" and 1 or b.kind == "thing" and 2 or 3
        if ra ~= rb then return ra < rb end
        return a.dist < b.dist
    end)

    local li, bi = 0, 0
    for _, t in ipairs(list) do
        if li >= ESP_LABELS then break end
        local person = (t.kind == "enemy" or t.kind == "civ" or t.kind == "guard" or t.kind == "friend")
        local kind = t.kind
        local hx, hy = project(pc, { X = t.loc.X, Y = t.loc.Y, Z = t.loc.Z + (person and 95 or 20) })
        if hx then
            local text
            if t.kind == "loot" then
                local v = 0
                pcall(function() v = t.o.Value end)
                text = string.format("%s  $%s  %dm", t.name, commas(v or 0), math.floor(t.dist))
            elseif kind == "friend" then
                local down, health = false, ""
                pcall(function() down = t.o["Downed?"] == true; health = math.floor(t.o.Health) .. " HP" end)
                if down then kind = "friendDown" end
                text = string.format("%s  %s  %dm", t.name, down and "DOWN" or health, math.floor(t.dist))
            else
                text = string.format("%s  %dm", t.name, math.floor(t.dist))
            end
            if person and Cfg.espBoxes and bi < ESP_BOXES then
                local fx, fy = project(pc, { X = t.loc.X, Y = t.loc.Y, Z = t.loc.Z - 90 })
                if fx then
                    bi = bi + 1
                    placeBox(UI.espBoxes[bi], (hx + fx) / 2, hy, fy, kind)
                end
            end
            li = li + 1
            placeLabel(UI.espLabels[li], hx, hy, text, kind)
        end
    end
    for i = li + 1, #UI.espLabels do espWidgetSet(UI.espLabels[i], false) end
    for i = bi + 1, #UI.espBoxes do
        for _, side in ipairs(UI.espBoxes[i]) do espWidgetSet(side, false) end
    end
    espShown = true
end

---------------------------------------------------------------------------
-- Toggle side effects (restore values when turned off)
---------------------------------------------------------------------------
---------------------------------------------------------------------------
-- Explosive bullets: the same explosion the game's own frag grenade makes, where a bullet lands.
-- Host only. Everyone sees them, and nobody in the lobby gets hurt by them.
---------------------------------------------------------------------------
Boom.SHOT = "/Game/BP/Player/PlayerCharacter.PlayerCharacter_C:BulletTraceVisuals" -- once for every bullet
-- the damage is also how hard things get thrown around: much more and loot flies out of the building
Boom.SIZES = {
    { label = "Small", radius = 250.0, damage = 1000, every = 0.2,  look = "Explosion_medium" }, -- the grenade has 250 and 500
    { label = "Big",   radius = 500.0, damage = 1600, every = 0.35, look = "Explosion_large" },
    { label = "Huge",  radius = 750.0, damage = 2500, every = 0.6,  look = "Explosion_Giant" },
}
Boom.PLAYERS = { "PlayerCharacter_C", "PlayerCharacter_Rain_C" }

local function plain(v) return { X = v.X + 0.0, Y = v.Y + 0.0, Z = v.Z + 0.0 } end

-- runs in the middle of the game's shooting code, so it only writes down where the bullet landed
function Boom.shot(ctx, hit)
    if not S.boomAll and not isLocalPlayer(ctx) then return end
    local who, now = addr(ctx:get()), os.clock()
    if now - (Boom.last[who] or -1) < Boom.SIZES[S.boomIdx].every or #Boom.queue >= 4 then return end
    local b = {}
    local good, err = pcall(function()
        local h = hit:get()
        if h.bBlockingHit then b.at, b.normal = plain(h.ImpactPoint), plain(h.ImpactNormal) end
    end)
    if not good then
        if not Boom.noted then Boom.noted = true; log("can't read where bullets land, using the crosshair: " .. tostring(err)) end
        if not isLocalPlayer(ctx) then return end
    elseif not b.at then return end -- into the sky
    Boom.queue[#Boom.queue + 1] = b
    Boom.last[who] = now
end

function Boom.explode(p, at, normal)
    local size = Boom.SIZES[S.boomIdx]
    local cls = loadClass("/Game/BP/Explosives/Explosive_NoMesh.Explosive_NoMesh_C")
    if not cls then return notify("Could not load the explosion") end
    if not ok(GS) then GS = StaticFindObject("/Script/Engine.Default__GameplayStatics") end
    -- a bit away from the surface, or the wall it hit takes the whole blast
    local loc = { X = at.X + normal.X * 40, Y = at.Y + normal.Y * 40, Z = at.Z + normal.Z * 40 - 35 }
    -- scorch marks on the floor never fade. After a while go off higher up, where it leaves none
    if normal.Z > 0.5 then
        Boom.marks = Boom.marks + 1
        if Boom.marks > 40 then loc.Z = at.Z + 80 end
    end
    for _, o in ipairs(findAll(Boom.PLAYERS)) do
        pcall(function()
            local l = o:K2_GetActorLocation()
            local d2 = (l.X - loc.X) ^ 2 + (l.Y - loc.Y) ^ 2 + (l.Z - loc.Z) ^ 2
            -- not if something already protects them: this would cut that short
            local a, now = addr(o), os.clock()
            local mine = Boom.safe[a] and now - Boom.safe[a] < 2.5
            if d2 < (size.radius + 200) ^ 2 and (o.DamageImmunity <= 0 or mine and now - Boom.safe[a] > 0.3) then
                o:GiveImmunityLevel(2.0) -- long enough for a slow connection
                Boom.safe[a] = now
            end
        end)
    end
    local tr = { Rotation = { X = 0.0, Y = 0.0, Z = 0.0, W = 1.0 }, Translation = loc, Scale3D = { X = 1.0, Y = 1.0, Z = 1.0 } }
    local e = GS:BeginDeferredActorSpawnFromClass(p, cls, tr, 1, nil)
    if not ok(e) then return end
    e.ExplosionRadius, e.ExplosionDamage, e.Health = size.radius, size.damage, 0
    local look = loadClass("/Game/Models/Particles/" .. size.look .. "." .. size.look)
    if look then e.ExplosiontParticle = look end -- spelled like that in the game
    GS:FinishSpawningActor(e, tr)
    e:ExplodeServer() -- cleans itself up
end

-- what's under the crosshair
function Boom.aim(p, pc)
    if not ok(KSL) then KSL = StaticFindObject("/Script/Engine.Default__KismetSystemLibrary") end
    if not ok(KML) then KML = StaticFindObject("/Script/Engine.Default__KismetMathLibrary") end
    local cam, f, hit = pc.PlayerCameraManager:GetCameraLocation(), KML:GetForwardVector(pc:GetControlRotation()), {}
    local far = { X = cam.X + f.X * 30000, Y = cam.Y + f.Y * 30000, Z = cam.Z + f.Z * 30000 }
    -- 2 = what bullets use. The normal one (0) looks straight through cops
    local found = KSL:LineTraceSingle(p, cam, far, 2, false, {}, 0, hit, true,
        { R = 1.0, G = 0.0, B = 0.0, A = 1.0 }, { R = 0.0, G = 1.0, B = 0.0, A = 1.0 }, 0.0)
    if not found then return nil end
    local h = hit.OutHit or hit
    return plain(h.ImpactPoint), plain(h.ImpactNormal)
end

function Boom.step(p, pc)
    local b = table.remove(Boom.queue, 1) -- one each step, so a shotgun can't make the game stutter
    if not b then return end
    if not isHost(p) then
        Boom.queue = {}
        if not Boom.told then Boom.told = true; notify("Explosive bullets only work when you host or play alone") end
        return
    end
    if not b.at then b.at, b.normal = Boom.aim(p, pc) end
    if b.at then Boom.explode(p, b.at, b.normal) end
end

function Boom.lookingAt()
    local p, pc = getPlayer()
    if not p then return notify("Not in a heist") end
    if not isHost(p) then return notify("Explosions only work when you host or play alone") end
    local at, normal = Boom.aim(p, pc)
    if not at then return notify("Nothing there to blow up") end
    Boom.explode(p, at, normal)
end

function Boom.forget() Boom.queue, Boom.last, Boom.safe, Boom.marks, Boom.told = {}, {}, {}, 0, nil end

---------------------------------------------------------------------------
-- More mods: friends, guns, heist, fun and view. All in the Mods table.
--
-- Mods.player runs every step, Mods.world twice a second, Mods.off[key] when a checkbox is
-- cleared, Mods.forget when the level goes away (then nothing may be touched any more).
---------------------------------------------------------------------------
do
local M = Mods
M.off = {}
local function className(o) return o:GetClass():GetFName():ToString() end
local function dist2(a, b) local x, y, z = a.X - b.X, a.Y - b.Y, a.Z - b.Z; return x * x + y * y + z * z end
local WHITE = { R = 1.0, G = 1.0, B = 1.0, A = 1.0 }
local HOST_ONLY = "Only works when you host or play alone"

-- same step of the game, but a moment later
local function later(seconds, fn) M.todo[#M.todo + 1] = { at = os.clock() + seconds, fn = fn } end

-- FindAllOf can return an object twice (once for its own class, once for its parent's)
local function each(classes, fn)
    local seen = {}
    for _, o in ipairs(findAll(classes)) do
        local a = addr(o)
        if not seen[a] then
            seen[a] = true
            local good, err = pcall(fn, o, a)
            if not good and not M.warned[tostring(err)] then M.warned[tostring(err)] = true; log("problem: " .. tostring(err)) end
        end
    end
end

local function find(classes, a)
    for _, o in ipairs(findAll(classes)) do if addr(o) == a then return o end end
end

local function tools()
    if not ok(KSL) then KSL = StaticFindObject("/Script/Engine.Default__KismetSystemLibrary") end
    if not ok(KML) then KML = StaticFindObject("/Script/Engine.Default__KismetMathLibrary") end
    if not ok(GS) then GS = StaticFindObject("/Script/Engine.Default__GameplayStatics") end
end

local function num(v) return { X = v.X + 0.0, Y = v.Y + 0.0, Z = v.Z + 0.0 } end
local function along(a, f, d) return { X = a.X + f.X * d, Y = a.Y + f.Y * d, Z = a.Z + f.Z * d } end
local function wrap(d) return (d + 180.0) % 360.0 - 180.0 end
local function flat(yaw) return { Pitch = 0.0, Yaw = yaw + 0.0, Roll = 0.0 } end

-- first thing between two points; "who" is never hit itself
local function trace(who, from, to, channel)
    tools()
    local hit = {}
    if not KSL:LineTraceSingle(who, from, to, channel or 0, false, {}, 0, hit, true, WHITE, WHITE, 0.0) then return nil end
    return num((hit.OutHit or hit).ImpactPoint)
end

local function spawnActor(p, path, at, how, owner, setup, rot, scale)
    tools()
    local cls = loadClass(path)
    if not cls then return nil end
    local tr = { Rotation = rot or { X = 0.0, Y = 0.0, Z = 0.0, W = 1.0 }, Translation = at,
                 Scale3D = scale or { X = 1.0, Y = 1.0, Z = 1.0 } }
    local a = GS:BeginDeferredActorSpawnFromClass(p, cls, tr, how, owner)
    if not ok(a) then return nil end
    if setup then setup(a) end
    GS:FinishSpawningActor(a, tr)
    return a
end

function M.floorBelow(p)
    local l = num(p:K2_GetActorLocation())
    return trace(p, l, { X = l.X, Y = l.Y, Z = l.Z - 20000 }) ~= nil
end

-- for buttons: the player if they're in a heist and host it, otherwise says why not
local function hosting()
    local p, pc = getPlayer()
    if paused or not p then notify("Not in a heist"); return nil end
    if not isHost(p) then notify(HOST_ONLY); return nil end
    return p, pc
end

---------------------------------------------------------------- friends
local PLAYERS = Boom.PLAYERS

-- Who else has the menu: the game shows everybody's name to everybody, so the name carries
-- the sign. Two spaces at the end (a small gap in the chat), which work no matter who hosts.
-- While the window is open, four more blanks follow: the number of the tab, written with two
-- kinds of space that look the same (normal = 0, non-breaking = 1).
local friendName
do
local SIGN, NB = "  ", "\xC2\xA0"

local function fullName(ps)
    local n = ""
    pcall(function() local s = ps.PlayerNamePrivate; n = type(s) == "string" and s or s:ToString() end)
    return (n:gsub("\xF0$", "")) -- half an emoji: the game cuts names after 20 characters
end

-- a name without the blanks at the end, and those blanks
local function split(n)
    local i = #n
    while i > 0 do
        if n:sub(i, i) == " " then i = i - 1
        elseif n:sub(i - 1, i) == NB then i = i - 2
        else break end
    end
    return n:sub(1, i), n:sub(i + 1)
end

-- has the menu?, and the tab they have open
local function read(n)
    local bare, tail = split(n)
    if bare == "" or tail:sub(1, 2) ~= SIGN then return false end
    local tab, count = 0, 0
    for c in tail:sub(3):gmatch("[\x20\xC2]\xA0?") do tab, count = tab * 2 + (c == NB and 1 or 0), count + 1 end
    return true, count == 4 and tab > 0 and tab or nil
end

local function write(bare, tab)
    local n = bare .. SIGN
    if tab then for bit = 3, 0, -1 do n = n .. ((tab >> bit) & 1 == 1 and NB or " ") end end
    return n
end

local function plainName(n) -- the game's font only has the basic letters
    n = split(n):gsub("[\xC2-\xF4][\x80-\xBF]*", "?"):gsub("[^\32-\126]", "?"):sub(1, 20)
    return n:find("%S") and n or "Player"
end

function friendName(o) return plainName(fullName(o.PlayerState)) end

-- three times a second, in heists and in the lobby before them
M.met = {}
function M.lookAround(pc)
    if not ok(GS) then GS = StaticFindObject("/Script/Engine.Default__GameplayStatics") end
    local mine, state, l, new = pc.PlayerState, GS:GetGameState(pc), {}, {}
    if not ok(mine) or not ok(state) then M.people, M.floats = l, {}; return end
    local me, first = addr(mine), not M.old
    if first then M.old, M.oldTill = {}, os.clock() + 6 end
    state.PlayerArray:ForEach(function(_, e)
        pcall(function()
            local ps = e:get()
            if not ok(ps) or addr(ps) == me then return end
            local n = fullName(ps)
            if n == "" then return end -- still joining
            local f, bare = { id = addr(ps), name = plainName(n) }, split(n)
            f.menu, f.tab = read(n)
            -- a new level closes everybody's window, but their names say so only a few seconds later
            if first and f.tab then M.old[n] = true end
            if M.old[n] and os.clock() < M.oldTill then f.tab = nil end
            l[#l + 1] = f
            if f.menu and not M.met[bare] then M.met[bare] = true; new[#new + 1] = f.name end
        end)
    end)
    table.sort(l, function(a, b) return a.name < b.name or a.name == b.name and a.id < b.id end)
    M.people = l
    if #new > 0 and not M.quiet then notify(table.concat(new, ", ") .. (#new == 1 and " has the menu too" or " have the menu too")) end

    -- whose window floats in front of them, see Gui.drawFloats
    local byId, floats = {}, {}
    for _, f in ipairs(l) do if f.tab then byId[f.id] = f end end
    if Cfg.seeMenus and not M.quiet and next(byId) then
        each(PLAYERS, function(o)
            local ps = o.PlayerState
            local f = ok(ps) and byId[addr(ps)]
            if f and not o["Downed?"] and pc:LineOfSightTo(o, { X = 0.0, Y = 0.0, Z = 0.0 }, false) then
                floats[#floats + 1] = { o = o, name = f.name, tab = f.tab }
            end
        end)
    end
    M.floats = floats

    -- my own sign: put on once somebody is here to see it, taken off when switched off
    local own, now = fullName(mine), os.clock()
    local bare = split(own)
    if bare == "" or not utf8.len(own) then return end -- still joining; the game throws you out for an empty name
    local want = own
    if not Cfg.tellMenu then
        if read(own) then want = bare end
    elseif #l > 0 then want = write(bare, UI.open and Gui.page or nil)
    elseif read(own) then want = write(bare) end
    if want ~= M.asked then M.asked, M.tellAt, M.tells = want, 0, 0 end
    if own == want then M.tellAt, M.tells = 0, 0; return end
    if now < M.tellAt or M.tells >= 5 then return end
    M.tellAt, M.tells = now + 3, M.tells + 1
    pc:ServerChangeName(want)
end
end

-- everybody in the lobby; somebody at the security cameras or still loading only has a name
function M.everyone()
    local l, has = {}, {}
    for _, f in ipairs(M.friends) do l[#l + 1] = f; has[f.id] = true end
    for _, f in ipairs(M.people) do if not has[f.id] then l[#l + 1] = f end end
    table.sort(l, function(a, b) return a.name < b.name or a.name == b.name and a.id < b.id end)
    return l
end

local function eachFriend(p, fn)
    local me = addr(p)
    each(PLAYERS, function(o, a) if a ~= me and ok(o.PlayerState) then fn(o, a) end end)
end

-- for the list in the window: plain words and numbers only, no game objects
function M.refreshFriends(p)
    local l, me = {}, p:K2_GetActorLocation()
    eachFriend(p, function(o)
        local at = o:K2_GetActorLocation()
        l[#l + 1] = { id = addr(o.PlayerState), name = friendName(o), down = o["Downed?"] == true, health = math.floor(o.Health),
                      dist = math.floor(math.sqrt(dist2(me, at)) / 100) }
    end)
    for _, f in ipairs(l) do
        for _, o in ipairs(M.people) do if o.id == f.id then f.menu, f.tab = o.menu, o.tab end end
    end
    table.sort(l, function(a, b) return a.name < b.name or a.name == b.name and a.id < b.id end)
    M.friends = l
    local there = false
    for _, f in ipairs(M.everyone()) do there = there or f.id == M.chosen end
    if not there then M.chosen = l[1] and l[1].id or nil end
end

local function chosenFriend(p)
    local res
    eachFriend(p, function(o) if addr(o.PlayerState) == M.chosen then res = o end end)
    if not res then
        local known = false
        for _, f in ipairs(M.people) do known = known or f.id == M.chosen end
        notify(known and "Can't reach them right now, try again in a moment" or #M.everyone() == 0 and "Nobody else is here" or "Pick a friend first")
    end
    return res
end

function M.goTo()
    local p = getPlayer()
    if paused or not p then return notify("Not in a heist") end
    local f = chosenFriend(p)
    if not f then return end
    local t, yaw = num(f:K2_GetActorLocation()), f:K2_GetActorRotation().Yaw
    local dest = { X = t.X - math.cos(math.rad(yaw)) * 110, Y = t.Y - math.sin(math.rad(yaw)) * 110, Z = t.Z + 20 }
    if trace(f, t, dest) then dest = { X = t.X, Y = t.Y, Z = t.Z + 20 } end -- a wall behind them
    if not p:K2_TeleportTo(dest, flat(yaw)) then p:K2_SetActorLocation({ X = t.X, Y = t.Y, Z = t.Z + 100 }, false, {}, true) end
    notify("You're with " .. friendName(f))
end

-- a friend's own game decides where they stand, so it has to be asked to move them
local function sendTo(f, dest, yaw)
    local c = f.Controller
    if not ok(c) then return false end
    c:ClientSetLocation(dest, flat(yaw))
    return true
end

local function bring(p, pc, list)
    local me, yaw, n = num(p:K2_GetActorLocation()), pc:GetControlRotation().Yaw, 0
    for i, f in ipairs(list) do
        local a = math.rad(yaw + 360 * (i - 1) / #list)
        local dest = { X = me.X + math.cos(a) * 130, Y = me.Y + math.sin(a) * 130, Z = me.Z + 20 }
        if trace(p, me, dest) then dest = { X = me.X, Y = me.Y, Z = me.Z + 40 } end
        if sendTo(f, dest, yaw) then
            n = n + 1
            local id = addr(f)
            later(0.7, function() -- didn't fit there: once more, a bit higher
                local o = find(PLAYERS, id)
                if o and dist2(o:K2_GetActorLocation(), dest) > 400 ^ 2 then sendTo(o, { X = me.X, Y = me.Y, Z = me.Z + 100 }, yaw) end
            end)
        end
    end
    return n
end

function M.bringOne()
    local p, pc = hosting()
    local f = p and chosenFriend(p)
    if f and bring(p, pc, { f }) == 1 then notify(friendName(f) .. " is here") end
end

function M.bringAll()
    local p, pc = hosting()
    if not p then return end
    local l = {}
    eachFriend(p, function(o) l[#l + 1] = o end)
    local n = bring(p, pc, l)
    notify(n == 0 and "Nobody else is here" or "Everybody is here")
end

function M.launch()
    local p = hosting()
    local f = p and chosenFriend(p)
    if not f then return end
    f:GiveImmunityLevel(20.0) -- the landing would knock them out
    local l = num(f:K2_GetActorLocation())
    if sendTo(f, { X = l.X, Y = l.Y, Z = l.Z + 2500 }, f:K2_GetActorRotation().Yaw) then notify(friendName(f) .. " is up in the air") end
end

local function getUp(f)
    f:GiveImmunityLevel(3.0)
    if f["Downed?"] then
        -- their game only clears its own copy, this one counts for the guards and for losing
        f["Downed?"] = false
        f.Health = f.MaxHealth
        f:ReviveClient()
        pcall(function() f.SpottedHighlightcomponent:UnHighlightMesh() end)
        f:ForceNetUpdate()
    elseif f.Health < f.MaxHealth then
        f.Health = f.MaxHealth
    end
end

function M.healAll()
    local p = hosting()
    if not p then return end
    if p["Downed?"] then Revive.now(p) else p.Health = p.MaxHealth end
    eachFriend(p, getUp)
    notify("Everybody is back on their feet")
end

-- friends who go down: up again after a moment, so everyone's game notices both
local function friendsUp(p)
    local now = os.clock()
    eachFriend(p, function(f, a)
        if not f["Downed?"] then M.downAt[a] = nil; return end
        if not M.downAt[a] then
            M.downAt[a] = now + (p["Downed?"] and 0.12 or 0.5)
            f:ForceNetUpdate()
        elseif now >= M.downAt[a] then
            M.downAt[a] = nil
            getUp(f)
        end
    end)
end

-- an ammo pack far below the floor that belongs to them: their game takes it by itself
local function friendsAmmo(p)
    eachFriend(p, function(f)
        if f["Downed?"] or not ok(f.HoldingGun) then return end
        local l = f:K2_GetActorLocation()
        local a = spawnActor(p, "/Game/BP/NPC/NPC_ammopack.NPC_ammopack_C", { X = l.X, Y = l.Y, Z = l.Z - 1500 }, 1, f,
            function(x) x.Amount = 2000 end)
        if a then a:SetLifeSpan(4.0); a["Check player ammo"](a, f) end
    end)
end

M.off.friendGod = function()
    M.friendGodAt = nil
    if S.god then M.godAt = nil end
    local p = M.body()
    if p and isHost(p) then each(PLAYERS, function(o) o:GiveImmunityLevel(0.05) end) end
end

---------------------------------------------------------------- aiming
local function enemies()
    if os.clock() >= (M.enemyAt or 0) then
        M.enemyAt, M.enemies = os.clock() + 0.5, {}
        each(ENEMY_CLASSES, function(o, a) if not Squad.isGuard(o) then M.enemies[#M.enemies + 1] = { o = o, a = a } end end)
    end
    return M.enemies
end

-- the enemy closest to the crosshair that you can really see, its head, and the angles to it
local function target(pc, cone, keep)
    local pcm = pc.PlayerCameraManager
    local cam, cr = num(pcm:GetCameraLocation()), pcm:GetCameraRotation()
    local list = {}
    for _, e in ipairs(enemies()) do
        if ok(e.o) and not e.o["Dead?"] then
            local h = e.o.Mesh:GetSocketLocation(FName("Head"))
            local x, y, z = h.X - cam.X, h.Y - cam.Y, h.Z + 8 - cam.Z
            local t = { o = e.o, a = e.a, yaw = math.deg(math.atan(y, x)), pitch = math.deg(math.atan(z, math.sqrt(x * x + y * y))) }
            t.off = math.sqrt(wrap(t.yaw - cr.Yaw) ^ 2 + wrap(t.pitch - cr.Pitch) ^ 2)
            if e.a == keep and t.off < 25 then t.off = -1 end -- stay on the one you have
            if t.off <= cone then list[#list + 1] = t end
        end
    end
    table.sort(list, function(a, b) return a.off < b.off end)
    for i = 1, math.min(3, #list) do
        if pc:LineOfSightTo(list[i].o, { X = 0.0, Y = 0.0, Z = 0.0 }, false) then return list[i], cr end
    end
end

local function aimLock(p, pc)
    if not p["Aimed?"] or UI.open or not ok(p.HoldingGun) then M.aimAt, M.aimKeep = nil, nil; return end
    M.aimAt = M.aimAt or os.clock() + 0.15 -- the view moves to the sights first
    if os.clock() < M.aimAt then return end
    local t, cr = target(pc, 15, M.aimKeep)
    if not t then M.aimKeep, M.aimOff = nil, nil; return end
    -- the sights don't point exactly where the player looks: learn the difference as we go
    local ct = pc:GetControlRotation()
    local off = M.aimOff or { p = 0.0, y = 0.0 }
    off.p = math.max(-10, math.min(10, off.p * 0.7 + wrap(cr.Pitch - ct.Pitch) * 0.3))
    off.y = math.max(-10, math.min(10, off.y * 0.7 + wrap(cr.Yaw - ct.Yaw) * 0.3))
    M.aimOff, M.aimKeep = off, t.a
    local pitch = wrap(ct.Pitch) + wrap(t.pitch - off.p - ct.Pitch) * 0.35
    local yaw = ct.Yaw + wrap(t.yaw - off.y - ct.Yaw) * 0.35
    pc:SetControlRotation({ Pitch = math.max(-75.0, math.min(75.0, pitch)), Yaw = yaw + 0.0, Roll = 0.0 })
end

-- every bullet you fire also lands on the enemy nearest to the crosshair
local function magicBullets(p, pc)
    local n = M.hits
    M.hits = 0
    if n == 0 or not isHost(p) or not ok(p.HoldingGun) then return end
    local t = target(pc, 12)
    local cdo = t and getCDO(p.HoldingGun)
    if not cdo then return end
    local dmg = math.floor(math.min(cdo.Damage * 8, 100000)) -- what a headshot does
    for _ = 1, n do
        if t.o["Dead?"] then break end
        t.o:TakeDamage(dmg, p)
    end
end

M.BULLETS = { 1, 2, 4, 8 }
local function moreBullets(p, gun)
    local mult = M.BULLETS[S.bulletsIdx]
    if mult == 1 and not M.extraBullets then return end
    local cdo = getCDO(gun)
    if not cdo then return end
    local base = math.max(1, cdo.BulletAmount)
    -- each one is worked out and sent by itself, so there's a limit
    local cap = math.max(base, S.rapid and 4 or 20)
    local want = math.max(base, math.min(base * math.min(mult, isHost(p) and 8 or 4), cap))
    if gun.BulletAmount ~= want then gun.BulletAmount = want end
    if not S.norecoil then
        local spread = mult > 1 and math.max(cdo.AddedSpread, 3.0) or cdo.AddedSpread
        if math.abs(gun.AddedSpread - spread) > 0.001 then gun.AddedSpread = spread end
    end
    if mult > 1 then M.extraBullets = true
    elseif not S.norecoil then M.extraBullets = nil end -- otherwise the spread still has to be put back
end

---------------------------------------------------------------- a gun for this heist
local PARTS = "/Game/BP/Guns/Attachments/"
-- name, gun, magazine, sights: how the game's shop sells them
M.GUNS = {
    { "LC4", "Rifle_LC4", "LC4_base", "LC4_Iron" },       { "MK-47", "Rifle_MK47", "MK47_base", "MK47/Attachment_scope_MK47_iron" },
    { "TACR-H", "Rifle_TACRH", "LC4_base", "TACRH_Iron_2" }, { "B46D", "Rifle_B46D", "LC4_base", "base" },
    { "IM1-G", "IM1", "LC4_base", "IM1_Iron" },           { "BPR-28", "Rifle_BPR28", "LC4_base", "BPR28_Iron" },
    { "SPR-12", "Rifle_SPR12", "SPR12_base", "SPR12_Iron" }, { "N1A", "Rifle_N1A", "SPR12_base", "N1A_Iron" },
    { "L245", "Rifle_L245", "base", "base" },             { "CX-9", "Rifle_CX9", "CX9_base", "CX9_Iron" },
    { "SP5", "Rifle_SP5", "CX9_base", "SP5_Iron" },       { "MS 950", "MS950", "base", "MS950_Iron" },
    { "XN-1070", "XN-1070", "base", "XN1070_Iron" },      { "Sawed off", "SawedOff", "base", "base" },
    { "11A1", "Pistol_11A1", "UP92_Base", "base" },       { "GT17", "Pistol_GT17", "KXUPP_Base", "KXUPP_Iron" },
    { "KX-UPP", "Pistol_KXUSP", "KXUPP_Base", "KXUPP_Iron" }, { "UP92", "Pistol_UP92", "UP92_Base", "base" },
    { "UP99", "Pistol_UP99", "UP92_Base", "UP99_Iron" },  { "ZM 48", "Pistol_ZM48", "base", "base" },
}
M.gunNames = {}
for i, g in ipairs(M.GUNS) do M.gunNames[i] = g[1] end
local ATTACHED = "Attachment_4_B5F37AE547CFF65EE807728019EEA4F8"

local function part(kind, name)
    local file = name:match("[^/]+$")
    if not name:find("/") then file = "Attachment_" .. (kind == "Mag" and "mag" or kind == "Scope" and "scope" or kind) .. "_" .. name; name = file end
    return loadClass(PARTS .. kind .. "/" .. name .. "." .. file .. "_C")
end

function M.giveGun()
    local p = hosting()
    if not p then return end
    if not p.Loaded then return notify("Pick up your gear first") end
    for _, busy in ipairs({ "Downed?", "Reviving?", "SwitchingGun?", "Reloading?", "Vaulting?" }) do
        if p[busy] then return notify("Not right now, try again in a second") end
    end
    local g = M.GUNS[S.gunIdx]
    local cls = loadClass("/Game/BP/Guns/" .. g[2] .. "." .. g[2] .. "_C")
    local parts = { part("Barrel", "base"), part("Grip", "base"), part("Light", "base"), part("Mag", g[3]), part("Scope", g[4]) }
    if not cls or #parts ~= 5 then return notify("Could not load the " .. g[1]) end
    local before = p.EquippedSlot
    local slot = before > 1 and 0 or before
    local i = slot + 1
    if #p.EquippedGuns < i or #p.GunAttachments < i or #p.GunAmmos < i or #p.ReserveAmmo < i then return notify("Pick up your gear first") end
    local on = p.GunAttachments[i][ATTACHED]
    if #on ~= 5 then return notify("Can't swap this gun") end
    local want = cls:GetFullName()
    pcall(function() p.EquippedGuns[i] = cls end)
    local good, now = pcall(function() return p.EquippedGuns[i]:GetFullName() end)
    if not good or now ~= want then
        log("gun swap didn't stick: " .. tostring(now))
        return notify("Can't swap this gun")
    end
    for k = 1, 5 do on[k] = parts[k] end
    local mag = math.max(1, (StaticFindObject("/Game/BP/Guns/" .. g[2] .. ".Default__" .. g[2] .. "_C") or {}).MagSize or 10)
    p.GunAmmos[i], p.ReserveAmmo[i] = mag, mag * 5
    pcall(function()
        p:FlushNetDormancy()
        if not ok(Squad.push) then Squad.push = StaticFindObject("/Script/Engine.Default__NetPushModelHelpers") end
        Squad.push:MarkPropertyDirtyFromRepIndex(p, 26, FName("EquippedGuns"))
        Squad.push:MarkPropertyDirtyFromRepIndex(p, 36, FName("GunAttachments"))
    end)
    p.EquippedSlot = 2 -- the game only switches to a gun you aren't holding yet
    p:SwitchGunEvent(slot)
    if p.EquippedSlot ~= slot then
        p.EquippedSlot = before
        return notify("Not right now, try again in a second")
    end
    M.fillGunAt = os.clock() + 1.2
    notify(g[1] .. " is yours for this heist")
end

---------------------------------------------------------------- police and alarm
local POLICE = { "NPC_Police_base_C", "NPC_Police_regular_C", "NPC_Police_Swat_C", "NPC_Police_Shield_C", "NPC_Police_Helmet_C",
                 "NPC_Police_Juggernaut_C", "NPC_Police_BlindingShield_C", "NPC_Interceptor_C", "NPC_PowerboxDefuser_C" }
local SPAWNER = { "PoliceWaveSpawner_C" }

local function noPolice(p)
    M.policeBase = nil
    each(SPAWNER, function(s) if s.MaxPoliceAmount ~= -1 then s.MaxPoliceAmount = -1 end end)
    each(POLICE, function(e, a) if not Squad.members[a] then e:K2_DestroyActor() end end)
    each({ "BP_NPC_GhoulPolice_C" }, function(e, a) if not e["Dead?"] and not Squad.members[a] then e:TakeDamage(100000, p) end end)
end

local function policeBack()
    local base = M.policeBase
    M.policeBase, Squad.waveWritten = nil, nil -- the bodyguards' extra room gets added again by itself
    each(SPAWNER, function(s) s.MaxPoliceAmount = base end)
end

M.off.noPolice = function()
    local p = M.body()
    if not p or not isHost(p) then return end
    Squad.waveWritten = nil
    each(SPAWNER, function(s) -- how the game works out its own limit
        s.MaxPoliceAmount = s["CopsAlerted?"] and math.floor(math.min(20, math.max(8, s.Players * 5)) * s.MaxSpawnMultiplier + 0.5) or 10
    end)
end

-- no alarm and nobody to call. The game brings both back with the next level
local function noAlarm()
    each({ "AlarmBP_C" }, function(a) if a["AlarmEnabled?"] then a:DeactivateAlarm() end end)
    each(SPAWNER, function(s) s:K2_DestroyActor() end)
end
M.off.noAlarm = function() notify("The alarm works again from the next level on") end

function M.sendPolice()
    if not hosting() then return end
    if S.noPolice or S.noAlarm then return notify("Switch \"" .. (S.noPolice and "No police" or "No alarm") .. "\" off first") end
    local sp = findAll(SPAWNER)[1]
    if not sp then return notify("No police on this map") end
    if os.clock() < (M.policeAt or 0) then return notify("They're already on their way") end
    if not sp["CopsAlerted?"] then
        for _, c in ipairs(findAll({ "AlertComponent_C" })) do
            pcall(function() c:AlertAllGuards("Somebody called the police on purpose") end)
            if sp["CopsAlerted?"] then break end
        end
    end
    -- the limit without the extra room for the cops you spawned yourself
    M.policeBase = M.policeBase or (Squad.waveWritten and sp.MaxPoliceAmount == Squad.waveWritten and Squad.waveBase) or sp.MaxPoliceAmount
    M.policeTill = os.clock() + 30
    sp.MaxPoliceAmount = 30
    if sp.WaveNumber < 3 then sp.WaveNumber = 3 end
    sp:ForceNewWave()
    sp.CurrentWaveRemain = 30 -- after the line above, which works out its own number
    sp:SpawnSpecialPolice()
    M.policeAt = os.clock() + 20
    notify("Up to 30 cops are coming")
end

local LASERS = { "LaserBeams_C" }
local function lasersOff()
    each(LASERS, function(l, a) if l["Activated?"] then l:Activate(); M.lasers[a] = not M.vaultLasers[a] or nil end end) -- "puzzle solved"
    each({ "CountdownClock_C" }, function(c) -- casino: at 0 this clock switches them back on
        if c.CurrentCountdown > 0 and c.CurrentCountdown < 5 then c.CurrentCountdown = c.CountdownStart end
    end)
end
M.off.lasers = function()
    each(LASERS, function(l, a) if M.lasers[a] and not l["Activated?"] then l:Reset() end end)
    M.lasers = {}
end

local AREAS = { "RestrictedAreaVolume_C" }
local function openAreas()
    each(AREAS, function(r, a)
        local now = r.Box:GetCollisionEnabled()
        if now ~= 0 then M.areas[a] = now; r.Box:SetCollisionEnabled(0) end
    end)
    each(PLAYERS, function(o) if o["InWarning?"] then o:ExitWarningArea(true) end end)
end
M.off.staff = function()
    each(AREAS, function(r, a) if M.areas[a] then r.Box:SetCollisionEnabled(M.areas[a]) end end)
    M.areas = {}
end

function M.openVaults()
    if not hosting() then return end
    local n = 0
    -- Harbour: lasers right behind the container doors
    each(LASERS, function(l, a)
        local par = l:GetParentActor()
        if l["Activated?"] and ok(par) and className(par) == "BP_container_C" then l:Activate(); M.lasers[a] = nil; M.vaultLasers[a] = true end
        if M.lasers[a] and ok(par) and className(par) == "BP_container_C" then M.lasers[a] = nil end -- stays off now
    end)
    each({ "VaultDoor_C", "VaultDefault_C", "Vault_DoorRectangle_C" }, function(v) if not v["Open?"] then v:OpenVault(); n = n + 1 end end)
    each({ "GarageDoor_C", "BP_BookshelfDoor_C" }, function(g)
        if not g["Open?"] and not g["Opening?"] then g.AfterOpenCloseDelay = 0.0; g:ForceOpen(); n = n + 1 end
    end)
    each({ "BP_containerDoors_C" }, function(d, a) if not M.opened[a] then M.opened[a] = true; d:OpenDoors(); n = n + 1 end end)
    notify(n == 0 and "No vaults or gates to open here" or "Vaults and gates opened: " .. n)
end

-- a few at a time, or the game stutters
local TIE = "BndEvt__Civilian_NPC_InteractComponent_K2Node_ComponentBoundEvent_4_Interact__DelegateSignature"
function M.tie(on)
    if not hosting() then return end
    M.tying = { on = on, n = 0 }
end
local function tieSome(p)
    local n = 0
    each(CIVILIAN_CLASSES, function(c)
        if n >= 5 or c["Dead?"] or (c["TiedUp?"] == true) == M.tying.on then return end
        n = n + 1
        if M.tying.on then
            c[TIE](c, p, c.Mesh)
            c.CharacterMovement.MaxWalkSpeed = 0.0
        else
            c["TiedUp?"] = false
            c:StopScared()
            c:SetTieUpName()
        end
    end)
    M.tying.n, M.tying.rounds = M.tying.n + n, (M.tying.rounds or 0) + 1
    if n == 0 or M.tying.rounds > 60 then
        local t = M.tying
        M.tying = nil
        notify(t.n == 0 and (t.on and "No civilians to tie up" or "Nobody is tied up") or (t.on and "Civilians tied up: " or "Civilians let go: ") .. t.n)
    end
end

---------------------------------------------------------------- what to find: cards, codes, scanners
function M.scanThings(add)
    local names, code = {}, nil
    each({ "Item_Keycard_C" }, function(o)
        local n = o["Keycard name"]:ToString()
        names[o.KeycardNumber] = n
        add(o, n:find("%S") and n or "Keycard")
    end)
    each({ "BP_HackingPoint_C" }, function(o)
        if o.KeycardNumber >= 0 and not o["HasHacked?"] and not o["Disabled?"] then add(o, "Scanner, " .. (names[o.KeycardNumber] or "keycard")) end
    end)
    local function codeFrom(classes, prop)
        each(classes, function(o)
            local c = o[prop]
            c = type(c) == "string" and c or c:ToString()
            if not code and c:find("^%d%d%d%d$") then code = c end
        end)
    end
    codeFrom({ "BP_PasswordNote_C" }, "Password")
    codeFrom({ "ContainerSpawnManager_C" }, "Password")
    local p = getPlayer()
    if p and isHost(p) then codeFrom({ "BP_TypeableKeypad_C" }, "CorrectCode") end -- a friend's game has its own wrong one
    each({ "BP_TypeableKeypad_C" }, function(o) add(o, code and "Keypad, code " .. code or "Keypad") end)
    each({ "BP_PasswordNote_C" }, function(o) add(o, code and "Note, code " .. code or "Note") end)
    each({ "VaultDoor_C", "VaultDefault_C", "Vault_DoorRectangle_C" }, function(o) if not o["Open?"] then add(o, "Vault") end end)
    each({ "BP_Powerbox_C" }, function(o) if not o["Destroyed?"] then add(o, "Power box") end end)
    each({ "BP_PowerSwitch_C" }, function(o) if not o["Switched?"] then add(o, "Alarm switch") end end)
    each({ "GuardPhone_C" }, function(o) if o["Active?"] then add(o, "Guard phone, " .. math.max(0, math.floor(o.SecondsToAlert)) .. " s left") end end)
    each({ "BP_Pad_Lock_Key_C" }, function(o) add(o, "Padlock key") end)
    each({ "BP_BookshelfDoor_Book_C" }, function(o) add(o, "Secret door book") end)
end

function M.scanFriends(p, add) eachFriend(p, function(o) add(o, friendName(o)) end) end

---------------------------------------------------------------- fun
M.GRAVITY = { { label = "Normal", k = 1.0 }, { label = "Low", k = 0.35 }, { label = "Moon", k = 0.17 }, { label = "Heavy", k = 2.0 } }
local function gravity()
    local k = M.GRAVITY[S.gravIdx].k
    if k == 1.0 and not M.gravityOn then return end
    each({ "WorldSettings" }, function(ws, a)
        if ws:GetFullName():find("Default__") then return end
        local now = ws.WorldGravityZ
        M.gravBase[a] = M.gravBase[a] or (now ~= 0 and now or -980.0)
        local want = M.gravBase[a] * k
        if math.abs(now - want) > 0.5 then
            pcall(function() ws.bWorldGravitySet = true end)
            ws.WorldGravityZ = want
            pcall(function() ws:ForceNetUpdate() end)
        end
    end)
    M.gravityOn = k ~= 1.0
end

M.PEOPLE = { { label = "Normal", k = 1.0 }, { label = "Tiny", k = 0.5 }, { label = "Big", k = 1.5 }, { label = "Giant", k = 2.0 } }
local function everybody(fn) each(ENEMY_CLASSES, fn); each(CIVILIAN_CLASSES, fn) end
local function peopleSize()
    local k = M.PEOPLE[S.sizeIdx].k
    if k == 1.0 and next(M.sized) == nil then return end
    everybody(function(n, a)
        if n["Dead?"] then return end
        local d = M.sized[a]
        if d and math.abs(n.Mesh.RelativeScale3D.X - d.base.X * d.k) > 0.01 then d = nil end -- somebody new in the same place
        if k == 1.0 and not d then return end
        if not d then
            d = { base = num(n.Mesh.RelativeScale3D), k = 1.0 }
            M.sized[a] = d
            pcall(function() n.Mesh:SetIsReplicated(true) end)
        end
        if d.k ~= k then
            n.Mesh:SetRelativeScale3D({ X = d.base.X * k, Y = d.base.Y * k, Z = d.base.Z * k })
            d.k = k
        end
    end)
    if k == 1.0 then M.sized = {} end
end

local function push(p, pc)
    if os.clock() < (M.pushAt or 0) then return end
    M.pushAt = os.clock() + 0.5
    if S.freeze then return notify("Turn off \"Freeze everyone\" first") end
    tools()
    local me, f = num(p:K2_GetActorLocation()), KML:GetForwardVector(flat(pc:GetControlRotation().Yaw))
    everybody(function(o)
        if Squad.isGuard(o) then return end
        local l = o:K2_GetActorLocation()
        local x, y, z = l.X - me.X, l.Y - me.Y, l.Z - me.Z
        local len = math.sqrt(x * x + y * y + z * z)
        if len < 1 or len > 800 or (x * f.X + y * f.Y) / len < 0.5 then return end
        local v = { X = f.X * 1400.0, Y = f.Y * 1400.0, Z = 600.0 }
        if o["Dead?"] then return o.Mesh:SetAllPhysicsLinearVelocity(v, true) end
        o:LaunchCharacter(v, true, true)
        -- the slow shield cops and the juggernaut would come out of this running
        if className(o):find("^NPC_Police") and not o["HeadStunned?"] and o.CharacterMovement.MaxWalkSpeed >= 390 then o:HeadStun() end
    end)
end

function M.launchAll()
    local p = hosting()
    if not p then return end
    if S.freeze then return notify("Turn off \"Freeze everyone\" first") end
    local n = 0
    everybody(function(o)
        if o["Dead?"] or Squad.isGuard(o) then return end
        o:LaunchCharacter({ X = 0.0, Y = 0.0, Z = 1500.0 }, true, true)
        n = n + 1
    end)
    notify(n == 0 and "Nobody here" or "There they go")
end

-- gravity gun: E picks up what you look at and lets go again, Q throws it
-- (not duffel bags: what's inside would stay behind)
local CARRY = { "BP_Explosive_PropaneTank_C", "BP_replicatedPhysicsItem_C" }
local function heldObject()
    local h = M.held
    local o = h and find({ h.cls }, h.a)
    if h and (not o or h.npc and o["Dead?"]) then M.held = nil; return nil end
    return o, h
end

local function letGo(throw)
    local o, h = heldObject()
    M.held = nil
    if not o then return end
    if h.npc then
        o.CharacterMovement:SetMovementMode(3, 0)
        if throw then o:LaunchCharacter({ X = throw.X * 2500.0, Y = throw.Y * 2500.0, Z = throw.Z * 2500.0 + 300.0 }, true, true) end
    else
        local r = o.RootComponent
        r:SetSimulatePhysics(true) -- the game switches this off for things lying still: it would hang in the air
        r:SetNotifyRigidBodyCollision(true)
        if throw then r:SetPhysicsLinearVelocity({ X = throw.X * 2500.0, Y = throw.Y * 2500.0, Z = throw.Z * 2500.0 }, false, FName("None")) end
    end
end
M.off.grab = function() letGo() end

local function pickUp(p, pc, cam, f)
    local best, bestOff = nil, 80
    local function try_(o, npc)
        local l = o:K2_GetActorLocation()
        local x, y, z = l.X - cam.X, l.Y - cam.Y, l.Z - cam.Z
        local t = x * f.X + y * f.Y + z * f.Z
        if t <= 0 or t > 3000 then return end
        local off = math.sqrt((x - f.X * t) ^ 2 + (y - f.Y * t) ^ 2 + (z - f.Z * t) ^ 2)
        if off < bestOff and pc:LineOfSightTo(o, { X = 0.0, Y = 0.0, Z = 0.0 }, false) then best, bestOff = { o = o, npc = npc }, off end
    end
    everybody(function(o) if not o["Dead?"] and not Squad.isGuard(o) then try_(o, true) end end)
    for _, o in ipairs(freeLoot()) do pcall(try_, o, false) end
    each(CARRY, function(o)
        local pic
        pcall(function() pic = o.PickupItemComponent end)
        if not ok(o:GetAttachParentActor()) and not (ok(pic) and pic["Picked up?"]) then try_(o, false) end
    end)
    if not best then return notify("Nothing there to pick up") end
    M.held = { cls = className(best.o), a = addr(best.o), npc = best.npc }
end

local function gravityGun(p, pc, pick, throw)
    tools()
    local cam, f = num(pc.PlayerCameraManager:GetCameraLocation()), num(KML:GetForwardVector(pc:GetControlRotation()))
    if M.cam then cam = num(p.Camera:K2_GetComponentLocation()) end -- third person: from your head, not from behind you
    if p["Downed?"] then return letGo() end
    if throw and M.held then return letGo(f) end
    if pick then if M.held then return letGo() else pickUp(p, pc, cam, f) end end
    local o, h = heldObject()
    if not o then return end
    local dist = h.npc and 350 or 250
    local wall = trace(o, along(cam, f, 60), along(cam, f, dist + 40)) -- from just outside your own head
    if wall then dist = math.max(80, math.min(dist, math.sqrt(dist2(cam, wall)) - 40)) end
    local at = along(cam, f, dist)
    if h.npc then
        local cm = o.CharacterMovement
        if cm.MovementMode ~= 0 then cm:SetMovementMode(0, 0) end
        o:K2_SetActorLocation(at, false, {}, true)
    else
        moveActor(o, at.X, at.Y, at.Z)
    end
end

local function showBoom(p, at) -- looks and sounds like one, does nothing
    local e = spawnActor(p, "/Game/BP/Explosives/Explosive_NoMesh.Explosive_NoMesh_C", at, 1, nil)
    if e then e:ExplodeMulti(); e:K2_DestroyActor() end
end

function M.fireworks()
    if not hosting() then return end
    M.showUntil = os.clock() + 10
    notify("Look up")
end

-- money from the sky, worth nothing. Cleans up after itself
local function loose(o)
    local pic = o.PickupItemComponent
    return not ok(o:GetAttachParentActor()) and not (ok(pic) and pic["Picked up?"])
end
local function dropRain(count)
    if #M.rain <= count then return end
    local gone = {}
    while #M.rain > count do gone[table.remove(M.rain, 1)] = true end
    each({ "Money_base_C" }, function(o, a) if gone[a] and loose(o) then o:K2_DestroyActor(); bonus[a] = nil end end)
end
function M.makeItRain()
    if not hosting() then return end
    M.rainUntil = os.clock() + 15
    notify("It's worth nothing, but it looks good")
end
local function rainStep(p)
    local me = num(p:K2_GetActorLocation())
    local x, y = me.X + math.random(-600, 600), me.Y + math.random(-600, 600)
    local roof = trace(p, { X = x, Y = y, Z = me.Z + 50 }, { X = x, Y = y, Z = me.Z + 1200 })
    local z = roof and roof.Z - 60 or me.Z + 1000
    if z < me.Z + 80 then return end
    local t = math.random() * math.pi
    local a = spawnActor(p, V .. "Money_base.Money_base_C", { X = x, Y = y, Z = z }, 2, nil,
        function(o) o.Value, o.EXP = 0, 0.0 end, { X = 0.0, Y = 0.0, Z = math.sin(t), W = math.cos(t) })
    if not a then return end
    a.Value, a.EXP = 0, 0.0
    bonus[addr(a)] = true -- not loot: nothing multiplies or moves it
    M.rain[#M.rain + 1] = addr(a)
    dropRain(75)
end

-- whatever a button started and is still going on
function M.stopShow()
    M.showUntil, M.rainUntil, M.tying = nil, nil, nil
    dropRain(0)
end

local DANCERS = { "Civilian_NPC_C", "NPC_Civilian_CustomClothes_C", "NPC_Guard_C" }
local DANCE = "/Game/Animation/Emote/Rumba_Dancing.Rumba_Dancing"
local function party()
    local now = os.clock()
    local first = M.danceAt == nil
    each(DANCERS, function(n, a)
        if n["Dead?"] or Squad.members[a] then return end
        local guard = className(n) == "NPC_Guard_C"
        if not guard and (n["TiedUp?"] or n["Scared?"]) then return end
        local cm = n.CharacterMovement
        if cm.MaxWalkSpeed ~= 0 then M.dancers[a] = cm.MaxWalkSpeed; cm.MaxWalkSpeed = 0.0; cm:StopMovementImmediately() end
    end)
    if first then
        M.danceAt = now + 0.3
        each(PLAYERS, function(o) if not o["Downed?"] and not o["Dancing?"] and not ok(o.HoldingActor) and ok(o.Emote) then o:Dance() end end)
    end
    if now < M.danceAt then return end
    M.danceAt = now + 2.3 -- one round of the dance
    local anim = loadClass(DANCE)
    if not anim then return end
    each(DANCERS, function(n, a)
        if M.dancers[a] and not n["Dead?"] then n:PlayAnimGesture(anim, className(n) ~= "NPC_Guard_C") end
    end)
end
M.off.party = function()
    each(DANCERS, function(n, a)
        local speed = M.dancers[a]
        if not speed then return end
        n:StopAnimGesture()
        local tied = false
        pcall(function() tied = n["TiedUp?"] == true or n["Scared?"] == true end)
        if not tied and n.CharacterMovement.MaxWalkSpeed == 0 then n.CharacterMovement.MaxWalkSpeed = speed end
    end)
    each(PLAYERS, function(o) if o["Dancing?"] then o:StopDance() end end)
    M.dancers, M.danceAt = {}, nil
end

---------------------------------------------------------------- moving and reaching
M.off.easy = function()
    local p = M.body()
    restore({ MaxWalkSpeedCrouched = true })
    if not p then return end
    if M.dragSprint then p:SprintServer(false); M.dragSprint = nil end
    local cm = p.CharacterMovement
    speedTrack[addr(cm)] = nil
    cm.MaxWalkSpeed = p["Aimed?"] and 150.0 or p["Sprinting?"] and 525.0 or 350.0
end

local function easyMove(p, pc)
    local cm = p.CharacterMovement
    if p["Slowed?"] then p["Slowed?"] = false end
    setWithOrig(cm, "MaxWalkSpeedCrouched", 390.0 * SPEEDS[S.speedIdx]) -- guards hear you from 400 on
    local dragging = not p["Downed?"] and ok(p.PhysicsHandle) and ok(p.PhysicsHandle:GetGrabbedComponent())
    local run = dragging and keyDown(pc, "LeftShift") or false
    if run and not M.dragSprint then
        M.dragSprint = true
        p:SprintServer(true)
        cm.MaxWalkSpeed = 525.0
    elseif not run and M.dragSprint then
        M.dragSprint = nil
        p:SprintServer(false)
        cm.MaxWalkSpeed = 350.0
    end
    local jump = dragging and keyDown(pc, "SpaceBar") or false
    if jump and not M.wasJump then p:Jump() end
    M.wasJump = jump
end

local function longReach(p, pc)
    local down = p["LeftMouseDown?"] == true
    local click = down and not M.wasClick
    M.wasClick = down
    if not click or UI.open or not p["Unarmed?"] or p["Downed?"] or p["Reviving?"] or ok(p.HoldingActor) then return end
    tools()
    local c = p.Camera
    local from, f = num(c:K2_GetComponentLocation()), num(KML:GetForwardVector(pc:GetControlRotation()))
    local at = trace(p, from, along(from, f, 2000))
    local dist = at and math.sqrt(dist2(from, at)) or 0
    if dist <= 190 then return end -- the game's own arm is long enough
    local rel = num(c.RelativeLocation)
    pcall(function() c:K2_SetWorldLocation(along(at, f, -80), false, {}, true); p:Interact() end)
    c:K2_SetRelativeLocation(rel, false, {}, true)
    -- heavy things and bodies would come flying at you
    if dist > 400 and ok(p.PhysicsHandle) and ok(p.PhysicsHandle:GetGrabbedComponent()) then p:ReleaseItemEvent() end
end

---------------------------------------------------------------- view
local EYES = { X = 5.0657, Y = -13.3156, Z = 15.9154 } -- where the game has the player's camera

local function thirdCam(pc)
    if not M.cam then return nil end
    local vt = pc:GetViewTarget()
    if ok(vt) and addr(vt) == M.cam then return vt, vt end
    return find({ "CameraActor" }, M.cam), vt
end

M.off.third = function()
    local p, pc = M.body()
    if p then p.Camera:K2_SetRelativeLocation(M.eyes or EYES, false, {}, true) end
    local cam, vt
    if pc then cam, vt = thirdCam(pc) end
    if cam then
        if p and vt and addr(vt) == M.cam then pc:SetViewTargetWithBlend(p, 0.1, 0, 0.0, false) end
        cam:K2_DestroyActor()
    end
    M.cam = nil
end

local function third()
    local p, pc = getPlayer()
    if not p then return end
    tools()
    local cam, vt = thirdCam(pc)
    if not cam then
        M.eyes = M.eyes or num(p.Camera.RelativeLocation)
        cam = spawnActor(p, "/Script/Engine.CameraActor", num(p:K2_GetActorLocation()), 1, nil)
        if not cam then S.third = false; return notify("Third person doesn't work here") end
        M.cam, vt = addr(cam), pc:GetViewTarget()
        local cc = cam.CameraComponent
        cc.bConstrainAspectRatio = false
        cc:SetFieldOfView(p.Camera.FieldOfView)
    end
    local rot = pc:GetControlRotation()
    rot = { Pitch = rot.Pitch + 0.0, Yaw = rot.Yaw + 0.0, Roll = 0.0 }
    local f, r, l = num(KML:GetForwardVector(rot)), num(KML:GetRightVector(rot)), num(p:K2_GetActorLocation())
    local head = { X = l.X, Y = l.Y, Z = l.Z + 60 }
    local want = along(along(head, f, -250), r, 35)
    want.Z = want.Z + 10
    local wall = trace(p, head, want)
    if wall then want = { X = head.X + (wall.X - head.X) * 0.85, Y = head.Y + (wall.Y - head.Y) * 0.85, Z = head.Z + (wall.Z - head.Z) * 0.85 } end
    cam:K2_SetActorLocationAndRotation(want, rot, false, {}, true)
    local mine = ok(vt) and addr(vt) == M.cam
    if ok(vt) and addr(vt) == addr(p) then pc:SetViewTargetWithBlend(cam, 0.1, 0, 0.0, false) end -- leave gun sights alone
    if mine then
        -- the game reaches for things from its own camera: put that on the line you're looking along
        local h = p.Mesh:GetSocketLocation(FName("Head"))
        local d = (h.X - want.X) * f.X + (h.Y - want.Y) * f.Y + (h.Z - want.Z) * f.Z
        p.Camera:K2_SetWorldLocation(along(want, f, d), false, {}, true)
    else
        p.Camera:K2_SetRelativeLocation(M.eyes, false, {}, true)
    end
end

-- 30 times a second looks choppy for a camera, so this one runs with every picture
local function startFrames()
    if M.framesOn then return end
    M.framesOn = true
    local function step()
        if S.third and not paused and not retired() then try(third) end
    end
    if LoopInGameThreadAfterFrames and pcall(LoopInGameThreadAfterFrames, 1, step) then return end
    M.slowCamera = step -- not available: better choppy than nothing
end

M.FOVS = { "Normal", "100", "120", "140" }
local function fov(p, pc)
    local zoom = S.zoom and not p["Aimed?"] and keyDown(pc, "Z")
    if S.fovIdx == 1 and not zoom and not M.fovOn then return end
    local base = tonumber(M.FOVS[S.fovIdx])
    if not base then pcall(function() base = pc.SettingsStruct["Fieldofview_14_808F13E44623926AC07037B37F9B45C6"] end) end
    if type(base) ~= "number" or base < 60 then base = 90.0 end
    local goal = zoom and 25.0 or base
    local cams, there = { p.Camera }, true
    local c = thirdCam(pc)
    if c then cams[2] = c.CameraComponent end
    for _, x in ipairs(cams) do
        local cur = x.FieldOfView
        if math.abs(cur - goal) > 0.1 then
            local nextOne = cur + (goal - cur) * 0.4
            if math.abs(nextOne - goal) < 0.5 then nextOne = goal else there = false end
            x:SetFieldOfView(nextOne + 0.0)
        end
    end
    M.fovOn = S.fovIdx ~= 1 or zoom or not there
end

M.BRIGHT = { { label = "Normal", k = 0.0 }, { label = "+1", k = 1.0 }, { label = "+2", k = 2.0 }, { label = "+3", k = 3.5 } }
local function bright()
    local k = M.BRIGHT[S.brightIdx].k
    if k == 0 and not M.brightOn then return end
    each({ "PostProcessVolume" }, function(v, a)
        local s = v.Settings
        if not s.bOverride_AutoExposureBias then return end
        M.lightBase[a] = M.lightBase[a] or s.AutoExposureBias + 0.0
        local want = M.lightBase[a] + k
        if math.abs(s.AutoExposureBias - want) > 0.01 then s.AutoExposureBias = want end
    end)
    each({ "ExponentialHeightFog" }, function(f) f.Component:SetVisibility(k == 0, false) end)
    M.brightOn = k ~= 0
end

---------------------------------------------------------------- running all of it
-- slow motion while aiming; works together with the game speed setting
function M.timeFactor(p)
    if S.slowAim and p and p["Aimed?"] == true and not p["Downed?"] and isHost(p) then return 0.3 end
    return 1.0
end

-- what goes on for the lobby even while you sit at the security cameras
function M.lobby(p)
    local now = os.clock()
    for i = #M.todo, 1, -1 do
        if now >= M.todo[i].at then try(table.remove(M.todo, i).fn) end
    end
    if not isHost(p) then return end
    if M.policeBase and now > M.policeTill then try(policeBack) end
    if S.friendUp then try(friendsUp, p) end
    if M.tying and now >= (M.tieAt or 0) then M.tieAt = now + 0.1; try(tieSome, p) end
    if M.showUntil and now >= (M.showAt or 0) then
        M.showAt = now + 0.35
        local l = p:K2_GetActorLocation()
        try(showBoom, p, { X = l.X + math.random(-1500, 1500), Y = l.Y + math.random(-1500, 1500), Z = l.Z + math.random(2000, 3500) })
        if now > M.showUntil then M.showUntil = nil end
    end
    if M.rainUntil and now >= (M.rainAt or 0) then
        M.rainAt = now + 0.2
        try(rainStep, p)
        if now > M.rainUntil then
            M.rainUntil = nil
            later(45, function() if not M.rainUntil then dropRain(0) end end)
        end
    end
end

-- The game's own protection. Damage hooks come too late: by then the hit has already counted.
local function protect(p)
    local now = os.clock()
    if S.god then
        if now >= (M.godAt or 0) then
            M.godAt = now + 2
            p:GiveImmunityLevel(10.0)
            pcall(function() p.HUDUI.ImmunityVignette:SetRenderOpacity(0.0) end) -- it colors the edge of the screen
        end
    elseif S.noFall and p.CharacterMovement.MovementMode == 3 and p.CharacterMovement.Velocity.Z < -900 then -- hurts from -1000 on
        if p.DamageImmunity <= 0 or M.fallAt and now - M.fallAt > 0.3 and now - M.fallAt < 1 then
            M.fallAt = now
            p:GiveImmunityLevel(1.0)
        end
    end
end
M.off.god = function()
    M.godAt = nil -- on again: protected at once
    local p = M.body()
    if not p then return end
    pcall(function() p.HUDUI.ImmunityVignette:SetRenderOpacity(1.0) end)
    if isHost(p) and not S.friendGod then p:GiveImmunityLevel(0.05) end
end

function M.player(p, pc)
    local now = os.clock()

    local gun = p.HoldingGun
    if ok(gun) then
        try(moreBullets, p, gun)
        if M.fillGunAt and now >= M.fillGunAt and not p["SwitchingGun?"] then M.fillGunAt = nil; gun.BulletsLeft = gun.MagSize end
    end
    if S.aim then try(aimLock, p, pc) end
    if S.magic then try(magicBullets, p, pc) else M.hits = 0 end
    if S.reach then try(longReach, p, pc) end
    if S.easy then try(easyMove, p, pc) end
    try(fov, p, pc)
    if S.third then startFrames(); if M.slowCamera then M.slowCamera() end end

    -- where you last stood on solid ground, for getting out of walls
    local cm = p.CharacterMovement
    if not S.noclip and ok(cm) and cm.MovementMode == 1 then M.safe = num(p:K2_GetActorLocation()) end

    local e, q = false, false
    if S.grab or S.push then
        local ek, qk = keyDown(pc, "E"), keyDown(pc, "Q")
        e, q = ek and not M.wasE, qk and not M.wasQ
        M.wasE, M.wasQ = ek, qk
    end
    if not isHost(p) then
        if (e or q) then notify(HOST_ONLY) end
        return
    end
    local threw = q and S.grab and M.held ~= nil
    if S.grab then try(gravityGun, p, pc, e, q) end
    if S.push and q and not threw then try(push, p, pc) end
    if S.god or S.noFall then try(protect, p) end
end

function M.world()
    local p = M.body()
    if not p then return end
    try(M.refreshFriends, p)
    try(bright)
    if not isHost(p) then return end
    local now = os.clock()
    if S.friendGod and now >= (M.friendGodAt or 0) then
        M.friendGodAt = now + 2
        each(PLAYERS, function(o) o:GiveImmunityLevel(10.0) end)
    end
    if S.friendAmmo and now >= (M.ammoAt or 0) then M.ammoAt = now + 8; try(friendsAmmo, p) end
    if S.noAlarm then try(noAlarm) end
    if S.noPolice then try(noPolice, p) end
    if S.lasers then try(lasersOff) end
    if S.staff then try(openAreas) end
    if S.party then try(party) end
    try(gravity)
    try(peopleSize)
end

function M.forget()
    M.people, M.floats, M.asked, M.old = {}, {}, nil, nil
    M.todo, M.friends, M.downAt, M.enemies, M.lasers, M.areas, M.opened = {}, {}, {}, {}, {}, {}, {}
    M.gravBase, M.sized, M.rain, M.dancers, M.lightBase, M.warned = {}, {}, {}, {}, {}, {}
    M.vaultLasers, M.hits = {}, 0
    for _, k in ipairs({ "chosen", "enemyAt", "aimAt", "aimKeep", "aimOff", "extraBullets", "fillGunAt", "policeAt", "tying", "tieAt",
                         "gravityOn", "pushAt", "held", "showUntil", "showAt", "rainUntil", "rainAt", "danceAt", "dragSprint", "wasJump",
                         "wasClick", "cam", "eyes", "fovOn", "brightOn", "gun", "safe", "fallAt", "policeBase", "policeTill", "wasE", "wasQ", "godAt", "friendGodAt", "ammoAt" }) do M[k] = nil end
end
M.forget()
end -- more mods

local RESTORE = {
    norecoil = { RecoilStrength = true, GunKickMultiplier = true, AddedSpread = true, Accuracy = true,
                 BurstMulitplier = true },
    reload   = { ["Reload time"] = true, CalculatedReloadTime = true },
    multijump = { JumpMaxCount = true },
    rapid    = { CooldownTime = true, ["Auto?"] = true },
    onehit   = { Damage = true },
    ghost    = { ["AddedGuardSpotTime%"] = true, ["AddedCamSpotTime%"] = true, bSeePawns = true, bHearNoises = true, ["Ignored?"] = true },
    hack     = { ["AddedHacking%"] = true, ["AddedPowerboxSpeed%"] = true, ["AddedHealSpeed%"] = true, ReviveTime = true },
    freeze   = { CustomTimeDilation = true },
    lockpick = { PickMultiplier = true, PickMaxChange = true },
    drill    = { ToolDamage = true },
}

local function setToggle(key, value)
    S[key] = value
    if not value then
        if RESTORE[key] then
            restore(RESTORE[key])
            restoreCDO(RESTORE[key])
        end
        if key == "noclip" then disableNoclip() end
        if Mods.off[key] then try(Mods.off[key]) end
        if key:find("[eE]sp$") and not (S.esp or S.lootEsp or S.friendEsp or S.thingEsp) then pcall(hideEsp) end
    end
    if key:find("[eE]sp$") then espNextScan = 0 end
end

---------------------------------------------------------------------------
-- Menu model
---------------------------------------------------------------------------
local I = {
    god       = { kind = "toggle", label = "God mode", hot = "F5" },
    autoRevive = { kind = "toggle", label = "Get back up by myself", desc = "The moment you go down. Only when you host or play alone" },
    ammo      = { kind = "toggle", label = "Infinite ammo", hot = "F6" },
    norecoil  = { kind = "toggle", label = "No recoil", desc = "Also removes bullet spread" },
    rapid     = { kind = "toggle", label = "Rapid fire", desc = "Makes every gun full auto" },
    onehit    = { kind = "toggle", label = "One-hit kills" },
    reload    = { kind = "toggle", label = "Instant reload" },
    boom      = { kind = "toggle", label = "Explosive bullets", desc = "Hurts civilians too, but not you and your friends. Sets off the alarm. Host only" },
    boomAll   = { kind = "toggle", label = "Friends' guns too", desc = "Everyone in the lobby shoots explosions" },
    boomIdx   = { kind = "choice", label = "Size", values = labelsOf(Boom.SIZES) },
    noFall    = { kind = "toggle", label = "No fall damage", host = true, desc = "Only when you host or play alone" },
    easy      = { kind = "toggle", label = "Nothing slows me down", desc = "Full speed while aiming, crouching, in barbed wire or dragging things" },
    reach     = { kind = "toggle", label = "Long arms", desc = "Use and pick up things from 20 meters away, with empty hands" },
    third     = { kind = "toggle", label = "Third person", desc = "See yourself from behind" },
    zoom      = { kind = "toggle", label = "Zoom", hot = "Z", desc = "Hold Z" },
    fovIdx    = { kind = "choice", label = "Field of view", values = Mods.FOVS },
    brightIdx = { kind = "choice", label = "Brighter", values = labelsOf(Mods.BRIGHT), desc = "See in the dark. Takes the fog away too. Only you see it" },

    aim        = { kind = "toggle", label = "Aim lock", desc = "While you hold aim, stays on the nearest head" },
    magic      = { kind = "toggle", label = "Bullets can't miss", host = true, desc = "They hit the enemy closest to your crosshair. Host only" },
    bulletsIdx = { kind = "choice", label = "Bullets", values = Mods.BULLETS, times = true, desc = "For every shot. Uses no extra ammo" },
    gunIdx     = { kind = "choice", label = "Gun", values = Mods.gunNames },

    friendEsp = { kind = "toggle", label = "Friends and their health", desc = "Shows who is down, at any distance" },
    thingEsp  = { kind = "toggle", label = "Keycards, codes and vaults", desc = "Also scanners, power boxes and ringing guard phones" },
    staff     = { kind = "toggle", label = "Walk in anywhere", host = true, desc = "Guards don't mind you in staff areas. A gun in your hand still scares them. Host only" },
    lasers    = { kind = "toggle", label = "Lasers off", host = true, desc = "Casino, mansion, liquor store and harbour. Host only" },
    noAlarm   = { kind = "toggle", label = "No alarm", host = true, desc = "Nobody can set it off. It stays gone until the next level. Host only" },
    noPolice  = { kind = "toggle", label = "No police", host = true, desc = "Cops go away and no new ones come. Host only" },

    friendGod  = { kind = "toggle", label = "Nobody gets hurt", host = true, desc = "God mode for the whole lobby. Host only" },
    friendUp   = { kind = "toggle", label = "Friends get back up", host = true, desc = "Right after they go down. Host only" },
    friendAmmo = { kind = "toggle", label = "Endless ammo for friends", host = true, desc = "Fills up their spare ammo every few seconds. Host only" },

    gravIdx = { kind = "choice", label = "Gravity", values = labelsOf(Mods.GRAVITY), host = true, desc = "For the whole lobby. Host only" },
    sizeIdx = { kind = "choice", label = "People", values = labelsOf(Mods.PEOPLE), host = true, desc = "Guards, cops and civilians. Host only" },
    slowAim = { kind = "toggle", label = "Slow motion while I aim", host = true, desc = "Slows down everyone in the lobby. Host only" },
    push    = { kind = "toggle", label = "Super push", hot = "Q", host = true, desc = "Q sends everyone in front of you flying. Host only" },
    grab    = { kind = "toggle", label = "Gravity gun", hot = "E, Q", host = true, desc = "E picks up the person or thing you look at, Q throws it. Host only" },
    party   = { kind = "toggle", label = "Dance party", host = true, desc = "Civilians and guards stop and dance. Host only" },
    noclip    = { kind = "toggle", label = "Noclip", hot = "F9", desc = "Space goes up, Ctrl goes down, Shift is faster" },
    multijump = { kind = "toggle", label = "Jump in mid-air" },
    speedIdx  = { kind = "choice", label = "Move speed", values = SPEEDS },
    jumpIdx   = { kind = "choice", label = "Jump height", values = JUMPS },

    esp       = { kind = "toggle", label = "People and cameras", hot = "F2" },
    lootEsp   = { kind = "toggle", label = "Loot and what it's worth" },
    ghost     = { kind = "toggle", label = "Can't be spotted", hot = "F8", desc = "Guards and cameras don't notice you" },
    freeze    = { kind = "toggle", label = "Freeze everyone", desc = "Except your bodyguards" },

    lockpick  = { kind = "toggle", label = "Instant lockpicking", hot = "F7" },
    drill     = { kind = "toggle", label = "Instant drilling" },
    hack      = { kind = "toggle", label = "Fast hacking", desc = "Power boxes, healing and revives are faster too" },
    timeIdx   = { kind = "choice", label = "Game speed", values = TIMES, desc = "For everyone in the lobby. Host only" },
    fpsIdx    = { kind = "choice", label = "FPS limit", values = FPS_LABELS, desc = "Lower is easier on the graphics card" },
    lootIdx   = { kind = "choice", label = "Loot is worth", values = LOOT_MULTS, desc = "Every item on the map" },

    levelIdx      = { kind = "choice", label = "Level", values = Levels.names },
    spawnIdx      = { kind = "choice", label = "Item", values = SPAWN_LABELS },
    spawnCountIdx = { kind = "choice", label = "How many", values = SPAWN_COUNTS },

    npcIdx      = { kind = "choice", label = "Character", values = Squad.typeLabels },
    sideIdx     = { kind = "choice", label = "Side", values = labelsOf(SIDES) },
    npcGunIdx   = { kind = "choice", label = "Weapon", values = labelsOf(GUN_CHOICE), desc = "Cops only, the rest keep their own" },
    npcCountIdx = { kind = "choice", label = "How many", values = NPC_COUNTS },
    orderIdx    = { kind = "choice", label = "Orders", values = labelsOf(ORDERS) },
    guardGod    = { kind = "toggle", label = "They can't die" },

    share = { kind = "toggle", label = "Share with the lobby", desc = "When you host a heist, everyone gets it once the heist is finished" },
}
for key, it in pairs(I) do it.key, it.store = key, S end
I.fpsIdx.store = Cfg

-- the Settings tab
for key, it in pairs({
    accent     = { label = "Color", values = Cfg.colorNames, changed = function() Gui.restyle() end },
    background = { label = "Background", values = Cfg.backgroundNames, changed = function() Gui.restyle() end },
    size       = { label = "Size", values = Cfg.sizeNames, changed = function() Gui.restyle() end },
    menuKey    = { label = "Opens with", values = Cfg.keyNames },
    showList   = { label = "List my cheats on screen", desc = "The small line in the top left corner" },
    enemyColor = { label = "Guards and cops", values = Cfg.colorNames, changed = Cfg.paintEsp },
    guardColor = { label = "Bodyguards", values = Cfg.colorNames, changed = Cfg.paintEsp },
    lootColor  = { label = "Loot", values = Cfg.colorNames, changed = Cfg.paintEsp },
    espBoxes   = { label = "Boxes around people" },
    autoUpdate = { label = "Update by itself", desc = "Looks for a newer version on GitHub when the game starts" },
    espRange   = { label = "See up to", values = Cfg.rangeNames },
    tellMenu   = { label = "Let others see that I have it", desc = "Also which tab you have open. Puts a few spaces after your name that only the menu looks for" },
    seeMenus   = { label = "Show their menu when it's open", desc = "Floats in front of them during a heist" },
}) do
    it.key, it.store = key, Cfg
    I[key] = it
end
for _, key in ipairs({ "speedIdx", "jumpIdx", "timeIdx", "lootIdx" }) do I[key].times = true end

local function optionText(it, i)
    local v = it.values[i]
    if not it.times then return tostring(v) end
    return (v == math.floor(v) and tostring(math.floor(v)) or tostring(v)) .. "x"
end

local function setChoice(it, idx)
    if it.store[it.key] == idx then return end
    it.store[it.key] = idx
    if it.store == Cfg then
        if it.changed then it.changed() end
        Cfg.save()
    end
    if it.key == "jumpIdx" then restore({ JumpZVelocity = true }) end
    if it.key == "lootIdx" then restore({ Value = true }) end
    log(it.label .. ": " .. optionText(it, idx))
end

local function flip(it)
    if it.store == Cfg then
        Cfg[it.key] = not Cfg[it.key]
        Cfg.save()
        return
    end
    setToggle(it.key, not S[it.key])
    local p = it.host and S[it.key] and getPlayer()
    if p and not isHost(p) then return notify("\"" .. it.label .. "\" only works when you host or play alone") end
    local msg = it.label .. (S[it.key] and " on" or " off")
    if UI.open then log(msg) else notify(msg) end -- in the window the checkbox already shows it
end

-- Pause key: everything back to normal, without a word on screen
function Mods.panic()
    Gui.want = false
    if paused then Mods.panicLater = true; return end -- level is loading: right after that
    for key, it in pairs(I) do
        if it.store == S and it.kind == "toggle" and S[key] and key ~= "share" and key ~= "noclip" then try(setToggle, key, false) end
    end
    for _, key in ipairs({ "speedIdx", "jumpIdx", "lootIdx", "timeIdx", "fovIdx", "brightIdx", "bulletsIdx", "gravIdx", "sizeIdx" }) do
        try(setChoice, I[key], key == "timeIdx" and 3 or 1)
    end
    if S.noclip then setToggle("noclip", false) end
    try(Mods.stopShow)
    Mods.quiet = true
    toast = nil
    log("everything off")
end

---------------------------------------------------------------------------
-- Menu window, styled after the game's own menus: its font, black panels, white outline
-- for whatever is selected, yellow for the one main button on a page.
--
-- Drawn fresh every step from two pools (boxes and texts); clickable areas are plain
-- rectangles checked against the mouse. One invisible UMG button covers the window: it
-- reports whether the mouse is pressed and keeps clicks from reaching the game below.
---------------------------------------------------------------------------
-- advance widths of the game's font (Kenyan Coffee), characters 32..126, per 1000 em
local GLYPHS = { 169, 178, 290, 433, 399, 604, 395, 150, 256, 256, 437, 493, 191, 205, 191, 272, 399, 245, 413, 391, 418, 403, 399, 329, 401, 399, 191, 191, 493, 493, 493, 385, 421, 399, 405, 394, 407, 293, 287, 398, 417, 205, 372, 404, 289, 531, 432, 399, 395, 399, 409, 395, 311, 403, 371, 574, 375, 352, 313, 256, 272, 256, 452, 402, 201, 353, 366, 347, 366, 349, 241, 366, 375, 192, 192, 364, 188, 572, 378, 358, 366, 366, 337, 354, 240, 376, 324, 532, 337, 378, 299, 265, 226, 265, 509 }
do
    local W, H, HEAD = 940, 560, 56
    local HEIGHT = { Player = 526, Guns = 480, Stealth = 340, Heist = 606, Friends = 490, Fun = 396, Levels = 606, Items = 560, NPCs = 560, Money = 512, Settings = 440 } -- only as tall as the page needs
    local function rgb(r, g, b, a) return { R = r, G = g, B = b, A = a or 1.0 } end
    local C = {
        panel = rgb(0.0, 0.0, 0.0, 0.80), head = rgb(0.0, 0.0, 0.0, 0.55), btn = rgb(0.0, 0.0, 0.0, 0.75),
        line = rgb(1.0, 1.0, 1.0, 0.10), edge = rgb(1.0, 1.0, 1.0, 0.28), white = rgb(1.0, 1.0, 1.0),
        text = rgb(0.72, 0.72, 0.72), dim = rgb(0.27, 0.27, 0.27),
        yellow = rgb(0.547, 0.499, 0.0), yellowLit = rgb(0.41, 0.375, 0.0), onYellow = rgb(1.0, 1.0, 1.0), -- the accent colour, see restyle
    }
    local PAGES = { "Player", "Guns", "Stealth", "Heist", "Levels", "Items", "NPCs", "Friends", "Fun", "Money", "Settings" }
    Gui.page = 1

    -- apply colour, background and size from the settings
    function Gui.restyle()
        local c = Cfg.colors[Cfg.accent]
        C.yellow = rgb(c.R, c.G, c.B)
        C.yellowLit = rgb(c.R * 0.75, c.G * 0.75, c.B * 0.75)
        C.onYellow = c.R + c.G + c.B > 1.8 and rgb(0.0, 0.0, 0.0) or rgb(1.0, 1.0, 1.0)
        C.panel = rgb(0.0, 0.0, 0.0, Cfg.backgrounds[Cfg.background])
        Gui.scale = Cfg.sizes[Cfg.size]
        local P = Gui.parts
        if not P then return end
        P.panel:SetBrushColor(C.panel)
        P.panel:SetRenderTransformPivot({ X = 0.0, Y = 0.0 }) -- grow from the top left corner
        P.panel:SetRenderScale({ X = Gui.scale + 0.0, Y = Gui.scale + 0.0 })
    end
    Gui.restyle()

    ---------------------------------------------------------------- widgets
    function Gui.build(tree, canvas, construct, styleText)
        Gui.parts = nil
        local panel = construct("/Script/UMG.Border", tree, "OARPanel")
        panel:SetBrushColor(C.panel)
        panel:SetPadding({ Left = 0.0, Top = 0.0, Right = 0.0, Bottom = 0.0 })
        panel:SetVisibility(1)
        local slot = canvas:AddChildToCanvas(panel)
        slot:SetAutoSize(false)
        slot:SetSize({ X = W + 0.0, Y = H + 0.0 })
        local inner = construct("/Script/UMG.CanvasPanel", tree, "OARInner")
        panel:SetContent(inner)
        inner:SetVisibility(4)

        local boxes, texts = {}, {}
        for i = 1, 130 do
            local b = construct("/Script/UMG.Border", tree, "OARPart")
            local s = inner:AddChildToCanvas(b)
            s:SetAutoSize(false)
            b:SetVisibility(1)
            boxes[i] = { w = b, s = s, vis = false }
        end
        for i = 1, 110 do
            local t = construct("/Script/UMG.TextBlock", tree, "OARText")
            styleText(t, 17, true)
            local s = inner:AddChildToCanvas(t)
            s:SetAutoSize(true)
            t:SetVisibility(1)
            texts[i] = { w = t, s = s, vis = false, size = 17, align = 0 }
        end

        local catch = construct("/Script/UMG.Button", tree, "OARCatch")
        pcall(function() catch.IsFocusable = false end) -- never steal the keyboard from the game
        catch:SetBackgroundColor(rgb(0.0, 0.0, 0.0, 0.0))
        catch:SetRenderOpacity(0.0)                      -- invisible but still clickable
        local cs = inner:AddChildToCanvas(catch)
        cs:SetAutoSize(false)
        cs:SetPosition({ X = 0.0, Y = 0.0 })
        cs:SetSize({ X = W + 0.0, Y = H + 0.0 })
        catch:SetVisibility(0)
        Gui.parts = { panel = panel, slot = slot, boxes = boxes, texts = texts, catch = catch, catchSlot = cs, h = H, shown = false }
        Gui.restyle()
    end

    function Gui.forget() -- level is gone: drop everything without touching it
        Gui.floats = nil
        Gui.parts, Gui.want, Gui.took, Gui.frozen, Gui.drag, Gui.down = nil, false, nil, nil, nil, false
        UI.open = false
    end

    ---------------------------------------------------------------- drawing
    local nb, nt, hot, nav, hint
    local mx, my = -1, -1

    local function show(part, v)
        if part.vis ~= v then part.w:SetVisibility(v and 3 or 1); part.vis = v end
    end

    local function box(x, y, w, h, color)
        nb = nb + 1
        local b = Gui.parts.boxes[nb]
        if not b then return end
        if b.color ~= color then b.w:SetBrushColor(color); b.color = color end
        if b.x ~= x or b.y ~= y then b.s:SetPosition({ X = x + 0.0, Y = y + 0.0 }); b.x, b.y = x, y end
        if b.bw ~= w or b.bh ~= h then b.s:SetSize({ X = w + 0.0, Y = h + 0.0 }); b.bw, b.bh = w, h end
        show(b, true)
    end

    local function outline(x, y, w, h, color, t)
        t = t or 1
        box(x, y, w, t, color); box(x, y + h - t, w, t, color)
        box(x, y + t, t, h - 2 * t, color); box(x + w - t, y + t, t, h - 2 * t, color)
    end

    local function measure(str, size)
        local n = 0
        for i = 1, #str do n = n + (GLYPHS[str:byte(i) - 31] or 400) end
        return n * size / 750 -- font size is in points: 1 em = size * 4/3 px
    end

    -- align: 0 = x is the left edge, 0.5 = centre, 1 = right edge. cy = vertical middle of the line
    local function text(x, cy, str, color, size, align)
        nt = nt + 1
        local t = Gui.parts.texts[nt]
        if not t then return end
        size, align = size or 17, align or 0
        local y = math.floor(cy - size * 0.8 + 0.5) -- line height is 1.2 em = 1.6 * size
        if t.size ~= size then Gui.setFont(t.w, size); t.size = size end
        if t.align ~= align then t.s:SetAlignment({ X = align + 0.0, Y = 0.0 }); t.align = align end
        if t.str ~= str then t.w:SetText(FText(str)); t.str = str end
        if t.color ~= color then t.w:SetColorAndOpacity({ SpecifiedColor = color, ColorUseRule = 0 }); t.color = color end
        if t.x ~= x or t.y ~= y then t.s:SetPosition({ X = x + 0.0, Y = y + 0.0 }); t.x, t.y = x, y end
        show(t, true)
    end

    -- a clickable rectangle; returns true while the mouse is over it
    local function area(x, y, w, h, fn, desc)
        hot[#hot + 1] = { x = x, y = y, w = w, h = h, fn = fn }
        local over = mx >= x and mx < x + w and my >= y and my < y + h
        if over and desc then hint = desc end
        return over
    end

    -- something the arrow keys can land on; returns true if they're on it
    local function stop(prev, next_, desc)
        nav[#nav + 1] = { prev = prev, next = next_ }
        local here = Gui.kbd and Gui.focus == #nav
        if here and desc then hint = desc end
        return here
    end

    ---------------------------------------------------------------- controls
    local function heading(x, y, str) text(x, y, str, C.dim, 15) end

    local function check(x, y, w, it)
        local use = function() flip(it) end
        local here = stop(use, use, it.desc)
        local over = area(x - 8, y - 16, w + 8, 32, use, it.desc) or here
        local on = it.store[it.key]
        outline(x, y - 8, 16, 16, on and C.yellow or over and C.white or C.edge)
        if on then box(x + 4, y - 4, 8, 8, C.yellow) end
        text(x + 28, y, it.label, (on or over) and C.white or C.text)
        if it.hot then text(x + w, y, it.hot, C.dim, 14, 1) end
    end

    local function step(it, d) return function() setChoice(it, (it.store[it.key] - 1 + d) % #it.values + 1) end end

    -- label on the left, every option next to it
    local function options(x, y, it, labelW)
        local here = stop(step(it, -1), step(it, 1), it.desc)
        area(x - 8, y - 16, labelW, 32, function() end, it.desc)
        text(x, y, it.label, here and C.white or C.text)
        local ox = x + labelW
        for i = 1, #it.values do
            local str = optionText(it, i)
            local ow = math.floor(math.max(30, measure(str, 17) + 18))
            local lit = area(ox, y - 15, ow, 30, function() setChoice(it, i) end, it.desc)
            local on = it.store[it.key] == i
            if on then outline(ox, y - 15, ow, 30, here and C.yellow or C.white) end
            text(ox + ow / 2, y, str, (on or lit) and C.white or C.text, 17, 0.5)
            ox = ox + ow + 4
        end
    end

    -- colour squares; the name of the one you point at shows at the bottom
    local function swatches(x, y, it, labelW)
        local here = stop(step(it, -1), step(it, 1))
        text(x, y, it.label, here and C.white or C.text)
        for i = 1, #it.values do
            local sx = x + labelW + (i - 1) * 33
            local over = area(sx - 2, y - 15, 30, 30, function() setChoice(it, i) end, it.values[i])
            local on = it.store[it.key] == i
            if on or over then outline(sx - 2, y - 15, 30, 30, on and C.white or C.edge, on and 2 or 1) end
            Gui.swatch = Gui.swatch or {}
            Gui.swatch[i] = Gui.swatch[i] or rgb(Cfg.colors[i].R, Cfg.colors[i].G, Cfg.colors[i].B)
            box(sx + 3, y - 10, 20, 20, Gui.swatch[i])
        end
        if here then hint = it.values[it.store[it.key]] end
    end

    -- a row (or grid) of number boxes
    local function numbers(x, y, w, h, gap, perRow, it)
        local here = stop(step(it, -1), step(it, 1), it.desc)
        for i = 1, #it.values do
            local bx, by = x + ((i - 1) % perRow) * (w + gap), y + (i - 1) // perRow * (h + gap)
            local over = area(bx, by, w, h, function() setChoice(it, i) end, it.desc)
            local on = it.store[it.key] == i
            outline(bx, by, w, h, on and (here and C.yellow or C.white) or C.line)
            text(bx + w / 2, by + h / 2, optionText(it, i), (on or over) and C.white or C.text, 17, 0.5)
        end
    end

    -- one option per line. Anything in (brackets) at the end goes in its own right-hand column
    local function list(x, y, w, rowH, it, perCol, colGap, size)
        size = size or 17
        local here = stop(step(it, -1), step(it, 1), it.desc)
        for i = 1, #it.values do
            local c, r = (i - 1) // perCol, (i - 1) % perCol
            local ix, iy = x + c * (w + (colGap or 0)), y + r * rowH
            local over = area(ix, iy, w, rowH, function() setChoice(it, i) end, it.desc)
            local on = it.store[it.key] == i
            if on then outline(ix, iy, w, rowH, here and C.yellow or C.white)
            elseif over then box(ix, iy, w, rowH, C.line) end
            local full = tostring(it.values[i])
            local name, extra = full:match("^(.-)%s*%((.-)%)$")
            text(ix + 10, iy + rowH / 2, name or full, (on or over) and C.white or C.text, size)
            if extra then text(ix + w - 10, iy + rowH / 2, extra, (on or over) and C.text or C.dim, size - 1, 1) end
        end
    end

    local function button(x, y, w, label, fn, opt)
        opt = opt or {}
        local h = opt.main and 44 or 34
        local id = label .. x .. ":" .. y
        local use = function() Gui.flash, Gui.flashUntil = id, os.clock() + 0.12; try(fn) end
        local here = stop(use, use, opt.desc)
        local over = area(x, y, w, h, use, opt.desc) or here
        local pressed = Gui.flash == id and os.clock() < Gui.flashUntil
        if opt.main then
            box(x, y, w, h, (over or pressed) and C.yellowLit or C.yellow)
            if here then outline(x, y, w, h, C.white) end
        else
            box(x, y, w, h, pressed and C.edge or C.btn)
            outline(x, y, w, h, over and C.white or C.line)
        end
        text(x + w / 2, y + h / 2, label, opt.main and C.onYellow or over and C.white or C.text, opt.main and 22 or 17, 0.5)
        if opt.hot then text(x + w - 12, y + h / 2, opt.hot, opt.main and C.onYellow or C.dim, 14, 1) end
    end

    ---------------------------------------------------------------- pages
    local L, R, TOP = 32, 496, HEAD + 32

    local function checks(x, w, y, keys)
        for _, k in ipairs(keys) do check(x, y, w, I[k]); y = y + 35 end
        return y
    end

    local draw = {}

    function draw.Player()
        heading(L, TOP, "Health")
        local y = checks(L, 400, TOP + 36, { "god", "autoRevive", "noFall" })
        button(L, y + 4, 190, "Heal me", healSelf, { hot = "F1", desc = "Gets you back up if you're down" })

        heading(L, TOP + 222, "View")
        y = checks(L, 400, TOP + 258, { "third", "zoom" })
        options(L, y + 4, I.fovIdx, 128)
        options(L, y + 42, I.brightIdx, 128)

        heading(R, TOP, "Getting around")
        y = checks(R, 412, TOP + 36, { "noclip", "multijump", "easy", "reach" })
        options(R, y + 4, I.speedIdx, 128)
        options(R, y + 42, I.jumpIdx, 128)
        button(R, y + 82, 260, "Teleport where I look", teleportCrosshair, { hot = "F3" })
    end

    function draw.Guns()
        heading(L, TOP, "Shooting")
        local y = checks(L, 264, TOP + 36, { "ammo", "reload", "norecoil", "rapid", "onehit", "aim", "magic" })
        options(L, y + 4, I.bulletsIdx, 80)

        heading(344, TOP, "Explosions")
        y = checks(344, 264, TOP + 36, { "boom", "boomAll" })
        options(344, y + 4, I.boomIdx, 64)
        button(336, y + 44, 264, "Blow up where I look", Boom.lookingAt)

        heading(656, TOP, "A gun for this heist")
        list(646, TOP + 20, 134, 26, I.gunIdx, 10, 4, 15)
        button(646, TOP + 292, 272, "Give it to me", Mods.giveGun, { main = true, desc = "Replaces the one in your hand. You don't keep it. Host only" })
    end

    function draw.Stealth()
        heading(L, TOP, "See through walls")
        checks(L, 400, TOP + 36, { "esp", "friendEsp", "lootEsp", "thingEsp" })
        heading(R, TOP, "Guards and cameras")
        local y = checks(R, 412, TOP + 36, { "ghost", "staff", "lasers", "freeze" })
        button(R, y + 4, 200, "Knock out cameras", empCameras, { desc = "They come back after 10 minutes" })
        button(R + 212, y + 4, 200, "Kill guards and cops", killEnemies)
    end

    function draw.Heist()
        heading(L, TOP, "Getting in")
        local y = checks(L, 400, TOP + 36, { "lockpick", "drill", "hack" })
        button(L, y + 4, 194, "Unlock every door", unlockDoors)
        button(L + 206, y + 4, 194, "Open padlocks", unlockPadlocks, { desc = "Skips the ones wired to an alarm" })
        button(L, y + 48, 194, "Open the vaults", Mods.openVaults, { desc = "And shutters, gates and container doors. Host only" })

        heading(L, TOP + 254, "Loot")
        button(L, TOP + 278, 194, "Bring it all to me", lootMagnet)
        button(L + 206, TOP + 278, 194, "Put it in the truck", secureAllLoot, { desc = "Counts towards your take" })
        options(L, TOP + 342, I.lootIdx, 128)

        heading(R, TOP, "Police")
        y = checks(R, 412, TOP + 36, { "noAlarm", "noPolice" })
        button(R, y + 4, 200, "Call the police", Mods.sendPolice, { desc = "Sets off the alarm and sends up to 30 cops. Host only" })

        heading(R, TOP + 184, "Civilians")
        button(R, TOP + 208, 200, "Tie everyone up", function() Mods.tie(true) end, { desc = "A guard who sees one still sets off the alarm. Host only" })
        button(R + 212, TOP + 208, 200, "Let them go", function() Mods.tie(false) end)

        box(L, TOP + 380, W - 2 * L, 1, C.line)
        options(L, TOP + 414, I.timeIdx, 112)
        options(L, TOP + 454, I.fpsIdx, 112)
        button(W - L - 220, TOP + 412, 220, "Win the heist", winHeist, { main = true, desc = "Everyone gets paid if you host, otherwise just you" })
    end

    function draw.Friends()
        heading(L, TOP, "In the lobby")
        local l = Mods.everyone()
        local rows = math.min(#l, 7) -- somebody joined or left: stay on the same button
        if Gui.friendRows and Gui.focus > Gui.friendRows then Gui.focus = Gui.focus + rows - Gui.friendRows
        elseif Gui.friendRows and Gui.focus > rows then Gui.focus = math.max(rows, 1) end
        Gui.friendRows = rows
        if #l == 0 then text(L, TOP + 34, "Nobody else is here", C.text) end
        for i = 1, math.min(#l, 7) do
            local f, y = l[i], TOP + 20 + (i - 1) * 34
            local choose = function() Mods.chosen = f.id end
            local here = stop(choose, choose)
            local over = area(L - 10, y, 410, 34, choose) or here
            local on = Mods.chosen == f.id
            if on then outline(L - 10, y, 410, 34, here and C.yellow or C.white) elseif over then box(L - 10, y, 410, 34, C.line) end
            text(L, y + 17, f.name, (on or over) and C.white or C.text)
            local info = f.health and (f.down and "down" or f.health .. " HP") .. ",  " .. f.dist .. " m"
            if f.menu then info = (f.tab and "menu open" or "has the menu") .. (info and ",  " .. info or "") end
            if info then text(L + 388, y + 17, info, f.down and C.white or C.dim, 15, 1) end
        end
        button(L - 10, TOP + 272, 200, "Go to them", Mods.goTo)
        button(L + 200, TOP + 272, 200, "Bring them to me", Mods.bringOne, { desc = "Host only" })
        button(L - 10, TOP + 316, 200, "Launch into the sky", Mods.launch, { desc = "They land safely. Host only" })

        heading(R, TOP, "Everyone")
        local y = checks(R, 412, TOP + 36, { "friendGod", "friendUp", "friendAmmo" })
        button(R, y + 4, 200, "Bring everyone to me", Mods.bringAll, { desc = "Host only" })
        button(R + 212, y + 4, 200, "Heal everyone", Mods.healAll, { desc = "Gets everyone up who is down. Host only" })

        heading(R, TOP + 216, "Who else has the menu")
        local names = {}
        for _, f in ipairs(Mods.people) do if f.menu then names[#names + 1] = f.name end end
        local str, n = table.concat(names, ", "), #names
        while n > 1 and measure(str, 17) > 400 do
            n = n - 1
            str = table.concat(names, ", ", 1, n) .. " and " .. #names - n .. " more"
        end
        text(R, TOP + 248, n > 0 and str or "Nobody that I can see", n > 0 and C.white or C.text)
        checks(R, 412, TOP + 284, { "tellMenu", "seeMenus" })
    end

    function draw.Fun()
        heading(L, TOP, "Powers")
        checks(L, 400, TOP + 36, { "push", "grab", "slowAim" })
        heading(L, TOP + 162, "The world")
        options(L, TOP + 198, I.gravIdx, 96)
        options(L, TOP + 236, I.sizeIdx, 96)

        heading(R, TOP, "Show")
        local y = checks(R, 412, TOP + 36, { "party" })
        button(R, y + 4, 200, "Fireworks", Mods.fireworks, { desc = "10 seconds above your head. Host only" })
        button(R + 212, y + 4, 200, "Make it rain money", Mods.makeItRain, { desc = "Just for show, it's worth nothing. Host only" })
        button(R, y + 48, 200, "Everybody jump", Mods.launchAll, { desc = "Guards, cops and civilians. Host only" })
    end

    -- part of a choice as a list; locked levels are dimmed and say why
    local function levelRows(x, y, w, group)
        local it, g = I.levelIdx, Levels.groups[group]
        for i = g[1], g[2] do
            local iy = y + (i - g[1]) * 22
            local over = area(x, iy, w, 22, function() setChoice(it, i) end)
            local on, locked = S.levelIdx == i, Levels.locked(i)
            if on then outline(x, iy, w, 22, Gui.levelHere and C.yellow or C.white)
            elseif over then box(x, iy, w, 22, C.line) end
            text(x + 10, iy + 11, it.values[i], locked and C.dim or (on or over) and C.white or C.text, 15)
            if locked then text(x + w - 10, iy + 11, "costs coins", C.dim, 14, 1)
            elseif over and Levels.list[i].alone then text(x + w - 10, iy + 11, "only alone", C.dim, 14, 1) end
        end
    end

    function draw.Levels()
        Gui.levelHere = stop(step(I.levelIdx, -1), step(I.levelIdx, 1))
        heading(L, TOP, "Heists")
        levelRows(L - 10, TOP + 16, 272, "heists")
        heading(L, TOP + 346, "Tutorials and jobs")
        levelRows(L - 10, TOP + 362, 272, "jobs")

        heading(344, TOP, "Never finished")
        levelRows(334, TOP + 16, 272, "unfinished")
        heading(344, TOP + 346, "Made for pictures")
        levelRows(334, TOP + 362, 272, "photo")

        heading(656, TOP, "Just scenery")
        levelRows(646, TOP + 16, 272, "scenery")
        button(646, TOP + 350, 272, "Load", Levels.load, { main = true, desc = "Everyone in the lobby comes along. Host only" })
        button(646, TOP + 408, 272, "Back to the main menu", Levels.menu)
    end

    function draw.Items()
        list(L - 10, HEAD + 18, 290, 24, I.spawnIdx, 18, 12, 15)
        heading(656, TOP, "How many")
        numbers(656, TOP + 22, 78, 36, 6, 3, I.spawnCountIdx)
        button(656, TOP + 124, 246, "Spawn", spawnSelected, { main = true, hot = "F10", desc = "They land in front of you" })
    end

    function draw.NPCs()
        heading(L, TOP, "Who")
        list(L - 10, TOP + 20, 246, 31, I.npcIdx, 12)

        local x = 304
        heading(x, TOP, "Side")
        list(x - 10, TOP + 20, 262, 31, I.sideIdx, 3)
        heading(x, TOP + 138, "Weapon")
        list(x - 10, TOP + 158, 262, 31, I.npcGunIdx, 4)
        heading(x, TOP + 306, "How many")
        numbers(x - 10, TOP + 324, 50, 32, 3, 5, I.npcCountIdx)
        button(x - 10, TOP + 370, 262, "Spawn", Squad.spawn, { main = true, hot = "F4", desc = "Enemies appear where you look, bodyguards next to you. Host only" })

        x = 612
        heading(x, TOP, "Bodyguards")
        list(x - 10, TOP + 20, 306, 31, I.orderIdx, 3)
        check(x, TOP + 140, 288, I.guardGod)
        button(x - 10, TOP + 168, 306, "Call them over", Squad.callGuards)
        button(x - 10, TOP + 380, 306, "Remove everyone I spawned", Squad.removeAll)
    end

    function draw.Money(pc)
        if os.clock() > (Gui.nextPurse or 0) then
            Gui.nextPurse = os.clock() + 0.5
            pcall(function() Gui.cash, Gui.level = "$" .. commas(pc.Cash), "Level " .. math.floor(pc.Level) end)
        end
        text(L, TOP + 14, Gui.cash or "", C.white, 34)
        text(L + math.floor(measure(Gui.cash or "", 34)) + 22, TOP + 19, Gui.level or "", C.text, 20)

        heading(L, TOP + 76, "Add cash")
        for i, v in ipairs({ 1000, 10000, 50000, 100000, 500000, 1000000, 10000000, 50000000, 100000000, 1000000000 }) do
            button(L + (i - 1) % 5 * 172, TOP + 96 + (i - 1) // 5 * 46, 160, "$" .. commas(v), function() giveCash(v) end)
        end
        heading(L, TOP + 208, "Add XP")
        for i, v in ipairs({ 1000, 5000, 10000, 50000, 100000, 250000, 500000, 1000000, 5000000, 10000000 }) do
            button(L + (i - 1) % 5 * 172, TOP + 228 + (i - 1) // 5 * 46, 160, commas(v) .. " XP", function() giveXP(v + 0.0) end)
        end
        check(L, TOP + 348, 400, I.share)
    end

    function draw.Settings()
        heading(L, TOP, "This menu")
        swatches(L, TOP + 38, I.accent, 112)
        options(L, TOP + 76, I.background, 112)
        options(L, TOP + 114, I.size, 112)
        options(L, TOP + 152, I.menuKey, 112)
        check(L, TOP + 190, 400, I.showList)
        check(L, TOP + 225, 400, I.autoUpdate)

        heading(R, TOP, "See through walls")
        swatches(R, TOP + 38, I.enemyColor, 136)
        swatches(R, TOP + 76, I.guardColor, 136)
        swatches(R, TOP + 114, I.lootColor, 136)
        options(R, TOP + 152, I.espRange, 136)
        check(R, TOP + 190, 412, I.espBoxes)

        text(W - L, TOP + 279, "Version " .. VERSION .. (Gui.update and ", " .. Gui.update .. " starts next time" or ""), C.dim, 15, 1)
        button(L, TOP + 262, 190, "Back to normal", function()
            for k, v in pairs(Cfg.defaults) do if k ~= "fpsIdx" and k ~= "autoUpdate" and k ~= "tellMenu" and k ~= "seeMenus" then Cfg[k] = v end end
            Cfg.save(); Cfg.paintEsp(); Gui.restyle()
        end, { desc = "Puts the colors and sizes on this page back how they were" })
        button(L + 206, TOP + 262, 194, "All cheats off", Mods.panic, { hot = "Pause", desc = "The Pause key does this at any time, without a trace on screen" })
    end

    local function drawAll(pc)
        nb, nt, hot, nav, hint = 0, 0, {}, {}, nil
        local h = HEIGHT[PAGES[Gui.page]]
        if PAGES[Gui.page] ~= "Friends" then Gui.friendRows = nil end
        if Gui.parts.h ~= h then
            Gui.parts.slot:SetSize({ X = W + 0.0, Y = h + 0.0 })
            Gui.parts.catchSlot:SetSize({ X = W + 0.0, Y = h + 0.0 })
            Gui.parts.h = h
        end
        box(0, 0, W, HEAD, C.head)
        local x = 18
        for i, name in ipairs(PAGES) do
            local w = math.floor(measure(name, 20) + 24)
            local over = area(x, 10, w, 36, function() Gui.page, Gui.focus = i, 1 end)
            if i == Gui.page then outline(x, 10, w, 36, C.white, 2) end
            text(x + w / 2, 28, name, (i == Gui.page or over) and C.white or C.text, 20, 0.5)
            x = x + w + 2
        end
        local over = area(W - 50, 10, 36, 36, function() Gui.want = false end)
        text(W - 32, 28, "X", over and C.white or C.text, 20, 0.5)

        draw[PAGES[Gui.page]](pc)

        -- bottom line: what just happened, or what you're pointing at
        local said = toast and os.clock() < toastUntil
        if said or hint then text(L, h - 24, said and toast or hint, said and C.white or C.text, 15) end

        local P = Gui.parts
        for k = nb + 1, #P.boxes do show(P.boxes[k], false) end
        for k = nt + 1, #P.texts do show(P.texts[k], false) end
    end

    ---------------------------------------------------------------- a friend's open window
    -- Floats in front of them: a picture of the window with the names of what's on that tab.
    -- It doesn't say what they have switched on, because that isn't sent.
    do
        local FW, FH, WIDE = W, 400, 130.0 -- size of the picture, and how wide it is in the world (cm)
        local ON_TAB = {
            Player = { "god", "autoRevive", "noFall", "third", "zoom", "fovIdx", "noclip", "multijump", "easy", "reach", "speedIdx", "jumpIdx" },
            Guns = { "ammo", "norecoil", "rapid", "onehit", "reload", "bulletsIdx", "boom", "aim", "magic" },
            Stealth = { "esp", "friendEsp", "lootEsp", "thingEsp", "ghost", "staff", "lasers", "freeze" },
            Heist = { "lockpick", "drill", "hack", "lootIdx", "noAlarm", "noPolice", "timeIdx" },
            Friends = { "friendGod", "friendUp", "friendAmmo", "tellMenu", "seeMenus" },
            Fun = { "push", "grab", "slowAim", "gravIdx", "sizeIdx", "party" },
            Settings = { "accent", "background", "size", "menuKey", "showList", "enemyColor", "guardColor", "lootColor", "espRange", "espBoxes" },
        }
        local function linesOf(tab)
            local l = {}
            if ON_TAB[tab] then for _, k in ipairs(ON_TAB[tab]) do l[#l + 1] = I[k].label end
            elseif tab == "Money" then l = { "Add cash", "Add XP", I.share.label }
            else
                local from = tab == "Levels" and I.levelIdx or tab == "Items" and I.spawnIdx or I.npcIdx
                for i = 1, math.min(12, #from.values) do l[i] = shortName(from.values[i]) end
            end
            return l
        end

        function Gui.buildFloats(tree, canvas, construct, styleText)
            Gui.floats = nil
            local pool = {}
            for n = 1, 3 do -- a lobby has four players
                local panel = construct("/Script/UMG.Border", tree, "OARFloat")
                panel:SetBrushColor(rgb(0.0, 0.0, 0.0, 0.80))
                panel:SetPadding({ Left = 0.0, Top = 0.0, Right = 0.0, Bottom = 0.0 })
                panel:SetVisibility(1)
                panel:SetRenderTransformPivot({ X = 0.0, Y = 0.0 })
                local slot = canvas:AddChildToCanvas(panel)
                slot:SetAutoSize(false)
                slot:SetSize({ X = FW + 0.0, Y = FH + 0.0 })
                local inner = construct("/Script/UMG.CanvasPanel", tree, "OARFloatIn")
                panel:SetContent(inner)
                inner:SetVisibility(3)
                local f = { panel = panel, slot = slot, vis = false, tabs = {}, lines = {} }
                local function bar(x, y, w, h, color)
                    local b = construct("/Script/UMG.Border", tree, "OARFloatBox")
                    b:SetBrushColor(color)
                    local s = inner:AddChildToCanvas(b)
                    s:SetAutoSize(false)
                    s:SetPosition({ X = x + 0.0, Y = y + 0.0 })
                    s:SetSize({ X = w + 0.0, Y = h + 0.0 })
                    b:SetVisibility(3)
                    return s
                end
                local function label(x, cy, size, align, str, color)
                    local t = construct("/Script/UMG.TextBlock", tree, "OARFloatText")
                    styleText(t, size, true)
                    local s = inner:AddChildToCanvas(t)
                    s:SetAutoSize(true)
                    s:SetAlignment({ X = align + 0.0, Y = 0.0 })
                    s:SetPosition({ X = x + 0.0, Y = math.floor(cy - size * 0.8 + 0.5) + 0.0 })
                    t:SetText(FText(str))
                    t:SetColorAndOpacity({ SpecifiedColor = color, ColorUseRule = 0 })
                    t:SetVisibility(3)
                    return t
                end
                bar(0, 0, FW, HEAD, C.head)
                f.mark = bar(18, 43, 60, 3, C.white) -- under the open tab
                local x = 18
                for i, name in ipairs(PAGES) do
                    local w = math.floor(measure(name, 20) + 24)
                    f.tabs[i] = { t = label(x + w / 2, 28, 20, 0.5, name, C.text), x = x, w = w }
                    x = x + w + 2
                end
                f.who = label(L, HEAD + 36, 26, 0, "", C.white)
                for i = 1, 12 do f.lines[i] = label(i <= 6 and L or R, HEAD + 84 + (i - 1) % 6 * 42, 22, 0, "", C.text) end
                pool[n] = f
            end
            Gui.floats = pool
        end

        local function fill(f, name, tab)
            if f.name ~= name then f.who:SetText(FText(name)); f.name = name end
            if f.tab == tab then return end
            if f.tab then f.tabs[f.tab].t:SetColorAndOpacity({ SpecifiedColor = C.text, ColorUseRule = 0 }) end
            f.tabs[tab].t:SetColorAndOpacity({ SpecifiedColor = C.white, ColorUseRule = 0 })
            f.mark:SetPosition({ X = f.tabs[tab].x + 0.0, Y = 43.0 })
            f.mark:SetSize({ X = f.tabs[tab].w + 0.0, Y = 3.0 })
            local l = linesOf(PAGES[tab])
            for i, t in ipairs(f.lines) do t:SetText(FText(l[i] or "")) end
            f.tab = tab
        end

        function Gui.drawFloats(pc)
            if not Gui.floats then return end
            local cam = #Mods.floats > 0 and pc.PlayerCameraManager
            local side = cam and math.rad(cam:GetCameraRotation().Yaw + 90)
            for i, f in ipairs(Gui.floats) do
                local who, there = Mods.floats[i], false
                if who and PAGES[who.tab] and ok(who.o) then
                    local at, yaw = who.o:K2_GetActorLocation(), math.rad(who.o:K2_GetActorRotation().Yaw)
                    at = { X = at.X + math.cos(yaw) * 70, Y = at.Y + math.sin(yaw) * 70, Z = at.Z + 45 }
                    local x, y = project(pc, at)
                    -- how big 5 metres are there, across the view (the game rounds to whole pixels)
                    local x2 = x and project(pc, { X = at.X + math.cos(side) * 500, Y = at.Y + math.sin(side) * 500, Z = at.Z })
                    local k = x2 and math.min(math.abs(x2 - x) / 500 * WIDE / FW, 0.6) or 0 -- never so big that it's in your way
                    if k > 0.03 then
                        there = true
                        fill(f, who.name, who.tab)
                        if f.k ~= k then f.panel:SetRenderScale({ X = k, Y = k }); f.k = k end
                        f.slot:SetPosition({ X = x - FW * k / 2, Y = y - FH * k / 2 })
                    end
                end
                if f.vis ~= there then f.panel:SetVisibility(there and 3 or 1); f.vis = there end
            end
        end
    end

    function Gui.key(dx, dy) -- arrow keys
        if not UI.open or not nav or #nav == 0 then return end
        if not Gui.kbd then Gui.kbd = true; Gui.focus = math.min(Gui.focus or 1, #nav); if dy ~= 0 then return end end
        if dy ~= 0 then
            Gui.focus = Gui.focus + dy
            if Gui.focus < 1 or Gui.focus > #nav then
                Gui.page = (Gui.page - 1 + dy) % #PAGES + 1
                Gui.focus = dy > 0 and 1 or 999 -- 999: the last thing on that page, settled when it's drawn
            end
        else
            local n = nav[Gui.focus]
            if n then (dx < 0 and n.prev or n.next)() end
        end
    end

    ---------------------------------------------------------------- mouse
    local function lib(name, path)
        if not ok(Gui[name]) then Gui[name] = StaticFindObject(path) end
        return Gui[name]
    end
    local function layout() return lib("wll", "/Script/UMG.Default__WidgetLayoutLibrary") end
    local function wbl() return lib("wbl", "/Script/UMG.Default__WidgetBlueprintLibrary") end

    local function screenSize(pc)
        local sw, sh = 1920, 1080
        pcall(function()
            local v, k = layout():GetViewportSize(pc), layout():GetViewportScale(pc)
            if v.X > 100 and k > 0 then sw, sh = v.X / k, v.Y / k end
        end)
        return sw, sh
    end

    local function place(pc, x, y)
        local sw, sh = screenSize(pc)
        x = math.floor(math.max(160 - W * Gui.scale, math.min(x, sw - 160)))
        y = math.floor(math.max(0, math.min(y, sh - HEAD * Gui.scale)))
        if Gui.x ~= x or Gui.y ~= y or Gui.parts.placed ~= true then
            Gui.x, Gui.y, Gui.parts.placed = x, y, true
            Gui.parts.slot:SetPosition({ X = x + 0.0, Y = y + 0.0 })
        end
    end

    local function click(a)
        Gui.kbd = false
        try(a.fn)
    end

    local function handleMouse(pc)
        local good, m = pcall(function() return layout():GetMousePositionOnViewport(pc) end)
        local x, y
        if good and m then pcall(function() x, y = m.X, m.Y end) end
        if type(x) ~= "number" then
            if not Gui.mouseWarned then Gui.mouseWarned = true; log("mouse position unavailable, use the arrow keys: " .. tostring(m)) end
            return
        end
        local k = Gui.scale -- mx, my: where the mouse is inside the window, at normal size
        mx, my = (x - Gui.x) / k, (y - Gui.y) / k
        local down = Gui.parts.catch:IsPressed() == true
        if down and not Gui.down then
            local target
            for _, a in ipairs(hot or {}) do
                if mx >= a.x and mx < a.x + a.w and my >= a.y and my < a.y + a.h then target = a end
            end
            if target then
                click(target)
            elseif my >= 0 and my < HEAD then
                Gui.drag = { dx = x - Gui.x, dy = y - Gui.y }
            end
        elseif down and Gui.drag then
            place(pc, x - Gui.drag.dx, y - Gui.drag.dy)
            mx, my = (x - Gui.x) / k, (y - Gui.y) / k
        end
        if not down then Gui.drag = nil end
        Gui.down = down
    end

    ---------------------------------------------------------------- cursor + freezing the player
    -- screens where the game itself needs the cursor: never take it away there
    local GAME_SCREENS = { "PauseMenu_C", "WinUI_C", "GameOverUI_C" }
    local function gameNeedsCursor()
        for _, s in ipairs(findAll(GAME_SCREENS)) do
            local good, v = pcall(function() return s:IsInViewport() end)
            if good and v then return true end
        end
        return false
    end

    local function takeCursor(pc)
        if pc.bShowMouseCursor then return end -- already there (main menu, pause menu...): leave it alone
        pc.bShowMouseCursor = true
        wbl():SetInputMode_GameAndUIEx(pc, nil, 0, false)
        Gui.took = addr(pc)
    end

    local function freeze(pc)
        local p = getPlayer(pc)
        if not p or Gui.frozen == addr(p) then return end
        if p["LeftMouseDown?"] then pcall(function() p:SetLeftMouse(false) end) end -- don't keep firing
        p:DisableInput(pc)
        Gui.frozen = addr(p)
    end

    local function open(pc)
        UI.open, Gui.kbd, Gui.focus, Gui.down, Gui.drag = true, false, 1, true, nil
        Mods.quiet = nil -- after the Pause key nothing pops up until now
        if not Gui.x then
            local sw, sh = screenSize(pc)
            Gui.x, Gui.y = math.floor((sw - W * Gui.scale) / 2), math.floor((sh - H * Gui.scale) / 2)
        end
    end

    local function close(pc)
        UI.open = false
        local p = getPlayer(pc)
        if p and Gui.frozen == addr(p) then try(function() p:EnableInput(pc) end) end
        if p and Gui.took == addr(pc) and not gameNeedsCursor() then
            try(function()
                pc.bShowMouseCursor = false
                wbl():SetInputMode_GameOnly(pc)
            end)
        end
        Gui.took, Gui.frozen = nil, nil
    end

    -- called every step while the level is running
    function Gui.step(pc)
        if not Gui.parts then return end
        if Gui.want and not UI.open then open(pc) elseif not Gui.want and UI.open then close(pc) end
        local P = Gui.parts
        if P.shown ~= UI.open then P.panel:SetVisibility(UI.open and 4 or 1); P.shown = UI.open end
        if not UI.open then return end
        try(takeCursor, pc)
        try(freeze, pc)
        place(pc, Gui.x, Gui.y)
        handleMouse(pc)
        if not Gui.want then return end
        drawAll(pc)
        if Gui.focus > #nav then Gui.focus = #nav; drawAll(pc) end
    end
end

---------------------------------------------------------------------------
-- In-game UI (UMG widgets built at runtime)
---------------------------------------------------------------------------
local uid = 0

local function uname(base)
    uid = uid + 1
    return FName(base .. "_" .. tostring(math.floor(os.time())) .. "_" .. uid)
end

local function construct(path, outer, name)
    local cls = StaticFindObject(path)
    if not ok(cls) then error("class not found: " .. path) end
    return StaticConstructObject(cls, outer, uname(name))
end

-- the game's own menu font, so this looks like part of the game
local FONT = "/Game/UI/Font/kenyan_coffee_rgUI_Font.kenyan_coffee_rgUI_Font"
function Gui.setFont(t, size)
    pcall(function()
        local font = StaticFindObject(FONT)
        local f = t.Font
        if ok(font) then
            f.FontObject = font
            f.TypefaceFontName = FName("Default")
            f.Size = size
        else
            f.Size = math.floor(size * 0.72) -- the engine's default font is much wider
        end
        t:SetFont(f)
    end)
end

local function styleText(t, size, flat)
    Gui.setFont(t, size)
    if flat then return end -- inside the window; text over the 3D world gets a shadow
    pcall(function()
        t:SetShadowOffset({ X = 1.0, Y = 1.0 })
        t:SetShadowColorAndOpacity({ R = 0.0, G = 0.0, B = 0.0, A = 0.8 })
    end)
end

-- Drop every cached game object WITHOUT touching it. Called on any map change.
local lastPCAddr = nil
local function resetWorldRefs(reason)
    paused = true
    resumeAt = os.clock() + 3.0
    orig = {}
    speedTrack = {}
    appliedTime = 1.0
    bonus, giftedCash, giftedXP, heistEnded = {}, 0, 0, false
    Squad.members, Squad.duels, Squad.fighting, Squad.aimable, Squad.waveWritten = {}, {}, {}, {}, nil
    Revive.forget()
    Levels.forget()
    Boom.forget()
    Mods.forget()
    UI.widget, UI.widgetAddr, UI.status, UI.statusSlot, UI.statusText = nil, nil, nil, nil, nil
    Gui.forget()
    UI.espLabels, UI.espBoxes = nil, nil
    espTargets, espShown = {}, false
    UI.nextBuild = 0
    log("map change (" .. reason .. ") - cheats paused while the level loads")
end

-- Is our widget still a live object? Checked via the live object list so we never
-- dereference a widget that the engine already deleted.
local function widgetAlive()
    if not UI.widgetAddr then return false end
    local list = FindAllOf("UserWidget")
    if list then
        for _, w in ipairs(list) do
            if ok(w) and addr(w) == UI.widgetAddr then return true end
        end
    end
    return false
end

local function buildUI()
    local pc = getPC()
    if not ok(pc) then return false end

    -- owned by the current player controller, so it belongs to the current level
    local w = construct("/Script/UMG.UserWidget", pc, "OARCheatMenu")
    pcall(function() w:SetOwningPlayer(pc) end)
    local tree = construct("/Script/UMG.WidgetTree", w, "OARCheatTree")
    w.WidgetTree = tree
    local canvas = construct("/Script/UMG.CanvasPanel", tree, "OARCanvas")
    tree.RootWidget = canvas
    canvas:SetVisibility(4) -- SelfHitTestInvisible: only the menu window itself catches the mouse

    -- ESP widget pool (drawn under the menu)
    local espLabels, espBoxes = {}, {}
    for i = 1, ESP_BOXES do
        local sides = {}
        for k = 1, 4 do
            local b = construct("/Script/UMG.Border", tree, "OARBox")
            b:SetBrushColor(ESP_COL.enemy)
            local sl = canvas:AddChildToCanvas(b)
            sl:SetAutoSize(false)
            b:SetVisibility(1)
            sides[k] = { widget = b, slot = sl, vis = false }
        end
        espBoxes[i] = sides
    end
    for i = 1, ESP_LABELS do
        local t = construct("/Script/UMG.TextBlock", tree, "OAREsp")
        styleText(t, 14)
        local sl = canvas:AddChildToCanvas(t)
        sl:SetAutoSize(true)
        pcall(function() sl:SetAlignment({ X = 0.5, Y = 1.0 }) end)
        t:SetVisibility(1)
        espLabels[i] = { widget = t, slot = sl, vis = false }
    end

    Gui.buildFloats(tree, canvas, construct, styleText)

    -- status line (top-left, always visible)
    local status = construct("/Script/UMG.TextBlock", tree, "OARStatus")
    styleText(status, 17)
    local ss = canvas:AddChildToCanvas(status)
    ss:SetAutoSize(true)
    UI.statusSlot, UI.statusLow = ss, nil

    status:SetVisibility(3)

    Gui.build(tree, canvas, construct, styleText)

    w:AddToViewport(10000)
    w:SetVisibility(4)

    UI.widget, UI.status = w, status
    UI.widgetAddr, UI.statusText = addr(w), nil
    UI.espLabels, UI.espBoxes = espLabels, espBoxes
    espShown = false
    log("menu widget created")
    return true
end

local function activeList()
    local a = {}
    for _, k in ipairs({ "god", "autoRevive", "ammo", "norecoil", "rapid", "onehit", "reload", "boom", "aim", "magic", "noFall", "easy", "reach", "multijump", "noclip", "esp", "friendEsp", "lootEsp", "thingEsp", "ghost", "staff", "lasers", "noAlarm", "noPolice", "freeze",
                          "lockpick", "drill", "hack", "friendGod", "friendUp", "friendAmmo", "push", "grab", "slowAim", "party" }) do
        if S[k] then a[#a + 1] = I[k].label end
    end
    for _, k in ipairs({ "speedIdx", "jumpIdx", "lootIdx", "timeIdx" }) do
        if I[k].values[S[k]] ~= 1 then a[#a + 1] = I[k].label .. " " .. optionText(I[k], S[k]) end
    end
    return table.concat(a, ",  ")
end

local function refreshUI()
    local alive = widgetAlive()
    if not alive or not UI.widget:IsInViewport() then
        Gui.parts, Gui.floats = nil, nil
        if not alive then UI.widget, UI.widgetAddr = nil, nil end -- forget it, never touch it
        if os.clock() < UI.nextBuild then return end
        UI.nextBuild = os.clock() + 2.0
        local good, err = pcall(buildUI)
        if not good then log("UI build failed: " .. tostring(err)); return end
        if not UI.widget then return end
    end

    -- status line
    if not Gui.update and os.clock() > (Gui.nextUpdateLook or 15) then
        Gui.nextUpdateLook = os.clock() + 10
        Gui.update = Cfg.waitingUpdate()
        if Gui.update then notify("Menu version " .. Gui.update .. " is ready. Restart the game to get it")
        elseif OARCheatMenuBroken and not Gui.toldBroken then
            Gui.toldBroken = true
            notify("Version " .. OARCheatMenuBroken .. " didn't start, so this is the previous one")
        end
    end

    -- heist pay on top of a full purse would tip the game's counter over into minus
    pcall(function() local pc = getPC(); if pc.Cash > 2000000000 then addCash(2000000000 - pc.Cash) end end)

    -- only while the window is closed; the main menu has its own things in that corner
    local st, inHeist = "", getPlayer() ~= nil
    if UI.open then st = ""
    elseif toast and os.clock() < toastUntil then st = toast
    elseif inHeist then st = Cfg.showList and activeList() or ""
    elseif os.clock() - startTime < 30 then st = "Press " .. Cfg.keyNames[Cfg.menuKey] .. " for the cheat menu" end
    if UI.statusLow ~= (not inHeist) then
        UI.statusLow = not inHeist
        UI.statusSlot:SetPosition(inHeist and { X = 16.0, Y = 10.0 } or { X = 420.0, Y = 1036.0 })
    end
    Cfg.itWorks()
    if UI.statusText ~= st then
        UI.status:SetText(FText(st))
        UI.status:SetColorAndOpacity({ SpecifiedColor = { R = 0.8, G = 0.8, B = 0.8, A = 1.0 }, ColorUseRule = 0 })
        UI.statusText = st
    end
end

---------------------------------------------------------------------------
-- Main loop
---------------------------------------------------------------------------
-- Engine tells us right before any map load (heist restart, joining a lobby, leaving...)
local hasMapHook = pcall(RegisterLoadMapPreHook, function()
    if retired() then return end
    resetWorldRefs("LoadMap")
end)
log(hasMapHook and "map-change hook installed" or "map-change hook unavailable, using controller watch only")

-- The game runs uncapped in menus and loading screens, which makes the graphics card
-- draw maximum power for nothing. Re-applied because the game sets its own value on load.
local function applyFpsCap(pc)
    local cap = FPS_CAPS[Cfg.fpsIdx]
    if cap == 0 then
        if not Gui.fpsLimited then return end
        Gui.fpsLimited = nil -- switched off: give back what's set in the game's own settings
        pcall(function() cap = math.floor(pc.SettingsStruct["Maxfps_22_9CA1EF57417717EC97479A998A48F578"]) end)
        if type(cap) ~= "number" or cap < 0 then cap = 0 end
    else
        Gui.fpsLimited = true
    end
    if not ok(KSL) then KSL = StaticFindObject("/Script/Engine.Default__KismetSystemLibrary") end
    KSL:ExecuteConsoleCommand(pc, "t.MaxFPS " .. cap, pc)
end

local tickCount = 0
local function gameTick()
    tickCount = tickCount + 1

    -- Backup map-change detection: the local controller object changed or vanished
    local pc = getPC()
    local pcAddr = pc and addr(pc) or nil
    if pcAddr ~= lastPCAddr then
        if lastPCAddr ~= nil or pcAddr == nil then resetWorldRefs("controller changed") end
        lastPCAddr = pcAddr
    end

    if pc and tickCount % 60 == 1 then pcall(applyFpsCap, pc) end

    if paused then
        if not pc then
            resumeAt = os.clock() + 2.0  -- still loading: keep waiting
        elseif os.clock() >= resumeAt then
            paused = false
            log("level ready - cheats active")
            if Mods.panicLater then Mods.panicLater = nil; try(Mods.panic) end
            try(Levels.arrived, pc)
        end
        return
    end

    local p = getPlayer(pc)
    if p then
        try(tickPlayer, p, pc)
        try(Revive.step, p, pc)
        try(Boom.step, p, pc)
        try(Mods.player, p, pc)
        try(Mods.lobby, p)
        try(drawEsp, p, pc)
        try(Squad.tick, p)
    end
    if not p then
        local body = Mods.body(pc)
        if body then try(Mods.lobby, body) end
    end
    local speed = TIMES[S.timeIdx] * Mods.timeFactor(p)
    if speed ~= appliedTime then
        if not ok(GS) then GS = StaticFindObject("/Script/Engine.Default__GameplayStatics") end
        if pcall(function() GS:SetGlobalTimeDilation(pc, speed) end) then appliedTime = speed end
    end
    Levels.stuck()
    if tickCount % 15 == 0 then
        try(Levels.step, pc)
        try(tickWorld)
        try(Mods.world)
        pcall(ensureHooks)
    end
    if tickCount % 10 == 0 then try(Mods.lookAround, pc) end
    try(Gui.drawFloats, pc)
    if tickCount % 3 == 0 then try(refreshUI) end
    try(Gui.step, pc)
end

-- IMPORTANT: never use LoopAsync here. It runs Lua on a background thread while the
-- game thread runs Lua from this same mod, which corrupts the Lua engine and crashes.
LoopInGameThreadWithDelay(33, function() if not retired() then try(gameTick) end end)

---------------------------------------------------------------------------
-- Key binds
---------------------------------------------------------------------------
local keyThreadWarned = false
local function toggleMenu() Gui.want = not Gui.want end -- applied by the next step

local function bind(key, fn, always)
    if key == nil then return end
    local function run()
        if retired() or (paused and not always) then return end -- ignore cheat keys while a level loads
        try(fn)
    end
    RegisterKeyBind(key, function()
        if IsInGameThread == nil or IsInGameThread() then return run() end
        if not keyThreadWarned then keyThreadWarned = true; log("note: key binds arrive off the game thread, handing them over") end
        ExecuteInGameThread(run)
    end)
end

for i, key in pairs(Cfg.keys) do -- all of them listen, only the one picked in Settings does anything
    bind(key, function() if i == Cfg.menuKey then toggleMenu() end end, true)
end
bind(KEY_UP,    function() Gui.key(0, -1) end)
bind(KEY_DOWN,  function() Gui.key(0, 1) end)
bind(KEY_LEFT,  function() Gui.key(-1, 0) end)
bind(KEY_RIGHT, function() Gui.key(1, 0) end)

local function quick(key) return function() flip(I[key]) end end
bind(Key.F5, quick("god"))
bind(Key.F6, quick("ammo"))
bind(Key.F7, quick("lockpick"))
bind(Key.F8, quick("ghost"))
bind(Key.F9, quick("noclip"))
bind(Key.F10, spawnSelected)
bind(Key.F1, healSelf)
bind(Key.PAUSE, Mods.panic, true)
bind(Key.F2, quick("esp"))
bind(Key.F3, teleportCrosshair)
bind(Key.F4, Squad.spawn)

log("loaded - press " .. Cfg.keyNames[Cfg.menuKey] .. " in game")
