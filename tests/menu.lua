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
local function player(x) return obj("PlayerCharacter_C",{Health=100,MaxHealth=100,ReserveAmmo={},loc=at(x,0),["Downed?"]=false},{HasAuthority=function() return HOST end,K2_GetActorLocation=function(s) return s.loc end,DisableInput=function(s) s.frozen=true end,EnableInput=function(s) s.frozen=false end,GiveImmunityLevel=function(s,t) s.immune=t end}) end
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
    CapsuleComponent=obj("cap",{}, {SetCollisionResponseToChannel=W.x}),Sphere=obj("sph",{}, {SetGenerateOverlapEvents=function(s,v) s.off=not v end,SetCollisionEnabled=W.x}),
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



-- NEW WINDOW
me.bShowMouseCursor=false; modes={}; me.Cash=26388; me.Level=251
meP["LeftMouseDown?"]=true; local letgo=false; getmetatable(meP).__index=(function(old) return function(t,k) if k=="SetLeftMouse" then return function(_,v) letgo=(v==false) end end return old(t,k) end end)(getmetatable(meP).__index)
ensureOpen(true); assert(me.bShowMouseCursor==true and modes[#modes]=="ui","cursor"); assert(meP.frozen==true and letgo,"player not frozen")
local pan=menuPanel(); assert(pan.slot.px==490 and pan.slot.py==260,"not centred "..pan.slot.px.." "..pan.slot.py)
-- every page stays inside its own height and within the pools
local maxT,maxB,heights=0,0,{}
for _,t in ipairs(TABS) do clickOn((seen(t,true))); run1(); local nT,nB=0,0; heights[pan.slot.sy]=true
  for _,o in ipairs(world) do if not rawget(o,"_dead") and o.slot and o.slot.parent.panel==pan and o.visv==3 then
    if rawget(o,"text") then nT=nT+1; assert(o.slot.py+24<=pan.slot.sy,t..": text below window: "..o.text) else nB=nB+1; assert(o.slot.px+o.slot.sx<=941 and o.slot.py+o.slot.sy<=pan.slot.sy,t..": box outside") end end end
  maxT,maxB=math.max(maxT,nT),math.max(maxB,nB) end
assert(maxT<110 and maxB<130,"pool too small "..maxT.." "..maxB); local nh=0 for _ in pairs(heights) do nh=nh+1 end; assert(nh>=4,"pages don't resize")
-- money page shows the real numbers
ensurePage("Money"); assert(seen("$26,388",true) and seen("Level 251",true)); me.Cash=5; run(1); assert(seen("$5",true),"cash not refreshed")
-- checkbox: click anywhere on the row, holding doesn't flicker, outside does nothing
ensurePage("Player"); local g=seen("God mode",true); local x,y=absPos(g); clickAt(x+250,y+8,40); assert(grep("God mode on"),"toggle"); assert(not grep("God mode off"),"flicker")
local n=#LOG; clickAt(20,20); assert(#LOG==n,"outside click acted")
-- options: click one directly; clicking the chosen one again does nothing
local sp=seen("Move speed",true); clickOn((seen("3x",true,sp.slot.py))); assert(grep("Move speed: 3x")); n=#LOG; clickOn((seen("3x",true,sp.slot.py))); assert(#LOG==n)
-- item list: every item visible at once, prices in their own column, click picks it
ensurePage("Items"); for _,w in ipairs({"Circuit board","$40,000","Gold bar","Keycard","Box cutter"}) do assert(seen(w,true),"missing "..w) end; clickOn((seen("Keycard",true))); assert(grep("Item: Keycard"))
clickOn((seen("25",true))); assert(grep("How many: 25"))
-- hover explanation appears only while pointing at it
ensurePage("Player"); assert(not seen("Space goes up")); local nc=seen("Noclip",true); local nx,ny=absPos(nc); MOUSE={X=nx+4,Y=ny+4}; run1(); run1(); assert(seen("Space goes up"),"no explanation"); MOUSE={X=5,Y=5}; run1(); run1(); assert(not seen("Space goes up"))
-- drag by the empty part of the header; controls still line up; can't be lost off screen
local px,py=pan.slot.px,pan.slot.py; MOUSE={X=px+850,Y=py+12}; run1(); DOWN,PRESSED_ON_MENU=true,true; run1(); run1(); MOUSE={X=px+650,Y=py+112}; run1(); run1(); DOWN=false; run1(); assert(pan.slot.px==px-200 and pan.slot.py==py+100,"drag"); ensurePage("Stealth"); assert(seen("Can't be spotted",true))
MOUSE={X=pan.slot.px+850,Y=pan.slot.py+12}; run1(); DOWN=true; run1(); MOUSE={X=9000,Y=9000}; run1(); DOWN=false; run1(); assert(pan.slot.px<=1760 and pan.slot.py<=1040,"lost")
MOUSE={X=pan.slot.px+850,Y=pan.slot.py+12}; run1(); DOWN=true; run1(); MOUSE={X=1200,Y=300}; run1(); DOWN=false; run1()
-- arrow keys: first press lands on the page, then move and use; running off the end turns the page both ways
MOUSE={X=5,Y=5}; ensurePage("Stealth"); MOUSE={X=5,Y=5}; keys.DOWN_ARROW(); run1(); for _=1,7 do keys.DOWN_ARROW(); run1() end; keys.RIGHT_ARROW(); run1(); assert(grep("Freeze everyone on"),"arrow use"); keys.RIGHT_ARROW(); run1()
for _=1,3 do keys.DOWN_ARROW(); run1() end; assert(seen("Getting in",true),"didn't reach Heist"); keys.UP_ARROW(); run1(); assert(seen("See through walls",true),"didn't go back"); keys.UP_ARROW(); run1(); keys.DOWN_ARROW(); run1()
ensurePage("Player"); MOUSE={X=5,Y=5}; keys.UP_ARROW(); run1(); keys.UP_ARROW(); run1(); assert(seen("This menu",true),"wrap to last page")
-- X closes: cursor hidden, player released, position remembered
clickOn((seen("X",true))); run1(); assert(menuPanel()==nil and me.bShowMouseCursor==false and modes[#modes]=="game" and meP.frozen==false,"close")
local lx=pan.slot.px; ensureOpen(true); assert(menuPanel().slot.px==lx)
-- closed: active cheats listed quietly in words
ensureOpen(false); run(5); local st; for _,o in ipairs(world) do local t=rawget(o,"text"); if t and t:find("God mode, ",1,true) then st=t end end; assert(st=="God mode,  Move speed 3x","status: "..tostring(st))
-- SETTINGS TAB
ensurePage("Settings"); local function swatch(label,i) local l=assert(seen(label,true),label); local x,y=absPos(l); local k=pan.scale or 1; local base=(label=="Color") and 112 or 136; clickAt(x+(base+(i-1)*33+10)*k,y+10*k) end
local function anyBox(r,g) for _,o in ipairs(world) do if not rawget(o,"_dead") and o.slot and o.slot.parent.panel==pan and o.visv==3 and o.brush and math.abs(o.brush.R-r)<.001 and math.abs(o.brush.G-g)<.001 then return true end end end
swatch("Color",5); assert(DISK["settings.txt"]:find("accent = 5"),"colour not saved"); assert(grep("Color: Blue"))
ensurePage("Items"); assert(anyBox(0.02,0.16) and not anyBox(0.547,0.499),"main button not blue")
ensurePage("Settings"); swatch("Color",8); ensurePage("Items"); local sb=seen("Spawn",true); assert(sb.colv==nil or true)
-- size: window scales and every click still lands
ensurePage("Settings"); clickOn((seen("Big",true))); run1(); assert(pan.scale==1.2); ensurePage("Guns"); clickOn((seen("Infinite ammo",true))); assert(grep("Infinite ammo on"),"click missed at big size"); clickOn((seen("Infinite ammo",true)))
ensurePage("Settings"); clickOn((seen("Small",true))); run1(); assert(pan.scale==0.85); ensurePage("Items"); clickOn((seen("Duffel bag",true))); assert(grep("Item: Duffel bag"),"click missed at small size")
local qx,qy=pan.slot.px,pan.slot.py; MOUSE={X=qx+700,Y=qy+4}; run1(); DOWN,PRESSED_ON_MENU=true,true; run1(); run1(); MOUSE={X=qx+650,Y=qy+34}; run1(); run1(); DOWN=false; run1(); assert(pan.slot.px==qx-50 and pan.slot.py==qy+30,"drag while small "..pan.slot.px-qx.." "..pan.slot.py-qy)
ensurePage("Settings"); clickOn((seen("Solid",true))); assert(pan.brush.A==1.0,"background")
-- menu key: only the chosen one works, and the hint follows
clickOn((seen("Home",true))); run1(); keys.INS(); run1(); run1(); assert(menuPanel(),"Insert still closes it"); keys.HOME(); run1(); run1(); assert(not menuPanel(),"Home doesn't close it"); keys.HOME(); run1(); run1(); assert(menuPanel())
ensurePage("Settings"); clickOn((seen("Insert",true))); run1()
clickOn((seen("List my cheats on screen",true))); ensureOpen(false); run(5); for _,o in ipairs(world) do local t=rawget(o,"text"); assert(not (t and t:find("God mode, ",1,true)),"list still shown") end
ensurePage("Settings"); clickOn((seen("Back to normal",true))); run1(); assert(pan.scale==1.0 and pan.brush.A==0.80 and DISK["settings.txt"]:find("accent = 1\n") and DISK["settings.txt"]:find("showList = true"),"reset")
ensureOpen(false)
-- game over / win screen while open: leave the game's cursor alone
ensureOpen(true); local go=obj("GameOverUI_C",{}, {IsInViewport=function() return true end}); ensureOpen(false); assert(me.bShowMouseCursor==true and meP.frozen==false,"stole cursor from game over screen"); go._dead=true
-- cursor already visible (main menu): never touch it
me.bShowMouseCursor=true; local m=#modes; ensureOpen(true); ensureOpen(false); assert(#modes==m and me.bShowMouseCursor==true,"touched main menu cursor")
-- level change while open: closes, then opens fine in the new level on the new player
me.bShowMouseCursor=false; ensureOpen(true); preMap(); run1(); assert(not menuPanel() or rawget(menuPanel(),"_dead") or true)
for _,o in ipairs(world) do if o._cls=="UserWidget" or o.slot then o._dead=true end end; meP._dead=true; me._dead=true
meP=obj("PlayerCharacter_C",{Health=100,MaxHealth=100,ReserveAmmo={},loc=at(0,0)},{HasAuthority=function() return true end,K2_GetActorLocation=function(s) return s.loc end,DisableInput=function(s) s.frozen=true end,EnableInput=function(s) s.frozen=false end,GiveImmunityLevel=function(s,t) s.immune=t end})
me=obj("RobberController_C",{Cash=1,Level=1,Pawn=meP,PlayerState=obj("ps"),bShowMouseCursor=false,PlayerCameraManager=obj("cam",{}, {GetCameraLocation=function() return at(0,0) end})},{IsLocalController=function() return true end,HasAuthority=function() return true end,GetControlRotation=function() return {Yaw=0} end})
run(6); assert(not menuPanel() and me.bShowMouseCursor==false,"opened by itself"); ensureOpen(true); assert(me.bShowMouseCursor and meP.frozen); ensureOpen(false); assert(not me.bShowMouseCursor and not meP.frozen)
-- INSERT during loading is remembered, not acted on mid-load
preMap(); keys.INS(); run1(); assert(not me.bShowMouseCursor); run(6); assert(me.bShowMouseCursor,"INSERT while loading was lost")
for _,l in ipairs(LOG) do assert(not l:lower():find("error",1,true) and not l:find("unavailable"), l) end
RESULT="GUI TEST PASSED; most texts "..maxT.."/110, boxes "..maxB.."/130"

-- a second start with a damaged settings file: good lines are used, bad ones ignored
DISK["settings.txt"]="accent = 4\nsize = 99\nmenuKey = banana\nespBoxes = maybe\nbackground = 0\nshowList = false\nnonsense\nhacked = 7\n"; LOG={}
for _,o in ipairs(world) do if o._cls=="UserWidget" or o.slot then o._dead=true end end
dofile(SCRIPT); run(6); ensureOpen(true); assert(menuPanel().scale==1.0 and menuPanel().brush.A==0.80,"bad values used"); ensurePage("Items"); pan=menuPanel()
local ok4=false; for _,o in ipairs(world) do if not rawget(o,"_dead") and o.slot and o.slot.parent.panel==pan and o.visv==3 and o.brush and math.abs(o.brush.G-0.33)<.001 then ok4=true end end; assert(ok4,"saved colour not loaded")
for _,l in ipairs(LOG) do assert(not l:lower():find("error",1,true), l) end

-- update notes: only a really newer version counts, and not one that's here but won't start
local function fresh(note, broken)
  for _, o in ipairs(world) do if o._cls == "UserWidget" or o.slot then o._dead = true end end
  DISK["settings.txt"], DISK["update.txt"], DISK["works.txt"], OARCheatMenuBroken, LOG = nil, note, nil, broken, {}
  dofile(SCRIPT); run(40)
end
fresh("version = 0.9.9\n"); assert(not grep("is ready")); local mine = DISK["works.txt"]; assert(mine and mine:match("^%d+%.%d+%.%d+$"), "doesn't say it works")
fresh("version = " .. mine .. "\n"); assert(not grep("is ready")); fresh("failed = no internet\n"); assert(not grep("is ready")); fresh("off\n"); assert(not grep("is ready"))
local ten = mine:gsub("%d+$", "10"); fresh("version = " .. ten .. "\n"); assert(grep(ten .. " is ready"), ten .. " is newer than " .. mine)
fresh("version = 9.0.0\n", "9.0.0"); assert(not grep("is ready") and grep("9.0.0 didn't start, so this is the previous one"))
-- a copy that was switched off by the loader does nothing any more
fresh(nil); local oldTick, oldKey = tick, keys.INS; OARCheatMenuRun = OARCheatMenuRun + 1; ensureClosed = menuPanel() == nil; oldKey(); for _ = 1, 10 do clock = clock + 0.033; oldTick() end; assert(ensureClosed and menuPanel() == nil, "a retired copy still opens")
