-- FAKE DISK: tests never touch the real settings file
DISK = DISK or {}
io.open = function(path, mode) local n = path:match("[^/\\]+$")
  if mode == "r" then if not DISK[n] then return nil end local t = DISK[n]; return { lines = function() return t:gmatch("[^\n]+") end, close = function() end } end
  local buf = {}; return { write = function(_, ...) for _, v in ipairs({ ... }) do buf[#buf + 1] = v end end, close = function() DISK[n] = table.concat(buf) end } end
-- fake game: just enough of UE4SS + One-armed robber to run the real script
local rt=type; local isMock={}; function type(o) if isMock[o] then return "userdata" end return rt(o) end
local nextA, world, LOG, cmds = 1000, {}, {}, {}
function print(s) LOG[#LOG+1]=s:gsub("\n","") end
local clock=0; os.clock=function() return clock end
local function fname(s) return {ToString=function() return s end} end
FName=function(s) return s end; FText=function(s) return s end
byClass={}
local function obj(cls,props,methods)
  nextA=nextA+8; local a=nextA; local o=props or {}; local m=methods or {}
  m.IsValid=m.IsValid or function(s) return not rawget(s,"_dead") end
  m.GetAddress=function() return a end
  m.GetClass=function() return obj2 and obj2(cls) end
  m.GetFullName=m.GetFullName or function() return cls.." /Game/X."..cls end
  isMock[o]=true; o._cls=cls
  setmetatable(o,{__index=function(t,k) if m[k] then return m[k] end
     if rt(k)=="string" and k:match("^[A-Z]") and not k:match("%?") then return nil end end})
  if not rawget(o,"_dead") then world[#world+1]=o; local l=byClass[cls] or {}; byClass[cls]=l; l[#l+1]=o end; return o end
function obj2(cls) local c={}; isMock[c]=true; return setmetatable(c,{__index={GetFName=function() return fname(cls) end,IsValid=function() return true end,GetAddress=function() return cls end,
  GetFullName=function() return "BlueprintGeneratedClass /Game/"..cls.."."..cls end,GetCDO=function() return nil end}}) end
function FindAllOf(c) local r={} for _,o in ipairs(byClass[c] or {}) do if not rawget(o,"_dead") then r[#r+1]=o end end return #r>0 and r or nil end
function FindFirstOf(c) local r=FindAllOf(c); return r and r[1] or obj("none",{_dead=true}) end
local W=setmetatable({},{__index=function(_,k) return function(...) return nil end end})
MOUSE,DOWN={X=5,Y=5},false
modes={}
local function widget(c) local o; o=obj(c,{Font={Size=24},visv=0},{
  AddChildToCanvas=function(s,ch) local sl=obj("slot",{child=ch,parent=s,px=0,py=0},{SetAutoSize=W.x,SetAlignment=function(t,v) t.ax=v.X end,
     SetPosition=function(t,v) assert(math.type(v.X)=="float" and math.type(v.Y)=="float","whole number position"); t.px,t.py=v.X,v.Y end,SetSize=function(t,v) assert(v.X>=0 and v.Y>=0); t.sx,t.sy=v.X,v.Y end}); ch.slot=sl; return sl end,
  IsInViewport=function() return true end,AddToViewport=W.x,SetVisibility=function(s,v) s.visv=v end,SetText=function(s,t) rawset(s,"text",t) end,
  SetColorAndOpacity=W.x,SetBrushColor=function(s,v) s.brush=v end,SetPadding=W.x,SetContent=function(s,ch) ch.panel=s end,SetFont=W.x,SetShadowOffset=W.x,SetShadowColorAndOpacity=W.x,SetOwningPlayer=W.x,
  SetBackgroundColor=W.x,SetRenderTransformPivot=W.x,SetRenderScale=function(s,v) s.scale=v.X end,SetRenderOpacity=W.x,IsPressed=function() return DOWN and PRESSED_ON_MENU end}); return o end
_G.widget=widget; local widgetF=widget
function StaticConstructObject(cls) return widgetF(cls.n) end
truckItems={}
local GSm=obj("GS",{}, {BeginDeferredActorSpawnFromClass=function(_,_,cls,tr) local a=obj("Money_base_C",{Value=1000,EXP=1,StaticMeshComponent=obj("smc",{}, {SetSimulatePhysics=W.x})},{GetAttachParentActor=function() return nil end}); return a end,
  FinishSpawningActor=function(_,a) a.Value=math.floor(a.Value*1.01); truckItems[#truckItems+1]=a; truck.TotalTake=truck.TotalTake+a.Value end, SetGlobalTimeDilation=W.x, GetGameState=function() return GSTATE end})
local KSLm=obj("KSL",{}, {ExecuteConsoleCommand=function(_,_,c) cmds[#cmds+1]=c end})
local WLLm=obj("WLL",{}, {GetMousePositionOnViewport=function() return {X=MOUSE.X,Y=MOUSE.Y} end,GetViewportSize=function() return {X=1920.0,Y=1080.0} end,GetViewportScale=function() return 1.0 end,ProjectWorldLocationToWidgetPosition=function() return false end})
local WBLm=obj("WBL",{}, {SetInputMode_GameAndUIEx=function(_,pc) modes[#modes+1]="ui" end,SetInputMode_GameOnly=function(_,pc) modes[#modes+1]="game" end})
function StaticFindObject(p) if p:find("WidgetLayoutLibrary") then return WLLm elseif p:find("WidgetBlueprintLibrary") then return WBLm elseif p:find("GameplayStatics") then return GSm elseif p:find("KismetSystem") then return KSLm
  elseif p:find("/Script/UMG") then local o=obj("cls",{n=p:match("%.(.+)$")}); return o
  elseif p:find("Money_base") then return obj("cls") end; return obj("none",{_dead=true}) end
function LoadAsset() end
hooks={}; function RegisterHook() end; function RegisterLoadMapPreHook(f) preMap=f end
keys={}; Key=setmetatable({},{__index=function(_,k) return k end}); function RegisterKeyBind(k,f) keys[k]=f end
function IsInGameThread() return true end; function ExecuteInGameThread(f) f() end
function LoopAsync() error("LoopAsync must not be used") end
function LoopInGameThreadWithDelay(ms,f) tick=f end
local function run(sec) for _=1,math.ceil(sec/0.033) do clock=clock+0.033; tick() end end
function run1() clock=clock+0.033; tick() end
local function grep(p) for i=#LOG,1,-1 do if LOG[i]:find(p,1,true) then return LOG[i] end end end
dofile(SCRIPT)

math.randomseed(7)
HOST=true
local function at(x,y) return {X=x,Y=y,Z=0} end
local function player(x) return obj("PlayerCharacter_C",{CapsuleComponent=obj("cap",{}, {IgnoreActorWhenMoving=function(t,a,v) t.ignores=t.ignores or {}; t.ignores[a]=v end}),Health=100,MaxHealth=100,ReserveAmmo={},loc=at(x,0),["Downed?"]=false},{HasAuthority=function() return HOST end,K2_GetActorLocation=function(s) return s.loc end,DisableInput=function(s) s.frozen=true end,EnableInput=function(s) s.frozen=false end}) end
meP=player(0); friendP=player(1000)
me=obj("RobberController_C",{Cash=1,Level=1,Pawn=meP,PlayerState=obj("ps"),PlayerCameraManager=obj("cam",{}, {GetCameraLocation=function() return at(0,0) end})},{IsLocalController=function() return true end,HasAuthority=function() return HOST end,GetControlRotation=function() return {Yaw=0} end})
f1=obj("RobberController_C",{Pawn=friendP,PlayerState=obj("ps")},{IsLocalController=function() return false end,HasAuthority=function() return HOST end})
truck=obj("RobberTruck_C",{TotalTake=0,MoneyOverlapper=obj("box")})
waves=obj("PoliceWaveSpawner_C",{MaxPoliceAmount=10})
walls={}  -- [npc]=true: nobody can see it
stats={settarget=0,shots=0}
local HP={NPC_Police_Juggernaut_C=2500,NPC_Police_Swat_C=125}
function npc(cls,loc)
  local o; o=obj(cls,{Health=HP[cls] or 100,loc=loc,HitChance=0.5,["Dead?"]=false,["Sensing?"]=false,["HeadStunned?"]=false,["BodyStunned?"]=false,["Armed?"]=false,["Alert?"]=false,DroppedAmmo=10,
    Head=obj("arrow",{ComponentTags={}}),Arrow1=obj("arrow",{ComponentTags={}}),PoliceGun=obj("PoliceGun_m4_C"),CharacterMovement=obj("cmc",{MaxWalkSpeed=400}),
    CapsuleComponent=obj("cap",{}, {SetCollisionResponseToChannel=function(t,c,r) t["ch"..c]=r end,IgnoreActorWhenMoving=function(t,a,v) t.ignores=t.ignores or {}; t.ignores[a]=v end}),Mesh=obj("mesh",{}, {SetCollisionResponseToChannel=function(t,c,r) t["ch"..c]=r end}),Sphere=obj("sph",{}, {SetGenerateOverlapEvents=function(s,v) s.off=not v end,SetCollisionEnabled=W.x}),
    PawnSensing=obj("ps",{}, {SetSensingUpdatesEnabled=W.x,K2_DestroyComponent=function(s) s._dead=true end}),
    Controller=obj("ai",{}, {K2_SetFocus=function(s,t) s.focus=t end,LineOfSightTo=function(s,t) return not walls[t] end})},
   {K2_GetActorLocation=function(s) return s.loc end,
    SetTarget=function(s,t) stats.settarget=stats.settarget+1; if t==nil then t=meP end; rawset(s,"TargetPlayer",t) end,
    MoveNearTarget=function(s) s.moves=(s.moves or 0)+1 end, Shoot=function(s) s.shots=(s.shots or 0)+1; local tags=s.TargetPlayer.Head and s.TargetPlayer.Head.ComponentTags or {"Head"}; assert(tags[1]=="Head","target not aimable") end,
    AlertGuardSelf=function(s) s["Alert?"]=true end, K2_TeleportTo=function(s,l) s.loc=l; s.teleported=true; return true end,K2_DestroyActor=function(s) s._dead=true end,
    TakeDamage=function(s,d,by) assert(math.type(d)=="integer","damage must be whole"); s.Health=s.Health-d; s.lastBy=by; if s.Health<=0 then s["Dead?"]=true end end})
  return o end
local oldFind=StaticFindObject
local nav=obj("nav",{}, {K2_GetRandomReachablePointInRadius=function(_,_,l,out) out.X,out.Y,out.Z=l.X+50,l.Y+50,l.Z return true end})
local push=obj("push",{}, {MarkPropertyDirtyFromRepIndex=W.x})
function StaticFindObject(p) if p:find("ShopItem_Map_") then return obj("cls",{path=p}) elseif p:find("/Game/BP/NPC/") then return obj("cls",{npc=p:match("%.(.+)$"),path=p}) elseif p:find("NavigationSystem") then return nav elseif p:find("NetPush") then return push
  elseif p:find("KismetMath") then return obj("KML",{}, {GetForwardVector=function() return {X=1,Y=0,Z=0} end,GetRightVector=function() return {X=0,Y=1,Z=0} end}) end; return oldFind(p) end
spawned={}
local g=StaticFindObject("GameplayStatics"); getmetatable(g).__index=(function(old) return function(t,k)
  if k=="BeginDeferredActorSpawnFromClass" then return function(_,_,cls,tr) return npc(cls.npc,tr.Translation) end end
  if k=="FinishSpawningActor" then return function(_,a) spawned[#spawned+1]=a; a:SetTarget(nil) end end
  return old(t,k) end end)(getmetatable(g).__index)
-- a player that can go down, get up and change guns the way the game does it
local function alive(p)
  p["Downed?"], p["SwitchingGun?"], p.EquippedSlot, p.calls = false, false, 0, {}
  local old = getmetatable(p).__index
  local m = { ReviveClient = function(s) s.calls[#s.calls + 1] = "revive"; s["Downed?"] = false; s.Health = s.MaxHealth end,
    GiveImmunityLevel = function(s, t) s.calls[#s.calls + 1] = "immune" .. t end, ForceNetUpdate = function(s) s.calls[#s.calls + 1] = "net" end,
    SwitchGunEvent = function(s, n) assert(not s["SwitchingGun?"], "changed guns too early"); s.calls[#s.calls + 1] = "gun" .. n; s.EquippedSlot = n end,
    K2_SetActorLocation = function(s, l) s.movedTo = l end, SetActorEnableCollision = W.x }
  getmetatable(p).__index = function(t, k) if m[k] then return m[k] end return old(t, k) end
  p.CharacterMovement = obj("cmc", { MaxWalkSpeed = 400, MovementMode = 1, JumpZVelocity = 400 }, { SetMovementMode = function(s, v) s.MovementMode = v end })
end
alive(meP); alive(friendP)
function down(p) p["Downed?"] = true; p.Health = 0; p["SwitchingGun?"] = true; p.handsAt = clock + 0.5 end
local tick0 = tick
function tick() for _, p in ipairs({ meP, friendP }) do if p.handsAt and clock >= p.handsAt then p.handsAt = nil; p["SwitchingGun?"] = false; p.EquippedSlot = 2 end end tick0() end
run(6); assert(grep("level ready"))
function absPos(o) local s=o.slot; local x,y=s.px,s.py; local pan=s.parent.panel; if pan then local k=pan.scale or 1; x,y=x*k+pan.slot.px,y*k+pan.slot.py end return x,y,pan end
function menuPanel() for i=#world,1,-1 do local o=world[i]; if o.slot and rawget(o,"visv")==4 and o._cls=="Border" and not rawget(o,"_dead") then return o end end end
function seen(label,exact,y) local best; for _,o in ipairs(world) do local t=rawget(o,"text"); if t and o.visv==3 and not rawget(o,"_dead") and o.slot and o.slot.parent.panel and o.slot.parent.panel.visv==4 and (exact and t==label or not exact and t:find(label,1,true)) then
   if not y or math.abs(o.slot.py-y)<8 then best=best or o end end end return best end
function clickAt(x,y,hold) MOUSE={X=x,Y=y}; run1(); DOWN,PRESSED_ON_MENU=true,menuPanel()~=nil; for _=1,hold or 2 do run1() end; DOWN=false; run1() end
function clickOn(o,dx) local x,y=absPos(o); if (o.slot.ax or 0)>0 then dx=0 end clickAt(x+(dx or 6),y+6) end
function ensureOpen(v) if (menuPanel()~=nil)~=v then keys.INS(); run1(); run1(); run1() end assert((menuPanel()~=nil)==v,"menu did not "..(v and "open" or "close")) end
TABS={"Player","Guns","Stealth","Heist","Levels","Items","NPCs","Friends","Fun","Money","Settings"}
function ensurePage(t) ensureOpen(true); clickOn((assert(seen(t,true),"tab missing "..t))); run1() end
-- click something by its exact text on a page; with a row label, the option standing next to that label
function pickOn(page,label,opt) ensurePage(page); local o=assert(seen(label,true),page.." has no "..label); if opt then o=assert(seen(opt,true,o.slot.py),label.." has no "..opt) end; clickOn(o); ensureOpen(false) end
function pick(label) ensureOpen(true); for _,t in ipairs(TABS) do clickOn((seen(t,true))); run1(); local o=seen(label,true); if o and o.slot.py>60 then clickOn(o); ensureOpen(false); return end end; error("menu entry not found: "..label) end


local function calls(p) return table.concat(p.calls, " ") end
local function clear() meP.calls, friendP.calls = {}, {} end
-- off: nothing happens. F1 gets you up, with your gun back
down(meP); run(3); assert(meP["Downed?"] and calls(meP) == ""); keys.F1(); assert(not meP["Downed?"]); run(2); assert(calls(meP) == "revive immune3.0 gun0" and meP.EquippedSlot == 0, calls(meP)); assert(grep("Back on your feet"))
clear(); meP.Health = 10; keys.F1(); assert(meP.Health == 100 and calls(meP) == "")
-- automatic, friend standing: waits a moment so the friend sees it, then up once
pick("Get back up by myself"); run(1); clear(); meP.EquippedSlot = 1; run(0.3); down(meP); run(0.3); assert(meP["Downed?"] and calls(meP) == "net", "too early: " .. calls(meP)); run(3)
assert(calls(meP) == "net revive immune3.0 gun1" and meP.EquippedSlot == 1, calls(meP))
-- empty hands stay empty; friends are left alone
meP.EquippedSlot = 2; run(0.5); clear(); down(meP); down(friendP); run(0.2); assert(not meP["Downed?"], "everyone down: no time to lose"); run(3); assert(calls(meP) == "net revive immune3.0" and friendP["Downed?"] and calls(friendP) == "", calls(meP))
-- alone, and the game over screen came up just before
friendP._dead, f1._dead = true, true; meP.EquippedSlot = 0; run(1); clear(); local over; over = obj("GameOverUI_C", {}, { IsInViewport = function(s) return not s.gone end, RemoveFromParent = function(s) s.gone = true end })
me.bShowMouseCursor = true; modes = {}; down(meP); run(0.1); assert(over.gone and me.bShowMouseCursor == false and modes[#modes] == "game", "stuck on game over"); over._dead = true; run(2)
-- same, but with the window open: the mouse goes back to the game when it closes
pick("Get back up by myself"); run(1); over = obj("GameOverUI_C", {}, { IsInViewport = function(s) return not s.gone end, RemoveFromParent = function(s) s.gone = true end })
down(meP); me.bShowMouseCursor = true; run(1); ensureOpen(true); modes = {}; keys.F1(); run(2); assert(over.gone and not meP["Downed?"]); ensureOpen(false); run(1); assert(me.bShowMouseCursor == false and modes[#modes] == "game", "mouse stuck"); over._dead = true
-- the game won't show its game over screen a second time: say what to do, once per fall
local function told() local c = 0; for _, l in ipairs(LOG) do if l:find("Press F1 to get back up", 1, true) then c = c + 1 end end return c end
local t0 = told(); down(meP); run(3); assert(told() == t0 + 1 and meP["Downed?"], "told " .. told() - t0); keys.F1(); run(2); assert(not meP["Downed?"])
-- a gun or item you grabbed right after getting up is yours to keep
meP.EquippedSlot = 0; run(1); clear(); down(meP); run(2); keys.F1(); meP.EquippedSlot = 1; run(2); assert(calls(meP) == "revive immune3.0" and meP.EquippedSlot == 1, calls(meP))
meP.EquippedSlot = 0; run(1); clear(); down(meP); run(2); keys.F1(); meP.HoldingActor = obj("bag"); run(2); assert(calls(meP) == "revive immune3.0", calls(meP)); meP.HoldingActor = nil
pick("Get back up by myself"); run(1)
-- joined someone else: hands off
HOST = false; clear(); down(meP); run(3); assert(meP["Downed?"] and calls(meP) == ""); keys.F1(); assert(meP["Downed?"] and grep("a friend has to pick you up")); HOST = true; run(2); assert(not meP["Downed?"])
pick("Get back up by myself"); run(2)

-- LEVELS: every map really exists (the list below is from the game's files) and nobody gets near the trap map
local n = 0; ensurePage("Levels"); for _, t in ipairs({ "Jewellery Store", "Data Center", "Tutorial, quiet", "News station", "TikTok set", "Rooftop bar" }) do assert(seen(t, true), t) end
for _, o in ipairs(world) do local t = rawget(o, "text"); if t == "costs coins" and o.visv == 3 and not rawget(o, "_dead") then n = n + 1 end end; assert(n == 6, "locked maps: " .. n); ensureOpen(false)
local function travels() local r = {}; for _, c in ipairs(cmds) do if c:find("servertravel") then r[#r + 1] = c end end return r end
local function load(name) pickOn("Levels", name); pickOn("Levels", "Load"); run(1.5) end
gi = obj("RobberGI_C", {ConnectedPlayers=4}, {SetLobbyType=function(s,t,j) lobbyType=t; lobbyAt=clock end})
load("Harbour"); assert(#travels() == 0 and grep("Harbour costs Heist Coins"), "loaded a paid map")
HOST = false; load("High-rise"); assert(#travels() == 0 and grep("Only the host can load a level")); HOST = true
-- a heist: the game is told which one, the window closes first, pressing twice doesn't go twice
ensurePage("Levels"); clickOn((seen("Pegasus Museum", true))); clickOn((seen("Load", true))); run(2); assert(not menuPanel()); assert(#travels() == 1 and travels()[1] == "servertravel /Game/Maps/HeistMaps/Museum_night", travels()[1])
assert(gi.SelectedMap and gi.SelectedMap.path == "/Game/Maps/Menu/BP/Shop/Maps/ShopItem_Map_Museum.ShopItem_Map_Museum_C", "game not told which heist"); pickOn("Levels", "Load"); run(2); assert(#travels() == 1 and grep("Wait for the level"))
-- it never loads: after a while you can try again
run(25); assert(grep("If nothing happens, try another level")); load("High-rise"); assert(#travels() == 2 and travels()[2] == "servertravel /Game/Maps/HighRise")
-- arriving: new player, then a scenery level switches flying on, and off again afterwards
local function arrive(inHeist, late) -- on the map we last travelled to
  local l = travels(); HERE = l[#l]:match("servertravel (%S+)")
  preMap(); run1(); for _, o in ipairs(world) do if o._cls == "UserWidget" or o.slot then o._dead = true end end; meP._dead = true; me._dead = true; run1()
  meP = obj("PlayerCharacter_C", { Health = 100, MaxHealth = 100, ReserveAmmo = {}, loc = at(0, 0) }, { HasAuthority = function() return HOST end, K2_GetActorLocation = function(s) return s.loc end, DisableInput = W.x, EnableInput = W.x }); alive(meP)
  me = obj("RobberController_C", { Cash = 1, Level = 1, Pawn = inHeist and not late and meP or nil, PlayerState = obj("ps"), bShowMouseCursor = not inHeist, InventoryResultItems = INV, UnlockedMaps = UNL, PlayerCameraManager = obj("cam", {}, { GetCameraLocation = function() return at(0, 0) end }) }, { IsLocalController = function() return true end, HasAuthority = function() return HOST end, GetControlRotation = function() return { Yaw = 0 } end,
    GetFullName = function() return "RobberController_C " .. HERE .. "." .. HERE:match("[^/]+$") .. ":PersistentLevel.RobberController_C_2" end })
  run(6); if late then me.Pawn = meP; run(1) end
end
arrive(true); assert(meP.CharacterMovement.MovementMode ~= 5 and not meP.movedTo, "flies on a normal map")
load("City"); arrive(true); assert(meP.CharacterMovement.MovementMode == 5 and meP.movedTo and grep("so you can fly"), "can't fly on scenery")
-- the game's own restart of that level: flying again. Also when the player is put in late, or it took very long
arrive(true); assert(meP.CharacterMovement.MovementMode == 5 and meP.movedTo, "fell after a restart")
arrive(true, true); assert(meP.CharacterMovement.MovementMode == 5 and meP.movedTo, "fell after a late start")
load("Casino street"); run(25); arrive(true); assert(meP.CharacterMovement.MovementMode == 5 and meP.movedTo, "fell after a slow load")
-- with a friend here: not the ones without a floor, and not the tutorial that throws friends out
friendP._dead, f1._dead = nil, nil; local k = #travels(); for _, n in ipairs({ "City", "Office", "Underground site", "Tutorial, quiet" }) do load(n); assert(#travels() == k and grep(n .. " doesn't work with friends"), n) end
load("Construction site"); assert(#travels() == k + 1 and gi.ConnectedPlayers == 2, "players: " .. tostring(gi.ConnectedPlayers)); friendP._dead, f1._dead = true, true; arrive(true)
assert(lobbyType == nil, "only the main menu closes the lobby")
load("Test map"); assert(gi.ConnectedPlayers == 1); arrive(true); assert(meP.CharacterMovement.MovementMode ~= 5, "still flying on the next map")
-- somebody else's restart is not our arrival
arrive(true); assert(not meP.movedTo)
-- main menu: your own coin maps open up, and stay open afterwards; odd data doesn't break anything
local function list(t) return { ForEach = function(_, f) for i, v in ipairs(t) do f(i, { get = function() return v end }) end end } end
INV = list({ { Quantity = 1, Definition = { Value = 204 } }, { Quantity = 0, Definition = { Value = 200 } }, {}, { Quantity = 1, Definition = { Value = 99999 } } })
UNL = list({ { GetFName = function() return { ToString = function() return "ShopItem_Map_FIA_C" end } end }, {} })
pickOn("Levels", "Back to the main menu"); run(1.5); assert(travels()[#travels()] == "servertravel /Game/Maps/Menu/MainMenu"); assert(lobbyType == nil); arrive(false); run(2); INV, UNL = nil, nil
-- from the main menu: close the lobby to strangers first, then go
local m = #travels(); ensurePage("Levels"); clickOn((seen("Mansion", true))); clickOn((seen("Load", true))); run(0.9); assert(lobbyType == "Private" and #travels() == m, "didn't wait"); run(2); assert(#travels() == m + 1 and clock - lobbyAt > 1); arrive(true)
local before = #travels(); load("Harbour"); assert(travels()[before + 1] == "servertravel /Game/Maps/HeistMaps/Map_Harbour", "own map stays locked"); arrive(true)
load("FIA Offices"); assert(travels()[before + 2] == "servertravel /Game/Maps/HeistMaps/CIA_Base"); arrive(true)
load("Black Diamond Casino"); assert(#travels() == before + 2, "0 of them is not owning it")
for _, l in ipairs(LOG) do assert(not l:lower():find("error", 1, true), l) end
RESULT = "revive and levels"
