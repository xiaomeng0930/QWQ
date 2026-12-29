local MARK_KEY = "q7"
local MARK_VAL = "1"
local SCRIPT_VERSION = "4.3.0"
local RUN_ID = {}
print("[grjz] 开始加载 " .. SCRIPT_VERSION)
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
local function CopyDiag(text)
  text = tostring(text or "")
  pcall(function()
    if type(setrbxclipboard) == "function" then setrbxclipboard(text)
    elseif type(toclipboard) == "function" then toclipboard(text)
    elseif type(setclipboard) == "function" then setclipboard(text) end
  end)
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
local OwnInputFns = {}
local function MarkOwnFn(fn)
  OwnInputFns[fn] = true
  return fn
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
pcall(function()
  local cam = game:GetService("Workspace").CurrentCamera
  if not cam then return end
  for _, c in ipairs(cam:GetChildren()) do
    local target = nil
    if c:IsA("Folder") then
      local b = c:FindFirstChild("Body")
      if b and b:IsA("BasePart") and b.Material == Enum.Material.Glass and b.Size.Z <= 0.05 then target = c end
    elseif c:IsA("BasePart") and c.Material == Enum.Material.Glass and c.Name == "Body" and c.Size.Z <= 0.05 then
      target = c
    end
    if target then pcall(function() target:Destroy() end) end
  end
end)
task.wait(0.15)
if getgenv then
  getgenv().AnimeRunId = RUN_ID
  getgenv().AnimeConns = {}
end
pcall(function()
  local sc = game:GetService("ScriptContext")
  if getgenv then
    local old = getgenv().AnimeErrDiag
    if old then pcall(function() old:Disconnect() end) end
    local conn = sc.Error:Connect(function(msg, trace)
      if not IsRunActive() then return end
      CopyDiag("[grjz " .. SCRIPT_VERSION .. "][ERR ScriptContext] " .. tostring(msg) .. "\n" .. tostring(trace))
    end)
    getgenv().AnimeErrDiag = conn
  end
end)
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
do
  local function EnsureSub(name)
    local p = Folder .. "/" .. name
    if type(isfolder) == "function" and type(makefolder) == "function" and not isfolder(p) then
      pcall(makefolder, p)
    end
  end
  EnsureSub("drawing")
  EnsureSub("piano_cache")
  if type(listfiles) == "function" and type(delfile) == "function" and type(readfile) == "function" and type(writefile) == "function" then
    pcall(function()
      local items = listfiles(".")
      if type(items) ~= "table" then return end
      for _, it in ipairs(items) do
        if type(it) == "string" then
          local base = it:match("([^/\\]+)$") or it
          if base:match("^autodraw_%d+%.png$") then
            pcall(delfile, it)
            pcall(delfile, base)
          elseif base:match("^op_cc_%d+%.json$") or base:match("^op_midi_%a+_%d+%.mid$") then
            local okR, data = pcall(readfile, it)
            if okR and type(data) == "string" and #data > 0 then
              local name = base:gsub("^op_midi_", ""):gsub("^op_cc_", "cc_")
              local target = Folder .. "/piano_cache/" .. name
              local okW = pcall(writefile, target, data)
              if okW then
                pcall(delfile, it)
                pcall(delfile, base)
              end
            end
          end
        end
      end
    end)
  end
end
local SettingsStore = {
  Path = Folder .. "/config.json",
  DefaultSize = 38,
  DefaultShape = "圆形",
  BallSize = 38,
  BallShape = "圆形",
}
function SettingsStore.Clamp(v)
  local n = tonumber(v)
  if not n then return SettingsStore.DefaultSize end
  n = math.floor(n + 0.5)
  if n < 24 then n = 24 end
  if n > 80 then n = 80 end
  return n
end
function SettingsStore.ValidShape(v)
  return v == "圆形" or v == "圆角方形" or v == "方形"
end
function SettingsStore.Corner(shape)
  if shape == "圆形" then return UDim.new(1, 0) end
  if shape == "圆角方形" then return UDim.new(0, 10) end
  return UDim.new(0, 0)
end
function SettingsStore.Load(self)
  if typeof(readfile) ~= "function" or typeof(isfile) ~= "function" then return end
  pcall(function()
    if not isfile(self.Path) then return end
    local raw = readfile(self.Path)
    if typeof(raw) ~= "string" or raw == "" then return end
    local ok, data = pcall(function()
      return game:GetService("HttpService"):JSONDecode(raw)
    end)
    if not ok or type(data) ~= "table" then return end
    if data.ballSize ~= nil then
      self.BallSize = self.Clamp(data.ballSize)
    end
    if type(data.ballShape) == "string" and self.ValidShape(data.ballShape) then
      self.BallShape = data.ballShape
    end
  end)
end
function SettingsStore.Save(self)
  if typeof(writefile) ~= "function" then return end
  pcall(function()
    local payload = game:GetService("HttpService"):JSONEncode({
      ballSize = self.BallSize,
      ballShape = self.BallShape,
    })
    writefile(self.Path, payload)
  end)
end
SettingsStore:Load()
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
pcall(function()
  if WindUI and type(WindUI.ToggleAcrylic) == "function" then
    local OrigToggleAcrylic = WindUI.ToggleAcrylic
    WindUI.ToggleAcrylic = function(self, enabled)
      if enabled then return end
      return OrigToggleAcrylic(self, false)
    end
  end
end)
pcall(function()
  if WindUI.ScreenGui then WindUI.ScreenGui.Enabled = false end
  if WindUI.NotificationGui then WindUI.NotificationGui.Enabled = false end
  if WindUI.DropdownGui then WindUI.DropdownGui.Enabled = false end
  if WindUI.TooltipGui then WindUI.TooltipGui.Enabled = false end
end)
pcall(function()
  if WindUI.ScreenGui then WindUI.ScreenGui.DisplayOrder = 1000000000 end
  if WindUI.NotificationGui then WindUI.NotificationGui.DisplayOrder = 1000000000 end
  if WindUI.DropdownGui then WindUI.DropdownGui.DisplayOrder = 1000000000 end
  if WindUI.TooltipGui then WindUI.TooltipGui.DisplayOrder = 1000000000 end
end)
local ICON_B64 = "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"
local AssetInit = {
  ICON_URL = "https://raw.githubusercontent.com/xiaomeng0930/QWQ/main/zgr.jpg",
  ICON_PATH = Folder .. "/xfqUI_v4.jpg",
  LEGACY_ICON_PATH = Folder .. "/assets/xfqUI_v4.jpg",
  BADGE_URL = "https://raw.githubusercontent.com/xiaomeng0930/QWQ/main/Roblox_Verified_Badge.png",
  BADGE_PATH = Folder .. "/verified_badge_v3.png",
  DEFAULT_BALL_ICON = "rbxasset://textures/ui/LuaApp/graphic/player.png",
  iconAsset = nil,
  ballRef = nil,
}
function AssetInit.IsJpeg(data)
  if typeof(data) ~= "string" then return false end
  local h = data:sub(1, 3)
  return h == "\255\216\255" and #data > 100
end
function AssetInit.IsPngData(data)
  if typeof(data) ~= "string" then return false end
  return #data > 100 and data:sub(1, 8) == string.char(137) .. "PNG\r\n" .. string.char(26) .. "\n"
end
function AssetInit.DownloadRaw(url)
  if syn and syn.request then
    local ok, data = pcall(function()
      local res = syn.request({Url = url, Method = "GET"})
      return res and res.Body
    end)
    if ok and typeof(data) == "string" and #data > 0 then return data end
  end
  if http_request then
    local ok, data = pcall(function()
      local res = http_request({Url = url, Method = "GET"})
      return res and res.Body
    end)
    if ok and typeof(data) == "string" and #data > 0 then return data end
  end
  local ok, data = pcall(function() return game:HttpGet(url) end)
  if ok and typeof(data) == "string" and #data > 0 then return data end
  return nil
end
function AssetInit.ClearIconCache()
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
function AssetInit.ApplyBallImage(target, asset)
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
function AssetInit.LoadBallIconAsset()
  if typeof(getcustomasset) ~= "function" then return nil end
  local aok, id = pcall(getcustomasset, AssetInit.ICON_PATH)
  if aok and id ~= nil and id ~= false and tostring(id) ~= "" and tostring(id) ~= "nil" then
    return tostring(id)
  end
  return nil
end
AssetInit.ClearIconCache()local function BuildTheme(h1, h2, h3)
  return {
    Name = "AnimeGlass",
    Accent = WindUI:Gradient({ ["0"] = {Color=Color3.fromHex(h1),Transparency=0}, ["100"] = {Color=Color3.fromHex(h2),Transparency=0} }, {Rotation=45}),
    Dialog = Color3.fromHex("#111E32"),
    Outline = Color3.fromHex("#ffffff"),
    Text = Color3.fromHex("#EAF4FF"),
    Placeholder = Color3.fromHex("#8FA9C4"),
    Background = Color3.fromHex("#0B1626"),
    WindowBackground = Color3.fromHex("#0C1B2E"),
    WindowShadow = Color3.fromHex("#02060D"),
    Icon = Color3.fromHex("#D8ECFF"),
    Button = WindUI:Gradient({ ["0"] = {Color=Color3.fromHex(h1),Transparency=0.1}, ["100"] = {Color=Color3.fromHex(h2),Transparency=0.1} }, {Rotation=45}),
    Toggle = Color3.fromHex(h3), Slider = Color3.fromHex(h3), Checkbox = Color3.fromHex(h3),
    ToggleBar = Color3.fromHex("#ffffff"),
    CheckboxIcon = Color3.fromHex("#ffffff"),
    CheckboxBorder = Color3.fromHex("#ffffff"),
    CheckboxBorderTransparency = 0.6,
    SliderThumb = Color3.fromHex("#ffffff"),
    SliderIcon = Color3.fromHex("#ffffff"),
    ElementBackground = Color3.fromHex("#ffffff"),
    ElementBackgroundTransparency = 0.90,
    PanelBackground = Color3.fromHex("#0E1E34"),
    PanelBackgroundTransparency = 0.52,
    LabelBackground = Color3.fromHex("#ffffff"),
    LabelBackgroundTransparency = 0.92,
    TabBackground = Color3.fromHex("#07111F"),
    TabBackgroundHover = Color3.fromHex("#07111F"),
    TabBackgroundHoverTransparency = 1,
    TabBackgroundActive = Color3.fromHex(h3),
    TabBackgroundActiveTransparency = 0.82,
    TabBorder = Color3.fromHex("#ffffff"),
    TabBorderTransparency = 1,
    TabBorderTransparencyActive = 0.55,
    TabText = Color3.fromHex("#EAF4FF"),
    TabTextTransparency = 0.32,
    TabTextTransparencyActive = 0,
    TabTitle = Color3.fromHex("#EAF4FF"),
    TabIcon = Color3.fromHex("#D8ECFF"),
    TabIconTransparency = 0.4,
    TabIconTransparencyActive = 0.1,
    ElementTitle = Color3.fromHex("#EAF4FF"),
    ElementDesc = Color3.fromHex("#F2F8FF"),
    ElementIcon = Color3.fromHex("#D8ECFF"),
    PopupBackground = Color3.fromHex("#0D192B"),
    PopupTitle = Color3.fromHex("#EAF4FF"),
    PopupContent = Color3.fromHex("#94AFCB"),
    PopupIcon = Color3.fromHex(h3),
    DialogBackground = Color3.fromHex("#0D192B"),
    DialogTitle = Color3.fromHex("#EAF4FF"),
    DialogContent = Color3.fromHex("#94AFCB"),
    DialogIcon = Color3.fromHex(h3),
    Notification = Color3.fromHex("#0E1D31"),
    NotificationTitle = Color3.fromHex("#EAF4FF"),
    NotificationContent = Color3.fromHex("#94AFCB"),
    SearchBarBorder = Color3.fromHex("#B9DEFF"),
    SearchBarBorderTransparency = 0.80,
    DropdownBackground = Color3.fromHex("#13243B"),
    DropdownTabBackground = Color3.fromHex("#ffffff"),
    DropdownTabBorder = Color3.fromHex("#B9DEFF"),
    AcrylicMain = Color3.fromHex("#ffffff"),
    AcrylicNoise = 0.92,
  }
end
WindUI:AddTheme(BuildTheme("#60A5FA", "#22D3EE", "#38BDF8"))
WindUI:SetTheme("AnimeGlass")
WindUI.TransparencyValue = 0.38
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
  Acrylic = false,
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
pcall(function() Window:SetBackgroundTransparency(0.38) end)
pcall(function() WindUI:ToggleAcrylic(false) end)
local windowReady = false
local uiReady = false
local bgLoadFailed = false
local ballGuiRef = nil
local tagGuiRef = nil
local function ShowMainWindow()
  windowReady = true
  pcall(function() if ballGuiRef then ballGuiRef.Enabled = true end end)
  pcall(function() if tagGuiRef then tagGuiRef.Enabled = true end end)
  pcall(function()
    if not WindUI then return end
    if WindUI.ScreenGui then WindUI.ScreenGui.Enabled = true end
    if WindUI.NotificationGui then WindUI.NotificationGui.Enabled = true end
    if WindUI.DropdownGui then WindUI.DropdownGui.Enabled = true end
    if WindUI.TooltipGui then WindUI.TooltipGui.Enabled = true end
  end)
  pcall(function()
    if not Window then return end
    if Window.UIElements and Window.UIElements.Main then
      Window.UIElements.Main.Visible = false
    end
    Window.Closed = true
    Window:Open()
    pcall(function() WindUI:ToggleAcrylic(false) end)
  end)
  task.delay(0.2, function()
    if not IsRunActive() then return end
    pcall(function() WindUI:ToggleAcrylic(false) end)
  end)
  task.delay(0.8, function()
    if not IsRunActive() then return end
    pcall(function()
      local root = Window and Window.UIElements and Window.UIElements.Main
      if not root or not root.Visible or root.AbsoluteSize.Y < 8 then return end
      for _, c in ipairs(root:GetDescendants()) do
        if c:IsA("ImageLabel") and c.Visible and c.Image ~= "" and not c.IsLoaded then
          local img = c.Image
          if tostring(img):sub(1, 10) == "rbxasset://" then
            c.Image = ""
            task.wait()
            c.Image = img
            if Content and Content.fromUri then c.ImageContent = Content.fromUri(img) end
            c.ImageTransparency = 0
          end
        end
      end
    end)
  end)
end
pcall(function()
  if Window then
    Window.Closed = true
    if Window.UIElements and Window.UIElements.Main then Window.UIElements.Main.Visible = false end
  end
end)
task.spawn(function()
  while IsRunActive() do
    if windowReady and not bgLoadFailed then break end
    local main = Window and Window.UIElements and Window.UIElements.Main
    if not windowReady and main and main.Visible then main.Visible = false end
    pcall(function() WindUI:ToggleAcrylic(false) end)
    task.wait(0.03)
  end
end)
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
          local keep = false
          pcall(function()
            keep = c:FindFirstChildOfClass("UICorner") ~= nil and c.ScaleType == Enum.ScaleType.Crop and c.Size == UDim2.new(1, 0, 1, 0)
          end)
          if not keep then
            c.Image = "" c.ImageTransparency = 1 c.Visible = false
          end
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
  pcall(function()
    local main = Window.UIElements.Main
    if not main then return end
    if not main:FindFirstChildOfClass("UICorner") then
      local rc = Instance.new("UICorner")
      rc.CornerRadius = UDim.new(0, 20)
      rc.Parent = main
    end
    if not main:FindFirstChild("GlassRim") then
      local st = Instance.new("UIStroke")
      st.Name = "GlassRim"
      st.Color = Color3.fromHex("#A8D8FF")
      st.Transparency = 0.84
      st.Thickness = 1.2
      st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
      st.Parent = main
    end
    if not main:FindFirstChild("ClickShield") then
      local shield = Instance.new("TextButton")
      shield.Name = "ClickShield"
      shield.Position = UDim2.new(0, 0, 0, 0)
      shield.Size = UDim2.new(1, 0, 1, 0)
      shield.BackgroundTransparency = 1
      shield.Text = ""
      shield.AutoButtonColor = false
      shield.Selectable = false
      shield.Active = true
      shield.ZIndex = 50
      shield.Parent = main
      pcall(function()
        shield.InputSink = Enum.InputSink.All
      end)
      TrackConn(shield.TouchTap:Connect(function() end))
      TrackConn(shield.TouchPan:Connect(function() end))
      local dragging, dragStart, startPos = false, nil, nil
      TrackConn(shield.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
          dragging = true
          dragStart = input.Position
          startPos = main.Position
        end
      end))
      TrackConn(UserInputService.InputChanged:Connect(MarkOwnFn(function(input)
        if not dragging then return end
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
          local delta = input.Position - dragStart
          main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
      end)))
      TrackConn(UserInputService.InputEnded:Connect(MarkOwnFn(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
          if dragging then
            dragging = false
            pcall(function() Window.Position = main.Position end)
          end
        end
      end)))
    end
    local content = main:FindFirstChild("Main")
    local topbar = content and content:FindFirstChild("Topbar")
    if topbar then
      topbar.Active = true
    end
    pcall(function()
      main.InputSink = Enum.InputSink.All
    end)
  end)
  pcall(function()
    local cdDist = setmetatable({}, { __mode = "k" })
    local suppressed = false
    local releaseToken = 0
    local touchInWindow = false
    local function ApplySuppress()
      suppressed = true
      for cd in pairs(cdDist) do
        if cd and cd.Parent then
          pcall(function() cd.MaxActivationDistance = 0 end)
        end
      end
    end
    local function ReleaseSuppress()
      suppressed = false
      for cd, dist in pairs(cdDist) do
        if cd and cd.Parent then
          pcall(function()
            if cd.MaxActivationDistance == 0 then
              cd.MaxActivationDistance = dist
            end
          end)
        end
      end
    end
    local function CollectCD(obj)
      if not obj:IsA("ClickDetector") then return end
      local ok, d = pcall(function() return obj.MaxActivationDistance end)
      cdDist[obj] = (ok and type(d) == "number") and d or 32
      if suppressed then
        pcall(function() obj.MaxActivationDistance = 0 end)
      end
    end
    for _, d in ipairs(workspace:GetDescendants()) do
      if d:IsA("ClickDetector") then CollectCD(d) end
    end
    TrackConn(workspace.DescendantAdded:Connect(function(d)
      if d:IsA("ClickDetector") then CollectCD(d) end
    end))
    local function WindowContains(pos)
      local ok, res = pcall(function()
        if Window.Closed then return false end
        local m = Window.UIElements.Main
        if not m or not m.Visible then return false end
        local ap = m.AbsolutePosition
        local as = m.AbsoluteSize
        if as.X <= 0 or as.Y <= 0 then return false end
        return pos.X >= ap.X - 2 and pos.X <= ap.X + as.X + 2 and pos.Y >= ap.Y - 2 and pos.Y <= ap.Y + as.Y + 2
      end)
      return ok and res == true
    end
    local function SuppressTap()
      releaseToken = releaseToken + 1
      ApplySuppress()
      local token = releaseToken
      task.delay(0.45, function()
        if token ~= releaseToken then return end
        ReleaseSuppress()
      end)
    end
    TrackConn(UserInputService.InputBegan:Connect(MarkOwnFn(function(input)
      if input.UserInputType ~= Enum.UserInputType.Touch and input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
      local p = input.Position
      if WindowContains(Vector2.new(p.X, p.Y)) then
        touchInWindow = true
        releaseToken = releaseToken + 1
        ApplySuppress()
      end
    end)))
    TrackConn(UserInputService.InputEnded:Connect(MarkOwnFn(function(input)
      if input.UserInputType ~= Enum.UserInputType.Touch and input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
      if not touchInWindow then return end
      touchInWindow = false
      SuppressTap()
    end)))
  end)
  pcall(function()
    local side = Window.UIElements.SideBarContainer
    if side and not side:FindFirstChild("GlassSurface") then
      local g = Instance.new("Frame")
      g.Name = "GlassSurface"
      g.Position = UDim2.new(0, 3, 0, 4)
      g.Size = UDim2.new(1, -6, 1, -8)
      g.BackgroundColor3 = Color3.fromHex("#0D1E33")
      g.BackgroundTransparency = 0.46
      g.BorderSizePixel = 0
      g.ZIndex = 0
      g.Active = false
      g.Parent = side
      local c = Instance.new("UICorner")
      c.CornerRadius = UDim.new(0, 16)
      c.Parent = g
      local s = Instance.new("UIStroke")
      s.Color = Color3.fromHex("#9BD7FF")
      s.Transparency = 0.86
      s.Thickness = 1
      s.Parent = g
    end
  end)
  pcall(function()
    local main = Window.UIElements.Main
    local content = main and main:FindFirstChild("Main")
    local top = content and content:FindFirstChild("Topbar")
    if top and not top:FindFirstChild("GlassHairline") then
      local line = Instance.new("Frame")
      line.Name = "GlassHairline"
      line.Position = UDim2.new(0, 16, 1, -1)
      line.Size = UDim2.new(1, -32, 0, 1)
      line.BackgroundColor3 = Color3.fromHex("#A8D8FF")
      line.BackgroundTransparency = 0.84
      line.BorderSizePixel = 0
      line.ZIndex = 60
      line.Active = false
      line.Parent = top
    end
  end)
end)
do
local HD_W, HD_H = 512, 380
local HD_COLS, HD_PER, HD_COUNT = 2, 4, 20
local HD_TIME = 0.0733
local HD_B64 = {
  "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",
}
local HD_PATHS = {}
for i = 1, #HD_B64 do HD_PATHS[i] = Folder .. "/live_bg_v3s_hd_" .. i .. ".jpg" end
local function DecodeBase64(data)
  local alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
  local lookup = {}
  for i = 1, 64 do lookup[alphabet:sub(i, i)] = i - 1 end
  local out = {}
  local n = 0
  local acc = 0
  local bits = 0
  for i = 1, #data do
    local c = data:sub(i, i)
    if c == "=" then break end
    local v = lookup[c]
    if v then
      acc = acc * 64 + v
      bits = bits + 6
      if bits >= 8 then
        bits = bits - 8
        local pow = 2 ^ bits
        n = n + 1
        out[n] = string.char(math.floor(acc / pow) % 256)
        acc = acc % pow
      end
    end
  end
  return table.concat(out)
end
pcall(function()
  if typeof(isfile) == "function" and typeof(delfile) == "function" then
    for _, p in ipairs({ Folder .. "/assets/.pJDilEYkqS.png", Folder .. "/assets/.T1h1BSUT4L.png", Folder .. "/live_bg_sheet.png", Folder .. "/live_bg_sheet_v2.png", Folder .. "/live_bg_sprite.jpg", Folder .. "/live_bg_video.webm", Folder .. "/live_bg_sprite_v2.jpg", Folder .. "/live_bg_sprite_v3.jpg", Folder .. "/live_bg_v4_1.jpg", Folder .. "/live_bg_v4_2.jpg", Folder .. "/live_bg_v4_3.jpg", Folder .. "/live_bg_v4_4.jpg", Folder .. "/live_bg_hd_1.jpg", Folder .. "/live_bg_hd_2.jpg", Folder .. "/live_bg_hd_3.jpg", Folder .. "/live_bg_hd_4.jpg", Folder .. "/live_bg_hd_5.jpg", Folder .. "/live_bg_hd_6.jpg", Folder .. "/live_bg_hd_7.jpg", Folder .. "/live_bg_hd_8.jpg", Folder .. "/live_bg_hd_9.jpg", Folder .. "/live_bg_hd_10.jpg", Folder .. "/live_bg_hd_11.jpg", Folder .. "/live_bg_hd_12.jpg", Folder .. "/live_bg_hd_13.jpg", Folder .. "/live_bg_hd_14.jpg", Folder .. "/live_bg_hd_15.jpg", Folder .. "/live_bg_hd_16.jpg", Folder .. "/live_bg_v1_low_1.jpg", Folder .. "/live_bg_v1_low_2.jpg", Folder .. "/live_bg_v1_low_3.jpg", Folder .. "/live_bg_v1_low_4.jpg", Folder .. "/live_bg_v1_hd_1.jpg", Folder .. "/live_bg_v1_hd_2.jpg", Folder .. "/live_bg_v1_hd_3.jpg", Folder .. "/live_bg_v1_hd_4.jpg", Folder .. "/live_bg_v1_hd_5.jpg", Folder .. "/live_bg_v1_hd_6.jpg", Folder .. "/live_bg_v1_hd_7.jpg", Folder .. "/live_bg_v1_hd_8.jpg", Folder .. "/live_bg_v1_hd_9.jpg", Folder .. "/live_bg_v1_hd_10.jpg", Folder .. "/live_bg_v1_hd_11.jpg", Folder .. "/live_bg_v1_hd_12.jpg", Folder .. "/live_bg_v1_hd_13.jpg", Folder .. "/live_bg_v1_hd_14.jpg", Folder .. "/live_bg_v1_hd_15.jpg", Folder .. "/live_bg_v1_hd_16.jpg", Folder .. "/live_bg_v1_hd_17.jpg", Folder .. "/live_bg_v1_hd_18.jpg", Folder .. "/live_bg_v1_hd_19.jpg", Folder .. "/live_bg_v1_hd_20.jpg" }) do
      if isfile(p) then delfile(p) end
    end
    for _, tag in ipairs({ "v1s", "v2s" }) do
      for i = 1, 10 do
        local p = Folder .. "/live_bg_" .. tag .. "_hd_" .. i .. ".jpg"
        if isfile(p) then delfile(p) end
      end
    end
  end
end)
pcall(function()
  if typeof(listfiles) ~= "function" or typeof(delfile) ~= "function" then return end
  local keep = {}
  local function KeepName(path)
    local n = tostring(path):match("([^/\\]+)$")
    if n then keep[n] = true end
  end
  for i = 1, #HD_PATHS do KeepName(HD_PATHS[i]) end
  KeepName(AssetInit.ICON_PATH)
  KeepName(AssetInit.BADGE_PATH)
  local okList, items = pcall(listfiles, Folder)
  if not okList or type(items) ~= "table" then return end
  for _, f in ipairs(items) do
    local full = tostring(f)
    local base = full:match("([^/\\]+)$") or full
    if not keep[base] and (base:match("^live_bg_.*%.jpg$") or base:match("^xfqUI.*%.jpg$") or base:match("^verified_badge.*%.png$")) then
      if not string.find(full, "/") and not string.find(full, "\\") then full = Folder .. "/" .. full end
      pcall(delfile, full)
    end
  end
end)
task.spawn(function()
  while (not Window or not Window.UIElements or not Window.UIElements.Main) and IsRunActive() do task.wait(0.1) end
  if not IsRunActive() then return end
  while not uiReady and IsRunActive() do task.wait(0.05) end
  if not IsRunActive() then return end
  local function IsBgJpeg(data)
    return typeof(data) == "string" and #data > 50000 and data:sub(1, 2) == string.char(255, 216)
  end
  local function FileHas(path, validator)
    if typeof(isfile) ~= "function" or typeof(readfile) ~= "function" then return false, nil end
    local exists = false
    pcall(function() exists = isfile(path) end)
    if not exists then return false, nil end
    local ok, data = pcall(readfile, path)
    if ok and validator(data) then return true, data end
    return false, nil
  end
  local bgNeed = {}
  for i = 1, #HD_PATHS do
    if not FileHas(HD_PATHS[i], IsBgJpeg) then bgNeed[#bgNeed + 1] = i end
  end
  local iconOk, iconData = FileHas(AssetInit.ICON_PATH, AssetInit.IsJpeg)
  if not iconOk and typeof(writefile) == "function" then
    local okDec, body = pcall(DecodeBase64, ICON_B64)
    if okDec and AssetInit.IsJpeg(body) and body:sub(-2) == string.char(255, 217) then
      local okW = pcall(writefile, AssetInit.ICON_PATH, body)
      if okW then
        local okR, got = pcall(readfile, AssetInit.ICON_PATH)
        if okR and got == body then iconOk = true iconData = body end
      end
    end
  end
  local legacyExists = false
  if typeof(isfile) == "function" then pcall(function() legacyExists = isfile(AssetInit.LEGACY_ICON_PATH) end) end
  if legacyExists then
    if not iconOk then
      local legacyOk, legacyData = FileHas(AssetInit.LEGACY_ICON_PATH, AssetInit.IsJpeg)
      if legacyOk and typeof(writefile) == "function" then
        local okW = pcall(writefile, AssetInit.ICON_PATH, legacyData)
        if not okW then
          pcall(function()
            if typeof(delfile) == "function" and typeof(isfile) == "function" and isfile(AssetInit.ICON_PATH) then delfile(AssetInit.ICON_PATH) end
          end)
          okW = pcall(writefile, AssetInit.ICON_PATH, legacyData)
        end
        if okW then iconOk = true iconData = legacyData end
      end
    end
    if iconOk and typeof(delfile) == "function" then pcall(delfile, AssetInit.LEGACY_ICON_PATH) end
  end
  local badgeOk = FileHas(AssetInit.BADGE_PATH, AssetInit.IsPngData)
  local needIcon = not iconOk
  local needBadge = not badgeOk
  local hadInit = (#bgNeed > 0) or needIcon or needBadge
  local initParent = nil
  pcall(function()
    local okH, hui = pcall(function() return gethui and gethui() or nil end)
    initParent = (okH and hui) or game:GetService("CoreGui")
    local oldPop = initParent:FindFirstChild("GrjzBgInit")
    if oldPop then oldPop:Destroy() end
  end)
  local function MakeInitPopup()
    local parent = initParent
    if not parent then return nil end
    local gui = Instance.new("ScreenGui")
    gui.Name = "GrjzBgInit"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 2000000000
    local box = Instance.new("Frame")
    box.AnchorPoint = Vector2.new(0.5, 0.5)
    box.Position = UDim2.new(0.5, 0, 0.5, 0)
    box.Size = UDim2.new(0, 250, 0, 74)
    box.BackgroundColor3 = Color3.fromRGB(12, 26, 44)
    box.BackgroundTransparency = 0.04
    box.BorderSizePixel = 0
    box.Active = true
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 16)
    corner.Parent = box
    local stroke = Instance.new("UIStroke")
    stroke.Thickness = 1
    stroke.Color = Color3.fromRGB(90, 150, 220)
    stroke.Transparency = 0.45
    stroke.Parent = box
    local title = Instance.new("TextLabel")
    title.BackgroundTransparency = 1
    title.Size = UDim2.new(1, 0, 0, 32)
    title.Position = UDim2.new(0, 0, 0, 8)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 17
    title.TextColor3 = Color3.fromRGB(235, 245, 255)
    title.Text = "正在初始化"
    title.Parent = box
    local sub = Instance.new("TextLabel")
    sub.BackgroundTransparency = 1
    sub.Size = UDim2.new(1, 0, 0, 22)
    sub.Position = UDim2.new(0, 0, 0, 40)
    sub.Font = Enum.Font.Gotham
    sub.TextSize = 13
    sub.TextColor3 = Color3.fromRGB(160, 190, 220)
    sub.Text = "预计剩余约 2 秒"
    sub.Parent = box
    box.Parent = gui
    gui.Parent = parent
    return {
      set = function(text) if sub and sub.Parent then sub.Text = text end end,
      destroy = function() pcall(function() gui:Destroy() end) end,
    }
  end
  local function FailBackground()
    bgLoadFailed = true
    pcall(function()
      local root = Window and Window.UIElements and Window.UIElements.Main
      local bg = root and (root:FindFirstChild("Background") or root)
      if bg then
        for _, c in ipairs(bg:GetChildren()) do
          if c:IsA("ImageLabel") and c.Name ~= "Blur" then
            c.Visible = false
            pcall(function() c.Image = "" end)
            if string.find(c.Name, "Live") or string.find(c.Name, "Bg") then
              pcall(function() c:Destroy() end)
            end
          end
        end
      end
    end)
  end
  local totalSteps = #bgNeed + (needIcon and 1 or 0) + (needBadge and 1 or 0)
  local initPop = nil
  if hadInit then
    task.wait(0.12)
    initPop = MakeInitPopup()
    if initPop then
      initPop.set("预计剩余约 " .. math.max(1, math.ceil(totalSteps * 0.4)) .. " 秒")
    end
  end
  local doneSteps = 0
  local avgTime = nil
  local function StepDone(t0)
    local spent = os.clock() - t0
    avgTime = avgTime and (avgTime * 0.55 + spent * 0.45) or spent
    doneSteps = doneSteps + 1
    if initPop and doneSteps < totalSteps then
      local remain = math.max(1, math.ceil((avgTime or 0.25) * (totalSteps - doneSteps)))
      initPop.set("预计剩余约 " .. remain .. " 秒")
    end
    task.wait(0.02)
  end
  if needIcon then
    if not IsRunActive() then if initPop then initPop.destroy() end return end
    local t0 = os.clock()
    local data = AssetInit.DownloadRaw(AssetInit.ICON_URL)
    if data and AssetInit.IsJpeg(data) and typeof(writefile) == "function" then
      local okW = pcall(writefile, AssetInit.ICON_PATH, data)
      if not okW then
        pcall(function()
          if typeof(delfile) == "function" and typeof(isfile) == "function" and isfile(AssetInit.ICON_PATH) then delfile(AssetInit.ICON_PATH) end
        end)
        okW = pcall(writefile, AssetInit.ICON_PATH, data)
      end
      if okW then iconOk = true iconData = data end
    end
    StepDone(t0)
  end
  if needBadge then
    if not IsRunActive() then if initPop then initPop.destroy() end return end
    local t0 = os.clock()
    local data = AssetInit.DownloadRaw(AssetInit.BADGE_URL)
    if data and AssetInit.IsPngData(data) and typeof(writefile) == "function" then
      local okW = pcall(writefile, AssetInit.BADGE_PATH, data)
      if not okW then
        pcall(function()
          if typeof(delfile) == "function" and typeof(isfile) == "function" and isfile(AssetInit.BADGE_PATH) then delfile(AssetInit.BADGE_PATH) end
        end)
        okW = pcall(writefile, AssetInit.BADGE_PATH, data)
      end
      if okW then badgeOk = true end
    end
    StepDone(t0)
  end
  if iconOk then
    local id = AssetInit.LoadBallIconAsset()
    if id then
      AssetInit.iconAsset = id
      if AssetInit.ballRef then AssetInit.ApplyBallImage(AssetInit.ballRef, AssetInit.iconAsset) end
    end
  end
  local failed = false
  for k, idx in ipairs(bgNeed) do
    if not IsRunActive() then if initPop then initPop.destroy() end return end
    local t0 = os.clock()
    local okDec, body = pcall(DecodeBase64, HD_B64[idx])
    local okW = false
    if okDec and IsBgJpeg(body) and typeof(writefile) == "function" then
      okW = pcall(writefile, HD_PATHS[idx], body)
      if not okW then
        pcall(function()
          if typeof(delfile) == "function" and typeof(isfile) == "function" and isfile(HD_PATHS[idx]) then delfile(HD_PATHS[idx]) end
        end)
        okW = pcall(writefile, HD_PATHS[idx], body)
      end
    end
    if not okW then failed = true break end
    StepDone(t0)
  end
  local bgPrepared = #bgNeed > 0 and not failed
  if failed then
    if initPop then
      initPop.set("背景初始化失败")
      task.wait(1.5)
      initPop.destroy()
    end
    FailBackground()
    ShowMainWindow()
    return
  end
  local ids = {}
  local okAll = true
  for i = 1, #HD_PATHS do
    local okFile = typeof(isfile) == "function" and isfile(HD_PATHS[i])
    local okA, id = false, nil
    if okFile and typeof(getcustomasset) == "function" then
      okA, id = pcall(getcustomasset, HD_PATHS[i])
    end
    if okA and typeof(id) == "string" and id ~= "" then
      ids[i] = id
    else
      okAll = false
      break
    end
  end
  if not okAll then
    if initPop then initPop.destroy() end
    FailBackground()
    ShowMainWindow()
    return
  end  local root = Window.UIElements.Main
  local bg = root:FindFirstChild("Background") or root
  for i = 1, 4 do
    local oldLow = bg:FindFirstChild("LiveSpriteBg" .. i)
    if oldLow then pcall(function() oldLow:Destroy() end) end
  end
  local oldMini = bg:FindFirstChild("LiveSpriteBg")
  if oldMini then pcall(function() oldMini:Destroy() end) end
  local hdLabels = {}
  for i = 1, #ids do
    local label = bg:FindFirstChild("LiveHdBg" .. i)
    if not label then
      label = Instance.new("ImageLabel")
      label.Name = "LiveHdBg" .. i
      label.BackgroundTransparency = 1
      label.BorderSizePixel = 0
      label.Size = UDim2.new(1, 0, 1, 0)
      label.Position = UDim2.new(0, 0, 0, 0)
      label.ScaleType = Enum.ScaleType.Crop
      label.ZIndex = 1
      label.Active = false
      local corner = Instance.new("UICorner")
      corner.CornerRadius = UDim.new(0, 20)
      corner.Parent = label
      label.Parent = bg
    end
    label.Image = ids[i]
    label.ImageTransparency = 0
    label.ImageRectSize = Vector2.new(HD_W, HD_H)
    label.ImageRectOffset = Vector2.new(0, 0)
    label.ZIndex = 1
    label.Visible = false
    hdLabels[i] = label
  end
  local function WrapSheet(s)
    local n = #hdLabels
    return ((s - 1) % n) + 1
  end
  local lastSheet = 0
  local function ShowAround(sheetIdx)
    if sheetIdx == lastSheet then return end
    lastSheet = sheetIdx
    local keep = {}
    keep[WrapSheet(sheetIdx - 1)] = 1
    keep[WrapSheet(sheetIdx + 1)] = 2
    keep[WrapSheet(sheetIdx + 2)] = 3
    keep[sheetIdx] = 4
    for i = 1, #hdLabels do
      local lb = hdLabels[i]
      if lb then
        if keep[i] then
          lb.ZIndex = keep[i]
          lb.Visible = true
        else
          lb.Visible = false
        end
      end
    end
  end
  if bgPrepared then
    local preloaded = false
    task.spawn(function()
      pcall(function() game:GetService("ContentProvider"):PreloadAsync(hdLabels) end)
      preloaded = true
    end)
    local tWarm = os.clock()
    while not preloaded and os.clock() - tWarm < 12 do task.wait(0.1) end
    task.wait(0.18)
    ShowAround(1)
  else
    ShowAround(1)
  end
  if initPop then
    initPop.set("预计剩余约 1 秒")
    task.wait(0.05)
    initPop.destroy()
    initPop = nil
  end
  ShowMainWindow()
  local frameIndex = 0
  local acc = 0
  local conn2
  conn2 = TrackConn(game:GetService("RunService").RenderStepped:Connect(function(dt)
    local alive = false
    for i = 1, #hdLabels do
      if hdLabels[i] and hdLabels[i].Parent then alive = true break end
    end
    if not IsRunActive() or not Window or Window.Destroyed or not alive then
      if conn2 then conn2:Disconnect() conn2 = nil end
      return
    end
    if Window.Closed then return end
    acc = acc + dt
    if acc < HD_TIME then return end
    acc = acc % HD_TIME
    frameIndex = (frameIndex + 1) % HD_COUNT
    local sheetIdx = math.floor(frameIndex / HD_PER) + 1
    local localIdx = frameIndex % HD_PER
    ShowAround(sheetIdx)
    local cur = hdLabels[sheetIdx]
    if cur then
      cur.ImageRectOffset = Vector2.new((localIdx % HD_COLS) * HD_W, math.floor(localIdx / HD_COLS) * HD_H)
    end
  end))
end)
end
do
local function LoadVerifiedBadgeAsset()
  if typeof(getcustomasset) ~= "function" then return nil end
  local ok, id = pcall(getcustomasset, AssetInit.BADGE_PATH)
  if ok and id ~= nil and id ~= false and tostring(id) ~= "" and tostring(id) ~= "nil" then return tostring(id) end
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
  while not windowReady and IsRunActive() do task.wait(0.1) end
  if not IsRunActive() then return end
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
local BALL_SIZE = SettingsStore.BallSize
local ballGui = Instance.new("ScreenGui")
ballGui.Name = RandomName()
ballGui.ResetOnSpawn = false
ballGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ballGui.IgnoreGuiInset = true
ballGui.Enabled = false
pcall(function() ballGui.Parent = game:GetService("CoreGui") end)
if not ballGui.Parent then
  ballGui.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
end
pcall(function() if getgenv then getgenv().AnimeBall = ballGui end end)
ballGuiRef = ballGui
MarkUI(ballGui)
local ball = Instance.new("ImageLabel")
ball.Name = "Ball"
ball.Size = UDim2.fromOffset(BALL_SIZE, BALL_SIZE)
ball.Position = UDim2.new(0, 30, 0.5, -BALL_SIZE / 2)
ball.BackgroundColor3 = Color3.fromHex("#0f0f1a")
ball.BackgroundTransparency = 0.05
ball.Image = AssetInit.DEFAULT_BALL_ICON
ball.ImageTransparency = 0
ball.ImageColor3 = Color3.new(1, 1, 1)
ball.ScaleType = Enum.ScaleType.Crop
ball.ZIndex = 10
ball.Active = true
ball.Parent = ballGui
AssetInit.ballRef = ball
local ballCorner = Instance.new("UICorner")
ballCorner.CornerRadius = SettingsStore.Corner(SettingsStore.BallShape)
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
pulseCorner.CornerRadius = SettingsStore.Corner(SettingsStore.BallShape)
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
TrackConn(UserInputService.InputChanged:Connect(MarkOwnFn(function(input)
  if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
    local delta = input.Position - dragStart
    if math.abs(delta.X) > 3 or math.abs(delta.Y) > 3 then hasDragged = true end
    ball.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    UpdatePulsePosition()
  end
end)))
TrackConn(UserInputService.InputEnded:Connect(MarkOwnFn(function(input)
  if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
    if dragging then
      dragging = false
      UserInputService.MouseBehavior = originalMouseBehavior
      if not hasDragged and clickStartPos then
        local moved = (input.Position - clickStartPos).Magnitude
        local elapsed = tick() - clickStartTime
        if moved < 8 and elapsed < 0.5 and windowReady then
          if Window.Closed then
            Window:Open()
            pcall(function() WindUI:ToggleAcrylic(false) end)
          else
            Window:Close()
          end
        end
      end
      clickStartPos = nil
    end
  end
end)))
task.spawn(function()
  while (not Window or not Window.TabModule) and IsRunActive() do task.wait(0.1) end
  if not IsRunActive() then return end
  task.wait(0.4)
  if not IsRunActive() then return end
  local tabModule = Window.TabModule
  local function HideTab(tab)
    local ui = tab and tab.UIElements
    local main = ui and ui.Main
    if not main then return end
    if main.ImageTransparency ~= 1 then main.ImageTransparency = 1 end
    if main.Frame and main.Frame.ImageTransparency ~= 1 then main.Frame.ImageTransparency = 1 end
    if main.Outline and main.Outline.ImageTransparency ~= 1 then main.Outline.ImageTransparency = 1 end
  end
  local function EnforceTabs()
    if not tabModule or not tabModule.Tabs then return end
    for _, tab in pairs(tabModule.Tabs) do
      if tab.Selected ~= true then
        HideTab(tab)
      end
    end
  end
  if not tabModule.__grjzTabPatched then
    tabModule.__grjzTabPatched = true
    local rawSelect = tabModule.SelectTab
    if typeof(rawSelect) == "function" then
      tabModule.SelectTab = function(self, idx)
        rawSelect(self, idx)
        pcall(EnforceTabs)
        task.delay(0.18, function() pcall(EnforceTabs) end)
      end
    end
  end
  task.spawn(function()
    while Window and not Window.Destroyed and IsRunActive() do
      task.wait(0.05)
      pcall(EnforceTabs)
    end
  end)
end)
local MainTab = Window:Tab({ Title = "信息", Icon = "home" })
local lblPoints = MainTab:Paragraph({ Title = "当前积分" })
local lblRobux = MainTab:Paragraph({ Title = "总取出 rubux" })
local lblDaily = MainTab:Paragraph({ Title = "今日已取出" })
local lblStatus = MainTab:Paragraph({ Title = "状态" })
local lblPing = MainTab:Paragraph({ Title = "Ping" })
local lblRegion = MainTab:Paragraph({ Title = "加速地区" })
local lblJobId = MainTab:Paragraph({ Title = "服务器 ID" })
MainTab:Paragraph({ Title = "提示", Desc = "双击服务器 ID 即可复制" })
local joinServerText = ""
local joinServerRunning = false
local joinServerInput = MainTab:Input({
  Title = "加入服务器",
  Desc = "输入服务器 ID 即可进行传送对应的服务器",
  Placeholder = "",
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
  local lastTapTime = 0
  for _, obj in ipairs(targets) do
    pcall(function() obj.Active = true end)
    TrackConn(obj.InputBegan:Connect(function(input)
      if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        local now = os.clock()
        if lastTapTime > 0 and now - lastTapTime >= 0.08 and now - lastTapTime <= 0.5 then
          lastTapTime = 0
          CopyJobId()
        else
          lastTapTime = now
        end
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
task.spawn(function()
  local pingUrl = "https://www.roblox.com/robots.txt"
  pcall(function() lblPing:SetDesc("测量中…") end)
  local statsPing = nil
  pcall(function()
    local stats = game:GetService("Stats")
    statsPing = stats.Network.ServerStatsItem["Data Ping"]
  end)
  local function ReadNativePing()
    if statsPing then
      local ok, v = pcall(function() return tonumber(statsPing:GetValue()) end)
      if ok and v and v > 0 and v < 60000 then return v end
    end
    if player and type(player.GetNetworkPing) == "function" then
      local ok, v = pcall(function() return tonumber(player:GetNetworkPing()) end)
      if ok and v and v > 0 and v < 60 then return v * 1000 end
    end
    return nil
  end
  local function RequestPing()
    local t0 = os.clock()
    local ok = pcall(function()
      local opts = { Url = pingUrl, Method = "GET" }
      if type(request) == "function" then
        return request(opts)
      elseif type(http_request) == "function" then
        return http_request(opts)
      elseif syn and type(syn.request) == "function" then
        return syn.request(opts)
      else
        return game:HttpGet(pingUrl)
      end
    end)
    if not ok then return nil end
    return (os.clock() - t0) * 1000
  end
  local emptyReads = 0
  local httpMode = false
  while IsRunActive() do
    if not player or not player.Parent then break end
    local ms = ReadNativePing()
    if ms then
      emptyReads = 0
      httpMode = false
    else
      emptyReads += 1
      if emptyReads >= 8 then httpMode = true end
      if httpMode then ms = RequestPing() end
    end
    if not IsRunActive() then break end
    if ms and ms >= 0 then
      pcall(function() lblPing:SetDesc(string.format("%.0f ms", ms)) end)
    end
    task.wait(httpMode and 0.75 or 0.2)
  end
end)
task.spawn(function()
  local regionNames = {
    HK = "香港", MO = "澳门", TW = "台湾", CN = "中国", JP = "日本", SG = "新加坡",
    KR = "韩国", US = "美国", GB = "英国", CA = "加拿大", AU = "澳大利亚",
    DE = "德国", FR = "法国", NL = "荷兰", MY = "马来西亚", TH = "泰国",
    VN = "越南", PH = "菲律宾", ID = "印度尼西亚", IN = "印度", RU = "俄罗斯",
    TR = "土耳其", BR = "巴西", AE = "阿联酋", CH = "瑞士", SE = "瑞典",
    FI = "芬兰", IT = "意大利", ES = "西班牙", PL = "波兰", IE = "爱尔兰",
    NZ = "新西兰", AR = "阿根廷", MX = "墨西哥", CL = "智利", ZA = "南非",
    SA = "沙特", IL = "以色列", AT = "奥地利", BE = "比利时", DK = "丹麦",
    NO = "挪威", CZ = "捷克", PT = "葡萄牙", RO = "罗马尼亚", UA = "乌克兰",
  }
  local endpoints = {
    "https://ipwho.is/",
    "https://ipinfo.io/json",
    "https://ip-api.com/json/?fields=status,country,countryCode,regionName,city&lang=zh-CN",
  }
  local function GetBody(url)
    local ok, res = pcall(function()
      local opts = { Url = url, Method = "GET" }
      if type(request) == "function" then
        return request(opts)
      elseif type(http_request) == "function" then
        return http_request(opts)
      elseif syn and type(syn.request) == "function" then
        return syn.request(opts)
      else
        return game:HttpGet(url)
      end
    end)
    if not ok or not res then return nil end
    local body = res
    if type(res) == "table" then body = res.Body or res.body end
    if type(body) ~= "string" or body == "" then return nil end
    return body
  end
  local function ReadRegion()
    for _, url in ipairs(endpoints) do
      local body = GetBody(url)
      if body then
        local ok, data = pcall(function()
          return game:GetService("HttpService"):JSONDecode(body)
        end)
        if ok and type(data) == "table" then
          local code = data.country_code or data.countryCode
          if not code and type(data.country) == "string" and #data.country == 2 then
            code = data.country
          end
          code = type(code) == "string" and string.upper(code) or nil
          local name = code and regionNames[code] or nil
          if not name and type(data.country) == "string" and #data.country > 2 then
            name = data.country
          end
          if not name and data.city then name = tostring(data.city) end
          if name and code then
            return string.format("%s (%s)", name, code)
          elseif name then
            return tostring(name)
          elseif code then
            return code
          end
        end
      end
    end
    return nil
  end
  pcall(function() lblRegion:SetDesc("检测中…") end)
  while IsRunActive() do
    if not player or not player.Parent then break end
    local regionText = ReadRegion()
    if not IsRunActive() then break end
    if regionText then
      pcall(function() lblRegion:SetDesc(regionText) end)
    else
      pcall(function() lblRegion:SetDesc("未识别") end)
    end
    for _ = 1, 30 do
      task.wait(1)
      if not IsRunActive() or not player or not player.Parent then break end
    end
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
local pianoVoices = {}
local pianoVoiceInfo = {}
local function KillPianoVoice(s, sendRelease)
  local info = pianoVoiceInfo[s]
  if not info then return end
  pianoVoiceInfo[s] = nil
  local idx = table.find(pianoVoices, s)
  if idx then table.remove(pianoVoices, idx) end
  if sendRelease and info.env and info.env.Connector then
    pcall(function() info.env.Connector:FireServer("release", info.n) end)
  end
  pcall(function() s:Stop() s:Destroy() end)
end
local function StopPiano()
  pianoPlaying = false
  pianoToken += 1
  for i = #pianoVoices, 1, -1 do
    KillPianoVoice(pianoVoices[i], true)
  end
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
local pianoHideKeys = true
local pianoShowRange = true
local pianoUnlockView = true
do
local pianoAssistHidden = {}
local pianoAssistStyled = {}
local pianoAssistGui = nil
local pianoAssistExit = nil
local pianoAssistActive = false
local pianoSeatActive = false
local pianoRange = 100
local pianoSource = nil
local pianoRangeConn = nil
local pianoRangeFolder = nil
local pianoRangeParts = {}
local pianoRangeKey = ""
local function PianoEnsureRangeListener()
  if pianoRangeConn then return end
  local connector = Workspace:FindFirstChild("GlobalPianoConnector")
  if connector and connector:IsA("RemoteEvent") then
    local ok, c = pcall(function()
      return connector.OnClientEvent:Connect(function(action, ...)
        if action ~= "play" then return end
        local a = { ... }
        if typeof(a[3]) == "Vector3" then pianoSource = a[3] end
        if type(a[4]) == "number" and a[4] > 0 then pianoRange = a[4] end
      end)
    end)
    if ok then pianoRangeConn = c end
  end
end
local function PianoDestroyRangeRing()
  if pianoRangeConn then pcall(function() pianoRangeConn:Disconnect() end); pianoRangeConn = nil end
  if pianoRangeFolder then pcall(function() pianoRangeFolder:Destroy() end); pianoRangeFolder = nil end
  pianoRangeParts = {}
  pianoRangeKey = ""
  pianoSource = nil
end
local function PianoEnsureRangeRing()
  if pianoRangeFolder then return end
  local old = Workspace:FindFirstChild("PianoAudibleRange")
  if old and old:IsA("Folder") then pcall(function() old:Destroy() end) end
  local f = Instance.new("Folder")
  f.Name = "PianoAudibleRange"
  for i = 1, 48 do
    local p = Instance.new("Part")
    p.Name = "Seg" .. i
    p.Anchored = true
    p.CanCollide = false
    p.CanQuery = false
    p.CanTouch = false
    p.CastShadow = false
    p.Material = Enum.Material.Neon
    p.Color = Color3.fromRGB(0, 255, 235)
    p.Transparency = 0
    p.Size = Vector3.new(0.46, 0.08, 1)
    p.Parent = f
    pianoRangeParts[i] = p
  end
  pianoRangeFolder = f
  pianoRangeKey = ""
end
local function PianoUpdateRangeRing(active)
  if not active or not pianoShowRange then
    if pianoRangeFolder and pianoRangeFolder.Parent then pianoRangeFolder.Parent = nil end
    return
  end
  PianoEnsureRangeListener()
  local char = player.Character
  local hum = char and char:FindFirstChildOfClass("Humanoid")
  local seat = hum and hum.SeatPart
  local root = char and char:FindFirstChild("HumanoidRootPart")
  local base = seat and seat.Position or (root and root.Position)
  if not base then
    if pianoRangeFolder and pianoRangeFolder.Parent then pianoRangeFolder.Parent = nil end
    return
  end
  local cx, cz = base.X, base.Z
  if pianoSource then
    local dx, dz = pianoSource.X - cx, pianoSource.Z - cz
    if dx * dx + dz * dz <= 900 then cx, cz = pianoSource.X, pianoSource.Z end
  end
  local filter = {}
  if char then filter[#filter + 1] = char end
  if seat then filter[#filter + 1] = seat end
  local pmodel = seat and seat:FindFirstAncestorOfClass("Model")
  if pmodel and pmodel ~= char then filter[#filter + 1] = pmodel end
  local rp = RaycastParams.new()
  rp.FilterType = Enum.RaycastFilterType.Exclude
  rp.FilterDescendantsInstances = filter
  local hit = Workspace:Raycast(Vector3.new(cx, base.Y + 8, cz), Vector3.new(0, -160, 0), rp)
  local fy = hit and (hit.Position.Y + 0.13) or (base.Y - 2.5)
  local radius = math.max(2, pianoRange * 0.974679434)
  local key = string.format("%.2f:%.2f:%.2f:%.2f", cx, cz, fy, radius)
  PianoEnsureRangeRing()
  if key ~= pianoRangeKey then
    pianoRangeKey = key
    local n = #pianoRangeParts
    local segLen = 2 * radius * math.sin(math.pi / n) * 1.08
    for i = 1, n do
      local a = (i - 1) / n * math.pi * 2
      local pos = Vector3.new(cx + math.cos(a) * radius, fy, cz + math.sin(a) * radius)
      local tangent = Vector3.new(-math.sin(a), 0, math.cos(a))
      local p = pianoRangeParts[i]
      p.Size = Vector3.new(0.46, 0.08, segLen)
      p.CFrame = CFrame.lookAt(pos, pos + tangent, Vector3.new(0, 1, 0))
    end
  end
  if pianoRangeFolder.Parent ~= Workspace then pianoRangeFolder.Parent = Workspace end
end
local function PianoAssistIsExitText(text)
  if type(text) ~= "string" or text == "" then return false end
  if string.find(text, "退出", 1, true) or string.find(text, "退格", 1, true) or string.find(text, "离开", 1, true) then return true end
  local low = string.lower(text)
  return string.find(low, "exit", 1, true) ~= nil or string.find(low, "leave", 1, true) ~= nil
end
local function PianoAssistFindExit(gui)
  local desc = gui:GetDescendants()
  for _, d in ipairs(desc) do
    if d:IsA("TextButton") then
      local ok, txt = pcall(function() return tostring(d.Text or "") end)
      if ok and PianoAssistIsExitText(txt) then return d end
    end
  end
  for _, d in ipairs(desc) do
    if d:IsA("TextLabel") then
      local ok, txt = pcall(function() return tostring(d.Text or "") end)
      if ok and PianoAssistIsExitText(txt) then
        local q = d.Parent
        while q and q ~= gui do
          if q:IsA("TextButton") or q:IsA("ImageButton") then return q end
          q = q.Parent
        end
        return d
      end
    end
  end
  return nil
end
local function PianoAssistRestoreUI()
  for d, v in pairs(pianoAssistHidden) do
    if d.Parent then pcall(function() d.Visible = v end) end
  end
  for d, rec in pairs(pianoAssistStyled) do
    if d.Parent then
      pcall(function()
        if rec.bg ~= nil then d.BackgroundTransparency = rec.bg end
        if rec.img ~= nil then d.ImageTransparency = rec.img end
        if rec.stroke ~= nil then d.Transparency = rec.stroke end
        if rec.visible ~= nil then d.Visible = rec.visible end
      end)
    end
  end
  pianoAssistHidden = {}
  pianoAssistStyled = {}
end
local function PianoAssistApply(gui, exitBtn)
  local keep = {}
  local anc = exitBtn
  while anc and anc ~= gui do
    keep[anc] = true
    anc = anc.Parent
  end
  for _, d in ipairs(gui:GetDescendants()) do
    if d:IsA("GuiObject") then
      local underExit = false
      local q = d
      while q and q ~= gui do
        if q == exitBtn then underExit = true break end
        q = q.Parent
      end
      if underExit then
        if d.Visible ~= true then pcall(function() d.Visible = true end) end
      elseif keep[d] then
        if not pianoAssistStyled[d] then
          local isImg = d:IsA("ImageLabel") or d:IsA("ImageButton")
          pianoAssistStyled[d] = { bg = d.BackgroundTransparency, visible = d.Visible, img = isImg and d.ImageTransparency or nil }
        end
        pcall(function()
          d.BackgroundTransparency = 1
          if d:IsA("ImageLabel") or d:IsA("ImageButton") then d.ImageTransparency = 1 end
          for _, c in ipairs(d:GetChildren()) do
            if c:IsA("UIStroke") then
              if not pianoAssistStyled[c] then pianoAssistStyled[c] = { stroke = c.Transparency } end
              c.Transparency = 1
            end
          end
        end)
      else
        if pianoAssistHidden[d] == nil then pianoAssistHidden[d] = d.Visible end
        if d.Visible ~= false then pcall(function() d.Visible = false end) end
      end
    end
  end
end
local function PianoAssistUnlock()
  local cam = Workspace.CurrentCamera
  if cam then
    pcall(function()
      if cam.CameraType ~= Enum.CameraType.Custom then cam.CameraType = Enum.CameraType.Custom end
      local char = player.Character
      local hum = char and char:FindFirstChildOfClass("Humanoid")
      if hum and cam.CameraSubject ~= hum then cam.CameraSubject = hum end
    end)
  end
  pcall(function()
    if player.CameraMode ~= Enum.CameraMode.Classic then player.CameraMode = Enum.CameraMode.Classic end
    if UserInputService.MouseBehavior ~= Enum.MouseBehavior.Default then UserInputService.MouseBehavior = Enum.MouseBehavior.Default end
  end)
end
PianoEnsureRangeListener()
local function PianoAssistStep()
  local pg = player:FindFirstChild("PlayerGui")
  local gui = pg and pg:FindFirstChild("PianoGui")
  local env = gui and FindPianoEnv() or nil
  local active = env and env.PlayingEnabled == true
  pianoSeatActive = active == true
  pcall(PianoUpdateRangeRing, active and gui ~= nil)
  if active and gui and pianoHideKeys then
    if pianoAssistGui ~= gui then
      PianoAssistRestoreUI()
      pianoAssistGui = gui
      pianoAssistExit = nil
    end
    if not pianoAssistExit or not pianoAssistExit.Parent then pianoAssistExit = PianoAssistFindExit(gui) end
    if pianoAssistExit then
      PianoAssistApply(gui, pianoAssistExit)
      pianoAssistActive = true
    end
  else
    if pianoAssistActive or pianoAssistGui then
      PianoAssistRestoreUI()
      pianoAssistGui = nil
      pianoAssistExit = nil
    end
    pianoAssistActive = false
  end
end
local pianoAssistRenderBound = false
pcall(function()
  TrackConn(RunService.RenderStepped:Connect(function()
    if pianoSeatActive and pianoUnlockView then PianoAssistUnlock() end
  end))
  pianoAssistRenderBound = true
end)
if not pianoAssistRenderBound then
  pcall(function()
    TrackConn(RunService.Heartbeat:Connect(function()
      if pianoSeatActive and pianoUnlockView then PianoAssistUnlock() end
    end))
  end)
end
task.spawn(function()
  while IsRunActive() do
    PianoAssistStep()
    task.wait(0.25)
  end
end)
TrackCleanup(function()
  local wasUnlocked = (pianoAssistActive or pianoSeatActive) and pianoUnlockView
  PianoAssistRestoreUI()
  PianoDestroyRangeRing()
  pianoAssistGui = nil
  pianoAssistExit = nil
  pianoAssistActive = false
  pianoSeatActive = false
  if wasUnlocked then PianoAssistUnlock() end
end)
end
TrackCleanup(StopPiano)
local mclB64 = table.concat({
  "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"
})
local mclEvents = nil
local function DecodeMclEvents()
  local alpha = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
  local amap = {}
  for i = 1, 64 do amap[alpha:sub(i, i)] = i - 1 end
  local bytes = {}
  local acc, accBits = 0, 0
  for i = 1, #mclB64, 4 do
    local c1 = amap[mclB64:sub(i, i)] or 0
    local c2 = amap[mclB64:sub(i + 1, i + 1)] or 0
    local c3 = amap[mclB64:sub(i + 2, i + 2)] or 0
    local c4 = amap[mclB64:sub(i + 3, i + 3)] or 0
    acc = acc * 64 + c1
    acc = acc * 64 + c2
    acc = acc * 64 + c3
    acc = acc * 64 + c4
    accBits = accBits + 24
    while accBits >= 8 do
      accBits = accBits - 8
      local pw = 2 ^ accBits
      local b = math.floor(acc / pw)
      acc = acc - b * pw
      bytes[#bytes + 1] = b
    end
  end
  local bp, bitBuf, bitN = 1, 0, 0
  local function readBits(n)
    while bitN < n do
      bitBuf = bitBuf * 256 + (bytes[bp] or 0)
      bp = bp + 1
      bitN = bitN + 8
    end
    local sh = bitN - n
    local pw = 2 ^ sh
    local v = math.floor(bitBuf / pw)
    bitBuf = bitBuf - v * pw
    bitN = sh
    return v
  end
  local events = {}
  local tSec = 0
  for i = 1, 2871 do
    local dm = readBits(12)
    local du = readBits(9)
    local note = readBits(6)
    local vel = readBits(7)
    tSec = tSec + dm / 1000
    local hold = math.max(du * 0.016, 0.35) + 0.18
    local v = 0.15 + (vel / 127) * 0.75
    local j = (((i * 37) % 13) - 6) * 0.002
    events[#events + 1] = { tSec + j, hold, note, v }
  end
  table.sort(events, function(a, b) return a[1] < b[1] end)
  return events
end
local function GetMclEvents()
  if not mclEvents then mclEvents = DecodeMclEvents() end
  return mclEvents
end
local function MakeMclPlayer(env)
  local folder = env.SoundFolder
  if not folder then return nil end
  local sounds = env.LocalSounds
  if type(sounds) ~= "table" or (#sounds ~= 1 and #sounds ~= 6) then
    sounds = { "78413131279275" }
  end
  local soundService = game:GetService("SoundService")
  local group = soundService:FindFirstChild("PianoSoundGroup")
  return function(rawNote, vel, hold)
    local n = math.floor(rawNote + 0.5)
    if n < 1 then n = 1 elseif n > 61 then n = 61 end
    local i12 = (n - 1) % 12 + 1
    local oct = math.ceil(n / 12)
    local single = #sounds == 1
    local s = Instance.new("Sound")
    s.Name = "MclNote_" .. n
    s.SoundId = "rbxassetid://" .. sounds[single and 1 or math.ceil(i12 / 2)]
    s.Volume = vel
    if group then pcall(function() s.SoundGroup = group end) end
    if single then
      s.PlaybackSpeed = 2 ^ ((n - 25) / 12)
      s.TimePosition = 0
    else
      s.PlaybackSpeed = 1
      s.TimePosition = (oct - 1) * 16 + 8 * (1 - i12 % 2) + (oct - 0.9) / 15
    end
    s.Parent = folder
    s:Play()
    pianoVoices[#pianoVoices + 1] = s
    pianoVoiceInfo[s] = { n = n, env = env }
    if #pianoVoices > 48 then
      KillPianoVoice(pianoVoices[1], true)
    end
    task.delay(math.max(0.08, hold), function()
      KillPianoVoice(s, true)
    end)
    if env.HighlightPianoKey then pcall(env.HighlightPianoKey, n, false) end
    if env.Connector then pcall(function() env.Connector:FireServer("play", n, false) end) end
  end
end
local truthB64 = table.concat({
  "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"
})
local truthEvents = nil
local function DecodeTruthEvents()
  local alpha = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
  local amap = {}
  for i = 1, 64 do amap[alpha:sub(i, i)] = i - 1 end
  local bytes = {}
  local acc, accBits = 0, 0
  for i = 1, #truthB64, 4 do
    local c1 = amap[truthB64:sub(i, i)] or 0
    local c2 = amap[truthB64:sub(i + 1, i + 1)] or 0
    local c3 = amap[truthB64:sub(i + 2, i + 2)] or 0
    local c4 = amap[truthB64:sub(i + 3, i + 3)] or 0
    acc = acc * 64 + c1
    acc = acc * 64 + c2
    acc = acc * 64 + c3
    acc = acc * 64 + c4
    accBits = accBits + 24
    while accBits >= 8 do
      accBits = accBits - 8
      local pw = 2 ^ accBits
      local b = math.floor(acc / pw)
      acc = acc - b * pw
      bytes[#bytes + 1] = b
    end
  end
  local bp, bitBuf, bitN = 1, 0, 0
  local function readBits(n)
    while bitN < n do
      bitBuf = bitBuf * 256 + (bytes[bp] or 0)
      bp = bp + 1
      bitN = bitN + 8
    end
    local sh = bitN - n
    local pw = 2 ^ sh
    local v = math.floor(bitBuf / pw)
    bitBuf = bitBuf - v * pw
    bitN = sh
    return v
  end
  local events = {}
  local tSec = 0
  for i = 1, 1580 do
    local dm = readBits(12)
    local du = readBits(9)
    local note = readBits(6)
    local vel = readBits(7)
    tSec = tSec + dm / 1000
    local hold = math.max(du * 0.016, 0.35) + 0.18
    local v = 0.15 + (vel / 127) * 0.75
    local j = (((i * 37) % 13) - 6) * 0.002
    events[#events + 1] = { tSec + j, hold, note, v }
  end
  table.sort(events, function(a, b) return a[1] < b[1] end)
  return events
end
local function GetTruthEvents()
  if not truthEvents then truthEvents = DecodeTruthEvents() end
  return truthEvents
end
local OpenPianoLibrary = (function()
  local CoreGui = game:GetService("CoreGui")
  local HttpService = game:GetService("HttpService")
  local UIS = UserInputService
  local CacheDir = Folder .. "/piano_cache"
  local LibraryFile = Folder .. "/piano_library.json"
  local excludeState = { ckey = true, easy = true, transpose = true, adapt = true }
  local metaCache = {}
  local function EventsDuration(events)
    if type(events) ~= "table" or #events == 0 then return 0 end
    local last = events[#events]
    return math.max(0, (tonumber(last[1]) or 0) + (tonumber(last[2]) or 0))
  end
  local function CaptureErr(tag, err)
    local msg = "[grjz " .. SCRIPT_VERSION .. "][ERR " .. tostring(tag) .. "] " .. tostring(err)
    CopyDiag(msg)
  end
  local function Guard(tag, fn)
    return function(...)
      local ok, err = xpcall(fn, function(e)
        if debug and debug.traceback then return tostring(e) .. "\n" .. debug.traceback("", 2) end
        return tostring(e)
      end, ...)
      if not ok then CaptureErr(tag, err) end
    end
  end
  local function SourceLabel(rec)
    local kind = rec and tostring(rec.kind or "")
    if kind == "cc" then return "虫虫钢琴" end
    if kind == "bm" then return "BitMidi" end
    if kind == "mw" then return "MidiWorld" end
    if kind == "mp" then return "Mutopia Project" end
    if kind == "mf" then return "Mfiles" end
    if kind == "mc" then return "MidiCities" end
    if kind == "builtin" then return "脚本内置" end
    local src = tostring(rec and rec.src or "")
    if src == "虫虫" then return "虫虫钢琴" end
    if src == "内置" then return "脚本内置" end
    return src ~= "" and src or "未知来源"
  end
  local HttpFn = nil
  if type(request) == "function" then
    HttpFn = request
  elseif type(http_request) == "function" then
    HttpFn = http_request
  elseif syn and type(syn.request) == "function" then
    HttpFn = syn.request
  end
  pcall(function()
    if type(isfolder) == "function" and type(makefolder) == "function" and not isfolder(CacheDir) then
      makefolder(CacheDir)
    end
  end)
local chars = {}
for i = 0, 255 do chars[i] = string.char(i) end
local function LE16(s, i) return (s:byte(i) or 0) + (s:byte(i + 1) or 0) * 256 end
local function LE32(s, i) return (s:byte(i) or 0) + (s:byte(i + 1) or 0) * 256 + (s:byte(i + 2) or 0) * 65536 + (s:byte(i + 3) or 0) * 16777216 end
local function BE16(s, i) return (s:byte(i) or 0) * 256 + (s:byte(i + 1) or 0) end
local function BE32(s, i) return (s:byte(i) or 0) * 16777216 + (s:byte(i + 1) or 0) * 65536 + (s:byte(i + 2) or 0) * 256 + (s:byte(i + 3) or 0) end
local function Inflate(data)
local pos, bitbuf, bitcnt = 1, 0, 0
local function readBits(n)
local v, mul = 0, 1
for i = 1, n do
if bitcnt == 0 then
bitbuf = data:byte(pos) or 0
pos = pos + 1
bitcnt = 8
end
if bitbuf % 2 == 1 then v = v + mul end
mul = mul * 2
bitbuf = math.floor(bitbuf / 2)
bitcnt = bitcnt - 1
end
return v
end
local function buildHuff(lengths, maxBits)
local count = {}
for b = 0, maxBits do count[b] = 0 end
for sym = 0, #lengths do
local l = lengths[sym] or 0
if l > 0 then count[l] = count[l] + 1 end
end
local nextCode = {}
local code = 0
for bits = 1, maxBits do
code = (code + (count[bits - 1] or 0)) * 2
nextCode[bits] = code
end
local map = {}
for bits = 0, maxBits do map[bits] = {} end
for sym = 0, #lengths do
local l = lengths[sym] or 0
if l > 0 then
local c = nextCode[l]
map[l][c] = sym
nextCode[l] = c + 1
end
end
return map
end
local function decodeSym(map, maxBits)
local code = 0
for len = 1, maxBits do
code = code * 2 + readBits(1)
local sym = map[len][code]
if sym then return sym end
end
error("bad huffman code")
end
local fixedLit, fixedDist
do
local ll, dl = {}, {}
for i = 0, 287 do
if i <= 143 then ll[i] = 8
elseif i <= 255 then ll[i] = 9
elseif i <= 279 then ll[i] = 7
else ll[i] = 8 end
end
for i = 0, 31 do dl[i] = 5 end
fixedLit = buildHuff(ll, 15)
fixedDist = buildHuff(dl, 15)
end
local lenBase = {3,4,5,6,7,8,9,10,11,13,15,17,19,23,27,31,35,43,51,59,67,83,99,115,131,163,195,227,258}
local lenExtra = {0,0,0,0,0,0,0,0,1,1,1,1,2,2,2,2,3,3,3,3,4,4,4,4,5,5,5,5,0}
local distBase = {1,2,3,4,5,7,9,13,17,25,33,49,65,97,129,193,257,385,513,769,1025,1537,2049,3073,4097,6145,8193,12289,16385,24577}
local distExtra = {0,0,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,8,8,9,9,10,10,11,11,12,12,13,13}
local out, outn = {}, 0
local function push(b) outn = outn + 1; out[outn] = chars[b] end
while true do
local bfinal = readBits(1)
local btype = readBits(2)
if btype == 0 then
bitbuf, bitcnt = 0, 0
local len = readBits(16)
readBits(16)
for i = 1, len do
outn = outn + 1
out[outn] = data:sub(pos, pos)
pos = pos + 1
end
else
local litMap, distMap
if btype == 1 then
litMap, distMap = fixedLit, fixedDist
elseif btype == 2 then
local hlit = readBits(5) + 257
local hdist = readBits(5) + 1
local hclen = readBits(4) + 4
local order = {16,17,18,0,8,7,9,6,10,5,11,4,12,3,13,2,14,1,15}
local cl = {}
for i = 0, 18 do cl[i] = 0 end
for i = 1, hclen do cl[order[i]] = readBits(3) end
local clMap = buildHuff(cl, 7)
local lens = {}
local idx, total = 0, hlit + hdist
while idx < total do
local sym = decodeSym(clMap, 7)
if sym < 16 then
lens[idx] = sym
idx = idx + 1
elseif sym == 16 then
local rep = readBits(2) + 3
local prev = lens[idx - 1] or 0
for k = 1, rep do lens[idx] = prev; idx = idx + 1 end
elseif sym == 17 then
local rep = readBits(3) + 3
for k = 1, rep do lens[idx] = 0; idx = idx + 1 end
else
local rep = readBits(7) + 11
for k = 1, rep do lens[idx] = 0; idx = idx + 1 end
end
end
local ll, dl = {}, {}
for i = 0, hlit - 1 do ll[i] = lens[i] end
for i = 0, hdist - 1 do dl[i] = lens[hlit + i] end
litMap = buildHuff(ll, 15)
distMap = buildHuff(dl, 15)
else
error("bad block type")
end
if not litMap or not distMap then error("解压码表缺失") end
while true do
local sym = decodeSym(litMap, 15)
if sym < 256 then
push(sym)
elseif sym == 256 then
break
else
local li = sym - 256
local length = lenBase[li] + readBits(lenExtra[li])
local dsym = decodeSym(distMap, 15)
local dist = distBase[dsym + 1] + readBits(distExtra[dsym + 1])
local src = outn - dist
for k = 1, length do
src = src + 1
outn = outn + 1
out[outn] = out[src]
end
end
end
end
if bfinal == 1 then break end
end
return table.concat(out)
end
local function DecryptCCMZ(data)
local t = {}
for i = 1, #data do
local b = data:byte(i)
if b % 2 == 0 then b = b + 1 else b = b - 1 end
t[i] = chars[b]
end
return table.concat(t)
end
local function GetZipFile(d, want)
local localBase = d:find("PK\3\4", 1, true) or 1
local pos = 1
while true do
local p = d:find("PK\1\2", pos, true)
if not p then break end
local method = LE16(d, p + 10)
local cs = LE32(d, p + 20)
local us = LE32(d, p + 24)
local nl = LE16(d, p + 28)
local el = LE16(d, p + 30)
local cl = LE16(d, p + 32)
local off = LE32(d, p + 42)
local name = d:sub(p + 46, p + 46 + nl - 1)
if name == want then
local lo = localBase + off
local lnl = LE16(d, lo + 26)
local lel = LE16(d, lo + 28)
local ds = lo + 30 + lnl + lel
local comp = d:sub(ds, ds + cs - 1)
if method == 0 then return comp, us end
if method == 8 then return Inflate(comp), us end
return nil, "不支持的压缩方式 " .. tostring(method)
end
pos = p + 46 + nl + el + cl
end
return nil, "压缩包里没有 midi.json"
end
local function ParseMidi(s)
if s:sub(1, 4) ~= "MThd" then return nil, "不是有效 MIDI 文件" end
local hlen = BE32(s, 5)
local ntrk = BE16(s, 11)
local div = BE16(s, 13)
local ppq, smpteSec = 480, nil
if div >= 32768 then
local high = math.floor(div / 256)
local fps = 256 - high
local tpf = div % 256
if tpf > 0 and fps > 0 then smpteSec = 1 / (fps * tpf) end
elseif div > 0 then
ppq = div
end
local pos = 9 + hlen
local notes, tempos = {}, {}
for ti = 1, ntrk do
if pos + 7 > #s then break end
local sig = s:sub(pos, pos + 3)
local tlen = BE32(s, pos + 4)
if sig == "MTrk" then
local p, ep = pos + 8, pos + 8 + tlen - 1
local tick, status = 0, 0
local active = {}
while p <= ep do
local delta = 0
for k = 1, 4 do
local b = s:byte(p) or 0
p = p + 1
delta = delta * 128 + (b % 128)
if b < 128 then break end
end
tick = tick + delta
local b = s:byte(p) or 0
local st
if b >= 128 then
st = b
if b < 240 then status = b end
p = p + 1
else
st = status
end
if not st or st < 128 then break end
if st == 0xFF then
local mtype = s:byte(p) or 0
p = p + 1
local mlen = 0
for k = 1, 4 do
local bb = s:byte(p) or 0
p = p + 1
mlen = mlen * 128 + (bb % 128)
if bb < 128 then break end
end
if mtype == 0x51 and mlen == 3 then
local us = (s:byte(p) or 0) * 65536 + (s:byte(p + 1) or 0) * 256 + (s:byte(p + 2) or 0)
if us > 0 then tempos[#tempos + 1] = { tick, us } end
end
p = p + mlen
elseif st == 0xF0 or st == 0xF7 then
local mlen = 0
for k = 1, 4 do
local bb = s:byte(p) or 0
p = p + 1
mlen = mlen * 128 + (bb % 128)
if bb < 128 then break end
end
p = p + mlen
else
local hi, ch = math.floor(st / 16), st % 16
if hi == 12 or hi == 13 then
p = p + 1
else
local d1 = s:byte(p) or 0
local d2 = s:byte(p + 1) or 0
p = p + 2
if ch ~= 9 then
if hi == 9 and d2 > 0 then
local key = ch * 128 + d1
active[key] = active[key] or {}
local list = active[key]
list[#list + 1] = { tick, d2 }
elseif hi == 8 or (hi == 9 and d2 == 0) then
local key = ch * 128 + d1
local list = active[key]
if list and #list > 0 then
local stt = table.remove(list)
notes[#notes + 1] = { stt[1], tick - stt[1], d1, stt[2] }
end
end
end
end
end
end
end
pos = pos + 8 + tlen
end
if #notes == 0 then return nil, "MIDI 里没有音符" end
table.sort(tempos, function(a, b) return a[1] < b[1] end)
local ts, tu, tp = { 0 }, { 500000 }, { 0 }
for _, tm in ipairs(tempos) do
local tk, us = tm[1], tm[2]
if tk <= 0 then
tu[1] = us
elseif tk == ts[#ts] then
tu[#tu] = us
else
local prevT, prevU, prevP = ts[#ts], tu[#tu], tp[#tp]
local add
if smpteSec then add = (tk - prevT) * smpteSec else add = (tk - prevT) / ppq * (prevU / 1e6) end
ts[#ts + 1] = tk
tu[#tu + 1] = us
tp[#tp + 1] = prevP + add
end
end
local function tickToSec(tk)
local lo, hi = 1, #ts
while lo < hi do
local mid = math.floor((lo + hi + 1) / 2)
if ts[mid] <= tk then lo = mid else hi = mid - 1 end
end
if smpteSec then return tp[lo] + (tk - ts[lo]) * smpteSec end
return tp[lo] + (tk - ts[lo]) / ppq * (tu[lo] / 1e6)
end
local events = {}
for i = 1, #notes do
local n = notes[i]
local st = tickToSec(n[1])
local en = tickToSec(n[1] + n[2])
local hold = math.max(en - st, 0.35) + 0.18
local vel = 0.15 + (n[4] / 127) * 0.75
events[#events + 1] = { st, hold, n[3], vel }
end
table.sort(events, function(a, b) return a[1] < b[1] end)
return events
end
local function Utf8Char(c)
if c < 128 then return string.char(c) end
if c < 2048 then return string.char(192 + math.floor(c / 64), 128 + c % 64) end
if c < 65536 then return string.char(224 + math.floor(c / 4096), 128 + math.floor(c / 64) % 64, 128 + c % 64) end
return string.char(240 + math.floor(c / 262144), 128 + math.floor(c / 4096) % 64, 128 + math.floor(c / 64) % 64, 128 + c % 64)
end
local function HtmlDecode(s)
s = tostring(s or "")
s = s:gsub("&nbsp;", " "):gsub("&amp;", "&"):gsub("&quot;", '"'):gsub("&#39;", "'"):gsub("&apos;", "'"):gsub("&lt;", "<"):gsub("&gt;", ">")
s = s:gsub("&#x([0-9a-fA-F]+);", function(h) return Utf8Char(tonumber(h, 16) or 63) end)
s = s:gsub("&#(%d+);", function(d) return Utf8Char(tonumber(d) or 63) end)
return s
end
local function UrlEncode(s)
return (tostring(s):gsub("[^%w%-_%.~]", function(c) return string.format("%%%02X", string.byte(c)) end))
end
local function Fetch(url)
if type(HttpFn) == "function" then
local ok, res = pcall(HttpFn, {
Url = url,
Method = "GET",
Headers = { ["User-Agent"] = "Mozilla/5.0 (Linux; Android 10)", ["Accept"] = "*/*" },
})
if not ok then return nil, "请求异常: " .. tostring(res) end
if type(res) == "table" then
local body = res.Body
if type(body) ~= "string" then body = body and tostring(body) or "" end
local code = tonumber(res.StatusCode)
if (res.Success == true or code == nil or (code >= 200 and code < 300)) and #body > 0 then return body end
return nil, "HTTP " .. tostring(res.StatusCode) .. " " .. tostring(res.Error or "")
end
end
local ok2, body2 = pcall(function() return game:HttpGet(url) end)
if ok2 and type(body2) == "string" and #body2 > 0 then return body2 end
return nil, "注入器没有可用的联网接口"
end
local ACCENT_MAP = {
["ü"]="u",["Ü"]="u",["ú"]="u",["Ú"]="u",["ù"]="u",["Ù"]="u",["û"]="u",["Û"]="u",
["ö"]="o",["Ö"]="o",["ó"]="o",["Ó"]="o",["ò"]="o",["Ò"]="o",["ô"]="o",["Ô"]="o",["õ"]="o",["ø"]="o",["Ø"]="o",
["ä"]="a",["Ä"]="a",["á"]="a",["Á"]="a",["à"]="a",["À"]="a",["â"]="a",["Â"]="a",["ã"]="a",["å"]="a",["Å"]="a",
["é"]="e",["É"]="e",["è"]="e",["È"]="e",["ê"]="e",["Ê"]="e",["ë"]="e",["Ë"]="e",
["í"]="i",["Í"]="i",["ì"]="i",["Ì"]="i",["î"]="i",["Î"]="i",["ï"]="i",["Ï"]="i",
["ç"]="c",["Ç"]="c",["ñ"]="n",["Ñ"]="n",["ß"]="ss",["ý"]="y",["Ý"]="y",["ÿ"]="y",["œ"]="oe",["æ"]="ae",
}
local function Lower(s)
local t = string.lower(tostring(s or ""))
for a, b in pairs(ACCENT_MAP) do
if t:find(a, 1, true) then t = t:gsub(a, b) end
end
return t
end
local STOP_WORDS = {
["the"] = true, ["and"] = true, ["that"] = true, ["you"] = true, ["your"] = true, ["for"] = true, ["with"] = true, ["from"] = true,
["this"] = true, ["are"] = true, ["was"] = true, ["were"] = true, ["have"] = true, ["has"] = true, ["had"] = true, ["not"] = true,
["but"] = true, ["all"] = true, ["can"] = true, ["his"] = true, ["her"] = true, ["its"] = true, ["our"] = true, ["out"] = true,
["off"] = true, ["one"] = true, ["into"] = true, ["over"] = true, ["than"] = true, ["then"] = true, ["them"] = true, ["they"] = true,
["will"] = true, ["what"] = true, ["when"] = true, ["where"] = true, ["who"] = true, ["why"] = true, ["how"] = true,
["in"] = true, ["of"] = true, ["on"] = true, ["to"] = true, ["is"] = true, ["it"] = true, ["by"] = true, ["as"] = true,
["at"] = true, ["be"] = true, ["or"] = true, ["an"] = true, ["if"] = true, ["so"] = true, ["no"] = true, ["up"] = true,
["we"] = true, ["he"] = true, ["me"] = true, ["my"] = true, ["us"] = true,
}
local function Tokens(s)
local arr = {}
for w in Lower(s):gmatch("[a-z0-9]+") do
if #w >= 2 and not STOP_WORDS[w] then arr[#arr + 1] = w end
end
return arr
end
local function IsRelevant(q, title)
local qn = Lower(q):gsub("^%s+", ""):gsub("%s+$", ""):gsub("%s+", " ")
local tn = Lower(title)
if qn == "" then return true end
if tn:find(qn, 1, true) then return true end
local qcompact = qn:gsub("%s+", "")
if qcompact ~= "" and tn:gsub("%s+", ""):find(qcompact, 1, true) then return true end
local toks = Tokens(q)
if #toks == 0 then return false end
local hit = 0
for i = 1, #toks do
if tn:find(toks[i], 1, true) then hit = hit + 1 end
end
local need = math.max(1, math.ceil(#toks * 0.6))
if #toks <= 2 then need = #toks end
return hit >= need
end
local EN_ALIAS = {
["致爱丽丝"]="fur elise", ["献给爱丽丝"]="fur elise", ["月光奏鸣曲"]="moonlight", ["月光曲"]="moonlight", ["月光"]="moonlight",
["卡农"]="canon", ["土耳其进行曲"]="turkish march", ["小星星"]="twinkle", ["欢乐颂"]="ode to joy", ["梦中的婚礼"]="mariage",
["秋日私语"]="comme amour", ["水边的阿狄丽娜"]="ballade pour adeline", ["克罗地亚狂想曲"]="croatian rhapsody",
["天空之城"]="castle in the sky", ["菊次郎的夏天"]="summer", ["千与千寻"]="always with me", ["梁祝"]="butterfly lovers",
["少女的祈祷"]="maiden", ["天鹅湖"]="swan lake", ["胡桃夹子"]="nutcracker", ["四季"]="four seasons",
["婚礼进行曲"]="wedding march", ["命运"]="fifth", ["悲怆"]="pathetique", ["夜曲"]="nocturne", ["练习曲"]="etude",
["圆舞曲"]="waltz", ["波兰舞曲"]="polonaise", ["玛祖卡"]="mazurka", ["前奏曲"]="prelude", ["奏鸣曲"]="sonata",
["肖邦"]="chopin", ["贝多芬"]="beethoven", ["莫扎特"]="mozart", ["巴赫"]="bach", ["德彪西"]="debussy",
["舒伯特"]="schubert", ["舒曼"]="schumann", ["李斯特"]="liszt", ["柴可夫斯基"]="tchaikovsky", ["拉赫玛尼诺夫"]="rachmaninoff",
["帕赫贝尔"]="pachelbel", ["萨蒂"]="satie", ["勃拉姆斯"]="brahms", ["门德尔松"]="mendelssohn", ["格里格"]="grieg",
["海顿"]="haydn", ["亨德尔"]="handel", ["维瓦尔第"]="vivaldi", ["阿尔贝尼兹"]="albeniz", ["德沃夏克"]="dvorak",
["钢琴"]="piano", ["独奏"]="solo", ["原版"]="original", ["完整"]="complete", ["古典"]="classical",
}
local function EnQuery(q)
local s = Lower(q)
for zh, en in pairs(EN_ALIAS) do
if s:find(zh, 1, true) then s = s:gsub(zh, " " .. en .. " ") end
end
s = s:gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
if s == "" then return Lower(q) end
return s
end
local function ShortId(s)
local h = 5381
for i = 1, #s do h = (h * 33 + s:byte(i)) % 1000000007 end
return string.format("%x", h)
end
local CC_EASY_WORDS = {
"简易", "简单", "易弹", "简化", "精简", "精编", "初学者", "初学", "初级", "基础", "新手", "入门", "零基础", "速成",
"大音符", "教学", "拜厄", "小汤", "儿童", "萌新", "超易", "容易", "练手", "演示", "讲解", "指法教学",
"短版", "前半段", "后半段",
}
local CC_TRANSPOSE_WORDS = { "降调", "移调", "转调" }
local CC_ADAPT_WORDS = {
"改编", "四手联弹", "双人", "弹唱", "和弦", "伴奏", "单音", "纯旋律", "幼儿", "启蒙",
"片段", "节选", "前奏", "迷你", "高潮",
}
local MIDI_EASY_WORDS = { "easy", "beginner", "simplified", "simple", "tutorial", "short", "snippet", "preview", "8bit", "8-bit", "music box", "musicbox", "ringtone" }
local MIDI_TRANSPOSE_WORDS = { "transposed", "lower key", "transposition" }
local MIDI_BAD_WORDS = {
"karaoke", "backing", "remix", "guitar", "violin", "orchestra", "marching", "concert band", "choir", "vocal",
"four hands", "4 hands", "woodwind", "flute", "clarinet", "bassoon", "quartet", "saxophone", "trumpet", "recorder",
"oboe", "cello", "viola", "brass", "percussion", "string ensemble", "for trio", "for duet", "for harp", "for organ",
"for sax", "piano duo",
}
local function HitAny(text, words)
for i = 1, #words do
if text:find(words[i], 1, true) then return true end
end
return false
end
local function IsBadCCTitle(title, tone)
local t = title
local tl = Lower(t)
local tn = Lower(tone or "")
if excludeState.ckey then
if t:find("C调", 1, true) or t:find("c调", 1, true) or tn:find("c调", 1, true) then return true end
end
if excludeState.easy then
if HitAny(t, CC_EASY_WORDS) then return true end
local bad = { "easy", "beginner", "simplified", "simple", "tutorial", "short", "snippet", "preview" }
if HitAny(tl, bad) then return true end
end
if excludeState.transpose and HitAny(t, CC_TRANSPOSE_WORDS) then return true end
if excludeState.adapt and HitAny(t, CC_ADAPT_WORDS) then return true end
return false
end
local function IsBadMidiTitle(title)
local tl = Lower(title)
if HitAny(tl, MIDI_BAD_WORDS) then return true end
if excludeState.easy and HitAny(tl, MIDI_EASY_WORDS) then return true end
if excludeState.transpose and HitAny(tl, MIDI_TRANSPOSE_WORDS) then return true end
return false
end
local function CCScore(t)
local s = 0
if t:find("高度还原", 1, true) then s = s + 100 end
if t:find("精致原版", 1, true) or t:find("原版", 1, true) then s = s + 90 end
if t:find("完整", 1, true) then s = s + 70 end
if t:find("完美独奏", 1, true) then s = s + 65 end
if t:find("还原", 1, true) then s = s + 45 end
if t:find("独奏", 1, true) then s = s + 40 end
if t:find("原调", 1, true) then s = s + 35 end
if t:find("指法", 1, true) then s = s + 6 end
return s
end
local function SearchCC(q)
local body, err = Fetch("https://www.gangqinpu.com/search/0_" .. UrlEncode(q) .. "_1.htm")
if not body then return {}, err, 0 end
local out, seen, rawCount = {}, {}, 0
for block in body:gmatch('<li[^>]*>(.-)</li>') do
local id, title = block:match('cchtml/(%d+)%.htm"[^>]-title="([^"]+)"')
if id and not seen[id] then
seen[id] = true
rawCount = rawCount + 1
local up = block:match('by:%s*<a[^>]->([^<]+)</a>')
if up then up = HtmlDecode(up):gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "") end
local tone = block:match('调性：%s*<a[^>]->([^<]+)</a>')
if tone then tone = HtmlDecode(tone):gsub("%s+", " ") end
title = HtmlDecode(title)
title = title:gsub("%s*钢琴谱$", ""):gsub("%s+", " ")
if not IsBadCCTitle(title, tone) then
out[#out + 1] = { code = "CC-" .. id, src = "虫虫", kind = "cc", id = id, title = title, url = "https://www.gangqinpu.com/cchtml/" .. id .. ".htm", score = CCScore(title), ord = rawCount, uploader = up, tone = tone }
end
end
end
if #out == 0 then
for id, title in body:gmatch('cchtml/(%d+)%.htm"[^>]-title="([^"]+)"') do
if not seen[id] then
seen[id] = true
rawCount = rawCount + 1
title = HtmlDecode(title):gsub("%s*钢琴谱$", ""):gsub("%s+", " ")
if not IsBadCCTitle(title, nil) then
out[#out + 1] = { code = "CC-" .. id, src = "虫虫", kind = "cc", id = id, title = title, url = "https://www.gangqinpu.com/cchtml/" .. id .. ".htm", score = CCScore(title), ord = rawCount }
end
end
end
end
table.sort(out, function(a, b)
if a.score ~= b.score then return a.score > b.score end
return a.ord < b.ord
end)
while #out > 4 do table.remove(out) end
return out, nil, rawCount
end
local function SearchBM(q)
local body, err = Fetch("https://bitmidi.com/api/midi/search?q=" .. UrlEncode(q))
if not body then return {}, err, 0 end
local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
if not ok then return {}, "解析失败", 0 end
local list = data and data.result and data.result.results
if type(list) ~= "table" then return {}, nil, 0 end
local out, rawCount = {}, 0
for i = 1, #list do
local x = list[i]
if type(x) == "table" and x.downloadUrl then
rawCount = rawCount + 1
local name = tostring(x.name or ""):gsub("%.mid$", ""):gsub("%-+", " "):gsub("%s+", " ")
local u = tostring(x.downloadUrl)
if u:sub(1, 4) ~= "http" then u = "https://bitmidi.com" .. u end
if name ~= "" and IsRelevant(q, name) and not IsBadMidiTitle(name) then
local score = 0
if Lower(name):find("piano", 1, true) then score = score + 20 end
out[#out + 1] = { code = "BM-" .. tostring(x.id or i), src = "BitMidi", kind = "bm", id = tostring(x.id or i), title = name, url = u, score = score, ord = i }
if #out >= 4 then break end
end
end
end
table.sort(out, function(a, b)
if a.score ~= b.score then return a.score > b.score end
return a.ord < b.ord
end)
return out, nil, rawCount
end
local function SearchMW(q)
local body, err = Fetch("https://www.midiworld.com/search/?q=" .. UrlEncode(q))
if not body then return {}, err, 0 end
local out, rawCount, seen = {}, 0, {}
for title, id in body:gmatch('<li>%s*([^<]-)%s*%-%s*<a href="https://www%.midiworld%.com/download/(%d+)"') do
if not seen[id] then
seen[id] = true
rawCount = rawCount + 1
title = HtmlDecode(title):gsub("%s+", " ")
if #title > 0 and IsRelevant(q, title) and not IsBadMidiTitle(title) then
local score = 0
if Lower(title):find("piano", 1, true) then score = score + 20 end
out[#out + 1] = { code = "MW-" .. id, src = "MidiWorld", kind = "mw", id = id, title = title, url = "https://www.midiworld.com/download/" .. id, score = score, ord = rawCount }
if #out >= 4 then break end
end
end
end
table.sort(out, function(a, b)
if a.score ~= b.score then return a.score > b.score end
return a.ord < b.ord
end)
return out, nil, rawCount
end
local function SearchMP(q)
local aq = EnQuery(q)
local body, err = Fetch("https://www.mutopiaproject.org/cgibin/make-table.cgi?searchingfor=" .. UrlEncode(aq))
if not body then return {}, err, 0 end
local out, seen, rawCount = {}, {}, 0
for block in body:gmatch('<table class="table%-bordered result%-table">(.-)</table>') do
local title, comp = block:match('<tr><td>([^<]+)</td>%s*<td>by ([^<]+)</td>')
local id = block:match('piece%-info%.cgi%?id=(%d+)')
local mid = block:match('href="(https://www%.mutopiaproject%.org/ftp/[^"]+%.mid)"')
if title and id and mid and block:find("for Piano", 1, true) then
rawCount = rawCount + 1
if not seen[id] then
seen[id] = true
title = HtmlDecode(title):gsub("%s+", " ")
comp = comp and HtmlDecode(comp):gsub("%s+", " ") or ""
local name = title
if comp ~= "" and not Lower(title):find(Lower(comp), 1, true) then name = comp .. " - " .. title end
if (IsRelevant(q, name) or IsRelevant(aq, name)) and not IsBadMidiTitle(name) then
local score = 0
if Lower(name):find(Lower(aq), 1, true) then score = score + 30 end
if title:lower():find("sonata", 1, true) or title:lower():find("nocturne", 1, true) or title:lower():find("waltz", 1, true) or title:lower():find("etude", 1, true) or title:lower():find("prelude", 1, true) then score = score + 10 end
out[#out + 1] = { code = "MP-" .. id, src = "Mutopia", kind = "mp", id = id, title = name, url = mid, score = score, ord = rawCount }
end
end
end
end
table.sort(out, function(a, b)
if a.score ~= b.score then return a.score > b.score end
return a.ord < b.ord
end)
while #out > 4 do table.remove(out) end
return out, nil, rawCount
end
local MF_PAGES = {
"https://www.mfiles.co.uk/classical-midi.htm",
"https://www.mfiles.co.uk/midi-original.htm",
"https://www.mfiles.co.uk/midi-traditional.htm",
}
local function SearchMF(q)
local aq = EnQuery(q)
local out, seen, rawCount, lastErr = {}, {}, 0, nil
for p = 1, #MF_PAGES do
local body, err = Fetch(MF_PAGES[p])
if not body then lastErr = err else
local comp = ""
for line in body:gmatch("[^\r\n]+") do
local cname = line:match('<h2>([^<:]+)') or line:match('href="composers/[^"]+">([^<]+)</a>')
if cname then comp = HtmlDecode(cname):gsub("^%s+", ""):gsub("%s+$", "") end
for file, title in line:gmatch('href="downloads/([^"]+%.mid)"[^>]*>([^<]+)</a>') do
local key = Lower(file)
if not seen[key] then
seen[key] = true
rawCount = rawCount + 1
title = HtmlDecode(title):gsub("%s+", " ")
local name = title
if comp ~= "" and not Lower(title):find(Lower(comp), 1, true) then name = comp .. " - " .. title end
local slug = Lower(file:gsub("%.mid$", "")):gsub("[-_]+", " ")
if (IsRelevant(q, name) or IsRelevant(aq, name) or IsRelevant(aq, slug)) and not IsBadMidiTitle(name .. " " .. slug) then
local score = 0
if Lower(name):find("piano", 1, true) or slug:find("piano", 1, true) then score = score + 20 end
if slug:find("solo", 1, true) or slug:find("original", 1, true) then score = score + 10 end
local id = ShortId(file)
out[#out + 1] = { code = "MF-" .. id, src = "Mfiles", kind = "mf", id = id, title = name, url = "https://www.mfiles.co.uk/downloads/" .. file, score = score, ord = rawCount }
end
end
end
end
end
end
if #out == 0 and rawCount == 0 and lastErr then return {}, lastErr, 0 end
table.sort(out, function(a, b)
if a.score ~= b.score then return a.score > b.score end
return a.ord < b.ord
end)
while #out > 4 do table.remove(out) end
return out, nil, rawCount
end
local function SearchMC(q)
local aq = EnQuery(q)
local body, err = Fetch("https://www.midicities.com/search?searchQuery=" .. UrlEncode(aq))
if not body then
task.wait(0.4)
body, err = Fetch("https://www.midicities.com/search?searchQuery=" .. UrlEncode(aq))
end
if not body then return {}, err, 0 end
local out, seen, rawCount = {}, {}, 0
for token, title in body:gmatch('ViewSong%?token=([%w%-]+)">Title:%s*([^<]+)</a>') do
if not seen[token] then
seen[token] = true
rawCount = rawCount + 1
title = HtmlDecode(title):gsub("%s+", " ")
if (IsRelevant(q, title) or IsRelevant(aq, title)) and not IsBadMidiTitle(title) then
local tl = Lower(title)
local score = 0
if tl:find("piano", 1, true) then score = score + 20 end
if tl:find("nocturne", 1, true) or tl:find("waltz", 1, true) or tl:find("etude", 1, true) or tl:find("prelude", 1, true) or tl:find("sonata", 1, true) or tl:find("mazurka", 1, true) then score = score + 10 end
local id = ShortId(token)
out[#out + 1] = { code = "MC-" .. id, src = "MidiCities", kind = "mc", id = id, title = title, url = "https://www.midicities.com/ViewSong?token=" .. token .. "&fileType=midi&handler=DownloadFile", score = score, ord = rawCount }
end
end
end
table.sort(out, function(a, b)
if a.score ~= b.score then return a.score > b.score end
return a.ord < b.ord
end)
while #out > 4 do table.remove(out) end
return out, nil, rawCount
end
local function MapEvents(raw)
if #raw == 0 then return {}, 0, 0 end
local bestShift, bestIn = 0, -1
for shift = -48, 48, 12 do
local cnt = 0
for i = 1, #raw do
local p = raw[i][3] + shift
if p >= 36 and p <= 96 then cnt = cnt + 1 end
end
if cnt > bestIn or (cnt == bestIn and math.abs(shift) < math.abs(bestShift)) then
bestIn = cnt
bestShift = shift
end
end
local out, folded = {}, 0
for i = 1, #raw do
local p = raw[i][3] + bestShift
while p < 36 do p = p + 12; folded = folded + 1 end
while p > 96 do p = p - 12; folded = folded + 1 end
out[i] = { raw[i][1], raw[i][2], p - 35, raw[i][4] }
end
table.sort(out, function(a, b) return a[1] < b[1] end)
return out, bestShift, folded
end
local function EventsFromCC(j)
local evs = j and j.events
if type(evs) ~= "table" then return nil, "曲谱数据里没有 events" end
local tq = 480
local tempoSrc = (type(j.tempos) == "table" and j.tempos) or {}
local tm = {}
for i = 1, #tempoSrc do
local x = tempoSrc[i]
local tk, us = tonumber(x.tick), tonumber(x.tempo)
if tk and us and us > 0 then tm[#tm + 1] = { tk, us } end
end
table.sort(tm, function(a, b) return a[1] < b[1] end)
local ts, tu, tp = { 0 }, { 500000 }, { 0 }
for _, x in ipairs(tm) do
local tk, us = x[1], x[2]
if tk <= 0 then
tu[1] = us
elseif tk == ts[#ts] then
tu[#tu] = us
else
local prevT, prevU, prevP = ts[#ts], tu[#tu], tp[#tp]
ts[#ts + 1] = tk
tu[#tu + 1] = us
tp[#tp + 1] = prevP + (tk - prevT) / tq * (prevU / 1e6)
end
end
local function secAt(tk)
local lo, hi = 1, #ts
while lo < hi do
local mid = math.floor((lo + hi + 1) / 2)
if ts[mid] <= tk then lo = mid else hi = mid - 1 end
end
return tp[lo] + (tk - ts[lo]) / tq * (tu[lo] / 1e6)
end
local raw = {}
for i = 1, #evs do
local e = evs[i]
local ev = type(e) == "table" and e.event
if type(ev) == "table" and type(ev[1]) == "number" and type(ev[2]) == "number" and math.floor(ev[1] / 16) == 9 and (tonumber(ev[3]) or 0) > 0 then
local tick = tonumber(e.tick) or 0
local dur = tonumber(e.duration) or 0
local st = secAt(tick)
local en = secAt(tick + dur)
local hold = math.max(en - st, 0.35) + 0.18
local vel = 0.15 + (ev[3] / 127) * 0.75
raw[#raw + 1] = { st, hold, ev[2], vel }
end
end
if #raw == 0 then return nil, "曲谱里没有音符" end
local events, shift, folded = MapEvents(raw)
return events, { shift = shift, folded = folded }
end
  local function SafeName(s)
    return (tostring(s or ""):gsub("[^%w_%-%.]", "_"))
  end
  local function CacheGet(name, legacyName)
    local path = CacheDir .. "/" .. name
    local function readPath(p)
      if type(isfile) ~= "function" or type(readfile) ~= "function" then return nil end
      local okE, exists = pcall(isfile, p)
      if not okE or not exists then return nil end
      local ok, data = pcall(readfile, p)
      if ok and type(data) == "string" and #data > 0 then return data end
      return nil
    end
    local data = readPath(path)
    if data then return data end
    if legacyName then
      local old = readPath(legacyName)
      if old then
        if type(writefile) == "function" then pcall(writefile, path, old) end
        if type(delfile) == "function" then pcall(delfile, legacyName) end
        return old
      end
    end
    return nil
  end
  local function CachePut(name, data)
    if type(writefile) == "function" then
      pcall(writefile, CacheDir .. "/" .. name, data)
    end
  end
  local function CheckSong(events, info)
    if type(events) ~= "table" then return nil, info end
    if info and (tonumber(info.folded) or 0) > 0 then
      local maxFold = math.max(4, math.floor(#events * 0.04))
      if (tonumber(info.folded) or 0) > maxFold then
        return nil, "RANGE|" .. tostring(info.shift or 0) .. "|" .. tostring(info.folded or 0)
      end
    end
    local last = events[#events]
    local dur = last and (last[1] + last[2]) or 0
    if #events < 40 or dur < 15 then
      return nil, "SHORT|" .. tostring(#events) .. "|" .. tostring(math.floor(dur))
    end
    return events, info
  end
  local function LoadSong(r)
    if r.kind == "cc" then
      local id = tostring(r.id or "")
      if id == "" then return nil, "缺少曲谱编号" end
      local cacheName = "cc_" .. SafeName(id) .. ".json"
      local jsonText = CacheGet(cacheName, "op_cc_" .. id .. ".json")
      local fromCache = jsonText ~= nil
      local pageUp = nil
      if not jsonText then
        local page, err = Fetch("https://www.gangqinpu.com/cchtml/" .. id .. ".htm")
        if not page then return nil, "打开曲谱页失败: " .. tostring(err) end
        pageUp = page:match('by:%s*<a[^>]->([^<]+)</a>') or page:match('"contributor"%s*:%s*{[^}]-"name"%s*:%s*"([^"]+)"')
        if pageUp then pageUp = HtmlDecode(pageUp):gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "") end
        local ccmzUrl = page:match("url=([^\"']+%.ccmz)")
        if not ccmzUrl then return nil, "曲谱页里没找到 ccmz 数据" end
        ccmzUrl = HtmlDecode(ccmzUrl)
        local raw, err2 = Fetch(ccmzUrl)
        if not raw then return nil, "下载曲谱失败: " .. tostring(err2) end
        local okD, midiJson = pcall(function()
          local dec = DecryptCCMZ(raw)
          local js, zerr = GetZipFile(dec, "midi.json")
          if not js then error(zerr or "解压失败") end
          return js
        end)
        if not okD then return nil, "解压失败: " .. tostring(midiJson) end
        jsonText = midiJson
      end
      local okJ, j = pcall(function() return HttpService:JSONDecode(jsonText) end)
      if not okJ then
        if fromCache and type(delfile) == "function" then pcall(delfile, CacheDir .. "/" .. cacheName) end
        return nil, "曲谱 JSON 解析失败"
      end
      local events, info = EventsFromCC(j)
      if type(info) ~= "table" then info = {} end
      if pageUp and pageUp ~= "" then info.uploader = pageUp end
      local checked, reason = CheckSong(events, info)
      if type(checked) == "table" then
        if not fromCache then CachePut(cacheName, jsonText) end
        return checked, reason
      end
      if fromCache and type(delfile) == "function" then pcall(delfile, CacheDir .. "/" .. cacheName) end
      return nil, reason
    elseif r.kind == "bm" or r.kind == "mw" or r.kind == "mp" or r.kind == "mf" or r.kind == "mc" then
      local id = tostring(r.id or "")
      if id == "" then return nil, "缺少曲谱编号" end
      local cacheName = r.kind .. "_" .. SafeName(id) .. ".mid"
      local legacyName = "op_midi_" .. r.kind .. "_" .. id .. ".mid"
      local bytes = CacheGet(cacheName, legacyName)
      local fromCache = bytes ~= nil
      if not bytes then
        if type(r.url) ~= "string" or r.url == "" then
          return nil, "缺少下载地址，请重新搜索"
        end
        local data, err = Fetch(r.url)
        if not data then return nil, "下载 MIDI 失败: " .. tostring(err) end
        bytes = data
      end
      local raw, err = ParseMidi(bytes)
      if not raw then
        if fromCache and type(delfile) == "function" then pcall(delfile, CacheDir .. "/" .. cacheName) end
        return nil, tostring(err)
      end
      local events, shift, folded = MapEvents(raw)
      local checked, reason = CheckSong(events, { shift = shift, folded = folded })
      if type(checked) == "table" then
        if not fromCache then CachePut(cacheName, bytes) end
        return checked, reason
      end
      if fromCache and type(delfile) == "function" then pcall(delfile, CacheDir .. "/" .. cacheName) end
      return nil, reason
    end
    return nil, "未知曲谱类型"
  end
  local BUILTINS = {
    { code = "LOCAL-MCL", src = "内置", kind = "builtin", id = "mcl", title = "劳伦斯先生" },
    { code = "LOCAL-TRUTH", src = "内置", kind = "builtin", id = "truth", title = "你离开的事实" },
  }
  local BUILTIN_BY_CODE = {}
  for _, b in ipairs(BUILTINS) do BUILTIN_BY_CODE[b.code] = b end
  local function CopySong(r)
    return { code = r.code, src = r.src, kind = r.kind, id = r.id, title = r.title, url = r.url, uploader = r.uploader, tone = r.tone, duration = r.duration }
  end
  local function NormalizeSong(v)
    if type(v) ~= "table" then return nil end
    local code = tostring(v.code or "")
    local kind = tostring(v.kind or "")
    if kind == "builtin" or code:sub(1, 6) == "LOCAL-" then
      local b = BUILTIN_BY_CODE[code]
      if not b then
        for _, x in ipairs(BUILTINS) do
          if x.id == v.id then b = x; break end
        end
      end
      if b then return CopySong(b) end
      return nil
    end
    if kind ~= "cc" and kind ~= "bm" and kind ~= "mw" and kind ~= "mp" and kind ~= "mf" and kind ~= "mc" then return nil end
    local id = tostring(v.id or "")
    local title = tostring(v.title or "")
    if id == "" or title == "" then return nil end
    if code == "" then
      local prefix = ({ cc = "CC", bm = "BM", mw = "MW", mp = "MP", mf = "MF", mc = "MC" })[kind]
      code = prefix .. "-" .. id
    end
    return {
      code = code,
      src = tostring(v.src or ({ cc = "虫虫", bm = "BitMidi", mw = "MidiWorld", mp = "Mutopia", mf = "Mfiles", mc = "MidiCities" })[kind]),
      kind = kind,
      id = id,
      title = title,
      url = type(v.url) == "string" and v.url or nil,
      uploader = type(v.uploader) == "string" and v.uploader ~= "" and v.uploader or nil,
      tone = type(v.tone) == "string" and v.tone ~= "" and v.tone or nil,
      duration = tonumber(v.duration),
    }
  end
  local PIANO_CATS = {
    love = { label = "情歌", songs = {
      { code = "CC-1107892", src = "虫虫", kind = "cc", id = "1107892", title = "晴天 - 周杰伦", cover = "https://s201.lzjoy.com/res/statics/fileupload/normal/202402/acab0b1f65d313d727bca.png?63b91fe67d8a249c17a3268c02a8278888a0619a&x-oss-process=image/resize,h_300,m_lfit" },
      { code = "CC-1106728", src = "虫虫", kind = "cc", id = "1106728", title = "告白气球 - 周杰伦", cover = "https://s201.lzjoy.com/res/statics/fileupload/normal/202402/9f3ea46b65bc3ac979dba.png?dba87a6a7924516b37b57ae564a810aad50f964b&x-oss-process=image/resize,h_300,m_lfit" },
      { code = "CC-973741", src = "虫虫", kind = "cc", id = "973741", title = "小幸运 - 田馥甄", cover = "https://is1-ssl.mzstatic.com/image/thumb/Music115/v4/69/87/7f/69877fbc-cd2c-bb9b-2397-5f3ed14a04a8/Hebe_Little_Happiness_1400.jpg/300x300bb.jpg" },
      { code = "CC-966451", src = "虫虫", kind = "cc", id = "966451", title = "童话 - 光良", cover = "https://s201.lzjoy.com/res/statics/fileupload/normal/202012/04805ef45fd23ecc8b205.png?6062c3d1ae945eaef2a0456294ceefc4c26fd867&x-oss-process=image/resize,h_300,m_lfit" },
      { code = "CC-1197572", src = "虫虫", kind = "cc", id = "1197572", title = "后来 - 刘若英", cover = "https://s201.lzjoy.com/res/statics/fileupload/normal/202603/ed5c762769c5094f367fb.png?fa4fda50875f32165714f1fe08cd5d3081963598&x-oss-process=image/resize,h_300,m_lfit" },
      { code = "CC-978589", src = "虫虫", kind = "cc", id = "978589", title = "起风了 - 买辣椒也用券", cover = "https://s201.lzjoy.com/res/statics/fileupload/normal/202104/943ccb4860865de0872f0.png?ad91534f315a8f78bc14e321885a99861d6706b8&x-oss-process=image/resize,h_300,m_lfit" },
      { code = "CC-890366", src = "虫虫", kind = "cc", id = "890366", title = "光年之外 - 邓紫棋", cover = "https://cc.lzjoy.com/res/images/cover/2322/34/5e908f2c8590f.jpg?x-oss-process=image/resize,h_300,m_lfit" },
      { code = "CC-975723", src = "虫虫", kind = "cc", id = "975723", title = "演员 - 薛之谦", cover = "https://s201.lzjoy.com/res/statics/fileupload/normal/202103/0c00a1ae604c9bc48f614.png?6190666c32f24f895409fe9d51749aa2ec774e2d&x-oss-process=image/resize,h_300,m_lfit" },
      { code = "CC-923404", src = "虫虫", kind = "cc", id = "923404", title = "体面 - 于文文", cover = "https://is1-ssl.mzstatic.com/image/thumb/Music211/v4/7d/ea/0b/7dea0b30-7bad-df29-e265-84f18ec5bc7a/4711281411343.jpg/300x300bb.jpg" },
      { code = "CC-1134118", src = "虫虫", kind = "cc", id = "1134118", title = "稳稳的幸福 - 陈奕迅", cover = "https://s201.lzjoy.com/res/statics/fileupload/normal/202412/56aadfe4674d07dbd2848.png?c5acac598a86147c4a718a85f3db610f911b8939&x-oss-process=image/resize,h_300,m_lfit" },
      { code = "CC-940432", src = "虫虫", kind = "cc", id = "940432", title = "红色高跟鞋 - 蔡健雅", cover = "https://s201.lzjoy.com/res/statics/fileupload/normal/202007/45556d6d5f186151805a8.png?61c25c81b2409f610e4bb57547be7de59cf77c7a&x-oss-process=image/resize,h_300,m_lfit" },
      { code = "CC-1032018", src = "虫虫", kind = "cc", id = "1032018", title = "爱你 - 王心凌", cover = "https://is1-ssl.mzstatic.com/image/thumb/Music211/v4/81/0a/4b/810a4b4a-55ef-d6b1-9bf0-8cc6fe77edee/4719760013385.jpg/300x300bb.jpg" },
      { code = "CC-889499", src = "虫虫", kind = "cc", id = "889499", title = "喜欢你 - 邓紫棋", cover = "https://s201.lzjoy.com/res/statics/fileupload/202004/8894995e875ac7d55a9.jpg?x-oss-process=image/resize,h_300,m_lfit" },
      { code = "BM-88773", src = "BitMidi", kind = "bm", id = "88773", title = "此情可待 - Richard Marx", url = "https://bitmidi.com/uploads/88773.mid", cover = "https://is1-ssl.mzstatic.com/image/thumb/Music211/v4/3f/b7/34/3fb7343b-7393-2393-d4a0-8693493e0189/13UABIM49817.rgb.jpg/300x300bb.jpg" },
      { code = "BM-100927", src = "BitMidi", kind = "bm", id = "100927", title = "昨日重现 - Carpenters", url = "https://bitmidi.com/uploads/100927.mid", cover = "https://is1-ssl.mzstatic.com/image/thumb/Music124/v4/2c/0f/b2/2c0fb2d3-4bb9-a627-e7ad-ac8f403ee155/00602567822301.rgb.jpg/300x300bb.jpg" },
      { code = "BM-104329", src = "BitMidi", kind = "bm", id = "104329", title = "我心永恒 - Celine Dion", url = "https://bitmidi.com/uploads/104329.mid", cover = "https://is1-ssl.mzstatic.com/image/thumb/Music115/v4/ab/5a/96/ab5a9681-e891-8449-53d2-7d358501f97f/mzi.zbauexhy.jpg/300x300bb.jpg" },
      { code = "BM-75292", src = "BitMidi", kind = "bm", id = "75292", title = "月亮河 - Henry Mancini", url = "https://bitmidi.com/uploads/75292.mid", cover = "https://is1-ssl.mzstatic.com/image/thumb/Music7/v4/4f/12/dc/4f12dc2a-d462-858e-b8cc-92707669cde1/dj.tzegvjic.jpg/300x300bb.jpg" },
      { code = "BM-22325", src = "BitMidi", kind = "bm", id = "22325", title = "卡萨布兰卡 - Bertie Higgins", url = "https://bitmidi.com/uploads/22325.mid", cover = "https://is1-ssl.mzstatic.com/image/thumb/Music211/v4/22/3e/91/223e9186-db24-f019-7d01-c370c4247855/634479355172.png/300x300bb.jpg" },
      { code = "BM-81264", src = "BitMidi", kind = "bm", id = "81264", title = "此情永不移 - George Benson", url = "https://bitmidi.com/uploads/81264.mid", cover = "https://is1-ssl.mzstatic.com/image/thumb/Music/44/92/37/mzi.djxlbvzm.jpg/300x300bb.jpg" },
      { code = "BM-16568", src = "BitMidi", kind = "bm", id = "16568", title = "因为爱你 - Shakin' Stevens", url = "https://bitmidi.com/uploads/16568.mid", cover = "https://is1-ssl.mzstatic.com/image/thumb/Music124/v4/16/3a/46/163a4673-4f13-b00c-c0db-73d23ab81380/mzi.zqtvzmrf.jpg/300x300bb.jpg" },
      { code = "BM-69971", src = "BitMidi", kind = "bm", id = "69971", title = "温柔地爱我 - Elvis Presley", url = "https://bitmidi.com/uploads/69971.mid", cover = "https://is1-ssl.mzstatic.com/image/thumb/Music211/v4/3e/63/93/3e6393fb-5fe2-1ef4-1c0d-6452919a351c/828768904824.jpg/300x300bb.jpg" },
      { code = "BM-43591", src = "BitMidi", kind = "bm", id = "43591", title = "无尽的爱 - Lionel Richie", url = "https://bitmidi.com/uploads/43591.mid", cover = "https://is1-ssl.mzstatic.com/image/thumb/Music122/v4/6a/e5/77/6ae577be-6e53-0e50-0824-06c1ef1d18a2/06UMGIM01129.rgb.jpg/300x300bb.jpg" },
    } },
    kid = { label = "儿歌", songs = {
      { code = "MF-TWINKLE", src = "Mfiles", kind = "mf", id = "twinkle", title = "小星星", url = "https://www.mfiles.co.uk/downloads/twinkle-twinkle-little-star.mid", cover = "https://is1-ssl.mzstatic.com/image/thumb/Music124/v4/3f/6d/e0/3f6de059-77b5-a89f-75e2-aded7aef1255/851107005159.jpg/300x300bb.jpg" },
      { code = "MF-FRERE", src = "Mfiles", kind = "mf", id = "frere", title = "两只老虎", url = "https://www.mfiles.co.uk/downloads/frere-jacques.mid", cover = "https://is1-ssl.mzstatic.com/image/thumb/Music124/v4/e8/13/fa/e813fa3e-0cec-6f1a-8629-ebb109175e38/mzi.eqpomhcd.jpg/300x300bb.jpg" },
      { code = "MF-LONDON", src = "Mfiles", kind = "mf", id = "london", title = "伦敦桥要塌了", url = "https://www.mfiles.co.uk/downloads/london-bridge-is-falling-down.mid", cover = "https://is1-ssl.mzstatic.com/image/thumb/Music125/v4/32/b9/10/32b910c8-92a1-448f-a1e5-002c8cd67e27/21UMGIM72879.rgb.jpg/300x300bb.jpg" },
      { code = "MF-ROWBOAT", src = "Mfiles", kind = "mf", id = "rowboat", title = "划船歌", url = "https://www.mfiles.co.uk/downloads/row-row-row-your-boat.mid", cover = "https://is1-ssl.mzstatic.com/image/thumb/Music124/v4/ae/ee/5b/aeee5bb6-c6c0-f84c-f464-7c6ed327f93b/093624887522.jpg/300x300bb.jpg" },
      { code = "MF-MACDONALD", src = "Mfiles", kind = "mf", id = "macdonald", title = "王老先生有块地", url = "https://www.mfiles.co.uk/downloads/old-macdonald-had-a-farm.mid", cover = "https://is1-ssl.mzstatic.com/image/thumb/Music114/v4/c8/e7/ca/c8e7ca30-af5c-f4d3-0143-c022723fffb3/093624884385.jpg/300x300bb.jpg" },
      { code = "MF-HAPPY", src = "Mfiles", kind = "mf", id = "happy", title = "幸福拍手歌", url = "https://www.mfiles.co.uk/downloads/if-youre-happy-and-you-know-it.mid", cover = "https://is1-ssl.mzstatic.com/image/thumb/Music124/v4/38/9f/09/389f0965-2f8d-212d-0e4b-de951e45344a/093624888703.jpg/300x300bb.jpg" },
      { code = "MF-WHEELS", src = "Mfiles", kind = "mf", id = "wheels", title = "公车上的轮子", url = "https://www.mfiles.co.uk/downloads/the-wheels-on-the-bus.mid", cover = "https://is1-ssl.mzstatic.com/image/thumb/Music211/v4/8b/fd/f5/8bfdf544-f307-c70a-5d6b-593e18730d0d/196777841868_Cover.jpg/300x300bb.jpg" },
      { code = "MF-HUMPTY", src = "Mfiles", kind = "mf", id = "humpty", title = "蛋头先生", url = "https://www.mfiles.co.uk/downloads/humpty-dumpty.mid", cover = "https://is1-ssl.mzstatic.com/image/thumb/Music114/v4/a0/27/3f/a0273fc7-ecaa-bd5f-88d3-920aa6fb5a2c/851107005395.jpg/300x300bb.jpg" },
      { code = "MF-BAA", src = "Mfiles", kind = "mf", id = "baa", title = "咩咩黑羊", url = "https://www.mfiles.co.uk/downloads/baa-baa-black-sheep.mid", cover = "https://is1-ssl.mzstatic.com/image/thumb/Music211/v4/22/b1/89/22b18905-6269-5dcd-622d-686be41ba86b/10CMGIM00548.rgb.jpg/300x300bb.jpg" },
      { code = "MF-ROCKABYE", src = "Mfiles", kind = "mf", id = "rockabye", title = "摇篮曲", url = "https://www.mfiles.co.uk/downloads/rock-a-bye-baby-tune-a.mid", cover = "https://is1-ssl.mzstatic.com/image/thumb/Music221/v4/09/06/85/0906855e-e0e1-2aff-04c8-917c90036f35/5063992292469_cover.jpg/300x300bb.jpg" },
      { code = "MF-MUFFIN", src = "Mfiles", kind = "mf", id = "muffin", title = "松饼师", url = "https://www.mfiles.co.uk/downloads/the-muffin-man.mid", cover = "https://is1-ssl.mzstatic.com/image/thumb/Music114/v4/d7/7e/0b/d77e0b5f-c1e7-19b0-cf16-7d64da0c2277/851107005302.jpg/300x300bb.jpg" },
      { code = "MF-BLINDMICE", src = "Mfiles", kind = "mf", id = "blindmice", title = "三只瞎老鼠", url = "https://www.mfiles.co.uk/downloads/three-blind-mice.mid", cover = "https://is1-ssl.mzstatic.com/image/thumb/Music/a6/21/62/mzi.gsixjsxq.jpg/300x300bb.jpg" },
      { code = "MF-POPWEASEL", src = "Mfiles", kind = "mf", id = "popweasel", title = "黄鼠狼出来了", url = "https://www.mfiles.co.uk/downloads/pop-goes-the-weasel.mid", cover = "https://is1-ssl.mzstatic.com/image/thumb/Music124/v4/31/a7/f9/31a7f9e1-24d7-e42f-2ef3-60d201e656f7/00820413115166.rgb.jpg/300x300bb.jpg" },
      { code = "MF-LITTLEBO", src = "Mfiles", kind = "mf", id = "littlebo", title = "小波比", url = "https://www.mfiles.co.uk/downloads/little-bo-peep.mid", cover = "https://is1-ssl.mzstatic.com/image/thumb/Music116/v4/bb/c7/45/bbc7455c-a9ff-1a5d-d0cf-509122e5e78d/21UM1IM35833.rgb.jpg/300x300bb.jpg" },
    } },
    instrumental = { label = "纯音乐", songs = {
      { code = "MF-FURELISE", src = "Mfiles", kind = "mf", id = "furelise", title = "致爱丽丝 - 贝多芬", url = "https://www.mfiles.co.uk/downloads/fur-elise.mid", cover = "https://is1-ssl.mzstatic.com/image/thumb/Music115/v4/65/cb/e2/65cbe295-d928-967d-cb49-f92ea7f23c2c/s05.zzneiwwn.tif/300x300bb.jpg" },
      { code = "MF-MOONLIGHT", src = "Mfiles", kind = "mf", id = "moonlight", title = "月光奏鸣曲 第一乐章 - 贝多芬", url = "https://www.mfiles.co.uk/downloads/moonlight-movement1.mid", cover = "https://is1-ssl.mzstatic.com/image/thumb/Music/y2005/m06/d17/h15/s05.vynhiasc.jpg/300x300bb.jpg" },
      { code = "MF-CANON", src = "Mfiles", kind = "mf", id = "canon", title = "卡农 - 帕赫贝尔", url = "https://www.mfiles.co.uk/downloads/pachelbels-canon-arranged.mid", cover = "https://is1-ssl.mzstatic.com/image/thumb/Music/v4/80/d4/a6/80d4a69a-c7ee-3583-12a4-cc7cb7375645/Cover.jpg/300x300bb.jpg" },
      { code = "MF-CLAIRDELUNE", src = "Mfiles", kind = "mf", id = "clairdelune", title = "月光 - 德彪西", url = "https://www.mfiles.co.uk/downloads/debussy-clair-de-lune.mid", cover = "https://is1-ssl.mzstatic.com/image/thumb/Music/22/3c/0b/mzi.nspfldzl.tif/300x300bb.jpg" },
      { code = "MF-CHOPINNOC", src = "Mfiles", kind = "mf", id = "chopinnoc", title = "夜曲 Op.9 No.2 - 肖邦", url = "https://www.mfiles.co.uk/downloads/chopin-nocturne-op9-no2.mid", cover = "https://is1-ssl.mzstatic.com/image/thumb/Features125/v4/fa/f7/54/faf7540e-3346-b548-55d8-8617ce707554/dj.hbpmuqwc.jpg/300x300bb.jpg" },
      { code = "MF-GYMNO1", src = "Mfiles", kind = "mf", id = "gymno1", title = "裸体舞曲 第一号 - 萨蒂", url = "https://www.mfiles.co.uk/downloads/Gymnopedie1.mid", cover = "https://is1-ssl.mzstatic.com/image/thumb/Music126/v4/23/6b/cc/236bcc20-ab5a-15f8-fa08-dd76e264a09d/06UMGIM56971.rgb.jpg/300x300bb.jpg" },
      { code = "MF-RAINDROP", src = "Mfiles", kind = "mf", id = "raindrop", title = "雨滴前奏曲 - 肖邦", url = "https://www.mfiles.co.uk/downloads/prelude15.mid", cover = "https://is1-ssl.mzstatic.com/image/thumb/Music114/v4/63/97/56/6397568e-a58a-fd6e-5931-131d1ba55e31/00028947773252.rgb.jpg/300x300bb.jpg" },
      { code = "MF-ENTERTAINER", src = "Mfiles", kind = "mf", id = "entertainer", title = "演艺人 - 斯科特·乔普林", url = "https://www.mfiles.co.uk/downloads/The-Entertainer.mid", cover = "https://is1-ssl.mzstatic.com/image/thumb/Music122/v4/24/ae/7c/24ae7c8b-363e-fc74-1b4d-7edf31ebb592/191061443445.jpg/300x300bb.jpg" },
      { code = "MF-BACHPRELUDE", src = "Mfiles", kind = "mf", id = "bachprelude", title = "C大调前奏曲 - 巴赫", url = "https://www.mfiles.co.uk/downloads/book1-prelude01.mid", cover = "https://is1-ssl.mzstatic.com/image/thumb/Music115/v4/37/c3/32/37c3324b-d38b-d948-c148-aef7f51da173/190295179984.jpg/300x300bb.jpg" },
      { code = "MF-WEDDINGMARCH", src = "Mfiles", kind = "mf", id = "weddingmarch", title = "婚礼进行曲 - 门德尔松", url = "https://www.mfiles.co.uk/downloads/mendelssohn-wedding-march.mid", cover = "https://is1-ssl.mzstatic.com/image/thumb/Music114/v4/2b/bd/e9/2bbde963-c831-3335-0739-c828a85fb7a0/018736315428_cover.jpg/300x300bb.jpg" },
      { code = "MF-BRIDAL", src = "Mfiles", kind = "mf", id = "bridal", title = "新娘合唱 - 瓦格纳", url = "https://www.mfiles.co.uk/downloads/wagner-bridal-chorus.mid", cover = "https://is1-ssl.mzstatic.com/image/thumb/Music112/v4/7c/03/32/7c0332dd-a512-7a0f-286b-8ae8a0d97ba9/S_A8720356992607.jpg/300x300bb.jpg" },
      { code = "MF-GNOSSIENNE1", src = "Mfiles", kind = "mf", id = "gnossienne1", title = "玄秘曲 第一号 - 萨蒂", url = "https://www.mfiles.co.uk/downloads/Gnossienne1.mid", cover = "https://is1-ssl.mzstatic.com/image/thumb/Music221/v4/04/59/84/045984a6-45b3-d074-696d-649b02960409/1963620713165.jpg/300x300bb.jpg" },
      { code = "MF-GYMNO3", src = "Mfiles", kind = "mf", id = "gymno3", title = "裸体舞曲 第三号 - 萨蒂", url = "https://www.mfiles.co.uk/downloads/Gymnopedie3.mid", cover = "https://is1-ssl.mzstatic.com/image/thumb/Music124/v4/9c/d9/d3/9cd9d3fb-aee9-925e-c764-44253694c385/4944099212929.jpg/300x300bb.jpg" },
    } },
  }

  local CoverDir = CacheDir .. "/covers"
  local CoverIndexFile = CacheDir .. "/cover_index.json"
  local CoverCatNames = { love = "情歌", kid = "儿歌", instrumental = "纯音乐", other = "其他" }
  local CoverIndex = {}
  local CoverAssetCache = {}
  local CoverByCode = {}
  local CoverByTitle = {}
  local function CoverSanitize(s)
    s = tostring(s or "")
    s = s:gsub("[\\/:*?\"<>|]", "_")
    s = s:gsub("[%c]", " ")
    s = s:gsub("%s+", " ")
    s = s:gsub("^%s+", ""):gsub("%s+$", "")
    if s == "" then s = "未命名" end
    return s
  end
  local function CoverTitleKey(title)
    local s = tostring(title or ""):lower()
    s = s:gsub("%s+%-%s+.*$", "")
    s = s:gsub("[%s%p]", "")
    return s
  end
  for ck, cat in pairs(PIANO_CATS) do
    for _, crec in ipairs(cat.songs) do
      CoverByCode[crec.code] = ck
      local ctk = CoverTitleKey(crec.title)
      if ctk ~= "" and not CoverByTitle[ctk] then CoverByTitle[ctk] = ck end
    end
  end
  local function CoverImageKind(data)
    if type(data) ~= "string" or #data < 100 then return nil end
    local b1 = data:byte(1)
    if b1 == 255 and data:byte(2) == 216 and data:byte(3) == 255 then return "jpg" end
    if b1 == 137 and data:sub(2, 4) == "PNG" then return "png" end
    return nil
  end
  local function CoverRead(path)
    if type(path) ~= "string" or path == "" then return nil end
    if type(isfile) ~= "function" or type(readfile) ~= "function" then return nil end
    local okE, exists = pcall(isfile, path)
    if not okE or not exists then return nil end
    local okR, data = pcall(readfile, path)
    if not okR then return nil end
    local kind = CoverImageKind(data)
    if not kind then return nil end
    return data, kind
  end
  local function CoverEnsureFolder(path)
    if type(isfolder) ~= "function" or type(makefolder) ~= "function" then return end
    local okE, exists = pcall(isfolder, path)
    if not okE or not exists then pcall(makefolder, path) end
  end
  pcall(function()
    CoverEnsureFolder(CoverDir)
    for _, cname in pairs(CoverCatNames) do CoverEnsureFolder(CoverDir .. "/" .. cname) end
  end)
  local function CoverLoadIndex()
    if type(isfile) ~= "function" or type(readfile) ~= "function" then return end
    local okE, exists = pcall(isfile, CoverIndexFile)
    if not okE or not exists then return end
    local okR, raw = pcall(readfile, CoverIndexFile)
    if not okR or type(raw) ~= "string" or raw == "" then return end
    local okD, d = pcall(function() return HttpService:JSONDecode(raw) end)
    if not okD or type(d) ~= "table" then return end
    for k, v in pairs(d) do
      if type(k) == "string" and type(v) == "string" then CoverIndex[k] = v end
    end
  end
  CoverLoadIndex()
  local function CoverSaveIndex()
    if type(writefile) ~= "function" then return end
    local okJ, raw = pcall(function() return HttpService:JSONEncode(CoverIndex) end)
    if okJ and type(raw) == "string" then pcall(writefile, CoverIndexFile, raw) end
  end
  local function CoverKeysFor(rec)
    local keys = {}
    local tk = CoverTitleKey(rec.title)
    if tk ~= "" then keys[#keys + 1] = "T:" .. tk end
    if type(rec.code) == "string" and rec.code ~= "" then keys[#keys + 1] = "C:" .. rec.code end
    return keys, tk
  end
  local function CoverCatFor(rec, tk)
    if type(rec.code) == "string" and CoverByCode[rec.code] then return CoverByCode[rec.code] end
    if tk and CoverByTitle[tk] then return CoverByTitle[tk] end
    return "other"
  end
  local function CoverRelFor(cat, rec)
    local codeText = CoverSanitize(rec.code or ("SONG-" .. tostring(rec.id or "0")))
    local name = CoverSanitize(rec.title) .. " [" .. codeText .. "]"
    return "piano_cache/covers/" .. (CoverCatNames[cat] or "其他") .. "/" .. name
  end
  local function CoverFetchURL(rec)
    if type(rec.cover) == "string" and rec.cover ~= "" then return rec.cover end
    if rec.kind == "cc" and type(rec.id) == "string" and rec.id ~= "" then
      local okF, page = pcall(Fetch, "https://www.gangqinpu.com/cchtml/" .. rec.id .. ".htm")
      if okF and type(page) == "string" then
        local u = page:match('property="og:image"%s+content="([^"]+)"') or page:match("property='og:image'%s+content='([^']+)'")
        if not u then u = page:match('content="([^"]+)"%s+property="og:image"') end
        if u then
          u = HtmlDecode(u)
          if u:match("^https?://") and not u:find("default/logo", 1, true) then return u end
        end
      end
    end
    return nil
  end
  local function CoverFileFor(rec)
    if type(rec) ~= "table" then return nil end
    local keys, tk = CoverKeysFor(rec)
    local dirty = false
    for i = 1, #keys do
      local rel = CoverIndex[keys[i]]
      if type(rel) == "string" and rel ~= "" then
        if CoverRead(Folder .. "/" .. rel) then return Folder .. "/" .. rel, rel end
        CoverIndex[keys[i]] = nil
        dirty = true
      end
    end
    local cat = CoverCatFor(rec, tk)
    local baseRel = CoverRelFor(cat, rec)
    local exts = { "jpg", "png" }
    for i = 1, 2 do
      local rel = baseRel .. "." .. exts[i]
      if CoverRead(Folder .. "/" .. rel) then
        for j = 1, #keys do CoverIndex[keys[j]] = rel end
        CoverSaveIndex()
        return Folder .. "/" .. rel, rel
      end
    end
    local url = CoverFetchURL(rec)
    if not url then
      if dirty then CoverSaveIndex() end
      return nil
    end
    local okGet, data = pcall(Fetch, url)
    if not okGet or type(data) ~= "string" then
      if dirty then CoverSaveIndex() end
      return nil
    end
    local kind = CoverImageKind(data)
    if not kind then
      if dirty then CoverSaveIndex() end
      return nil
    end
    CoverEnsureFolder(CoverDir .. "/" .. (CoverCatNames[cat] or "其他"))
    local rel = baseRel .. "." .. kind
    local path = Folder .. "/" .. rel
    local okW = pcall(writefile, path, data)
    if not okW or not CoverRead(path) then
      if dirty then CoverSaveIndex() end
      return nil
    end
    for j = 1, #keys do CoverIndex[keys[j]] = rel end
    CoverSaveIndex()
    return path, rel
  end
  local function CoverGetAsset(rec)
    local ok, asset = pcall(function()
      local path, rel = CoverFileFor(rec)
      if type(path) ~= "string" or type(rel) ~= "string" then return nil end
      if CoverAssetCache[rel] then return CoverAssetCache[rel] end
      if type(getcustomasset) ~= "function" then return nil end
      local okA, id = pcall(getcustomasset, path)
      if not okA or type(id) ~= "string" or id == "" then
        if type(readfile) == "function" and type(writefile) == "function" then
          local okR, data = pcall(readfile, path)
          local kind = okR and CoverImageKind(data)
          if kind then
            local aliasDir = CoverDir .. "/_load"
            CoverEnsureFolder(aliasDir)
            local aliasPath = aliasDir .. "/" .. CoverSanitize(rec.code or "cover") .. "." .. kind
            local okW = pcall(writefile, aliasPath, data)
            if okW then
              local okB, id2 = pcall(getcustomasset, aliasPath)
              if okB and type(id2) == "string" and id2 ~= "" then
                id = id2
                okA = true
              end
            end
          end
        end
      end
      if okA and type(id) == "string" and id ~= "" then
        CoverAssetCache[rel] = id
        return id
      end
      return nil
    end)
    if ok and type(asset) == "string" and asset ~= "" then return asset end
    return nil
  end
  local recent, favorites = {}, {}
  local dataLoaded = false
  local function LoadData()
    if dataLoaded then return end
    dataLoaded = true
    pcall(function()
      if type(isfile) ~= "function" or type(readfile) ~= "function" then return end
      local okE, exists = pcall(isfile, LibraryFile)
      if not okE or not exists then return end
      local raw = readfile(LibraryFile)
      if type(raw) ~= "string" or raw == "" then return end
      local ok, d = pcall(function() return HttpService:JSONDecode(raw) end)
      if not ok or type(d) ~= "table" then return end
      local seen = {}
      if type(d.recent) == "table" then
        for _, v in ipairs(d.recent) do
          local s = NormalizeSong(v)
          if s and not seen[s.code] and #recent < 20 then
            seen[s.code] = true
            recent[#recent + 1] = s
          end
        end
      end
      seen = {}
      if type(d.favorites) == "table" then
        for _, v in ipairs(d.favorites) do
          local s = NormalizeSong(v)
          if s and not seen[s.code] and #favorites < 50 then
            seen[s.code] = true
            favorites[#favorites + 1] = s
          end
        end
      end
      if type(d.exclude) == "table" then
        for k in pairs(excludeState) do
          if type(d.exclude[k]) == "boolean" then excludeState[k] = d.exclude[k] end
        end
      end
      if type(d.meta) == "table" then
        for code, m in pairs(d.meta) do
          if type(code) == "string" and type(m) == "table" then
            local dm = metaCache[code] or {}
            if tonumber(m.duration) and tonumber(m.duration) > 0 then dm.duration = tonumber(m.duration) end
            if type(m.uploader) == "string" and m.uploader ~= "" then dm.uploader = m.uploader end
            metaCache[code] = dm
          end
        end
      end
      for _, r in ipairs(recent) do
        local dm = metaCache[r.code] or {}
        if r.uploader and r.uploader ~= "" then dm.uploader = r.uploader end
        if r.duration and r.duration > 0 then dm.duration = r.duration end
        if dm.uploader or dm.duration then metaCache[r.code] = dm end
      end
      for _, r in ipairs(favorites) do
        local dm = metaCache[r.code] or {}
        if r.uploader and r.uploader ~= "" then dm.uploader = r.uploader end
        if r.duration and r.duration > 0 then dm.duration = r.duration end
        if dm.uploader or dm.duration then metaCache[r.code] = dm end
      end
      if type(d.hideKeys) == "boolean" then pianoHideKeys = d.hideKeys end
      if type(d.showRange) == "boolean" then pianoShowRange = d.showRange end
      if type(d.unlockView) == "boolean" then pianoUnlockView = d.unlockView end
    end)
  end
  local function SaveData()
    if type(writefile) ~= "function" then return end
    pcall(function()
      local function pack(list)
        local out = {}
        for _, r in ipairs(list) do
          out[#out + 1] = { code = r.code, src = r.src, kind = r.kind, id = r.id, title = r.title, url = r.url, uploader = r.uploader, tone = r.tone, duration = r.duration }
        end
        return out
      end
      writefile(LibraryFile, HttpService:JSONEncode({ recent = pack(recent), favorites = pack(favorites), hideKeys = pianoHideKeys ~= false, showRange = pianoShowRange ~= false, unlockView = pianoUnlockView ~= false, exclude = excludeState, meta = metaCache }))
    end)
  end
  local function FindIn(list, code)
    for i = 1, #list do
      if list[i].code == code then return i, list[i] end
    end
    return nil, nil
  end
  local function IsFavorite(code)
    local idx = FindIn(favorites, code)
    return idx ~= nil
  end
  local function AddRecent(rec)
    LoadData()
    local i = FindIn(recent, rec.code)
    if i then table.remove(recent, i) end
    table.insert(recent, 1, CopySong(rec))
    while #recent > 20 do table.remove(recent) end
    SaveData()
  end
  local function GetBuiltInEvents(id)
    if id == "mcl" then
      return GetMclEvents()
    elseif id == "truth" then
      return GetTruthEvents()
    end
    return nil
  end
  local loadedCode, loadedEvents, loadedInfo = nil, nil, nil
  local function LoadRecord(rec)
    if loadedCode == rec.code and loadedEvents then
      return loadedEvents, loadedInfo
    end
    if rec.kind == "builtin" then
      local ev = GetBuiltInEvents(rec.id)
      if not ev or #ev == 0 then return nil, "内置曲目缺失" end
      loadedCode = rec.code
      loadedEvents = ev
      loadedInfo = { shift = 0, folded = 0 }
      return ev, loadedInfo
    end
    local events, info = LoadSong(rec)
    if type(events) == "table" then
      loadedCode = rec.code
      loadedEvents = events
      loadedInfo = info
    end
    return events, info
  end
  local function BuildPianoUIScope()
  local gui, panel, uiScale, list, box, searchBtn, startBtn, stopBtn, closeBtn, collapseBtn, statusLabel, titleBar, nowBar, nowProgressFill, subtitleLabel, bodyFrame, titleLabel
  local miniGui, miniBar, miniTitle, miniSub, miniTime, miniProgress, miniOpenBtn, miniCloseBtn, miniCover, miniDiscTxt
  local miniBaseEnabled = false
  local topbarWidget, topbarBtn = nil, nil
  local topbarGui = nil
  local lastTopbarCheck = 0
  local topbarCovered = false
  local function TopbarMenuOpen()
    if topbarWidget and (not topbarWidget.Parent or not topbarBtn or not topbarBtn.Parent) then
      topbarWidget, topbarBtn = nil, nil
    end
    if not topbarWidget then
      local ok, w, b = pcall(function()
        local pg = Players.LocalPlayer and Players.LocalPlayer:FindFirstChild("PlayerGui")
        local top = pg and pg:FindFirstChild("TopbarStandard")
        local holders = top and top:FindFirstChild("Holders")
        local left = holders and holders:FindFirstChild("Left")
        local c = left and left:FindFirstChild("TopbarCollapseIcon")
        return c, c and c:FindFirstChild("IconButton")
      end)
      if ok and w and b then topbarWidget, topbarBtn = w, b else return false end
    end
    if topbarBtn.ClipsDescendants == false then return true end
    local ok2, width = pcall(function() return topbarWidget.AbsoluteSize.X end)
    return ok2 and type(width) == "number" and width > 120
  end
  local function TopbarCoversMini()
    if not miniBar then return false end
    if not topbarGui or not topbarGui.Parent then
      local pg = Players.LocalPlayer and Players.LocalPlayer:FindFirstChild("PlayerGui")
      topbarGui = pg and pg:FindFirstChild("TopbarStandard")
    end
    if not topbarGui then return false end
    local mbPos, mbSize = miniBar.AbsolutePosition, miniBar.AbsoluteSize
    if mbSize.X < 4 or mbSize.Y < 4 then return false end
    local mbR, mbB = mbPos.X + mbSize.X, mbPos.Y + mbSize.Y
    local cam = Workspace.CurrentCamera
    local vs = cam and cam.ViewportSize or Vector2.new(800, 500)
    local vw, vh = vs.X, vs.Y
    local ok, desc = pcall(function() return topbarGui:GetDescendants() end)
    if not ok or type(desc) ~= "table" then return false end
    for _, v in ipairs(desc) do
      if v:IsA("GuiButton") and v.Visible then
        local okc, inside, x1, y1, x2, y2 = pcall(function()
          local shown = true
          local up = v
          while up and up ~= topbarGui do
            if up:IsA("GuiObject") and not up.Visible then shown = false; break end
            if up:IsA("LayerCollector") and not up.Enabled then shown = false; break end
            up = up.Parent
          end
          if not shown then return false end
          local p, sz = v.AbsolutePosition, v.AbsoluteSize
          local ax1, ay1, ax2, ay2 = p.X, p.Y, p.X + sz.X, p.Y + sz.Y
          up = v.Parent
          while up and up:IsA("GuiObject") do
            if up.ClipsDescendants then
              local pp, ps = up.AbsolutePosition, up.AbsoluteSize
              if pp.X > ax1 then ax1 = pp.X end
              if pp.Y > ay1 then ay1 = pp.Y end
              if pp.X + ps.X < ax2 then ax2 = pp.X + ps.X end
              if pp.Y + ps.Y < ay2 then ay2 = pp.Y + ps.Y end
              if ax2 <= ax1 + 0.5 or ay2 <= ay1 + 0.5 then return false end
            end
            up = up.Parent
          end
          if ax2 <= 0 or ay2 <= 0 or ax1 >= vw or ay1 >= vh then return false end
          return true, ax1, ay1, ax2, ay2
        end)
        if okc and inside and x2 - x1 > 4 and y2 - y1 > 4 and x1 < mbR - 4 and x2 > mbPos.X + 4 and y1 < mbB - 4 and y2 > mbPos.Y + 4 then
          return true
        end
      end
    end
    return false
  end
  local tabButtons = {}
  local rows = {}
  local results = {}
  local resultSeen = {}
  local activeTab = "result"
  local categoryShown = {}
  local selected = nil
  local searchSeq = 0
  local searching = false
  local searchDone = false
  local searchMsg = ""
  local searchPhTitle, searchPhSub = nil, nil
  local metaQueue, metaQueued, metaWorking = {}, {}, false
  local working = false
  local cancelLoad = false
  local closedUI = false
  local uiBuilt = false
  local conns = {}
  local currentStatus = ""
  local playingRec = nil
  local playingToken = nil
  local playingEndAt = 0
  local playingStartAt = 0
  local playingTotal = 0
  local loadingRec = nil
  local nowBarText = ""
  local nowBarColorKey = -1
  local collapsed = true
  local collapsedSubText = ""
  local collapseTween = nil
  local collapseSeq = 0
  local panelGradient = nil
  local panelCorner = nil
  local eqFrame = nil
  local eqBars = {}
  local eqPulse = { 0, 0, 0, 0 }
  local coverSeq = 0
  local coverAngle = 0
  local confirmOpen = false
  local confirmGui = nil
  local confirmRemLabel = nil
  local function setStatus(s)
    currentStatus = tostring(s or "")
    if statusLabel and statusLabel.Parent then statusLabel.Text = currentStatus end
  end
  local function FmtTime(sec)
    local t = math.max(0, math.floor((tonumber(sec) or 0) + 0.5))
    return string.format("%d:%02d", math.floor(t / 60), t % 60)
  end
  local function Corner(obj, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 6)
    c.Parent = obj
  end
  local function SetMiniCover(assetId)
    if not miniCover then return end
    coverAngle = 0
    miniCover.Rotation = 0
    if type(assetId) == "string" and assetId ~= "" then
      miniCover.Image = assetId
      miniCover.Visible = true
      if miniDiscTxt then miniDiscTxt.Visible = false end
    else
      miniCover.Image = ""
      miniCover.Visible = false
      if miniDiscTxt then miniDiscTxt.Visible = true end
    end
  end
  local function GetUIParent()
    local p = CoreGui
    if type(gethui) == "function" then
      local ok, h = pcall(gethui)
      if ok and h then p = h end
    end
    return p
  end
  local function RemainingSeconds()
    if playingRec and pianoPlaying and pianoToken == playingToken then
      local rem = math.ceil(playingEndAt - os.clock())
      local cap = math.ceil(tonumber(playingTotal) or 0)
      if cap > 0 and rem > cap then rem = cap end
      return math.max(0, rem)
    end
    return nil
  end
  local function ClearPlaying()
    coverSeq = coverSeq + 1
    SetMiniCover(nil)
    playingRec = nil
    playingToken = nil
    playingEndAt = 0
    playingStartAt = 0
    playingTotal = 0
    for i = 1, 4 do eqPulse[i] = 0 end
  end
  local function UpdateNowBar()
    if confirmRemLabel and confirmRemLabel.Parent then
      local remC = RemainingSeconds()
      if remC ~= nil then
        local label = "当前剩余： " .. FmtTime(remC)
        if confirmRemLabel.Text ~= label then confirmRemLabel.Text = label end
      end
    end
    local rem = RemainingSeconds()
    local text, colorKey, color
    if rem ~= nil then
      text = "▶ 剩余 " .. FmtTime(rem) .. " · " .. playingRec.title
      colorKey = 1
      color = Color3.fromRGB(126, 229, 198)
    elseif loadingRec then
      text = "… 正在准备 · " .. loadingRec.title
      colorKey = 2
      color = Color3.fromRGB(132, 178, 255)
    else
      text = "当前未播放 · 选择曲目后点「开始弹奏」"
      colorKey = 0
      color = Color3.fromRGB(125, 139, 170)
    end
    if nowBar then
      if nowBarText ~= text then
        nowBarText = text
        nowBar.Text = text
      end
      if nowBarColorKey ~= colorKey then
        nowBarColorKey = colorKey
        nowBar.TextColor3 = color
      end
    end
    if nowProgressFill then
      local prog = 0
      if rem ~= nil and playingTotal > 0 then
        local left = math.max(0, playingEndAt - os.clock())
        prog = math.max(0, math.min(1, (playingTotal - left) / playingTotal))
      end
      nowProgressFill.Size = UDim2.new(prog, 0, 1, 1)
    end
    if miniTitle then
      local mTitle, mSub, mTime
      if rem ~= nil and playingRec then
        mTitle = playingRec.title
        mSub = "正在播放 · " .. SourceLabel(playingRec)
        mTime = FmtTime(rem)
      elseif loadingRec then
        mTitle = "自动弹钢琴"
        mSub = "正在加载..."
        mTime = "--:--"
      else
        mTitle = "自动弹钢琴"
        mSub = "未播放"
        mTime = "0:00"
      end
      if miniTitle.Text ~= mTitle then miniTitle.Text = mTitle end
      if miniSub.Text ~= mSub then miniSub.Text = mSub end
      if miniTime.Text ~= mTime then miniTime.Text = mTime end
      if miniProgress then
        local mprog = 0
        if rem ~= nil and playingTotal > 0 then
          local mleft = math.max(0, playingEndAt - os.clock())
          mprog = math.max(0, math.min(1, (playingTotal - mleft) / playingTotal))
        end
        miniProgress.Size = UDim2.new(mprog, 0, 1, 1)
      end
    end
  end
  local function CloseConfirm()
    confirmOpen = false
    confirmRemLabel = nil
    if confirmGui then
      pcall(function() confirmGui:Destroy() end)
      confirmGui = nil
    end
  end
  local StartSelected
  local function ShowSwitchConfirm(fromRec, toRec)
    if closedUI or confirmOpen then return end
    if not fromRec or not toRec then return end
    confirmOpen = true
    local ok, err = pcall(function()
      local cg = Instance.new("ScreenGui")
      cg.Name = "PianoSwitchConfirm"
      cg.ResetOnSpawn = false
      cg.IgnoreGuiInset = true
      cg.DisplayOrder = 2147483647
      cg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
      cg.Parent = GetUIParent()
      local overlay = Instance.new("Frame")
      overlay.Size = UDim2.fromScale(1, 1)
      overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
      overlay.BackgroundTransparency = 0.55
      overlay.BorderSizePixel = 0
      overlay.Active = true
      overlay.Parent = cg
      local card = Instance.new("Frame")
      card.Size = UDim2.new(0, 316, 0, 0)
      card.AutomaticSize = Enum.AutomaticSize.Y
      card.AnchorPoint = Vector2.new(0.5, 0.5)
      card.Position = UDim2.fromScale(0.5, 0.5)
      card.BackgroundColor3 = Color3.fromRGB(17, 23, 38)
      card.BorderSizePixel = 0
      card.Parent = overlay
      Corner(card, 14)
      local stroke = Instance.new("UIStroke")
      stroke.Thickness = 1
      stroke.Color = Color3.fromRGB(62, 80, 116)
      stroke.Transparency = 0.15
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
      layout.Padding = UDim.new(0, 10)
      layout.Parent = card
      local title = Instance.new("TextLabel")
      title.LayoutOrder = 1
      title.Size = UDim2.new(1, 0, 0, 22)
      title.BackgroundTransparency = 1
      title.Font = Enum.Font.GothamBold
      title.TextSize = 16
      title.TextColor3 = Color3.fromRGB(244, 247, 255)
      title.TextXAlignment = Enum.TextXAlignment.Left
      title.Text = "切换音乐？"
      title.Parent = card
      local body = Instance.new("TextLabel")
      body.LayoutOrder = 2
      body.Size = UDim2.new(1, 0, 0, 0)
      body.AutomaticSize = Enum.AutomaticSize.Y
      body.BackgroundTransparency = 1
      body.Font = Enum.Font.Gotham
      body.TextSize = 11
      body.TextColor3 = Color3.fromRGB(198, 211, 234)
      body.TextWrapped = true
      body.TextXAlignment = Enum.TextXAlignment.Left
      body.TextYAlignment = Enum.TextYAlignment.Top
      body.Text = "当前播放  " .. fromRec.title .. "\n" .. fromRec.code
      body.Parent = card
      local rem = Instance.new("TextLabel")
      rem.LayoutOrder = 3
      rem.Size = UDim2.new(1, 0, 0, 14)
      rem.BackgroundTransparency = 1
      rem.Font = Enum.Font.Gotham
      rem.TextSize = 10
      rem.TextColor3 = Color3.fromRGB(126, 229, 198)
      rem.TextXAlignment = Enum.TextXAlignment.Left
      local curRem = RemainingSeconds()
      rem.Text = "当前剩余  " .. FmtTime(curRem or 0)
      rem.Parent = card
      confirmRemLabel = rem
      local target = Instance.new("TextLabel")
      target.LayoutOrder = 4
      target.Size = UDim2.new(1, 0, 0, 0)
      target.AutomaticSize = Enum.AutomaticSize.Y
      target.BackgroundTransparency = 1
      target.Font = Enum.Font.Gotham
      target.TextSize = 11
      target.TextColor3 = Color3.fromRGB(232, 240, 255)
      target.TextWrapped = true
      target.TextXAlignment = Enum.TextXAlignment.Left
      target.Text = "切换到  " .. toRec.title .. "\n" .. toRec.code
      target.Parent = card
      local row = Instance.new("Frame")
      row.LayoutOrder = 5
      row.Size = UDim2.new(1, 0, 0, 36)
      row.BackgroundTransparency = 1
      row.Parent = card
      local cancelBtn = Instance.new("TextButton")
      cancelBtn.Size = UDim2.new(0.5, -5, 1, 0)
      cancelBtn.Position = UDim2.new(0, 0, 0, 0)
      cancelBtn.BackgroundColor3 = Color3.fromRGB(27, 36, 55)
      cancelBtn.BorderSizePixel = 0
      cancelBtn.Font = Enum.Font.GothamBold
      cancelBtn.TextSize = 12
      cancelBtn.TextColor3 = Color3.fromRGB(190, 204, 228)
      cancelBtn.Text = "取消"
      cancelBtn.Parent = row
      Corner(cancelBtn, 9)
      local okBtn = Instance.new("TextButton")
      okBtn.Size = UDim2.new(0.5, -5, 1, 0)
      okBtn.Position = UDim2.new(0.5, 5, 0, 0)
      okBtn.BackgroundColor3 = Color3.fromRGB(30, 170, 116)
      okBtn.BorderSizePixel = 0
      okBtn.Font = Enum.Font.GothamBold
      okBtn.TextSize = 12
      okBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
      okBtn.Text = "确定切换"
      okBtn.Parent = row
      Corner(okBtn, 9)
      local decided = false
      local function FinishCancel()
        if decided then return end
        decided = true
        CloseConfirm()
        setStatus("已取消切换\n继续播放: " .. fromRec.title .. " · " .. fromRec.code)
      end
      local function FinishConfirm()
        if decided then return end
        decided = true
        CloseConfirm()
        selected = toRec
        StopPiano()
        ClearPlaying()
        loadingRec = nil
        setStatus("正在切换: " .. toRec.title .. "\n" .. SourceLabel(toRec))
        StartSelected(true)
      end
      cancelBtn.Activated:Connect(FinishCancel)
      okBtn.Activated:Connect(FinishConfirm)
      confirmGui = cg
    end)
    if not ok then
      CloseConfirm()
      WindUI:Notify({ Title = "钢琴曲库", Content = "确认弹窗创建失败: " .. tostring(err):sub(1, 60), Duration = 4 })
    end
  end
  local function ShuffleCategory(key)
    local cat = PIANO_CATS[key]
    if not cat then return end
    local src = cat.songs
    local out = {}
    for i = 1, #src do out[i] = src[i] end
    for i = #out, 2, -1 do
      local j = math.random(1, i)
      out[i], out[j] = out[j], out[i]
    end
    categoryShown[key] = out
  end
  local function GetActiveList()
    local cat = PIANO_CATS[activeTab]
    if cat then return categoryShown[activeTab] or cat.songs end
    if activeTab == "builtin" then return BUILTINS
    elseif activeTab == "recent" then return recent
    elseif activeTab == "fav" then return favorites
    end
    return results
  end
  local RenderList
  local function ApplyStarStyle(star, fav)
    if not star then return end
    star.Text = fav and "★" or "☆"
    star.TextColor3 = fav and Color3.fromRGB(255, 210, 102) or Color3.fromRGB(127, 140, 168)
    star.BackgroundColor3 = fav and Color3.fromRGB(58, 47, 22) or Color3.fromRGB(27, 35, 53)
  end
  local function ToggleFavorite(rec)
    if not rec then return end
    local idx = FindIn(favorites, rec.code)
    local adding = idx == nil
    if adding then
      favorites[#favorites + 1] = CopySong(rec)
      while #favorites > 50 do table.remove(favorites, 1) end
      setStatus("已收藏\n" .. rec.title .. " · " .. rec.code)
    else
      table.remove(favorites, idx)
      setStatus("已取消收藏\n" .. rec.title .. " · " .. rec.code)
    end
    SaveData()
    for _, item in ipairs(rows) do
      if item.rec.code == rec.code and item.star then
        ApplyStarStyle(item.star, adding)
      end
    end
    if activeTab == "fav" and not adding then
      if selected and selected.code == rec.code then selected = nil end
      RenderList()
      if #favorites == 0 then setStatus("还没有收藏音乐\n点歌曲右侧 ☆ 收藏") end
    end
  end
  local function UpdateHighlight()
    for _, item in ipairs(rows) do
      local active = selected and item.rec.code == selected.code
      item.btn.BackgroundColor3 = active and Color3.fromRGB(36, 65, 108) or Color3.fromRGB(21, 28, 44)
      if item.stroke then
        item.stroke.Color = active and Color3.fromRGB(91, 149, 255) or Color3.fromRGB(41, 51, 74)
        item.stroke.Transparency = active and 0.15 or 0.45
      end
    end
  end
  local QueueMeta
  local function GetRecMeta(rec)
    local m = metaCache[rec.code]
    local dur = tonumber(rec.duration) or (m and tonumber(m.duration))
    if not (dur and dur > 0) then dur = nil end
    local up = (type(rec.uploader) == "string" and rec.uploader ~= "") and rec.uploader or (m and m.uploader)
    if not (type(up) == "string" and up ~= "") then up = nil end
    return dur, up
  end
  local function RefreshMetaForCode(code)
    for _, item in ipairs(rows) do
      if item.rec.code == code and item.RefreshMeta then pcall(item.RefreshMeta) end
    end
  end
  local function RecInfoText(rec)
    local dur, up = GetRecMeta(rec)
    local parts = { "来源：" .. SourceLabel(rec), "上传者：" .. (up or "未标注") }
    if dur then parts[#parts + 1] = FmtTime(dur) end
    return table.concat(parts, " · ")
  end
  local function SelectRecord(rec)
    selected = rec
    UpdateHighlight()
    if rec then
      setStatus("已选: " .. rec.title .. "\n" .. RecInfoText(rec) .. " · 点「开始弹奏」")
    end
  end
  local function RefreshSearchPlaceholder()
    if not searchPhTitle or not searchPhSub then return end
    if searching then
      searchPhTitle.Text = "搜索中..."
      searchPhSub.Text = searchMsg ~= "" and searchMsg or "正在检索多个曲谱来源，请稍候"
    elseif searchDone then
      searchPhTitle.Text = "没有找到可弹奏的曲目"
      searchPhSub.Text = searchMsg ~= "" and searchMsg or "换个关键词，或调整上方排除条件再试"
    else
      searchPhTitle.Text = "还没有搜索结果"
      searchPhSub.Text = "输入歌名后点「搜索」，结果会显示在这里"
    end
  end
  RenderList = function()
    if not list then return end
    searchPhTitle, searchPhSub = nil, nil
    for _, ch in ipairs(list:GetChildren()) do
      if ch.ClassName == "Frame" or ch.ClassName == "TextButton" or ch.ClassName == "TextLabel" then ch:Destroy() end
    end
    rows = {}
    local data = GetActiveList()
    if selected then
      local _, found = FindIn(data, selected.code)
      selected = found
    end
    if #data == 0 and activeTab == "result" then
      local ph = Instance.new("Frame")
      ph.Size = UDim2.new(1, -8, 0, 154)
      ph.BackgroundTransparency = 1
      ph.Parent = list
      local phIcon = Instance.new("TextLabel")
      phIcon.Position = UDim2.new(0, 0, 0, 28)
      phIcon.Size = UDim2.new(1, 0, 0, 30)
      phIcon.BackgroundTransparency = 1
      phIcon.Text = "♪"
      phIcon.Font = Enum.Font.GothamBold
      phIcon.TextSize = 25
      phIcon.TextColor3 = Color3.fromRGB(63, 82, 122)
      phIcon.Parent = ph
      local phTitle = Instance.new("TextLabel")
      phTitle.Position = UDim2.new(0, 10, 0, 63)
      phTitle.Size = UDim2.new(1, -20, 0, 20)
      phTitle.BackgroundTransparency = 1
      phTitle.Font = Enum.Font.GothamBold
      phTitle.TextSize = 12
      phTitle.TextColor3 = Color3.fromRGB(190, 203, 228)
      phTitle.TextXAlignment = Enum.TextXAlignment.Center
      phTitle.Parent = ph
      local phSub = Instance.new("TextLabel")
      phSub.Position = UDim2.new(0, 14, 0, 86)
      phSub.Size = UDim2.new(1, -28, 0, 40)
      phSub.BackgroundTransparency = 1
      phSub.Font = Enum.Font.Gotham
      phSub.TextSize = 9
      phSub.TextColor3 = Color3.fromRGB(112, 129, 162)
      phSub.TextWrapped = true
      phSub.TextXAlignment = Enum.TextXAlignment.Center
      phSub.TextYAlignment = Enum.TextYAlignment.Top
      phSub.Parent = ph
      searchPhTitle, searchPhSub = phTitle, phSub
      RefreshSearchPlaceholder()
    end
    for i = 1, #data do
      local r = data[i]
      local row = Instance.new("Frame")
      row.Size = UDim2.new(1, -8, 0, 40)
      row.BackgroundTransparency = 1
      row.Parent = list
      local rowBtn = Instance.new("TextButton")
      rowBtn.Size = UDim2.new(1, -42, 1, 0)
      rowBtn.BackgroundColor3 = (selected and selected.code == r.code) and Color3.fromRGB(36, 65, 108) or Color3.fromRGB(21, 28, 44)
      rowBtn.BorderSizePixel = 0
      rowBtn.Text = ""
      rowBtn.AutoButtonColor = true
      rowBtn.Parent = row
      Corner(rowBtn, 10)
      local rowStroke = Instance.new("UIStroke")
      rowStroke.Color = (selected and selected.code == r.code) and Color3.fromRGB(91, 149, 255) or Color3.fromRGB(41, 51, 74)
      rowStroke.Thickness = 1
      rowStroke.Transparency = 0.45
      rowStroke.Parent = rowBtn
      local fav = IsFavorite(r.code)
      local titleLb = Instance.new("TextLabel")
      titleLb.Size = UDim2.new(1, -68, 0, 18)
      titleLb.Position = UDim2.new(0, 10, 0, 3)
      titleLb.BackgroundTransparency = 1
      titleLb.Text = r.title
      titleLb.TextColor3 = Color3.fromRGB(236, 241, 252)
      titleLb.TextSize = 12
      titleLb.Font = Enum.Font.GothamBold
      titleLb.TextXAlignment = Enum.TextXAlignment.Left
      titleLb.TextTruncate = Enum.TextTruncate.AtEnd
      titleLb.Parent = rowBtn
      local durPill = Instance.new("Frame")
      durPill.Position = UDim2.new(1, -51, 0, 3)
      durPill.Size = UDim2.new(0, 43, 0, 16)
      durPill.BackgroundColor3 = Color3.fromRGB(27, 36, 57)
      durPill.BorderSizePixel = 0
      durPill.Parent = rowBtn
      Corner(durPill, 8)
      local durLb = Instance.new("TextLabel")
      durLb.Size = UDim2.new(1, 0, 1, 0)
      durLb.BackgroundTransparency = 1
      durLb.Text = "--:--"
      durLb.Font = Enum.Font.GothamBold
      durLb.TextSize = 9
      durLb.TextColor3 = Color3.fromRGB(162, 186, 228)
      durLb.Parent = durPill
      local codeLb = Instance.new("TextLabel")
      codeLb.Size = UDim2.new(1, -20, 0, 14)
      codeLb.Position = UDim2.new(0, 10, 0, 21)
      codeLb.BackgroundTransparency = 1
      codeLb.Text = ""
      codeLb.TextColor3 = Color3.fromRGB(132, 147, 178)
      codeLb.TextSize = 9
      codeLb.Font = Enum.Font.Gotham
      codeLb.TextXAlignment = Enum.TextXAlignment.Left
      codeLb.TextTruncate = Enum.TextTruncate.AtEnd
      codeLb.Parent = rowBtn
      local function RefreshMeta()
        local dur, up = GetRecMeta(r)
        durLb.Text = dur and FmtTime(dur) or "--:--"
        codeLb.Text = "来源：" .. SourceLabel(r) .. " · 上传者：" .. (up or "未标注")
      end
      RefreshMeta()
      rowBtn.MouseButton1Click:Connect(Guard("SelectRecord", function() SelectRecord(r) end))
      local star = Instance.new("TextButton")
      star.Size = UDim2.new(0, 32, 0, 32)
      star.Position = UDim2.new(1, -37, 0, 4)
      star.BorderSizePixel = 0
      star.AutoButtonColor = true
      star.Font = Enum.Font.GothamBold
      star.TextSize = 16
      star.Parent = row
      Corner(star, 9)
      ApplyStarStyle(star, fav)
      star.MouseButton1Click:Connect(Guard("Favorite", function() ToggleFavorite(r) end))
      rows[#rows + 1] = { btn = rowBtn, star = star, rec = r, frame = row, stroke = rowStroke, titleLb = titleLb, durLb = durLb, metaLb = codeLb, RefreshMeta = RefreshMeta }
    end
    list.CanvasSize = UDim2.new(0, 0, 0, #data * 44 + 8)
    UpdateHighlight()
    for _, r in ipairs(data) do QueueMeta(r) end
  end
  QueueMeta = function(rec)
    if closedUI or not rec or type(rec.code) ~= "string" or rec.code == "" then return end
    if metaQueued[rec.code] then return end
    local dur, up = GetRecMeta(rec)
    local needDur = not dur
    local needUp = rec.kind == "cc" and not up
    if not (needDur or needUp) then return end
    metaQueued[rec.code] = true
    metaQueue[#metaQueue + 1] = CopySong(rec)
    if metaWorking then return end
    metaWorking = true
    task.spawn(Guard("MetaThread", function()
      while #metaQueue > 0 do
        if closedUI or not IsRunActive() then break end
        local x = table.remove(metaQueue, 1)
        local cm = metaCache[x.code] or {}
        local changed = false
        if not (tonumber(cm.duration) and tonumber(cm.duration) > 0) then
          local ok, events, info = pcall(LoadRecord, x)
          if ok and type(events) == "table" and #events > 0 then
            local d = EventsDuration(events)
            if d > 0 then cm.duration = d; changed = true end
          end
          if ok and type(info) == "table" and type(info.uploader) == "string" and info.uploader ~= "" then
            cm.uploader = info.uploader; changed = true
          end
        end
        if x.kind == "cc" and not (type(cm.uploader) == "string" and cm.uploader ~= "") then
          local page = Fetch("https://www.gangqinpu.com/cchtml/" .. tostring(x.id) .. ".htm")
          if page then
            local pageUp = page:match('by:%s*<a[^>]->([^<]+)</a>')
            if not pageUp then pageUp = page:match('"contributor"%s*:%s*{[^}]-"name"%s*:%s*"([^"]+)"') end
            if pageUp then
              cm.uploader = HtmlDecode(pageUp):gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
              changed = true
            end
          end
        end
        metaQueued[x.code] = nil
        if changed then
          metaCache[x.code] = cm
          RefreshMetaForCode(x.code)
          SaveData()
        end
        task.wait(0.04)
      end
      metaWorking = false
      if closedUI then metaQueue = {}; metaQueued = {} end
    end))
  end
  local function UpdateTabs()
    for k, b in pairs(tabButtons) do
      local active = k == activeTab
      b.BackgroundColor3 = active and Color3.fromRGB(34, 63, 108) or Color3.fromRGB(18, 25, 40)
      b.TextColor3 = active and Color3.fromRGB(245, 248, 255) or Color3.fromRGB(145, 160, 190)
    end
  end
  local function SetTab(key)
    local cat = PIANO_CATS[key]
    if cat then ShuffleCategory(key) end
    activeTab = key
    UpdateTabs()
    RenderList()
    if cat then
      if selected then
        setStatus("已选: " .. selected.title .. "\n" .. RecInfoText(selected) .. " · 点「开始弹奏」")
      else
        setStatus(cat.label .. " · 随机展示 " .. #GetActiveList() .. " 首\n点选一首音乐后点「开始弹奏」")
      end
    elseif key == "recent" and #recent == 0 then
      setStatus("还没有最近弹奏记录\n播放一首音乐后会自动出现在这里")
    elseif key == "fav" and #favorites == 0 then
      setStatus("还没有收藏音乐\n点歌曲右侧 ☆ 收藏")
    elseif key == "result" and #results == 0 then
      setStatus(searching and "正在搜索校验..." or "输入歌名，点「搜索」\n自动校验并排除不适配版本")
    elseif selected then
      setStatus("已选: " .. selected.title .. "\n" .. RecInfoText(selected))
    else
      setStatus("选择一首音乐后点「开始弹奏」")
    end
  end
  local function AddResults(items)
    for _, r in ipairs(items) do
      if r.code and not resultSeen[r.code] then
        resultSeen[r.code] = true
        results[#results + 1] = r
      end
    end
    if activeTab == "result" then RenderList() end
  end
  local function RemoveResult(code)
    for i = #results, 1, -1 do
      if results[i].code == code then table.remove(results, i); break end
    end
    resultSeen[code] = nil
    if selected and selected.code == code then selected = nil end
    if activeTab == "result" then RenderList() end
  end
  local function DoSearch()
    local q = box.Text:gsub("^%s+", ""):gsub("%s+$", "")
    if q == "" then setStatus("先输入歌名、拼音或首字母"); return end
    searchSeq = searchSeq + 1
    local seq = searchSeq
    searching = true
    searchDone = false
    searchMsg = "正在搜索：虫虫钢琴..."
    cancelLoad = true
    results = {}
    resultSeen = {}
    selected = nil
    activeTab = "result"
    UpdateTabs()
    RenderList()
    setStatus("搜索中：虫虫钢琴...")
    task.spawn(Guard("SearchThread", function()
      local function Alive()
        return seq == searchSeq and not closedUI and IsRunActive()
      end
      local function Stage(listMsg, topMsg)
        if not Alive() then return false end
        searchMsg = listMsg
        RefreshSearchPlaceholder()
        if topMsg then setStatus(topMsg) end
        return true
      end
      local cc, e1 = SearchCC(q)
      if not Alive() then return end
      Stage("虫虫钢琴 " .. #cc .. " 首 · 正在查询 BitMidi...", "搜索中：候选" .. #cc .. "首 | 查 BitMidi...")
      local bm, e2 = SearchBM(q)
      if not Alive() then return end
      Stage("BitMidi " .. #bm .. " 首 · 正在查询 MidiWorld...", "搜索中：候选" .. (#cc + #bm) .. "首 | 查 MidiWorld...")
      local mw, e3 = SearchMW(q)
      if not Alive() then return end
      Stage("MidiWorld " .. #mw .. " 首 · 正在查询 MidiCities...", "搜索中：候选" .. (#cc + #bm + #mw) .. "首 | 查 MidiCities...")
      local mc, e4 = SearchMC(q)
      if not Alive() then return end
      Stage("MidiCities " .. #mc .. " 首 · 正在查询 Mutopia...", "搜索中：候选" .. (#cc + #bm + #mw + #mc) .. "首 | 查 Mutopia...")
      local mp, e5 = SearchMP(q)
      if not Alive() then return end
      Stage("Mutopia " .. #mp .. " 首 · 正在查询 Mfiles...", "搜索中：候选" .. (#cc + #bm + #mw + #mc + #mp) .. "首 | 查 Mfiles...")
      local mf, e6 = SearchMF(q)
      if not Alive() then return end
      local cands = {}
      local groups = { cc, bm, mw, mc, mp, mf }
      for i = 1, 4 do
        for g = 1, #groups do
          local x = groups[g][i]
          if x then cands[#cands + 1] = x end
        end
      end
      local total = #cands
      local maxTry = math.min(total, 14)
      local checked, rejected, failed = 0, 0, 0
      local lastFail = nil
      if total > 0 then
        Stage("找到候选 " .. total .. " 首\n正在校验可弹版本 0/" .. maxTry, "找到候选" .. total .. "首\n校验可弹 0/" .. maxTry .. " ...")
      else
        Stage("各来源暂未返回候选曲目", "搜索中：未找到候选")
      end
      for i = 1, total do
        if #results >= 8 or checked >= maxTry then break end
        if not Alive() then return end
        local r = cands[i]
        checked = checked + 1
        local ok, events, info = pcall(LoadRecord, r)
        if not Alive() then return end
        if ok and type(events) == "table" and #events > 0 then
          local d = EventsDuration(events)
          local up = (type(info) == "table" and type(info.uploader) == "string" and info.uploader ~= "") and info.uploader or nil
          if d > 0 then r.duration = d end
          if up then r.uploader = up end
          local dm = metaCache[r.code] or {}
          if d > 0 then dm.duration = d end
          if up then dm.uploader = up end
          if dm.duration or dm.uploader then metaCache[r.code] = dm end
          AddResults({ r })
        else
          local reasonText = ok and tostring(info or "") or tostring(events or "")
          local code = reasonText:match("^(%u+)|")
          if code == "RANGE" or code == "SHORT" then
            rejected = rejected + 1
          else
            failed = failed + 1
            lastFail = reasonText
          end
        end
        if not Alive() then return end
        if #results < 8 and checked < maxTry then
          local valMsg = "校验可弹 " .. checked .. "/" .. maxTry .. "\n通过 " .. #results .. " · 排除 " .. (rejected + failed)
          searchMsg = valMsg
          RefreshSearchPlaceholder()
          setStatus(valMsg)
        end
      end
      searching = false
      searchDone = true
      local finalMsg
      if #results == 0 then
        local err = e1 or e2 or e3 or e4 or e5 or e6
        if total == 0 then
          finalMsg = "无适配结果 · 候选 虫" .. #cc .. " B" .. #bm .. " MW" .. #mw .. " MC" .. #mc .. " MP" .. #mp .. " MF" .. #mf .. "\n" .. (err and tostring(err):sub(1, 32) or "已过滤简易/移调/无关版本")
        elseif rejected == 0 and failed > 0 then
          finalMsg = "校验失败\n" .. tostring(lastFail or "网络或曲谱下载失败"):sub(1, 34)
        else
          local line2 = "已校验" .. checked .. "首 · 排除" .. rejected .. "首"
          if failed > 0 then line2 = line2 .. " · 失败" .. failed .. "首" end
          finalMsg = "没有可弹结果\n" .. line2
        end
      else
        local line2 = "校验" .. checked .. "/" .. maxTry .. " · 已排除" .. rejected .. "首"
        if failed > 0 then line2 = line2 .. " · 失败" .. failed .. "首" end
        line2 = line2 .. " · 候选" .. total .. "首"
        finalMsg = "搜索完成 可弹" .. #results .. "首\n" .. line2
      end
      searchMsg = finalMsg
      if activeTab == "result" then RenderList() end
      SaveData()
      if working then return end
      setStatus(finalMsg)
    end))
  end
  local function PlayRecord(rec, events)
    if closedUI then return end
    if pianoPlaying then setStatus("正在演奏中，先点停止"); return end
    local env = FindPianoEnv()
    if not env then setStatus("未找到钢琴脚本 Main"); return end
    if env.PlayingEnabled ~= true then setStatus("请先坐到钢琴前进入弹奏状态"); return end
    local play = MakeMclPlayer(env)
    if not play then setStatus("未找到 SoundFolder"); return end
    pianoPlaying = true
    pianoToken += 1
    local token = pianoToken
    local last = events[#events]
    local totalDur = math.max(0, (tonumber(last[1]) or 0) + (tonumber(last[2]) or 0))
    local titleText = "[" .. SourceLabel(rec) .. "] " .. rec.title
    local warmShapes = {
      { 25, 29, 32, 36 },
      { 25, 27, 29, 32 },
      { 25, 29, 32, 34 },
      { 36, 32, 29, 25 },
      { 34, 32, 29, 27 },
    }
    local warmShape = warmShapes[math.random(1, #warmShapes)]
    local warmPlan = {}
    local warmDur = 0
    for i = 1, #warmShape do
      local wk = warmShape[i]
      warmDur += (i == 1 and (0.14 + math.random() * 0.16) or (0.09 + math.random() * 0.20))
      local hold = (i == #warmShape) and (0.65 + math.random() * 0.60) or (0.30 + math.random() * 0.65)
      local vel = 0.18 + (i / #warmShape) * 0.10 + math.random() * 0.06
      table.insert(warmPlan, { at = warmDur, key = wk, vel = vel, hold = hold })
    end
    warmDur += 0.50 + math.random() * 0.30
    local t0 = os.clock() + warmDur
    playingRec = rec
    playingToken = token
    playingStartAt = t0
    playingTotal = totalDur
    playingEndAt = t0 + totalDur
    loadingRec = nil
    for i = 1, 4 do eqPulse[i] = 0 end
    UpdateNowBar()
    coverSeq = coverSeq + 1
    local coverToken = coverSeq
    SetMiniCover(nil)
    task.spawn(function()
      local asset = CoverGetAsset(rec)
      if closedUI or coverSeq ~= coverToken or not pianoPlaying or pianoToken ~= token or playingRec ~= rec then return end
      if asset then SetMiniCover(asset) end
    end)
    AddRecent(rec)
    if activeTab == "recent" then RenderList() end
    task.spawn(function()
      local warmStart = os.clock()
      setStatus("准备弹奏: " .. #events .. "音 · " .. FmtTime(totalDur) .. "\n" .. titleText)
      for w = 1, #warmPlan do
        if not pianoPlaying or pianoToken ~= token or not IsRunActive() then return end
        if env.PlayingEnabled ~= true then
          StopPiano()
          ClearPlaying()
          UpdateNowBar()
          setStatus("已离开钢琴，停止")
          return
        end
        local wd = (warmStart + warmPlan[w].at) - os.clock()
        if wd > 0 then task.wait(wd) end
        if not pianoPlaying or pianoToken ~= token or not IsRunActive() then return end
        pcall(play, warmPlan[w].key, warmPlan[w].vel, warmPlan[w].hold)
        local wband = 1 + math.floor(((warmPlan[w].key - 1) * 4) / 61)
        local wlvl = 0.20 + warmPlan[w].vel * 0.35
        if wlvl > eqPulse[wband] then eqPulse[wband] = wlvl end
      end
      local pause = t0 - os.clock()
      if pause > 0 then task.wait(pause) end
      if not pianoPlaying or pianoToken ~= token or not IsRunActive() then return end
      if env.PlayingEnabled ~= true then
        StopPiano()
        ClearPlaying()
        UpdateNowBar()
        setStatus("已离开钢琴，停止")
        return
      end
      setStatus("开始弹奏: " .. #events .. "音 · " .. FmtTime(totalDur) .. "\n" .. titleText)
      for i = 1, #events do
        if not pianoPlaying or pianoToken ~= token or not IsRunActive() then return end
        if env.PlayingEnabled ~= true then
          StopPiano()
          ClearPlaying()
          UpdateNowBar()
          setStatus("已离开钢琴，停止")
          return
        end
        local delay = (t0 + events[i][1]) - os.clock()
        if delay > 0 then task.wait(delay) end
        if not pianoPlaying or pianoToken ~= token or not IsRunActive() then return end
        local ok, err = pcall(play, events[i][3], events[i][4], events[i][2])
        if not ok then
          StopPiano()
          ClearPlaying()
          UpdateNowBar()
          setStatus("发声调用失败: " .. tostring(err):sub(1, 100))
          return
        end
        local key = math.max(1, math.min(61, tonumber(events[i][3]) or 1))
        local band = 1 + math.floor(((key - 1) * 4) / 61)
        local energy = 0.3 + (tonumber(events[i][4]) or 0.5) * 0.85
        if energy > eqPulse[band] then eqPulse[band] = energy end
        if band > 1 then
          local side = energy * 0.55
          if side > eqPulse[band - 1] then eqPulse[band - 1] = side end
        end
        if band < 4 then
          local side = energy * 0.55
          if side > eqPulse[band + 1] then eqPulse[band + 1] = side end
        end
      end
      task.wait(0.75 + math.random() * 0.35)
      if pianoPlaying and pianoToken == token and IsRunActive() and env.PlayingEnabled == true then
        local tailShapes = {
          { 32, 29, 25 },
          { 34, 32, 27, 25 },
          { 36, 32, 29, 25 },
          { 29, 25 },
          { 34, 29, 25 },
        }
        local tailShape = tailShapes[math.random(1, #tailShapes)]
        for j = 1, #tailShape do
          if not pianoPlaying or pianoToken ~= token or not IsRunActive() then return end
          if env.PlayingEnabled ~= true then break end
          local tk = tailShape[j]
          local hold = (j == #tailShape) and (0.75 + math.random() * 0.65) or (0.30 + math.random() * 0.55)
          pcall(play, tk, 0.17 + math.random() * 0.10, hold)
          local tband = 1 + math.floor(((tk - 1) * 4) / 61)
          if eqPulse[tband] < 0.22 then eqPulse[tband] = 0.22 end
          if j < #tailShape then task.wait(0.09 + math.random() * 0.18) end
        end
      end
      task.wait(1.15)
      if pianoPlaying and pianoToken == token and IsRunActive() then
        pianoPlaying = false
        ClearPlaying()
        UpdateNowBar()
        setStatus("演奏完毕\n" .. titleText)
        WindUI:Notify({ Title = "钢琴曲库", Content = "演奏完毕: " .. rec.title, Duration = 3 })
      end
    end)
  end
  StartSelected = function(skipConfirm)
    if closedUI or confirmOpen then return end
    if searching then setStatus("正在搜索校验中，请稍等\n完成后只显示能弹的版本"); return end
    if not selected then
      setStatus(activeTab == "result" and (searching and "还在搜索，请稍等" or "没有选中的搜索结果") or "先点选一首音乐")
      return
    end
    if working then setStatus("正在处理，请稍等"); return end
    if pianoPlaying then
      if playingRec and playingRec.code == selected.code then
        local rem = RemainingSeconds()
        setStatus("这首正在播放中" .. (rem ~= nil and (" · 剩余 " .. FmtTime(rem)) or "") .. "\n" .. RecInfoText(playingRec))
        return
      end
      if playingRec and not skipConfirm then
        ShowSwitchConfirm(playingRec, selected)
        return
      end
      if not skipConfirm then
        setStatus("正在演奏中，先点停止"); return
      end
      StopPiano()
      ClearPlaying()
    end
    local rec = selected
    working = true
    cancelLoad = false
    loadingRec = rec
    UpdateNowBar()
    setStatus("准备弹奏: " .. rec.title .. "\n" .. RecInfoText(rec) .. " · 读取/校验中...")
    task.spawn(Guard("StartThread", function()
      local ok, events, info = pcall(LoadRecord, rec)
      working = false
      if loadingRec == rec then loadingRec = nil end
      UpdateNowBar()
      if closedUI or not IsRunActive() then return end
      if cancelLoad then cancelLoad = false; if not searching then setStatus("已停止") end; return end
      if not ok then setStatus("失败: " .. tostring(events):sub(1, 100)); return end
      if type(events) ~= "table" then
        local err = tostring(info or events or "未知错误")
        local code, a, b = err:match("^(%u+)|([^|]*)|([^|]*)$")
        if code == "RANGE" or code == "SHORT" then
          local reason
          if code == "RANGE" then
            local sh = tonumber(a) or 0
            local fo = tonumber(b) or 0
            if fo > 0 then reason = "（" .. fo .. "个音超出61键）"
            elseif sh ~= 0 then reason = "（原曲音域需移调，不保真）"
            else reason = "（原曲音域不适配）" end
          else
            reason = "（疑似片段，不完整）"
          end
          if activeTab == "result" then
            RemoveResult(rec.code)
            local nxt = selected
            if nxt then
              setStatus("已排除" .. reason .. "\n自动换下一首: " .. nxt.title .. " · " .. nxt.code)
              task.wait(0.25)
              if not closedUI and not cancelLoad and not working then StartSelected() end
            else
              setStatus("已排除" .. reason .. "\n没有适配61键的完整版本")
            end
          else
            setStatus("该曲目不适合61键" .. reason .. "\n" .. rec.title .. " · " .. rec.code)
          end
          return
        end
        setStatus("失败: " .. err:sub(1, 96) .. "\n" .. rec.title .. " · " .. rec.code)
        return
      end
      if #events == 0 then setStatus("失败: 没有可播放音符"); return end
      local d = EventsDuration(events)
      local up = (type(info) == "table" and type(info.uploader) == "string" and info.uploader ~= "") and info.uploader or nil
      local dm = metaCache[rec.code] or {}
      if d > 0 then dm.duration = d; rec.duration = d end
      if up then dm.uploader = up; rec.uploader = up end
      if dm.duration or dm.uploader then
        metaCache[rec.code] = dm
        RefreshMetaForCode(rec.code)
        SaveData()
      end
      PlayRecord(rec, events)
    end))
  end
  local BASE_W, BASE_H = 520, 376
  local COLLAPSED_W, COLLAPSED_H = 240, 44
  local MINI_W, MINI_H = 240, 44
  local function ClampPanelPosition(pos)
    if not panel then return pos end
    pos = pos or UDim2.new(0.5, 0, 0.5, 0)
    local cam = Workspace.CurrentCamera
    local vs = cam and cam.ViewportSize or Vector2.new(800, 500)
    local vw = math.max(1, vs.X)
    local vh = math.max(1, vs.Y)
    local sc = (uiScale and uiScale.Scale) or 1
    local pw = (collapsed and COLLAPSED_W or BASE_W) * sc
    local ph = (collapsed and COLLAPSED_H or BASE_H) * sc
    local pad = 6
    local cx = pos.X.Scale * vw + pos.X.Offset
    local cy = pos.Y.Scale * vh + pos.Y.Offset
    local minX, maxX = pw / 2 + pad, vw - pw / 2 - pad
    local minY, maxY = ph / 2 + pad, vh - ph / 2 - pad
    if minX > maxX then cx = vw / 2 else cx = math.max(minX, math.min(maxX, cx)) end
    if minY > maxY then cy = vh / 2 else cy = math.max(minY, math.min(maxY, cy)) end
    return UDim2.new(0.5, cx - vw * 0.5, 0.5, cy - vh * 0.5)
  end
  local function FitToScreen()
    if not uiScale or not panel then return end
    local cam = Workspace.CurrentCamera
    local vs = cam and cam.ViewportSize or Vector2.new(800, 500)
    local w = math.max(180, vs.X - 20)
    local h = math.max(120, vs.Y - 20)
    local s = math.min(1, math.max(0.35, math.min(w / BASE_W, h / BASE_H)))
    uiScale.Scale = s
    panel.Position = UDim2.new(0.5, 0, 0.5, 0)
  end
  local function SetCollapsed(v, instant)
    if not panel or not bodyFrame then return end
    local want = v and true or false
    collapsed = want
    collapseSeq = collapseSeq + 1
    local seq = collapseSeq
    if collapseTween then pcall(function() collapseTween:Cancel() end); collapseTween = nil end
    if miniOpenBtn then miniOpenBtn.Text = want and "+" or "-" end
    if want and miniBaseEnabled and miniGui then
      lastTopbarCheck = 0
      topbarCovered = TopbarCoversMini()
      if not topbarCovered then miniGui.Enabled = true end
      task.delay(0.12, Guard("TopbarRecheck", function()
        if closedUI or not miniBaseEnabled or not miniGui then return end
        lastTopbarCheck = 0
        topbarCovered = TopbarCoversMini()
        miniGui.Enabled = not topbarCovered
      end))
    end
    if not want then
      panel.Visible = true
      panel.Position = UDim2.new(0.5, 0, 0.5, 0)
      FitToScreen()
      panel.Position = UDim2.new(0.5, 0, 0.5, 0)
      bodyFrame.Visible = true
      local fullSize = UDim2.new(0, BASE_W, 0, BASE_H)
      if instant then
        panel.Size = fullSize
      else
        panel.Size = UDim2.new(0, BASE_W * 0.82, 0, BASE_H * 0.82)
        local tween = game:GetService("TweenService"):Create(panel,
          TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
          { Size = fullSize })
        collapseTween = tween
        tween:Play()
      end
    else
      if not panel.Visible then
        panel.Size = UDim2.new(0, BASE_W, 0, BASE_H)
        return
      end
      if instant then
        panel.Visible = false
        panel.Size = UDim2.new(0, BASE_W, 0, BASE_H)
      else
        local tween = game:GetService("TweenService"):Create(panel,
          TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
          { Size = UDim2.new(0, BASE_W * 0.82, 0, BASE_H * 0.82) })
        collapseTween = tween
        tween:Play()
        tween.Completed:Connect(function(state)
          if seq ~= collapseSeq then return end
          if state == Enum.PlaybackState.Completed then
            panel.Visible = false
            panel.Size = UDim2.new(0, BASE_W, 0, BASE_H)
          end
        end)
      end
    end
    UpdateNowBar()
  end
  local function CleanupUI()
    closedUI = true
    searchSeq = searchSeq + 1
    CloseConfirm()
    ClearPlaying()
    loadingRec = nil
    nowBar = nil
    nowBarText = ""
    nowProgressFill = nil
    subtitleLabel = nil
    collapseBtn = nil
    bodyFrame = nil
    eqFrame = nil
    eqBars = {}
    miniTitle = nil
    miniSub = nil
    miniTime = nil
    miniProgress = nil
    miniOpenBtn = nil
    miniCloseBtn = nil
    miniCover = nil
    miniDiscTxt = nil
    if miniGui then pcall(function() miniGui:Destroy() end); miniGui = nil end
    miniBar = nil
    metaQueue = {}
    metaQueued = {}
    metaWorking = false
    for i = 1, #conns do pcall(function() conns[i]:Disconnect() end) end
    conns = {}
    if gui then pcall(function() gui:Destroy() end); gui = nil end
    uiBuilt = false
  end
  TrackCleanup(CleanupUI)
  local function BuildUI()
    if uiBuilt then return end
    uiBuilt = true
    LoadData()
    pcall(function()
      local old = CoreGui:FindFirstChild("PianoLibraryUI")
      if old then old:Destroy() end
    end)
    gui = Instance.new("ScreenGui")
    gui.Name = "PianoLibraryUI"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = -99988
    gui.Parent = GetUIParent()
    if MarkUI then pcall(MarkUI, gui) end
    panel = Instance.new("Frame")
    panel.Name = "Panel"
    panel.Size = UDim2.new(0, BASE_W, 0, BASE_H)
    panel.AnchorPoint = Vector2.new(0.5, 0.5)
    panel.Position = UDim2.new(0.5, 0, 0.5, 0)
    panel.BackgroundColor3 = Color3.fromRGB(14, 18, 30)
    panel.BorderSizePixel = 0
    panel.ClipsDescendants = true
    panel.Visible = false
    panel.Parent = gui
    panelCorner = Instance.new("UICorner")
    panelCorner.CornerRadius = UDim.new(0, 16)
    panelCorner.Parent = panel
    panelGradient = Instance.new("UIGradient")
    panelGradient.Rotation = 28
    panelGradient.Color = ColorSequence.new({
      ColorSequenceKeypoint.new(0, Color3.fromRGB(20, 26, 44)),
      ColorSequenceKeypoint.new(0.55, Color3.fromRGB(12, 16, 28)),
      ColorSequenceKeypoint.new(1, Color3.fromRGB(22, 17, 38)),
    })
    panelGradient.Parent = panel
    local panelStroke = Instance.new("UIStroke")
    panelStroke.Color = Color3.fromRGB(55, 69, 104)
    panelStroke.Thickness = 1
    panelStroke.Transparency = 0.15
    panelStroke.Parent = panel
    uiScale = Instance.new("UIScale")
    uiScale.Scale = 1
    uiScale.Parent = panel
    titleBar = Instance.new("Frame")
    titleBar.Name = "Header"
    titleBar.Size = UDim2.new(1, 0, 0, 50)
    titleBar.BackgroundTransparency = 1
    titleBar.Active = true
    titleBar.Parent = panel
    local badge = Instance.new("Frame")
    badge.Size = UDim2.new(0, 30, 0, 30)
    badge.Position = UDim2.new(0, 14, 0, 10)
    badge.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    badge.BorderSizePixel = 0
    badge.Active = true
    badge.Parent = titleBar
    Corner(badge, 15)
    local badgeGrad = Instance.new("UIGradient")
    badgeGrad.Rotation = 45
    badgeGrad.Color = ColorSequence.new({
      ColorSequenceKeypoint.new(0, Color3.fromRGB(86, 141, 255)),
      ColorSequenceKeypoint.new(1, Color3.fromRGB(156, 105, 255)),
    })
    badgeGrad.Parent = badge
    local badgeTxt = Instance.new("TextLabel")
    badgeTxt.Size = UDim2.new(1, 0, 1, 0)
    badgeTxt.BackgroundTransparency = 1
    badgeTxt.Text = "♪"
    badgeTxt.Font = Enum.Font.GothamBold
    badgeTxt.TextSize = 16
    badgeTxt.TextColor3 = Color3.fromRGB(255, 255, 255)
    badgeTxt.Active = true
    badgeTxt.Parent = badge
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -182, 0, 21)
    title.Position = UDim2.new(0, 54, 0, 6)
    title.BackgroundTransparency = 1
    title.Text = "自动弹钢琴"
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Font = Enum.Font.GothamBold
    title.TextSize = 16
    title.TextColor3 = Color3.fromRGB(244, 247, 255)
    title.Active = true
    title.Parent = titleBar
    titleLabel = title
    subtitleLabel = Instance.new("TextLabel")
    subtitleLabel.Size = UDim2.new(1, -182, 0, 15)
    subtitleLabel.Position = UDim2.new(0, 54, 0, 27)
    subtitleLabel.BackgroundTransparency = 1
    subtitleLabel.Text = "在线曲库 · 61键原调校验"
    subtitleLabel.TextXAlignment = Enum.TextXAlignment.Left
    subtitleLabel.Font = Enum.Font.Gotham
    subtitleLabel.TextSize = 9
    subtitleLabel.TextColor3 = Color3.fromRGB(133, 148, 180)
    subtitleLabel.TextTruncate = Enum.TextTruncate.AtEnd
    subtitleLabel.Parent = titleBar
    local settingsBtn = Instance.new("TextButton")
    settingsBtn.Name = "SettingsBtn"
    settingsBtn.Size = UDim2.new(0, 40, 0, 28)
    settingsBtn.Position = UDim2.new(1, -114, 0, 11)
    settingsBtn.BackgroundColor3 = Color3.fromRGB(27, 34, 52)
    settingsBtn.BorderSizePixel = 0
    settingsBtn.Text = "设置"
    settingsBtn.Font = Enum.Font.GothamBold
    settingsBtn.TextSize = 9
    settingsBtn.TextColor3 = Color3.fromRGB(190, 201, 224)
    settingsBtn.Parent = titleBar
    Corner(settingsBtn, 14)
    local settingsPage
    collapseBtn = Instance.new("TextButton")
    collapseBtn.Size = UDim2.new(0, 28, 0, 28)
    collapseBtn.Position = UDim2.new(1, -70, 0, 11)
    collapseBtn.BackgroundColor3 = Color3.fromRGB(27, 34, 52)
    collapseBtn.BorderSizePixel = 0
    collapseBtn.Text = "-"
    collapseBtn.Font = Enum.Font.GothamBold
    collapseBtn.TextSize = 16
    collapseBtn.TextColor3 = Color3.fromRGB(190, 201, 224)
    collapseBtn.Parent = titleBar
    Corner(collapseBtn, 14)
    closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 28, 0, 28)
    closeBtn.Position = UDim2.new(1, -38, 0, 11)
    closeBtn.BackgroundColor3 = Color3.fromRGB(27, 34, 52)
    closeBtn.BorderSizePixel = 0
    closeBtn.Text = "×"
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 16
    closeBtn.TextColor3 = Color3.fromRGB(190, 201, 224)
    closeBtn.Parent = titleBar
    Corner(closeBtn, 14)
    local headerLine = Instance.new("Frame")
    headerLine.Position = UDim2.new(0, 14, 0, 49)
    headerLine.Size = UDim2.new(1, -28, 0, 1)
    headerLine.BackgroundColor3 = Color3.fromRGB(43, 53, 78)
    headerLine.BackgroundTransparency = 0.35
    headerLine.BorderSizePixel = 0
    headerLine.Parent = titleBar
    bodyFrame = Instance.new("Frame")
    bodyFrame.Name = "Body"
    bodyFrame.Position = UDim2.new(0, 0, 0, 50)
    bodyFrame.Size = UDim2.new(1, 0, 1, -50)
    bodyFrame.BackgroundTransparency = 1
    bodyFrame.Parent = panel
    local searchRow = Instance.new("Frame")
    searchRow.Position = UDim2.new(0, 14, 0, 8)
    searchRow.Size = UDim2.new(1, -28, 0, 32)
    searchRow.BackgroundTransparency = 1
    searchRow.Parent = bodyFrame
    box = Instance.new("TextBox")
    box.Position = UDim2.new(0, 0, 0, 0)
    box.Size = UDim2.new(1, -88, 1, 0)
    box.BackgroundColor3 = Color3.fromRGB(20, 27, 42)
    box.BorderSizePixel = 0
    box.Font = Enum.Font.Gotham
    box.TextSize = 12
    box.TextColor3 = Color3.fromRGB(238, 243, 255)
    box.PlaceholderText = "搜索歌名 / 拼音 / 首字母"
    box.PlaceholderColor3 = Color3.fromRGB(112, 126, 156)
    box.Text = ""
    box.ClearTextOnFocus = false
    box.TextXAlignment = Enum.TextXAlignment.Left
    box.ClipsDescendants = true
    box.Parent = searchRow
    Corner(box, 10)
    local boxStroke = Instance.new("UIStroke")
    boxStroke.Color = Color3.fromRGB(43, 56, 84)
    boxStroke.Thickness = 1
    boxStroke.Transparency = 0.25
    boxStroke.Parent = box
    searchBtn = Instance.new("TextButton")
    searchBtn.Position = UDim2.new(1, -82, 0, 0)
    searchBtn.Size = UDim2.new(0, 82, 1, 0)
    searchBtn.BackgroundColor3 = Color3.fromRGB(68, 118, 250)
    searchBtn.BorderSizePixel = 0
    searchBtn.Text = "搜索"
    searchBtn.Font = Enum.Font.GothamBold
    searchBtn.TextSize = 12
    searchBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    searchBtn.Parent = searchRow
    Corner(searchBtn, 10)
    local filterRow = Instance.new("Frame")
    filterRow.Name = "ExcludeFilters"
    filterRow.Position = UDim2.new(0, 14, 0, 42)
    filterRow.Size = UDim2.new(1, -28, 0, 20)
    filterRow.BackgroundTransparency = 1
    filterRow.Parent = bodyFrame
    local filterLbl = Instance.new("TextLabel")
    filterLbl.Position = UDim2.new(0, 2, 0, 0)
    filterLbl.Size = UDim2.new(0, 28, 1, 0)
    filterLbl.BackgroundTransparency = 1
    filterLbl.Text = "排除"
    filterLbl.Font = Enum.Font.GothamBold
    filterLbl.TextSize = 9
    filterLbl.TextColor3 = Color3.fromRGB(126, 142, 174)
    filterLbl.TextXAlignment = Enum.TextXAlignment.Left
    filterLbl.Parent = filterRow
    local filterDefs = {
      { "ckey", "C调" },
      { "easy", "简易版" },
      { "transpose", "移调版" },
      { "adapt", "改编版" },
    }
    local filterChips = {}
    local function UpdateFilterUI()
      for i = 1, #filterDefs do
        local key, label = filterDefs[i][1], filterDefs[i][2]
        local chip = filterChips[key]
        if chip then
          local on = excludeState[key] == true
          chip.Text = (on and "✓ " or "") .. label
          chip.BackgroundColor3 = on and Color3.fromRGB(28, 66, 60) or Color3.fromRGB(18, 25, 40)
          chip.TextColor3 = on and Color3.fromRGB(126, 236, 194) or Color3.fromRGB(116, 132, 160)
          local st = chip:FindFirstChildOfClass("UIStroke")
          if st then
            st.Color = on and Color3.fromRGB(58, 158, 132) or Color3.fromRGB(38, 49, 72)
            st.Transparency = on and 0.25 or 0.5
          end
        end
      end
    end
    for i = 1, #filterDefs do
      local key, label = filterDefs[i][1], filterDefs[i][2]
      local chip = Instance.new("TextButton")
      chip.Position = UDim2.new(0, 30 + (i - 1) * 113, 0, 0)
      chip.Size = UDim2.new(0, 108, 1, 0)
      chip.BackgroundColor3 = Color3.fromRGB(18, 25, 40)
      chip.BorderSizePixel = 0
      chip.AutoButtonColor = false
      chip.Font = Enum.Font.GothamBold
      chip.TextSize = 9
      chip.Text = "✓ " .. label
      chip.TextColor3 = Color3.fromRGB(126, 236, 194)
      chip.Parent = filterRow
      Corner(chip, 7)
      local chipStroke = Instance.new("UIStroke")
      chipStroke.Thickness = 1
      chipStroke.Color = Color3.fromRGB(58, 158, 132)
      chipStroke.Transparency = 0.25
      chipStroke.Parent = chip
      filterChips[key] = chip
      chip.MouseButton1Click:Connect(Guard("Filter", function()
        excludeState[key] = not excludeState[key]
        UpdateFilterUI()
        SaveData()
        local q = box.Text:gsub("^%s+", ""):gsub("%s+$", "")
        if activeTab == "result" and q ~= "" then DoSearch() end
      end))
    end
    UpdateFilterUI()
    statusLabel = Instance.new("TextLabel")
    statusLabel.Position = UDim2.new(0, 16, 0, 64)
    statusLabel.Size = UDim2.new(1, -32, 0, 20)
    statusLabel.BackgroundTransparency = 1
    statusLabel.Text = currentStatus
    statusLabel.Font = Enum.Font.Gotham
    statusLabel.TextSize = 9
    statusLabel.TextColor3 = Color3.fromRGB(145, 160, 190)
    statusLabel.TextXAlignment = Enum.TextXAlignment.Left
    statusLabel.TextYAlignment = Enum.TextYAlignment.Top
    statusLabel.TextWrapped = true
    statusLabel.Parent = bodyFrame
    local nav = Instance.new("Frame")
    nav.Position = UDim2.new(0, 14, 0, 86)
    nav.Size = UDim2.new(0, 94, 0, 194)
    nav.BackgroundColor3 = Color3.fromRGB(15, 21, 35)
    nav.BorderSizePixel = 0
    nav.Parent = bodyFrame
    Corner(nav, 12)
    local navStroke = Instance.new("UIStroke")
    navStroke.Color = Color3.fromRGB(35, 46, 70)
    navStroke.Thickness = 1
    navStroke.Transparency = 0.4
    navStroke.Parent = nav
    local tabDefs = {
      { "result", "搜索结果" },
      { "love", "情歌" },
      { "kid", "儿歌" },
      { "instrumental", "纯音乐" },
      { "recent", "最近" },
      { "fav", "收藏" },
      { "builtin", "内置" },
    }
    for i = 1, #tabDefs do
      local key, label = tabDefs[i][1], tabDefs[i][2]
      local b = Instance.new("TextButton")
      b.Position = UDim2.new(0, 5, 0, 5 + (i - 1) * 27)
      b.Size = UDim2.new(1, -10, 0, 24)
      b.BackgroundColor3 = Color3.fromRGB(18, 25, 40)
      b.BorderSizePixel = 0
      b.Text = label
      b.Font = Enum.Font.GothamBold
      b.TextSize = 10
      b.TextColor3 = Color3.fromRGB(145, 160, 190)
      b.Parent = nav
      Corner(b, 7)
      tabButtons[key] = b
      b.MouseButton1Click:Connect(Guard("Tab", function() SetTab(key) end))
    end
    list = Instance.new("ScrollingFrame")
    list.Position = UDim2.new(0, 114, 0, 86)
    list.Size = UDim2.new(1, -128, 0, 194)
    list.BackgroundColor3 = Color3.fromRGB(11, 16, 27)
    list.BorderSizePixel = 0
    list.ScrollBarThickness = 3
    list.ScrollBarImageColor3 = Color3.fromRGB(89, 112, 162)
    list.CanvasSize = UDim2.new(0, 0, 0, 0)
    list.ScrollingEnabled = true
    list.ClipsDescendants = true
    list.Parent = bodyFrame
    Corner(list, 12)
    local listStroke = Instance.new("UIStroke")
    listStroke.Color = Color3.fromRGB(35, 46, 70)
    listStroke.Thickness = 1
    listStroke.Transparency = 0.4
    listStroke.Parent = list
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 4)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = list
    local listPad = Instance.new("UIPadding")
    listPad.PaddingTop = UDim.new(0, 4)
    listPad.PaddingLeft = UDim.new(0, 4)
    listPad.PaddingRight = UDim.new(0, 4)
    listPad.PaddingBottom = UDim.new(0, 4)
    listPad.Parent = list
    local bottomBar = Instance.new("Frame")
    bottomBar.Name = "PlayerBar"
    bottomBar.Position = UDim2.new(0, 14, 0, 284)
    bottomBar.Size = UDim2.new(1, -28, 0, 32)
    bottomBar.BackgroundColor3 = Color3.fromRGB(17, 24, 39)
    bottomBar.BorderSizePixel = 0
    bottomBar.Parent = bodyFrame
    Corner(bottomBar, 10)
    local barStroke = Instance.new("UIStroke")
    barStroke.Color = Color3.fromRGB(38, 50, 76)
    barStroke.Thickness = 1
    barStroke.Transparency = 0.35
    barStroke.Parent = bottomBar
    nowBar = Instance.new("TextLabel")
    nowBar.Name = "NowPlaying"
    nowBar.Position = UDim2.new(0, 12, 0, 2)
    nowBar.Size = UDim2.new(1, -192, 0, 24)
    nowBar.BackgroundTransparency = 1
    nowBar.Font = Enum.Font.Gotham
    nowBar.TextSize = 10
    nowBar.TextColor3 = Color3.fromRGB(125, 139, 170)
    nowBar.TextXAlignment = Enum.TextXAlignment.Left
    nowBar.TextYAlignment = Enum.TextYAlignment.Center
    nowBar.TextTruncate = Enum.TextTruncate.AtEnd
    nowBar.Text = "当前未播放 · 选择曲目后点「开始弹奏」"
    nowBar.Parent = bottomBar
    nowBarText = "当前未播放 · 选择曲目后点「开始弹奏」"
    local progBg = Instance.new("Frame")
    progBg.Position = UDim2.new(0, 12, 0, 28)
    progBg.Size = UDim2.new(1, -192, 0, 2)
    progBg.BackgroundColor3 = Color3.fromRGB(31, 42, 63)
    progBg.BorderSizePixel = 0
    progBg.Parent = bottomBar
    Corner(progBg, 1)
    nowProgressFill = Instance.new("Frame")
    nowProgressFill.Size = UDim2.new(0, 0, 1, 0)
    nowProgressFill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    nowProgressFill.BorderSizePixel = 0
    nowProgressFill.Parent = progBg
    Corner(nowProgressFill, 1)
    local progGrad = Instance.new("UIGradient")
    progGrad.Color = ColorSequence.new({
      ColorSequenceKeypoint.new(0, Color3.fromRGB(86, 178, 255)),
      ColorSequenceKeypoint.new(1, Color3.fromRGB(102, 236, 188)),
    })
    progGrad.Parent = nowProgressFill
    startBtn = Instance.new("TextButton")
    startBtn.Position = UDim2.new(1, -170, 0, 3)
    startBtn.Size = UDim2.new(0, 96, 0, 26)
    startBtn.BackgroundColor3 = Color3.fromRGB(32, 174, 112)
    startBtn.BorderSizePixel = 0
    startBtn.Text = "开始弹奏"
    startBtn.Font = Enum.Font.GothamBold
    startBtn.TextSize = 11
    startBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    startBtn.Parent = bottomBar
    Corner(startBtn, 8)
    stopBtn = Instance.new("TextButton")
    stopBtn.Position = UDim2.new(1, -68, 0, 3)
    stopBtn.Size = UDim2.new(0, 64, 0, 26)
    stopBtn.BackgroundColor3 = Color3.fromRGB(33, 44, 66)
    stopBtn.BorderSizePixel = 0
    stopBtn.Text = "停止"
    stopBtn.Font = Enum.Font.GothamBold
    stopBtn.TextSize = 11
    stopBtn.TextColor3 = Color3.fromRGB(196, 207, 228)
    stopBtn.Parent = bottomBar
    Corner(stopBtn, 8)
    settingsPage = Instance.new("Frame")
    settingsPage.Name = "SettingsPage"
    settingsPage.Position = UDim2.new(0, 0, 0, 0)
    settingsPage.Size = UDim2.new(1, 0, 1, 0)
    settingsPage.BackgroundColor3 = Color3.fromRGB(14, 18, 30)
    settingsPage.BorderSizePixel = 0
    settingsPage.Visible = false
    settingsPage.ZIndex = 40
    settingsPage.Parent = bodyFrame
    local settingsPageGrad = Instance.new("UIGradient")
    settingsPageGrad.Rotation = 28
    settingsPageGrad.Color = ColorSequence.new({
      ColorSequenceKeypoint.new(0, Color3.fromRGB(20, 26, 44)),
      ColorSequenceKeypoint.new(0.55, Color3.fromRGB(12, 16, 28)),
      ColorSequenceKeypoint.new(1, Color3.fromRGB(22, 17, 38)),
    })
    settingsPageGrad.Parent = settingsPage
    local function MakeSettingOption(y, labelText)
      local row = Instance.new("TextButton")
      row.Position = UDim2.new(0, 14, 0, y)
      row.Size = UDim2.new(1, -28, 0, 48)
      row.BackgroundColor3 = Color3.fromRGB(15, 21, 35)
      row.BorderSizePixel = 0
      row.Text = ""
      row.AutoButtonColor = false
      row.ZIndex = 41
      row.Parent = settingsPage
      Corner(row, 11)
      local rowStroke = Instance.new("UIStroke")
      rowStroke.Color = Color3.fromRGB(35, 46, 70)
      rowStroke.Thickness = 1
      rowStroke.Transparency = 0.4
      rowStroke.Parent = row
      local lbl = Instance.new("TextLabel")
      lbl.Position = UDim2.new(0, 16, 0, 0)
      lbl.Size = UDim2.new(1, -70, 1, 0)
      lbl.BackgroundTransparency = 1
      lbl.Text = labelText
      lbl.Font = Enum.Font.GothamBold
      lbl.TextSize = 13
      lbl.TextColor3 = Color3.fromRGB(226, 234, 250)
      lbl.TextXAlignment = Enum.TextXAlignment.Left
      lbl.ZIndex = 42
      lbl.Parent = row
      local box = Instance.new("Frame")
      box.Position = UDim2.new(1, -44, 0, 11)
      box.Size = UDim2.new(0, 26, 0, 26)
      box.BackgroundColor3 = Color3.fromRGB(20, 28, 45)
      box.BorderSizePixel = 0
      box.ZIndex = 42
      box.Parent = row
      Corner(box, 7)
      local boxStroke = Instance.new("UIStroke")
      boxStroke.Color = Color3.fromRGB(62, 78, 112)
      boxStroke.Thickness = 1.5
      boxStroke.Parent = box
      local tick = Instance.new("TextLabel")
      tick.Size = UDim2.new(1, 0, 1, 0)
      tick.BackgroundTransparency = 1
      tick.Text = ""
      tick.Font = Enum.Font.GothamBold
      tick.TextSize = 18
      tick.TextColor3 = Color3.fromRGB(86, 235, 166)
      tick.ZIndex = 43
      tick.Parent = box
      return row, tick
    end
    local hideKeysRow, hideKeysTick = MakeSettingOption(14, "隐藏钢琴键")
    local showRangeRow, showRangeTick = MakeSettingOption(72, "显示范围圈")
    local unlockViewRow, unlockViewTick = MakeSettingOption(130, "取消锁定视角")
    local function UpdateSettingsUI()
      hideKeysTick.Text = pianoHideKeys and "✓" or ""
      showRangeTick.Text = pianoShowRange and "✓" or ""
      unlockViewTick.Text = pianoUnlockView and "✓" or ""
    end
    UpdateSettingsUI()
    local function ShowSettingsPage(show)
      settingsPage.Visible = show
      if show then
        titleLabel.Text = "设置"
        subtitleLabel.Text = "自动弹钢琴 · 功能开关"
        settingsBtn.Text = "返回"
      else
        titleLabel.Text = "自动弹钢琴"
        subtitleLabel.Text = "在线曲库 · 61键原调校验"
        settingsBtn.Text = "设置"
      end
    end
    local cam = Workspace.CurrentCamera
    if cam then
      conns[#conns + 1] = cam:GetPropertyChangedSignal("ViewportSize"):Connect(function() FitToScreen() end)
    end
    conns[#conns + 1] = searchBtn.MouseButton1Click:Connect(Guard("Search", DoSearch))
    conns[#conns + 1] = box.FocusLost:Connect(Guard("SearchEnter", function(enterPressed)
      if enterPressed then DoSearch() end
    end))
    conns[#conns + 1] = startBtn.MouseButton1Click:Connect(Guard("Start", function() StartSelected(false) end))
    conns[#conns + 1] = stopBtn.MouseButton1Click:Connect(Guard("Stop", function()
      CloseConfirm()
      cancelLoad = true
      searchSeq = searchSeq + 1
      searching = false
      loadingRec = nil
      StopPiano()
      ClearPlaying()
      UpdateNowBar()
      setStatus("已停止")
    end))
    conns[#conns + 1] = settingsBtn.MouseButton1Click:Connect(function()
      ShowSettingsPage(not settingsPage.Visible)
    end)
    conns[#conns + 1] = hideKeysRow.MouseButton1Click:Connect(function()
      pianoHideKeys = not pianoHideKeys
      SaveData()
      UpdateSettingsUI()
    end)
    conns[#conns + 1] = showRangeRow.MouseButton1Click:Connect(function()
      pianoShowRange = not pianoShowRange
      SaveData()
      UpdateSettingsUI()
    end)
    conns[#conns + 1] = unlockViewRow.MouseButton1Click:Connect(function()
      pianoUnlockView = not pianoUnlockView
      SaveData()
      UpdateSettingsUI()
    end)
    conns[#conns + 1] = collapseBtn.MouseButton1Click:Connect(Guard("Collapse", function()
      ShowSettingsPage(false)
      SetCollapsed(not collapsed)
    end))
    conns[#conns + 1] = RunService.Heartbeat:Connect(function()
      if closedUI then return end
      if miniGui then
        local now = os.clock()
        if now - lastTopbarCheck > 0.08 then
          lastTopbarCheck = now
          topbarCovered = TopbarCoversMini()
        end
        local show = miniBaseEnabled and not topbarCovered
        if miniGui.Enabled ~= show then miniGui.Enabled = show end
      end
      if playingRec and (not pianoPlaying or pianoToken ~= playingToken) then
        ClearPlaying()
      end
      UpdateNowBar()
    end)
    conns[#conns + 1] = closeBtn.MouseButton1Click:Connect(Guard("Close", function()
      ShowSettingsPage(false)
      SetCollapsed(true, true)
      miniBaseEnabled = false
      if miniGui then miniGui.Enabled = false end
    end))
    conns[#conns + 1] = RunService.RenderStepped:Connect(function(dt)
      if not eqFrame or not miniGui or not miniGui.Enabled then return end
      local active = playingRec and pianoPlaying and pianoToken == playingToken
      local step = tonumber(dt) or 0.016
      local decay = math.exp(-step * 6.5)
      for i = 1, #eqBars do
        local p = eqPulse[i] or 0
        if active then
          p = p * decay
          if p < 0.01 then p = 0 end
          eqPulse[i] = p
          local v = math.min(1, p)
          eqBars[i].Size = UDim2.new(0, 3, 0, 3 + math.floor(v * 9 + 0.5))
        else
          if p ~= 0 then eqPulse[i] = 0 end
          eqBars[i].Size = UDim2.new(0, 3, 0, 3)
        end
      end
      if miniCover and miniCover.Visible then
        if active then
          coverAngle = (coverAngle + step * 90) % 360
        else
          coverAngle = 0
        end
        miniCover.Rotation = coverAngle
      end
    end)
    miniGui = Instance.new("ScreenGui")
    miniGui.Name = "PianoMiniPlayer"
    miniGui.ResetOnSpawn = false
    miniGui.IgnoreGuiInset = true
    miniGui.DisplayOrder = -99989
    miniGui.Parent = GetUIParent()
    if MarkUI then pcall(MarkUI, miniGui) end
    miniBar = Instance.new("Frame")
    miniBar.Name = "MiniPlayer"
    miniBar.AnchorPoint = Vector2.new(1, 0)
    miniBar.Position = UDim2.new(1, -10, 0, 8)
    miniBar.Size = UDim2.new(0, MINI_W, 0, MINI_H)
    miniBar.BackgroundColor3 = Color3.fromRGB(14, 18, 34)
    miniBar.BorderSizePixel = 0
    miniBar.ClipsDescendants = true
    miniBar.Parent = miniGui
    local miniCorner = Instance.new("UICorner")
    miniCorner.CornerRadius = UDim.new(0, 22)
    miniCorner.Parent = miniBar
    local miniGrad = Instance.new("UIGradient")
    miniGrad.Rotation = 20
    miniGrad.Color = ColorSequence.new({
      ColorSequenceKeypoint.new(0, Color3.fromRGB(20, 28, 74)),
      ColorSequenceKeypoint.new(0.55, Color3.fromRGB(32, 38, 96)),
      ColorSequenceKeypoint.new(1, Color3.fromRGB(68, 32, 92)),
    })
    miniGrad.Parent = miniBar
    local miniStroke = Instance.new("UIStroke")
    miniStroke.Color = Color3.fromRGB(85, 88, 155)
    miniStroke.Thickness = 1
    miniStroke.Transparency = 0.35
    miniStroke.Parent = miniBar
    local miniDisc = Instance.new("Frame")
    miniDisc.Size = UDim2.new(0, 26, 0, 26)
    miniDisc.Position = UDim2.new(0, 8, 0, 8)
    miniDisc.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    miniDisc.BorderSizePixel = 0
    miniDisc.ClipsDescendants = true
    miniDisc.Parent = miniBar
    Corner(miniDisc, 13)
    local discGrad = Instance.new("UIGradient")
    discGrad.Rotation = 45
    discGrad.Color = ColorSequence.new({
      ColorSequenceKeypoint.new(0, Color3.fromRGB(92, 130, 255)),
      ColorSequenceKeypoint.new(1, Color3.fromRGB(190, 96, 255)),
    })
    discGrad.Parent = miniDisc
    local discTxt = Instance.new("TextLabel")
    discTxt.Size = UDim2.new(1, 0, 1, 0)
    discTxt.BackgroundTransparency = 1
    discTxt.Text = "♪"
    discTxt.Font = Enum.Font.GothamBold
    discTxt.TextSize = 14
    discTxt.TextColor3 = Color3.fromRGB(255, 255, 255)
    discTxt.Parent = miniDisc
    local coverImg = Instance.new("ImageLabel")
    coverImg.Name = "Cover"
    coverImg.Size = UDim2.new(1, 0, 1, 0)
    coverImg.BackgroundTransparency = 1
    coverImg.Image = ""
    coverImg.ScaleType = Enum.ScaleType.Crop
    coverImg.Visible = false
    coverImg.ZIndex = 2
    coverImg.Parent = miniDisc
    Corner(coverImg, 13)
    miniCover = coverImg
    miniDiscTxt = discTxt
    miniTitle = Instance.new("TextLabel")
    miniTitle.Position = UDim2.new(0, 40, 0, 4)
    miniTitle.Size = UDim2.new(1, -152, 0, 16)
    miniTitle.BackgroundTransparency = 1
    miniTitle.Text = "自动弹钢琴"
    miniTitle.Font = Enum.Font.GothamBold
    miniTitle.TextSize = 12
    miniTitle.TextColor3 = Color3.fromRGB(245, 248, 255)
    miniTitle.TextXAlignment = Enum.TextXAlignment.Left
    miniTitle.TextTruncate = Enum.TextTruncate.AtEnd
    miniTitle.Parent = miniBar
    miniSub = Instance.new("TextLabel")
    miniSub.Position = UDim2.new(0, 40, 0, 20)
    miniSub.Size = UDim2.new(1, -152, 0, 12)
    miniSub.BackgroundTransparency = 1
    miniSub.Text = "未播放"
    miniSub.Font = Enum.Font.Gotham
    miniSub.TextSize = 8
    miniSub.TextColor3 = Color3.fromRGB(150, 165, 200)
    miniSub.TextXAlignment = Enum.TextXAlignment.Left
    miniSub.TextTruncate = Enum.TextTruncate.AtEnd
    miniSub.Parent = miniBar
    eqFrame = Instance.new("Frame")
    eqFrame.Name = "MiniEq"
    eqFrame.Size = UDim2.new(0, 18, 0, 12)
    eqFrame.Position = UDim2.new(1, -114, 0, 17)
    eqFrame.BackgroundTransparency = 1
    eqFrame.Visible = true
    eqFrame.Parent = miniBar
    eqBars = {}
    local miniEqColors = {
      Color3.fromRGB(124, 140, 255),
      Color3.fromRGB(158, 120, 255),
      Color3.fromRGB(232, 110, 220),
      Color3.fromRGB(110, 180, 255),
    }
    for i = 1, 4 do
      local eb = Instance.new("Frame")
      eb.AnchorPoint = Vector2.new(0, 1)
      eb.Size = UDim2.new(0, 3, 0, 3)
      eb.Position = UDim2.new(0, (i - 1) * 5, 1, 0)
      eb.BackgroundColor3 = miniEqColors[i]
      eb.BorderSizePixel = 0
      eb.Parent = eqFrame
      Corner(eb, 1)
      eqBars[i] = eb
    end
    miniTime = Instance.new("TextLabel")
    miniTime.Position = UDim2.new(1, -93, 0, 13)
    miniTime.Size = UDim2.new(0, 32, 0, 16)
    miniTime.BackgroundTransparency = 1
    miniTime.Text = "0:00"
    miniTime.Font = Enum.Font.GothamBold
    miniTime.TextSize = 11
    miniTime.TextColor3 = Color3.fromRGB(235, 240, 255)
    miniTime.TextXAlignment = Enum.TextXAlignment.Right
    miniTime.Parent = miniBar
    miniOpenBtn = Instance.new("TextButton")
    miniOpenBtn.Size = UDim2.new(0, 24, 0, 24)
    miniOpenBtn.Position = UDim2.new(1, -58, 0, 10)
    miniOpenBtn.BackgroundColor3 = Color3.fromRGB(30, 38, 64)
    miniOpenBtn.BorderSizePixel = 0
    miniOpenBtn.Text = "+"
    miniOpenBtn.Font = Enum.Font.GothamBold
    miniOpenBtn.TextSize = 15
    miniOpenBtn.TextColor3 = Color3.fromRGB(220, 228, 246)
    miniOpenBtn.Parent = miniBar
    Corner(miniOpenBtn, 12)
    miniCloseBtn = Instance.new("TextButton")
    miniCloseBtn.Size = UDim2.new(0, 24, 0, 24)
    miniCloseBtn.Position = UDim2.new(1, -30, 0, 10)
    miniCloseBtn.BackgroundColor3 = Color3.fromRGB(30, 38, 64)
    miniCloseBtn.BorderSizePixel = 0
    miniCloseBtn.Text = "×"
    miniCloseBtn.Font = Enum.Font.GothamBold
    miniCloseBtn.TextSize = 15
    miniCloseBtn.TextColor3 = Color3.fromRGB(220, 228, 246)
    miniCloseBtn.Parent = miniBar
    Corner(miniCloseBtn, 12)
    local miniProgBg = Instance.new("Frame")
    miniProgBg.Position = UDim2.new(0, 12, 1, -7)
    miniProgBg.Size = UDim2.new(1, -24, 0, 4)
    miniProgBg.BackgroundColor3 = Color3.fromRGB(42, 50, 88)
    miniProgBg.BorderSizePixel = 0
    miniProgBg.ClipsDescendants = true
    miniProgBg.Parent = miniBar
    Corner(miniProgBg, 2)
    miniProgress = Instance.new("Frame")
    miniProgress.Size = UDim2.new(0, 0, 1, 1)
    miniProgress.BackgroundColor3 = Color3.fromRGB(180, 150, 255)
    miniProgress.BorderSizePixel = 0
    miniProgress.Parent = miniProgBg
    Corner(miniProgress, 2)
    local miniProgGrad = Instance.new("UIGradient")
    miniProgGrad.Color = ColorSequence.new({
      ColorSequenceKeypoint.new(0, Color3.fromRGB(100, 150, 255)),
      ColorSequenceKeypoint.new(1, Color3.fromRGB(214, 110, 245)),
    })
    miniProgGrad.Parent = miniProgress
    conns[#conns + 1] = miniOpenBtn.MouseButton1Click:Connect(Guard("MiniOpen", function()
      SetCollapsed(not collapsed)
    end))
    conns[#conns + 1] = miniCloseBtn.MouseButton1Click:Connect(Guard("MiniClose", function()
      SetCollapsed(true, true)
      miniBaseEnabled = false
      if miniGui then miniGui.Enabled = false end
    end))
    FitToScreen()
    task.defer(FitToScreen)
    SetTab("result")
    UpdateNowBar()
  end
  local function Open()
    if closedUI then return end
    BuildUI()
    if not panel then return end
    if playingRec and (not pianoPlaying or pianoToken ~= playingToken) then
      ClearPlaying()
      if currentStatus:find("开始弹奏", 1, true) then setStatus("已停止") end
    end
    miniBaseEnabled = true
    if miniGui then miniGui.Enabled = true end
    if collapsed or not panel.Visible then
      SetCollapsed(false)
    else
      FitToScreen()
    end
    UpdateNowBar()
  end
  pcall(LoadData)
  return Open
  end
  return BuildPianoUIScope()
end)()
PlayerTab:Button({
  Title = "自动弹钢琴",
  Callback = function()
    local okOpen, errOpen = pcall(OpenPianoLibrary)
    if not okOpen then
      pcall(function()
        WindUI:Notify({ Title = "自动弹钢琴", Content = "打开失败: " .. tostring(errOpen):sub(1, 100), Duration = 6 })
      end)
    end
    pcall(function()
      if Window and not Window.Closed then Window:Close() end
    end)
  end
})
PlayerTab:Section({ Title = "画画" })
do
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
    local drawDir = Folder .. "/drawing"
    if type(isfolder) == "function" and type(makefolder) == "function" and not isfolder(drawDir) then
      pcall(makefolder, drawDir)
    end
    local tmp = drawDir .. "/input.png"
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
end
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
do
local GiftTab = Window:Tab({ Title = "积分礼盒箱", Icon = "gift" })
GiftTab:Paragraph({
  Title = "作用说明",
  Desc = "比原版更省事：自动连续赠送 + 免税，单次不超过 5 积分，余数 1~4 自动补足送到送满为止。",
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
  if not total or total <= 0 or total % 1 ~= 0 or total > 1000000000 then
    WindUI:Notify({ Title = "积分礼盒箱", Content = "总额要填 1 至 1,000,000,000 的整数", Duration = 3 })
    GiftSetStatus("赠送总额要填正整数")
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
  giftNeed = math.ceil(total / 5)
  GiftSetStatus(string.format("准备赠送 %d 次（共 %d 积分）…", giftNeed, total))
  WindUI:Notify({ Title = "积分礼盒箱", Content = string.format("开始赠送：%d 积分，共 %d 次 → %s", total, giftNeed, username), Duration = 3 })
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
        local amount = math.min(5, total - giftDone * 5)
        local req = GiftNewId()
        local pointsBefore = ReadCurrentPoints()
        local timeoutTries = 0
        local settleTries = 0
        local sendRes, sendErr = nil, nil
        local sendFatal = false
        repeat
          giftLoose.Send = nil
          giftAction:FireServer({ Action = "Send", RequestId = req, LookupToken = lookup.LookupToken, Amount = amount, Message = "" })
          sendRes, sendErr = GiftWaitResult(req, activeToken, 15, "Send")
          if not sendRes then
            if sendErr == "stopped" then break end
            local pointsAfter = ReadCurrentPoints()
            if pointsBefore and pointsAfter and pointsAfter <= pointsBefore - amount then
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
          local sentPoints = math.min(total, giftDone * 5)
          GiftSetStatus(string.format("赠送中… 已送 %d/%d 次（%d/%d 积分）", giftDone, giftNeed, sentPoints, total))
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
      GiftSetStatus(string.format("完成 ✓ 已赠送 %d 次 · %d 积分 → %s", giftDone, total, username))
      WindUI:Notify({ Title = "积分礼盒箱", Content = string.format("完成 ✓ 已送 %d 积分", total), Duration = 4 })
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
    body.Text = string.format("请确认你所填的信息是否正确，请再检查一遍。\n\n对方用户名：%s\n赠送总额：%d 积分（共 %d 次，单次不超过 5 积分，余数 1~4 自动补）\n\n送错概不负责，开发者不负责。", username, total, math.ceil(total / 5))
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
end
local obbyMap = {
  {Name = "长途跋涉", Region = "LongWalk"},
  {Name = "简单跑酷", Region = "EazyObby"},
  {Name = "困难跑酷", Region = "HardObby"},
  {Name = "极限跑酷", Region = "InsaneObby"},
  {Name = "玻璃桥", Region = "GlassBridgeChallenge"},
}
local ObbyCooldownReader = {}
function ObbyCooldownReader.ParseTime(text)
  if type(text) ~= "string" then return nil end
  local h, m, sec = string.match(text, "(%d+):(%d%d):(%d%d)")
  if h then
    return tonumber(h) * 3600 + tonumber(m) * 60 + tonumber(sec)
  end
  local mm, ss = string.match(text, "(%d+):(%d%d)")
  if mm then
    return tonumber(mm) * 60 + tonumber(ss)
  end
  return nil
end
function ObbyCooldownReader.ParseCard(valueText, detailText)
  local value = tostring(valueText or "")
  local detail = tostring(detailText or "")
  if string.find(value, "冷却已结束", 1, true) or string.find(value, "可领取", 1, true) or string.find(value, "已冷却", 1, true) then
    return { Ready = true }
  end
  local remaining = ObbyCooldownReader.ParseTime(value) or ObbyCooldownReader.ParseTime(detail)
  if remaining and remaining > 0 then
    return { Ready = false, Remaining = remaining }
  end
  if string.find(value, "冷却", 1, true) or string.find(value, "冷却中", 1, true) then
    return { Ready = false }
  end
  if string.find(detail, "距离下次", 1, true) or string.find(detail, "冷却中", 1, true) then
    return { Ready = false }
  end
  if remaining and remaining <= 0 then
    return { Ready = true }
  end
  if string.find(detail, "可再次领奖", 1, true) or string.find(detail, "可再次领取", 1, true) then
    return { Ready = true }
  end
  return nil
end
function ObbyCooldownReader.GetRoots()
  local roots = {}
  local seen = {}
  local function Add(root)
    if root and not seen[root] then
      seen[root] = true
      roots[#roots + 1] = root
    end
  end
  pcall(function() Add(player:FindFirstChild("PlayerGui")) end)
  pcall(function() Add(game:GetService("CoreGui")) end)
  pcall(function() if gethui then Add(gethui()) end end)
  return roots
end
function ObbyCooldownReader.FindPanelAndCards(roots)
  if not roots or #roots == 0 then roots = ObbyCooldownReader.GetRoots() end
  for _, root in ipairs(roots) do
    local ok, panel = pcall(function() return root:FindFirstChild("DonationHistory", true) end)
    if ok and panel then
      local cards = nil
      pcall(function()
        local personal = panel:FindFirstChild("PersonalPage", true)
        local cooldowns = personal and personal:FindFirstChild("Cooldowns", true)
        local items = cooldowns and cooldowns:FindFirstChild("Items", true)
        if items then cards = items end
      end)
      if cards then return panel, cards end
    end
  end
  return nil, nil
end
function ObbyCooldownReader.ParseCards(cards)
  local states = {}
  if not cards then return states end
  for _, data in ipairs(obbyMap) do
    local ok, card = pcall(function() return cards:FindFirstChild(data.Region, true) end)
    if ok and card then
      local valueLabel = nil
      local detailLabel = nil
      pcall(function()
        valueLabel = card:FindFirstChild("Value", true)
        detailLabel = card:FindFirstChild("Detail", true)
      end)
      local valueText = ""
      local detailText = ""
      if valueLabel then
        pcall(function() valueText = tostring(valueLabel.Text or "") end)
      end
      if detailLabel then
        pcall(function() detailText = tostring(detailLabel.Text or "") end)
      end
      local state = ObbyCooldownReader.ParseCard(valueText, detailText)
      if state then states[data.Region] = state end
    end
  end
  return states
end
function ObbyCooldownReader.HasState(states)
  for _, state in pairs(states or {}) do
    if state then return true end
  end
  return false
end
function ObbyCooldownReader.TrySignal(btn)
  if not btn or type(firesignal) ~= "function" then return false end
  local ok = pcall(function() firesignal(btn.Activated) end)
  return ok
end
function ObbyCooldownReader.SilentRefresh(panel)
  if not panel then return false end
  local did = false
  local tabs = nil
  pcall(function() tabs = panel:FindFirstChild("Tabs", true) end)
  local personalBtn = tabs and tabs:FindFirstChild("Personal", true)
  if personalBtn and personalBtn:IsA("GuiButton") then
    if ObbyCooldownReader.TrySignal(personalBtn) then did = true end
    task.wait(0.1)
  end
  local refreshBtn = nil
  pcall(function()
    local top = panel:FindFirstChild("TopFrame", true)
    local buttons = top and top:FindFirstChild("Buttons", true)
    refreshBtn = buttons and buttons:FindFirstChild("Refresh", true)
  end)
  if refreshBtn and refreshBtn:IsA("GuiButton") then
    if ObbyCooldownReader.TrySignal(refreshBtn) then did = true end
  end
  if not did then return false end
  task.wait(0.9)
  return true
end
function ObbyCooldownReader.ReadStates()
  local roots = ObbyCooldownReader.GetRoots()
  local panel, cards = ObbyCooldownReader.FindPanelAndCards(roots)
  if not panel or not cards then return {} end
  local states = ObbyCooldownReader.ParseCards(cards)
  if ObbyCooldownReader.HasState(states) then return states end
  if ObbyCooldownReader.SilentRefresh(panel) then
    roots = ObbyCooldownReader.GetRoots()
    panel, cards = ObbyCooldownReader.FindPanelAndCards(roots)
    states = ObbyCooldownReader.ParseCards(cards)
    return states
  end
  return states
end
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
      local cooldownStates = ObbyCooldownReader.ReadStates()
      local skipped = {}
      local unknown = {}
      local claimed = {}
      local hasAnyState = false
      for _, data in ipairs(obbyMap) do
        if cooldownStates[data.Region] then
          hasAnyState = true
          break
        end
      end
      if not hasAnyState then
        WindUI:Notify({ Title = "领取跑酷奖励", Content = "未读取到冷却信息，已取消领取", Duration = 5 })
        return
      end
      local firstAttempted = {}
      local firstClaim = true
      for _, data in ipairs(obbyMap) do
        if not IsRunActive() then return end
        local state = cooldownStates[data.Region]
        if not state then
          unknown[#unknown + 1] = data.Name
        elseif state.Ready == false then
          skipped[#skipped + 1] = data.Name
        else
          if not firstClaim then task.wait(1.5) end
          firstClaim = false
          claimObbyReward(data.Region)
          firstAttempted[#firstAttempted + 1] = data
          claimed[#claimed + 1] = data.Name
        end
      end
      if #firstAttempted > 0 then
        task.wait(1.5)
        if not IsRunActive() then return end
        local checkStates = ObbyCooldownReader.ReadStates()
        local retryList = {}
        for _, data in ipairs(firstAttempted) do
          local state = checkStates[data.Region]
          if state and state.Ready == true then
            retryList[#retryList + 1] = data
          end
        end
        if #retryList > 0 then
          local firstRetry = true
          for _, data in ipairs(retryList) do
            if not IsRunActive() then return end
            if not firstRetry then task.wait(1.5) end
            firstRetry = false
            claimObbyReward(data.Region)
          end
        end
      end
      task.wait(0.8)
      if not IsRunActive() then return end
      local afterPoints = ReadCurrentPoints()
      local content
      if #claimed == 0 then
        if #skipped > 0 and #unknown == 0 then
          content = "全部还在冷却：" .. table.concat(skipped, "、")
        elseif #skipped > 0 and #unknown > 0 then
          content = "还在冷却：" .. table.concat(skipped, "、") .. "\n状态未识别：" .. table.concat(unknown, "、")
        else
          content = "状态未识别：" .. table.concat(unknown, "、")
        end
      else
        if beforePoints ~= nil and afterPoints ~= nil then
          local gain = afterPoints - beforePoints
          if gain < 0 then gain = 0 end
          content = "本次增加 +" .. FormatPointValue(gain) .. " 积分"
        else
          content = "奖励已尝试领取"
        end
        if #skipped > 0 then
          content = content .. "\n还在冷却：" .. table.concat(skipped, "、")
        end
        if #unknown > 0 then
          content = content .. "\n状态未识别：" .. table.concat(unknown, "、")
        end
      end
      WindUI:Notify({ Title = "领取跑酷奖励", Content = content, Duration = 5 })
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
do
local armWrestlingEnabled = false
local armWrestlingConns = {}
local armWrestlingSkill = nil
local armWrestlingSent = false
local armWrestlingLastFire = 0
local armWrestlingSide = nil
local armWrestlingMyScore = nil
local armWrestlingOppScore = nil
local armWrestlingRemaining = nil
local armWrestlingPlanId = nil
local armWrestlingPlanMiss = false
local function StopArmWrestling()
  armWrestlingEnabled = false
  for _, conn in ipairs(armWrestlingConns) do
    pcall(function() conn:Disconnect() end)
  end
  armWrestlingConns = {}
  armWrestlingSkill = nil
  armWrestlingSent = false
  armWrestlingLastFire = 0
  armWrestlingSide = nil
  armWrestlingMyScore = nil
  armWrestlingOppScore = nil
  armWrestlingRemaining = nil
  armWrestlingPlanId = nil
  armWrestlingPlanMiss = false
end
TrackCleanup(StopArmWrestling)
local function GetArmWrestlingLead()
  local my = armWrestlingMyScore
  local opp = armWrestlingOppScore
  if type(my) ~= "number" or type(opp) ~= "number" then return nil end
  return my - opp
end
local function ShouldArmWrestlingMiss()
  local lead = GetArmWrestlingLead()
  if lead == nil or lead < 10 then return false end
  if lead >= 18 then return true end
  local failChance = 90
  if lead >= 14 then failChance = 97 end
  return math.random(1, 100) <= failChance
end
MinigameTab:Toggle({
  Title = "自动掰手腕",
  Desc = "自动控分 领先会故意失误演戏 落后自动追分",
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
        return require(ReplicatedStorage:WaitForChild("TugOfWarSkillTiming", 10))
      end)
      if not ok or not timing or not armWrestlingEnabled or not IsRunActive() then
        armWrestlingEnabled = false
        if not ok or not timing then
          WindUI:Notify({ Title = "自动掰手腕", Content = "缺少 TugOfWarSkillTiming", Duration = 3 })
        end
        return
      end
      local setupOk, setupErr = pcall(function()
        local dataRemotes = ReplicatedStorage:WaitForChild("DataRemotes", 10)
        if not dataRemotes then error("缺少 DataRemotes") end
        local remote = dataRemotes:WaitForChild("ArmWrestling", 10)
        if not remote then error("缺少 ArmWrestling") end
        local roundState = remote:WaitForChild("RoundState", 10)
        if not roundState then error("缺少 RoundState") end
        local clickRequest = remote:WaitForChild("ClickRequest", 10)
        if not clickRequest then error("缺少 ClickRequest") end
        if not armWrestlingEnabled or not IsRunActive() then return end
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
        table.insert(armWrestlingConns, roundState.OnClientEvent:Connect(function(data)
          if not armWrestlingEnabled or not IsRunActive() then return end
          if type(data) ~= "table" then return end
          if type(data.side) == "string" then armWrestlingSide = data.side end
          if type(data.countA) == "number" and type(data.countB) == "number" then
            if armWrestlingSide == "A" then
              armWrestlingMyScore = data.countA
              armWrestlingOppScore = data.countB
            elseif armWrestlingSide == "B" then
              armWrestlingMyScore = data.countB
              armWrestlingOppScore = data.countA
            else
              armWrestlingMyScore = nil
              armWrestlingOppScore = nil
            end
          end
          if type(data.remaining) == "number" then armWrestlingRemaining = data.remaining end
          if type(data.skillCheck) == "table" and type(data.skillCheck.Id) == "number" then
            local sid = data.skillCheck.Id
            if armWrestlingSkill and armWrestlingSkill.Id ~= sid then
              armWrestlingSent = false
            end
            if armWrestlingPlanId ~= sid then
              armWrestlingPlanId = sid
              armWrestlingPlanMiss = ShouldArmWrestlingMiss()
              armWrestlingSent = false
            end
            armWrestlingSkill = data.skillCheck
          else
            armWrestlingSkill = nil
            armWrestlingSent = false
            armWrestlingPlanId = nil
            armWrestlingPlanMiss = false
          end
        end))
        table.insert(armWrestlingConns, RunService.PreRender:Connect(function()
          if not armWrestlingEnabled or not IsRunActive() then return end
          local skill = armWrestlingSkill
          if not skill then return end
          local now = Workspace:GetServerTimeNow()
          if armWrestlingSent and (now - armWrestlingLastFire) > 1.2 then
            armWrestlingSent = false
          end
          if armWrestlingSent then return end
          if now < skill.Start then return end
          local function fireAt(t)
            armWrestlingSent = true
            armWrestlingLastFire = now
            clickRequest:FireServer(skill.Id, t, getAngle(skill, t))
          end
          local doMiss = armWrestlingPlanMiss and armWrestlingPlanId == skill.Id
          if doMiss then
            local lead = GetArmWrestlingLead()
            if lead ~= nil and lead < 10 then doMiss = false end
          end
          if doMiss then
            local missDelay = 0.06 + (skill.Id % 7) * 0.015
            if now - skill.Start < missDelay then return end
            if isHit(skill, now) then return end
            fireAt(now)
            return
          end
          if isHit(skill, now) then
            fireAt(now)
            return
          end
          local hitTime = findNextHit(skill, now)
          if hitTime then
            local delay = hitTime - now
            if delay <= 0.08 then
              fireAt(hitTime)
            end
          end
        end))
        WindUI:Notify({ Title = "自动掰手腕", Content = "已开启", Duration = 2 })
      end)
      if not setupOk then
        StopArmWrestling()
        WindUI:Notify({ Title = "自动掰手腕", Content = "启动失败: " .. tostring(setupErr), Duration = 4 })
      end
    end)
  end
})
end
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
SettingsStore.Slider = SettingsTab:Slider({
  Title = "悬浮球大小",
  Icon = "circle",
  Value = { Min = 24, Max = 80, Default = SettingsStore.BallSize },
  Step = 1,
  Callback = function(v)
    local size = SettingsStore.Clamp(v)
    currentBallSize = size
    SettingsStore.BallSize = size
    ball.Size = UDim2.fromOffset(size, size)
    UpdatePulsePosition()
    SettingsStore:Save()
  end,
})
SettingsStore.Dropdown = SettingsTab:Dropdown({
  Title = "悬浮球形状",
  Icon = "square",
  Values = { "圆形", "圆角方形", "方形" },
  Value = SettingsStore.BallShape,
  Callback = function(v)
    if not SettingsStore.ValidShape(v) then return end
    SettingsStore.BallShape = v
    local c = SettingsStore.Corner(v)
    ballCorner.CornerRadius = c
    pulseCorner.CornerRadius = c
    SettingsStore:Save()
  end,
})
local uiNoticeReady = false
SettingsTab:Button({
  Title = "恢复默认设置",
  Icon = "rotate-ccw", Variant = "Secondary",
  Callback = function()
    WindUI.Themes["AnimeGlass"] = BuildTheme("#ff6ec7", "#7873f5", "#ff6ec7")
    WindUI:SetTheme("AnimeGlass")
    SettingsStore.BallSize = SettingsStore.DefaultSize
    SettingsStore.BallShape = SettingsStore.DefaultShape
    currentBallSize = SettingsStore.DefaultSize
    ball.Size = UDim2.fromOffset(SettingsStore.DefaultSize, SettingsStore.DefaultSize)
    local defaultCorner = SettingsStore.Corner(SettingsStore.DefaultShape)
    ballCorner.CornerRadius = defaultCorner
    pulseCorner.CornerRadius = defaultCorner
    UpdatePulsePosition()
    pcall(function() SettingsStore.Slider:Set(SettingsStore.DefaultSize) end)
    pcall(function() SettingsStore.Dropdown:Set(SettingsStore.DefaultShape) end)
    SettingsStore:Save()
    strokeGrad.Color = ColorSequence.new({
      ColorSequenceKeypoint.new(0, Color3.fromHex("#60A5FA")),
      ColorSequenceKeypoint.new(0.5, Color3.fromHex("#22D3EE")),
      ColorSequenceKeypoint.new(1, Color3.fromHex("#60A5FA")),
    })
    pcall(function() WindUI:ToggleAcrylic(false) end)
    pcall(function() Window:SetUIScale(1) end)
    pcall(function() Window:ToggleTransparency(true) end)
    WindUI:Notify({ Title = "🔄 重置", Content = "已恢复默认设置", Duration = 3 })
  end,
})
Window:SelectTab(1)
do
local function StyleFeatureSmallText()
  local main = nil
  pcall(function() main = Window and Window.UIElements and Window.UIElements.Main end)
  if not main then return end
  local descR, descG, descB = 0.949, 0.973, 1
  local function EdgeRGB(r, g, b, tr, tg, tb) return math.abs(r - tr) <= 0.07 and math.abs(g - tg) <= 0.07 and math.abs(b - tb) <= 0.07 end
  for _, obj in ipairs(main:GetDescendants()) do
    if obj:IsA("TextLabel") and not obj:FindFirstChild("GrjzSmallTextStroke") and not obj:FindFirstChildOfClass("UIGradient") then
      local tp = obj.TextTransparency or 0
      local c = obj.TextColor3
      local isDescColor = EdgeRGB(c.R, c.G, c.B, descR, descG, descB)
      if (tp >= 0.15 and tp <= 0.9) or isDescColor then
        pcall(function()
          obj.TextTransparency = 0
          if isDescColor then obj.TextColor3 = Color3.fromRGB(242, 248, 255) end
          local st = Instance.new("UIStroke")
          st.Name = "GrjzSmallTextStroke"
          st.Color = Color3.fromRGB(6, 14, 28)
          st.Transparency = 0.38
          st.Thickness = 0.7
          st.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
          st.Parent = obj
        end)
      end
    end
  end
end
task.spawn(function()
  while not windowReady and IsRunActive() do task.wait(0.1) end
  if not IsRunActive() then return end
  StyleFeatureSmallText()
  task.wait(0.4)
  StyleFeatureSmallText()
  task.wait(1.5)
  StyleFeatureSmallText()
end)
end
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
  tagGui.Enabled = false
  tagGui.Parent = game:GetService("CoreGui")
end)
if tagGui then
  MarkUI(tagGui)
  tagGuiRef = tagGui
end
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
  while not windowReady and IsRunActive() do task.wait(0.1) end
  if not IsRunActive() then return end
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
uiReady = true
print("[grjz] " .. SCRIPT_VERSION .. " 执行成功")