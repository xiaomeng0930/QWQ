local lp = game:GetService("Players").LocalPlayer
local uis = game:GetService("UserInputService")
local rs = game:GetService("ReplicatedStorage")
local ss = game:GetService("SoundService")

local cleanup = {connections = {}, tasks = {}}
local sentTokens = {}

local function cleanAll()
	for _,con in ipairs(cleanup.connections) do pcall(function() con:Disconnect() end) end
	for _,tid in ipairs(cleanup.tasks) do pcall(function() task.cancel(tid) end) end
	cleanup.connections = {}
	cleanup.tasks = {}
end

cleanAll()

for _,v in ipairs(lp.PlayerGui:GetChildren()) do
	if v:IsA("ScreenGui") and v:GetAttribute("PhonkClickerTag") then v:Destroy() end
end

local sg = Instance.new("ScreenGui")
sg.Name = string.gsub(tostring(math.random()),"%.","")
sg:SetAttribute("PhonkClickerTag",true)
sg.Parent = lp.PlayerGui
sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
sg.DisplayOrder = 99999
sg.IgnoreGuiInset = true

local main = Instance.new("Frame")
main.Size = UDim2.new(0,160,0,202)
main.Position = UDim2.new(0.5,-80,0.5,-101)
main.BackgroundColor3 = Color3.new(0.12,0.12,0.16)
main.BorderSizePixel = 0
main.Parent = sg
local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0,8)
mainCorner.Parent = main

local dragStart,startPos,dragging,movedDuringDrag
local DRAG_THRESHOLD = 6

local foldBtn = Instance.new("TextButton")
foldBtn.Size = UDim2.new(1,0,0,28)
foldBtn.BackgroundColor3 = Color3.new(0.18,0.18,0.24)
foldBtn.Text = "▶ Phonk 脚本"
foldBtn.TextColor3 = Color3.new(1,1,1)
foldBtn.Font = Enum.Font.GothamBold
foldBtn.TextSize = 13
foldBtn.Parent = main
local btnCorner = Instance.new("UICorner")
btnCorner.CornerRadius = UDim.new(0,8)
btnCorner.Parent = foldBtn

local credit = Instance.new("TextLabel")
credit.Size = UDim2.new(1,-8,0,14)
credit.Position = UDim2.new(0,4,0,32)
credit.BackgroundTransparency = 1
credit.Text = "by.小梦"
credit.TextColor3 = Color3.new(0.7,0.7,0.75)
credit.Font = Enum.Font.Gotham
credit.TextSize = 9
credit.TextXAlignment = Enum.TextXAlignment.Left
credit.Parent = main

local cont = Instance.new("Frame")
cont.Size = UDim2.new(1,-8,0,150)
cont.Position = UDim2.new(0,4,0,48)
cont.BackgroundTransparency = 1
cont.Parent = main

local tg1 = Instance.new("TextButton")
tg1.Size = UDim2.new(1,0,0,30)
tg1.Position = UDim2.new(0,0,0,0)
tg1.BackgroundTransparency = 1
tg1.Text = ""
tg1.Parent = cont
local box1 = Instance.new("Frame")
box1.Size = UDim2.new(0,16,0,16)
box1.Position = UDim2.new(0,2,0,7)
box1.BackgroundColor3 = Color3.new(0.25,0.25,0.3)
box1.BorderSizePixel = 0
box1.Parent = tg1
local box1Corner = Instance.new("UICorner")
box1Corner.CornerRadius = UDim.new(0,4)
box1Corner.Parent = box1
local mark1 = Instance.new("Frame")
mark1.Size = UDim2.new(0,10,0,10)
mark1.Position = UDim2.new(0,3,0,3)
mark1.BackgroundColor3 = Color3.new(0.24,0.72,1)
mark1.Transparency = 1
mark1.Parent = box1
local mark1Corner = Instance.new("UICorner")
mark1Corner.CornerRadius = UDim.new(0,2)
mark1Corner.Parent = mark1
local txt1 = Instance.new("TextLabel")
txt1.Size = UDim2.new(1,-24,0,30)
txt1.Position = UDim2.new(0,22,0,0)
txt1.BackgroundTransparency = 1
txt1.Text = "自动点击"
txt1.TextColor3 = Color3.new(0.9,0.9,0.95)
txt1.Font = Enum.Font.Gotham
txt1.TextSize = 11
txt1.TextXAlignment = Enum.TextXAlignment.Left
txt1.Parent = tg1

local tg2 = Instance.new("TextButton")
tg2.Size = UDim2.new(1,0,0,30)
tg2.Position = UDim2.new(0,0,0,32)
tg2.BackgroundTransparency = 1
tg2.Text = ""
tg2.Parent = cont
local box2 = Instance.new("Frame")
box2.Size = UDim2.new(0,16,0,16)
box2.Position = UDim2.new(0,2,0,7)
box2.BackgroundColor3 = Color3.new(0.25,0.25,0.3)
box2.BorderSizePixel = 0
box2.Parent = tg2
local box2Corner = Instance.new("UICorner")
box2Corner.CornerRadius = UDim.new(0,4)
box2Corner.Parent = box2
local mark2 = Instance.new("Frame")
mark2.Size = UDim2.new(0,10,0,10)
mark2.Position = UDim2.new(0,3,0,3)
mark2.BackgroundColor3 = Color3.new(0.24,0.72,1)
mark2.Transparency = 1
mark2.Parent = box2
local mark2Corner = Instance.new("UICorner")
mark2Corner.CornerRadius = UDim.new(0,2)
mark2Corner.Parent = mark2
local txt2 = Instance.new("TextLabel")
txt2.Size = UDim2.new(1,-24,0,30)
txt2.Position = UDim2.new(0,22,0,0)
txt2.BackgroundTransparency = 1
txt2.Text = "自动重生"
txt2.TextColor3 = Color3.new(0.9,0.9,0.95)
txt2.Font = Enum.Font.Gotham
txt2.TextSize = 11
txt2.TextXAlignment = Enum.TextXAlignment.Left
txt2.Parent = tg2

local tg3 = Instance.new("TextButton")
tg3.Size = UDim2.new(1,0,0,30)
tg3.Position = UDim2.new(0,0,0,64)
tg3.BackgroundTransparency = 1
tg3.Text = ""
tg3.Parent = cont
local box3 = Instance.new("Frame")
box3.Size = UDim2.new(0,16,0,16)
box3.Position = UDim2.new(0,2,0,7)
box3.BackgroundColor3 = Color3.new(0.25,0.25,0.3)
box3.BorderSizePixel = 0
box3.Parent = tg3
local box3Corner = Instance.new("UICorner")
box3Corner.CornerRadius = UDim.new(0,4)
box3Corner.Parent = box3
local mark3 = Instance.new("Frame")
mark3.Size = UDim2.new(0,10,0,10)
mark3.Position = UDim2.new(0,3,0,3)
mark3.BackgroundColor3 = Color3.new(0.24,0.72,1)
mark3.Transparency = 1
mark3.Parent = box3
local mark3Corner = Instance.new("UICorner")
mark3Corner.CornerRadius = UDim.new(0,2)
mark3Corner.Parent = mark3
local txt3 = Instance.new("TextLabel")
txt3.Size = UDim2.new(1,-24,0,30)
txt3.Position = UDim2.new(0,22,0,0)
txt3.BackgroundTransparency = 1
txt3.Text = "自动拾取漂浮奖励"
txt3.TextColor3 = Color3.new(0.9,0.9,0.95)
txt3.Font = Enum.Font.Gotham
txt3.TextSize = 11
txt3.TextXAlignment = Enum.TextXAlignment.Left
txt3.Parent = tg3

local tg4 = Instance.new("TextButton")
tg4.Size = UDim2.new(1,0,0,30)
tg4.Position = UDim2.new(0,0,0,96)
tg4.BackgroundTransparency = 1
tg4.Text = ""
tg4.Parent = cont
local box4 = Instance.new("Frame")
box4.Size = UDim2.new(0,16,0,16)
box4.Position = UDim2.new(0,2,0,7)
box4.BackgroundColor3 = Color3.new(0.25,0.25,0.3)
box4.BorderSizePixel = 0
box4.Parent = tg4
local box4Corner = Instance.new("UICorner")
box4Corner.CornerRadius = UDim.new(0,4)
box4Corner.Parent = box4
local mark4 = Instance.new("Frame")
mark4.Size = UDim2.new(0,10,0,10)
mark4.Position = UDim2.new(0,3,0,3)
mark4.BackgroundColor3 = Color3.new(0.24,0.72,1)
mark4.Transparency = 1
mark4.Parent = box4
local mark4Corner = Instance.new("UICorner")
mark4Corner.CornerRadius = UDim.new(0,2)
mark4Corner.Parent = mark4
local txt4 = Instance.new("TextLabel")
txt4.Size = UDim2.new(1,-24,0,30)
txt4.Position = UDim2.new(0,22,0,0)
txt4.BackgroundTransparency = 1
txt4.Text = "自动购买宝箱"
txt4.TextColor3 = Color3.new(0.9,0.9,0.95)
txt4.Font = Enum.Font.Gotham
txt4.TextSize = 11
txt4.TextXAlignment = Enum.TextXAlignment.Left
txt4.Parent = tg4

local tg5 = Instance.new("TextButton")
tg5.Size = UDim2.new(1,0,0,30)
tg5.Position = UDim2.new(0,0,0,128)
tg5.BackgroundTransparency = 1
tg5.Text = ""
tg5.Parent = cont
local box5 = Instance.new("Frame")
box5.Size = UDim2.new(0,16,0,16)
box5.Position = UDim2.new(0,2,0,7)
box5.BackgroundColor3 = Color3.new(0.25,0.25,0.3)
box5.BorderSizePixel = 0
box5.Parent = tg5
local box5Corner = Instance.new("UICorner")
box5Corner.CornerRadius = UDim.new(0,4)
box5Corner.Parent = box5
local mark5 = Instance.new("Frame")
mark5.Size = UDim2.new(0,10,0,10)
mark5.Position = UDim2.new(0,3,0,3)
mark5.BackgroundColor3 = Color3.new(0.24,0.72,1)
mark5.Transparency = 1
mark5.Parent = box5
local mark5Corner = Instance.new("UICorner")
mark5Corner.CornerRadius = UDim.new(0,2)
mark5Corner.Parent = mark5
local txt5 = Instance.new("TextLabel")
txt5.Size = UDim2.new(1,-24,0,30)
txt5.Position = UDim2.new(0,22,0,0)
txt5.BackgroundTransparency = 1
txt5.Text = "猜音乐(不稳定)"
txt5.TextColor3 = Color3.new(0.9,0.9,0.95)
txt5.Font = Enum.Font.Gotham
txt5.TextSize = 11
txt5.TextXAlignment = Enum.TextXAlignment.Left
txt5.Parent = tg5

local autoClick = false
local autoRebirth = false
local autoEventCollect = false
local autoBuyBlock = false
local guessMusicEnable = false
local folded = false

local guessGui = nil
local guessTaskId = nil

local songCoverMap={
["rbxassetid://76691297720625"]="rbxassetid://97008925103203",
["rbxassetid://84114286548195"]="rbxassetid://82370619907027",
["rbxassetid://128341194784355"]="rbxassetid://92349656412571",
["rbxassetid://93504423100040"]="rbxassetid://79739050543916",
["rbxassetid://103626961900952"]="rbxassetid://115961614789355",
["rbxassetid://73920559869379"]="rbxassetid://130201744997999",
["rbxassetid://72105019321382"]="rbxassetid://126250967927252",
["rbxassetid://118490295772097"]="rbxassetid://92933976636137",
["rbxassetid://128149659938488"]="rbxassetid://87911259625440",
["rbxassetid://91458426273226"]="rbxassetid://73433889913187",
["rbxassetid://89283981035151"]="rbxassetid://134572206094879",
["rbxassetid://108157081156880"]="rbxassetid://74493749636065",
["rbxassetid://71943417038899"]="rbxassetid://82799171400386",
["rbxassetid://87693619589137"]="rbxassetid://92275420982656",
["rbxassetid://129110080078131"]="rbxassetid://125495263459159",
["rbxassetid://119146407677113"]="rbxassetid://88584113584153",
["rbxassetid://139314600485388"]="rbxassetid://97174468950342",
["rbxassetid://79309520860943"]="rbxassetid://76604442554449",
["rbxassetid://103809435352650"]="rbxassetid://89039561932303",
["rbxassetid://104064911677069"]="rbxassetid://138510667397957",
["rbxassetid://118157916447337"]="rbxassetid://131749714468623",
["rbxassetid://92415768954692"]="rbxassetid://109344904865932",
["rbxassetid://138317912794832"]="rbxassetid://137569773428525",
["rbxassetid://133329967379103"]="rbxassetid://94497250175749",
["rbxassetid://120406982235116"]="rbxassetid://99018391816950",
["rbxassetid://85433515919548"]="rbxassetid://123397018277258",
["rbxassetid://119402021128009"]="rbxassetid://91170622853242",
["rbxassetid://83085917728995"]="rbxassetid://96942156271233",
["rbxassetid://88394051140498"]="rbxassetid://119665496491642",
["rbxassetid://104076339965857"]="rbxassetid://84588755148519",
["rbxassetid://94818606359534"]="rbxassetid://126563478080529"
}

local HOLD_SECONDS = 12

local function openGuessMusicUi()
	if guessGui then return end
	local sgG = Instance.new("ScreenGui")
	sgG.Name="答案"
	sgG.IgnoreGuiInset=true
	sgG.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
	sgG.DisplayOrder=99999
	pcall(function()sgG.Parent=lp.PlayerGui end)
	guessGui = sgG

	local mainFrame=Instance.new("Frame")
	mainFrame.Size=UDim2.new(0,140,0,140)
	mainFrame.Position=UDim2.new(0.05,0,0.15,0)
	mainFrame.BackgroundColor3=Color3.new(0,0,0)
	mainFrame.BackgroundTransparency=0.2
	mainFrame.Parent=sgG
	Instance.new("UICorner",mainFrame).CornerRadius=UDim.new(0,8)

	local dragBar=Instance.new("TextButton")
	dragBar.Size=UDim2.new(1,0,0,22)
	dragBar.BackgroundColor3=Color3.new(0.15,0.2,0.3)
	dragBar.Text="答案"
	dragBar.TextColor3=Color3.new(1,1,1)
	dragBar.Font=Enum.Font.GothamBold
	dragBar.TextSize=10
	dragBar.Parent=mainFrame
	Instance.new("UICorner",dragBar).CornerRadius=UDim.new(0,8)

	local coverImg=Instance.new("ImageLabel")
	coverImg.Size=UDim2.new(1,-12,1,-34)
	coverImg.Position=UDim2.new(0,6,0,26)
	coverImg.BackgroundTransparency=1
	coverImg.Image=""
	coverImg.Parent=mainFrame
	Instance.new("UICorner",coverImg).CornerRadius=UDim.new(0,6)

	local draggingG=false
	local dragStartG,frameStartG
	dragBar.InputBegan:Connect(function(input)
		if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType.MouseButton1 then
			draggingG=true
			dragStartG=input.Position
			frameStartG=Vector2.new(mainFrame.AbsolutePosition.X,mainFrame.AbsolutePosition.Y)
		end
	end)
	uis.InputChanged:Connect(function(input)
		if not draggingG then return end
		if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseMovement then
			local delta=input.Position-dragStartG
			mainFrame.Position=UDim2.new(0,frameStartG.X+delta.X,0,frameStartG.Y+delta.Y)
		end
	end)
	uis.InputEnded:Connect(function(input)
		if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType.MouseButton1 then
			draggingG=false
		end
	end)

	local coverShowExpire = 0
	guessTaskId = task.spawn(function()
		while guessMusicEnable do
			local now = os.clock()
			local sound = ss:FindFirstChild("DisplaySongSound")
			if sound then
				local pitch = sound.Pitch
				if math.abs(pitch - 1) > 0.01 then
					local raw = tostring(sound.AudioContent)
					local sid = raw:match("rbxassetid://%d+")
					if sid then
						local asset = songCoverMap[sid]
						if asset then
							coverImg.Image = asset
							coverShowExpire = now + HOLD_SECONDS
						end
					end
				else
					coverImg.Image = ""
					coverShowExpire = 0
				end
			end
			if now > coverShowExpire and coverImg.Image ~= "" then
				coverImg.Image = ""
				coverShowExpire = 0
			end
			task.wait(0.025)
		end
	end)
end

local function closeGuessMusicUi()
	if guessTaskId then
		task.cancel(guessTaskId)
		guessTaskId = nil
	end
	if guessGui then
		pcall(function() guessGui:Destroy() end)
		guessGui = nil
	end
end

cleanup.connections[#cleanup.connections+1] = foldBtn.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType.MouseButton1 then
		dragging = true
		movedDuringDrag = false
		dragStart = input.Position
		startPos = main.Position
	end
end)

cleanup.connections[#cleanup.connections+1] = uis.InputChanged:Connect(function(input)
	if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType.MouseMovement) then
		local delta = input.Position - dragStart
		if delta.Magnitude > DRAG_THRESHOLD then
			movedDuringDrag = true
		end
		main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	end
end)

cleanup.connections[#cleanup.connections+1] = uis.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType.MouseButton1 then
		dragging = false
	end
end)

cleanup.connections[#cleanup.connections+1] = foldBtn.MouseButton1Click:Connect(function()
	if movedDuringDrag then return end
	folded = not folded
	cont.Visible = not folded
	credit.Visible = not folded
	foldBtn.Text = folded and "▼ Phonk 脚本" or "▶ Phonk 脚本"
	main.Size = folded and UDim2.new(0,160,0,28) or UDim2.new(0,160,0,202)
end)

cleanup.connections[#cleanup.connections+1] = tg1.MouseButton1Click:Connect(function()
	autoClick = not autoClick
	mark1.Transparency = autoClick and 0 or 1
end)

cleanup.connections[#cleanup.connections+1] = tg2.MouseButton1Click:Connect(function()
	autoRebirth = not autoRebirth
	mark2.Transparency = autoRebirth and 0 or 1
end)

cleanup.connections[#cleanup.connections+1] = tg3.MouseButton1Click:Connect(function()
	autoEventCollect = not autoEventCollect
	mark3.Transparency = autoEventCollect and 0 or 1
end)

cleanup.connections[#cleanup.connections+1] = tg4.MouseButton1Click:Connect(function()
	autoBuyBlock = not autoBuyBlock
	mark4.Transparency = autoBuyBlock and 0 or 1
end)

cleanup.connections[#cleanup.connections+1] = tg5.MouseButton1Click:Connect(function()
	guessMusicEnable = not guessMusicEnable
	mark5.Transparency = guessMusicEnable and 0 or 1
	if guessMusicEnable then
		openGuessMusicUi()
	else
		closeGuessMusicUi()
	end
end)

local Remotes = rs:WaitForChild("Remotes")
local ClickBrainrot = Remotes:WaitForChild("ClickBrainrot")
local RebirthRemote = Remotes:WaitForChild("Rebirth")
local RandomEventsInteract = Remotes:WaitForChild("RandomEventsInteract")
local RandomEventsUI = Remotes:WaitForChild("RandomEventsUI")
local BuyLuckyBlockShopCash = Remotes:WaitForChild("BuyLuckyBlockShopCash")
local GetLuckyBlockShopState = Remotes:WaitForChild("GetLuckyBlockShopState")
local leaderstats = lp:WaitForChild("leaderstats")
local RebirthsStat = leaderstats:WaitForChild("Rebirths")

local clickBuffer = 0
local bufferPending = false
local lastClickTime = 0

local function flushClicksToServer()
	bufferPending = false
	if clickBuffer > 0 then
		local send = clickBuffer
		clickBuffer = 0
		ClickBrainrot:FireServer(send)
	end
end

local function doClientClick()
	local now = os.clock()
	if now - lastClickTime >= 0.012 then
		lastClickTime = now
		clickBuffer += 1
		if not bufferPending then
			bufferPending = true
			task.delay(0.05, flushClicksToServer)
		end
	end
end

local function rawRebirthCall()
	local target = RebirthsStat.Value + 1
	pcall(function()
		RebirthRemote:InvokeServer("Manual", target)
	end)
end

cleanup.tasks[#cleanup.tasks+1] = task.spawn(function()
	while task.wait() do
		if autoClick then doClientClick() end
	end
end)

cleanup.tasks[#cleanup.tasks+1] = task.spawn(function()
	while task.wait(0.4) do
		if autoRebirth then rawRebirthCall() end
	end
end)

cleanup.connections[#cleanup.connections+1] = RandomEventsUI.OnClientEvent:Connect(function(mode, data)
	if not autoEventCollect then return end
	pcall(function()
		local token = tonumber(data.token) or 0
		local evt = tostring(data.event or "")
		if mode == "Start" and token > 0 and (evt == "GoldenCash" or evt == "FlyingLuckyBlock") then
			if sentTokens[token] then return end
			sentTokens[token] = true
			task.delay(0.25,function()
				RandomEventsInteract:FireServer("Collect",{event = evt,token = token})
			end)
			task.delay(3,function()
				sentTokens[token] = nil
			end)
		end
	end)
end)

cleanup.tasks[#cleanup.tasks+1] = task.spawn(function()
	while task.wait(2.5) do
		if not autoBuyBlock then continue end
		pcall(function()
			local shopState = GetLuckyBlockShopState:InvokeServer()
			if not shopState or not shopState.refreshRevision or not shopState.offers then return end
			local rev = shopState.refreshRevision
			for idx, offer in ipairs(shopState.offers) do
				if tonumber(offer.stock or 0) > 0 then
					BuyLuckyBlockShopCash:InvokeServer(idx, rev)
				end
			end
		end)
	end
end)