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
local S = {flags={}, rows={}, pages={}, links={}, originals={}, marks={}, target=nil, targetLabels={}, speed=24, jump=70, flySpeed=45, fov=70, alive=true}
local BLUE = Color3.fromRGB(0,112,255)
local DARK = Color3.fromRGB(8,35,82)
local PANEL = Color3.fromRGB(15,58,125)
local PANEL2 = Color3.fromRGB(20,76,155)
local WHITE = Color3.fromRGB(248,250,255)
local MUTED = Color3.fromRGB(177,202,235)
local function new(class, props, parent)
 local x=Instance.new(class)
 for k,v in pairs(props or {}) do x[k]=v end
 x.Parent=parent
 return x
end
local function round(x,n) new('UICorner',{CornerRadius=UDim.new(0,n or 5)},x) end
local function button(parent,text,size,pos)
 local b=new('TextButton',{Text=text,Size=size,Position=pos or UDim2.new(),BackgroundColor3=PANEL2,TextColor3=WHITE,BorderSizePixel=0,Font=Enum.Font.SourceSansSemibold,TextSize=14,AutoButtonColor=true},parent)
 round(b,4); return b
end
local gui=new('ScreenGui',{Name='StringrayHub',ResetOnSpawn=false,IgnoreGuiInset=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling},PG)
local main=new('Frame',{Size=UDim2.fromOffset(550,390),Position=UDim2.new(.5,-275,.5,-195),BackgroundColor3=DARK,BorderSizePixel=0,ClipsDescendants=true},gui); round(main,7)
local scale=new('UIScale',{},main)
local function fit()
 local c=Workspace.CurrentCamera
 if c then local v=c.ViewportSize; scale.Scale=math.clamp(math.min((v.X-16)/550,(v.Y-16)/390),.42,1) end
end
fit()
if Workspace.CurrentCamera then local v=Workspace.CurrentCamera.ViewportSize; main.Position=UDim2.fromOffset((v.X-550*scale.Scale)/2,(v.Y-390*scale.Scale)/2) end
local top=new('Frame',{Size=UDim2.new(1,0,0,46),BackgroundColor3=BLUE,BorderSizePixel=0,Active=true},main); round(top,7)
local logo=new('Frame',{Size=UDim2.fromOffset(38,32),Position=UDim2.fromOffset(10,7),BackgroundTransparency=1},top)
local wingL=new('Frame',{Size=UDim2.fromOffset(19,10),Position=UDim2.fromOffset(0,7),Rotation=-24,BackgroundColor3=WHITE,BorderSizePixel=0},logo); round(wingL,2)
local wingR=new('Frame',{Size=UDim2.fromOffset(19,10),Position=UDim2.fromOffset(17,7),Rotation=24,BackgroundColor3=WHITE,BorderSizePixel=0},logo); round(wingR,2)
local rayBody=new('Frame',{Size=UDim2.fromOffset(10,10),Position=UDim2.fromOffset(14,10),Rotation=45,BackgroundColor3=WHITE,BorderSizePixel=0},logo); round(rayBody,2)
local rayTail=new('Frame',{Size=UDim2.fromOffset(2,13),Position=UDim2.fromOffset(18,19),BackgroundColor3=WHITE,BorderSizePixel=0},logo)
local miniButton=new('TextButton',{Size=UDim2.fromOffset(48,48),Position=UDim2.new(.5,-24,.5,-24),BackgroundColor3=BLUE,Text='',Visible=false,BorderSizePixel=0,AutoButtonColor=true},gui); round(miniButton,8)
local miniLogo=new('Frame',{Size=UDim2.fromOffset(38,32),Position=UDim2.fromOffset(5,8),BackgroundTransparency=1},miniButton)
local miniWingL=new('Frame',{Size=UDim2.fromOffset(19,10),Position=UDim2.fromOffset(0,7),Rotation=-24,BackgroundColor3=WHITE,BorderSizePixel=0},miniLogo); round(miniWingL,2)
local miniWingR=new('Frame',{Size=UDim2.fromOffset(19,10),Position=UDim2.fromOffset(17,7),Rotation=24,BackgroundColor3=WHITE,BorderSizePixel=0},miniLogo); round(miniWingR,2)
local miniBody=new('Frame',{Size=UDim2.fromOffset(10,10),Position=UDim2.fromOffset(14,10),Rotation=45,BackgroundColor3=WHITE,BorderSizePixel=0},miniLogo); round(miniBody,2)
local miniTail=new('Frame',{Size=UDim2.fromOffset(2,13),Position=UDim2.fromOffset(18,19),BackgroundColor3=WHITE,BorderSizePixel=0},miniLogo)
local title=new('TextLabel',{Text='Stringray',Position=UDim2.fromOffset(55,0),Size=UDim2.new(1,-155,1,0),BackgroundTransparency=1,TextColor3=WHITE,Font=Enum.Font.SourceSansBold,TextSize=23,TextXAlignment=Enum.TextXAlignment.Left,Active=false},top)
local close=button(top,'×',UDim2.fromOffset(38,34),UDim2.new(1,-42,0,6))
local minimize=button(top,'–',UDim2.fromOffset(34,34),UDim2.new(1,-80,0,6))
local nav=new('Frame',{Position=UDim2.fromOffset(0,46),Size=UDim2.new(0,112,1,-68),BackgroundColor3=PANEL,BorderSizePixel=0},main)
local body=new('Frame',{Position=UDim2.fromOffset(118,52),Size=UDim2.new(1,-124,1,-80),BackgroundTransparency=1},main)
local status=new('TextLabel',{Text='Client-side features | test in-game',Position=UDim2.new(0,5,1,-22),Size=UDim2.new(1,-10,0,18),BackgroundTransparency=1,TextColor3=MUTED,Font=Enum.Font.SourceSans,TextSize=12,TextXAlignment=Enum.TextXAlignment.Left},main)
local function note(t) status.Text=t end
local function track(c) S.links[#S.links+1]=c; return c end
local function char() local c=LP.Character; if not c then return end; return c,c:FindFirstChildOfClass('Humanoid'),c:FindFirstChild('HumanoidRootPart') end
local function camera() return Workspace.CurrentCamera end
local function playerList()
 local a={}; for _,p in ipairs(Players:GetPlayers()) do if p~=LP then table.insert(a,p) end end
 table.sort(a,function(x,y) return x.Name:lower()<y.Name:lower() end); return a
end
local function target()
 for _,p in ipairs(playerList()) do if p.Name==S.target then return p end end
end
local function targetRoot() local p=target(); return p and p.Character and p.Character:FindFirstChild('HumanoidRootPart') end
local function setTargetIndex(delta)
 local a=playerList(); if #a==0 then S.target=nil; for _,label in ipairs(S.targetLabels) do if label.Parent then label.Text='No player selected' end end; note('No other players in this server'); return end
 local idx=0; for i,p in ipairs(a) do if p.Name==S.target then idx=i; break end end
 if idx==0 then idx=(delta>0 and 0 or 1) end
 idx=((idx-1+delta)%#a)+1; S.target=a[idx].Name
 if S.flags.spectate then local h=a[idx].Character and a[idx].Character:FindFirstChildOfClass('Humanoid'); local c=camera(); if h and c then c.CameraSubject=h end end
 for _,label in ipairs(S.targetLabels) do if label.Parent then label.Text=S.target end end
 note('Selected player: '..S.target)
end
local function save(obj,key)
 if not obj then return end
 local t=S.originals[obj] or {}; S.originals[obj]=t
 if t[key]==nil then local ok,v=pcall(function() return obj[key] end); if ok then t[key]=v end end
end
local function restore(obj,key)
 local t=S.originals[obj]; if t and t[key]~=nil then pcall(function() obj[key]=t[key] end); t[key]=nil end
end
local function setFlag(k,v)
 S.flags[k]=v
 local r=S.rows[k]
 if r and r.switch then
  r.switch.BackgroundColor3=v and BLUE or Color3.fromRGB(45,78,125)
  r.knob.Position=v and UDim2.new(1,-17,0,2) or UDim2.new(0,2,0,2)
 end
end
local function tab(name)
 local p=new('ScrollingFrame',{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,ScrollBarImageColor3=BLUE,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new(),Visible=false},body)
 new('UIListLayout',{Padding=UDim.new(0,5),SortOrder=Enum.SortOrder.LayoutOrder},p)
 S.pages[name]=p
 local order={Move=1,Chaos=2,Parts=3,Tilt=4,Visual=5,Emotes=6}
 local count=order[name] or (#S.pages)
 local b=button(nav,name,UDim2.new(1,-8,0,34),UDim2.fromOffset(4,(count-1)*38+4)); b.TextXAlignment=Enum.TextXAlignment.Left; b.Text='  '..name
 track(b.Activated:Connect(function()
  for n,v in pairs(S.pages) do v.Visible=n==name end
  for n,btn in pairs(S.navButtons) do btn.BackgroundColor3=n==name and BLUE or PANEL end
 end))
 S.navButtons=S.navButtons or {}; S.navButtons[name]=b
 if count==1 then p.Visible=true; b.BackgroundColor3=BLUE end
 return p
end
local function row(page,k,label,mode,fn)
 local root=new('Frame',{Size=UDim2.new(1,-6,0,36),BackgroundColor3=PANEL,BorderSizePixel=0},page); round(root,4)
 local text=new('TextLabel',{Text=label,Position=UDim2.fromOffset(10,0),Size=UDim2.new(1,-92,1,0),BackgroundTransparency=1,TextColor3=WHITE,Font=Enum.Font.SourceSans,TextSize=15,TextXAlignment=Enum.TextXAlignment.Left},root)
 local hit
 if mode=='toggle' then
  local sw=new('Frame',{Size=UDim2.fromOffset(42,22),Position=UDim2.new(1,-52,.5,-11),BackgroundColor3=Color3.fromRGB(45,78,125),BorderSizePixel=0},root); round(sw,11)
  local knob=new('Frame',{Size=UDim2.fromOffset(18,18),Position=UDim2.new(0,2,0,2),BackgroundColor3=WHITE,BorderSizePixel=0},sw); round(knob,9)
  hit=new('TextButton',{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Text='',TextTransparency=1},root)
  S.rows[k]={switch=sw,knob=knob,root=root}
 elseif mode=='unavailable' then
  local tag=new('TextLabel',{Text='NOT BUILT',Size=UDim2.fromOffset(62,22),Position=UDim2.new(1,-68,.5,-11),BackgroundColor3=DARK,TextColor3=MUTED,Font=Enum.Font.SourceSans,TextSize=10},root); round(tag,4)
  text.TextColor3=MUTED
  return root
 else
  local arrow=new('TextLabel',{Text='›',Size=UDim2.fromOffset(28,32),Position=UDim2.new(1,-34,.5,-16),BackgroundTransparency=1,TextColor3=WHITE,Font=Enum.Font.SourceSansBold,TextSize=24},root)
  hit=new('TextButton',{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Text='',TextTransparency=1},root)
 end
 track(hit.Activated:Connect(function()
  local ok,err=pcall(function()
   if mode=='toggle' then local v=not S.flags[k]; if fn then fn(v) end; setFlag(k,v)
   elseif fn then fn() end
  end)
  if not ok then note(label..': '..tostring(err)); warn('[Stringray]',err) end
 end))
 return root
end
local function slider(page,key,label,description,minValue,maxValue,defaultValue,callback)
 local root=new('Frame',{Size=UDim2.new(1,-6,0,54),BackgroundColor3=PANEL,BorderSizePixel=0},page); round(root,4)
 local titleText=new('TextLabel',{Text=label,Position=UDim2.fromOffset(10,2),Size=UDim2.new(.45,0,0,20),BackgroundTransparency=1,TextColor3=WHITE,Font=Enum.Font.SourceSansSemibold,TextSize=15,TextXAlignment=Enum.TextXAlignment.Left},root)
 local desc=new('TextLabel',{Text=description,Position=UDim2.fromOffset(10,23),Size=UDim2.new(.45,0,0,20),BackgroundTransparency=1,TextColor3=MUTED,Font=Enum.Font.SourceSans,TextSize=11,TextXAlignment=Enum.TextXAlignment.Left},root)
 local valueLabel=new('TextLabel',{Text=tostring(defaultValue),Size=UDim2.fromOffset(40,24),Position=UDim2.new(1,-47,.5,-12),BackgroundColor3=DARK,TextColor3=WHITE,Font=Enum.Font.SourceSansBold,TextSize=15},root); round(valueLabel,4)
 local trackBar=new('Frame',{Size=UDim2.new(.39,-10,0,6),Position=UDim2.new(.51,0,.5,-3),BackgroundColor3=Color3.fromRGB(54,91,145),BorderSizePixel=0,Active=true},root); round(trackBar,3)
 local fill=new('Frame',{Size=UDim2.new((defaultValue-minValue)/(maxValue-minValue),0,1,0),BackgroundColor3=BLUE,BorderSizePixel=0},trackBar); round(fill,3)
 local knob=new('Frame',{Size=UDim2.fromOffset(16,16),AnchorPoint=Vector2.new(.5,.5),Position=UDim2.new((defaultValue-minValue)/(maxValue-minValue),0,.5,0),BackgroundColor3=WHITE,BorderSizePixel=0},trackBar); round(knob,8)
 local dragging=false; local current=defaultValue
 local function setFromX(x)
  local pct=math.clamp((x-trackBar.AbsolutePosition.X)/math.max(trackBar.AbsoluteSize.X,1),0,1)
  current=math.floor(minValue+(maxValue-minValue)*pct+0.5)
  local f=(current-minValue)/(maxValue-minValue); fill.Size=UDim2.new(f,0,1,0); knob.Position=UDim2.new(f,0,.5,0); valueLabel.Text=tostring(current)
  if callback then callback(current) end
 end
 track(trackBar.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dragging=true; setFromX(i.Position.X) end end))
 track(UIS.InputChanged:Connect(function(i) if dragging and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then setFromX(i.Position.X) end end))
 track(UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dragging=false end end))
 return root
end
local function playerCycle(page)
 local root=new('Frame',{Size=UDim2.new(1,-6,0,42),BackgroundColor3=PANEL,BorderSizePixel=0},page); round(root,4)
 new('TextLabel',{Text='Spectate Player',Position=UDim2.fromOffset(10,0),Size=UDim2.new(.38,0,1,0),BackgroundTransparency=1,TextColor3=WHITE,Font=Enum.Font.SourceSansSemibold,TextSize=15,TextXAlignment=Enum.TextXAlignment.Left},root)
 local prev=button(root,'‹ PREV',UDim2.fromOffset(68,28),UDim2.new(1,-174,.5,-14)); prev.TextSize=12
 local nextB=button(root,'NEXT ›',UDim2.fromOffset(68,28),UDim2.new(1,-74,.5,-14)); nextB.TextSize=12
 local name=new('TextLabel',{Text=S.target or 'No player selected',Position=UDim2.new(.34,0,0,0),Size=UDim2.new(.22,0,1,0),BackgroundTransparency=1,TextColor3=MUTED,Font=Enum.Font.SourceSans,TextSize=12,TextTruncate=Enum.TextTruncate.AtEnd},root)
 table.insert(S.targetLabels,name)
 track(prev.Activated:Connect(function() setTargetIndex(-1) end)); track(nextB.Activated:Connect(function() setTargetIndex(1) end))
 track(Players.PlayerAdded:Connect(function() if not S.target then setTargetIndex(1) end end))
 track(Players.PlayerRemoving:Connect(function(p) if p.Name==S.target then S.target=nil; if S.flags.spectate then local c=camera(); if c then restore(c,'CameraSubject') end; setFlag('spectate',false) end; setTargetIndex(1) end end))
 return root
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
local move=tab('Move')
slider(move,'speed','Walk Speed','Movement speed while enabled',16,100,24,function(v) S.speed=v end)
slider(move,'jump','Jump Power','Jump strength while enabled',50,200,70,function(v) S.jump=v end)
slider(move,'flySpeed','Fly Speed','Movement speed while flying',10,150,45,function(v) S.flySpeed=v end)
local flyKeys={}
local function fly(on)
 if on then local _,h,r=char(); if not h or not r then error('No character') end; save(h,'PlatformStand'); h.PlatformStand=true; S.flyY=0
 else local _,h,r=char(); if h then restore(h,'PlatformStand') end; if r then r.AssemblyLinearVelocity=Vector3.zero end end
end
for _,v in ipairs({{'fly','Fly',fly},{'noclip','Noclip',function() end},{'bunny','Bunny Hop',function() end},{'infinite','Infinite Jump',function() end},{'speed','Walk Speed',humanoidProp('WalkSpeed',function() return S.speed end)},{'jump','Jump Power',humanoidProp('JumpPower',function() return S.jump end)},{'freeze','Freeze Character',function(on) local _,_,r=char(); if r then save(r,'Anchored'); if on then r.Anchored=true else restore(r,'Anchored') end end end},{'swim','Swim Mode',function(on) local _,h=char(); if h then if on then h:ChangeState(Enum.HumanoidStateType.Swimming) else h:ChangeState(Enum.HumanoidStateType.GettingUp) end end end}}) do toggleSimple(move,v[1],v[2],v[3]) end
for _,v in ipairs({{'dash','Dash Forward',0,1,15},{'back','Dash Backward',0,-1,15},{'left','Dash Left',-1,0,12},{'right','Dash Right',1,0,12}}) do action(move,v[1],v[2],function() moveDash(v[3],v[4],v[5]) end) end
for _,v in ipairs({{'up','Move Up',25},{'down','Move Down',-25}}) do action(move,v[1],v[2],function() dash(Vector3.yAxis,v[3]) end) end
for _,v in ipairs({{'sky','Skywalk'},{'spider','Spider Walk'},{'fall','No Fall Damage'},{'moon','Moon Jump'},{'ice','Ice Walk'},{'spin','Spin Character'},{'resume','Respawn at Saved Position'},{'water','Walk on Water'},{'parkour','Wall Hop'},{'ceiling','Ceiling Stick'},{'grip','Grip Walk'}}) do unavailable(move,v[1],v[2]) end
local view=tab('Visual')
playerCycle(view)
setTargetIndex(1)
slider(view,'fovValue','Camera FOV','Field of view while FOV control is enabled',40,120,70,function(v) S.fov=v; if S.flags.fov then local c=camera(); if c then c.FieldOfView=v end end end)
toggleSimple(view,'spectate','Spectate selected player',function(on) local c=camera(); local p=target(); if not c then return end; if on then if not p or not p.Character then error('Target unavailable') end; local h=p.Character:FindFirstChildOfClass('Humanoid'); if not h then error('No target humanoid') end; save(c,'CameraSubject'); c.CameraSubject=h else restore(c,'CameraSubject') end end)
toggleSimple(view,'fov','Field of View',function(on) local c=camera(); if c then if on then save(c,'FieldOfView'); c.FieldOfView=S.fov else restore(c,'FieldOfView') end end end)
action(view,'coords','Copy Coordinates',function() local _,_,r=char(); if not r then return end; local p=r.Position; local t=string.format('%.2f, %.2f, %.2f',p.X,p.Y,p.Z); if type(setclipboard)=='function' then setclipboard(t) end; note(t) end)
local freeKeys={}
toggleSimple(view,'freecam','Free Camera',function(on) local c=camera(); if not c then return end; if on then if S.flags.spectate then error('Disable spectate first') end; save(c,'CameraType'); S.freeCF=c.CFrame; c.CameraType=Enum.CameraType.Scriptable else restore(c,'CameraType') end end)
action(view,'drop','Teleport to Freecam Location',function() if S.freeCF then tp(S.freeCF) else note('Enable freecam first') end end)
for _,v in ipairs({{'jitter','Reduce Camera Shake'},{'zoom','Infinite Camera Zoom'},{'clip','Camera Wall Clip'},{'outline','Highlight Players & NPCs'},{'xray','X-Ray'},{'loot','Loot Scanner'},{'power','Player Health & Speed Scanner'}}) do unavailable(view,v[1],v[2]) end
local shield=tab('Chaos')
local function stateToggle(st) return function(on) local _,h=char(); if h then if on then h:ChangeState(st) else h:ChangeState(Enum.HumanoidStateType.GettingUp) end end end end
toggleSimple(shield,'antisit','Anti-Sit',stateToggle(Enum.HumanoidStateType.GettingUp))
toggleSimple(shield,'antitrip','Anti-Ragdoll',function() end)
toggleSimple(shield,'speedlock','Anti-Slowdown',function() end)
toggleSimple(shield,'antifling','Anti-Fling',function() end)
for _,v in ipairs({{'void','Anti-Void'},{'afk','Anti-AFK'},{'screen','Anti-Screen Obstruction'},{'drop','Anti-Tool Drop'},{'wall','Anti-Knockback'},{'cage','Anti-Trap / Cage Breaker'},{'escape','Low HP Auto-Escape'},{'sense','Danger Proximity Alert'},{'safe','Auto-Safe Zone Teleport'},{'chug','Auto Heal'}}) do unavailable(shield,v[1],v[2]) end
local gear=tab('Parts')
playerCycle(gear)
action(gear,'tp','Teleport to selected player',function() local r=targetRoot(); if r then tp(r.CFrame*CFrame.new(0,0,3)) else note('Target unavailable') end end)
toggleSimple(gear,'looptp','Follow selected player',function() end)
action(gear,'save','Save Safe Spot',function() local _,_,r=char(); if r then S.waypoint=r.CFrame; note('Waypoint saved') end end)
action(gear,'return','Return to Safe Spot',function() if S.waypoint then tp(S.waypoint) else note('No waypoint') end end)
action(gear,'server','Copy Server ID',function() if type(setclipboard)=='function' then setclipboard(game.JobId) else note(game.JobId) end end)
action(gear,'rejoin','Rejoin Server',function() game:GetService('TeleportService'):TeleportToPlaceInstance(game.PlaceId,game.JobId,LP) end)
for _,v in ipairs({{'clicktp','Click Teleport'},{'mine','Subspace Tripmine'},{'carpet','Magic Carpet'},{'gravity','Gravity Coil'},{'coil','Speed Coil'},{'btools','Building Tools'},{'prompt','Instant Interact'},{'doors','Unlock Doors'},{'collect','Collect Nearby Drops'},{'click','Auto Clicker'},{'lag','Reduce Client Lag'},{'hop','Server Hop'},{'reset','Reset Character'},{'death','Respawn Now'},{'delete','Click Delete / Undo'},{'equip','Auto Equip Best Tool'},{'admin','Admin / Moderator Alert'}}) do unavailable(gear,v[1],v[2]) end
local tiltPage=tab('Tilt')
local emotePage=tab('Emotes')
row(tiltPage,'tiltInfo','Tilt controls are not wired in this build','unavailable')
row(emotePage,'emoteInfo','Emote editor is not wired in this build','unavailable')

track(UIS.JumpRequest:Connect(function() local _,h=char(); if h and S.flags.infinite then h:ChangeState(Enum.HumanoidStateType.Jumping) end end))
track(UIS.InputBegan:Connect(function(i,gp) if gp then return end; freeKeys[i.KeyCode]=true; if i.KeyCode==Enum.KeyCode.Space then S.flyY=1 elseif i.KeyCode==Enum.KeyCode.LeftControl then S.flyY=-1 end end))
track(UIS.InputEnded:Connect(function(i) freeKeys[i.KeyCode]=nil; if i.KeyCode==Enum.KeyCode.Space or i.KeyCode==Enum.KeyCode.LeftControl then S.flyY=0 end end))
local dragInput,dragStart,startPosition
track(top.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dragInput=i; dragStart=i.Position; startPosition=main.Position end end))
track(UIS.InputChanged:Connect(function(i) if dragInput and (i==dragInput or i.UserInputType==Enum.UserInputType.MouseMovement) then local delta=i.Position-dragStart; local vp=Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(800,600); local x=math.clamp(startPosition.X.Offset+delta.X,0,math.max(0,vp.X-main.AbsoluteSize.X)); local y=math.clamp(startPosition.Y.Offset+delta.Y,0,math.max(0,vp.Y-54)); main.Position=UDim2.fromOffset(x,y) end end))
track(UIS.InputEnded:Connect(function(i) if i==dragInput then dragInput=nil end end))
track(close.Activated:Connect(function() S.alive=false; gui:Destroy() end))
track(minimize.Activated:Connect(function() main.Visible=false; miniButton.Visible=true end))
track(miniButton.Activated:Connect(function() miniButton.Visible=false; main.Visible=true; nav.Visible=true; body.Visible=true; status.Visible=true end))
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
track(gui.Destroying:Connect(function() S.alive=false; for _,c in ipairs(S.links) do c:Disconnect() end; for obj,t in pairs(S.originals) do for k,v in pairs(t) do pcall(function() obj[k]=v end) end end end))
