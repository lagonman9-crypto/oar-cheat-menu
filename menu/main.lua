-- Loader for the One-armed robber cheat menu (UE4SS). The menu itself is in menu.lua.
--
-- This file stays small on purpose: it starts the updater no matter what, so even if a
-- bad version of the menu ever gets out, the next update can still repair it.

local here = debug.getinfo(1, "S").source:match("^@?(.*[/\\])") or ""
local function log(msg) print("[OARCheatMenu] " .. tostring(msg) .. "\n") end

local good, err = pcall(dofile, here .. "menu.lua")
if not good then
    log("menu.lua didn't start: " .. tostring(err))
    OARCheatMenuRun = (OARCheatMenuRun or 0) + 1 -- switches off whatever it had already started
    pcall(function()
        for line in io.lines(here .. "menu.lua") do
            OARCheatMenuBroken = line:match('^local VERSION = "([%d.]+)"')
            if OARCheatMenuBroken then break end
        end
    end)
    local f = io.open(here .. "menu.previous.lua", "r")
    if f then
        f:close()
        good, err = pcall(dofile, here .. "menu.previous.lua")
        log(good and "running the previous version instead" or "the previous version didn't start either: " .. tostring(err))
    end
end

-- Updater.exe (one folder up) looks for a newer menu.lua on GitHub and puts it in place for
-- the next start. It has no window, and does nothing if updates are off in Settings.
-- Windows paths need to look like a web address for the game to open them: file:///C:/...
pcall(function()
    local folder = here:gsub("\\", "/"):match("^(.*/)[^/]+/$")
    local exe = folder and io.open(folder .. "Updater.exe", "rb")
    if not exe then return log("no updater here, so no automatic updates") end
    exe:close()
    ExecuteInGameThreadWithDelay(8000, function() -- let the game finish starting first
        local lib = StaticFindObject("/Script/Engine.Default__KismetSystemLibrary")
        if lib and lib:IsValid() then lib:LaunchURL("file:///" .. (folder .. "Updater.exe"):gsub("%%", "%%25"):gsub("#", "%%23"):gsub(" ", "%%20")) end
    end)
end)
