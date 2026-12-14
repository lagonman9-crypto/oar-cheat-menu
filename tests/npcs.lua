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
  m.GetFullName=function() return cls.." /Game/X."..cls end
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
function StaticFindObject(p) if p:find("/Game/BP/NPC/") then return obj("cls",{npc=p:match("%.(.+)$"),path=p}) elseif p:find("NavigationSystem") then return nav elseif p:find("NetPush") then return push
  elseif p:find("KismetMath") then return obj("KML",{}, {GetForwardVector=function() return {X=1,Y=0,Z=0} end,GetRightVector=function() return {X=0,Y=1,Z=0} end}) end; return oldFind(p) end
spawned={}
local g=StaticFindObject("GameplayStatics"); getmetatable(g).__index=(function(old) return function(t,k)
  if k=="BeginDeferredActorSpawnFromClass" then return function(_,_,cls,tr) return npc(cls.npc,tr.Translation) end end
  if k=="FinishSpawningActor" then return function(_,a) spawned[#spawned+1]=a; a:SetTarget(nil) end end
  return old(t,k) end end)(getmetatable(g).__index)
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

local function set(label,times) for _=1,times do pick(label) end end
local function aliveOf(team) local n=0 for _,o in ipairs(spawned) do if o.team==team and not o["Dead?"] and not o._dead then n=n+1 end end return n end
-- 3 enemies: pure game AI, untouched
pickOn("NPCs","Spawn"); assert(#spawned==3 and spawned[1]._cls=="NPC_Police_regular_C",#spawned); assert(spawned[1].HitChance==0.5 and not spawned[1].PawnSensing._dead,"enemy was modified")
for _,o in ipairs(spawned) do assert(o.CapsuleComponent.ch6==0 and o.Mesh.ch6==0 and o.CapsuleComponent.ignores[meP] and meP.CapsuleComponent.ignores[o],"walk-through: "..o._cls) end
run(1); assert(waves.MaxPoliceAmount==13,"waves "..waves.MaxPoliceAmount); assert(spawned[1].TargetPlayer==meP)
pick("Remove everyone I spawned"); run(1); assert(waves.MaxPoliceAmount==10,"wave reset "..waves.MaxPoliceAmount); spawned={}
-- hunters never stay on me
pickOn("NPCs","Enemy, but leaves me alone"); pickOn("NPCs","Spawn"); run(1); for _,o in ipairs(spawned) do assert(o.TargetPlayer==friendP,"hunter targets me"); end
spawned[1].TargetPlayer=meP; run(0.6); assert(spawned[1].TargetPlayer==friendP); pick("Remove everyone I spawned"); spawned={}
-- bodyguards
pickOn("NPCs","Bodyguard"); pickOn("NPCs","Spawn"); assert(#spawned==3); local G=spawned
for _,o in ipairs(spawned) do assert(o.CapsuleComponent.ch6==0 and o.Mesh.ch6==0 and o.CapsuleComponent.ignores[meP] and meP.CapsuleComponent.ignores[o],"walk-through: "..o._cls) end
for _,o in ipairs(G) do assert(o.HitChance==0 and o.PawnSensing._dead and o.Sphere.off and o.Health==400,"guard setup") end
run(1); for _,o in ipairs(G) do assert(o.TargetPlayer==meP and o["Sensing?"]==false,"guard should follow quietly") end
local st=stats.settarget; run(5); assert(stats.settarget==st,"guards re-target while idle")
-- stealth: calm security guard is left alone, alarmed one is not
local sec=npc("NPC_Guard_C",at(800,0)); run(3); assert(sec.Health==100,"broke stealth"); sec["Alert?"]=true; run(6); assert(sec["Dead?"],"alarmed guard survived")
assert(sec.lastBy._cls:find("Police"),"kill credited wrongly")
-- firefight: 4 cops, they shoot back
local cops={} for i=1,4 do cops[i]=npc("NPC_Police_regular_C",at(1200+i*60,0)); cops[i].TargetPlayer=meP end
st=stats.settarget; run(2); assert(stats.settarget-st<40,"target flapping "..stats.settarget-st); local hurt=false; for _,o in ipairs(G) do if o.Health<400 then hurt=true end end
run(15); for _,c in ipairs(cops) do assert(c["Dead?"],"cop survived") end; assert(hurt,"cops never shot back")
run(1); for _,o in ipairs(G) do if not o["Dead?"] then assert(o.TargetPlayer==meP and not o["Sensing?"],"guard didn't return") end end
assert(meP.Health==100 and friendP.Health==100)
-- wall: no shooting through it
local hid=npc("NPC_Police_Swat_C",at(900,0)); walls[hid]=true; run(3); assert(hid.Health==125,"shot through wall"); hid._dead=true
-- orders
pickOn("NPCs","Follow me, hold fire"); local c=npc("NPC_Police_regular_C",at(900,0)); run(3); assert(c.Health==100,"hold fire ignored"); c._dead=true
pickOn("NPCs","Stay here and fight"); run(1); assert(G[1]["Dead?"] or G[1].CharacterMovement.MaxWalkSpeed==0,"stay"); pickOn("NPCs","Follow me and fight"); run(1); assert(G[1]["Dead?"] or G[1].CharacterMovement.MaxWalkSpeed==400,"resume")
-- leash, invincible, kill-all and freeze leave guards alone
pick("They can't die"); for _,o in ipairs(G) do o.loc=at(9000,0) end; run(1); for _,o in ipairs(G) do if not o["Dead?"] then assert(o.loc.X<1000,"leash"); assert(o.Health==400) end end
local x=npc("NPC_Police_regular_C",at(99999,0)); pick("Kill guards and cops"); assert(x["Dead?"]); pick("Freeze everyone"); run(1); for _,o in ipairs(G) do if not o["Dead?"] then assert(o.Health==400 and o.CustomTimeDilation==nil,"own cheat hit a guard") end end; pick("Freeze everyone")
-- a guard deleted by the engine mid-fight must not be touched
local y=npc("NPC_Police_regular_C",at(700,0)); run(0.5); G[1]._dead=true; run(2)
-- cap, wrong type, client
pickOn("NPCs","20"); for _=1,6 do pickOn("NPCs","Spawn") end; run(1); local n=0 for _,o in ipairs(world) do if o._cls:find("NPC_Police") and not rawget(o,"_dead") and not o["Dead?"] then n=n+1 end end; assert(n<=61,"cap "..n); assert(grep("No more than 60"))
pick("Remove everyone I spawned"); pickOn("NPCs","Interceptor"); local b=#spawned; pickOn("NPCs","Spawn"); assert(#spawned==b and grep("can only be an enemy")); HOST=false; pickOn("NPCs","Spawn"); assert(#spawned==b and grep("Only the host")); HOST=true
-- level change forgets everybody
pickOn("NPCs","Cop"); pickOn("NPCs","Spawn"); preMap(); run(6); assert(grep("level ready"))
for _,l in ipairs(LOG) do assert(not l:find("error",1,true), l) end
RESULT="BATTLE TEST PASSED; max-cap and cleanup ok; log lines "..#LOG
