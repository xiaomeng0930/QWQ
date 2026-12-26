local MARK_KEY = "q7"
local MARK_VAL = "1"
local SCRIPT_VERSION = "1.0.70"
local RUN_ID = {}

local function RandomName()
    local chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
    local len = math.random(10, 16)
    local out = ""
    for _ = 1, len do
        local idx = math.random(1, #chars)
        out = out .. string.sub(chars, idx, idx)
    end
    return out
end

local function MarkUI(gui)
    if not gui then return end
    pcall(function() gui:SetAttribute(MARK_KEY, MARK_VAL) end)
    pcall(function()
        if getgenv then
            local list = getgenv().AnimeGuis
            if not list then
                list = {}
                getgenv().AnimeGuis = list
            end
            table.insert(list, gui)
        end
    end)
end

local function IsRunActive()
    if not getgenv then return true end
    return getgenv().AnimeRunId == RUN_ID
end

local function TrackConn(conn)
    if conn and getgenv then
        pcall(function()
            local list = getgenv().AnimeConns
            if not list then
                list = {}
                getgenv().AnimeConns = list
            end
            table.insert(list, conn)
        end)
    end
    return conn
end

local function TrackCleanup(fn)
    if fn and getgenv then
        pcall(function()
            local list = getgenv().AnimeCleanups
            if not list then
                list = {}
                getgenv().AnimeCleanups = list
            end
            table.insert(list, fn)
        end)
    end
end

local function CleanOldUI()
    pcall(function()
        if getgenv then
            getgenv().AnimeRunId = nil
            local conns = getgenv().AnimeConns
            if conns then
                for _, c in ipairs(conns) do
                    pcall(function() if c and c.Disconnect then c:Disconnect() end end)
                end
                getgenv().AnimeConns = nil
            end
            local cleanups = getgenv().AnimeCleanups
            if cleanups then
                for _, fn in ipairs(cleanups) do
                    pcall(fn)
                end
                getgenv().AnimeCleanups = nil
            end
        end
    end)
    pcall(function()
        local B = getgenv and getgenv().AnimeBall
        if B and B.Parent then B:Destroy() end
    end)
    pcall(function()
        local W = getgenv and getgenv().AnimeWindow
        if W and W.Destroy and not W.Destroyed then W:Destroy() end
    end)
    pcall(function()
        if getgenv then
            getgenv().AnimeWindow = nil
            getgenv().AnimeBall = nil
        end
    end)
    local parents = {}
    pcall(function() table.insert(parents, game:GetService("CoreGui")) end)
    pcall(function() table.insert(parents, game:GetService("Players").LocalPlayer:FindFirstChild("PlayerGui")) end)
    pcall(function() if gethui then table.insert(parents, gethui()) end end)
    local killNames = {
        ["AnimeFloatBall"] = true, ["WindUI"] = true,
        ["WindUI/Notifications"] = true, ["WindUI/Dropdowns"] = true,
        ["WindUI/Tooltips"] = true, ["LogBoard"] = true, ["AnimeGlassLog"] = true,
    }
    for _, parent in ipairs(parents) do
        if parent then
            for _, child in ipairs(parent:GetChildren()) do
                if child:IsA("ScreenGui") then
                    local childName = child.Name or ""
                    local marked = false
                    pcall(function() marked = child:GetAttribute(MARK_KEY) == MARK_VAL end)
                    if marked or killNames[childName] or string.find(childName, "^Setting_%d+$") or string.find(childName, "^Float_%d+$") then
                        pcall(function() child:Destroy() end)
                    end
                end
            end
        end
    end
    pcall(function()
        if getgenv then
            local list = getgenv().AnimeGuis
            if list then
                for _, g in ipairs(list) do
                    pcall(function() if g and g.Destroy and g.Parent then g:Destroy() end end)
                end
                getgenv().AnimeGuis = nil
            end
        end
    end)
end

if game and game.IsLoaded then
    while not game:IsLoaded() do
        task.wait(0.2)
    end
end

CleanOldUI()
task.wait(0.15)

if getgenv then
    getgenv().AnimeRunId = RUN_ID
    getgenv().AnimeConns = {}
end

local OldFolder = "AnimeUI"
local function RemoveOldFolder(path)
    pcall(function()
        if not isfolder(path) then return end
        if listfiles then
            for _, f in ipairs(listfiles(path)) do
                local full = f
                if not string.find(f, "/") then full = path .. "/" .. f end
                pcall(function()
                    if isfolder(full) then
                        RemoveOldFolder(full)
                    elseif delfile then
                        delfile(full)
                    end
                end)
            end
        end
        if delfile then pcall(function() delfile(path .. "/float_icon.jpg") end) end
        if delfolder then pcall(function() delfolder(path) end) end
    end)
end
RemoveOldFolder(OldFolder)

local Folder = "grjz"
if not isfolder(Folder) then makefolder(Folder) end

local WINDUI_URL = "https://raw.githubusercontent.com/Footagesus/WindUI/refs/heads/main/dist/main.lua"
local WINDUI_PATH = Folder .. "/wui.lua"
local winduiSrc = nil
if typeof(readfile) == "function" and isfile(WINDUI_PATH) then
    pcall(function() winduiSrc = readfile(WINDUI_PATH) end)
end
if typeof(winduiSrc) ~= "string" or #winduiSrc < 1000 then
    local ok, data = pcall(function() return game:HttpGet(WINDUI_URL) end)
    if ok and typeof(data) == "string" and #data > 1000 then
        winduiSrc = data
        if typeof(writefile) == "function" then
            pcall(function() writefile(WINDUI_PATH, data) end)
        end
    end
end
if typeof(winduiSrc) ~= "string" then return end
local WindUI = loadstring(winduiSrc)()

local ICON_URL = "https://raw.githubusercontent.com/xiaomeng0930/QWQ/main/zgr.jpg"
local ICON_PATH = Folder .. "/xfqUI.jpg"

local function IsJpeg(data)
    if typeof(data) ~= "string" then return false end
    local h = data:sub(1, 3)
    return h == "\255\216\255"
end

local function DownloadIcon(url)
    local ok, data = pcall(function()
        if syn and syn.request then return syn.request({Url=url,Method="GET"}).Body
        elseif http_request then return http_request({Url=url,Method="GET"}).Body
        else return game:HttpGet(url) end
    end)
    if ok and data and IsJpeg(data) and #data > 100 then
        pcall(function() writefile(ICON_PATH, data) end)
        return data
    end
    return nil
end

pcall(function()
    if not isfile(ICON_PATH) then
        DownloadIcon(ICON_URL)
    else
        local ok, old = pcall(function() return readfile(ICON_PATH) end)
        if not ok or not IsJpeg(old) then
            DownloadIcon(ICON_URL)
        end
    end
end)

local function ClearIconCache()
    pcall(function()
        if typeof(listfiles) ~= "function" or typeof(delfile) ~= "function" then return end
        local dirs = { Folder, Folder .. "/assets" }
        for _, dir in ipairs(dirs) do
            local okList, items = pcall(function() return listfiles(dir) end)
            if okList and items then
                for _, f in ipairs(items) do
                    local full = tostring(f)
                    if not string.find(full, "/") and not string.find(full, "\\") then
                        full = dir .. "/" .. full
                    end
                    local base = string.match(full, "([^/\\]+)$") or full
                    if string.match(base, "^xfqUI_%d+%.jpg$") then
                        pcall(function() delfile(full) end)
                    end
                end
            end
        end
    end)
end

local function LoadIconAsset()
    local ok, data = pcall(function() return readfile(ICON_PATH) end)
    if ok and IsJpeg(data) and typeof(writefile) == "function" then
        local cacheDir = Folder .. "/assets"
        pcall(function()
            if typeof(isfolder) == "function" and typeof(makefolder) == "function" and not isfolder(cacheDir) then
                makefolder(cacheDir)
            end
        end)
        local temp = cacheDir .. "/xfqUI_" .. tostring(math.random(100000, 999999)) .. ".jpg"
        local wrote = pcall(function() writefile(temp, data) end)
        if wrote then
            local aok, id = pcall(function() return getcustomasset(temp) end)
            if aok and id ~= nil and id ~= false and tostring(id) ~= "" and tostring(id) ~= "nil" then
                return tostring(id)
            end
        end
    end
    local aok, id = pcall(function() return getcustomasset(ICON_PATH) end)
    if aok and id ~= nil and id ~= false and tostring(id) ~= "" and tostring(id) ~= "nil" then
        return tostring(id)
    end
    return nil
end

local function ApplyBallImage(target, asset)
    if not target or not asset or asset == "" then return end
    pcall(function()
        target.Image = asset
        target.ImageTransparency = 0
        target.ImageColor3 = Color3.new(1, 1, 1)
    end)
    pcall(function()
        if Content and Content.fromUri then
            target.ImageContent = Content.fromUri(asset)
        end
    end)
end

ClearIconCache()
local iconAsset = LoadIconAsset()
local iconFallback = false
if not iconAsset then
    iconAsset = "rbxasset://textures/ui/LuaApp/graphic/player.png"
    iconFallback = true
end

local function BuildTheme(h1, h2, h3)
    return {
        Name = "AnimeGlass",
        Accent = WindUI:Gradient({ ["0"] = {Color=Color3.fromHex(h1),Transparency=0}, ["100"] = {Color=Color3.fromHex(h2),Transparency=0} }, {Rotation=45}),
        Dialog = Color3.fromHex("#1a1a2e"),
        Outline = Color3.fromHex("#ffffff"),
        Text = Color3.fromHex("#ffffff"),
        Placeholder = Color3.fromHex("#a1a1aa"),
        Background = Color3.fromHex("#0f0f1a"),
        Icon = Color3.fromHex("#ffffff"),
        Button = WindUI:Gradient({ ["0"] = {Color=Color3.fromHex(h1),Transparency=0.1}, ["100"] = {Color=Color3.fromHex(h2),Transparency=0.1} }, {Rotation=45}),
        Toggle = Color3.fromHex(h3), Slider = Color3.fromHex(h3), Checkbox = Color3.fromHex(h3),
        ToggleBar = Color3.fromHex("#ffffff"),
        CheckboxIcon = Color3.fromHex("#ffffff"),
        CheckboxBorder = Color3.fromHex("#ffffff"),
        CheckboxBorderTransparency = 0.6,
        SliderThumb = Color3.fromHex("#ffffff"),
        SliderIcon = Color3.fromHex("#ffffff"),
        ElementBackground = Color3.fromHex("#ffffff"),
        ElementBackgroundTransparency = 0.88,
        PanelBackground = Color3.fromHex("#ffffff"),
        PanelBackgroundTransparency = 0.94,
        LabelBackground = Color3.fromHex("#ffffff"),
        LabelBackgroundTransparency = 0.9,
        TabBackground = Color3.fromHex("#0f0f1a"),
        TabBackgroundHover = Color3.fromHex("#0f0f1a"),
        TabBackgroundHoverTransparency = 1,
        TabBackgroundActive = Color3.fromHex(h3),
        TabBackgroundActiveTransparency = 0.85,
        TabBorder = Color3.fromHex("#ffffff"),
        TabBorderTransparency = 0.9,
        TabBorderTransparencyActive = 0.6,
        TabText = Color3.fromHex("#ffffff"),
        TabTextTransparency = 0.3,
        TabTextTransparencyActive = 0,
        TabTitle = Color3.fromHex("#ffffff"),
        TabIcon = Color3.fromHex("#ffffff"),
        TabIconTransparency = 0.4,
        TabIconTransparencyActive = 0.1,
        ElementTitle = Color3.fromHex("#ffffff"),
        ElementDesc = Color3.fromHex("#a1a1aa"),
        ElementIcon = Color3.fromHex("#ffffff"),
        PopupBackground = Color3.fromHex("#0f0f1a"),
        PopupTitle = Color3.fromHex("#ffffff"),
        PopupContent = Color3.fromHex("#a1a1aa"),
        PopupIcon = Color3.fromHex(h3),
        DialogBackground = Color3.fromHex("#0f0f1a"),
        DialogTitle = Color3.fromHex("#ffffff"),
        DialogContent = Color3.fromHex("#a1a1aa"),
        DialogIcon = Color3.fromHex(h3),
        Notification = Color3.fromHex("#0f0f1a"),
        NotificationTitle = Color3.fromHex("#ffffff"),
        NotificationContent = Color3.fromHex("#a1a1aa"),
        SearchBarBorder = Color3.fromHex("#ffffff"),
        SearchBarBorderTransparency = 0.7,
        DropdownBackground = Color3.fromHex("#1a1a2e"),
        DropdownTabBackground = Color3.fromHex("#ffffff"),
        DropdownTabBorder = Color3.fromHex("#ffffff"),
        AcrylicMain = Color3.fromHex("#ffffff"),
        AcrylicNoise = 0.9,
    }
end

WindUI:AddTheme(BuildTheme("#ff6ec7", "#7873f5", "#ff6ec7"))
WindUI:SetTheme("AnimeGlass")

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local player = Players.LocalPlayer
pcall(function() player:SetAttribute("HidePvPOffers", true) end)
local UserInputService = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")

local Window = WindUI:CreateWindow({
    Title = "国人捐赠HUB " .. SCRIPT_VERSION,
    Author = "by.小梦",
    Folder = Folder,
    Size = UDim2.new(0, 620, 0, 460),
    Theme = "AnimeGlass",
    Acrylic = true,
    Transparent = true,
    Radius = 20,
    ElementsRadius = 24,
    HideSearchBar = false,
    ScrollBarEnabled = true,
    SideBarWidth = 180,
    Topbar = { Height = 52, ButtonsType = "Default" },
    OpenButton = { Enabled = false },
    User = { Enabled = true },
})

if getgenv then getgenv().AnimeWindow = Window end
WindUI:SetNotificationLower(true)

task.spawn(function()
    while (not Window or not Window.UIElements or not Window.UIElements.Main) and IsRunActive() do task.wait(0.1) end
    if not IsRunActive() then return end
    task.wait(0.6)
    if not IsRunActive() then return end
    pcall(function() Window:DisableTopbarButtons({"Close", "Minimize", "Fullscreen"}) end)
    pcall(function()
        local bg = Window.UIElements.Main:FindFirstChild("Background")
        if bg then
            for _, c in ipairs(bg:GetChildren()) do
                if c:IsA("ImageLabel") and c.Name ~= "Blur" then
                    c.Image = "" c.ImageTransparency = 1 c.Visible = false
                end
                if c:IsA("VideoFrame") then c:Destroy() end
            end
        end
        if Window.UIElements.BackgroundGradient then
            Window.UIElements.BackgroundGradient:Destroy()
            Window.UIElements.BackgroundGradient = nil
        end
    end)
    pcall(function()
        if Window.OpenButtonMain and Window.OpenButtonMain.Button then
            Window.OpenButtonMain.Button.Visible = false
        end
    end)
end)

local BALL_SIZE = 38

local ballGui = Instance.new("ScreenGui")
ballGui.Name = RandomName()
ballGui.ResetOnSpawn = false
ballGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ballGui.IgnoreGuiInset = true
pcall(function() ballGui.Parent = game:GetService("CoreGui") end)
if not ballGui.Parent then
    ballGui.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
end
pcall(function() if getgenv then getgenv().AnimeBall = ballGui end end)
MarkUI(ballGui)

local ball = Instance.new("ImageLabel")
ball.Name = "Ball"
ball.Size = UDim2.fromOffset(BALL_SIZE, BALL_SIZE)
ball.Position = UDim2.new(0, 30, 0.5, -BALL_SIZE / 2)
ball.BackgroundColor3 = Color3.fromHex("#0f0f1a")
ball.BackgroundTransparency = 0.05
ball.Image = iconAsset
ball.ImageTransparency = 0
ball.ImageColor3 = Color3.new(1, 1, 1)
ball.ScaleType = Enum.ScaleType.Crop
ball.ZIndex = 10
ball.Active = true
ball.Parent = ballGui
ApplyBallImage(ball, iconAsset)
task.spawn(function()
    task.wait(0.4)
    if not IsRunActive() then return end
    if iconFallback then
        local retryAsset = LoadIconAsset()
        if retryAsset then
            ApplyBallImage(ball, retryAsset)
        end
    else
        ApplyBallImage(ball, iconAsset)
    end
end)

local ballCorner = Instance.new("UICorner")
ballCorner.CornerRadius = UDim.new(1, 0)
ballCorner.Parent = ball

local stroke = Instance.new("UIStroke")
stroke.Thickness = 1.5
stroke.ApplyStrokeMode = "Border"
stroke.Color = Color3.fromHex("#ffffff")
stroke.Transparency = 0.05
stroke.Parent = ball

local strokeGrad = Instance.new("UIGradient")
strokeGrad.Rotation = 45
strokeGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromHex("#ff6ec7")),
    ColorSequenceKeypoint.new(0.5, Color3.fromHex("#7873f5")),
    ColorSequenceKeypoint.new(1, Color3.fromHex("#ff6ec7")),
})
strokeGrad.Parent = stroke

local pulseRing = Instance.new("Frame")
pulseRing.Name = "PulseRing"
pulseRing.Size = UDim2.fromOffset(BALL_SIZE, BALL_SIZE)
pulseRing.Position = UDim2.new(ball.Position.X.Scale, ball.Position.X.Offset + BALL_SIZE / 2, ball.Position.Y.Scale, ball.Position.Y.Offset + BALL_SIZE / 2)
pulseRing.AnchorPoint = Vector2.new(0.5, 0.5)
pulseRing.BackgroundTransparency = 1
pulseRing.ZIndex = 8
pulseRing.Active = false
pulseRing.Parent = ballGui

local pulseCorner = Instance.new("UICorner")
pulseCorner.CornerRadius = UDim.new(1, 0)
pulseCorner.Parent = pulseRing

local pulseStroke = Instance.new("UIStroke")
pulseStroke.Thickness = 1.2
pulseStroke.Color = Color3.fromHex("#ff6ec7")
pulseStroke.Transparency = 0.3
pulseStroke.Parent = pulseRing

local currentBallSize = BALL_SIZE

local function UpdatePulsePosition()
    pulseRing.Position = UDim2.new(
        ball.Position.X.Scale, ball.Position.X.Offset + currentBallSize / 2,
        ball.Position.Y.Scale, ball.Position.Y.Offset + currentBallSize / 2
    )
end

task.spawn(function()
    local t = 0
    while pulseRing.Parent and IsRunActive() do
        local dt = task.wait(0.03)
        t = t + dt
        strokeGrad.Rotation = (t * 60) % 360
        local phase = (t * 1.2) % 1
        local size = currentBallSize + phase * 14
        pulseRing.Size = UDim2.fromOffset(size, size)
        UpdatePulsePosition()
        pulseStroke.Transparency = phase * 0.85
        pulseStroke.Color = Color3.fromHSV(((t * 0.12) % 1), 0.7, 1)
    end
end)

local dragging = false
local dragStart, startPos
local clickStartTime, clickStartPos
local hasDragged = false
local originalMouseBehavior = UserInputService.MouseBehavior

TrackConn(ball.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        hasDragged = false
        dragStart = input.Position
        startPos = ball.Position
        clickStartTime = tick()
        clickStartPos = input.Position
        originalMouseBehavior = UserInputService.MouseBehavior
        UserInputService.MouseBehavior = Enum.MouseBehavior.Default
    end
end))

TrackConn(UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        if math.abs(delta.X) > 3 or math.abs(delta.Y) > 3 then hasDragged = true end
        ball.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        UpdatePulsePosition()
    end
end))

TrackConn(UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        if dragging then
            dragging = false
            UserInputService.MouseBehavior = originalMouseBehavior
            if not hasDragged and clickStartPos then
                local moved = (input.Position - clickStartPos).Magnitude
                local elapsed = tick() - clickStartTime
                if moved < 8 and elapsed < 0.5 then
                    if Window.Closed then Window:Open() else Window:Close() end
                end
            end
            clickStartPos = nil
        end
    end
end))

task.spawn(function()
    while (not Window or not Window.TabModule) and IsRunActive() do task.wait(0.1) end
    if not IsRunActive() then return end
    task.wait(0.5)
    if not IsRunActive() then return end
    local tabModule = Window.TabModule
    local function FixTabs()
        if not tabModule or not tabModule.Tabs then return end
        for _, tab in pairs(tabModule.Tabs) do
            if tab.UIElements and tab.UIElements.Main and not tab.Selected then
                pcall(function()
                    local t = WindUI.Themes["AnimeGlass"]
                    if typeof(t.TabBackground) == "Color3" then
                        tab.UIElements.Main.ImageColor3 = t.TabBackground
                    end
                end)
            end
        end
    end
    task.spawn(function()
        while Window and not Window.Destroyed and IsRunActive() do
            task.wait(0.12)
            FixTabs()
        end
    end)
end)

local MainTab = Window:Tab({ Title = "信息", Icon = "home" })

local lblPoints = MainTab:Paragraph({ Title = "当前积分" })
local lblRobux = MainTab:Paragraph({ Title = "总取出 rubux" })
local lblDaily = MainTab:Paragraph({ Title = "今日已取出" })
local lblStatus = MainTab:Paragraph({ Title = "状态" })
local lblPing = MainTab:Paragraph({ Title = "Ping" })
local lblJobId = MainTab:Paragraph({ Title = "服务器 ID" })

task.spawn(function()
    while (not lblJobId or not lblJobId.UIElements or not lblJobId.UIElements.Main) and IsRunActive() do task.wait(0.1) end
    if not IsRunActive() then return end
    task.wait(0.5)
    if not IsRunActive() then return end
    if lblJobId.UIElements.Main then
        lblJobId.UIElements.Main.Active = true
        TrackConn(lblJobId.UIElements.Main.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                pcall(function() setclipboard(game.JobId) end)
                WindUI:Notify({ Title = "已复制", Content = "服务器 ID 已复制到剪贴板", Duration = 2 })
            end
        end))
    end
end)

task.spawn(function()
    while task.wait(0.5) do
        if not IsRunActive() then break end
        if not player or not player.Parent then break end
        pcall(function()
            local points = player:GetAttribute("Points") or player:GetAttribute("积分")
            local robux = player:GetAttribute("Robux") or player:GetAttribute("罗宝")
            local ls = player:FindFirstChild("leaderstats")
            if ls then
                if ls:FindFirstChild("Points") then points = ls.Points.Value end
                if ls:FindFirstChild("Robux") then robux = ls.Robux.Value end
            end
            if points then lblPoints:SetDesc(tostring(points)) end
            if robux then lblRobux:SetDesc(tostring(robux)) end
            local ping = player:GetNetworkPing() * 1000
            lblPing:SetDesc(string.format("%.0f ms", ping))
            lblJobId:SetDesc(game.JobId)
            local playerGui = player:FindFirstChild("PlayerGui")
            if playerGui then
                local hud = playerGui:FindFirstChild("HUD")
                if hud then
                    local menus = hud:FindFirstChild("Menus")
                    if menus then
                        local takeout = menus:FindFirstChild("Takeout")
                        if takeout then
                            local rewardPanel = takeout:FindFirstChild("RewardPanel")
                            if rewardPanel then
                                local pointsLabel = rewardPanel:FindFirstChild("PointsLabel")
                                if pointsLabel then
                                    local curPoints = string.match(pointsLabel.Text, "积分：([%d%.]+)")
                                    lblPoints:SetDesc(curPoints or "0")
                                end
                                local applesLabel = rewardPanel:FindFirstChild("ApplesLabel")
                                if applesLabel then
                                    local curRobux = string.match(applesLabel.Text, "罗宝：([%d]+)")
                                    lblRobux:SetDesc(curRobux or "0")
                                end
                                local dailyLabel = rewardPanel:FindFirstChild("DailyLabel")
                                if dailyLabel then
                                    local dailyTaken, dailyLimit = string.match(dailyLabel.Text, "今日已取出：([%d]+)%s*/%s*([%d]+)")
                                    if dailyTaken and dailyLimit then
                                        lblDaily:SetDesc(dailyTaken .. " / " .. dailyLimit)
                                    else
                                        lblDaily:SetDesc("0 / 0")
                                    end
                                end
                                local statusLabel = rewardPanel:FindFirstChild("StatusLabel")
                                if statusLabel then
                                    lblStatus:SetDesc(statusLabel.Text)
                                end
                            else
                                lblDaily:SetDesc("未打开面板")
                                lblStatus:SetDesc("未打开面板")
                            end
                        end
                    end
                end
            end
        end)
    end
end)

local PlayerTab = Window:Tab({ Title = "主页", Icon = "user" })

local sprintEnabled = false
local sprintSavedSpeed = nil
local sprintMaxSpeed = nil

local function ReadSprintMaxSpeed(hum)
    local base = 16
    local bonus = 0
    pcall(function()
        local b = hum:GetAttribute("PetBaseWalkSpeed")
        if b ~= nil then
            local n = tonumber(b)
            if n then base = n end
        end
        local s = hum:GetAttribute("PetAppliedSpeedBonus")
        if s == nil then s = player:GetAttribute("PetSpeedBonus") end
        if s ~= nil then
            local n = tonumber(s)
            if n then bonus = n end
        end
    end)
    return base + 7 + bonus
end

TrackConn(RunService.Heartbeat:Connect(function()
    if not sprintEnabled then return end
    local char = player.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    sprintMaxSpeed = ReadSprintMaxSpeed(hum)
    if hum.Health > 0 and hum.MoveDirection.Magnitude > 0 then
        if sprintSavedSpeed == nil then sprintSavedSpeed = hum.WalkSpeed end
        if hum.WalkSpeed ~= sprintMaxSpeed then hum.WalkSpeed = sprintMaxSpeed end
    end
end))

PlayerTab:Toggle({
    Title = "移动加速",
    Desc = "移动时按你加成后的最大移速移动",
    Default = false,
    Callback = function(state)
        sprintEnabled = state
        if state then
            sprintSavedSpeed = nil
            sprintMaxSpeed = nil
        else
            local char = player.Character
            if char then
                local hum = char:FindFirstChildOfClass("Humanoid")
                if hum and sprintSavedSpeed ~= nil then hum.WalkSpeed = sprintSavedSpeed end
            end
            sprintSavedSpeed = nil
            sprintMaxSpeed = nil
        end
        WindUI:Notify({ Title = "移动加速", Content = state and "已开启" or "已关闭", Duration = 2 })
    end
})

if getgenv then
    TrackCleanup(function()
        pcall(function()
            if sprintEnabled then
                local char = player.Character
                if char then
                    local hum = char:FindFirstChildOfClass("Humanoid")
                    if hum and sprintSavedSpeed ~= nil then hum.WalkSpeed = sprintSavedSpeed end
                end
            end
        end)
        sprintEnabled = false
        sprintSavedSpeed = nil
        sprintMaxSpeed = nil
    end)
end

PlayerTab:Button({
    Title = "重置角色",
    Callback = function() if player.Character then player.Character:BreakJoints() end end
})

local pianoPlaying = false
local pianoToken = 0

local pianoNotes = {
    37, 37, 44, 44, 46, 46, 44,
    42, 42, 41, 41, 39, 39, 37,
    44, 44, 42, 42, 41, 41, 39,
    44, 44, 42, 42, 41, 41, 39,
    37, 37, 44, 44, 46, 46, 44,
    42, 42, 41, 41, 39, 39, 37,
}
local pianoBeat = 0.5

local function StopPiano()
    pianoPlaying = false
    pianoToken += 1
end

local function FindPianoEnv()
    local pg = player:FindFirstChild("PlayerGui")
    local gui = pg and pg:FindFirstChild("PianoGui")
    local main = gui and gui:FindFirstChild("Main", true)
    if not main then return nil end
    local ok, env = pcall(getsenv, main)
    if ok and type(env) == "table" and type(env.PlayNoteClient) == "function" then
        return env
    end
    return nil
end

TrackCleanup(StopPiano)

PlayerTab:Button({
    Title = "自动弹奏小星星",
    Callback = function()
        if pianoPlaying then
            WindUI:Notify({ Title = "自动弹奏小星星", Content = "正在演奏中 请稍后再点", Duration = 2 })
            return
        end
        local env = FindPianoEnv()
        if not env then
            WindUI:Notify({ Title = "自动弹奏小星星", Content = "未找到钢琴脚本 Main", Duration = 3 })
            return
        end
        if env.PlayingEnabled ~= true then
            WindUI:Notify({ Title = "自动弹奏小星星", Content = "请先坐到钢琴前进入弹奏状态", Duration = 3 })
            return
        end
        pianoPlaying = true
        pianoToken += 1
        local token = pianoToken
        if not IsRunActive() then
            pianoPlaying = false
            return
        end
        task.spawn(function()
            WindUI:Notify({ Title = "自动弹奏小星星", Content = "开始弹奏", Duration = 2 })
            local t0 = os.clock()
            local acc = 0
            for i = 1, #pianoNotes do
                if not pianoPlaying or pianoToken ~= token or not IsRunActive() then return end
                if env.PlayingEnabled ~= true then
                    pianoPlaying = false
                    WindUI:Notify({ Title = "自动弹奏小星星", Content = "已离开钢琴 停止", Duration = 3 })
                    return
                end
                local d = (t0 + acc) - os.clock()
                if d > 0 then task.wait(d) end
                if not pianoPlaying or pianoToken ~= token or not IsRunActive() then return end
                local ok, err = pcall(env.PlayNoteClient, pianoNotes[i])
                if not ok then
                    pianoPlaying = false
                    WindUI:Notify({ Title = "自动弹奏小星星", Content = "调用失败: " .. tostring(err), Duration = 4 })
                    return
                end
                acc = acc + ((i % 7 == 0) and (pianoBeat * 2) or pianoBeat)
            end
            task.wait(pianoBeat * 2)
            if pianoPlaying and pianoToken == token and IsRunActive() then
                pianoPlaying = false
                WindUI:Notify({ Title = "自动弹奏小星星", Content = "演奏完毕", Duration = 3 })
            end
        end)
    end
})

PlayerTab:Section({ Title = "画画" })

local drawArt = nil
local drawBusy = false
local drawSourceText = ""
local drawRemote = nil
local drawOpenWait = nil
local drawSaveWait = nil
local drawScanCache = nil

local drawStatus = PlayerTab:Paragraph({ Title = "画画状态", Desc = "空闲：填图片地址后点「读取图片」" })

local function DrawSetStatus(text)
    pcall(function()
        if drawStatus and drawStatus.SetDesc then drawStatus:SetDesc(tostring(text)) end
    end)
end

local drawInput = PlayerTab:Input({
    Title = "图片地址",
    Desc = "图床直链 或 本地图片路径",
    Placeholder = "https://... 或 文件名",
    Callback = function(v) drawSourceText = tostring(v or "") end
})

do
    local ok, rs = pcall(function() return game:GetService("ReplicatedStorage") end)
    if ok and rs then
        local dr = rs:FindFirstChild("DataRemotes")
        if dr then
            drawRemote = dr:FindFirstChild("DrawingPaper") or dr:WaitForChild("DrawingPaper", 5)
        end
    end
end

if drawRemote then
    TrackConn(drawRemote.OnClientEvent:Connect(function(act, data)
        if type(data) ~= "table" then return end
        if act == "Paper" and drawOpenWait and data.RequestId == drawOpenWait.RequestId then
            drawOpenWait.result = { ok = true, data = data }
        elseif act == "Saved" and drawSaveWait and data.RequestId == drawSaveWait.RequestId and data.Id == drawSaveWait.Id then
            drawSaveWait.result = { ok = true, data = data }
        elseif act == "Error" then
            if data.Action == "Open" and drawOpenWait then
                drawOpenWait.result = { ok = false, msg = tostring(data.Text or "") .. " " .. tostring(data.Code or "") }
            elseif data.Action == "Save" and drawSaveWait and data.RequestId == drawSaveWait.RequestId then
                drawSaveWait.result = { ok = false, msg = tostring(data.Text or "") .. " " .. tostring(data.Code or "") }
            end
        end
    end))
end

local drawWidths = { 2, 4, 8, 14, 24 }
local drawLevels = { 6, 7, 8, 10, 12, 14, 17, 20, 24 }
local drawMaxPairs = 14000

local function DrawBuildStrokes(iw, ih, buf)
    local function px(x, y)
        local i = (y * iw + x) * 4
        return buffer.readu8(buf, i), buffer.readu8(buf, i + 1), buffer.readu8(buf, i + 2), buffer.readu8(buf, i + 3)
    end
    local sc = math.min(700 / iw, 450 / ih)
    local ox, oy = (700 - iw * sc) / 2, (450 - ih * sc) / 2
    for _, cell in ipairs(drawLevels) do
        local cols, rows = math.floor(700 / cell), math.floor(450 / cell)
        local cw, ch = 700 / cols, 450 / rows
        local grid, usedMap, runs, used = {}, {}, 0, 0
        for r = 1, rows do
            local row, prev = {}, nil
            for c = 1, cols do
                local sr, sg2, sb, sw, cnt = 0, 0, 0, 0, 0
                for j = 0, 2 do
                    for i = 0, 2 do
                        local u = math.floor(((c - 1) * cw + cw * (0.2 + 0.3 * i) - ox) / sc)
                        local v = math.floor(((r - 1) * ch + ch * (0.2 + 0.3 * j) - oy) / sc)
                        if u >= 0 and u < iw and v >= 0 and v < ih then
                            local rr, gg, bb, aa = px(u, v)
                            cnt = cnt + 1
                            sw = sw + aa
                            sr = sr + rr * aa
                            sg2 = sg2 + gg * aa
                            sb = sb + bb * aa
                        end
                    end
                end
                local key = nil
                if cnt > 0 and sw / cnt >= 128 then
                    local r5 = math.floor(sr / sw / 32)
                    local g5 = math.floor(sg2 / sw / 32)
                    local b5 = math.floor(sb / sw / 32)
                    if r5 > 7 then r5 = 7 end
                    if g5 > 7 then g5 = 7 end
                    if b5 > 7 then b5 = 7 end
                    key = (r5 * 8 + g5) * 8 + b5
                end
                row[c] = key
                if key then
                    if not usedMap[key] then usedMap[key] = true; used = used + 1 end
                    if key ~= prev then runs = runs + 1 end
                end
                prev = key
            end
            grid[r] = row
        end
        if 3 * runs - used <= drawMaxPairs then
            local target = math.max(cw, ch) * 0.99
            local wIdx = 5
            for i = 1, 5 do
                if drawWidths[i] >= target then wIdx = i; break end
            end
            local segs = {}
            for r = 1, rows do
                local row, c = grid[r], 1
                while c <= cols do
                    local v = row[c]
                    if v then
                        local s = c
                        while c < cols and row[c + 1] == v do c = c + 1 end
                        local list = segs[v]
                        if not list then list = {}; segs[v] = list end
                        list[#list + 1] = { math.floor((s - 0.5) * 1000 / cols + 0.5), math.floor((c - 0.5) * 1000 / cols + 0.5), math.floor((r - 0.5) * 1000 / rows + 0.5) }
                    end
                    c = c + 1
                end
            end
            local ids = {}
            for id in pairs(segs) do ids[#ids + 1] = id end
            table.sort(ids)
            local strokes, segCount = {}, 0
            for _, id in ipairs(ids) do
                local r5, g5, b5 = math.floor(id / 64), math.floor(id / 8) % 8, id % 8
                local st = { 3 * 16777216 + (r5 * 32 + 16) * 65536 + (g5 * 32 + 16) * 256 + (b5 * 32 + 16), wIdx }
                local list = segs[id]
                for i = 1, #list do
                    local g = list[i]
                    if i > 1 then
                        st[#st + 1] = 1001
                        st[#st + 1] = 1001
                    end
                    st[#st + 1] = g[1]
                    st[#st + 1] = g[3]
                    st[#st + 1] = g[2]
                    st[#st + 1] = g[3]
                    segCount = segCount + 1
                end
                strokes[#strokes + 1] = st
            end
            return strokes, cols, rows, segCount, used, wIdx
        end
    end
    return nil
end

local function DrawGetEditableImage(source, data)
    local okSvc, AS = pcall(function() return game:GetService("AssetService") end)
    if not okSvc or not AS then return nil, "没有 AssetService" end
    local lastErr
    local function fromUri(u)
        local ok, r = pcall(function() return AS:CreateEditableImageAsync(Content.fromUri(u)) end)
        if ok and r then return r end
        lastErr = r
        ok, r = pcall(function() return AS:CreateEditableImageAsync(u) end)
        if ok and r then return r end
        lastErr = r
        return nil
    end
    if type(writefile) == "function" and type(getcustomasset) == "function" then
        local tmp = "autodraw_" .. tostring(math.random(100000, 999999)) .. ".png"
        if not pcall(writefile, tmp, data) then return nil, "writefile 失败" end
        local ok, asset = pcall(getcustomasset, tmp)
        if not ok or type(asset) ~= "string" then return nil, "getcustomasset 失败: " .. tostring(asset) end
        local ei = fromUri(asset)
        if ei then return ei end
    end
    if source:lower():match("^https?://") then
        local ei = fromUri(source)
        if ei then return ei end
    end
    return nil, tostring(lastErr)
end

local function DrawScanImages()
    if drawScanCache then return drawScanCache end
    local out, nodes = {}, 0
    local function walk(root, depth)
        if nodes > 800 or depth < 0 then return end
        local ok, items = pcall(listfiles, root)
        if not ok or type(items) ~= "table" then return end
        for _, it in ipairs(items) do
            if type(it) == "string" then
                nodes = nodes + 1
                local p = it
                if root ~= "." and it:sub(1, #root + 1) ~= root .. "/" then p = root .. "/" .. it end
                local lower = p:lower()
                if lower:match("%.png$") or lower:match("%.jpe?g$") or lower:match("%.bmp$") or lower:match("%.webp$") then
                    out[#out + 1] = p
                elseif depth > 0 then
                    local ok2, sub = pcall(listfiles, p)
                    if ok2 and type(sub) == "table" then walk(p, depth - 1) end
                end
            end
        end
    end
    walk(".", 3)
    drawScanCache = out
    return out
end

local function DrawFindPaper()
    local char = player.Character
    if char then
        for _, d in ipairs(char:GetChildren()) do
            if d:IsA("Tool") and type(d:GetAttribute("DrawingPaperId")) == "string" then return d, true end
        end
    end
    local bp = player:FindFirstChild("Backpack")
    if bp then
        for _, d in ipairs(bp:GetChildren()) do
            if d:IsA("Tool") and type(d:GetAttribute("DrawingPaperId")) == "string" then return d, false end
        end
    end
    return nil, false
end

local function DrawDoRead()
    if drawBusy then DrawSetStatus("正在处理中…") return end
    local source = drawSourceText or ""
    if drawInput then
        local okv, v = pcall(function() return drawInput.Value end)
        if okv and type(v) == "string" then source = v end
    end
    source = tostring(source):match("^%s*(.-)%s*$")
    if source == "" then DrawSetStatus("先在图片地址里填图床直链或本地路径") return end
    drawBusy = true
    DrawSetStatus("读取图片中…")
    local okAll, errAll = pcall(function()
        local data
        if source:lower():match("^https?://") then
            local ok, body = pcall(function() return game:HttpGet(source) end)
            if not ok then error("下载失败: " .. tostring(body), 0) end
            data = body
        else
            if type(readfile) ~= "function" then error("没有 readfile", 0) end
            local tries, seen = {}, {}
            local function add(p)
                if p and p ~= "" and not seen[p] then
                    seen[p] = true
                    tries[#tries + 1] = p
                end
            end
            local function strip(p)
                p = p:gsub("^/storage/emulated/0/", "")
                p = p:gsub("^/sdcard/", "")
                p = p:gsub("^Delta/Workspace/", "")
                return p
            end
            add(source)
            local rel = strip(source)
            if rel ~= source then add(rel) end
            local name = source:match("([^/\\]+)$")
            if name then
                add(name)
                add("Delta/Workspace/" .. rel)
                add("Workspace/" .. rel)
                add("Delta/Workspace/" .. name)
                add("Workspace/" .. name)
            end
            local sd = source:gsub("^/storage/emulated/0", "/sdcard")
            add(sd)
            local lastErr = "?"
            local function tryPath(p)
                local ok, body = pcall(readfile, p)
                if ok and type(body) == "string" and #body > 0 then
                    data = body
                    return true
                end
                lastErr = body
                return false
            end
            for _, p in ipairs(tries) do
                if tryPath(p) then break end
            end
            if not data then
                local images = DrawScanImages()
                local wantRel, wantName = rel:lower(), (name or ""):lower()
                local found = nil
                for _, p in ipairs(images) do
                    local lp = p:lower()
                    if lp == wantRel or lp:sub(-#wantRel - 1) == "/" .. wantRel then
                        found = p
                        break
                    end
                end
                if not found and wantName ~= "" then
                    for _, p in ipairs(images) do
                        if p:lower():match("([^/]+)$") == wantName then
                            found = p
                            break
                        end
                    end
                end
                if found then tryPath(found) end
            end
            if not data then
                local images = DrawScanImages()
                local diag = " [img=" .. #images .. "]"
                for i = 1, math.min(2, #images) do
                    diag = diag .. " " .. images[i]
                end
                error("读文件失败: " .. tostring(lastErr) .. diag, 0)
            end
        end
        if type(data) ~= "string" or #data < 16 then error("数据为空", 0) end
        if #data > 4 * 1024 * 1024 then error("图片超过 4MB", 0) end
        local ei, e = DrawGetEditableImage(source, data)
        if not ei then error("加载图片失败: " .. tostring(e), 0) end
        local sz = ei.Size
        local iw, ih = sz.X, sz.Y
        if iw * ih == 0 then error("图片尺寸为 0", 0) end
        if iw * ih > 1600000 then error(string.format("图太大 %dx%d", iw, ih), 0) end
        local buf = ei:ReadPixelsBuffer(Vector2.zero, sz)
        if not buf then error("ReadPixelsBuffer 返回空", 0) end
        local strokes, cols, rows, segs, colors = DrawBuildStrokes(iw, ih, buf)
        if not strokes then error("图片太复杂，超出笔迹上限", 0) end
        drawArt = { strokes = strokes, segs = segs, colors = colors, cols = cols, rows = rows }
        DrawSetStatus(string.format("已读取 %dx%d · 网格 %d×%d · %d色 · %d段", iw, ih, cols, rows, colors, segs))
    end)
    drawBusy = false
    if not okAll then
        local msg = tostring(errAll)
        DrawSetStatus(msg)
        WindUI:Notify({ Title = "自动画画", Content = msg, Duration = 4 })
    end
end

local function DrawDoDraw()
    if drawBusy then DrawSetStatus("正在处理中…") return end
    if not drawArt then
        DrawSetStatus("先点「读取图片」")
        WindUI:Notify({ Title = "自动画画", Content = "先点「读取图片」", Duration = 3 })
        return
    end
    if not drawRemote then
        DrawSetStatus("找不到 DrawingPaper 远程，进游戏后重载脚本")
        WindUI:Notify({ Title = "自动画画", Content = "找不到 DrawingPaper 远程", Duration = 3 })
        return
    end
    local tool, equipped = DrawFindPaper()
    if not tool then
        DrawSetStatus("没检测到画纸：先把画纸拿在手上")
        WindUI:Notify({ Title = "自动画画", Content = "没检测到画纸：先把画纸拿在手上", Duration = 3 })
        return
    end
    if not equipped then
        DrawSetStatus("画纸在背包里，先拿在手上")
        WindUI:Notify({ Title = "自动画画", Content = "画纸在背包里，先拿在手上", Duration = 3 })
        return
    end
    if tool:GetAttribute("DrawingPaperAlbum") == true then
        DrawSetStatus("这是画册不是画纸")
        WindUI:Notify({ Title = "自动画画", Content = "这是画册不是画纸", Duration = 3 })
        return
    end
    if tool:GetAttribute("DrawingPaperReadOnly") == true then
        DrawSetStatus("这张画纸是只读的")
        WindUI:Notify({ Title = "自动画画", Content = "这张画纸是只读的", Duration = 3 })
        return
    end
    local paperId = tool:GetAttribute("DrawingPaperId")
    drawBusy = true
    DrawSetStatus("打开画纸中…")
    local okAll, errAll = pcall(function()
        drawOpenWait = { RequestId = math.random(100000000, 999999999) }
        drawRemote:FireServer("Open", tool, false, drawOpenWait.RequestId, paperId)
        local t0 = os.clock()
        while not drawOpenWait.result and os.clock() - t0 < 8 do
            if not IsRunActive() then error("脚本已重载", 0) end
            task.wait(0.05)
        end
        local r = drawOpenWait.result
        drawOpenWait = nil
        if not r then error("打开超时", 0) end
        if not r.ok then error("打开失败: " .. r.msg, 0) end
        local d = r.data
        if d.ReadOnly then error("画纸只读", 0) end
        if d.Portrait then error("这是竖版画纸，先在画纸界面切成横版再试", 0) end
        local strokes = {}
        for i = 1, #drawArt.strokes do strokes[i] = drawArt.strokes[i] end
        DrawSetStatus("提交中… " .. drawArt.segs .. " 段")
        drawSaveWait = { RequestId = math.random(100000000, 999999999), Id = d.Id }
        drawRemote:FireServer("Save", d.Id, d.Revision, strokes, drawSaveWait.RequestId, false)
        local t1 = os.clock()
        while not drawSaveWait.result and os.clock() - t1 < 15 do
            if not IsRunActive() then error("脚本已重载", 0) end
            task.wait(0.05)
        end
        pcall(function() drawRemote:FireServer("LiveEnd", d.Id) end)
        local s = drawSaveWait.result
        drawSaveWait = nil
        if not s then error("保存超时", 0) end
        if not s.ok then error("保存失败: " .. s.msg, 0) end
        local tip = ""
        if s.data.AddedToAlbum then tip = " · 已存入画册" end
        DrawSetStatus(string.format("完成 ✓ %d 段 %d 色 · 版本 → %s%s", drawArt.segs, drawArt.colors, tostring(s.data.Revision), tip))
        WindUI:Notify({ Title = "自动画画", Content = "完成 ✓ 已保存到画纸", Duration = 3 })
    end)
    drawBusy = false
    drawOpenWait = nil
    drawSaveWait = nil
    if not okAll then
        local msg = tostring(errAll)
        DrawSetStatus(msg)
        WindUI:Notify({ Title = "自动画画", Content = msg, Duration = 4 })
    end
end

PlayerTab:Button({
    Title = "读取图片",
    Callback = function()
        if drawBusy then WindUI:Notify({ Title = "自动画画", Content = "正在处理中 请稍后再点", Duration = 2 }) return end
        task.spawn(DrawDoRead)
    end
})

PlayerTab:Button({
    Title = "开始画",
    Callback = function()
        if drawBusy then WindUI:Notify({ Title = "自动画画", Content = "正在处理中 请稍后再点", Duration = 3 }) return end
        task.spawn(DrawDoDraw)
    end
})


local function ReadCurrentPoints()
    local points = nil
    pcall(function()
        points = player:GetAttribute("Points") or player:GetAttribute("积分")
        local ls = player:FindFirstChild("leaderstats")
        if ls then
            if ls:FindFirstChild("Points") then points = ls.Points.Value end
        end
        local playerGui = player:FindFirstChild("PlayerGui")
        local hud = playerGui and playerGui:FindFirstChild("HUD")
        local menus = hud and hud:FindFirstChild("Menus")
        local takeout = menus and menus:FindFirstChild("Takeout")
        local rewardPanel = takeout and takeout:FindFirstChild("RewardPanel")
        local pointsLabel = rewardPanel and rewardPanel:FindFirstChild("PointsLabel")
        if pointsLabel and pointsLabel.Text then
            local curPoints = string.match(pointsLabel.Text, "积分：([%d%.]+)")
            if curPoints then points = curPoints end
        end
    end)
    if points == nil then return nil end
    return tonumber(points)
end

local function FormatPointValue(n)
    if n == nil then return "0" end
    if n == math.floor(n) then return tostring(math.floor(n)) end
    return tostring(math.floor(n * 100 + 0.5) / 100)
end

local obbyMap = {
    {Name = "长途跋涉", Region = "LongWalk"},
    {Name = "简单跑酷", Region = "EazyObby"},
    {Name = "困难跑酷", Region = "HardObby"},
    {Name = "极限跑酷", Region = "InsaneObby"},
    {Name = "玻璃桥", Region = "GlassBridgeChallenge"},
}

local function claimObbyReward(obbyRegionName)
    if not IsRunActive() then return end
    local char = player.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local area = Workspace:FindFirstChild("ObbyArea")
    if not area then return end

    local targetRegion = area:FindFirstChild(obbyRegionName)
    if not targetRegion then return WindUI:Notify({ Title = "提示", Content = "地图未加载，请先传送到起点", Duration = 3 }) end

    local startZone = targetRegion:FindFirstChild("StartZone") or targetRegion:FindFirstChild("StartPart")
    if startZone then
        local startPart = startZone:IsA("BasePart") and startZone or startZone:FindFirstChildWhichIsA("BasePart", true)
        if startPart then
            for _ = 1, 3 do
                if not IsRunActive() then return end
                firetouchinterest(hrp, startPart, 0)
                task.wait(0.1)
                firetouchinterest(hrp, startPart, 1)
                task.wait(0.1)
            end
            task.wait(0.6)
        end
    end
    if not IsRunActive() then return end

    if obbyRegionName == "LongWalk" then
        local road = nil
        pcall(function()
            local longWalk = area:FindFirstChild("LongWalk")
            local folder = longWalk and longWalk:FindFirstChild("Folder")
            if folder then
                local list = folder:GetChildren()
                if list then road = list[2] end
            end
        end)
        if not road then return WindUI:Notify({ Title = "提示", Content = "未找到长途跋涉直路", Duration = 3 }) end
        local okPivot, pivot = pcall(function() return road:GetPivot() end)
        local roadPos = okPivot and pivot and pivot.Position or nil
        if not roadPos then
            local okPos, pos = pcall(function() return road.Position end)
            if okPos then roadPos = pos end
        end
        if not roadPos then return WindUI:Notify({ Title = "提示", Content = "无法获取直路位置", Duration = 3 }) end
        hrp.CFrame = CFrame.new(roadPos + Vector3.new(0, 3, 0))
        task.wait(0.9)
    end
    if not IsRunActive() then return end

    local targetPad = nil
    local padModel = targetRegion:FindFirstChild("ThreePointRewardPad")
    if padModel then targetPad = padModel:FindFirstChild("RewardPad") end
    if not targetPad then
        for _, obj in ipairs(targetRegion:GetDescendants()) do
            if obj:IsA("BasePart") and string.find(obj.Name, "RewardPad") then targetPad = obj break end
        end
    end
    if not targetPad then return WindUI:Notify({ Title = "提示", Content = "未找到终点版", Duration = 3 }) end

    hrp.CFrame = CFrame.new(targetPad.Position + Vector3.new(0, 3, 0))
    task.wait(0.5)
    if not IsRunActive() then return end
    for _ = 1, 3 do
        if not IsRunActive() then return end
        firetouchinterest(hrp, targetPad, 0)
        task.wait(0.1)
        firetouchinterest(hrp, targetPad, 1)
        task.wait(0.2)
    end
end

local function claimDailyRewardChest(hrp)
    if not IsRunActive() then return false end
    local area = nil
    pcall(function() area = Workspace:FindFirstChild("EntertainmentArea") end)
    if not area then return false end
    local chest = nil
    pcall(function() chest = area:FindFirstChild("Points Daily Reward Chest") end)
    if not chest then return false end
    local trigger = nil
    pcall(function() trigger = chest:FindFirstChild("ClaimTrigger") end)
    if not trigger then return false end
    local pos = nil
    pcall(function() pos = trigger.Position end)
    if not pos then return false end
    if not IsRunActive() then return false end
    hrp.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0))
    task.wait(0.5)
    if not IsRunActive() then return false end
    firetouchinterest(hrp, trigger, 0)
    task.wait(0.1)
    firetouchinterest(hrp, trigger, 1)
    task.wait(0.3)
    return true
end

local PointsTab = Window:Tab({ Title = "积分", Icon = "coins" })

PointsTab:Button({
    Title = "领取跑酷奖励",
    Callback = function()
        task.spawn(function()
            if not IsRunActive() then return end
            local char = player.Character
            if not char then return end
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if not hrp then return end
            local beforePoints = ReadCurrentPoints()
            for i, data in ipairs(obbyMap) do
                if not IsRunActive() then return end
                claimObbyReward(data.Region)
                if i < #obbyMap then task.wait(1.5) end
            end
            task.wait(1.5)
            if not IsRunActive() then return end
            claimDailyRewardChest(hrp)
            task.wait(1.2)
            if not IsRunActive() then return end
            local afterPoints = ReadCurrentPoints()
            if beforePoints ~= nil and afterPoints ~= nil then
                local gain = afterPoints - beforePoints
                if gain < 0 then gain = 0 end
                WindUI:Notify({ Title = "领取跑酷奖励", Content = "本次增加 +" .. FormatPointValue(gain) .. " 积分", Duration = 4 })
            else
                WindUI:Notify({ Title = "领取跑酷奖励", Content = "奖励已尝试领取", Duration = 3 })
            end
        end)
    end
})

local rainHarvestEnabled = false
local rainHarvestToken = 0
local rainHarvestFoundNotified = false
local rainHarvestEmptyNotified = false
local rainHarvestLastFire = setmetatable({}, { __mode = "k" })

local function StopRainHarvest()
    rainHarvestEnabled = false
    rainHarvestToken += 1
    rainHarvestFoundNotified = false
    rainHarvestEmptyNotified = false
    rainHarvestLastFire = setmetatable({}, { __mode = "k" })
end

local function CollectRobuxTouchParts(obj)
    local parts = {}
    if obj:IsA("BasePart") then
        if obj:FindFirstChild("TouchInterest") then table.insert(parts, obj) end
        return parts
    end
    local ok, desc = pcall(function() return obj:GetDescendants() end)
    if ok and desc then
        for _, d in ipairs(desc) do
            if d:IsA("BasePart") and d:FindFirstChild("TouchInterest") then table.insert(parts, d) end
        end
    end
    return parts
end

local function HarvestDisasterRobux(hrp)
    local folder = Workspace:FindFirstChild("RobuxPickFolder")
    if not folder then return end
    local now = os.clock()
    local list = folder:GetChildren()
    for _, obj in ipairs(list) do
        local last = rainHarvestLastFire[obj]
        if (not last) or (now - last) >= 0.8 then
            local parts = CollectRobuxTouchParts(obj)
            if #parts > 0 then
                rainHarvestLastFire[obj] = now
                for _, part in ipairs(parts) do
                    pcall(function() firetouchinterest(hrp, part, 0) end)
                    task.wait(0.02)
                    pcall(function() firetouchinterest(hrp, part, 1) end)
                end
            end
        end
    end
end

TrackCleanup(StopRainHarvest)

PointsTab:Toggle({
    Title = "积分雨收割",
    Default = false,
    Callback = function(state)
        StopRainHarvest()
        if not state then
            WindUI:Notify({ Title = "积分雨收割", Content = "已关闭", Duration = 2 })
            return
        end
        rainHarvestEnabled = true
        local token = rainHarvestToken
        if not IsRunActive() then
            rainHarvestEnabled = false
            return
        end
        task.spawn(function()
            while rainHarvestEnabled and rainHarvestToken == token and IsRunActive() do
                local folder = Workspace:FindFirstChild("RobuxPickFolder")
                if folder then
                    if not rainHarvestFoundNotified then
                        rainHarvestFoundNotified = true
                        WindUI:Notify({ Title = "积分雨收割", Content = "检测到积分正在拾取", Duration = 3 })
                    end
                    local char = player.Character
                    local hrp = char and char:FindFirstChild("HumanoidRootPart")
                    if hrp then pcall(HarvestDisasterRobux, hrp) end
                elseif not rainHarvestEmptyNotified and not rainHarvestFoundNotified then
                    rainHarvestEmptyNotified = true
                    WindUI:Notify({ Title = "积分雨收割", Content = "当前没有灾难/积分", Duration = 3 })
                end
                task.wait(0.05)
            end
        end)
    end
})

PointsTab:Button({
    Title = "解锁秘密基地成就",
    Callback = function()
        if not IsRunActive() then return end
        local char = player.Character
        if not char then return end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end

        local showArea = Workspace:FindFirstChild("ShowArea")
        local nukePlatform = showArea and showArea:FindFirstChild("NukePlatform")
        local secretArea = nukePlatform and nukePlatform:FindFirstChild("SecretArea")

        if not secretArea then return WindUI:Notify({ Title = "提示", Content = "未找到秘密基地区域", Duration = 3 }) end

        local targetPart = nil
        if secretArea:IsA("BasePart") then targetPart = secretArea
        else
            local touchInterest = secretArea:FindFirstChild("TouchInterest", true)
            if touchInterest and touchInterest.Parent and touchInterest.Parent:IsA("BasePart") then targetPart = touchInterest.Parent
            else targetPart = secretArea:FindFirstChildWhichIsA("BasePart", true) end
        end

        if not targetPart then return WindUI:Notify({ Title = "提示", Content = "未找到可触碰部件", Duration = 3 }) end

        hrp.CFrame = CFrame.new(targetPart.Position + Vector3.new(0, 3, 0))
        task.wait(0.5)
        if not IsRunActive() then return end
        for _ = 1, 5 do
            if not IsRunActive() then return end
            firetouchinterest(hrp, targetPart, 0)
            task.wait(0.1)
            firetouchinterest(hrp, targetPart, 1)
            task.wait(0.2)
        end
        if IsRunActive() then
            WindUI:Notify({ Title = "完成", Content = "已尝试触发秘密基地成就", Duration = 3 })
        end
    end
})

local TeleportTab = Window:Tab({ Title = "传送", Icon = "map-pin" })

TeleportTab:Section({ Title = "我的摊位" })
TeleportTab:Button({
    Title = "传送到我的摊位",
    Callback = function()
        local char = player.Character
        if not char then return end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end

        local booths = Workspace:FindFirstChild("NewLobby") and Workspace.NewLobby:FindFirstChild("Booths")
        if not booths then return WindUI:Notify({ Title = "提示", Content = "未找到摊位区域", Duration = 3 }) end

        local myBooth = nil
        for _, booth in ipairs(booths:GetChildren()) do
            if booth:IsA("Model") then
                local ownerName = booth:GetAttribute("OwnerName") or booth:GetAttribute("Owner")
                local ownerId = booth:GetAttribute("OwnerUserId") or booth:GetAttribute("OwnerId")
                if ownerName == player.Name or ownerId == player.UserId then myBooth = booth break end
                local signGui = booth:FindFirstChild("SignPart") and booth.SignPart:FindFirstChild("BoothSignGui")
                if signGui and signGui:FindFirstChild("Background") then
                    local textLabel = signGui.Background:FindFirstChild("BoothText")
                    if textLabel and string.find(textLabel.Text, player.Name) then myBooth = booth break end
                end
            end
        end

        if not myBooth then return WindUI:Notify({ Title = "提示", Content = "你还没有摆放摊位", Duration = 3 }) end
        local success, pivot = pcall(function() return myBooth:GetPivot() end)
        if not success or not pivot then return WindUI:Notify({ Title = "提示", Content = "无法获取摊位位置", Duration = 3 }) end

        hrp.CFrame = CFrame.new(pivot.Position + Vector3.new(0, 3, 0))
        WindUI:Notify({ Title = "完成", Content = "已传送到你的摊位面前", Duration = 3 })
    end
})

local teleportFallback = {
    {Name = "展示区", Places = {
        {Name = "福利🤑", Pos = Vector3.new(-263, 485, -502)},
        {Name = "服务器动态", Pos = Vector3.new(-201, 481, -591)},
        {Name = "个人取出记录", Pos = Vector3.new(-188, 482, -605)},
        {Name = "待审批清单", Pos = Vector3.new(-171, 484, -588)},
        {Name = "创作者UGC", Pos = Vector3.new(-172, 481, -570)},
        {Name = "粉丝创作", Pos = Vector3.new(-155, 482, -570)},
        {Name = "游玩时长榜单", Pos = Vector3.new(-173, 481, -525)},
        {Name = "总理诸务", Pos = Vector3.new(-78, 488, -646)},
        {Name = "德业芳流", Pos = Vector3.new(-106, 489.5, -647.5)},
        {Name = "核弹基地", Pos = Vector3.new(-244, 484, -491)},
    }},
    {Name = "娱乐区", Places = {
        {Name = "宠物商店", Pos = Vector3.new(-392, 483, -809)},
        {Name = "每日积分", Pos = Vector3.new(-417, 483, -835)},
        {Name = "咖啡店", Pos = Vector3.new(-421, 484, -810)},
        {Name = "滑滑梯", Pos = Vector3.new(-514, 631, -771)},
        {Name = "积分抽奖", Pos = Vector3.new(-423.8, 483.2, -841.2)},
    }},
    {Name = "跑酷区", Places = {
        {Name = "长途跋涉", Pos = Vector3.new(-448, 481, -666)},
        {Name = "简单跑酷", Pos = Vector3.new(-451, 484, -633)},
        {Name = "困难跑酷", Pos = Vector3.new(-439, 484, -600)},
        {Name = "极限跑酷", Pos = Vector3.new(-395, 485, -560)},
        {Name = "玻璃桥", Pos = Vector3.new(-330, 485, -548)},
    }},
    {Name = "游戏区", Places = {
        {Name = "扳手腕", Pos = Vector3.new(-244, 484, -830)},
        {Name = "石头剪刀布", Pos = Vector3.new(-211, 484, -806)},
        {Name = "AI问答赛", Pos = Vector3.new(-178, 485, -784)},
        {Name = "脉冲锁定桌", Pos = Vector3.new(-164, 484, -752)},
        {Name = "薯片炸弹", Pos = Vector3.new(-162, 488, -766)},
        {Name = "猜猜谁扇的", Pos = Vector3.new(-112, 486, -774)},
        {Name = "巴掌读心", Pos = Vector3.new(-203, 486, -841)},
        {Name = "剑斗竞技场(混斗)", Pos = Vector3.new(-241, 484, -847)},
        {Name = "剑斗竞技场(独斗)", Pos = Vector3.new(-145, 483, -734)},
        {Name = "管理员小游戏", Pos = Vector3.new(-179, 487, -817)},
    }}
}

local teleportGroupDefs = {
    {Key = "Show", Name = "展示区"},
    {Key = "Entertainment", Name = "娱乐区"},
    {Key = "Obby", Name = "跑酷区"},
    {Key = "Minigame", Name = "游戏区"},
}

local function BuildTeleportGroups(cfg)
    local groups = {}
    local used = {}
    for _, def in ipairs(teleportGroupDefs) do
        local list = cfg[def.Key]
        if type(list) == "table" then
            used[def.Key] = true
            local places = {}
            for _, item in ipairs(list) do
                if type(item) == "table" and item.Name ~= nil and item.Position ~= nil then
                    table.insert(places, { Name = tostring(item.Name), Pos = item.Position })
                end
            end
            if #places > 0 then
                table.insert(groups, { Name = def.Name, Places = places })
            end
        end
    end
    local extraKeys = {}
    for k, v in pairs(cfg) do
        if not used[k] and type(v) == "table" then table.insert(extraKeys, k) end
    end
    table.sort(extraKeys, function(a, b) return tostring(a) < tostring(b) end)
    for _, k in ipairs(extraKeys) do
        local places = {}
        for _, item in ipairs(cfg[k]) do
            if type(item) == "table" and item.Name ~= nil and item.Position ~= nil then
                table.insert(places, { Name = tostring(item.Name), Pos = item.Position })
            end
        end
        if #places > 0 then
            table.insert(groups, { Name = tostring(k), Places = places })
        end
    end
    return groups
end

local teleportData = nil
pcall(function()
    local rs = game:GetService("ReplicatedStorage")
    local mod = rs:FindFirstChild("TeleportConfig") or rs:WaitForChild("TeleportConfig", 5)
    if mod and mod:IsA("ModuleScript") then
        local ok, cfg = pcall(function() return require(mod) end)
        if ok and type(cfg) == "table" then
            local groups = BuildTeleportGroups(cfg)
            if #groups > 0 then teleportData = groups end
        end
    end
end)
if not teleportData then teleportData = teleportFallback end

for _, group in ipairs(teleportData) do
    TeleportTab:Section({ Title = group.Name })
    for _, place in ipairs(group.Places) do
        TeleportTab:Button({
            Title = "传送到 " .. place.Name,
            Callback = function()
                local char = player.Character
                if not char then return end
                local hrp = char:FindFirstChild("HumanoidRootPart")
                if not hrp then return end
                hrp.CFrame = CFrame.new(place.Pos + Vector3.new(0, 3, 0))
                WindUI:Notify({ Title = "传送完成", Content = "已传送到 " .. place.Name, Duration = 2 })
            end
        })
    end
end

local MinigameTab = Window:Tab({ Title = "小游戏", Icon = "gamepad-2" })

local adminBridgeESP = false
local adminBridgeConn = nil
local originalGlassProps = {}

local function restoreGlassProps(part)
    if not part or not part:IsA("BasePart") or not part.Parent then return end
    local props = originalGlassProps[part]
    if props then
        part.Color = props.Color
        part.Material = props.Material
        part.Transparency = props.Transparency
    else
        part.Transparency = 1
    end
end

local function colorAdminGlass(part)
    if not part or not part:IsA("BasePart") then return end
    
    if not originalGlassProps[part] then
        originalGlassProps[part] = {
            Color = part.Color,
            Material = part.Material,
            Transparency = part.Transparency
        }
    end
    
    if part.Transparency >= 0.9 or not part.CanCollide or not part.Parent then
        restoreGlassProps(part)
        return
    end
    
    local isFake = part:FindFirstChildOfClass("TouchTransmitter") ~= nil
    
    if isFake then
        part.Color = Color3.fromRGB(255, 0, 0)
    else
        part.Color = Color3.fromRGB(0, 255, 0)
    end
    
    part.Material = Enum.Material.Neon
    part.Transparency = 0.2
end

if getgenv then
    TrackCleanup(function()
        for part, _ in pairs(originalGlassProps) do
            pcall(function() restoreGlassProps(part) end)
        end
        originalGlassProps = {}
    end)
end

local armWrestlingEnabled = false
local armWrestlingConns = {}
local armWrestlingSkill = nil
local armWrestlingSent = false
local armWrestlingLastFire = 0

local function StopArmWrestling()
    armWrestlingEnabled = false
    for _, conn in ipairs(armWrestlingConns) do
        pcall(function() conn:Disconnect() end)
    end
    armWrestlingConns = {}
    armWrestlingSkill = nil
    armWrestlingSent = false
    armWrestlingLastFire = 0
end

TrackCleanup(StopArmWrestling)

MinigameTab:Toggle({
    Title = "自动掰手腕",
    Desc = "此功能较危险 请故意失误演戏",
    Default = false,
    Callback = function(state)
        StopArmWrestling()
        if not state then
            WindUI:Notify({ Title = "自动掰手腕", Content = "已关闭", Duration = 2 })
            return
        end

        armWrestlingEnabled = true
        if not IsRunActive() then
            armWrestlingEnabled = false
            return
        end

        task.spawn(function()
            local ReplicatedStorage = game:GetService("ReplicatedStorage")
            local ok, timing = pcall(function()
                return require(ReplicatedStorage:WaitForChild("TugOfWarSkillTiming"))
            end)
            if not ok or not timing or not armWrestlingEnabled or not IsRunActive() then
                armWrestlingEnabled = false
                if not ok then
                    WindUI:Notify({ Title = "自动掰手腕", Content = "缺少 TugOfWarSkillTiming", Duration = 3 })
                end
                return
            end

            local remote = ReplicatedStorage.DataRemotes.ArmWrestling
            local roundState = remote:WaitForChild("RoundState")
            local clickRequest = remote:WaitForChild("ClickRequest")

            local function getAngle(skill, time)
                return timing.Position(skill, time)
            end

            local function isHit(skill, time)
                return timing.Hit(skill, getAngle(skill, time))
            end

            local function refineHit(skill, lo, hi)
                if isHit(skill, lo) then return lo end
                for _ = 1, 18 do
                    local mid = (lo + hi) / 2
                    if isHit(skill, mid) then
                        hi = mid
                    else
                        lo = mid
                    end
                end
                return hi
            end

            local function scanHit(skill, now, horizon, step)
                local t = now
                while t < horizon do
                    if isHit(skill, t) then
                        local lo = t - step
                        if lo < now then lo = now end
                        return refineHit(skill, lo, t)
                    end
                    t += step
                end
                return nil
            end

            local function findNextHit(skill, now)
                local horizon = now + 0.3
                local hit = scanHit(skill, now, horizon, 0.003)
                if hit then return hit end
                return scanHit(skill, now, horizon, 0.0004)
            end

            if not armWrestlingEnabled or not IsRunActive() then return end

            table.insert(armWrestlingConns, roundState.OnClientEvent:Connect(function(data)
                if not armWrestlingEnabled or not IsRunActive() then return end
                if type(data) ~= "table" then return end

                if type(data.skillCheck) == "table" and type(data.skillCheck.Id) == "number" then
                    if armWrestlingSkill and armWrestlingSkill.Id ~= data.skillCheck.Id then
                        armWrestlingSent = false
                    end
                    armWrestlingSkill = data.skillCheck
                else
                    armWrestlingSkill = nil
                    armWrestlingSent = false
                end
            end))

            table.insert(armWrestlingConns, RunService.PreRender:Connect(function()
                if not armWrestlingEnabled or not IsRunActive() then return end
                local skill = armWrestlingSkill
                if not skill then return end
                if armWrestlingSent and (os.clock() - armWrestlingLastFire) > 1.2 then
                    armWrestlingSent = false
                end
                if armWrestlingSent then return end

                local now = Workspace:GetServerTimeNow()
                if now < skill.Start then return end

                if isHit(skill, now) then
                    armWrestlingSent = true
                    armWrestlingLastFire = os.clock()
                    clickRequest:FireServer(skill.Id, now, getAngle(skill, now))
                    return
                end

                local hitTime = findNextHit(skill, now)
                if hitTime then
                    local delay = hitTime - now
                    if delay <= 0.08 then
                        local submitTime = hitTime
                        local angle = getAngle(skill, submitTime)
                        armWrestlingSent = true
                        armWrestlingLastFire = os.clock()
                        clickRequest:FireServer(skill.Id, submitTime, angle)
                    end
                end
            end))

            WindUI:Notify({ Title = "自动掰手腕", Content = "已开启", Duration = 2 })
        end)
    end
})

MinigameTab:Toggle({
    Title = "管理员桥上色",
    Default = false,
    Callback = function(state)
        adminBridgeESP = state
        
        if state then
            if adminBridgeConn then adminBridgeConn:Disconnect() end
            
            adminBridgeConn = TrackConn(RunService.Heartbeat:Connect(function()
                if not adminBridgeESP then return end
                pcall(function()
                    local bridge = Workspace:FindFirstChild("GlassBridge")
                    if not bridge then return end
                    
                    for _, v in ipairs(bridge:GetDescendants()) do
                        if v:IsA("BasePart") and v.Name == "Part" then
                            colorAdminGlass(v)
                        end
                    end
                end)
            end))
            WindUI:Notify({ Title = "管理员桥", Content = "已开启", Duration = 3 })
        else
            if adminBridgeConn then
                adminBridgeConn:Disconnect()
                adminBridgeConn = nil
            end
            for part, _ in pairs(originalGlassProps) do
                restoreGlassProps(part)
            end
            originalGlassProps = {}
            WindUI:Notify({ Title = "管理员桥", Content = "已关闭", Duration = 2 })
        end
    end
})

local SettingsTab = Window:Tab({ Title = "设置", Icon = "settings" })

SettingsTab:Slider({
    Title = "悬浮球大小",
    Icon = "circle",
    Value = { Min = 24, Max = 80, Default = currentBallSize },
    Step = 1,
    Callback = function(v)
        currentBallSize = v
        ball.Size = UDim2.fromOffset(v, v)
        UpdatePulsePosition()
    end,
})

SettingsTab:Dropdown({
    Title = "悬浮球形状",
    Icon = "square",
    Values = { "圆形", "圆角方形", "方形" },
    Value = "圆形",
    Callback = function(v)
        local c
        if v == "圆形" then c = UDim.new(1, 0)
        elseif v == "圆角方形" then c = UDim.new(0, 10)
        else c = UDim.new(0, 0) end
        ballCorner.CornerRadius = c
        pulseCorner.CornerRadius = c
    end,
})

local uiNoticeReady = false

SettingsTab:Button({
    Title = "恢复默认设置",
    Icon = "rotate-ccw", Variant = "Secondary",
    Callback = function()
        WindUI.Themes["AnimeGlass"] = BuildTheme("#ff6ec7", "#7873f5", "#ff6ec7")
        WindUI:SetTheme("AnimeGlass")

        currentBallSize = 38
        ball.Size = UDim2.fromOffset(38, 38)
        ballCorner.CornerRadius = UDim.new(1, 0)
        pulseCorner.CornerRadius = UDim.new(1, 0)
        UpdatePulsePosition()

        strokeGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromHex("#ff6ec7")),
            ColorSequenceKeypoint.new(0.5, Color3.fromHex("#7873f5")),
            ColorSequenceKeypoint.new(1, Color3.fromHex("#ff6ec7")),
        })

        pcall(function() WindUI:ToggleAcrylic(true) end)
        pcall(function() Window:SetUIScale(1) end)
        pcall(function() Window:ToggleTransparency(true) end)

        WindUI:Notify({ Title = "🔄 重置", Content = "已恢复默认设置", Duration = 3 })
    end,
})

Window:SelectTab(1)

task.spawn(function()
    task.wait(0.5)
    if not IsRunActive() then return end
    uiNoticeReady = true
end)

task.spawn(function()
    task.wait(0.02)
    if not IsRunActive() then return end
    local main = nil
    pcall(function()
        if Window and Window.UIElements then main = Window.UIElements.Main end
    end)
    if not main or main.Visible then return end
    local target = nil
    pcall(function() target = Window.Position end)
    if not target then return end
    local xs = target.X.Scale
    local xo = target.X.Offset
    local ys = target.Y.Scale
    local yo = target.Y.Offset
    local dist = 34
    pcall(function() main.Position = UDim2.new(xs, xo, ys, yo + dist) end)
    local t0 = os.clock()
    local dur = 0.42
    while os.clock() - t0 < dur do
        if not IsRunActive() then break end
        local t = (os.clock() - t0) / dur
        if t > 1 then t = 1 end
        local ease = 1 - (1 - t) * (1 - t) * (1 - t)
        pcall(function() main.Position = UDim2.new(xs, xo, ys, yo + dist * (1 - ease)) end)
        task.wait(0.012)
    end
    pcall(function() main.Position = UDim2.new(xs, xo, ys, yo) end)
end)

task.spawn(function()
    task.wait(2)
    if not IsRunActive() then return end
    local hiddenContainer = gethui and gethui() or game:GetService("CoreGui")
    local function ProcessContainer(container, moveToHidden)
        if not container then return end
        if not IsRunActive() then return end
        for _, gui in ipairs(container:GetChildren()) do
            if not IsRunActive() then return end
            if gui:IsA("ScreenGui") then
                local name = gui.Name or ""
                if string.find(name, "WindUI") or string.find(name, "Anime") then
                    if moveToHidden then
                        pcall(function() gui.Parent = hiddenContainer end)
                    end
                    gui.Name = RandomName()
                    MarkUI(gui)
                end
            end
        end
    end
    ProcessContainer(hiddenContainer, false)
    local pGui = player:FindFirstChild("PlayerGui")
    if pGui then ProcessContainer(pGui, true) end
    local coreGui = game:GetService("CoreGui")
    if coreGui and coreGui ~= hiddenContainer then
    ProcessContainer(coreGui, true)
    end
end)

local alertMuted = false
local detectedTargets = {}
local tagLabels = {}

local tagGui = nil
pcall(function()
    tagGui = Instance.new("ScreenGui")
    tagGui.Name = RandomName()
    tagGui.ResetOnSpawn = false
    tagGui.IgnoreGuiInset = true
    tagGui.DisplayOrder = 2147483000
    tagGui.Parent = game:GetService("CoreGui")
end)
if tagGui then MarkUI(tagGui) end

local function GetTagTextColor(role)
    if role == "创作者" then return Color3.fromRGB(255, 221, 70) end
    if role == "开发者" then return Color3.fromRGB(255, 92, 244) end
    return Color3.fromRGB(255, 90, 90)
end

local CAFE_KEY = "__cafe__"
local CAFE_KEY2 = "__cafe_line2__"
local CAFE_TITLE = "__cafe_title__"
local caffeState = { slots = nil, showPart = nil }

local function ScanCafe()
    local cafe = nil
    local showPart = nil
    local slots = { "", "" }
    local isEmpty = function(t)
        return t == "" or t == "None" or t == "nil" or t == "无" or t == "空闲" or t == "空位" or t == "等待中" or t == "招聘中"
    end
    local valid = function(t)
        if isEmpty(t) then return false end
        if string.find(t, "暂无") or string.find(t, "空位") or string.find(t, "空闲") or string.find(t, "等待") or string.find(t, "招聘") or string.find(t, "None") then return false end
        return true
    end
    pcall(function()
        local area = Workspace:FindFirstChild("EntertainmentArea")
        cafe = area and area:FindFirstChild("Small Cafe")
    end)
    if not cafe then return slots, nil end
    pcall(function()
        showPart = cafe:FindFirstChild("ShowPart")
    end)
    pcall(function()
        if not showPart then return end
        local front = showPart:FindFirstChild("BaristaDisplay")
        local back = showPart:FindFirstChild("BaristaDisplayBack")
        local bars = {}
        if front then table.insert(bars, front) end
        if back and #bars == 0 then table.insert(bars, back) end
        for _, bar in ipairs(bars) do
            for _, card in ipairs(bar:GetChildren()) do
                local cn = card.Name or ""
                local slot = 0
                if cn == "Card" then slot = 1
                elseif cn == "Card2" then slot = 2 end
                if slot ~= 0 then
                for _, lbl in ipairs(card:GetChildren()) do
                    local ln = lbl.Name or ""
                    if string.find(ln, "kerName") then
                        local ok, txt = pcall(function() return lbl.Text end)
                        if ok and txt then
                            local t = tostring(txt)
                            local trimmed = string.match(t, "^%s*(.-)%s*$") or t
                            if valid(trimmed) then
                                slots[slot] = trimmed
                            end
                        end
                    end
                end
                end
            end
        end
    end)
    return slots, showPart
end

local function EnsureTagLabel(uid, role, big)
    if not tagGui then return nil end
    local entry = tagLabels[uid]
    if not entry then
        local lbl = nil
        local fontSize = 15
        local boxW = 280
        local boxH = 24
        if big then
            fontSize = 18
            boxW = 360
            boxH = 30
        end
        pcall(function()
            lbl = Instance.new("TextLabel")
            lbl.Name = "T" .. tostring(math.random(100000, 999999))
            lbl.Size = UDim2.new(0, boxW, 0, boxH)
            lbl.BackgroundTransparency = 1
            lbl.TextColor3 = GetTagTextColor(role)
            lbl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
            lbl.TextStrokeTransparency = 0
            lbl.TextSize = fontSize
            lbl.Font = Enum.Font.GothamBold
            lbl.TextXAlignment = Enum.TextXAlignment.Center
            lbl.TextYAlignment = Enum.TextYAlignment.Center
            lbl.TextWrapped = false
            lbl.Visible = false
            lbl.Parent = tagGui
        end)
        if not lbl then return nil end
        entry = { label = lbl, text = "", visible = false }
        tagLabels[uid] = entry
    end
    return entry
end

local function ProjectTagPoint(cam, pos)
    local r1, r2, r3 = nil, nil, nil
    pcall(function()
        r1, r2, r3 = cam:WorldToScreenPoint(pos)
    end)
    if r1 == nil then
        pcall(function()
            r1, r2, r3 = cam:WorldToViewportPoint(pos)
        end)
    end
    if r1 == nil then return nil end
    local x, y, depth = nil, nil, nil
    if typeof(r1) == "number" then
        x = r1
        if typeof(r2) == "number" then y = r2 end
        if typeof(r3) == "number" then depth = r3 end
    else
        pcall(function()
            if r1.X ~= nil then
                x = r1.X
                y = r1.Y
                depth = r1.Z
            else
                x = r1[1]
                y = r1[2]
                depth = r1[3]
            end
            if depth == nil and typeof(r2) == "number" then depth = r2 end
        end)
    end
    if typeof(x) ~= "number" or typeof(y) ~= "number" then return nil end
    local vp = nil
    pcall(function() vp = cam.ViewportSize end)
    if vp and typeof(vp.X) == "number" and typeof(vp.Y) == "number" then
        if math.abs(x) <= 1.5 and math.abs(y) <= 1.5 then
            if x < 0 or y < 0 then
                x = (x * 0.5 + 0.5) * vp.X
                y = (0.5 - y * 0.5) * vp.Y
            else
                x = x * vp.X
                y = y * vp.Y
            end
        end
    end
    return x, y, depth, vp
end

local function NotifyIdentityAlert(hits)
    local info = {
        Title = "⚠️ 身份检测提醒",
        Text = "检测到 " .. table.concat(hits, "、") .. " 在此服务器，请低调使用",
        Duration = 6,
        Buttons = {
            {
                Text = "不再提醒",
                Callback = function()
                    alertMuted = true
                    notifiedUids = {}
                end
            }
        }
    }
    local sent = false
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", info)
        sent = true
    end)
    if not sent then
        pcall(function()
            WindUI:Notify({
                Title = "⚠️ 身份检测提醒",
                Content = "检测到 " .. table.concat(hits, "、") .. " 在此服务器，请低调使用",
                Duration = 6,
                Buttons = {
                    {
                        Title = "不再提醒",
                        Callback = function()
                            alertMuted = true
                            notifiedUids = {}
                        end
                    }
                }
            })
        end)
    end
end

TrackConn(RunService.RenderStepped:Connect(function()
    if not tagGui or not tagGui.Parent then return end
    local cam = nil
    pcall(function() cam = Workspace.CurrentCamera end)
    if not cam then return end
    local active = {}
    for uid, info in pairs(detectedTargets) do
        local char = nil
        pcall(function() char = info.player and info.player.Character end)
        local hrp = nil
        pcall(function() hrp = char and char:FindFirstChild("HumanoidRootPart") end)
        if hrp then
            local headPos = nil
            pcall(function() headPos = hrp.Position + Vector3.new(0, 4.6, 0) end)
            if headPos then
                local x, y, depth, vp = ProjectTagPoint(cam, headPos)
                local onScreen = x ~= nil and y ~= nil
                if onScreen and depth ~= nil and depth < 0 then onScreen = false end
                if onScreen and vp then
                    if x < -120 or x > vp.X + 120 or y < -40 or y > vp.Y + 40 then onScreen = false end
                end
                if onScreen then
                    local entry = EnsureTagLabel(uid, info.role, false)
                    if entry then
                        local desired = info.name .. "[" .. info.role .. "]"
                        if entry.text ~= desired then
                            entry.text = desired
                            pcall(function() entry.label.Text = desired end)
                            pcall(function() entry.label.TextColor3 = GetTagTextColor(info.role) end)
                        end
                        if not entry.visible then
                            entry.visible = true
                            pcall(function() entry.label.Visible = true end)
                        end
                        pcall(function() entry.label.Position = UDim2.new(0, x - 140, 0, y - 30) end)
                        active[uid] = true
                    end
                end
            end
        end
    end
    if caffeState and caffeState.showPart then
        local cafePos = nil
        pcall(function() cafePos = caffeState.showPart.Position + Vector3.new(0, 5, 0) end)
        if cafePos then
            local x, y, depth, vp = ProjectTagPoint(cam, cafePos)
            local onScreen = x ~= nil and y ~= nil
            if onScreen and depth ~= nil and depth < 0 then onScreen = false end
            if onScreen and vp then
                if x < -120 or x > vp.X + 120 or y < -40 or y > vp.Y + 40 then onScreen = false end
            end
            if onScreen then
                local slot1 = caffeState.slots and caffeState.slots[1] or ""
                local slot2 = caffeState.slots and caffeState.slots[2] or ""
                local lines = {
                    { key = CAFE_TITLE, text = "咖啡厅:", yoff = -98, color = Color3.fromRGB(255, 255, 255) },
                    { key = CAFE_KEY, text = "1号主理人 " .. (slot1 == "" and "[无人]" or slot1), yoff = -66, color = slot1 == "" and Color3.fromRGB(90, 255, 130) or Color3.fromRGB(255, 80, 80) },
                    { key = CAFE_KEY2, text = "2号主理人 " .. (slot2 == "" and "[无人]" or slot2), yoff = -34, color = slot2 == "" and Color3.fromRGB(90, 255, 130) or Color3.fromRGB(255, 80, 80) },
                }
                for _, ln in ipairs(lines) do
                    local entry = EnsureTagLabel(ln.key, "cafe", true)
                    if entry then
                        if entry.text ~= ln.text then
                            entry.text = ln.text
                            pcall(function() entry.label.Text = ln.text end)
                            pcall(function() entry.label.TextColor3 = ln.color end)
                        end
                        if not entry.visible then
                            entry.visible = true
                            pcall(function() entry.label.Visible = true end)
                        end
                        pcall(function() entry.label.Position = UDim2.new(0, x - 180, 0, y + ln.yoff) end)
                        active[ln.key] = true
                    end
                end
            end
        end
    end
    for uid, entry in pairs(tagLabels) do
        if not active[uid] and entry.visible then
            entry.visible = false
            pcall(function() entry.label.Visible = false end)
        end
    end
end))

task.spawn(function()
    local lastKey = ""
    local lastNotifyAt = 0
    local lastPlaceId = nil
    while Window and not Window.Destroyed and IsRunActive() do
        if getgenv and getgenv().AnimeWindow ~= Window then break end
        local placeId = nil
        pcall(function() placeId = game.JobId .. "|" .. tostring(game.PlaceId) end)
        if placeId ~= lastPlaceId then
            lastPlaceId = placeId
            alertMuted = false
            lastKey = ""
            lastNotifyAt = 0
            detectedTargets = {}
            notifiedUids = {}
        end
        local hits = {}
        local newTargets = {}
        pcall(function()
            local playersService = game:GetService("Players")
            local localId = nil
            pcall(function() localId = playersService.LocalPlayer.UserId end)
            local list = playersService:GetChildren()
            if list then
                for _, p in ipairs(list) do
                    local uid = nil
                    pcall(function() uid = p.UserId end)
                    if uid ~= nil and uid ~= localId then
                        local key = nil
                        local isSuper = false
                        pcall(function() key = p:GetAttribute("SelectedTitleKey") end)
                        pcall(function() isSuper = p:GetAttribute("HasSuperAdmin") == true end)
                        local role = nil
                        if key == "Creator" then
                            role = "创作者"
                        elseif key == "Developer" then
                            role = "开发者"
                        elseif key == "SuperAdmin" or isSuper then
                            role = "超级管理员"
                        end
                        if role then
                            local dname = nil
                            pcall(function() dname = p.DisplayName end)
                            if dname == nil or dname == "" then
                                pcall(function() dname = p.Name end)
                            end
                            local nm = tostring(dname or "?")
                            newTargets[uid] = { role = role, name = nm, player = p }
                            table.insert(hits, { uid = uid, text = role .. "「" .. nm .. "」" })
                        end
                    end
                end
            end
        end)
        detectedTargets = newTargets
        local cname, cshow = ScanCafe()
        caffeState = { slots = cname, showPart = cshow }
        if not alertMuted and #hits > 0 then
            local freshHits = {}
            for _, hit in ipairs(hits) do
                if not notifiedUids[hit.uid] then
                    notifiedUids[hit.uid] = true
                    table.insert(freshHits, hit.text)
                end
            end
            if #freshHits > 0 then
                table.sort(freshHits)
                NotifyIdentityAlert(freshHits)
            end
        end
        task.wait(0.5)
    end
end)

print("[grjz] " .. SCRIPT_VERSION .. " 执行成功")