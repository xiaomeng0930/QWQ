local MARK_KEY = "q7"
local MARK_VAL = "1"
local SCRIPT_VERSION = "3.5.0"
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
local ICON_URL = "https://raw.githubusercontent.com/xiaomeng0930/QWQ/main/zgr.jpg"
local ICON_PATH = Folder .. "/xfqUI.jpg"
local ICON_ASSET_DIR = Folder .. "/assets"
local ICON_ASSET_PATH = ICON_ASSET_DIR .. "/xfqUI.jpg"
local function IsJpeg(data)
  if typeof(data) ~= "string" then return false end
  local h = data:sub(1, 3)
  return h == "\255\216\255" and #data > 100
end
local function ReadIconCopy(path)
  local ok, data = pcall(function() return readfile(path) end)
  if ok and IsJpeg(data) then return data end
  return nil
end
local function SaveIconCopies(data)
  if not IsJpeg(data) then return false end
  pcall(function()
    if typeof(isfolder) == "function" and typeof(makefolder) == "function" and not isfolder(ICON_ASSET_DIR) then
      makefolder(ICON_ASSET_DIR)
    end
  end)
  local ok1 = pcall(function() writefile(ICON_PATH, data) end)
  local ok2 = pcall(function() writefile(ICON_ASSET_PATH, data) end)
  return ok1 and ok2
end
local function DownloadIcon(url)
  local ok, data = pcall(function()
    if syn and syn.request then return syn.request({Url=url,Method="GET"}).Body
    elseif http_request then return http_request({Url=url,Method="GET"}).Body
    else return game:HttpGet(url) end
  end)
  if ok and data and IsJpeg(data) then
    SaveIconCopies(data)
    return data
  end
  return nil
end
pcall(function()
  local data = ReadIconCopy(ICON_PATH) or ReadIconCopy(ICON_ASSET_PATH)
  if data then
    if not ReadIconCopy(ICON_PATH) or not ReadIconCopy(ICON_ASSET_PATH) then
      SaveIconCopies(data)
    end
  else
    DownloadIcon(ICON_URL)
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
  local data = ReadIconCopy(ICON_PATH) or ReadIconCopy(ICON_ASSET_PATH)
  if not data then
    data = DownloadIcon(ICON_URL)
  elseif not ReadIconCopy(ICON_PATH) or not ReadIconCopy(ICON_ASSET_PATH) then
    SaveIconCopies(data)
  end
  if data and typeof(writefile) == "function" then
    pcall(function()
      if typeof(isfolder) == "function" and typeof(makefolder) == "function" and not isfolder(ICON_ASSET_DIR) then
        makefolder(ICON_ASSET_DIR)
      end
    end)
    pcall(function() writefile(ICON_ASSET_PATH, data) end)
    local aok, id = pcall(function() return getcustomasset(ICON_ASSET_PATH) end)
    if aok and id ~= nil and id ~= false and tostring(id) ~= "" and tostring(id) ~= "nil" then
      return tostring(id)
    end
  end
  local aok2, id2 = pcall(function() return getcustomasset(ICON_PATH) end)
  if aok2 and id2 ~= nil and id2 ~= false and tostring(id2) ~= "" and tostring(id2) ~= "nil" then
    return tostring(id2)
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
local lblRegion = MainTab:Paragraph({ Title = "加速地区" })
local lblJobId = MainTab:Paragraph({ Title = "服务器 ID" })
local joinServerText = ""
local joinServerRunning = false
local joinServerInput = MainTab:Input({
  Title = "加入服务器",
  Desc = "粘贴上面的服务器 ID 进入对应服务器",
  Placeholder = "请输入正确的 JobId 即可传送服务器",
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
  while IsRunActive() do
    if not player or not player.Parent then break end
    local started = os.clock()
    local ms = RequestPing()
    if not IsRunActive() then break end
    if ms and ms >= 0 then
      pcall(function() lblPing:SetDesc(string.format("%.0f ms", ms)) end)
    end
    local spent = os.clock() - started
    local waitTime = 0.75 - spent
    if waitTime < 0.15 then waitTime = 0.15 end
    task.wait(waitTime)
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
do
local pianoAssistHidden = {}
local pianoAssistStyled = {}
local pianoAssistGui = nil
local pianoAssistExit = nil
local pianoAssistActive = false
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
local function PianoAssistStep()
  local pg = player:FindFirstChild("PlayerGui")
  local gui = pg and pg:FindFirstChild("PianoGui")
  local env = gui and FindPianoEnv() or nil
  local active = env and env.PlayingEnabled == true
  if active and gui then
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
    if pianoAssistActive then PianoAssistUnlock() end
  end))
  pianoAssistRenderBound = true
end)
if not pianoAssistRenderBound then
  pcall(function()
    TrackConn(RunService.Heartbeat:Connect(function()
      if pianoAssistActive then PianoAssistUnlock() end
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
  local wasActive = pianoAssistActive
  PianoAssistRestoreUI()
  pianoAssistGui = nil
  pianoAssistExit = nil
  pianoAssistActive = false
  if wasActive then PianoAssistUnlock() end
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
local CC_BAD_WORDS = {
"简易", "简单", "易弹", "简化", "精简", "精编", "初学者", "初学", "初级", "基础", "新手", "入门", "零基础", "速成",
"大音符", "教学", "拜厄", "小汤", "四手联弹", "双人", "弹唱", "和弦", "伴奏", "单音", "纯旋律", "幼儿", "启蒙",
"片段", "节选", "前奏", "迷你", "儿童", "萌新", "超易", "容易", "练手", "演示", "讲解", "指法教学",
"改编", "降调", "移调", "转调", "短版", "前半段", "后半段", "高潮",
}
local MIDI_BAD_WORDS = {
"karaoke", "backing", "remix", "8bit", "8-bit", "music box", "musicbox", "ringtone", "easy",
"beginner", "simplified", "simple", "tutorial", "short", "snippet", "preview", "transposed", "lower key",
"guitar", "violin", "orchestra", "marching", "concert band", "choir", "vocal", "four hands", "4 hands",
"woodwind", "flute", "clarinet", "bassoon", "quartet", "saxophone", "trumpet", "recorder", "oboe", "cello",
"viola", "brass", "percussion", "string ensemble", "for trio", "for duet", "for harp", "for organ", "for sax", "piano duo",
}
local function IsBadCCTitle(title)
local t = title
for i = 1, #CC_BAD_WORDS do
if t:find(CC_BAD_WORDS[i], 1, true) then return true end
end
if t:find("C调") or t:find("c调") then return true end
local tl = Lower(t)
local bad = { "easy", "beginner", "simplified", "simple", "tutorial", "short", "snippet", "preview", "transposed", "four hands", "4 hands" }
for i = 1, #bad do
if tl:find(bad[i], 1, true) then return true end
end
return false
end
local function IsBadMidiTitle(title)
local tl = Lower(title)
for i = 1, #MIDI_BAD_WORDS do
if tl:find(MIDI_BAD_WORDS[i], 1, true) then return true end
end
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
for id, title in body:gmatch('cchtml/(%d+)%.htm"[^>]-title="([^"]+)"') do
if not seen[id] then
seen[id] = true
rawCount = rawCount + 1
title = HtmlDecode(title)
title = title:gsub("%s*钢琴谱$", ""):gsub("%s+", " ")
if not IsBadCCTitle(title) then
out[#out + 1] = { code = "CC-" .. id, src = "虫虫", kind = "cc", id = id, title = title, url = "https://www.gangqinpu.com/cchtml/" .. id .. ".htm", score = CCScore(title), ord = rawCount }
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
      if not jsonText then
        local page, err = Fetch("https://www.gangqinpu.com/cchtml/" .. id .. ".htm")
        if not page then return nil, "打开曲谱页失败: " .. tostring(err) end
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
    return { code = r.code, src = r.src, kind = r.kind, id = r.id, title = r.title, url = r.url }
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
    end)
  end
  local function SaveData()
    if type(writefile) ~= "function" then return end
    pcall(function()
      local function pack(list)
        local out = {}
        for _, r in ipairs(list) do
          out[#out + 1] = { code = r.code, src = r.src, kind = r.kind, id = r.id, title = r.title, url = r.url }
        end
        return out
      end
      writefile(LibraryFile, HttpService:JSONEncode({ recent = pack(recent), favorites = pack(favorites) }))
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
  local gui, panel, uiScale, list, box, searchBtn, startBtn, stopBtn, closeBtn, collapseBtn, statusLabel, titleBar, nowBar, nowProgressFill, subtitleLabel, bodyFrame, titleLabel
  local miniGui, miniBar, miniTitle, miniSub, miniTime, miniProgress, miniOpenBtn, miniCloseBtn, miniCover, miniDiscTxt
  local tabButtons = {}
  local rows = {}
  local results = {}
  local resultSeen = {}
  local activeTab = "love"
  local categoryShown = {}
  local selected = nil
  local searchSeq = 0
  local searching = false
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
      return math.max(0, math.ceil(playingEndAt - os.clock()))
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
        mSub = "正在播放 · " .. tostring(playingRec.src or "")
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
        setStatus("正在切换: " .. toRec.title .. "\n编码 " .. toRec.code)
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
  local function SelectRecord(rec)
    selected = rec
    UpdateHighlight()
    if rec then
      setStatus("已选: " .. rec.title .. "\n" .. rec.src .. " · " .. rec.code .. " · 点「开始弹奏」")
    end
  end
  RenderList = function()
    if not list then return end
    for _, ch in ipairs(list:GetChildren()) do
      if ch.ClassName == "Frame" or ch.ClassName == "TextButton" then ch:Destroy() end
    end
    rows = {}
    local data = GetActiveList()
    if selected then
      local _, found = FindIn(data, selected.code)
      selected = found
    end
    for i = 1, #data do
      local r = data[i]
      local row = Instance.new("Frame")
      row.Size = UDim2.new(1, -8, 0, 44)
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
      titleLb.Size = UDim2.new(1, -20, 0, 21)
      titleLb.Position = UDim2.new(0, 11, 0, 4)
      titleLb.BackgroundTransparency = 1
      titleLb.Text = r.title
      titleLb.TextColor3 = Color3.fromRGB(236, 241, 252)
      titleLb.TextSize = 12
      titleLb.Font = Enum.Font.GothamBold
      titleLb.TextXAlignment = Enum.TextXAlignment.Left
      titleLb.TextTruncate = Enum.TextTruncate.AtEnd
      titleLb.Parent = rowBtn
      local codeLb = Instance.new("TextLabel")
      codeLb.Size = UDim2.new(1, -20, 0, 14)
      codeLb.Position = UDim2.new(0, 11, 0, 24)
      codeLb.BackgroundTransparency = 1
      codeLb.Text = r.src .. "  ·  " .. r.code
      codeLb.TextColor3 = Color3.fromRGB(132, 147, 178)
      codeLb.TextSize = 9
      codeLb.Font = Enum.Font.Gotham
      codeLb.TextXAlignment = Enum.TextXAlignment.Left
      codeLb.TextTruncate = Enum.TextTruncate.AtEnd
      codeLb.Parent = rowBtn
      rowBtn.MouseButton1Click:Connect(function() SelectRecord(r) end)
      local star = Instance.new("TextButton")
      star.Size = UDim2.new(0, 34, 0, 34)
      star.Position = UDim2.new(1, -38, 0, 5)
      star.BorderSizePixel = 0
      star.AutoButtonColor = true
      star.Font = Enum.Font.GothamBold
      star.TextSize = 17
      star.Parent = row
      Corner(star, 9)
      ApplyStarStyle(star, fav)
      star.MouseButton1Click:Connect(function() ToggleFavorite(r) end)
      rows[#rows + 1] = { btn = rowBtn, star = star, rec = r, frame = row, stroke = rowStroke, titleLb = titleLb }
    end
    list.CanvasSize = UDim2.new(0, 0, 0, #data * 48 + 8)
    UpdateHighlight()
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
        setStatus("已选: " .. selected.title .. "\n" .. selected.src .. " · " .. selected.code .. " · 点「开始弹奏」")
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
      setStatus("已选: " .. selected.title .. "\n" .. selected.src .. " · " .. selected.code)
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
    cancelLoad = true
    results = {}
    resultSeen = {}
    selected = nil
    activeTab = "result"
    UpdateTabs()
    RenderList()
    setStatus("搜索中: 虫虫钢琴...")
    task.spawn(function()
      local cc, e1 = SearchCC(q)
      if seq ~= searchSeq or closedUI or not IsRunActive() then return end
      setStatus("搜索中: 候选" .. #cc .. "首 | 查 BitMidi...")
      local bm, e2 = SearchBM(q)
      if seq ~= searchSeq or closedUI or not IsRunActive() then return end
      setStatus("搜索中: 候选" .. (#cc + #bm) .. "首 | 查 MidiWorld...")
      local mw, e3 = SearchMW(q)
      if seq ~= searchSeq or closedUI or not IsRunActive() then return end
      setStatus("搜索中: 候选" .. (#cc + #bm + #mw) .. "首 | 查 MidiCities...")
      local mc, e4 = SearchMC(q)
      if seq ~= searchSeq or closedUI or not IsRunActive() then return end
      setStatus("搜索中: 候选" .. (#cc + #bm + #mw + #mc) .. "首 | 查 Mutopia...")
      local mp, e5 = SearchMP(q)
      if seq ~= searchSeq or closedUI or not IsRunActive() then return end
      setStatus("搜索中: 候选" .. (#cc + #bm + #mw + #mc + #mp) .. "首 | 查 Mfiles...")
      local mf, e6 = SearchMF(q)
      if seq ~= searchSeq or closedUI or not IsRunActive() then return end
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
        setStatus("找到候选" .. total .. "首\n校验可弹 0/" .. maxTry .. " ...")
      end
      for i = 1, total do
        if #results >= 8 or checked >= maxTry then break end
        if seq ~= searchSeq or closedUI or not IsRunActive() then return end
        local r = cands[i]
        checked = checked + 1
        local ok, events, info = pcall(LoadRecord, r)
        if seq ~= searchSeq or closedUI or not IsRunActive() then return end
        if ok and type(events) == "table" and #events > 0 then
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
        if seq ~= searchSeq or closedUI or not IsRunActive() then return end
        if #results < 8 and checked < maxTry then
          setStatus("校验可弹 " .. checked .. "/" .. maxTry .. "\n通过 " .. #results .. " · 排除 " .. (rejected + failed))
        end
      end
      searching = false
      if working then return end
      if #results == 0 then
        local err = e1 or e2 or e3 or e4 or e5 or e6
        if total == 0 then
          setStatus("无适配结果 · 候选 虫" .. #cc .. " B" .. #bm .. " MW" .. #mw .. " MC" .. #mc .. " MP" .. #mp .. " MF" .. #mf .. "\n" .. (err and tostring(err):sub(1, 32) or "已过滤简易/移调/无关版本"))
        elseif rejected == 0 and failed > 0 then
          setStatus("校验失败\n" .. tostring(lastFail or "网络或曲谱下载失败"):sub(1, 34))
        else
          local line2 = "已校验" .. checked .. "首 · 排除" .. rejected .. "首"
          if failed > 0 then line2 = line2 .. " · 失败" .. failed .. "首" end
          setStatus("没有可弹结果\n" .. line2)
        end
      else
        local line2 = "校验" .. checked .. "/" .. maxTry .. " · 已排除" .. rejected .. "首"
        if failed > 0 then line2 = line2 .. " · 失败" .. failed .. "首" end
        line2 = line2 .. " · 候选" .. total .. "首"
        setStatus("搜索完成 可弹" .. #results .. "首\n" .. line2)
      end
    end)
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
    local titleText = "[" .. rec.src .. "] " .. rec.title .. " · " .. rec.code
    local t0 = os.clock()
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
      task.wait(2)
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
        setStatus("这首正在播放中" .. (rem ~= nil and (" · 剩余 " .. FmtTime(rem)) or "") .. "\n编码 " .. playingRec.code)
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
    setStatus("准备弹奏: " .. rec.title .. "\n编码 " .. rec.code .. " · 读取/校验中...")
    task.spawn(function()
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
      PlayRecord(rec, events)
    end)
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
    gui.DisplayOrder = -99990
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
    title.Size = UDim2.new(1, -150, 0, 21)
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
    subtitleLabel.Size = UDim2.new(1, -150, 0, 15)
    subtitleLabel.Position = UDim2.new(0, 54, 0, 27)
    subtitleLabel.BackgroundTransparency = 1
    subtitleLabel.Text = "在线曲库 · 61键原调校验"
    subtitleLabel.TextXAlignment = Enum.TextXAlignment.Left
    subtitleLabel.Font = Enum.Font.Gotham
    subtitleLabel.TextSize = 9
    subtitleLabel.TextColor3 = Color3.fromRGB(133, 148, 180)
    subtitleLabel.TextTruncate = Enum.TextTruncate.AtEnd
    subtitleLabel.Parent = titleBar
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
    searchRow.Size = UDim2.new(1, -28, 0, 34)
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
    statusLabel = Instance.new("TextLabel")
    statusLabel.Position = UDim2.new(0, 16, 0, 46)
    statusLabel.Size = UDim2.new(1, -32, 0, 27)
    statusLabel.BackgroundTransparency = 1
    statusLabel.Text = currentStatus
    statusLabel.Font = Enum.Font.Gotham
    statusLabel.TextSize = 10
    statusLabel.TextColor3 = Color3.fromRGB(145, 160, 190)
    statusLabel.TextXAlignment = Enum.TextXAlignment.Left
    statusLabel.TextYAlignment = Enum.TextYAlignment.Top
    statusLabel.TextWrapped = true
    statusLabel.Parent = bodyFrame
    local nav = Instance.new("Frame")
    nav.Position = UDim2.new(0, 14, 0, 78)
    nav.Size = UDim2.new(0, 94, 0, 198)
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
      { "love", "情歌" },
      { "kid", "儿歌" },
      { "instrumental", "纯音乐" },
      { "result", "结果" },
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
      b.MouseButton1Click:Connect(function() SetTab(key) end)
    end
    list = Instance.new("ScrollingFrame")
    list.Position = UDim2.new(0, 114, 0, 78)
    list.Size = UDim2.new(1, -128, 0, 198)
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
    local cam = Workspace.CurrentCamera
    if cam then
      conns[#conns + 1] = cam:GetPropertyChangedSignal("ViewportSize"):Connect(function() FitToScreen() end)
    end
    conns[#conns + 1] = searchBtn.MouseButton1Click:Connect(DoSearch)
    conns[#conns + 1] = box.FocusLost:Connect(function(enterPressed)
      if enterPressed then DoSearch() end
    end)
    conns[#conns + 1] = startBtn.MouseButton1Click:Connect(function() StartSelected(false) end)
    conns[#conns + 1] = stopBtn.MouseButton1Click:Connect(function()
      CloseConfirm()
      cancelLoad = true
      searchSeq = searchSeq + 1
      searching = false
      loadingRec = nil
      StopPiano()
      ClearPlaying()
      UpdateNowBar()
      setStatus("已停止")
    end)
    conns[#conns + 1] = collapseBtn.MouseButton1Click:Connect(function()
      SetCollapsed(not collapsed)
    end)
    conns[#conns + 1] = RunService.Heartbeat:Connect(function()
      if closedUI then return end
      if playingRec and (not pianoPlaying or pianoToken ~= playingToken) then
        ClearPlaying()
      end
      UpdateNowBar()
    end)
    conns[#conns + 1] = closeBtn.MouseButton1Click:Connect(function()
      SetCollapsed(true, true)
      if miniGui then miniGui.Enabled = false end
    end)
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
    miniProgBg.Position = UDim2.new(0, 8, 1, -5)
    miniProgBg.Size = UDim2.new(1, -16, 0, 2)
    miniProgBg.BackgroundColor3 = Color3.fromRGB(42, 50, 88)
    miniProgBg.BorderSizePixel = 0
    miniProgBg.Parent = miniBar
    Corner(miniProgBg, 1)
    miniProgress = Instance.new("Frame")
    miniProgress.Size = UDim2.new(0, 0, 1, 1)
    miniProgress.BackgroundColor3 = Color3.fromRGB(180, 150, 255)
    miniProgress.BorderSizePixel = 0
    miniProgress.Parent = miniProgBg
    Corner(miniProgress, 1)
    local miniProgGrad = Instance.new("UIGradient")
    miniProgGrad.Color = ColorSequence.new({
      ColorSequenceKeypoint.new(0, Color3.fromRGB(100, 150, 255)),
      ColorSequenceKeypoint.new(1, Color3.fromRGB(214, 110, 245)),
    })
    miniProgGrad.Parent = miniProgress
    conns[#conns + 1] = miniOpenBtn.MouseButton1Click:Connect(function()
      if collapsed then SetTab("love") end
      SetCollapsed(not collapsed)
    end)
    conns[#conns + 1] = miniCloseBtn.MouseButton1Click:Connect(function()
      SetCollapsed(true, true)
      if miniGui then miniGui.Enabled = false end
    end)
    FitToScreen()
    task.defer(FitToScreen)
    SetTab("love")
    UpdateNowBar()
  end
  local function Open()
    if closedUI then return end
    BuildUI()
    if not panel then return end
    SetTab("love")
    if playingRec and (not pianoPlaying or pianoToken ~= playingToken) then
      ClearPlaying()
      if currentStatus:find("开始弹奏", 1, true) then setStatus("已停止") end
    end
    if miniGui then miniGui.Enabled = true end
    if collapsed or not panel.Visible then
      SetCollapsed(false)
    else
      FitToScreen()
    end
    UpdateNowBar()
  end
  return Open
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