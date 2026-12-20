local CoreGui=game:GetService("CoreGui")
local TweenService=game:GetService("TweenService")
local UserInputService=game:GetService("UserInputService")
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local plr=Players.LocalPlayer
_G.SCRIPT_TERMINATE=true
if not _G.GlobalSwitchState then
	_G.GlobalSwitchState={}
end
_G.GlobalSwitchState.runShake=false
_G.GlobalSwitchState.runBoost=false
_G.GlobalSwitchState.runPerfectThrow=false
_G.GlobalSwitchState.runBestPet=false
local Shared=ReplicatedStorage:WaitForChild("Shared")
local LuckyThrowConfig=require(Shared:WaitForChild("Config"):WaitForChild("LuckyThrow"))
local _triggeredThisSession=false
local _lastTool=nil
local function ClearMark(tool)
	pcall(function()
		if tool and tool:IsA("Tool") then
			tool:SetAttribute(LuckyThrowConfig.BOTTLE_ATTRIBUTE,nil)
		end
	end)
	_triggeredThisSession=false
	_lastTool=nil
end
local function randName()
	local chars="abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
	local s=""
	for _=1,12 do
		s=s..chars:sub(math.random(#chars),math.random(#chars))
	end
	return s
end
for _,sg in ipairs(CoreGui:GetChildren())do
	if sg:IsA("ScreenGui")and sg:FindFirstChild("mainFrame")then
		sg:Destroy()
	end
end
_G.SCRIPT_TERMINATE=false
local uiName=randName()
local holder=Instance.new("ScreenGui")
holder.Name=uiName
holder.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
holder.DisplayOrder=0
holder.ResetOnSpawn=false
holder.IgnoreGuiInset=true
holder.Parent=CoreGui
local mainFrame=Instance.new("Frame")
mainFrame.Name="mainFrame"
mainFrame.Size=UDim2.new(0,170,0,182)
mainFrame.Position=UDim2.new(0.04,0,0.28,0)
mainFrame.BackgroundColor3=Color3.fromHex("#1a1c20")
mainFrame.BorderSizePixel=0
mainFrame.ClipsDescendants=true
mainFrame.Transparency=0
mainFrame.Active=false
mainFrame.Parent=holder
local mainCorner=Instance.new("UICorner")
mainCorner.CornerRadius=UDim.new(0,16)
mainCorner.Parent=mainFrame
local titleBar=Instance.new("Frame")
titleBar.Size=UDim2.new(1,0,0,32)
titleBar.BackgroundColor3=Color3.fromHex("#25282d")
titleBar.BorderSizePixel=0
titleBar.Active=false
titleBar.Parent=mainFrame
local titleCorner=Instance.new("UICorner")
titleCorner.CornerRadius=UDim.new(0,12)
titleCorner.Parent=titleBar
local titleText=Instance.new("TextLabel")
titleText.Size=UDim2.new(1,-78,1,0)
titleText.Position=UDim2.new(0,14,0,0)
titleText.BackgroundTransparency=1
titleText.Text="摇晃瓶子 v1.5.4"
titleText.TextColor3=Color3.fromHex("#ffffff")
titleText.Font=Enum.Font.GothamBold
titleText.TextSize=13
titleText.TextXAlignment=Enum.TextXAlignment.Left
titleText.Parent=titleBar
local foldBtn=Instance.new("TextButton")
foldBtn.Size=UDim2.new(0,26,0,26)
foldBtn.Position=UDim2.new(1,-28,0.5,0)
foldBtn.AnchorPoint=Vector2.new(1,0.5)
foldBtn.BackgroundTransparency=1
foldBtn.Text="−"
foldBtn.TextColor3=Color3.fromHex("#cccccc")
foldBtn.Font=Enum.Font.GothamBold
foldBtn.TextSize=15
foldBtn.Parent=titleBar
local closeBtn=Instance.new("TextButton")
closeBtn.Size=UDim2.new(0,26,0,26)
closeBtn.Position=UDim2.new(1,-2,0.5,0)
closeBtn.AnchorPoint=Vector2.new(1,0.5)
closeBtn.BackgroundTransparency=1
closeBtn.Text="×"
closeBtn.TextColor3=Color3.fromHex("#ff6b6b")
closeBtn.Font=Enum.Font.GothamBold
closeBtn.TextSize=16
closeBtn.Parent=titleBar
local contentWrapper=Instance.new("Frame")
contentWrapper.Size=UDim2.new(1,0,1,-32)
contentWrapper.Position=UDim2.new(0,0,0,32)
contentWrapper.BackgroundColor3=Color3.fromHex("#1a1c20")
contentWrapper.ClipsDescendants=true
contentWrapper.Transparency=0
contentWrapper.Active=false
contentWrapper.Parent=mainFrame
local contentCorner=Instance.new("UICorner")
contentCorner.CornerRadius=UDim.new(0,14)
contentCorner.Parent=contentWrapper
local function makeSwitch(nameText,defaultState)
	local group=Instance.new("Frame")
	group.Size=UDim2.new(1,-10,0,28)
	group.BackgroundTransparency=1
	group.Active=false
	group.Parent=contentWrapper
	local switch=Instance.new("Frame")
	switch.Size=UDim2.new(0,34,0,18)
	switch.Position=UDim2.new(0,6,0.5,0)
	switch.AnchorPoint=Vector2.new(0,0.5)
	switch.BackgroundColor3=defaultState and Color3.fromHex("#34c759") or Color3.fromHex("#48484a")
	switch.BorderSizePixel=0
	switch.Active=true
	switch.Parent=group
	local switchCorner=Instance.new("UICorner")
	switchCorner.CornerRadius=UDim.new(0,9)
	switchCorner.Parent=switch
	local knob=Instance.new("Frame")
	knob.Size=UDim2.new(0,14,0,14)
	knob.Position=defaultState and UDim2.new(1,-16,0.5,0) or UDim2.new(0,2,0.5,0)
	knob.AnchorPoint=Vector2.new(0,0.5)
	knob.BackgroundColor3=Color3.new(1,1,1)
	knob.BorderSizePixel=0
	knob.Parent=switch
	local knobCorner=Instance.new("UICorner")
	knobCorner.CornerRadius=UDim.new(0,7)
	knobCorner.Parent=knob
	local label=Instance.new("TextLabel")
	label.Size=UDim2.new(1,-46,1,0)
	label.Position=UDim2.new(0,42,0,0)
	label.BackgroundTransparency=1
	label.Text=nameText
	label.TextColor3=Color3.fromHex("#e9e9eb")
	label.Font=Enum.Font.GothamMedium
	label.TextSize=11
	label.TextXAlignment=Enum.TextXAlignment.Left
	label.Parent=group
	return group,switch,knob
end
local container1,switch1,knob1=makeSwitch("指针自动摇晃（小游戏）",false)
container1.Position=UDim2.new(0,0,0,4)
local container2,switch2,knob2=makeSwitch("自动点击乘2",false)
container2.Position=UDim2.new(0,0,0,38)
local container3,switch3,knob3=makeSwitch("完美投掷",false)
container3.Position=UDim2.new(0,0,0,72)
local container4,switch4,knob4=makeSwitch("自动装备最佳宠物",false)
container4.Position=UDim2.new(0,0,0,106)
local signText=Instance.new("TextLabel")
signText.Size=UDim2.new(1,0,0,18)
signText.Position=UDim2.new(0,0,1,-18)
signText.BackgroundTransparency=1
signText.Text="by.左叉叉怪"
signText.TextColor3=Color3.fromHex("#7a7f87")
signText.Font=Enum.Font.Gotham
signText.TextSize=9
signText.TextXAlignment=Enum.TextXAlignment.Center
signText.Parent=contentWrapper
local dragging=false
local dragStartMousePos
local frameStartPos
UserInputService.InputBegan:Connect(function(input)
	if _G.SCRIPT_TERMINATE then return end
	if input.UserInputType~=Enum.UserInputType.MouseButton1 and input.UserInputType~=Enum.UserInputType.Touch then return end
	local pos=input.Position
	local abs=titleBar.AbsolutePosition
	local sz=titleBar.AbsoluteSize
	if pos.X>=abs.X and pos.X<=abs.X+sz.X and pos.Y>=abs.Y and pos.Y<=abs.Y+sz.Y then
		dragging=true
		dragStartMousePos=pos
		frameStartPos=mainFrame.Position
	end
end)
UserInputService.InputChanged:Connect(function(input)
	if _G.SCRIPT_TERMINATE then return end
	if not dragging then return end
	if input.UserInputType~=Enum.UserInputType.MouseMovement and input.UserInputType~=Enum.UserInputType.Touch then return end
	local delta=input.Position-dragStartMousePos
	mainFrame.Position=UDim2.new(frameStartPos.X.Scale,frameStartPos.X.Offset+delta.X,frameStartPos.Y.Scale,frameStartPos.Y.Offset+delta.Y)
end)
UserInputService.InputEnded:Connect(function(input)
	if _G.SCRIPT_TERMINATE then return end
	if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
		dragging=false
	end
end)
local folded=false
local fullHeight=182
local barHeight=32
foldBtn.MouseButton1Click:Connect(function()
	if _G.SCRIPT_TERMINATE then return end
	folded=not folded
	if folded then
		TweenService:Create(mainFrame,TweenInfo.new(0.22,Enum.EasingStyle.Quad),{Size=UDim2.new(0,170,0,barHeight)}):Play()
		contentWrapper.Visible=false
		foldBtn.Text="+"
	else
		contentWrapper.Visible=true
		TweenService:Create(mainFrame,TweenInfo.new(0.22,Enum.EasingStyle.Quad),{Size=UDim2.new(0,170,0,fullHeight)}):Play()
		foldBtn.Text="−"
	end
end)
closeBtn.MouseButton1Click:Connect(function()
	if _G.SCRIPT_TERMINATE then return end
	TweenService:Create(mainFrame,TweenInfo.new(0.2,Enum.EasingStyle.Quad),{Size=UDim2.new(0,170,0,0),Transparency=1}):Play()
	task.wait(0.22)
	if holder then holder:Destroy() end
end)
local function animateSwitch(switch,knob,state)
	if _G.SCRIPT_TERMINATE then return end
	if state then
		TweenService:Create(switch,TweenInfo.new(0.16,Enum.EasingStyle.Quad),{BackgroundColor3=Color3.fromHex("#34c759")}):Play()
		TweenService:Create(knob,TweenInfo.new(0.18,Enum.EasingStyle.Quad),{Position=UDim2.new(1,-16,0.5,0)}):Play()
	else
		TweenService:Create(switch,TweenInfo.new(0.16,Enum.EasingStyle.Quad),{BackgroundColor3=Color3.fromHex("#48484a")}):Play()
		TweenService:Create(knob,TweenInfo.new(0.18,Enum.EasingStyle.Quad),{Position=UDim2.new(0,2,0.5,0)}):Play()
	end
end
local function updateS1(state)
	if _G.SCRIPT_TERMINATE then return end
	_G.GlobalSwitchState.runShake=state
	animateSwitch(switch1,knob1,state)
end
local function updateS2(state)
	if _G.SCRIPT_TERMINATE then return end
	_G.GlobalSwitchState.runBoost=state
	animateSwitch(switch2,knob2,state)
end
local function updateS3(state)
	if _G.SCRIPT_TERMINATE then return end
	_G.GlobalSwitchState.runPerfectThrow=state
	animateSwitch(switch3,knob3,state)
end
local function updateS4(state)
	if _G.SCRIPT_TERMINATE then return end
	_G.GlobalSwitchState.runBestPet=state
	animateSwitch(switch4,knob4,state)
end
switch1.InputBegan:Connect(function(i)
	if _G.SCRIPT_TERMINATE then return end
	if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then
		updateS1(not _G.GlobalSwitchState.runShake)
	end
end)
switch2.InputBegan:Connect(function(i)
	if _G.SCRIPT_TERMINATE then return end
	if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then
		updateS2(not _G.GlobalSwitchState.runBoost)
	end
end)
switch3.InputBegan:Connect(function(i)
	if _G.SCRIPT_TERMINATE then return end
	if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then
		updateS3(not _G.GlobalSwitchState.runPerfectThrow)
	end
end)
switch4.InputBegan:Connect(function(i)
	if _G.SCRIPT_TERMINATE then return end
	if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then
		updateS4(not _G.GlobalSwitchState.runBestPet)
	end
end)
task.spawn(function()
	local plr=game:GetService("Players").LocalPlayer
	local cooldown=false
	local cdTime=0.22
	local expand=4
	local initLock=true
	while not _G.SCRIPT_TERMINATE do
		if not _G.GlobalSwitchState.runShake then
			task.wait()
			continue
		end
		task.wait()
		if initLock then
			task.wait(0.8)
			initLock=false
			continue
		end
		if cooldown then continue end
		local phonePanel=plr.PlayerGui:FindFirstChild("PhonePanel",true)
		if not phonePanel then continue end
		local phoneUi=phonePanel:FindFirstChild("PhonePanel",true)
		if not phoneUi then continue end
		local screen=phoneUi:FindFirstChild("Phone",true):FindFirstChild("Screen",true)
		if not screen then continue end
		local shake=screen:FindFirstChild("Shake",true)
		if not shake or not shake.Visible then continue end
		local meter=shake:FindFirstChild("Meter")
		if not meter then continue end
		local lane=meter:FindFirstChild("Lane")
		if not lane then continue end
		local needle=lane:FindFirstChild("Needle")
		local spotHolder=lane:FindFirstChild("SpotHolder")
		if not needle or not spotHolder then continue end
		local nX=needle.AbsolutePosition.X+needle.AbsoluteSize.X/2
		local spotL=spotHolder.AbsolutePosition.X
		local spotR=spotHolder.AbsolutePosition.X+spotHolder.AbsoluteSize.X
		local innerHit=nX>=spotL and nX<=spotR
		local softHit=(nX>=spotL-expand and nX<=spotR+expand) and not innerHit
		if innerHit or softHit then
			pcall(function() keyclick(Enum.KeyCode.ButtonA) end)
			cooldown=true
			task.delay(cdTime,function() cooldown=false end)
		end
	end
end)
task.spawn(function()
	local Players=game:GetService("Players")
	local lp=Players.LocalPlayer
	local boostGui=lp.PlayerGui:WaitForChild("BoostCircle")
	local getconnections=getconnections
	local lastVis=false
	while not _G.SCRIPT_TERMINATE do
		if not _G.GlobalSwitchState.runBoost then
			lastVis=false
			task.wait(0.3)
			continue
		end
		task.wait(0.3)
		local btn=boostGui:FindFirstChildWhichIsA("GuiButton",true)
		if not btn then
			lastVis=false
			continue
		end
		local curVis=btn.Visible
		if curVis and not lastVis then
			for _,c in ipairs(getconnections(btn.Activated)) do
				pcall(c.Fire,c)
			end
		end
		lastVis=curVis
	end
end)
task.spawn(function()
	local lp=game:GetService("Players").LocalPlayer
	while not _G.SCRIPT_TERMINATE do
		task.wait(0.02)
		if not _G.GlobalSwitchState.runPerfectThrow then
			if _triggeredThisSession or _lastTool then
				ClearMark(_lastTool)
			end
			continue
		end
		local shakeScene=lp.PlayerGui:FindFirstChild("ShakeScene")
		if not shakeScene or not shakeScene.Enabled then
			if _triggeredThisSession or _lastTool then
				ClearMark(_lastTool)
			end
			continue
		end
		local char=lp.Character
		local currentTool=char and char:FindFirstChildOfClass("Tool")
		if currentTool then
			if currentTool~=_lastTool and not _triggeredThisSession then
				ClearMark(_lastTool)
				pcall(function()
					currentTool:SetAttribute(LuckyThrowConfig.BOTTLE_ATTRIBUTE,true)
				end)
				_triggeredThisSession=true
				_lastTool=currentTool
			end
		else
			if _triggeredThisSession or _lastTool then
				ClearMark(_lastTool)
			end
		end
	end
end)
task.spawn(function()
	while not _G.SCRIPT_TERMINATE do
		if _G.GlobalSwitchState.runBestPet then
			pcall(function()
				local args={[1]="equipBest"}
				game:GetService("ReplicatedStorage").Remotes.Action:FireServer(unpack(args))
			end)
		end
		task.wait(3)
	end
end)
task.spawn(function()
	local lp=game:GetService("Players").LocalPlayer
	local pg=lp:WaitForChild("PlayerGui")
	local function handleDescendant(inst)
		pcall(function()
			if inst.Name=="StarterPackButton" then
				inst.Visible=false
				inst.Parent=nil
				inst:Destroy()
			end
			if inst.Name=="InfinityGroup" then inst:Destroy() end
			if inst.Name=="TitanicGroup" then inst:Destroy() end
		end)
	end
	pg.DescendantAdded:Connect(handleDescendant)
	while not _G.SCRIPT_TERMINATE do
		task.wait(0.06)
		pcall(function()
			local b=pg:FindFirstChild("StarterPackButton",true)
			if b then
				b.Visible=false
				b.Parent=nil
				b:Destroy()
			end
			local g1=pg:FindFirstChild("InfinityGroup",true)
			if g1 then g1:Destroy() end
			local g3=pg:FindFirstChild("TitanicGroup",true)
			if g3 then g3:Destroy() end
		end)
	end
end)
plr.CharacterAdded:Connect(function()
	ClearMark(_lastTool)
end)