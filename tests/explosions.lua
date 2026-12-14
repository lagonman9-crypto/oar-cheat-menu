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
hooks={}; HOOKF=obj("fn"); function RegisterHook(path,f) assert(not hooks[path],"hooked twice "..path); hooks[path]=f end; function RegisterLoadMapPreHook(f) preMap=f end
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
function StaticFindObject(p) if p:find(":BulletTraceVisuals") then return HOOKF elseif p:find("Explosive_NoMesh") then return obj("cls",{boom=true}) elseif p:find("/Particles/Explosion") then return obj("particle",{path=p}) elseif p:find("ShopItem_Map_") then return obj("cls",{path=p}) elseif p:find("/Game/BP/NPC/") then return obj("cls",{npc=p:match("%.(.+)$"),path=p}) elseif p:find("NavigationSystem") then return nav elseif p:find("NetPush") then return push
  elseif p:find("KismetMath") then return obj("KML",{}, {GetForwardVector=function() return {X=1,Y=0,Z=0} end,GetRightVector=function() return {X=0,Y=1,Z=0} end}) end; return oldFind(p) end
spawned={}; booms={}
local g=StaticFindObject("GameplayStatics"); getmetatable(g).__index=(function(old) return function(t,k)
  if k=="BeginDeferredActorSpawnFromClass" then return function(_,ctx,cls,tr,how) if not rawget(cls,"boom") then return npc(cls.npc,tr.Translation) end
    assert(ctx==meP and how==1); booms[#booms+1]=obj("Explosive_NoMesh_C",{at=tr.Translation,when=clock},{ExplodeServer=function(s) assert(s.finished and not s.gone,"exploded too early"); s.gone=true end}); return booms[#booms] end end
  if k=="FinishSpawningActor" then return function(_,a) if a._cls=="Explosive_NoMesh_C" then a.finished=true; return a end spawned[#spawned+1]=a; a:SetTarget(nil) end end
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



local SHOT = "/Game/BP/Player/PlayerCharacter.PlayerCharacter_C:BulletTraceVisuals"
local fire = assert(hooks[SHOT], "shots not hooked")
meP.DamageImmunity, friendP.DamageImmunity = 0, 0
local function v(x, y, z) return { X = x, Y = y, Z = z } end
local function shoot(who, pos, normal, miss) fire({ get = function() return who end }, { get = function() return { bBlockingHit = not miss, ImpactPoint = pos, ImpactNormal = normal or v(-1, 0, 0) } end }) end
local FAR = v(5000, 0, 100)
-- off: nothing
shoot(meP, FAR); run(0.5); assert(#booms == 0)
pickOn("Guns", "Explosive bullets"); run(1)
-- a wall far away: one grenade explosion, a little in front of the wall, nobody needs protection. Not from inside the game's shooting code
shoot(meP, FAR); assert(#booms == 0, "spawned inside the hook"); run1(); assert(#booms == 1 and booms[1].gone); local b = booms[1]
assert(b.at.X == 4960 and b.at.Z == 65 and b.ExplosionRadius == 250 and b.ExplosionDamage == 1000 and b.Health == 0 and b.ExplosiontParticle.path:find("Explosion_medium"), "wrong explosion"); assert(#meP.calls == 0 and #friendP.calls == 0)
-- into the sky, and a friend's shot: nothing
run(1); shoot(meP, FAR, nil, true); shoot(friendP, FAR); run(0.5); assert(#booms == 1, "only my own bullets that hit something")
-- 100 bullets in a second (shotgun, rapid fire) don't become 100 explosions
for _ = 1, 30 do for _ = 1, 4 do shoot(meP, FAR) end run1() end; run(1); assert(#booms >= 5 and #booms <= 7, "explosions in a second: " .. #booms - 1)
-- close by: I'm protected first, the friend 10 m away isn't bothered
run(1); local n = #booms; shoot(meP, v(200, 0, 0)); run1(); assert(#booms == n + 1 and meP.calls[1] == "immune2.0" and #friendP.calls == 0, table.concat(meP.calls, " "))
-- already protected (just got back up): that isn't cut short
run(3); meP.calls = {}; meP.DamageImmunity = 1; shoot(meP, v(200, 0, 0)); run1(); assert(#booms == n + 2 and #meP.calls == 0); meP.DamageImmunity = 0
-- bigger ones reach the friend too and come less often
pickOn("Guns", "Size", "Huge"); run(1); n = #booms; shoot(meP, v(500, 0, 0)); run(0.3); shoot(meP, v(500, 0, 0)); run(0.5); assert(#booms == n + 1 and booms[#booms].ExplosionRadius == 750 and booms[#booms].ExplosiontParticle.path:find("Giant")); assert(meP.calls[1] == "immune2.0" and friendP.calls[1] == "immune2.0")
-- friends' guns too
pickOn("Guns", "Friends' guns too"); run(1); n = #booms; shoot(friendP, FAR); shoot(meP, FAR); run(0.5); assert(#booms == n + 2, "friend's gun")
-- the floor gets 40 scorch marks, later ones go off too high to leave any
pickOn("Guns", "Size", "Small"); local up = v(0, 0, 1); for i = 1, 45 do shoot(meP, v(5000, 0, 0), up); run(0.3) end
assert(booms[n + 10].at.Z == 5 and booms[#booms].at.Z == 80, "scorch marks " .. booms[#booms].at.Z)
-- the window button
local ks = StaticFindObject("KismetSystem"); local oldk = getmetatable(ks).__index; local hitIt = true
getmetatable(ks).__index = function(t, k) if k == "LineTraceSingle" then return function(_, ctx, a, b, ch, cx, ign, dbg, out) assert(ctx == meP and #ign == 0 and ch == 2, "looks through cops"); if hitIt then out.OutHit = { ImpactPoint = FAR, ImpactNormal = v(-1, 0, 0) } end return hitIt end end return oldk(t, k) end
n = #booms; pickOn("Guns", "Blow up where I look"); assert(#booms == n + 1 and booms[#booms].at.X == 4960); hitIt = false; pickOn("Guns", "Blow up where I look"); assert(#booms == n + 1 and grep("Nothing there to blow up"))
-- joined someone else: says so once, no fake explosions
HOST = false; run(1); for _ = 1, 5 do shoot(meP, FAR); run(0.5) end; assert(#booms == n + 1 and grep("Explosive bullets only work when you host")); HOST = true
-- a hit that can't be read: the crosshair tells where
hitIt = true; n = #booms; fire({ get = function() return meP end }, { get = function() error("no") end }); run(0.5); assert(#booms == n + 1 and booms[#booms].at.X == 4960 and grep("using the crosshair")); fire({ get = function() return friendP end }, { get = function() error("no") end }); run(0.5); assert(#booms == n + 1); hitIt = false; n = n
-- unreadable and nothing there, or a level change with bullets still waiting
fire({ get = function() return meP end }, { get = function() error("no") end }); run(0.5); shoot(meP, FAR); preMap(); run(0.1); shoot(meP, FAR); run(0.1); assert(#booms == n + 1, "explosion during a level change")
-- off again
run(6); pickOn("Guns", "Explosive bullets"); n = #booms; shoot(meP, FAR); run(0.5); assert(#booms == n)
for _, l in ipairs(LOG) do assert(not l:lower():find("error", 1, true), l) end
RESULT = "explosions"
