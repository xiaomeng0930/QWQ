local MARK_KEY = "q7"
local MARK_VAL = "1"
local SCRIPT_VERSION = "1.2.9"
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

do
local BADGE_URL = "https://raw.githubusercontent.com/xiaomeng0930/QWQ/main/Roblox_Verified_Badge.png"
local BADGE_PATH = Folder .. "/verified_badge.png"

local function IsPng(data)
    return typeof(data) == "string" and #data > 100 and data:sub(1, 8) == string.char(137) .. "PNG\r\n" .. string.char(26) .. "\n"
end

local function DownloadBadge()
    local ok, data = pcall(function()
        if syn and syn.request then
            local res = syn.request({ Url = BADGE_URL, Method = "GET" })
            return res and res.Body
        elseif http_request then
            local res = http_request({ Url = BADGE_URL, Method = "GET" })
            return res and res.Body
        else
            return game:HttpGet(BADGE_URL)
        end
    end)
    if ok and IsPng(data) then
        if typeof(writefile) == "function" then pcall(writefile, BADGE_PATH, data) end
        return data
    end
    return nil
end

local function LoadVerifiedBadgeAsset()
    if typeof(readfile) == "function" and typeof(isfile) == "function" then
        if not isfile(BADGE_PATH) then
            DownloadBadge()
        else
            local ok, old = pcall(function() return readfile(BADGE_PATH) end)
            if not ok or not IsPng(old) then
                pcall(function()
                    if typeof(delfile) == "function" then delfile(BADGE_PATH) end
                end)
                DownloadBadge()
            end
        end
    else
        DownloadBadge()
    end
    if typeof(getcustomasset) == "function" then
        local ok, id = pcall(getcustomasset, BADGE_PATH)
        if ok and id ~= nil and tostring(id) ~= "" and tostring(id) ~= "nil" then return tostring(id) end
    end
    return nil
end

local function FindUserLabelPair()
    local mainGui = Window and Window.UIElements and Window.UIElements.Main
    if not mainGui then return nil, nil end
    local scanRoot = mainGui
    local anc = mainGui.Parent
    while anc do
        if anc:IsA("ScreenGui") then scanRoot = anc break end
        anc = anc.Parent
    end
    local disp, uname = nil, nil
    local ok, desc = pcall(function() return scanRoot:GetDescendants() end)
    if ok and desc then
        for _, d in ipairs(desc) do
            if d:IsA("TextLabel") then
                if not disp and d.Name == "DisplayName" then disp = d end
                if not uname and d.Name == "UserName" then uname = d end
            end
        end
        if not disp or not uname then
            for _, d in ipairs(desc) do
                if d:IsA("TextLabel") then
                    local txt = tostring(d.Text or "")
                    if not disp and txt == tostring(player.DisplayName) then disp = d end
                    if not uname and txt == tostring(player.Name) then uname = d end
                end
            end
        end
    end
    return disp, uname
end

local function FindCardFromLabel(lbl)
    local p = lbl and lbl.Parent
    for _ = 1, 8 do
        if not p then break end
        if p:IsA("TextButton") then return p end
        p = p.Parent
    end
    return lbl and lbl.Parent or nil
end

local function AddUserVerifiedBadge()
    local card, nameLabel = nil, nil
    for _ = 1, 80 do
        if not IsRunActive() then return end
        local disp = FindUserLabelPair()
        if disp then
            nameLabel = disp
            card = FindCardFromLabel(disp)
        end
        if card and nameLabel then break end
        task.wait(0.1)
    end
    if not card or not nameLabel then return end
    if card:FindFirstChild("VerifiedBadge") then return end
    local asset = LoadVerifiedBadgeAsset()
    if not asset then return end
    local function getTextWidth(lbl)
        local txt = tostring(lbl.Text or "")
        local raw = lbl:GetAttribute("GrjzRawText")
        if typeof(raw) == "string" and raw ~= "" then
            txt = raw
        else
            txt = txt:gsub("<[^>]->", "")
            txt = txt:gsub("&lt;", "<"):gsub("&gt;", ">"):gsub("&amp;", "&")
        end
        if lbl.TextFits == false and lbl.AbsoluteSize.X and lbl.AbsoluteSize.X > 1 then
            return lbl.AbsoluteSize.X
        end
        local measured = nil
        local okAsync, size = pcall(function()
            local params = Instance.new("GetTextBoundsParams")
            params.Text = txt
            params.Font = lbl.FontFace
            params.Size = lbl.TextSize
            params.Width = 10000
            return game:GetService("TextService"):GetTextBoundsAsync(params)
        end)
        if okAsync and size and typeof(size) == "Vector2" and size.X > 0 then
            measured = size.X
        end
        if not measured then
            local okBounds, bounds = pcall(function() return lbl.TextBounds end)
            if okBounds and bounds and typeof(bounds.X) == "number" and bounds.X > 1 then
                measured = bounds.X
            end
        end
        if not measured then
            local charCount = 0
            if utf8 and utf8.len then
                local okLen, len = pcall(utf8.len, txt)
                if okLen and len then charCount = len end
            end
            if charCount <= 0 then charCount = #txt end
            measured = charCount * (lbl.TextSize or 16) * 0.58
        end
        return measured
    end
    local badge = Instance.new("ImageLabel")
    badge.Name = "VerifiedBadge"
    badge.Size = UDim2.new(0, 17, 0, 17)
    badge.AnchorPoint = Vector2.new(0, 0.5)
    badge.BackgroundTransparency = 1
    badge.BorderSizePixel = 0
    badge.Image = asset
    badge.ImageTransparency = 0
    badge.ImageColor3 = Color3.fromRGB(255, 255, 255)
    badge.ScaleType = Enum.ScaleType.Fit
    badge.ZIndex = 21
    nameLabel.ClipsDescendants = false
    badge.Parent = nameLabel
    local function updateBadge()
        if not badge.Parent or not nameLabel.Parent then return end
        local textW = getTextWidth(nameLabel)
        badge.Position = UDim2.new(0, math.floor(textW + 0.5) + 5, 0.5, 0)
    end
    updateBadge()
    task.spawn(function()
        while IsRunActive() and Window and not Window.Destroyed and badge.Parent and nameLabel.Parent do
            updateBadge()
            task.wait(0.25)
        end
    end)
end

task.spawn(AddUserVerifiedBadge)
end

do
local function GetUiScale(obj)
    local scale = 1
    local p = obj
    while p do
        if p:IsA("UIScale") then
            scale = scale * (p.Scale or 1)
        end
        p = p.Parent
    end
    if scale <= 0 then scale = 1 end
    return scale
end

local function MeasureTextLocal(lbl, txt)
    local ok, size = pcall(function()
        local params = Instance.new("GetTextBoundsParams")
        params.Text = txt
        params.Font = lbl.FontFace
        params.Size = lbl.TextSize
        params.Width = 10000
        return game:GetService("TextService"):GetTextBoundsAsync(params)
    end)
    if ok and size and typeof(size) == "Vector2" and size.X > 0 then
        return size.X
    end
    local ok2, bounds = pcall(function() return lbl.TextBounds end)
    if ok2 and bounds and typeof(bounds.X) == "number" and bounds.X > 1 then
        return bounds.X / GetUiScale(lbl)
    end
    local n = #txt
    if utf8 and utf8.len then
        local okLen, len = pcall(utf8.len, txt)
        if okLen and len then n = len end
    end
    return n * (lbl.TextSize or 16) * 0.58
end

local function LerpColor(a, b, t)
    return Color3.new(a.R + (b.R - a.R) * t, a.G + (b.G - a.G) * t, a.B + (b.B - a.B) * t)
end

local goldStops = {
    {0.00, Color3.fromRGB(150, 92, 8)},
    {0.16, Color3.fromRGB(255, 198, 55)},
    {0.33, Color3.fromRGB(255, 246, 205)},
    {0.50, Color3.fromRGB(255, 205, 70)},
    {0.66, Color3.fromRGB(176, 112, 14)},
    {0.83, Color3.fromRGB(255, 225, 120)},
    {1.00, Color3.fromRGB(150, 92, 8)},
}

local function SampleGold(t)
    t = t % 1
    if t < 0 then t = t + 1 end
    for i = 1, #goldStops - 1 do
        local a = goldStops[i]
        local b = goldStops[i + 1]
        if t >= a[1] and t <= b[1] then
            local f = (t - a[1]) / math.max(0.0001, b[1] - a[1])
            return LerpColor(a[2], b[2], f)
        end
    end
    return goldStops[#goldStops][2]
end

local function ApplyFlowGradient(label, mode, speed)
    if not label then return end
    local oldGrad = label:FindFirstChild("GrjzFlowGradient")
    if oldGrad then oldGrad:Destroy() end
    local rawText = label:GetAttribute("GrjzRawText")
    if typeof(rawText) ~= "string" or rawText == "" then
        rawText = tostring(label.Text or "")
        if rawText ~= "" then pcall(function() label:SetAttribute("GrjzRawText", rawText) end) end
    end
    if rawText == "" then return end
    label.RichText = false
    label.Text = rawText
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.TextTransparency = 0
    local grad = Instance.new("UIGradient")
    grad.Name = "GrjzFlowGradient"
    grad.Rotation = 0
    grad.Parent = label
    local cachedRatio = 0.5
    local lastRatioElapsed = -1
    local segments = (mode == "gold") and 16 or 12
    local function ComputeRatio()
        if label.TextFits == false then return 1 end
        local absW = label.AbsoluteSize.X
        if not absW or absW <= 1 then return 0.5 end
        local localW = absW / GetUiScale(label)
        if localW <= 1 then return 0.5 end
        local textW = MeasureTextLocal(label, rawText)
        local r = textW / localW
        if r < 0.08 then r = 0.08 elseif r > 1 then r = 1 end
        return r
    end
    local function Render(elapsed)
        if elapsed - lastRatioElapsed > 0.4 then
            lastRatioElapsed = elapsed
            cachedRatio = ComputeRatio()
        end
        local r = cachedRatio
        local t = elapsed * speed
        local points = {}
        local goldBase = Color3.fromRGB(255, 196, 48)
        local goldGlow = Color3.fromRGB(255, 232, 128)
        local goldCore = Color3.fromRGB(255, 253, 232)
        local wavePos = -0.34 + ((elapsed * 0.38) % 1) * 1.68
        local function GetColor(f)
            if mode == "rainbow" then
                local hue = (f + t) % 1
                if hue < 0 then hue = hue + 1 end
                return Color3.fromHSV(hue, 0.72, 1)
            else
                local d = math.abs(f - wavePos)
                local glow = math.max(0, 1 - d / 0.30)
                local core = math.max(0, 1 - d / 0.12)
                local c = goldBase:Lerp(goldGlow, glow * glow)
                c = c:Lerp(goldCore, core * core * 0.95)
                return c
            end
        end
        if r >= 0.999 then r = 1 end
        local lastPos = 0
        points[#points + 1] = ColorSequenceKeypoint.new(0, GetColor(0))
        for i = 1, segments do
            local f = i / segments
            local pos = f * r
            if pos >= 0.9995 then pos = 1 end
            if pos > lastPos + 0.0001 then
                points[#points + 1] = ColorSequenceKeypoint.new(pos, GetColor(f))
                lastPos = pos
            end
        end
        if lastPos < 0.9995 then
            points[#points + 1] = ColorSequenceKeypoint.new(1, GetColor(1))
        end
        local okSeq, seq = pcall(ColorSequence.new, points)
        if okSeq and seq then
            grad.Color = seq
        end
    end
    pcall(Render, 0)
    task.spawn(function()
        local elapsed = 0
        while IsRunActive() and label.Parent and grad.Parent do
            local dt = RunService.RenderStepped:Wait()
            if typeof(dt) ~= "number" or dt <= 0 or dt > 0.5 then dt = 1 / 60 end
            elapsed = elapsed + dt
            pcall(Render, elapsed)
        end
    end)

end

local function ApplyUserCardNameEffects()
    local displayLabel, userNameLabel = nil, nil
    for _ = 1, 80 do
        if not IsRunActive() then return end
        local mainGui = Window and Window.UIElements and Window.UIElements.Main
        if mainGui then
            local scanRoot = mainGui
            local anc = mainGui.Parent
            while anc do
                if anc:IsA("ScreenGui") then scanRoot = anc break end
                anc = anc.Parent
            end
            local ok, desc = pcall(function() return scanRoot:GetDescendants() end)
            if ok and desc then
                for _, d in ipairs(desc) do
                    if d:IsA("TextLabel") then
                        if not displayLabel and d.Name == "DisplayName" then displayLabel = d end
                        if not userNameLabel and d.Name == "UserName" then userNameLabel = d end
                    end
                end
                if not displayLabel or not userNameLabel then
                    for _, d in ipairs(desc) do
                        if d:IsA("TextLabel") then
                            local txt = tostring(d.Text or "")
                            if not displayLabel and txt == tostring(player.DisplayName) then displayLabel = d end
                            if not userNameLabel and txt == tostring(player.Name) then userNameLabel = d end
                        end
                    end
                end
            end
        end
        if displayLabel and userNameLabel then break end
        task.wait(0.1)
    end
    if not displayLabel or not userNameLabel then return end
    ApplyFlowGradient(displayLabel, "rainbow", 0.20)
    ApplyFlowGradient(userNameLabel, "gold", 0.38)
end

task.spawn(ApplyUserCardNameEffects)
end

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

local joinServerText = ""
local joinServerRunning = false

local joinServerInput = MainTab:Input({
    Title = "加入服务器",
    Desc = "粘贴上面的服务器 ID 进入对应服务器",
    Placeholder = "输入要加入的服务器 ID",
    Callback = function(v) joinServerText = tostring(v or "") end
})

MainTab:Button({
    Title = "加入服务器",
    Callback = function()
        if joinServerRunning then
            WindUI:Notify({ Title = "加入服务器", Content = "正在传送中 请稍候", Duration = 2 })
            return
        end
        local serverId = joinServerText or ""
        local okv, v = pcall(function() return joinServerInput.Value end)
        if okv and type(v) == "string" then serverId = v end
        serverId = string.lower(tostring(serverId):match("^%s*(.-)%s*$"))
        if serverId == "" then
            WindUI:Notify({ Title = "加入服务器", Content = "先输入服务器 ID", Duration = 3 })
            return
        end
        if not string.match(serverId, "^%x%x%x%x%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%x%x%x%x%x%x%x%x$") then
            WindUI:Notify({ Title = "加入服务器", Content = "服务器 ID 格式不对", Duration = 3 })
            return
        end
        if serverId == string.lower(tostring(game.JobId)) then
            WindUI:Notify({ Title = "加入服务器", Content = "你已经在这个服务器里了", Duration = 3 })
            return
        end
        joinServerRunning = true
        task.spawn(function()
            local ok, err = pcall(function()
                local teleportService = game:GetService("TeleportService")
                teleportService:TeleportToPlaceInstance(game.PlaceId, serverId, player)
            end)
            joinServerRunning = false
            if ok then
                WindUI:Notify({ Title = "加入服务器", Content = "正在前往该服务器…", Duration = 3 })
            else
                WindUI:Notify({ Title = "加入服务器", Content = "加入失败：" .. tostring(err):sub(1, 80), Duration = 4 })
            end
        end)
    end
})

task.spawn(function()
    local jobFrame = nil
    for _ = 1, 100 do
        if not IsRunActive() then return end
        jobFrame = lblJobId.ElementFrame or (lblJobId.ParagraphFrame and lblJobId.ParagraphFrame.UIElements and lblJobId.ParagraphFrame.UIElements.Main)
        if jobFrame then break end
        task.wait(0.1)
    end
    if not jobFrame or not IsRunActive() then return end
    local lastCopy = 0
    local function CopyJobId()
        if os.clock() - lastCopy < 0.35 then return end
        lastCopy = os.clock()
        local jobId = tostring(game.JobId or "")
        if jobId == "" then return end
        local copied = false
        for _, fn in ipairs({ setclipboard, toclipboard, setrbxclipboard }) do
            if type(fn) == "function" then
                local ok = pcall(fn, jobId)
                if ok then copied = true break end
            end
        end
        if copied then
            WindUI:Notify({ Title = "已复制", Content = "服务器 ID 已复制到剪贴板", Duration = 2 })
        else
            WindUI:Notify({ Title = "复制失败", Content = "当前执行器不支持剪贴板", Duration = 3 })
        end
    end
    local targets = { jobFrame }
    for _, obj in ipairs(jobFrame:GetDescendants()) do
        if obj:IsA("GuiObject") then table.insert(targets, obj) end
    end
    for _, obj in ipairs(targets) do
        pcall(function() obj.Active = true end)
        TrackConn(obj.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                CopyJobId()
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

local GiftTab = Window:Tab({ Title = "积分礼盒箱", Icon = "gift" })

GiftTab:Paragraph({
    Title = "作用说明",
    Desc = "比原版更省事：自动连续赠送 + 免税，每次 5 积分，一直送到送满为止。",
})

GiftTab:Section({ Title = "自动赠送" })

local giftUsernameText = ""
local giftTotalText = ""
local giftRunning = false
local giftLoopActive = false
local giftLastStart = -1
local giftToken = 0
local giftDone = 0
local giftNeed = 0
local giftPending = {}
local giftLoose = {}
local giftLastEvent = ""
local giftAction = nil
local giftResult = nil
local giftHttp = nil

local giftStatus = GiftTab:Paragraph({ Title = "赠送状态", Desc = "空闲" })

local function GiftSetStatus(text)
    pcall(function()
        if giftStatus and giftStatus.SetDesc then giftStatus:SetDesc(tostring(text)) end
    end)
end

local giftAvatar = nil
local giftAvatarUserId = nil
local giftAvatarSeq = 0
local giftTypingText = ""
local giftTypingActive = false
local giftAvatarCycleToken = 0
local giftAvatarCandidates = {}
local giftSearchCache = {}
local GIFT_AVATAR_PLACEHOLDER = "rbxasset://textures/ui/LuaApp/graphic/player.png"

local giftNameInput = GiftTab:Input({
    Title = "对方用户名",
    Desc = "对方 Roblox 用户名",
    Placeholder = "Username",
    Callback = function(v)
        giftUsernameText = tostring(v or "")
    end
})

local function GiftGetNameFrame()
    local main = nil
    pcall(function()
        main = giftNameInput.ElementFrame
        if not main and giftNameInput.InputFrame and giftNameInput.InputFrame.UIElements then
            main = giftNameInput.InputFrame.UIElements.Main
        end
    end)
    return main
end

local function GiftEnsureAvatarUI()
    if giftAvatar and giftAvatar.Parent then return giftAvatar end
    local main = GiftGetNameFrame()
    if not main then return nil end
    local img = Instance.new("ImageLabel")
    img.Name = "GiftAvatar"
    img.Size = UDim2.fromOffset(30, 30)
    img.AnchorPoint = Vector2.new(0, 0.5)
    img.Position = UDim2.new(1, -188, 0.5, 0)
    img.BackgroundColor3 = Color3.fromHex("#0f0f1a")
    img.BackgroundTransparency = 0.15
    img.BorderSizePixel = 0
    img.ScaleType = Enum.ScaleType.Fit
    img.Image = GIFT_AVATAR_PLACEHOLDER
    img.ImageColor3 = Color3.new(1, 1, 1)
    img.ImageTransparency = 0
    img.ZIndex = 5
    img.Active = false
    local ok, err = pcall(function() img.Parent = main end)
    if not ok or not img.Parent then return nil end
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = img
    local stroke = Instance.new("UIStroke")
    stroke.Thickness = 1.2
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Color = Color3.fromHex("#ffffff")
    stroke.Transparency = 0.35
    stroke.Parent = img
    giftAvatar = img
    return img
end

local function GiftShowAvatar(asset, crop)
    local img = GiftEnsureAvatarUI()
    if not img or type(asset) ~= "string" or asset == "" then return end
    pcall(function()
        img.ScaleType = crop and Enum.ScaleType.Crop or Enum.ScaleType.Fit
        img.Image = asset
        img.ImageTransparency = 0
    end)
end

local function GiftResetAvatar()
    giftAvatarUserId = nil
    GiftShowAvatar(GIFT_AVATAR_PLACEHOLDER, false)
end

local function GiftAvatarUri(userId)
    return "rbxthumb://type=AvatarHeadShot&id=" .. tostring(userId) .. "&w=150&h=150"
end

local function GiftSetAvatarByUserId(userId)
    userId = tonumber(userId)
    if not userId or userId <= 0 then return end
    if giftAvatarUserId == userId then
        GiftEnsureAvatarUI()
        return
    end
    giftAvatarUserId = userId
    giftAvatarSeq += 1
    GiftShowAvatar(GiftAvatarUri(userId), true)
end

local function GiftUrlEncode(text)
    local hs = giftHttp or game:GetService("HttpService")
    local ok, encoded = pcall(function() return hs:UrlEncode(text) end)
    if ok and type(encoded) == "string" then return encoded end
    return (tostring(text):gsub("[^%w_%-%.~]", function(c)
        return string.format("%%%02X", string.byte(c))
    end))
end

local function GiftSearchUsers(keyword)
    local key = string.lower(keyword)
    if giftSearchCache[key] then return giftSearchCache[key] end
    local hs = giftHttp or game:GetService("HttpService")
    local url = "https://users.roblox.com/v1/users/search?keyword=" .. GiftUrlEncode(keyword) .. "&limit=10"
    local ok, body = pcall(function() return game:HttpGet(url) end)
    if not ok or type(body) ~= "string" or body == "" then return nil end
    local ok2, decoded = pcall(function() return hs:JSONDecode(body) end)
    if not ok2 or type(decoded) ~= "table" or type(decoded.data) ~= "table" then return nil end
    local prefix = string.lower(keyword)
    local list = {}
    for _, item in ipairs(decoded.data) do
        if type(item) == "table" then
            local name = item.name or item.Name
            local id = tonumber(item.id or item.Id)
            if type(name) == "string" and id and string.sub(string.lower(name), 1, #prefix) == prefix then
                table.insert(list, { Id = id, Name = name, DisplayName = item.displayName or item.DisplayName or name })
            end
        end
    end
    giftSearchCache[key] = list
    return list
end

local function GiftOnTypingChanged(text)
    text = tostring(text or ""):match("^%s*(.-)%s*$")
    if text == giftTypingText then return end
    giftTypingText = text
    giftTypingActive = true
    giftAvatarCycleToken += 1
    local token = giftAvatarCycleToken
    giftAvatarCandidates = {}
    giftAvatarUserId = nil
    giftAvatarSeq += 1
    if text == "" then
        GiftResetAvatar()
        return
    end
    GiftShowAvatar(GIFT_AVATAR_PLACEHOLDER, false)
    task.spawn(function()
        task.wait(0.18)
        if token ~= giftAvatarCycleToken or not giftTypingActive then return end
        local candidates = GiftSearchUsers(text)
        if token ~= giftAvatarCycleToken then return end
        if candidates == nil then return end
        local lower = string.lower(text)
        local exact = nil
        for _, u in ipairs(candidates) do
            if string.lower(u.Name) == lower then exact = u break end
        end
        if exact then
            giftAvatarCandidates = candidates
            GiftSetAvatarByUserId(exact.Id)
            return
        end
        if #candidates == 0 then
            GiftResetAvatar()
            return
        end
        giftAvatarCandidates = candidates
        local idx = 1
        GiftSetAvatarByUserId(candidates[1].Id)
        if #candidates > 1 then
            task.spawn(function()
                while token == giftAvatarCycleToken and giftTypingActive do
                    task.wait(0.55)
                    if token ~= giftAvatarCycleToken or not giftTypingActive then break end
                    if #giftAvatarCandidates == 0 then break end
                    idx = idx % #giftAvatarCandidates + 1
                    local u = giftAvatarCandidates[idx]
                    if u then GiftSetAvatarByUserId(u.Id) end
                end
            end)
        end
    end)
end

local function GiftTypingSettled()
    giftTypingActive = false
    giftAvatarCycleToken += 1
    local token = giftAvatarCycleToken
    local name = giftTypingText
    if name == "" then return end
    task.spawn(function()
        local ok, uid = pcall(function() return Players:GetUserIdFromNameAsync(name) end)
        if not ok or not uid then return end
        if token ~= giftAvatarCycleToken then return end
        GiftSetAvatarByUserId(uid)
    end)
end

GiftEnsureAvatarUI()

task.spawn(function()
    local box = nil
    for _ = 1, 80 do
        if not IsRunActive() then return end
        local main = GiftGetNameFrame()
        if main then
            local ok, found = pcall(function() return main:FindFirstChildWhichIsA("TextBox", true) end)
            if ok then box = found end
        end
        if box then break end
        task.wait(0.05)
    end
    if not box or not IsRunActive() then return end
    TrackConn(box:GetPropertyChangedSignal("Text"):Connect(function()
        GiftOnTypingChanged(box.Text)
    end))
    TrackConn(box.FocusLost:Connect(function()
        GiftTypingSettled()
    end))
end)

do
local giftFriendPickerOpen = false
local giftFriendPickerGui = nil
local giftFriendRefreshToken = 0

TrackCleanup(function()
    giftFriendRefreshToken += 1
    giftFriendPickerOpen = false
    if giftFriendPickerGui then
        pcall(function() giftFriendPickerGui:Destroy() end)
        giftFriendPickerGui = nil
    end
end)

local function GiftPickFriend(friend)
    if type(friend) ~= "table" or type(friend.Username) ~= "string" or friend.Username == "" then return end
    giftTypingActive = false
    giftTypingText = friend.Username
    giftAvatarCycleToken += 1
    giftAvatarCandidates = {}
    giftAvatarUserId = nil
    giftUsernameText = friend.Username
    pcall(function() giftNameInput:Set(friend.Username) end)
    if friend.Id then GiftSetAvatarByUserId(friend.Id) end
    WindUI:Notify({ Title = "积分礼盒箱", Content = "已选择好友：" .. friend.Username, Duration = 2 })
end

local function GiftLoadFriendBases()
    local list = {}
    local ok, pages = pcall(function() return Players:GetFriendsAsync(player.UserId) end)
    if not ok or not pages then return nil end
    local guard = 0
    while pages and guard < 20 do
        guard += 1
        local okPage, items = pcall(function() return pages:GetCurrentPage() end)
        if not okPage or type(items) ~= "table" then break end
        for _, f in ipairs(items) do
            if type(f) == "table" and f.Id and f.Username then
                local uid = tonumber(f.Id)
                if uid then
                    list[#list + 1] = {
                        Id = uid,
                        Username = tostring(f.Username),
                        DisplayName = tostring(f.DisplayName or f.Username),
                        RawOnline = f.IsOnline == true,
                        Online = false,
                        InServer = false,
                    }
                end
            end
        end
        local okFin, finished = pcall(function() return pages:IsFinished() end)
        if okFin and finished then break end
        local okNext = pcall(function() pages:AdvanceToNextPageAsync() end)
        if not okNext then break end
    end
    return list
end

local function GiftSortFriends(list)
    table.sort(list, function(a, b)
        if a.InServer ~= b.InServer then return a.InServer end
        if a.Online ~= b.Online then return a.Online end
        local an = string.lower(a.DisplayName .. " " .. a.Username)
        local bn = string.lower(b.DisplayName .. " " .. b.Username)
        if an == bn then return a.Id < b.Id end
        return an < bn
    end)
end

local function GiftRefreshOnlineStatus(list)
    local onlineMap = {}
    local okOnline, onlineList = pcall(function() return player:GetFriendsOnlineAsync(200) end)
    local onlineOk = okOnline and type(onlineList) == "table"
    if onlineOk then
        for _, o in ipairs(onlineList) do
            if type(o) == "table" then
                local uid = tonumber(o.VisitorId or o.UserId or o.Id)
                if uid then onlineMap[uid] = true end
            end
        end
    end
    local inServer = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player and p.UserId then inServer[p.UserId] = true end
    end
    for _, f in ipairs(list) do
        f.InServer = inServer[f.Id] == true
        if onlineOk then
            f.Online = f.InServer or onlineMap[f.Id] == true or f.RawOnline
        else
            f.Online = f.Online or f.InServer or f.RawOnline
        end
    end
    GiftSortFriends(list)
    return onlineOk
end

local function GiftCloseFriendPicker()
    giftFriendRefreshToken += 1
    giftFriendPickerOpen = false
    if giftFriendPickerGui then
        pcall(function() giftFriendPickerGui:Destroy() end)
        giftFriendPickerGui = nil
    end
end

local function GiftOpenFriendPicker()
    if giftFriendPickerOpen then return end
    giftFriendPickerOpen = true
    local parent = nil
    pcall(function() if gethui then parent = gethui() end end)
    if not parent then pcall(function() parent = game:GetService("CoreGui") end) end
    if not parent then parent = player:FindFirstChild("PlayerGui") or player:WaitForChild("PlayerGui") end
    local ok, err = pcall(function()
        local gui = Instance.new("ScreenGui")
        gui.Name = "GrjzGiftFriends"
        gui.ResetOnSpawn = false
        gui.IgnoreGuiInset = true
        gui.DisplayOrder = 2147483647
        gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        gui.Parent = parent
        giftFriendPickerGui = gui

        local overlay = Instance.new("Frame")
        overlay.Size = UDim2.fromScale(1, 1)
        overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        overlay.BackgroundTransparency = 0.48
        overlay.BorderSizePixel = 0
        overlay.Active = true
        overlay.Parent = gui

        local card = Instance.new("Frame")
        card.Size = UDim2.fromOffset(300, 360)
        card.AnchorPoint = Vector2.new(0.5, 0.5)
        card.Position = UDim2.fromScale(0.5, 0.5)
        card.BackgroundColor3 = Color3.fromHex("#151522")
        card.BackgroundTransparency = 0.02
        card.BorderSizePixel = 0
        card.Parent = overlay
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 14)
        corner.Parent = card
        local stroke = Instance.new("UIStroke")
        stroke.Thickness = 1.5
        stroke.Color = Color3.fromHex("#ff6ec7")
        stroke.Transparency = 0.35
        stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        stroke.Parent = card

        local title = Instance.new("TextLabel")
        title.Size = UDim2.new(1, -42, 0, 22)
        title.Position = UDim2.new(0, 12, 0, 10)
        title.BackgroundTransparency = 1
        title.Font = Enum.Font.GothamBold
        title.TextSize = 17
        title.TextColor3 = Color3.new(1, 1, 1)
        title.TextXAlignment = Enum.TextXAlignment.Left
        title.Text = "选择好友"
        title.Parent = card

        local countLabel = Instance.new("TextLabel")
        countLabel.Size = UDim2.new(1, -24, 0, 15)
        countLabel.Position = UDim2.new(0, 12, 0, 34)
        countLabel.BackgroundTransparency = 1
        countLabel.Font = Enum.Font.Gotham
        countLabel.TextSize = 10
        countLabel.TextColor3 = Color3.fromHex("#9c9ab8")
        countLabel.TextXAlignment = Enum.TextXAlignment.Left
        countLabel.Text = "正在读取好友列表…"
        countLabel.TextTruncate = Enum.TextTruncate.AtEnd
        countLabel.Parent = card

        local closeBtn = Instance.new("TextButton")
        closeBtn.Size = UDim2.fromOffset(26, 26)
        closeBtn.AnchorPoint = Vector2.new(1, 0)
        closeBtn.Position = UDim2.new(1, -8, 0, 8)
        closeBtn.BackgroundTransparency = 1
        closeBtn.BorderSizePixel = 0
        closeBtn.AutoButtonColor = true
        closeBtn.Font = Enum.Font.GothamBold
        closeBtn.TextSize = 20
        closeBtn.TextColor3 = Color3.fromHex("#c9c7df")
        closeBtn.Text = "×"
        closeBtn.Parent = card

        local listFrame = Instance.new("ScrollingFrame")
        listFrame.Position = UDim2.new(0, 10, 0, 52)
        listFrame.Size = UDim2.new(1, -20, 1, -108)
        listFrame.BackgroundTransparency = 1
        listFrame.BorderSizePixel = 0
        listFrame.ScrollBarThickness = 3
        listFrame.ScrollBarImageColor3 = Color3.fromHex("#ff6ec7")
        listFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
        listFrame.AutomaticCanvasSize = Enum.AutomaticSize.None
        listFrame.ScrollingDirection = Enum.ScrollingDirection.Y
        listFrame.ScrollingEnabled = true
        listFrame.ElasticBehavior = Enum.ElasticBehavior.Never
        listFrame.ClipsDescendants = true
        listFrame.Parent = card
        local listLayout = Instance.new("UIListLayout")
        listLayout.FillDirection = Enum.FillDirection.Vertical
        listLayout.SortOrder = Enum.SortOrder.LayoutOrder
        listLayout.Padding = UDim.new(0, 6)
        listLayout.Parent = listFrame
        local function UpdateCanvas()
            listFrame.CanvasSize = UDim2.new(0, 0, 0, listLayout.AbsoluteContentSize.Y + 4)
        end
        listLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(UpdateCanvas)

        local loadingLabel = Instance.new("TextLabel")
        loadingLabel.Size = UDim2.new(0, 260, 0, 24)
        loadingLabel.AnchorPoint = Vector2.new(0.5, 0.5)
        loadingLabel.Position = UDim2.new(0.5, 0, 0, 150)
        loadingLabel.BackgroundTransparency = 1
        loadingLabel.Font = Enum.Font.GothamMedium
        loadingLabel.TextSize = 12
        loadingLabel.TextColor3 = Color3.fromHex("#b7b5d0")
        loadingLabel.Text = "正在读取好友列表…"
        loadingLabel.Parent = card

        local footer = Instance.new("Frame")
        footer.Size = UDim2.new(1, -20, 0, 38)
        footer.Position = UDim2.new(0, 10, 1, -46)
        footer.BackgroundTransparency = 1
        footer.Parent = card

        local cancelBtn = Instance.new("TextButton")
        cancelBtn.Size = UDim2.new(0, 136, 1, 0)
        cancelBtn.Position = UDim2.new(0, 0, 0, 0)
        cancelBtn.BackgroundColor3 = Color3.fromHex("#2a2a3d")
        cancelBtn.BorderSizePixel = 0
        cancelBtn.AutoButtonColor = true
        cancelBtn.Font = Enum.Font.GothamMedium
        cancelBtn.TextSize = 14
        cancelBtn.TextColor3 = Color3.fromHex("#d8d8ec")
        cancelBtn.Text = "取消"
        cancelBtn.Parent = footer
        local cancelCorner = Instance.new("UICorner")
        cancelCorner.CornerRadius = UDim.new(0, 10)
        cancelCorner.Parent = cancelBtn

        local confirmBtn = Instance.new("TextButton")
        confirmBtn.Size = UDim2.new(0, 136, 1, 0)
        confirmBtn.Position = UDim2.new(1, 0, 0, 0)
        confirmBtn.AnchorPoint = Vector2.new(1, 0)
        confirmBtn.BackgroundColor3 = Color3.fromHex("#4b4560")
        confirmBtn.BorderSizePixel = 0
        confirmBtn.AutoButtonColor = true
        confirmBtn.Font = Enum.Font.GothamBold
        confirmBtn.TextSize = 14
        confirmBtn.TextColor3 = Color3.fromHex("#a9a4bc")
        confirmBtn.Text = "确认"
        confirmBtn.Parent = footer
        local confirmCorner = Instance.new("UICorner")
        confirmCorner.CornerRadius = UDim.new(0, 10)
        confirmCorner.Parent = confirmBtn

        local friendList = {}
        local rowMap = {}
        local rowEntries = {}
        local selectedFriend = nil
        local selectedId = nil
        local selectedUsername = nil
        local initialLoaded = false
        local refreshing = false
        local refreshSeq = 0

        local function UpdateSelectionUI()
            for _, entry in ipairs(rowEntries) do
                local isSelected = selectedFriend ~= nil and entry.Friend.Id == selectedFriend.Id
                entry.Row.BackgroundColor3 = isSelected and Color3.fromHex("#3a2338") or Color3.fromRGB(255, 255, 255)
                entry.Row.BackgroundTransparency = isSelected and 0 or 0.93
                entry.Stroke.Enabled = isSelected
            end
            if selectedFriend then
                confirmBtn.BackgroundColor3 = Color3.fromHex("#ff6ec7")
                confirmBtn.TextColor3 = Color3.fromHex("#24122a")
            else
                confirmBtn.BackgroundColor3 = Color3.fromHex("#4b4560")
                confirmBtn.TextColor3 = Color3.fromHex("#a9a4bc")
            end
        end
        UpdateSelectionUI()

        local function MakeRow(friend)
            local row = Instance.new("TextButton")
            row.Name = "FriendRow"
            row.Size = UDim2.new(1, -6, 0, 46)
            row.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            row.BackgroundTransparency = 0.93
            row.BorderSizePixel = 0
            row.AutoButtonColor = false
            row.Text = ""
            row.Parent = listFrame
            local rc = Instance.new("UICorner")
            rc.CornerRadius = UDim.new(0, 11)
            rc.Parent = row
            local rowStroke = Instance.new("UIStroke")
            rowStroke.Thickness = 1.3
            rowStroke.Color = Color3.fromHex("#ff6ec7")
            rowStroke.Transparency = 0.15
            rowStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            rowStroke.Enabled = false
            rowStroke.Parent = row

            local av = Instance.new("ImageLabel")
            av.Size = UDim2.fromOffset(30, 30)
            av.AnchorPoint = Vector2.new(0, 0.5)
            av.Position = UDim2.new(0, 8, 0.5, 0)
            av.BackgroundColor3 = Color3.fromHex("#24243a")
            av.BackgroundTransparency = 0.1
            av.BorderSizePixel = 0
            av.ScaleType = Enum.ScaleType.Crop
            av.Active = false
            av.Parent = row
            local ac = Instance.new("UICorner")
            ac.CornerRadius = UDim.new(1, 0)
            ac.Parent = av

            local nameWrap = Instance.new("Frame")
            nameWrap.Position = UDim2.new(0, 44, 0, 6)
            nameWrap.Size = UDim2.new(0, 0, 0, 0)
            nameWrap.AutomaticSize = Enum.AutomaticSize.XY
            nameWrap.BackgroundTransparency = 1
            nameWrap.Active = false
            nameWrap.Parent = row
            local nameLayout = Instance.new("UIListLayout")
            nameLayout.FillDirection = Enum.FillDirection.Horizontal
            nameLayout.SortOrder = Enum.SortOrder.LayoutOrder
            nameLayout.VerticalAlignment = Enum.VerticalAlignment.Center
            nameLayout.Padding = UDim.new(0, 5)
            nameLayout.Parent = nameWrap

            local disp = Instance.new("TextLabel")
            disp.LayoutOrder = 1
            disp.Size = UDim2.new(0, 0, 0, 0)
            disp.AutomaticSize = Enum.AutomaticSize.X
            disp.BackgroundTransparency = 1
            disp.Font = Enum.Font.GothamBold
            disp.TextSize = 13
            disp.TextColor3 = Color3.new(1, 1, 1)
            disp.TextXAlignment = Enum.TextXAlignment.Left
            disp.Active = false
            disp.Parent = nameWrap

            local dot = Instance.new("Frame")
            dot.LayoutOrder = 2
            dot.Name = "StatusDot"
            dot.Size = UDim2.fromOffset(8, 8)
            dot.BorderSizePixel = 0
            dot.Active = false
            dot.Parent = nameWrap
            local dc = Instance.new("UICorner")
            dc.CornerRadius = UDim.new(1, 0)
            dc.Parent = dot

            local uname = Instance.new("TextLabel")
            uname.Position = UDim2.new(0, 44, 0, 24)
            uname.Size = UDim2.new(1, -54, 0, 14)
            uname.BackgroundTransparency = 1
            uname.Font = Enum.Font.Gotham
            uname.TextSize = 10
            uname.TextColor3 = Color3.fromHex("#9d9bb7")
            uname.TextXAlignment = Enum.TextXAlignment.Left
            uname.TextTruncate = Enum.TextTruncate.AtEnd
            uname.Active = false
            uname.Parent = row

            local entry = { Row = row, Stroke = rowStroke, Friend = friend, Display = disp, UserName = uname, Dot = dot, Avatar = av }
            rowEntries[#rowEntries + 1] = entry
            rowMap[friend.Id] = entry
            row.Activated:Connect(function()
                selectedFriend = entry.Friend
                selectedId = entry.Friend.Id
                selectedUsername = entry.Friend.Username
                UpdateSelectionUI()
            end)
            return entry
        end

        local function UpdateRow(entry, friend)
            entry.Friend = friend
            entry.Display.Text = friend.DisplayName ~= "" and friend.DisplayName or friend.Username
            entry.UserName.Text = "@" .. friend.Username
            local img = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(friend.Id) .. "&w=100&h=100"
            if entry.Avatar.Image ~= img then entry.Avatar.Image = img end
            entry.Dot.BackgroundColor3 = friend.InServer and Color3.fromHex("#3cff8a") or (friend.Online and Color3.fromHex("#2ed47a") or Color3.fromHex("#69687d"))
        end

        local function UpdateCountText()
            local onlineCount = 0
            local inServerCount = 0
            for _, f in ipairs(friendList) do
                if f.Online then onlineCount += 1 end
                if f.InServer then inServerCount += 1 end
            end
            if #friendList == 0 then
                countLabel.Text = "共 0 位好友"
            elseif inServerCount > 0 then
                countLabel.Text = string.format("同服 %d · 在线 %d · 共 %d", inServerCount, onlineCount, #friendList)
            else
                countLabel.Text = string.format("在线 %d · 共 %d", onlineCount, #friendList)
            end
        end

        local function ApplyFriends(newList, preferredUsername)
            local present = {}
            for _, f in ipairs(newList) do present[f.Id] = f end
            local idx = 1
            while idx <= #rowEntries do
                local entry = rowEntries[idx]
                if not present[entry.Friend.Id] then
                    rowMap[entry.Friend.Id] = nil
                    pcall(function() entry.Row:Destroy() end)
                    table.remove(rowEntries, idx)
                else
                    idx += 1
                end
            end
            for order, f in ipairs(newList) do
                local entry = rowMap[f.Id]
                if not entry then
                    entry = MakeRow(f)
                end
                UpdateRow(entry, f)
                entry.Row.LayoutOrder = order
            end
            local nextSelected = nil
            if selectedId and present[selectedId] then
                nextSelected = present[selectedId]
            elseif preferredUsername and preferredUsername ~= "" then
                local target = string.lower(tostring(preferredUsername))
                for _, f in ipairs(newList) do
                    if string.lower(f.Username) == target then
                        nextSelected = f
                        break
                    end
                end
            end
            selectedFriend = nextSelected
            if selectedFriend then
                selectedId = selectedFriend.Id
                selectedUsername = selectedFriend.Username
            else
                selectedId = nil
                selectedUsername = nil
            end
            UpdateSelectionUI()
            UpdateCanvas()
        end

        local function RefreshFriends(full)
            if refreshing then return end
            refreshing = true
            refreshSeq += 1
            local seq = refreshSeq
            local isInitial = not initialLoaded
            local preferredUsername = nil
            if isInitial then
                if selectedFriend then
                    preferredUsername = selectedFriend.Username
                else
                    pcall(function() preferredUsername = giftNameInput.Value end)
                    if not preferredUsername or preferredUsername == "" then preferredUsername = giftUsernameText end
                end
                loadingLabel.Visible = true
                loadingLabel.Text = "正在读取好友列表…"
                countLabel.Text = "正在读取好友列表…"
            end
            task.spawn(function()
                local listToUse = friendList
                local okLoad = true
                if full or #friendList == 0 then
                    local bases = GiftLoadFriendBases()
                    if bases then
                        listToUse = bases
                    else
                        okLoad = false
                    end
                end
                if okLoad then
                    GiftRefreshOnlineStatus(listToUse)
                    GiftSortFriends(listToUse)
                    friendList = listToUse
                end
                if not giftFriendPickerOpen or giftFriendPickerGui ~= gui or seq ~= refreshSeq then
                    if seq == refreshSeq then refreshing = false end
                    return
                end
                if okLoad then
                    initialLoaded = true
                    ApplyFriends(friendList, preferredUsername)
                    UpdateCountText()
                    if #friendList == 0 then
                        loadingLabel.Visible = true
                        loadingLabel.Text = "没有读取到好友"
                    else
                        loadingLabel.Visible = false
                    end
                else
                    if isInitial then
                        loadingLabel.Visible = true
                        loadingLabel.Text = "读取好友失败，稍后自动重试"
                        countLabel.Text = "读取失败"
                    else
                        countLabel.Text = "刷新失败 · 保留当前列表"
                    end
                end
                refreshing = false
            end)
        end

        closeBtn.Activated:Connect(function()
            GiftCloseFriendPicker()
        end)
        cancelBtn.Activated:Connect(function()
            GiftCloseFriendPicker()
        end)
        confirmBtn.Activated:Connect(function()
            if not selectedFriend then return end
            local chosen = selectedFriend
            GiftPickFriend(chosen)
            GiftCloseFriendPicker()
        end)
        RefreshFriends(true)
        task.spawn(function()
            while giftFriendPickerOpen and giftFriendPickerGui == gui do
                task.wait(5)
                if not giftFriendPickerOpen or giftFriendPickerGui ~= gui then break end
                if not refreshing then
                    RefreshFriends(false)
                end
            end
        end)
    end)
    if not ok then
        GiftCloseFriendPicker()
        WindUI:Notify({ Title = "积分礼盒箱", Content = "好友列表打开失败：" .. tostring(err):sub(1, 60), Duration = 4 })
    end
end

GiftTab:Button({
    Title = "选择好友",
    Callback = function()
        GiftOpenFriendPicker()
    end
})
end

local giftAmountInput = GiftTab:Input({
    Title = "赠送总额",
    Desc = "输入要赠送积分",
    Placeholder = "请输入积分",
    Callback = function(v) giftTotalText = tostring(v or "") end
})

do
    local ok, rs = pcall(function() return game:GetService("ReplicatedStorage") end)
    local ok2, hs = pcall(function() return game:GetService("HttpService") end)
    if ok2 and hs then giftHttp = hs end
    if ok and rs then
        local dr = rs:FindFirstChild("DataRemotes")
        local pg = dr and dr:FindFirstChild("PointGiftRemotes")
        if pg then
            giftAction = pg:FindFirstChild("Action")
            giftResult = pg:FindFirstChild("Result")
        end
    end
end

if giftResult then
    TrackConn(giftResult.OnClientEvent:Connect(function(data)
        if type(data) ~= "table" then return end
        local act = type(data.Action) == "string" and data.Action or ""
        if act == "Lookup" or act == "Send" then
            giftLastEvent = tostring(act) .. ":" .. tostring(data.Code or (data.Success and "OK" or "?"))
        end
        if type(data.RequestId) == "string" then
            giftPending[data.RequestId] = data
        end
        if act ~= "" then
            giftLoose[act] = data
        end
    end))
end

local giftCodes = {
    Accepted = "发送成功，礼物已安全托管",
    Delivered = "礼物已安全放入对方礼物箱",
    LookupExpired = "玩家确认已过期，请重新查找",
    InvalidUsername = "请输入正确的 Roblox 用户名",
    UserNotFound = "找不到这个 Roblox 用户名",
    CannotGiftSelf = "不能给自己赠送积分",
    PermissionRequired = "只有 VIP、Admin 或管理员可以发送礼物",
    InvalidAmount = "请输入 1 至 1,000,000,000 的整数积分",
    InvalidMessage = "留言最多 80 个字母 / 240 个字节",
    MessageFilterFailed = "留言审核失败，请修改后重试",
    TargetNeverPlayed = "对方从未进入过本游戏",
    InboxFull = "对方礼物箱已满（最多 100 份）",
    InsufficientPoints = "积分余额不足",
    TooFast = "操作太快，请稍后再试",
    Busy = "上一笔操作仍在处理中",
    DataUnavailable = "玩家数据暂时不可用，请稍后重试",
    DataStoreUnavailable = "存储服务暂时繁忙，请稍后重试",
    SettlementPending = "交易已托管但仍在等待中",
    ReferenceConflict = "交易标记失败，请联系管理员",
    ServerError = "服务器存储异常，请稍后重试",
    InvalidRequest = "请求无效",
}

local function GiftCodeText(code)
    return giftCodes[code] or tostring(code or "未知状态")
end

local function GiftNewId()
    if giftHttp then
        local ok, id = pcall(function() return giftHttp:GenerateGUID(false) end)
        if ok and type(id) == "string" and id ~= "" then return id end
    end
    return string.format("%08x-%04x-%04x-%04x-%012x", math.random(0, 0x7fffffff), math.random(0, 0xffff), math.random(0, 0xffff), math.random(0, 0xffff), math.random(0, 0xffffffffffff))
end

local function GiftWaitResult(reqId, activeToken, timeout, actionName)
    local t0 = os.clock()
    while os.clock() - t0 < timeout do
        if not giftRunning or giftToken ~= activeToken then return nil, "stopped" end
        local data = giftPending[reqId]
        if data then
            giftPending[reqId] = nil
            if actionName and giftLoose[actionName] == data then giftLoose[actionName] = nil end
            return data
        end
        local loose = actionName and giftLoose[actionName]
        if type(loose) == "table" and type(loose.RequestId) ~= "string" then
            giftLoose[actionName] = nil
            giftPending[reqId] = nil
            return loose
        end
        task.wait(0.03)
    end
    giftPending[reqId] = nil
    return nil, "timeout"
end

local function GiftLookup(username, activeToken)
    local req = GiftNewId()
    giftLoose.Lookup = nil
    giftAction:FireServer({ Action = "Lookup", Username = username, RequestId = req })
    local data, err = GiftWaitResult(req, activeToken, 10, "Lookup")
    if not data then return nil, err end
    if data.Success and type(data.LookupToken) == "string" then return data end
    return nil, data.Code or "LookupFailed"
end

TrackCleanup(function()
    giftRunning = false
    giftLoopActive = false
    giftToken += 1
    giftPending = {}
    giftLoose = {}
end)

local function GiftStopAll()
    giftRunning = false
    giftToken += 1
    giftPending = {}
    giftLoose = {}
end

local giftConfirmOpen = false
local giftConfirmGui = nil

TrackCleanup(function()
    giftConfirmOpen = false
    if giftConfirmGui then
        pcall(function() giftConfirmGui:Destroy() end)
        giftConfirmGui = nil
    end
end)

local function GiftValidateInputs()
    if giftRunning or giftLoopActive then
        WindUI:Notify({ Title = "积分礼盒箱", Content = "正在赠送中 请稍后再点", Duration = 2 })
        return nil
    end
    if not giftAction or not giftResult then
        GiftSetStatus("找不到 PointGiftRemotes，进游戏后重载脚本")
        WindUI:Notify({ Title = "积分礼盒箱", Content = "找不到 PointGiftRemotes", Duration = 3 })
        return nil
    end
    local username = giftUsernameText or ""
    local okn, nv = pcall(function() return giftNameInput.Value end)
    if okn and type(nv) == "string" then username = nv end
    username = tostring(username):match("^%s*(.-)%s*$")
    if username == "" then
        WindUI:Notify({ Title = "积分礼盒箱", Content = "先填对方用户名", Duration = 3 })
        GiftSetStatus("先填对方用户名")
        return nil
    end
    local totalText = giftTotalText or ""
    local oka, av = pcall(function() return giftAmountInput.Value end)
    if oka and type(av) == "string" then totalText = av end
    local total = tonumber((tostring(totalText):gsub("[,%s]", "")))
    if not total or total <= 0 or total % 1 ~= 0 or total % 5 ~= 0 then
        WindUI:Notify({ Title = "积分礼盒箱", Content = "总额要填 5 的倍数", Duration = 3 })
        GiftSetStatus("赠送总额要填 5 的倍数（例如 50）")
        return nil
    end
    if player:GetAttribute("CanGiftBoothPoints") ~= true then
        WindUI:Notify({ Title = "积分礼盒箱", Content = "当前账号没有赠送权限（需要 VIP / Admin）", Duration = 3 })
        GiftSetStatus("当前账号没有赠送权限（需要 VIP / Admin）")
        return nil
    end
    local myPoints = ReadCurrentPoints()
    if myPoints == nil then
        WindUI:Notify({ Title = "积分礼盒箱", Content = "暂时读不到当前积分，请稍后重试", Duration = 3 })
        GiftSetStatus("暂时读不到当前积分，请稍后重试")
        return nil
    end
    if total > myPoints then
        WindUI:Notify({ Title = "积分礼盒箱", Content = string.format("已超出您的当前积分数（当前 %s，输入 %d）", FormatPointValue(myPoints), total), Duration = 4 })
        GiftSetStatus(string.format("已超出您的当前积分数：当前 %s，输入 %d", FormatPointValue(myPoints), total))
        return nil
    end
    return username, total
end

local function GiftStart(username, total)
    if giftRunning or giftLoopActive then
        WindUI:Notify({ Title = "积分礼盒箱", Content = "正在赠送中 请稍后再点", Duration = 2 })
        return
    end
    if type(username) ~= "string" or username == "" or type(total) ~= "number" then return end
    GiftStopAll()
    giftRunning = true
    giftLoopActive = true
    giftToken += 1
    local activeToken = giftToken
    giftDone = 0
    giftNeed = total / 5
    GiftSetStatus(string.format("准备赠送 %d 次（共 %d 积分）…", giftNeed, total))
    WindUI:Notify({ Title = "积分礼盒箱", Content = string.format("开始赠送：%d 次 × 5 积分 → %s", giftNeed, username), Duration = 3 })
    task.spawn(function()
        local lookupFails = 0
        while giftRunning and giftToken == activeToken and giftDone < giftNeed do
            local lookup, lerr = GiftLookup(username, activeToken)
            if not lookup then
                if lerr == "stopped" then break end
                if lerr == "timeout" then
                    lookupFails = lookupFails + 1
                    if lookupFails >= 4 then
                        GiftSetStatus(string.format("查找超时 · 已送 %d/%d 次", giftDone, giftNeed))
                        WindUI:Notify({ Title = "积分礼盒箱", Content = "查找对方超时", Duration = 4 })
                        break
                    end
                    GiftSetStatus(string.format("查找超时，重新查找 %d/4 · 已送 %d/%d 次", lookupFails, giftDone, giftNeed))
                    task.wait(1.2)
                elseif lerr == "TooFast" or lerr == "Busy" or lerr == "DataStoreUnavailable" or lerr == "ServerError" then
                    GiftSetStatus(string.format("稍等重试（%s）· 已送 %d/%d 次", GiftCodeText(lerr), giftDone, giftNeed))
                    task.wait(1.5)
                else
                    local msg = GiftCodeText(lerr)
                    GiftSetStatus(string.format("已停止：%s · 已送 %d/%d 次", msg, giftDone, giftNeed))
                    WindUI:Notify({ Title = "积分礼盒箱", Content = msg, Duration = 4 })
                    break
                end
            else
                lookupFails = 0
                if lookup.UserId then GiftSetAvatarByUserId(lookup.UserId) end
                local req = GiftNewId()
                local pointsBefore = ReadCurrentPoints()
                local timeoutTries = 0
                local settleTries = 0
                local sendRes, sendErr = nil, nil
                local sendFatal = false
                repeat
                    giftLoose.Send = nil
                    giftAction:FireServer({ Action = "Send", RequestId = req, LookupToken = lookup.LookupToken, Amount = 5, Message = "" })
                    sendRes, sendErr = GiftWaitResult(req, activeToken, 15, "Send")
                    if not sendRes then
                        if sendErr == "stopped" then break end
                        local pointsAfter = ReadCurrentPoints()
                        if pointsBefore and pointsAfter and pointsAfter <= pointsBefore - 5 then
                            sendRes = { Success = true, Code = "Accepted" }
                            giftLastEvent = "Send:Accepted(积分已扣)"
                            break
                        end
                        timeoutTries = timeoutTries + 1
                        if timeoutTries >= 5 then
                            sendFatal = true
                            break
                        end
                        GiftSetStatus(string.format("回包超时，重发第 %d 次 · 已送 %d/%d 次", timeoutTries, giftDone, giftNeed))
                        task.wait(1.2)
                        if not giftRunning or giftToken ~= activeToken then break end
                    elseif sendRes.Success then
                        break
                    else
                        local code = sendRes.Code or "未知状态"
                        if code == "SettlementPending" or code == "DataStoreUnavailable" then
                            settleTries = settleTries + 1
                                if settleTries >= 40 then
                                sendFatal = true
                                break
                            end
                            local waitSec = 1.5
                            if settleTries > 20 then waitSec = 3 elseif settleTries > 5 then waitSec = 2 end
                            GiftSetStatus(string.format("等待结算重试 %d · 已送 %d/%d 次", settleTries, giftDone, giftNeed))
                            task.wait(waitSec)
                            if not giftRunning or giftToken ~= activeToken then break end
                        else
                            break
                        end
                    end
                until not giftRunning or giftToken ~= activeToken
                if not giftRunning or giftToken ~= activeToken then break end
                if sendFatal then
                    if sendRes and sendRes.Code then
                        local msg = GiftCodeText(sendRes.Code)
                        GiftSetStatus(string.format("已停止：%s · 已送 %d/%d 次", msg, giftDone, giftNeed))
                        WindUI:Notify({ Title = "积分礼盒箱", Content = msg, Duration = 4 })
                    else
                        GiftSetStatus(string.format("回包超时，重试 5 次仍无回包 · 已送 %d/%d 次", giftDone, giftNeed))
                        WindUI:Notify({ Title = "积分礼盒箱", Content = "等待服务器回包超时", Duration = 4 })
                    end
                    break
                end
                if not sendRes then break end
                if sendRes.Success then
                    giftDone = giftDone + 1
                    GiftSetStatus(string.format("赠送中… 已送 %d/%d 次（%d 积分）", giftDone, giftNeed, giftDone * 5))
                    if giftDone < giftNeed then task.wait(1.2) end
                else
                    local code = sendRes.Code or "未知状态"
                    if code == "LookupExpired" then
                        GiftSetStatus(string.format("确认过期，重新查找 · 已送 %d/%d 次", giftDone, giftNeed))
                    elseif code == "TooFast" or code == "Busy" then
                        GiftSetStatus(string.format("稍等重试（%s）· 已送 %d/%d 次", GiftCodeText(code), giftDone, giftNeed))
                        task.wait(1.5)
                    else
                        local msg = GiftCodeText(code)
                        GiftSetStatus(string.format("已停止：%s · 已送 %d/%d 次", msg, giftDone, giftNeed))
                        WindUI:Notify({ Title = "积分礼盒箱", Content = msg, Duration = 4 })
                        break
                    end
                end
            end
        end
        if giftRunning and giftToken == activeToken and giftDone >= giftNeed then
            giftRunning = false
            giftLoopActive = false
            GiftSetStatus(string.format("完成 ✓ 已赠送 %d 次 · %d 积分 → %s", giftDone, giftDone * 5, username))
            WindUI:Notify({ Title = "积分礼盒箱", Content = string.format("完成 ✓ 已送 %d 积分", giftDone * 5), Duration = 4 })
            pcall(function() giftNameInput:Set("") end)
            pcall(function() giftAmountInput:Set("") end)
            giftUsernameText = ""
            giftTotalText = ""
        else
            if giftToken == activeToken then giftRunning = false end
            giftLoopActive = false
        end
    end)
end

local function GiftShowConfirm(username, total)
    if giftConfirmOpen then return end
    giftConfirmOpen = true
    local parent = nil
    pcall(function()
        if gethui then parent = gethui() end
    end)
    if not parent then
        pcall(function() parent = game:GetService("CoreGui") end)
    end
    if not parent then
        parent = player:FindFirstChild("PlayerGui") or player:WaitForChild("PlayerGui")
    end
    local ok, err = pcall(function()
        local gui = Instance.new("ScreenGui")
        gui.Name = "GrjzGiftConfirm"
        gui.ResetOnSpawn = false
        gui.IgnoreGuiInset = true
        gui.DisplayOrder = 2147483647
        gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        gui.Parent = parent

        local overlay = Instance.new("Frame")
        overlay.Size = UDim2.fromScale(1, 1)
        overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        overlay.BackgroundTransparency = 0.45
        overlay.BorderSizePixel = 0
        overlay.Active = true
        overlay.Parent = gui

        local card = Instance.new("Frame")
        card.Size = UDim2.new(0, 350, 0, 0)
        card.AutomaticSize = Enum.AutomaticSize.Y
        card.AnchorPoint = Vector2.new(0.5, 0.5)
        card.Position = UDim2.fromScale(0.5, 0.5)
        card.BackgroundColor3 = Color3.fromHex("#181826")
        card.BackgroundTransparency = 0.03
        card.BorderSizePixel = 0
        card.Parent = overlay

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 18)
        corner.Parent = card

        local stroke = Instance.new("UIStroke")
        stroke.Thickness = 1.5
        stroke.Color = Color3.fromHex("#ff6ec7")
        stroke.Transparency = 0.35
        stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        stroke.Parent = card

        local pad = Instance.new("UIPadding")
        pad.PaddingTop = UDim.new(0, 18)
        pad.PaddingBottom = UDim.new(0, 18)
        pad.PaddingLeft = UDim.new(0, 18)
        pad.PaddingRight = UDim.new(0, 18)
        pad.Parent = card

        local layout = Instance.new("UIListLayout")
        layout.FillDirection = Enum.FillDirection.Vertical
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout.Padding = UDim.new(0, 12)
        layout.Parent = card

        local title = Instance.new("TextLabel")
        title.LayoutOrder = 1
        title.Size = UDim2.new(1, 0, 0, 0)
        title.AutomaticSize = Enum.AutomaticSize.Y
        title.BackgroundTransparency = 1
        title.Font = Enum.Font.GothamBold
        title.TextSize = 21
        title.TextColor3 = Color3.new(1, 1, 1)
        title.TextXAlignment = Enum.TextXAlignment.Left
        title.Text = "确认赠送"
        title.Parent = card

        local body = Instance.new("TextLabel")
        body.LayoutOrder = 2
        body.Size = UDim2.new(1, 0, 0, 0)
        body.AutomaticSize = Enum.AutomaticSize.Y
        body.BackgroundTransparency = 1
        body.Font = Enum.Font.GothamMedium
        body.TextSize = 16
        body.TextColor3 = Color3.fromRGB(235, 235, 245)
        body.TextWrapped = true
        body.TextXAlignment = Enum.TextXAlignment.Left
        body.TextYAlignment = Enum.TextYAlignment.Top
        body.Text = string.format("请确认你所填的信息是否正确，请再检查一遍。\n\n对方用户名：%s\n赠送总额：%d 积分（每次 5 积分，共 %d 次）\n\n送错概不负责，开发者不负责。", username, total, total / 5)
        body.Parent = card

        local row = Instance.new("Frame")
        row.LayoutOrder = 3
        row.Size = UDim2.new(1, 0, 0, 40)
        row.BackgroundTransparency = 1
        row.Parent = card

        local noBtn = Instance.new("TextButton")
        noBtn.Size = UDim2.new(0.5, -5, 1, 0)
        noBtn.Position = UDim2.new(0, 0, 0, 0)
        noBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        noBtn.BackgroundTransparency = 0.85
        noBtn.BorderSizePixel = 0
        noBtn.AutoButtonColor = true
        noBtn.Font = Enum.Font.GothamBold
        noBtn.TextSize = 17
        noBtn.TextColor3 = Color3.new(1, 1, 1)
        noBtn.Text = "我再看看"
        noBtn.Parent = row
        local noCorner = Instance.new("UICorner")
        noCorner.CornerRadius = UDim.new(0, 10)
        noCorner.Parent = noBtn

        local yesBtn = Instance.new("TextButton")
        yesBtn.Size = UDim2.new(0.5, -5, 1, 0)
        yesBtn.Position = UDim2.new(0.5, 5, 0, 0)
        yesBtn.BackgroundColor3 = Color3.fromHex("#ff6ec7")
        yesBtn.BorderSizePixel = 0
        yesBtn.AutoButtonColor = true
        yesBtn.Font = Enum.Font.GothamBold
        yesBtn.TextSize = 17
        yesBtn.TextColor3 = Color3.new(1, 1, 1)
        yesBtn.Text = "是的"
        yesBtn.Parent = row
        local yesCorner = Instance.new("UICorner")
        yesCorner.CornerRadius = UDim.new(0, 10)
        yesCorner.Parent = yesBtn

        local decided = false
        local function CloseDialog()
            giftConfirmOpen = false
            if giftConfirmGui then
                pcall(function() giftConfirmGui:Destroy() end)
                giftConfirmGui = nil
            end
        end

        noBtn.Activated:Connect(function()
            if decided then return end
            decided = true
            CloseDialog()
            GiftSetStatus("已取消")
        end)

        yesBtn.Activated:Connect(function()
            if decided then return end
            decided = true
            CloseDialog()
            GiftStart(username, total)
        end)

        giftConfirmGui = gui
    end)
    if not ok then
        giftConfirmOpen = false
        if giftConfirmGui then
            pcall(function() giftConfirmGui:Destroy() end)
            giftConfirmGui = nil
        end
        WindUI:Notify({ Title = "积分礼盒箱", Content = "弹窗创建失败：" .. tostring(err):sub(1, 60), Duration = 4 })
    end
end

local function GiftAskConfirm()
    if giftRunning or giftLoopActive then
        WindUI:Notify({ Title = "积分礼盒箱", Content = "正在赠送中 请稍后再点", Duration = 2 })
        return
    end
    if giftConfirmOpen then return end
    if os.clock() - giftLastStart < 0.5 then return end
    local username, total = GiftValidateInputs()
    if not username or not total then return end
    giftLastStart = os.clock()
    GiftShowConfirm(username, total)
end

GiftTab:Button({
    Title = "开始赠送",
    Callback = function()
        GiftAskConfirm()
    end
})

GiftTab:Button({
    Title = "停止赠送",
    Callback = function()
        if not giftRunning then
            if giftLoopActive then
                WindUI:Notify({ Title = "积分礼盒箱", Content = "上一笔正在收尾 请稍后再点", Duration = 2 })
            else
                WindUI:Notify({ Title = "积分礼盒箱", Content = "当前没有在赠送", Duration = 2 })
            end
            return
        end
        GiftStopAll()
        GiftSetStatus(string.format("已停止 · 已送 %d/%d 次", giftDone, giftNeed))
        WindUI:Notify({ Title = "积分礼盒箱", Content = string.format("已停止：已送 %d/%d 次", giftDone, giftNeed), Duration = 3 })
    end
})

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

local function FindRainHarvestTargets()
    local folder = Workspace:FindFirstChild("RobuxPickFolder")
    if not folder then return {} end
    local targets = {}
    for _, obj in ipairs(folder:GetChildren()) do
        local parts = CollectRobuxTouchParts(obj)
        if #parts > 0 then
            targets[#targets + 1] = { Object = obj, Parts = parts }
        end
    end
    return targets
end

local function HarvestDisasterRobux(hrp, targets)
    local now = os.clock()
    for _, target in ipairs(targets) do
        local obj = target.Object
        local last = rainHarvestLastFire[obj]
        if (not last) or (now - last) >= 0.8 then
            rainHarvestLastFire[obj] = now
            for _, part in ipairs(target.Parts) do
                pcall(function() firetouchinterest(hrp, part, 0) end)
                task.wait(0.02)
                pcall(function() firetouchinterest(hrp, part, 1) end)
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
                local targets = FindRainHarvestTargets()
                if #targets > 0 then
                    if not rainHarvestFoundNotified then
                        rainHarvestFoundNotified = true
                        rainHarvestEmptyNotified = false
                        WindUI:Notify({ Title = "积分雨收割", Content = "检测到积分正在拾取", Duration = 3 })
                    end
                    local char = player.Character
                    local hrp = char and char:FindFirstChild("HumanoidRootPart")
                    if hrp then pcall(HarvestDisasterRobux, hrp, targets) end
                elseif rainHarvestFoundNotified or not rainHarvestEmptyNotified then
                    rainHarvestFoundNotified = false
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

local ALERT_MUTE_PATH = Folder .. "/alert_mute.txt"
local function LoadMutedServerIds()
    local set = {}
    if typeof(readfile) ~= "function" or typeof(isfile) ~= "function" then return set end
    pcall(function()
        if not isfile(ALERT_MUTE_PATH) then return end
        local data = readfile(ALERT_MUTE_PATH)
        if typeof(data) ~= "string" then return end
        for line in string.gmatch(data, "[^\r\n]+") do
            local id = string.match(line, "^%s*(.-)%s*$")
            if id ~= "" then set[id] = true end
        end
    end)
    return set
end
local function SaveMutedServerIds(set)
    if typeof(writefile) ~= "function" then return end
    local lines = {}
    for id in pairs(set) do table.insert(lines, id) end
    pcall(function() writefile(ALERT_MUTE_PATH, table.concat(lines, "\n")) end)
end
local function CurrentJobId()
    local jobId = nil
    pcall(function() jobId = game.JobId end)
    if typeof(jobId) ~= "string" or jobId == "" then return nil end
    return jobId
end
local mutedServerIds = LoadMutedServerIds()
local alertMuted = false
local notifiedUids = {}
local detectedTargets = {}
local tagLabels = {}
local identityAlertBind = Instance.new("BindableFunction")
identityAlertBind.OnInvoke = function()
    alertMuted = true
    notifiedUids = {}
    local jobId = CurrentJobId()
    if jobId then
        mutedServerIds[jobId] = true
        SaveMutedServerIds(mutedServerIds)
    end
end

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
    local text = "检测到 " .. table.concat(hits, "、") .. " 在此服务器，请低调使用"
    local ok = pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "⚠️ 身份检测提醒",
            Text = text,
            Duration = 10,
            Button1 = "不再提示",
            Callback = identityAlertBind
        })
    end)
    if not ok then
        pcall(function()
            WindUI:Notify({
                Title = "⚠️ 身份检测提醒",
                Content = text,
                Duration = 6
            })
        end)
    end
    return ok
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
            local jobId = CurrentJobId()
            alertMuted = jobId ~= nil and mutedServerIds[jobId] == true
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