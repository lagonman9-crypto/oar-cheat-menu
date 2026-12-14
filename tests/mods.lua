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
    assert(ctx==meP and how==1); booms[#booms+1]=obj("Explosive_NoMesh_C",{at=tr.Translation,when=clock},{ExplodeServer=function(s) assert(s.finished and not s.gone,"exploded too early"); s.gone=true end,ExplodeMulti=function(s) assert(s.finished and not s.gone); s.shown=true end,K2_DestroyActor=function(s) s._dead=true end}); return booms[#booms] end end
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




-- MODS: friends, guns, police, fun and view
local function v(x, y, z) return { X = x, Y = y, Z = z or 0 } end
local function with(o, m) local old = getmetatable(o).__index; getmetatable(o).__index = function(t, k) if m[k] then return m[k] end return old(t, k) end return o end
local function rec(o, names) o.log = {}; local m = {}; for n in names:gmatch("%S+") do m[n] = function(s, ...) s.log[#s.log + 1] = { n, ... } end end return with(o, m) end
local function did(o, n) local c, last = 0, nil; for _, e in ipairs(o.log) do if e[1] == n then c = c + 1; last = e end end return c, last end
HELD = {}
YAW, PITCH = 0, 0
local function forward(r) local y, p = math.rad(r.Yaw or 0), math.rad(r.Pitch or 0); return v(math.cos(p) * math.cos(y), math.cos(p) * math.sin(y), math.sin(p)) end
local oldS = StaticFindObject; local KMLm = obj("KML", {}, { GetForwardVector = function(_, r) return forward(r) end, GetRightVector = function(_, r) return forward({ Yaw = (r.Yaw or 0) + 90 }) end })
local WALL -- function(from,to) -> hit point or nil
local ks = with(oldS("KismetSystem"), { LineTraceSingle = function(_, ctx, a, z, ch, cx, ign, d, out, selfToo) assert(isOk(ctx) and #ign == 0 and selfToo == true); local p = WALL and WALL(a, z, ctx); if p then out.OutHit = { ImpactPoint = p, ImpactNormal = v(-1, 0) } return true end return false end })
function isOk(o) return type(o) == "userdata" and o:IsValid() end
LASTCLS = nil
function StaticFindObject(p)
  if p:find("PlayerCharacter_C:.*Damage") then return HOOKF end
  if p:find("KismetMath") then return KMLm elseif p:find("Default__") and p:find("/Guns/") then return obj("cdo", { MagSize = 30 })
  elseif p:find("/BP/Guns/") or p:find("Emote/") or p:find("ammopack") or p:find("CameraActor") then local c = obj("cls", { path = p, make = p:match("%.([^.]+)$") }); return c end
  if p:find("Money_base") then return obj("cls", { make = "Money_base_C" }) end
  return oldS(p) end
made = {}
local gs = oldS("GameplayStatics"); with(gs, { BeginDeferredActorSpawnFromClass = (function(old) return function(g, ctx, cls, tr, how, owner)
  local mk = rawget(cls, "make"); if not mk then return old(g, ctx, cls, tr, how, owner) end
  local a = obj(mk, { loc = tr.Translation, owner = owner, Value = 1000, EXP = 1.0 }, { K2_DestroyActor = function(s) s._dead = true end, SetLifeSpan = function(s, t) s.life = t end, GetAttachParentActor = function(s) return s.parent end,
    K2_GetActorLocation = function(s) return s.loc end, K2_SetActorLocationAndRotation = function(s, l, r) s.loc, s.rot = l, r end, ["Check player ammo"] = function(s, w) assert(s.Amount == 2000 and s.done); w.ammoPacks = (w.ammoPacks or 0) + 1 end })
  if mk == "CameraActor" then a.CameraComponent = obj("cc", { FieldOfView = 90 }, { SetFieldOfView = function(s, x) s.FieldOfView = x end }) end
  made[#made + 1] = a; return a end end)(getmetatable(gs).__index(gs, "BeginDeferredActorSpawnFromClass")),
  FinishSpawningActor = (function(old) return function(g, a, tr) if rawget(a, "loc") and not rawget(a, "Health") then a.done = true; return a end return old(g, a, tr) end end)(getmetatable(gs).__index(gs, "FinishSpawningActor")),
  SetGlobalTimeDilation = function(_, _, k) SPEED = k end })
-- players
for i, o in ipairs({ meP, friendP }) do
  o.PlayerState = i == 1 and me.PlayerState or f1.PlayerState; o.DamageImmunity = 0; o.Controller = i == 1 and me or f1
  with(o, { K2_GetActorRotation = function() return { Yaw = 0 } end, K2_TeleportTo = function(s, l) if s.stuck then return false end s.loc = l return true end, K2_SetActorLocation = function(s, l) s.loc = l end })
  o.calls = {}
end
friendP.PlayerState.PlayerNamePrivate = "Bob\1"
rec(f1, "ClientSetLocation"); rec(meP, "SprintServer Jump Interact ReleaseItemEvent Dance StopDance ExitWarningArea"); rec(friendP, "Dance StopDance ExitWarningArea"); rec(me, "SetControlRotation SetViewTargetWithBlend")
meP.Camera = obj("cam", { FieldOfView = 100, RelativeLocation = v(5, -13, 16) }, { SetFieldOfView = function(s, x) s.FieldOfView = x end, K2_SetRelativeLocation = function(s, l) s.rel = l; s.world = nil end, K2_SetWorldLocation = function(s, l) s.world = l end, K2_GetComponentLocation = function() return v(0, 0) end })
meP.Mesh = obj("mesh", {}, { GetSocketLocation = function() return v(0, 0, 60) end }); meP.PhysicsHandle = obj("ph", {}, { GetGrabbedComponent = function() return GRAB end })
me.SettingsStruct = { ["Fieldofview_14_808F13E44623926AC07037B37F9B45C6"] = 100.0 }
DOWNK = {}; VT = meP
with(me, { IsInputKeyDown = function(_, k) return DOWNK[k.KeyName] == true end, GetControlRotation = function() return { Pitch = PITCH, Yaw = YAW, Roll = 0 } end, LineOfSightTo = function(_, o) return not walls[o] end, GetViewTarget = function() return VT end,
  SetViewTargetWithBlend = function(_, o) VT = o end, SetControlRotation = function(_, r) PITCH, YAW = r.Pitch, r.Yaw end })
with(me.PlayerCameraManager, { GetCameraRotation = function() return { Pitch = PITCH, Yaw = YAW } end })
local gun = obj("Rifle_LC4_C", { MagSize = 30, BulletsLeft = 30, BulletAmount = 1, AddedSpread = 0.5, Damage = 20 }); local cdo = obj("cdo", { BulletAmount = 1, AddedSpread = 0.5, Damage = 20 }, { GetFullName = function() return "Rifle /Game/BP/Guns/Rifle_LC4.Default__Rifle_LC4_C" end })
local gcls = obj2("Rifle_LC4_C"); with(gun, { GetClass = function() return setmetatable({}, { __index = function(_, k) if k == "GetCDO" then return function() return cdo end end return gcls[k] end }) end }); isMock[gun:GetClass()] = true
local realCls = gun:GetClass(); isMock[realCls] = true; with(gun, { GetClass = function() return realCls end }); meP.HoldingGun = gun
do local o = StaticFindObject; function StaticFindObject(p) if p == "/Game/BP/Guns/Rifle_LC4.Default__Rifle_LC4_C" then return cdo end return o(p) end end
local function person(cls, loc) local n = npc(cls, loc); n.Mesh.RelativeScale3D = v(1, 1, 1); rec(n, "LaunchCharacter HeadStun PlayAnimGesture StopAnimGesture StopScared SetTieUpName")
  with(n, { K2_SetActorLocation = function(s, l) s.loc = l end }); with(n.Mesh, { SetIsReplicated = function(s, r) s.rep = r end, SetRelativeScale3D = function(s, k) s.k = k; s.RelativeScale3D = k end, GetSocketLocation = function() return v(n.loc.X, n.loc.Y, n.loc.Z + 60) end, SetAllPhysicsLinearVelocity = function(s, x) s.vel = x end })
  with(n.CharacterMovement, { SetMovementMode = function(s, m) s.MovementMode = m end, StopMovementImmediately = function(s) s.stopped = true end }); n.CharacterMovement.MovementMode = 1; return n end
run(1)

-- FRIENDS -------------------------------------------------------------------
ensurePage("Friends"); run(0.6); assert(seen("Bob?", true) and seen("100 HP,  10 m", true), "friend not in the list"); ensureOpen(false)
pickOn("Friends", "Go to them"); assert(meP.loc.X == 890, "beside the friend " .. meP.loc.X); WALL = function(a, b) return b end; pickOn("Friends", "Go to them"); assert(meP.loc.X == 1000, "through a wall"); WALL = nil; meP.loc = v(0, 0)
pickOn("Friends", "Bring them to me"); local n, c = did(f1, "ClientSetLocation"); assert(n == 1 and math.abs(c[2].X - 130) < 1, "bring"); run(1); n, c = did(f1, "ClientSetLocation"); assert(n == 2 and c[2].Z == 100, "second try"); friendP.loc = v(130, 0, 20)
pickOn("Friends", "Bring everyone to me"); run(1); assert(did(f1, "ClientSetLocation") == 3 and grep("Everybody is here")); friendP.calls = {}; pickOn("Friends", "Launch into the sky"); n, c = did(f1, "ClientSetLocation"); assert(c[2].Z == 2520 and friendP.calls[1] == "immune20.0")
friendP.calls = {}; down(friendP); pickOn("Friends", "Heal everyone"); assert(not friendP["Downed?"] and friendP.Health == 100 and table.concat(friendP.calls, " "):find("immune3.0 revive net"), table.concat(friendP.calls, " "))
run(1); pickOn("Friends", "Friends get back up"); friendP.calls = {}; down(friendP); run(0.3); assert(friendP["Downed?"], "up before everybody saw it"); run(0.5); assert(not friendP["Downed?"]); pickOn("Friends", "Friends get back up"); down(friendP); run(2); assert(friendP["Downed?"]); friendP["Downed?"] = false; friendP.Health = 100
pickOn("Friends", "Nobody gets hurt"); meP.calls, friendP.calls = {}, {}; run(5); assert(#friendP.calls >= 2 and #friendP.calls <= 4 and friendP.calls[1] == "immune10.0" and #meP.calls >= 2); pickOn("Friends", "Nobody gets hurt"); assert(friendP.calls[#friendP.calls] == "immune0.05")
friendP.HoldingGun = obj("gunx"); pickOn("Friends", "Endless ammo for friends"); run(10); assert(friendP.ammoPacks == 2 and made[#made].owner == friendP and made[#made].loc.Z < -1000, "ammo " .. tostring(friendP.ammoPacks)); pickOn("Friends", "Endless ammo for friends")
-- host only, and it says so
HOST = false; n = did(f1, "ClientSetLocation"); pickOn("Friends", "Bring everyone to me"); assert(did(f1, "ClientSetLocation") == n and grep("Only works when you host")); pickOn("Friends", "Nobody gets hurt"); friendP.calls = {}; run(3); assert(#friendP.calls == 0 and grep("\"Nobody gets hurt\" only works")); pickOn("Friends", "Nobody gets hurt"); HOST = true

-- WHO ELSE HAS THE MENU -------------------------------------------------------
-- names go through the host like in the game: ServerChangeName on my controller changes my PlayerState for everybody
local function arr(l) return { ForEach = function(_, fn) for i, e in ipairs(l) do fn(i, { get = function() return e end }) end end } end
local function fstr(s) return { ToString = function() return s end } end
local mine, bob, names, hostAnswers = me.PlayerState, friendP.PlayerState, {}, true
with(me, { ServerChangeName = function(_, n) names[#names + 1] = n; if hostAnswers then mine.PlayerNamePrivate = fstr(n) end end })
mine.PlayerNamePrivate = fstr("Zoë 😀"); GSTATE = obj("RobberGameState_C", { PlayerArray = arr({ mine }) })
run(10); assert(#names == 0, "nobody here to see it"); ensurePage("Friends"); assert(seen("Nobody that I can see", true)); ensureOpen(false)
GSTATE.PlayerArray = arr({ mine, bob }); run(2); assert(#names == 1 and names[1] == "Zoë 😀  ", "my sign"); run(20); assert(#names == 1, "keeps sending")
ensurePage("Friends"); assert(seen("Nobody that I can see", true)); assert(not seen("has the menu,", false), "sees a menu that isn't there"); ensureOpen(false)
-- Bob gets the menu: one message, shown in the list, his name without the spaces
bob.PlayerNamePrivate = fstr("Bob  "); run(2); local told = 0; for _, l in ipairs(LOG) do if l:find("Bob has the menu too", 1, true) then told = told + 1 end end; assert(told == 1)
run(10); told = 0; for _, l in ipairs(LOG) do if l:find("has the menu too", 1, true) then told = told + 1 end end; assert(told == 1, "says it again and again")
ensurePage("Friends"); run(1); assert(seen("Bob", true) and seen("has the menu,  100 HP", false), "not marked in the list"); assert(not seen("Nobody that I can see", true)); ensureOpen(false)
-- one space, spaces only, no name yet or a dead player: no menu, no trouble
local sam, kim, gone = obj("ps", { PlayerNamePrivate = fstr("Sam ") }), obj("ps", { PlayerNamePrivate = fstr("") }), obj("ps", { PlayerNamePrivate = fstr("Gone  "), _dead = true }); local blank = obj("ps", { PlayerNamePrivate = fstr("  ") })
GSTATE.PlayerArray = arr({ mine, bob, sam, kim, gone, blank }); run(2); assert(not grep("Sam has") and not grep("Gone has") and not grep("Player has"))
-- in the lobby before a heist there's no body: names only, and it still works
me.Pawn = nil; GSTATE.PlayerArray = arr({ mine, sam, obj("ps", { PlayerNamePrivate = fstr("Al\xC3\xA9x  ") }), obj("ps", { PlayerNamePrivate = fstr("Cleo  ") }) }); local f0 = friendP.PlayerState; preMap(); run(6)
assert(grep("Al?x, Cleo have the menu too")); ensurePage("Friends"); assert(seen("Sam", true) and seen("Al?x, Cleo", true) and seen("has the menu", true)); clickOn((seen("Sam", true))); pickOn("Friends", "Go to them"); assert(grep("Not in a heist"))
-- a long list is cut short
local many = { mine }; for i = 1, 9 do many[#many + 1] = obj("ps", { PlayerNamePrivate = fstr("Somebody number " .. i .. "  ") }) end; GSTATE.PlayerArray = arr(many); run(2); ensurePage("Friends"); local o = assert(seen(" more", false), "long list"); assert(o.text:find("^Somebody number 1, .* and %d more$"), o.text); ensureOpen(false)
-- a new level gives the name back without the sign: put on again. If the host doesn't answer, it gives up
me.Pawn = meP; mine.PlayerNamePrivate = fstr("Zoë 😀"); GSTATE.PlayerArray = arr({ mine, bob }); names = {}; preMap(); run(6); assert(#names == 1, "sign after a new level " .. #names)
hostAnswers = false; mine.PlayerNamePrivate = fstr("Zoë 😀"); names = {}; run(60); assert(#names == 5, "asks forever " .. #names); hostAnswers = true
preMap(); run(6); assert(mine.PlayerNamePrivate:ToString() == "Zoë 😀  ")
-- switched off: the name goes back and stays, also next time; the rest still works
pickOn("Friends", "Let others see that I have it"); run(5); assert(mine.PlayerNamePrivate:ToString() == "Zoë 😀" and DISK["settings.txt"]:find("tellMenu = false")); names = {}; run(10); assert(#names == 0)
ensurePage("Settings"); clickOn((seen("Back to normal", true))); run(5); assert(#names == 0 and DISK["settings.txt"]:find("tellMenu = false"), "reset shows it again"); ensurePage("Friends"); assert(seen("has the menu,  100 HP", false)); pickOn("Friends", "Let others see that I have it"); run(5); assert(mine.PlayerNamePrivate:ToString() == "Zoë 😀  ")
-- at the security cameras a friend has no body: still listed, stays picked, and the buttons say why nothing happens
friendP.PlayerState = nil; GSTATE.PlayerArray = arr({ mine, bob, sam }); run(2); ensurePage("Friends"); clickOn((assert(seen("Bob", true)))); ensureOpen(false); run(2); pickOn("Friends", "Go to them"); assert(grep("Can't reach them right now")); friendP.PlayerState = bob; run(2)
meP.loc = v(0, 0); pickOn("Friends", "Go to them"); assert(grep("You're with Bob"), "picked friend got lost"); meP.loc = v(0, 0); ensurePage("Friends"); assert(seen("Sam", true) and seen("has the menu,  100 HP", false), "only half of the lobby"); ensureOpen(false)
-- the list gets shorter under the keyboard: the next key must not press a button that moves somebody
GSTATE.PlayerArray = arr({ mine, bob, sam, obj("ps", { PlayerNamePrivate = fstr("Tom") }) }); run(2); ensurePage("Friends"); for _ = 1, 3 do keys.DOWN_ARROW(); run1(); run1() end
local moved = did(f1, "ClientSetLocation"); GSTATE.PlayerArray = arr({ mine, bob }); run(2); keys.RIGHT_ARROW(); run(1); assert(did(f1, "ClientSetLocation") == moved, "arrow key moved a friend"); ensureOpen(false)
-- after the Pause key nothing pops up, until the window is opened again
keys.PAUSE(); run(1); GSTATE.PlayerArray = arr({ mine, bob, obj("ps", { PlayerNamePrivate = fstr("Quinn  ") }) }); run(2); assert(not grep("Quinn has"), "pops up after the pause key"); ensurePage("Friends"); run(1.5); assert(seen("Bob, Quinn", true)); ensureOpen(false)
GSTATE.PlayerArray = arr({ mine, bob, obj("ps", { PlayerNamePrivate = fstr("Rosa  ") }) }); run(2); assert(grep("Rosa has the menu too"))
-- half an emoji at the end of my name is dropped; a name without anything in it is never sent
mine.PlayerNamePrivate = fstr("Long name with a \xF0"); run(5); assert(mine.PlayerNamePrivate:ToString() == "Long name with a  ", "cut name"); mine.PlayerNamePrivate = fstr("    "); names = {}; pickOn("Friends", "Let others see that I have it"); run(10); assert(#names == 0, "sent an empty name"); pickOn("Friends", "Let others see that I have it"); mine.PlayerNamePrivate = fstr("Me")
-- the answer takes a while: no second request before three seconds are over. Alone again, the sign stays
hostAnswers = false; names = {}; run(2.5); assert(#names == 1, "impatient " .. #names); hostAnswers = true; run(4); assert(#names == 2 and names[2] == "Me  "); GSTATE.PlayerArray = arr({ mine }); run(5); assert(#names == 2 and mine.PlayerNamePrivate:ToString() == "Me  ")
GSTATE.PlayerArray = arr({ mine, bob }); run(2); preMap(); run(0.5); ensureOpen(false); run(6)
-- still loading: no game state, no own PlayerState
GSTATE = nil; run(2); me.PlayerState = nil; run(2); me.PlayerState = mine; bob.PlayerNamePrivate = "Bob\1"; run(1)

-- A FRIEND'S OPEN WINDOW ------------------------------------------------------
local NB = "\xC2\xA0"
local function tabSign(n) local r = "  "; for b = 3, 0, -1 do r = r .. ((n >> b) & 1 == 1 and NB or " ") end return r end
local function myName() return mine.PlayerNamePrivate:ToString() end
local function floating() local l = {}; for _, o in ipairs(FindAllOf("Border")) do if o.slot and o.visv == 3 and o.scale and o.panel == nil then l[#l + 1] = o end end return l end
local function textsOn(o) local l = {}; for _, t in ipairs(FindAllOf("TextBlock")) do if t.slot and t.slot.parent.panel == o and t.text ~= "" then l[#l + 1] = t.text end end return "|" .. table.concat(l, "|") .. "|" end
local wl, RY, BEHIND = oldS("WidgetLayoutLibrary"), 180, false
with(wl, { ProjectWorldLocationToWidgetPosition = function(_, _, l, out) if l.X < 10 then return false end out.ScreenPosition = { X = math.floor(960.5 + l.Y * 1000 / l.X) + 0.0, Y = math.floor(540.5 - l.Z * 1000 / l.X) + 0.0 } return true end }) -- whole pixels, like the game
with(friendP, { K2_GetActorRotation = function() return { Yaw = RY } end }); friendP.loc = v(500, 0, 0); YAW, PITCH = 0, 0
-- mine: the others hear about the tab only while the window is open, and only if somebody is there. Bob hides his sign, he still sees mine
mine.PlayerNamePrivate = fstr("Me"); bob.PlayerNamePrivate = fstr("Bob"); GSTATE = obj("RobberGameState_C", { PlayerArray = arr({ mine, bob }) }); run(2); assert(myName() == "Me  ")
GSTATE.PlayerArray = arr({ mine }); ensurePage("Fun"); run(2); assert(myName() == "Me  ", "nobody to tell"); GSTATE.PlayerArray = arr({ mine, bob }); run(1); assert(myName() == "Me" .. tabSign(9), "tab of mine")
ensurePage("Money"); run(0.5); assert(myName() == "Me" .. tabSign(10)); ensureOpen(false); run(0.5); assert(myName() == "Me  ", "still says open"); ensurePage("Player"); run(0.5); assert(myName() == "Me" .. tabSign(1)); keys.PAUSE(); run(0.6); assert(myName() == "Me  ")
-- Bob opens his: it floats in front of him, as wide as 1.3 m there, with his tab on it
assert(#floating() == 0); ensureOpen(true); ensureOpen(false); bob.PlayerNamePrivate = fstr("Bob" .. tabSign(2)); run(0.5); local fl = floating(); assert(#fl == 1, "floating " .. #fl)
local k = 50 * 1000 / 430 / 50 * 130 / 940; assert(math.abs(fl[1].scale - k) < 0.002, "size " .. fl[1].scale); assert(math.abs(fl[1].slot.px + 940 * k / 2 - 960) < 1.1 and math.abs(fl[1].slot.py + 400 * k / 2 - (540 - 45 * 1000 / 430)) < 1.1, "place")
local t = textsOn(fl[1]); assert(t:find("|Bob|", 1, true) and t:find("|Infinite ammo|", 1, true) and t:find("|Aim lock|", 1, true) and not t:find("God mode", 1, true), t)
ensurePage("Friends"); run(0.6); assert(seen("menu open,  100 HP", false) and seen("Bob", true)); ensureOpen(false); local told = 0; for _, l in ipairs(LOG) do if l:find("Bob has the menu too", 1, true) then told = told + 1 end end; assert(told == 1, "announced again " .. told)
-- every tab has something on it, no two look the same, and everything on it is really on that tab
for i, name in ipairs(TABS) do bob.PlayerNamePrivate = fstr("Bob" .. tabSign(i)); ensurePage(name); run(0.5); local n = 0
  for x in textsOn(floating()[1]):gmatch("[^|]+") do if x ~= "Bob" then n = n + 1; assert(seen(x, true), "\"" .. x .. "\" is not on " .. name) end end; assert(n >= 14, name .. " is empty") end ensureOpen(false)
local look = {}; for i, name in ipairs(TABS) do bob.PlayerNamePrivate = fstr("Bob" .. tabSign(i)); run(0.5); local x = textsOn(floating()[1]); local _, c = x:gsub("|", ""); assert(c >= 1 + 11 + 1 + 3, name .. " is empty " .. x); assert(not look[x], name); look[x] = true end
-- far away it's small, right in front of you never bigger than the real one; turned away, behind a wall, behind you, down, or gone: handled
friendP.loc = v(4000, 0, 0); run(0.2); assert(math.abs(floating()[1].scale - 1000 / 3930 * 130 / 940) < 0.001); for _, d in ipairs({ 4070, 4200, 4290 }) do friendP.loc = v(d, 0, 0); run1(); local f = floating()[1]; assert(f and math.abs(f.scale - 1000 / (d - 70) * 130 / 940) < 0.0006, "blinks at " .. d) end friendP.loc = v(90, 0, 0); run(0.2); assert(floating()[1].scale == 0.6); friendP.loc = v(9000, 0, 0); run(0.2); assert(#floating() == 0, "dot on the screen"); friendP.loc = v(-500, 0, 0); run(0.2); assert(#floating() == 0, "behind me")
friendP.loc = v(500, 0, 0); RY = 0; run(0.2); assert(math.abs(floating()[1].scale - 1000 / 570 * 130 / 940) < 0.001); RY = 180; walls[friendP] = true; run(0.5); assert(#floating() == 0, "through a wall"); walls[friendP] = nil; friendP["Downed?"] = true; run(0.5); assert(#floating() == 0); friendP["Downed?"] = false; run(0.5); assert(#floating() == 1)
-- a tab this version doesn't know
bob.PlayerNamePrivate = fstr("Bob" .. tabSign(15)); run(0.5); assert(#floating() == 0); bob.PlayerNamePrivate = fstr("Bob" .. tabSign(5)); run(0.5); assert(#floating() == 1)
-- the Pause key hides it until I open my own window again; the switch hides it for good
keys.PAUSE(); run(0.5); assert(#floating() == 0, "pause key"); ensureOpen(true); run(0.5); assert(#floating() == 1); pickOn("Friends", "Show their menu when it's open"); run(0.5); assert(#floating() == 0 and DISK["settings.txt"]:find("seeMenus = false")); pickOn("Friends", "Show their menu when it's open"); run(0.5); assert(#floating() == 1)
-- I keep the sign to myself: still see his, but nobody sees mine
pickOn("Friends", "Let others see that I have it"); run(4); ensurePage("Guns"); run(1); assert(myName() == "Me" and #floating() == 1); pickOn("Friends", "Let others see that I have it"); run(4); assert(myName() == "Me  ")
-- he leaves, then the level changes while a window floats: nothing old is touched
GSTATE.PlayerArray = arr({ mine }); run(0.5); assert(#floating() == 0); GSTATE.PlayerArray = arr({ mine, bob }); run(0.5); assert(#floating() == 1); do local at = friendP.K2_GetActorLocation; with(friendP, { K2_GetActorLocation = function(o) assert(not rawget(o, "_dead"), "touched somebody who left") return at(o) end }) end
for _, t in ipairs({ 0, 0.1, 0.2 }) do run(t); friendP._dead = true; run(0.2); assert(#floating() == 0); friendP._dead = nil; run(0.5); assert(#floating() == 1) end 
-- two at once: both stay when their order changes
local f3 = player(0); f3.loc = v(500, 200, 0); with(f3, { K2_GetActorRotation = function() return { Yaw = 180 } end }); f3.PlayerState = obj("ps", { PlayerNamePrivate = fstr("Abe" .. tabSign(3)) })
local function both() local x, y = floating()[1], floating()[2]; return x and y and (textsOn(x):find("|Bob|", 1, true) and textsOn(y):find("|Abe|", 1, true) or textsOn(x):find("|Abe|", 1, true) and textsOn(y):find("|Bob|", 1, true)) end
GSTATE.PlayerArray = arr({ mine, bob, f3.PlayerState }); run(0.5); assert(both()); local l = byClass.PlayerCharacter_C; for i, o in ipairs(l) do if o == f3 then table.remove(l, i); table.insert(l, 1, f3) break end end; for _ = 1, 20 do run1(); assert(both(), "flickers") end
f3._dead = true; run(0.1); assert(#floating() == 1); GSTATE.PlayerArray = arr({ mine, bob }); run(0.5)
-- a level change while a window floats: the old widgets are gone, touching one would crash the game
local function bury(list) for _, o in ipairs(list) do local boom = function() error("touched a deleted widget") end; with(o, { SetVisibility = boom, SetRenderScale = boom, SetText = boom, SetPosition = boom, SetSize = boom, SetColorAndOpacity = boom }); if o.slot then with(o.slot, { SetPosition = boom, SetSize = boom }) end o._dead = true end end
local old = floating(); for _, t in ipairs(FindAllOf("TextBlock")) do if t.slot and t.slot.parent.panel == old[1] then old[#old + 1] = t end end; preMap(); bury(old); run(0.5); run(4.5)
-- his window closed with the old level, his name says so a bit later. After that, or after a few seconds, it counts again
assert(grep("level ready") and #floating() == 0, "window from the old level"); bob.PlayerNamePrivate = fstr("Bob" .. tabSign(6)); run(0.5); assert(#floating() == 1, "new tab"); bob.PlayerNamePrivate = fstr("Bob" .. tabSign(5)); run(6); assert(#floating() == 1, "never trusted again")
-- the widget goes away in the middle of a level (the game clears the screen): same thing
local uw = FindAllOf("UserWidget"); for _, w in ipairs(uw) do w._dead = true end; old = floating(); run(0.1); bury(old); run(4); assert(#floating() == 1, "not back")
for _ = 1, 2 do for _, w in ipairs(FindAllOf("UserWidget")) do w._dead = true end; old = floating(); run(0.15); bury(old) end; run(1); assert(#floating() == 0); run(3); assert(#floating() == 1) -- twice within two seconds: there's nothing to draw on for a moment
bob.PlayerNamePrivate = fstr("Bob"); run(0.5); assert(#floating() == 0); GSTATE = nil; bob.PlayerNamePrivate = "Bob\1"; friendP.loc = v(0, 0, 0); friendP.loc = v(130, 0, 20); RY = 0; meP.loc = v(0, 0); run(1)

-- GUNS ----------------------------------------------------------------------
pickOn("Guns", "Bullets", "4x"); run(0.3); assert(gun.BulletAmount == 4 and gun.AddedSpread == 3.0 and cdo.BulletAmount == 1); pickOn("Guns", "Bullets", "1x"); run(0.3); assert(gun.BulletAmount == 1 and gun.AddedSpread == 0.5, "bullets not back to normal")
cdo.BulletAmount, gun.BulletAmount = 10, 10; pickOn("Guns", "Bullets", "8x"); run(0.3); assert(gun.BulletAmount == 20); pickOn("Guns", "Rapid fire"); run(0.3); assert(gun.BulletAmount == 10); pickOn("Guns", "Rapid fire"); pickOn("Guns", "Bullets", "1x"); run(0.3); cdo.BulletAmount, gun.BulletAmount = 1, 1
-- aim lock: only while aiming, only enemies you can see, turns smoothly to the head
local cop, civ = person("NPC_Police_regular_C", v(1000, 150)), person("Civilian_NPC_C", v(1000, 20)); run(1)
pickOn("Guns", "Aim lock"); run(1); assert(YAW == 0); meP["Aimed?"] = true; run(2); assert(math.abs(YAW - math.deg(math.atan(150, 1000))) < 0.6 and PITCH > 2, "aim " .. YAW); walls[cop] = true; YAW, PITCH = 0, 0; run(1); assert(YAW == 0, "aims through walls"); walls[cop] = nil; cop["Dead?"] = true; run(1); assert(YAW == 0); cop["Dead?"] = false; meP["Aimed?"] = false; pickOn("Guns", "Aim lock")
-- bullets can't miss
local shot = hooks["/Game/BP/Player/PlayerCharacter.PlayerCharacter_C:BulletTraceVisuals"]; local function fire(who) shot({ get = function() return who end }, { get = function() return { bBlockingHit = true, ImpactPoint = v(9, 9), ImpactNormal = v(1, 0) } end }) end
fire(meP); run(0.2); assert(cop.Health == 100); pickOn("Guns", "Bullets can't miss"); run(1); fire(friendP); run(0.1); assert(cop.Health == 100); fire(meP); run(0.1); assert(cop["Dead?"] and cop.lastBy == meP and civ.Health == 100, "magic bullet"); YAW = 90; cop["Dead?"] = false; cop.Health = 100; fire(meP); run(0.1); assert(cop.Health == 100, "hits behind you"); YAW = 0; pickOn("Guns", "Bullets can't miss")
-- a gun for this heist: needs your gear, changes only the gun in your hand, full magazine afterwards
meP.Loaded = false; pickOn("Guns", "MK-47"); pickOn("Guns", "Give it to me"); assert(grep("Pick up your gear first")); meP.Loaded = true
local A = "Attachment_4_B5F37AE547CFF65EE807728019EEA4F8"; meP.EquippedGuns = { obj("cls"), obj("cls") }; meP.GunAttachments = { { [A] = { 1, 2, 3, 4, 5 } }, { [A] = { 1, 2, 3, 4, 5 } } }; meP.GunAmmos, meP.ReserveAmmo = { 5, 5 }, { 7, 7 }; with(meP, { FlushNetDormancy = W.x }); meP.EquippedSlot = 1; meP["SwitchingGun?"], meP.calls = false, {}
gun.BulletsLeft = 3; pickOn("Guns", "Give it to me"); assert(meP.EquippedGuns[2].path:find("Rifle_MK47_C") and not rawget(meP.EquippedGuns[1], "path") and meP.EquippedSlot == 1 and meP.calls[1] == "gun1", "gun"); assert(meP.GunAttachments[2][A][4].path:find("mag_MK47_base") and meP.GunAttachments[2][A][5].path == "/Game/BP/Guns/Attachments/Scope/MK47/Attachment_scope_MK47_iron.Attachment_scope_MK47_iron_C" and meP.GunAttachments[1][A][4] == 4 and meP.GunAmmos[2] == 30 and meP.ReserveAmmo[2] == 150); run(1.5); assert(gun.BulletsLeft == 30)
meP["SwitchingGun?"] = true; pickOn("Guns", "Give it to me"); assert(grep("Not right now")); meP["SwitchingGun?"] = false; meP.ReserveAmmo = {}

-- SEE THROUGH WALLS ---------------------------------------------------------
local shownAt = {}; local wl = oldS("WidgetLayoutLibrary"); with(wl, { ProjectWorldLocationToWidgetPosition = function(_, _, l, out) out.X, out.Y = 100 + l.X / 10, 100 + l.Y / 10 return true end })
local function label(t) for _, o in ipairs(world) do local s = rawget(o, "text"); if s and o.visv == 3 and not rawget(o, "_dead") and s:find(t, 1, true) then return s end end end
pickOn("Stealth", "Friends and their health"); pickOn("Stealth", "Keycards, codes and vaults"); local function txt(s) return { ToString = function() return s end } end
local here = { K2_GetActorLocation = function() return v(800, 800) end }; obj("Item_Keycard_C", { KeycardNumber = 2, ["Keycard name"] = txt("Manager card") }, here); obj("BP_HackingPoint_C", { KeycardNumber = 2, ["HasHacked?"] = false, ["Disabled?"] = false }, here); obj("BP_HackingPoint_C", { KeycardNumber = -1 }, here)
local note = obj("BP_PasswordNote_C", { Password = txt("4821") }, here); local pad = obj("BP_TypeableKeypad_C", { CorrectCode = txt("9999") }, here); obj("GuardPhone_C", { ["Active?"] = true, SecondsToAlert = 12.7 }, here)
run(2); assert(label("Bob?  100 HP  ") and label("Manager card  11m") and label("Scanner, Manager card") and label("Keypad, code 4821") and label("Guard phone, 12 s left"), "labels"); friendP["Downed?"] = true; run(0.5); assert(label("Bob?  DOWN")); friendP["Downed?"] = false
note._dead = true; HOST = false; run(2); assert(label("Keypad  ") and not label("9999"), "wrong code for a joined player"); HOST = true; run(2); assert(label("Keypad, code 9999")); pickOn("Stealth", "Friends and their health"); pickOn("Stealth", "Keycards, codes and vaults"); run(1); assert(not label("Keypad, code") and not label("Bob?  100 HP  "))

-- POLICE, LASERS, VAULTS ----------------------------------------------------
waves["CopsAlerted?"], waves.Players, waves.MaxSpawnMultiplier, waves.WaveNumber = true, 2, 1.0, 1; waves.MaxPoliceAmount = 10
pickOn("Heist", "No police"); run(1); assert(waves.MaxPoliceAmount == -1 and rawget(cop, "_dead") and not rawget(civ, "_dead")); pickOn("Heist", "Call the police"); assert(grep("Switch \"No police\" off first")); pickOn("Heist", "No police"); assert(waves.MaxPoliceAmount == 10, waves.MaxPoliceAmount)
with(waves, { ForceNewWave = function(s) s.CurrentWaveRemain = 4; s.forced = true end, SpawnSpecialPolice = function(s) s.special = true end, K2_DestroyActor = function(s) s._dead = true end }); pickOn("Heist", "Call the police"); assert(waves.forced and waves.special and waves.CurrentWaveRemain == 30 and waves.MaxPoliceAmount == 30 and waves.WaveNumber == 3); run(31); assert(waves.MaxPoliceAmount == 10, "wave limit not back"); pickOn("NPCs", "Bodyguard"); pickOn("NPCs", "Spawn"); run(1); local more = waves.MaxPoliceAmount; assert(more > 10, "no bodyguards"); pickOn("Heist", "Call the police"); run(2); assert(waves.MaxPoliceAmount >= 30); run(31); assert(waves.MaxPoliceAmount == more, "limit stays at " .. waves.MaxPoliceAmount); waves.forced = nil; waves.CurrentWaveRemain = 0; run(60); assert(waves.forced, "bodyguards hold up the cops"); pickOn("NPCs", "Remove everyone I spawned"); run(1); assert(waves.MaxPoliceAmount == 10, waves.MaxPoliceAmount)
local alarm = obj("AlarmBP_C", { ["AlarmEnabled?"] = true }, { DeactivateAlarm = function(s) s["AlarmEnabled?"] = false end }); pickOn("Heist", "No alarm"); run(1); assert(not alarm["AlarmEnabled?"] and rawget(waves, "_dead")); pickOn("Heist", "No alarm"); run(0.5)
local beam = obj("LaserBeams_C", { ["Activated?"] = true }, { Activate = function(s) s["Activated?"] = false end, Reset = function(s) s["Activated?"] = true end, GetParentActor = function() return nil end }); local own = obj("LaserBeams_C", { ["Activated?"] = false }, { GetParentActor = function() return nil end, Reset = function(s) s["Activated?"] = true end }); local clock_ = obj("CountdownClock_C", { CurrentCountdown = 3, CountdownStart = 30 })
pickOn("Stealth", "Lasers off"); run(1); assert(not beam["Activated?"] and clock_.CurrentCountdown == 30); pickOn("Stealth", "Lasers off"); assert(beam["Activated?"] and not own["Activated?"], "lasers back on, but not the ones the player switched off")
local area = obj("RestrictedAreaVolume_C", { Box = obj("box", { c = 1 }, { GetCollisionEnabled = function(s) return s.c end, SetCollisionEnabled = function(s, x) s.c = x end }) }); meP["InWarning?"] = true; pickOn("Stealth", "Walk in anywhere"); run(1); assert(area.Box.c == 0 and did(meP, "ExitWarningArea") > 0); meP["InWarning?"] = false; pickOn("Stealth", "Walk in anywhere"); assert(area.Box.c == 1)
local vault = obj("VaultDoor_C", { ["Open?"] = false }, { OpenVault = function(s) s["Open?"] = true end }); pickOn("Heist", "Open the vaults"); assert(vault["Open?"] and grep("opened: 1")); local box_ = obj("BP_container_C", {}); local inner = obj("LaserBeams_C", { ["Activated?"] = true }, { Activate = function(s) s["Activated?"] = false end, Reset = function(s) s["Activated?"] = true end, GetParentActor = function() return box_ end }); pickOn("Heist", "Open the vaults"); pickOn("Stealth", "Lasers off"); run(1); pickOn("Stealth", "Lasers off"); assert(not inner["Activated?"] and beam["Activated?"], "vault lasers came back"); inner._dead = true
local TIE = "BndEvt__Civilian_NPC_InteractComponent_K2Node_ComponentBoundEvent_4_Interact__DelegateSignature"; local crowd = {}; for i = 1, 12 do crowd[i] = person("Civilian_NPC_C", v(3000, i * 100)) end; for _, x in ipairs({ civ, table.unpack(crowd) }) do with(x, { [TIE] = function(s, by, m) assert(by == meP and m == s.Mesh); s["TiedUp?"] = true end, StopScared = function(s) s.log[#s.log + 1] = { "StopScared" }; s.CharacterMovement.MaxWalkSpeed = 500 end }) end
pickOn("Heist", "Tie everyone up"); run(2); assert(crowd[12]["TiedUp?"] and crowd[1].CharacterMovement.MaxWalkSpeed == 0 and grep("Civilians tied up: 13")); pickOn("Heist", "Let them go"); run(2); assert(not crowd[12]["TiedUp?"] and did(crowd[1], "StopScared") == 1 and grep("Civilians let go: 13"))

-- FUN -----------------------------------------------------------------------
local ws = obj("WorldSettings", { WorldGravityZ = 0 }); pickOn("Fun", "Gravity", "Moon"); run(1); assert(math.abs(ws.WorldGravityZ + 166.6) < 0.1 and ws.bWorldGravitySet); pickOn("Fun", "Gravity", "Normal"); run(1); assert(ws.WorldGravityZ == -980)
pickOn("Fun", "People", "Giant"); run(1); assert(civ.Mesh.k.X == 2 and civ.Mesh.rep); pickOn("Fun", "People", "Tiny"); run(1); assert(civ.Mesh.k.X == 0.5, "sizes add up"); civ.Mesh.RelativeScale3D = v(1, 1, 1); run(1); assert(civ.Mesh.k.X == 0.5 and civ.Mesh.RelativeScale3D.X == 0.5, "a new person in an old place keeps their size"); pickOn("Fun", "People", "Normal"); run(1); assert(civ.Mesh.k.X == 1)
pickOn("Fun", "Slow motion while I aim"); run(0.5); SPEED = nil; meP["Aimed?"] = true; run(0.2); assert(SPEED == 0.3); meP["Aimed?"] = false; run(0.2); assert(SPEED == 1.0); pickOn("Fun", "Slow motion while I aim")
cop = person("NPC_Police_regular_C", v(500, 0)); local jug = person("NPC_Police_Juggernaut_C", v(500, 50)); jug.CharacterMovement.MaxWalkSpeed = 150; civ.loc = v(-500, 0)
local function tap(k) DOWNK[k] = true; run(0.1); DOWNK[k] = false; run(0.1) end
tap("Q"); assert(did(cop, "LaunchCharacter") == 0); pickOn("Fun", "Super push"); DOWNK.Q = true; run(2); DOWNK.Q = false; run(0.1); assert(did(cop, "LaunchCharacter") == 1 and did(cop, "HeadStun") == 1 and did(jug, "LaunchCharacter") == 1 and did(jug, "HeadStun") == 0 and did(civ, "LaunchCharacter") == 0, "push")
-- gravity gun: hold, let go, throw; throwing isn't a push; items fall again
pickOn("Fun", "Gravity gun"); jug.loc = v(500, 900); cop.loc = v(600, 10); run(0.6); tap("E"); assert(cop.CharacterMovement.MovementMode == 0 and cop.loc.X == 350, "held " .. cop.loc.X); YAW = 90; run(0.2); assert(math.abs(cop.loc.Y - 350) < 1); YAW = 0; run(0.2)
tap("E"); assert(cop.CharacterMovement.MovementMode == 3); cop.loc = v(600, 10); tap("E"); local l0 = did(cop, "LaunchCharacter"); tap("Q"); n, c = did(cop, "LaunchCharacter"); assert(n == l0 + 1 and c[2].X == 2500 and cop.CharacterMovement.MovementMode == 3, "throw"); cop.loc = v(600, 900)
local bag = obj("BP_Explosive_PropaneTank_C", { loc = v(400, 0), RootComponent = obj("root", {}, { SetSimulatePhysics = function(s, x) s.sim = x end, SetNotifyRigidBodyCollision = W.x, SetPhysicsLinearVelocity = function(s, x, ...) assert(select("#", ...) == 2, "UE4SS wants all 3 arguments"); s.vel = x end }) }, { K2_GetActorLocation = function(s) return s.loc end, K2_SetActorLocation = function(s, l) s.loc = l end, GetAttachParentActor = function() return nil end })
run(1); tap("E"); assert(bag.loc.X == 250); WALL = function(a, b, who) if who == bag then return v(150, 0) end end; run(0.1); assert(bag.loc.X == 110, "through the wall " .. bag.loc.X); WALL = nil; tap("Q"); assert(bag.RootComponent.vel.X == 2500, "things can't be thrown"); bag.loc = v(400, 0); run(0.2); pickOn("Player", "Third person"); run(0.5); meP.Camera.world = v(0, 0); tap("E"); assert(math.abs(bag.loc.X - 250) < 1, "inside your own body in third person " .. bag.loc.X); pickOn("Player", "Third person"); run(0.2); pickOn("Fun", "Gravity gun"); assert(bag.RootComponent.sim, "hangs in the air"); bag._dead = true; pickOn("Fun", "Super push")
n = #booms; pickOn("Fun", "Fireworks"); run(12); assert(#booms - n > 20 and #booms - n < 32 and booms[#booms].shown and rawget(booms[#booms], "_dead") and not booms[#booms].gone and booms[#booms].at.Z >= 2000, "fireworks " .. #booms - n)
-- money rain: worth nothing, never more than 75 pieces, cleans up, but not what somebody carries
local m0 = #made; pickOn("Fun", "Make it rain money"); run(16); assert(#made - m0 >= 60 and made[m0 + 1].Value == 0); local carried = made[m0 + 70] or made[#made]; carried.parent = meP; run(46); local left = 0; for i = m0 + 1, #made do if not rawget(made[i], "_dead") then left = left + 1; assert(made[i] == carried) end end; assert(left == 1, "money left over: " .. left); carried._dead = true
pickOn("Fun", "Dance party"); run(6); assert(civ.CharacterMovement.MaxWalkSpeed == 0 and did(civ, "PlayAnimGesture") >= 2 and did(cop, "PlayAnimGesture") == 0); pickOn("Fun", "Dance party"); assert(civ.CharacterMovement.MaxWalkSpeed == 500 and did(civ, "StopAnimGesture") == 1, "still standing around")
pickOn("Fun", "Everybody jump"); assert(did(civ, "LaunchCharacter") == 1)

-- MOVING --------------------------------------------------------------------
local cm = meP.CharacterMovement; cm.MaxWalkSpeed = 350; pickOn("Player", "Move speed", "1.5x"); run(0.2); assert(cm.MaxWalkSpeed == 526); cm.MaxWalkSpeed = 525; run(0.2); assert(cm.MaxWalkSpeed == 788.5, "sprint isn't faster " .. cm.MaxWalkSpeed); cm.MaxWalkSpeed = 350; run(0.2); pickOn("Player", "Move speed", "1x"); run(0.2); assert(cm.MaxWalkSpeed == 350); cm.MaxWalkSpeed = 350; run(0.2); pickOn("Player", "Nothing slows me down"); cm.MaxWalkSpeed = 150; meP["Aimed?"] = true; run(0.2); assert(cm.MaxWalkSpeed == 351 and cm.MaxWalkSpeedCrouched == 390, cm.MaxWalkSpeed); cm.MaxWalkSpeed = 525; run(0.2); assert(cm.MaxWalkSpeed == 525); meP["Aimed?"] = false
GRAB = obj("crate"); DOWNK.LeftShift = true; run(0.2); assert(did(meP, "SprintServer") == 1); DOWNK.LeftShift = false; run(0.2); n, c = did(meP, "SprintServer"); assert(n == 2 and c[2] == false); GRAB = nil; pickOn("Player", "Nothing slows me down"); assert(cm.MaxWalkSpeed == 350, "stuck at " .. cm.MaxWalkSpeed)
meP["Unarmed?"] = true; pickOn("Player", "Long arms"); run(0.2); WALL = function() return v(1500, 0) end; meP["LeftMouseDown?"] = true; run(0.3); assert(did(meP, "Interact") == 1 and meP.Camera.rel.X == 5, "long arms"); meP["LeftMouseDown?"] = false; run(0.1); WALL = function() return v(100, 0) end; meP["LeftMouseDown?"] = true; run(0.2); assert(did(meP, "Interact") == 1); meP["LeftMouseDown?"] = false; WALL = nil; pickOn("Player", "Long arms")
local dmg = { v = 50 }; local function fall(p) dmg.v = 50; hooks[p]({ get = function() return meP end }, { get = function() return dmg.v end, set = function(_, x) dmg.v = x end }) return dmg.v end; local FD, TD = "/Game/BP/Player/PlayerCharacter.PlayerCharacter_C:FallDamage", "/Game/BP/Player/PlayerCharacter.PlayerCharacter_C:TakeDamage"
assert(fall(FD) == 50 and fall(TD) == 50)
local function im() local n = 0; for _, c in ipairs(meP.calls) do if c:find("^immune") then n = n + 1 end end return n end
pickOn("Player", "No fall damage"); meP.calls = {}; cm.Velocity = v(0, 0, -500); cm.MovementMode = 3; run(1); assert(im() == 0); cm.Velocity = v(0, 0, -1500); run(0.1); assert(im() >= 1 and meP.calls[1] == "immune1.0", "fell unprotected"); meP.DamageImmunity = 1; run(2); assert(im() >= 3); cm.MovementMode = 1; run(2); meP.calls = {}; cm.MovementMode = 3; run(1); assert(im() == 0, "cuts a longer protection short"); meP.DamageImmunity = 0; cm.MovementMode = 1; pickOn("Player", "No fall damage")
meP.HUDUI = obj("hud", { ImmunityVignette = obj("img", {}, { SetRenderOpacity = function(s, x) s.op = x end }) }); pickOn("Player", "God mode"); meP.calls = {}; run(5); assert(im() >= 2 and meP.calls[1] == "immune10.0" and meP.HUDUI.ImmunityVignette.op == 0); pickOn("Player", "God mode"); assert(meP.HUDUI.ImmunityVignette.op == 1 and meP.calls[#meP.calls] == "immune0.05"); pickOn("Player", "God mode"); run1(); run1(); assert(meP.calls[#meP.calls] == "immune10.0", "unprotected after off and on"); pickOn("Player", "God mode")

-- VIEW ----------------------------------------------------------------------
pickOn("Player", "Field of view", "140"); run(1); assert(meP.Camera.FieldOfView == 140); pickOn("Player", "Zoom"); DOWNK.Z = true; run(1); assert(meP.Camera.FieldOfView == 25); DOWNK.Z = false; run(1); assert(meP.Camera.FieldOfView == 140); pickOn("Player", "Field of view", "Normal"); run(1); assert(meP.Camera.FieldOfView == 100, "view not back"); pickOn("Player", "Zoom")
local pp = obj("PostProcessVolume", { Settings = { bOverride_AutoExposureBias = true, AutoExposureBias = 10.0 } }); pickOn("Player", "Brighter", "+2"); run(1); assert(pp.Settings.AutoExposureBias == 12); pickOn("Player", "Brighter", "+3"); run(1); assert(pp.Settings.AutoExposureBias == 13.5, "adds up"); pickOn("Player", "Brighter", "Normal"); run(1); assert(pp.Settings.AutoExposureBias == 10)
pickOn("Player", "Third person"); run(0.5); local cam = VT; assert(cam ~= meP and cam._cls == "CameraActor" and cam.loc.X == -250 and cam.loc.Z == 70, "camera"); assert(meP.Camera.world, "can't reach things"); WALL = function() return v(-100, 0, 60) end; run(0.2); assert(cam.loc.X == -85); WALL = nil
VT = obj("scope"); run(0.2); assert(VT._cls == "scope" and not meP.Camera.world); VT = meP; run(0.2); assert(VT == cam); local cams = 0; for _, o in ipairs(made) do if o._cls == "CameraActor" and not rawget(o, "_dead") then cams = cams + 1 end end; assert(cams == 1, "cameras: " .. cams)
pickOn("Player", "Third person"); assert(VT == meP and rawget(cam, "_dead") and meP.Camera.rel.X == 5)

-- ALL OFF -------------------------------------------------------------------
for _, e in ipairs({ { "Player", "God mode" }, { "Player", "Third person" }, { "Player", "Noclip" }, { "Fun", "Super push" }, { "Guns", "Explosive bullets" } }) do pickOn(e[1], e[2]) end; pickOn("Player", "Move speed", "3x"); pickOn("Fun", "Gravity", "Low"); run(1); meP.stuck = true
ensureOpen(true); keys.PAUSE(); run(1); assert(not menuPanel() and VT == meP and ws.WorldGravityZ == -980 and SPEED == 1.0 and cm.MaxWalkSpeed == 350 and cm.MovementMode == 3, "not everything off"); ensurePage("Player"); ensureOpen(false); n = #booms; fire(meP); run(0.5); assert(#booms == n)
-- shows stop too, and nothing pops up afterwards
cm.MovementMode = 1; pickOn("Fun", "Make it rain money"); pickOn("Fun", "Fireworks"); run(3); local nb, nm = #booms, #made; keys.PAUSE(); run(3); assert(#booms == nb and #made == nm, "show goes on"); for i = nm - 5, nm do assert(rawget(made[i], "_dead"), "money left") end
-- noclip off below the map: back to solid ground
meP.stuck = nil; meP.loc = v(50, 60, 10); cm.MovementMode = 1; run(0.2); pickOn("Player", "Noclip"); run(0.2); meP.loc = v(0, 0, -3000); pickOn("Player", "Noclip"); assert(meP.loc.Z == 10 and meP.loc.X == 50, "falls out of the world"); cm.MovementMode = 1; run(0.2); pickOn("Player", "Noclip"); run(0.2); meP.loc = v(500, 0, 300); WALL = function() return v(500, 0, 0) end; pickOn("Player", "Noclip"); assert(meP.loc.Z == 300); WALL = nil; cm.MovementMode = 1; meP.loc = v(0, 0)
-- at the security cameras: the lobby stays protected, and switching off still reaches your own body
pickOn("Friends", "Nobody gets hurt"); pickOn("Friends", "Friends get back up"); run(1); me.Pawn = obj("CameraBP_C", { ["Possessed Player"] = meP }); friendP.calls = {}; run(6); assert(#friendP.calls >= 2, "friends lose their protection"); down(friendP); run(1.5); assert(not friendP["Downed?"]); keys.PAUSE(); run(0.5); assert(friendP.calls[#friendP.calls] == "immune0.05"); me.Pawn = meP; run(1)
-- a gun taken out while a cheat is on goes back to its type's real values
cdo.CooldownTime, cdo["Auto?"], cdo.AddedSpread = 0.15, false, 0.5; gun.CooldownTime, gun["Auto?"], gun.AddedSpread = 0.15, false, 0.5; pickOn("Guns", "Rapid fire"); run(0.2); assert(cdo.CooldownTime == 0.06)
local gun2 = obj("Rifle_LC4_C", { MagSize = 30, BulletsLeft = 30, BulletAmount = 1, AddedSpread = 0.5, Damage = 20, CooldownTime = cdo.CooldownTime, ["Auto?"] = cdo["Auto?"] }); with(gun2, { GetClass = function() return realCls end }); gun._dead = true; meP.HoldingGun = gun2; run(0.3); pickOn("Guns", "Rapid fire"); assert(gun2.CooldownTime == 0.15 and gun2["Auto?"] == false and cdo.CooldownTime == 0.15, "still cheated " .. gun2.CooldownTime)
gun2.AddedSpread = 0.5; pickOn("Guns", "Bullets", "4x"); run(0.2); pickOn("Guns", "No recoil"); run(0.2); pickOn("Guns", "Bullets", "1x"); run(0.2); assert(gun2.AddedSpread == 0); pickOn("Guns", "No recoil"); run(0.2); assert(gun2.AddedSpread == 0.5, "spread stays " .. gun2.AddedSpread)
-- arrow keys on the friends page: somebody leaves, the same button stays chosen
ensurePage("Friends"); run(0.6); MOUSE = { X = 5, Y = 5 }; keys.DOWN_ARROW(); run1(); keys.DOWN_ARROW(); run1(); keys.DOWN_ARROW(); run1(); local b0 = did(f1, "ClientSetLocation"); friendP._dead, f1._dead = true, true; run(1); keys.RIGHT_ARROW(); run1(); run1(); assert(not grep("is up in the air") or LOG[#LOG]:find("Nobody else is here"), LOG[#LOG]); ensureOpen(false); friendP._dead, f1._dead = nil, nil; run(1)
-- a level change in the middle of everything: nothing old is touched, what's switched on comes back
meP.stuck = nil; cm.MovementMode = 1; pickOn("Player", "Third person"); pickOn("Fun", "Gravity gun"); pickOn("Fun", "Gravity", "Moon"); pickOn("Fun", "Make it rain money"); pickOn("Fun", "Fireworks"); cop.loc = v(600, 10); run(0.6); tap("E"); preMap(); for _, o in ipairs(world) do if o ~= meP and o ~= me and o ~= friendP and o ~= f1 and o._cls ~= "UserWidget" and not o.slot and (o._cls:find("_C$") or o._cls == "CameraActor" or o._cls == "WorldSettings") then o._dead = true end end
n = #made; run(2); assert(#made == n, "did something while loading"); VT = meP; ws = obj("WorldSettings", { WorldGravityZ = 0 }); keys.PAUSE(); run(6); assert(ws.WorldGravityZ == 0 and VT == meP, "pause key while loading")
for _, l in ipairs(LOG) do assert(not l:lower():find("error", 1, true) and not l:find("problem", 1, true), l) end
RESULT = "mods"
