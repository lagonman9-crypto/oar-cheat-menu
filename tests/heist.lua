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
local function obj(cls,props,methods)
  nextA=nextA+8; local a=nextA; local o=props or {}; local m=methods or {}
  m.IsValid=m.IsValid or function(s) return not rawget(s,"_dead") end
  m.GetAddress=function() return a end
  m.GetClass=function() return obj2 and obj2(cls) end
  m.GetFullName=function() return cls.." /Game/X."..cls end
  isMock[o]=true; o._cls=cls
  setmetatable(o,{__index=function(t,k) if m[k] then return m[k] end
     if rt(k)=="string" and k:match("^[A-Z]") and not k:match("%?") then return nil end end})
  world[#world+1]=o; return o end
function obj2(cls) local c={}; isMock[c]=true; return setmetatable(c,{__index={GetFName=function() return fname(cls) end,IsValid=function() return true end,GetAddress=function() return cls end,
  GetFullName=function() return "BlueprintGeneratedClass /Game/"..cls.."."..cls end,GetCDO=function() return nil end}}) end
function FindAllOf(c) local r={} for _,o in ipairs(world) do if o._cls==c and not rawget(o,"_dead") then r[#r+1]=o end end return #r>0 and r or nil end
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
  FinishSpawningActor=function(_,a) a.Value=math.floor(a.Value*1.01); truckItems[#truckItems+1]=a; truck.TotalTake=truck.TotalTake+a.Value end, SetGlobalTimeDilation=W.x})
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
-- level with host + 2 friends
won=0
local function player() return obj("PlayerCharacter_C",{Health=50,MaxHealth=100,MaxWalkSpeed=1,ReserveAmmo={}},{HasAuthority=function() return HOST end,WinGame=function() won=won+1 end,DisableInput=function(s) s.frozen=true end,EnableInput=function(s) s.frozen=false end}) end
local function ctrl(islocal) local c; c=obj("RobberController_C",{Cash=500,Level=3,Pawn=islocal and player() or nil,PlayerState=obj("ps")},{IsLocalController=function() return islocal end,HasAuthority=function() return HOST end,
  SaveCash=function(s) s.saved=s.Cash end,SaveLevel=W.x,AddEXP=function(s,a) s.xp=(s.xp or 0)+a end,["Set Multiply Value"]=function(s,v) s.mult=v end}); return c end
HOST=true; me=ctrl(true); f1=ctrl(false); f2=ctrl(false)
truck=obj("RobberTruck_C",{TotalTake=0,["CanEndGame?"]=false,MoneyOverlapper=obj("box",{}, {K2_GetComponentLocation=function() return {X=1,Y=2,Z=3} end})})
ended=0; button=obj("LeaveButton_C",{["As Robber Truck"]=truck},{EndGame=function() if truck["CanEndGame?"] then ended=ended+1 end end})
run(6)
assert(grep("level ready"),"never became ready"); assert(grep("menu widget created"),grep("error") or "no widget")
assert(#cmds==0,"fps limited without asking"); DOFPS=true
function absPos(o) local s=o.slot; local x,y=s.px,s.py; local pan=s.parent.panel; if pan then local k=pan.scale or 1; x,y=x*k+pan.slot.px,y*k+pan.slot.py end return x,y,pan end
function menuPanel() for i=#world,1,-1 do local o=world[i]; if o.slot and rawget(o,"visv")==4 and o._cls=="Border" and not rawget(o,"_dead") then return o end end end
function seen(label,exact,y) local best; for _,o in ipairs(world) do local t=rawget(o,"text"); if t and o.visv==3 and not rawget(o,"_dead") and o.slot and o.slot.parent.panel and o.slot.parent.panel.visv==4 and (exact and t==label or not exact and t:find(label,1,true)) then
   if not y or math.abs(o.slot.py-y)<8 then best=best or o end end end return best end
function clickAt(x,y,hold) MOUSE={X=x,Y=y}; run1(); DOWN,PRESSED_ON_MENU=true,menuPanel()~=nil; for _=1,hold or 2 do run1() end; DOWN=false; run1() end
function clickOn(o,dx) local x,y=absPos(o); if (o.slot.ax or 0)>0 then dx=0 end clickAt(x+(dx or 6),y+6) end
function ensureOpen(v) if (menuPanel()~=nil)~=v then keys.INS(); run1(); run1(); run1() end assert((menuPanel()~=nil)==v,"menu did not "..(v and "open" or "close")) end
TABS={"Player","Stealth","Heist","Levels","Items","NPCs","Money","Settings"}
function ensurePage(t) ensureOpen(true); clickOn((assert(seen(t,true),"tab missing "..t))); run1() end
-- click something by its exact text on a page; with a row label, the option standing next to that label
function pickOn(page,label,opt) ensurePage(page); local o=assert(seen(label,true),page.." has no "..label); if opt then o=assert(seen(opt,true,o.slot.py),label.." has no "..opt) end; clickOn(o); ensureOpen(false) end
function pick(label) ensureOpen(true); for _,t in ipairs(TABS) do clickOn((seen(t,true))); run1(); local o=seen(label,true); if o and o.slot.py>60 then clickOn(o); ensureOpen(false); return end end; error("menu entry not found: "..label) end
pickOn("Heist","FPS limit","60"); run(5); assert(cmds[#cmds]=="t.MaxFPS 60","fps limit"); assert(DISK["settings.txt"]:find("fpsIdx = 1"),"fps limit saved")
me.SettingsStruct={["Maxfps_22_9CA1EF57417717EC97479A998A48F578"]=144}; pickOn("Heist","FPS limit","Off"); run(5); assert(cmds[#cmds]=="t.MaxFPS 144","switching the limit off must give back the game's own: "..cmds[#cmds]); local nc=#cmds; run(10); assert(#cmds==nc,"keeps sending"); pickOn("Heist","FPS limit","60")
pickOn("Money","$1,000,000"); assert(#truckItems==1,grep("gift") or "no gift"); assert(truckItems[1].Value==1000000,"value "..truckItems[1].Value); assert(truckItems[1].EXP==0); assert(me.Cash==500,"host paid twice")
pickOn("Money","10,000 XP"); assert(#truckItems==2 and truckItems[2].EXP==10000 and truckItems[2].Value==0,"xp gift wrong")
local toastLine=grep("for each of you")
-- multiplier must not touch gifts
pickOn("Heist","Loot is worth","2x"); run(2); assert(truckItems[1].Value==1000000,"multiplier changed a gift")
-- limit
for _=1,120 do pickOn("Money","$1,000,000"); if grep("limit for one heist") then break end end
local total=0 for _,i in ipairs(truckItems) do total=total+i.Value end; assert(total<=100000000,"over limit "..total)
pick("Win the heist"); assert(ended==1,"not ended"); pick("Win the heist"); assert(ended==1,"ended twice")
-- sharing off / not host / solo => direct
pick("Share with the lobby"); pickOn("Money","$10,000"); assert(me.Cash==10500 and me.saved==10500 and me.mult==10500,"direct cash"); pick("Share with the lobby")
HOST=false; pickOn("Money","$10,000"); assert(me.Cash==20500,"client path"); pick("Win the heist"); assert(won==1)
HOST=true; rawset(f1,"_dead",true); rawset(f2,"_dead",true); pickOn("Money","$10,000"); assert(me.Cash==30500,"solo path")
-- level change clears everything and the menu returns
local before=#LOG; preMap(); rawset(me,"_dead",true); run(1); me=ctrl(true); f1=ctrl(false); run(6)
local back=false for i=before,#LOG do if LOG[i]:find("menu widget created",1,true) then back=true end end; assert(back,"menu did not come back")
truckItems={}; truck.TotalTake=0; pickOn("Money","$1,000,000"); assert(#truckItems==1,"gift after restart")
for _,l in ipairs(LOG) do assert(not l:find("error:",1,true), l) end
RESULT="ALL PASSED\n"..toastLine.."\nlog lines: "..#LOG.."\nfps commands: "..#cmds
