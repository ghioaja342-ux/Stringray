-- Stringray | client-only reconstruction 0.1
-- Independent implementation, not a recovered Google source or a 78-feature release.
local Players = game:GetService('Players')
local RunService = game:GetService('RunService')
local UIS = game:GetService('UserInputService')
local Workspace = game:GetService('Workspace')
local LP = Players.LocalPlayer
if not LP then return end
local PG = LP:WaitForChild('PlayerGui')
local previous = PG:FindFirstChild('StringrayHub')
if previous then previous:Destroy() end
local S = {flags={}, rows={}, pages={}, links={}, originals={}, marks={}, target=LP.Name, speed=24, jump=70, flySpeed=45, fov=70, alive=true}
local BLUE = Color3.fromRGB(36,107,205)
local DARK = Color3.fromRGB(24,33,47)
local PANEL = Color3.fromRGB(32,45,64)
local WHITE = Color3.fromRGB(242,246,252)
local MUTED = Color3.fromRGB(158,176,199)
local function new(class, props, parent)
 local x=Instance.new(class)
 for k,v in pairs(props or {}) do x[k]=v end
 x.Parent=parent
 return x
end
local function round(x,n) new('UICorner',{CornerRadius=UDim.new(0,n or 5)},x) end
local function button(parent,text,size,pos)
 local b=new('TextButton',{Text=text,Size=size,Position=pos or UDim2.new(),BackgroundColor3=PANEL,TextColor3=WHITE,BorderSizePixel=0,Font=Enum.Font.Gotham,TextSize=13,AutoButtonColor=true},parent)
 round(b,4); return b
end
local gui=new('ScreenGui',{Name='StringrayHub',ResetOnSpawn=false,IgnoreGuiInset=false},PG)
local main=new('Frame',{Size=UDim2.fromOffset(550,390),Position=UDim2.new(.5,-275,.5,-195),BackgroundColor3=DARK,BorderSizePixel=0,ClipsDescendants=true},gui); round(main,8)
local scale=new('UIScale',{},main)
local function fit()
 local c=Workspace.CurrentCamera
 if c then local v=c.ViewportSize; scale.Scale=math.clamp(math.min((v.X-20)/550,(v.Y-20)/390),.45,1) end
end
fit()
local top=new('Frame',{Size=UDim2.new(1,0,0,42),BackgroundColor3=BLUE,BorderSizePixel=0},main); round(top,8)
local title=new('TextLabel',{Text='  STRINGRAY',Size=UDim2.new(1,-110,1,0),BackgroundTransparency=1,TextColor3=WHITE,Font=Enum.Font.GothamBold,TextSize=18,TextXAlignment=Enum.TextXAlignment.Left},top)
local close=button(top,'×',UDim2.fromOffset(42,32),UDim2.new(1,-46,0,5))
local minimize=button(top,'–',UDim2.fromOffset(38,32),UDim2.new(1,-87,0,5))
local languageButton=button(top,'EN',UDim2.fromOffset(38,32),UDim2.new(1,-128,0,5)); languageButton.TextSize=11
title.Size=UDim2.new(1,-170,1,0)
local nav=new('Frame',{Position=UDim2.fromOffset(0,42),Size=UDim2.new(0,120,1,-66),BackgroundColor3=PANEL,BorderSizePixel=0},main)
local body=new('Frame',{Position=UDim2.fromOffset(126,48),Size=UDim2.new(1,-132,1,-76),BackgroundTransparency=1},main)
local status=new('TextLabel',{Text='Stringray | client-side build | test in-game',Position=UDim2.new(0,5,1,-24),Size=UDim2.new(1,-10,0,22),BackgroundTransparency=1,TextColor3=MUTED,Font=Enum.Font.Gotham,TextSize=10,TextXAlignment=Enum.TextXAlignment.Left},main)
local function note(t) status.Text=t end
local function track(c) S.links[#S.links+1]=c; return c end
local function char() local c=LP.Character; if not c then return end; return c,c:FindFirstChildOfClass('Humanoid'),c:FindFirstChild('HumanoidRootPart') end
local function camera() return Workspace.CurrentCamera end
local function target()
 for _,p in ipairs(Players:GetPlayers()) do if p~=LP and p.Name:lower()==S.target:lower() then return p end end
end
local function targetRoot() local p=target(); return p and p.Character and p.Character:FindFirstChild('HumanoidRootPart') end
local function save(obj,key)
 if not obj then return end
 local t=S.originals[obj] or {}; S.originals[obj]=t
 if t[key]==nil then local ok,v=pcall(function() return obj[key] end); if ok then t[key]=v end end
end
local function restore(obj,key)
 local t=S.originals[obj]; if t and t[key]~=nil then pcall(function() obj[key]=t[key] end); t[key]=nil end
end
local function setFlag(k,v) S.flags[k]=v; if S.rows[k] then S.rows[k].Text=S.labels[k]..(v and '  [ON]' or '  [OFF]'); S.rows[k].BackgroundColor3=v and BLUE or PANEL end end
S.labels={}
local function tab(name)
 local p=new('ScrollingFrame',{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=4,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new(),Visible=false},body)
 local layout=new('UIListLayout',{Padding=UDim.new(0,5),SortOrder=Enum.SortOrder.LayoutOrder},p)
 S.pages[name]=p
 local count=0; for _ in pairs(S.pages) do count=count+1 end
 local b=button(nav,name,UDim2.new(1,-8,0,38),UDim2.fromOffset(4,(count-1)*42+4))
 track(b.Activated:Connect(function() for n,v in pairs(S.pages) do v.Visible=n==name end end))
 if count==1 then p.Visible=true end
 return p
end
local function row(page,k,label,mode,fn)
 S.labels[k]=label
 local b=button(page,label..(mode=='toggle' and '  [OFF]' or ''),UDim2.new(1,-8,0,36))
 S.rows[k]=b
 if mode=='unavailable' then b.Text=label..'  [N/A]'; b.TextColor3=MUTED end
 track(b.Activated:Connect(function()
  local ok,err=pcall(function()
   if mode=='unavailable' then note(label..': not implemented in this build')
   elseif mode=='toggle' then local v=not S.flags[k]; if fn then fn(v) end; setFlag(k,v)
   else fn() end
  end)
  if not ok then note(label..': '..tostring(err)); warn('[Stringray]',err) end
 end))
 return b
end
local function input(page,placeholder,default,callback)
 local b=new('TextBox',{Text=default or '',PlaceholderText=placeholder,ClearTextOnFocus=false,Size=UDim2.new(1,-8,0,34),BackgroundColor3=PANEL,TextColor3=WHITE,PlaceholderColor3=MUTED,Font=Enum.Font.Gotham,TextSize=13},page); round(b,4)
 track(b.FocusLost:Connect(function() callback(b.Text) end)); return b
end
local function dash(v,n) local _,_,r=char(); if r then r.CFrame=r.CFrame+v*n end end
local function moveDash(x,z,n) local _,_,r=char(); if r then dash(r.CFrame.RightVector*x+r.CFrame.LookVector*z,n) end end
local function tp(cf) local _,_,r=char(); if r and cf then r.CFrame=cf; r.AssemblyLinearVelocity=Vector3.zero end end
local function humanoidProp(key,value)
 return function(on) local _,h=char(); if h then if on then save(h,key); h[key]=value() else restore(h,key) end end end
end
local function toggleSimple(page,k,label,fn) return row(page,k,label,'toggle',fn) end
local function action(page,k,label,fn) return row(page,k,label,'action',fn) end
local function unavailable(page,k,label) return row(page,k,label,'unavailable') end
local move=tab('ZOOMIEZ')
input(move,'WalkSpeed','24',function(v) S.speed=math.clamp(tonumber(v) or 24,0,100) end)
input(move,'JumpPower','70',function(v) S.jump=math.clamp(tonumber(v) or 70,0,200) end)
input(move,'Fly speed','45',function(v) S.flySpeed=math.clamp(tonumber(v) or 45,5,150) end)
local flyKeys={}
local function fly(on)
 if on then local _,h,r=char(); if not h or not r then error('No character') end; save(h,'PlatformStand'); h.PlatformStand=true; S.flyY=0
 else local _,h,r=char(); if h then restore(h,'PlatformStand') end; if r then r.AssemblyLinearVelocity=Vector3.zero end end
end
for _,v in ipairs({{'fly','THE QUICKSTER / INSTANT TRANSMISSION',fly},{'noclip','GOIN GHOST',function() end},{'bunny','BUNNY HOP',function() end},{'infinite','BOINGY BOINGY',function() end},{'speed','GOTTA GO FAST',humanoidProp('WalkSpeed',function() return S.speed end)},{'jump','TO INFINITY N BEYOND',humanoidProp('JumpPower',function() return S.jump end)},{'freeze','STOP RIGHT THERE',function(on) local _,_,r=char(); if r then save(r,'Anchored'); if on then r.Anchored=true else restore(r,'Anchored') end end end},{'swim','DOLPHIN DIVE',function(on) local _,h=char(); if h then if on then h:ChangeState(Enum.HumanoidStateType.Swimming) else h:ChangeState(Enum.HumanoidStateType.GettingUp) end end end}}) do toggleSimple(move,v[1],v[2],v[3]) end
for _,v in ipairs({{'dash','FLASH STEP',0,1,15},{'back','BACK DAT UP',0,-1,15},{'left','SIDE STEP LEFT',-1,0,12},{'right','SIDE STEP RIGHT',1,0,12}}) do action(move,v[1],v[2],function() moveDash(v[3],v[4],v[5]) end) end
for _,v in ipairs({{'up','ELEVATOR UP',25},{'down','ELEVATOR DOWN',-25}}) do action(move,v[1],v[2],function() dash(Vector3.yAxis,v[3]) end) end
for _,v in ipairs({{'sky','SKY WALKER'},{'spider','SPIDER-MAN'},{'fall','NO FALL DAMAGE'},{'moon','MOON BOOTS'},{'ice','FLOOR IS ICE'},{'spin','SPIN ME RIGHT ROUND'},{'resume','I ALWAYS COME BACK'},{'water','WALK ON WATA'},{'parkour','PARKOUR!'},{'ceiling','DINNERBONE'},{'grip','GRIPPY BOOTS'}}) do unavailable(move,v[1],v[2]) end
local view=tab('PEEPIN')
input(view,'Exact player username',LP.Name,function(v) S.target=v end)
input(view,'FOV 1–120','70',function(v) S.fov=math.clamp(tonumber(v) or 70,1,120) end)
toggleSimple(view,'spectate','I SEE U',function(on) local c=camera(); local p=target(); if not c then return end; if on then if not p or not p.Character then error('Target unavailable') end; local h=p.Character:FindFirstChildOfClass('Humanoid'); if not h then error('No target humanoid') end; save(c,'CameraSubject'); c.CameraSubject=h else restore(c,'CameraSubject') end end)
toggleSimple(view,'fov','ZOOM ZOOM EYES',function(on) local c=camera(); if c then if on then save(c,'FieldOfView'); c.FieldOfView=S.fov else restore(c,'FieldOfView') end end end)
action(view,'coords','WHERE U AT BRO',function() local _,_,r=char(); if not r then return end; local p=r.Position; local t=string.format('%.2f, %.2f, %.2f',p.X,p.Y,p.Z); if type(setclipboard)=='function' then setclipboard(t) end; note(t) end)
action(view,'next','CHANNEL SURFER NEXT',function() local a=Players:GetPlayers(); if #a<2 then return end; for i,p in ipairs(a) do if p.Name==S.target then for j=1,#a do local q=a[(i+j-1)%#a+1]; if q~=LP then S.target=q.Name; note('Target: '..q.Name); return end end end end; for _,p in ipairs(a) do if p~=LP then S.target=p.Name; break end end end)
local freeKeys={}
toggleSimple(view,'freecam','SPOOKY GHOST CAM',function(on) local c=camera(); if not c then return end; if on then if S.flags.spectate then error('Disable spectate first') end; save(c,'CameraType'); S.freeCF=c.CFrame; c.CameraType=Enum.CameraType.Scriptable else restore(c,'CameraType') end end)
action(view,'drop','DROP RIGHT HERE',function() if S.freeCF then tp(S.freeCF) else note('Enable freecam first') end end)
for _,v in ipairs({{'jitter','CALM DOWN CAM'},{'zoom','INFINITE ZOOM'},{'clip','NO CAMERA WALL CLIP'},{'outline','SHINY HOOMANS & NPCS'},{'xray','X-RAY WALLZ 50%'},{'loot','LOOT GOBLIN'},{'power','POWER LEVEL OVER 9000'}}) do unavailable(view,v[1],v[2]) end
local shield=tab('SHIELDZ')
local function stateToggle(st) return function(on) local _,h=char(); if h then if on then h:ChangeState(st) else h:ChangeState(Enum.HumanoidStateType.GettingUp) end end end end
toggleSimple(shield,'antisit','NO CHAIRZ PLZ',stateToggle(Enum.HumanoidStateType.GettingUp))
toggleSimple(shield,'antitrip','NO RAGDOLL PLZ',function() end)
toggleSimple(shield,'speedlock','NO SLOWDOWN',function() end)
toggleSimple(shield,'antifling','CAPTAIN MAGMA SHIELD',function() end)
for _,v in ipairs({{'void','NO TOUCHY DA VOID'},{'afk','NO SLEEPIN ON DA JOB'},{'screen','NO SCREEN BLOCK'},{'drop','NO DROP TOOL'},{'wall','BRICK WALL'},{'cage','CANT HOLD ME'},{'escape','PEACE OUT'},{'sense','AH MY SPIDEY SENSES'},{'safe','WATCH OUT MR PRESIDENT'},{'chug','CHUG JUG'}}) do unavailable(shield,v[1],v[2]) end
local gear=tab('GADGETZ')
input(gear,'Exact player username',LP.Name,function(v) S.target=v end)
action(gear,'tp','BEAM ME UP SCOTTY',function() local r=targetRoot(); if r then tp(r.CFrame*CFrame.new(0,0,3)) else note('Target unavailable') end end)
toggleSimple(gear,'looptp','STALKER MODE',function() end)
action(gear,'save','SAVE DIS SPOT',function() local _,_,r=char(); if r then S.waypoint=r.CFrame; note('Waypoint saved') end end)
action(gear,'return','BACK TO SPOT',function() if S.waypoint then tp(S.waypoint) else note('No waypoint') end end)
action(gear,'server','COPY SERVER ID',function() if type(setclipboard)=='function' then setclipboard(game.JobId) else note(game.JobId) end end)
action(gear,'rejoin','REJOIN',function() game:GetService('TeleportService'):TeleportToPlaceInstance(game.PlaceId,game.JobId,LP) end)
for _,v in ipairs({{'clicktp','POINT N YEET'},{'mine','GIVE SUBSPACE TRIPMINE'},{'carpet','GIVE MAGIC CARPET'},{'gravity','GIVE GRAVITY COIL'},{'coil','GIVE SPEED COIL'},{'btools','BTOOLS'},{'prompt','INSTANT INTERACT'},{'doors','UNLOCK ALL DOORS'},{'collect','GRAB ALL DROPS / GIMME DAT'},{'click','AUTO CLICKER'},{'lag','STOP LAGGIN PLZ'},{'hop','SERVER HOP'},{'reset','OOF RESET / PANIK FIX'},{'death','SPEEDRUN DEATH'},{'delete','ERASE DAT / CTRL+Z'},{'equip','STRAP UP'},{'admin','SNITCH ALERT'}}) do unavailable(gear,v[1],v[2]) end

-- English is the default. Lolcat restores the original playful labels.
local languageMode='English'
local englishLabels={
 ['ZOOMIEZ']='Movement',['PEEPIN']='Players & Visuals',['SHIELDZ']='Defense',['GADGETZ']='Gadgets',
 ['THE QUICKSTER / INSTANT TRANSMISSION']='Fly',['GOIN GHOST']='Noclip',['BUNNY HOP']='Bunny Hop',
 ['BOINGY BOINGY']='Infinite Jump',['GOTTA GO FAST']='Walk Speed',['TO INFINITY N BEYOND']='Jump Power',
 ['STOP RIGHT THERE']='Freeze',['DOLPHIN DIVE']='Swim',['FLASH STEP']='Dash Forward',
 ['BACK DAT UP']='Dash Backward',['SIDE STEP LEFT']='Dash Left',['SIDE STEP RIGHT']='Dash Right',
 ['ELEVATOR UP']='Move Up',['ELEVATOR DOWN']='Move Down',['SKY WALKER']='Sky Walk',
 ['SPIDER-MAN']='Wall Climb',['NO FALL DAMAGE']='No Fall Damage',['MOON BOOTS']='Moon Boots',
 ['FLOOR IS ICE']='Ice Floor',['SPIN ME RIGHT ROUND']='Spin',['I ALWAYS COME BACK']='Return to Saved Position',
 ['WALK ON WATA']='Walk on Water',['PARKOUR!']='Wall Hop',['DINNERBONE']='Ceiling Stick',
 ['GRIPPY BOOTS']='Wall Grip',['I SEE U']='Spectate Player',['ZOOM ZOOM EYES']='Field of View',
 ['WHERE U AT BRO']='Copy Coordinates',['CHANNEL SURFER NEXT']='Spectate Next Player',
 ['SPOOKY GHOST CAM']='Free Camera',['DROP RIGHT HERE']='Teleport to Camera Position',
 ['CALM DOWN CAM']='Camera Shake Filter',['INFINITE ZOOM']='Extended Camera Zoom',
 ['NO CAMERA WALL CLIP']='Camera Collision',['SHINY HOOMANS & NPCS']='Highlight Players and NPCs',
 ['X-RAY WALLZ 50%']='X-Ray',['LOOT GOBLIN']='Highlight Collectibles',
 ['POWER LEVEL OVER 9000']='Player Speed and Health Scanner',['NO CHAIRZ PLZ']='Anti-Sit',
 ['NO RAGDOLL PLZ']='Anti-Ragdoll',['NO SLOWDOWN']='Anti-Slowdown',
 ['CAPTAIN MAGMA SHIELD']='Anti-Fling',['NO TOUCHY DA VOID']='Void Protection',
 ['NO SLEEPIN ON DA JOB']='Anti-AFK',['NO SCREEN BLOCK']='Anti-Obstruction',
 ['NO DROP TOOL']='Anti-Tool Drop',['BRICK WALL']='Anti-Knockback',['CANT HOLD ME']='Anti-Trap',
 ['PEACE OUT']='Low Health Auto-Escape',['AH MY SPIDEY SENSES']='Threat Detection',
 ['WATCH OUT MR PRESIDENT']='Save Safe Spot',['CHUG JUG']='Auto Heal',
 ['BEAM ME UP SCOTTY']='Teleport to Player',['STALKER MODE']='Follow Player',
 ['SAVE DIS SPOT']='Save Position',['BACK TO SPOT']='Return to Saved Position',
 ['COPY SERVER ID']='Copy Server ID',['REJOIN']='Rejoin Server',['POINT N YEET']='Click to Teleport',
 ['GIVE SUBSPACE TRIPMINE']='Subspace Tripmine',['GIVE MAGIC CARPET']='Magic Carpet',
 ['GIVE GRAVITY COIL']='Gravity Coil',['GIVE SPEED COIL']='Speed Coil',['BTOOLS']='Building Tools',
 ['INSTANT INTERACT']='Instant Interact',['UNLOCK ALL DOORS']='Unlock Doors',
 ['GRAB ALL DROPS / GIMME DAT']='Collect Drops',['AUTO CLICKER']='Auto Clicker',
 ['STOP LAGGIN PLZ']='Reduce Effects',['SERVER HOP']='Server Hop',
 ['OOF RESET / PANIK FIX']='Reset Character',['SPEEDRUN DEATH']='Reset Character',
 ['ERASE DAT / CTRL+Z']='Click Delete / Undo',['STRAP UP']='Auto Equip Best Tool',['SNITCH ALERT']='Moderator Detector'
}
local originalRowLabels={}
for k,v in pairs(S.labels) do originalRowLabels[k]=v end
local originalTabs={}
for name in pairs(S.pages) do originalTabs[name]=name end
local function applyLanguage(english)
 for name,page in pairs(S.pages) do
  for _,obj in ipairs(page:GetChildren()) do
   if obj:IsA('TextButton') then
    local key
    for k,b in pairs(S.rows) do if b==obj then key=k; break end end
    if key then
     local old=originalRowLabels[key]
     local label=english and (englishLabels[old] or old) or old
     S.labels[key]=label
     if obj.Text:find('%[N/A%]') then obj.Text=label..'  [N/A]'
     elseif S.flags[key]~=nil then obj.Text=label..(S.flags[key] and '  [ON]' or '  [OFF]')
     else obj.Text=label end
    end
   end
  end
 end
 for name,page in pairs(S.pages) do
  local navButton
  for _,b in ipairs(nav:GetChildren()) do if b:IsA('TextButton') and ((b.Text==name) or (b:GetAttribute('StringrayTab')==name)) then navButton=b; break end end
  if navButton then navButton:SetAttribute('StringrayTab',name); navButton.Text=english and (englishLabels[name] or name) or name end
 end
 languageButton.Text=english and 'EN' or 'LOL'
 languageMode=english and 'English' or 'Lolcat'
 note('Language: '..languageMode)
end
track(languageButton.Activated:Connect(function() applyLanguage(languageMode~='English') end))
applyLanguage(true)

-- Shift Lock: native-style mouse lock on desktop, shoulder camera + facing lock on touch.
local shiftLockOn=false
local shiftLockStep='StringrayShiftLock'
local oldMouseBehavior,oldMouseIcon,oldCameraOffset,oldAutoRotate
local function setShiftLock(on)
 local _,hum,root=char(); local cam=camera()
 if not hum or not root or not cam then error('Character or camera is not ready') end
 if on==shiftLockOn then return end
 shiftLockOn=on
 if on then
  oldMouseBehavior=UIS.MouseBehavior; oldMouseIcon=UIS.MouseIconEnabled
  oldCameraOffset=hum.CameraOffset; oldAutoRotate=hum.AutoRotate
  hum.CameraOffset=Vector3.new(1.75,0,0); hum.AutoRotate=false
  if not UIS.TouchEnabled then UIS.MouseBehavior=Enum.MouseBehavior.LockCenter; UIS.MouseIconEnabled=false end
  RunService:BindToRenderStep(shiftLockStep,Enum.RenderPriority.Camera.Value+1,function()
   local _,h,r=char(); local c=camera(); if not h or not r or not c then return end
   local look=Vector3.new(c.CFrame.LookVector.X,0,c.CFrame.LookVector.Z)
   if look.Magnitude>0.001 then r.CFrame=CFrame.lookAt(r.Position,r.Position+look.Unit) end
   if not UIS.TouchEnabled then UIS.MouseBehavior=Enum.MouseBehavior.LockCenter end
  end)
 else
  pcall(function() RunService:UnbindFromRenderStep(shiftLockStep) end)
  hum.CameraOffset=oldCameraOffset or Vector3.zero
  hum.AutoRotate=(oldAutoRotate==nil) and true or oldAutoRotate
  if not UIS.TouchEnabled then UIS.MouseBehavior=oldMouseBehavior or Enum.MouseBehavior.Default; UIS.MouseIconEnabled=(oldMouseIcon~=false) end
 end
end
local shiftLockButton=toggleSimple(move,'shiftlock','SHIFT LOCK',setShiftLock)
-- Ensure the control sits at the top of Movement, close to other core movement settings.
shiftLockButton.LayoutOrder=-1
track(LP.CharacterAdded:Connect(function()
 if shiftLockOn then
  pcall(function() RunService:UnbindFromRenderStep(shiftLockStep) end)
  shiftLockOn=false; task.wait(.4); pcall(function() setShiftLock(true) end)
 end
end))

track(UIS.JumpRequest:Connect(function() local _,h=char(); if h and S.flags.infinite then h:ChangeState(Enum.HumanoidStateType.Jumping) end end))
track(UIS.InputBegan:Connect(function(i,gp) if gp then return end; freeKeys[i.KeyCode]=true; if i.KeyCode==Enum.KeyCode.Space then S.flyY=1 elseif i.KeyCode==Enum.KeyCode.LeftControl then S.flyY=-1 end end))
track(UIS.InputEnded:Connect(function(i) freeKeys[i.KeyCode]=nil; if i.KeyCode==Enum.KeyCode.Space or i.KeyCode==Enum.KeyCode.LeftControl then S.flyY=0 end end))
local drag,start,origin
track(top.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then drag=i; start=i.Position; origin=main.Position end end))
track(UIS.InputChanged:Connect(function(i) if drag and (i==drag or i.UserInputType==Enum.UserInputType.MouseMovement) then local d=(i.Position-start)/scale.Scale; main.Position=UDim2.new(origin.X.Scale,origin.X.Offset+d.X,origin.Y.Scale,origin.Y.Offset+d.Y) end end))
track(UIS.InputEnded:Connect(function(i) if i==drag then drag=nil end end))
track(close.Activated:Connect(function() S.alive=false; gui:Destroy() end))
local mini = new('TextButton',{Name='StringrayMini',Text='',Size=UDim2.fromOffset(54,54),Position=UDim2.new(1,-70,0.55,-27),BackgroundColor3=BLUE,BorderSizePixel=0,Visible=false,AutoButtonColor=true},gui); round(mini,27)
local miniStroke=new('UIStroke',{Color=Color3.fromRGB(105,177,255),Thickness=2},mini)
-- Tiny stylized manta silhouette: white wings, body and tail with blue edging.
local function rayPart(size,pos,rot,radius)
 local p=new('Frame',{Size=size,Position=pos,Rotation=rot,BackgroundColor3=WHITE,BorderSizePixel=0},mini); round(p,radius or 5)
 new('UIStroke',{Color=Color3.fromRGB(20,83,170),Thickness=1},p); return p
end
rayPart(UDim2.fromOffset(23,11),UDim2.new(0,4,0,19),-22,5)
rayPart(UDim2.fromOffset(23,11),UDim2.new(0,27,0,19),22,5)
rayPart(UDim2.fromOffset(12,16),UDim2.new(0.5,-6,0,16),0,6)
rayPart(UDim2.fromOffset(3,17),UDim2.new(0.5,-1.5,0,30),0,2)
track(minimize.Activated:Connect(function() main.Visible=false; mini.Visible=true end))
track(mini.Activated:Connect(function() mini.Visible=false; main.Visible=true end))
track(RunService.Heartbeat:Connect(function(dt)
 if not S.alive then return end
 local c,h,r=char(); if not c or not h or not r then return end
 if S.flags.noclip then for _,p in ipairs(c:GetDescendants()) do if p:IsA('BasePart') then save(p,'CanCollide'); p.CanCollide=false end end else for obj,t in pairs(S.originals) do if t.CanCollide~=nil then restore(obj,'CanCollide') end end end
 if S.flags.fly then local cam=camera(); if cam then local d=h.MoveDirection+Vector3.new(0,S.flyY or 0,0); if d.Magnitude>1 then d=d.Unit end; r.AssemblyLinearVelocity=d*S.flySpeed; local look=Vector3.new(cam.CFrame.LookVector.X,0,cam.CFrame.LookVector.Z); if look.Magnitude>.01 then r.CFrame=CFrame.lookAt(r.Position,r.Position+look.Unit) end end end
 if S.flags.bunny and h.MoveDirection.Magnitude>0 and h.FloorMaterial~=Enum.Material.Air then h:ChangeState(Enum.HumanoidStateType.Jumping) end
 if S.flags.speed or S.flags.speedlock then h.WalkSpeed=S.speed end
 if S.flags.jump or S.flags.speedlock then h.JumpPower=S.jump end
 if S.flags.antitrip and (h.PlatformStand or h:GetState()==Enum.HumanoidStateType.Ragdoll) then h.PlatformStand=false; h:ChangeState(Enum.HumanoidStateType.GettingUp) end
 if S.flags.antisit and h.Sit then h.Sit=false end
 if S.flags.antifling then local v=r.AssemblyLinearVelocity; if v.Magnitude>100 then r.AssemblyLinearVelocity=v.Unit*100 end; if r.AssemblyAngularVelocity.Magnitude>50 then r.AssemblyAngularVelocity=Vector3.zero end end
 if S.flags.looptp and os.clock()-(S.lastTP or 0)>.2 then local t=targetRoot(); if t then tp(t.CFrame*CFrame.new(0,0,3)) end; S.lastTP=os.clock() end
end))
track(RunService.RenderStepped:Connect(function(dt)
 fit(); if S.flags.freecam and S.freeCF then local c=camera(); if not c then return end; local d=Vector3.new((freeKeys[Enum.KeyCode.D] and 1 or 0)-(freeKeys[Enum.KeyCode.A] and 1 or 0),(freeKeys[Enum.KeyCode.E] and 1 or 0)-(freeKeys[Enum.KeyCode.Q] and 1 or 0),(freeKeys[Enum.KeyCode.S] and 1 or 0)-(freeKeys[Enum.KeyCode.W] and 1 or 0)); if d.Magnitude>0 then S.freeCF=S.freeCF*CFrame.new(d.Unit*40*dt) end; c.CFrame=S.freeCF; c.Focus=S.freeCF*CFrame.new(0,0,-10) end
end))
track(LP.CharacterAdded:Connect(function() task.wait(.5); for _,k in ipairs({'fly','freeze','spectate','freecam'}) do if S.flags[k] then setFlag(k,false) end end end))
track(gui.Destroying:Connect(function() if shiftLockOn then pcall(function() setShiftLock(false) end) end; S.alive=false; for _,c in ipairs(S.links) do c:Disconnect() end; for obj,t in pairs(S.originals) do for k,v in pairs(t) do pcall(function() obj[k]=v end) end end end))
