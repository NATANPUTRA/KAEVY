--========================================================
-- KAEVY HUB v5.4 | MODULAR DARK CONTROL CENTER
-- Reference GUI (pure visual, no game logic)
-- Roblox LocalScript
--========================================================

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

-- Bersihkan instance lama jika ada
local OLD = PlayerGui:FindFirstChild("KAEVY_HUB")
if OLD then OLD:Destroy() end

--========================================================
-- THEME
--========================================================

local C = {
    Background = Color3.fromHex("#2A3341"),
    Secondary  = Color3.fromHex("#697174"),
    Accent     = Color3.fromHex("#4F503A"),
    Card       = Color3.fromHex("#303B47"),
    Border     = Color3.fromHex("#46515C"),
    Sidebar    = Color3.fromHex("#222B37"),
    White      = Color3.fromHex("#FFFFFF"),
    Muted      = Color3.fromRGB(170, 180, 190),
}

local T = {
    Fast = 0.15,
    Normal = 0.2,
    Slow = 0.3,
}

--========================================================
-- HELPERS
--========================================================

local function Create(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local function Corner(parent, radius)
    return Create("UICorner", { CornerRadius = UDim.new(0, radius or 10) }, parent)
end

local function Stroke(parent, color, trans)
    return Create("UIStroke", {
        Color = color or C.Border,
        Thickness = 1,
        Transparency = trans or 0.25,
    }, parent)
end

local function Tween(obj, duration, properties)
    local t = TweenService:Create(
        obj,
        TweenInfo.new(duration, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
        properties
    )
    t:Play()
    return t
end

local function Label(parent, text, size, bold)
    return Create("TextLabel", {
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = C.White,
        TextSize = size or 14,
        Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
    }, parent)
end

local function Button(parent, text, size, pos, fontSize)
    local b = Create("TextButton", {
        Size = size,
        Position = pos,
        BackgroundColor3 = C.Secondary,
        BackgroundTransparency = 0.1,
        BorderSizePixel = 0,
        Text = text,
        TextColor3 = C.White,
        TextSize = fontSize or 14,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = false,
    }, parent)
    Corner(b, 7)
    b.MouseEnter:Connect(function()
        Tween(b, T.Fast, { BackgroundTransparency = 0 })
    end)
    b.MouseLeave:Connect(function()
        Tween(b, T.Fast, { BackgroundTransparency = 0.1 })
    end)
    return b
end

local Connections = {}
local function Bind(conn)
    table.insert(Connections, conn)
    return conn
end

--========================================================
-- ROOT
--========================================================

local Screen = Create("ScreenGui", {
    Name = "KAEVY_HUB",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 100,
}, PlayerGui)

--========================================================
-- MAIN WINDOW
--========================================================

local Main = Create("Frame", {
    Name = "Main",
    Size = UDim2.fromOffset(700, 460),
    Position = UDim2.new(0.5, -350, 0.5, -230),
    BackgroundColor3 = C.Background,
    BorderSizePixel = 0,
    ClipsDescendants = true,
}, Screen)

Corner(Main, 14)
Stroke(Main)

-- HEADER
local Header = Create("Frame", {
    Size = UDim2.new(1, 0, 0, 58),
    BackgroundColor3 = C.Background,
    BorderSizePixel = 0,
}, Main)

local Logo = Create("Frame", {
    Position = UDim2.fromOffset(16, 10),
    Size = UDim2.fromOffset(38, 38),
    BackgroundColor3 = C.Accent,
}, Header)
Corner(Logo, 9)

local LogoText = Label(Logo, "K", 22, true)
LogoText.Size = UDim2.fromScale(1, 1)
LogoText.TextXAlignment = Enum.TextXAlignment.Center

local Brand = Label(Header, "KAEVY HUB", 15, true)
Brand.Position = UDim2.fromOffset(64, 9)
Brand.Size = UDim2.fromOffset(180, 22)

local Version = Label(Header, "CONTROL CENTER  /  5.4.0", 9, false)
Version.Position = UDim2.fromOffset(65, 31)
Version.Size = UDim2.fromOffset(200, 15)
Version.TextColor3 = C.Muted

local MinButton = Button(Header, "—", UDim2.fromOffset(30, 30), UDim2.new(1, -105, 0, 14))
local HideButton = Button(Header, "□", UDim2.fromOffset(30, 30), UDim2.new(1, -68, 0, 14))
local CloseButton = Button(Header, "×", UDim2.fromOffset(30, 30), UDim2.new(1, -31, 0, 14))

-- BODY
local Body = Create("Frame", {
    Position = UDim2.fromOffset(0, 58),
    Size = UDim2.new(1, 0, 1, -58),
    BackgroundTransparency = 1,
}, Main)

-- SIDEBAR
local Sidebar = Create("Frame", {
    Size = UDim2.new(0, 72, 1, 0),
    BackgroundColor3 = C.Sidebar,
    BorderSizePixel = 0,
}, Body)

Create("UIListLayout", {
    Padding = UDim.new(0, 12),
    HorizontalAlignment = Enum.HorizontalAlignment.Center,
    SortOrder = Enum.SortOrder.LayoutOrder,
}, Sidebar)

Create("UIPadding", { PaddingTop = UDim.new(0, 16) }, Sidebar)

-- CONTENT
local Content = Create("Frame", {
    Position = UDim2.fromOffset(72, 0),
    Size = UDim2.new(1, -72, 1, 0),
    BackgroundTransparency = 1,
    ClipsDescendants = true,
}, Body)

local PageContainer = Create("Frame", {
    Position = UDim2.fromOffset(18, 15),
    Size = UDim2.new(1, -36, 1, -30),
    BackgroundTransparency = 1,
}, Content)

--========================================================
-- PAGE SYSTEM
--========================================================

local Pages = {}
local CurrentPage = nil

local function NewPage(name)
    local page = Create("ScrollingFrame", {
        Name = name,
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = C.Accent,
        CanvasSize = UDim2.new(),
        Visible = false,
    }, PageContainer)

    local layout = Create("UIListLayout", {
        Padding = UDim.new(0, 12),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, page)

    Bind(layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        page.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 15)
    end))

    Pages[name] = page
    return page
end

local function SwitchPage(name)
    local nextPage = Pages[name]
    if not nextPage or CurrentPage == nextPage then return end
    if CurrentPage then CurrentPage.Visible = false end

    CurrentPage = nextPage
    nextPage.Visible = true
    nextPage.CanvasPosition = Vector2.zero
    nextPage.Position = UDim2.fromOffset(8, 0)

    Tween(nextPage, T.Normal, { Position = UDim2.fromOffset(0, 0) })
end

--========================================================
-- WIDGETS
--========================================================

local function Card(parent, height)
    local card = Create("Frame", {
        Size = UDim2.new(1, 0, 0, height),
        BackgroundColor3 = C.Card,
        BorderSizePixel = 0,
    }, parent)
    Corner(card, 11)
    Stroke(card)
    return card
end

local function Section(parent, title)
    local label = Label(parent, title, 11, true)
    label.Size = UDim2.new(1, 0, 0, 22)
    label.TextColor3 = C.Muted
    return label
end

local function StatCard(parent, title, value)
    local card = Create("Frame", { BackgroundColor3 = C.Card }, parent)
    Corner(card, 10)
    Stroke(card)

    local t = Label(card, title, 11, false)
    t.Position = UDim2.fromOffset(13, 12)
    t.Size = UDim2.new(1, -25, 0, 20)
    t.TextColor3 = C.Muted

    local v = Label(card, value, 23, true)
    v.Position = UDim2.fromOffset(13, 38)
    v.Size = UDim2.new(1, -25, 0, 35)

    return v
end

local function ToggleCard(parent, name, default, callback)
    local card = Card(parent, 52)

    local title = Label(card, name, 12, true)
    title.Position = UDim2.fromOffset(14, 0)
    title.Size = UDim2.new(1, -90, 1, 0)

    local btn = Create("TextButton", {
        Size = UDim2.fromOffset(48, 25),
        Position = UDim2.new(1, -62, 0.5, -12),
        BackgroundColor3 = default and C.Accent or C.Secondary,
        Text = default and "ON" or "OFF",
        TextColor3 = C.White,
        TextSize = 10,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = false,
    }, card)
    Corner(btn, 7)

    local state = default
    btn.Activated:Connect(function()
        state = not state
        btn.Text = state and "ON" or "OFF"
        Tween(btn, T.Fast, { BackgroundColor3 = state and C.Accent or C.Secondary })
        if callback then callback(state) end
    end)
end

local function SliderCard(parent, name, min, max, default, callback)
    local card = Card(parent, 82)

    local title = Label(card, name, 12, true)
    title.Position = UDim2.fromOffset(14, 8)
    title.Size = UDim2.new(1, -60, 0, 22)

    local valueLabel = Label(card, tostring(default), 11, false)
    valueLabel.Position = UDim2.new(1, -60, 0, 8)
    valueLabel.Size = UDim2.fromOffset(45, 22)
    valueLabel.TextXAlignment = Enum.TextXAlignment.Right

    local bar = Create("Frame", {
        Position = UDim2.fromOffset(14, 46),
        Size = UDim2.new(1, -28, 0, 5),
        BackgroundColor3 = C.Secondary,
    }, card)
    Corner(bar, 5)

    local fill = Create("Frame", {
        Size = UDim2.new((default - min) / (max - min), 0, 1, 0),
        BackgroundColor3 = C.Accent,
    }, bar)
    Corner(fill, 5)

    local knob = Create("TextButton", {
        Size = UDim2.fromOffset(14, 14),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new((default - min) / (max - min), 0, 0.5, 0),
        BackgroundColor3 = C.White,
        Text = "",
        AutoButtonColor = false,
    }, bar)
    Corner(knob, 7)

    local dragging = false

    local function Update(input)
        local x = math.clamp(
            (input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X,
            0, 1
        )
        local value = min + (max - min) * x
        local rounded = math.floor(value * 100 + 0.5) / 100

        fill.Size = UDim2.new(x, 0, 1, 0)
        knob.Position = UDim2.new(x, 0, 0.5, 0)
        valueLabel.Text = tostring(rounded)

        if callback then callback(rounded) end
    end

    local function StartDrag(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            Update(input)
        end
    end

    knob.InputBegan:Connect(StartDrag)
    bar.InputBegan:Connect(StartDrag)

    Bind(UserInputService.InputChanged:Connect(function(input)
        if not dragging then return end
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then
            Update(input)
        end
    end))

    Bind(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))
end

--========================================================
-- PAGES
--========================================================

-- OVERVIEW
local Overview = NewPage("Overview")
Section(Overview, "DASHBOARD / OVERVIEW")

local Welcome = Card(Overview, 70)
local WelcomeTitle = Label(Welcome, "Welcome to KAEVY HUB", 17, true)
WelcomeTitle.Position = UDim2.fromOffset(16, 10)
WelcomeTitle.Size = UDim2.new(1, -30, 0, 25)

local WelcomeSub = Label(Welcome, "Your control center is ready.", 11, false)
WelcomeSub.Position = UDim2.fromOffset(16, 38)
WelcomeSub.Size = UDim2.new(1, -30, 0, 18)
WelcomeSub.TextColor3 = C.Muted

local Stats = Create("Frame", {
    Size = UDim2.new(1, 0, 0, 100),
    BackgroundTransparency = 1,
}, Overview)

Create("UIGridLayout", {
    CellSize = UDim2.new(0.5, -7, 1, 0),
    CellPadding = UDim2.fromOffset(14, 0),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, Stats)

local FPSValue = StatCard(Stats, "PERFORMANCE", "--")
local PingValue = StatCard(Stats, "NETWORK", "--")

Section(Overview, "QUICK ACTIONS")

local Quick = Card(Overview, 90)
local QuickText = Label(Quick, "Quick access", 13, true)
QuickText.Position = UDim2.fromOffset(15, 10)
QuickText.Size = UDim2.new(1, -30, 0, 22)

local QuickSub = Label(Quick, "Open Modules to view available features.", 11, false)
QuickSub.Position = UDim2.fromOffset(15, 38)
QuickSub.Size = UDim2.new(1, -30, 0, 20)
QuickSub.TextColor3 = C.Muted

-- MODULES
local Modules = NewPage("Modules")
Section(Modules, "MODULES / AVAILABLE")

local function ModuleCard(name, description)
    local card = Card(Modules, 72)

    local title = Label(card, name, 13, true)
    title.Position = UDim2.fromOffset(14, 10)
    title.Size = UDim2.new(1, -90, 0, 22)

    local desc = Label(card, description, 10, false)
    desc.Position = UDim2.fromOffset(14, 35)
    desc.Size = UDim2.new(1, -90, 0, 20)
    desc.TextColor3 = C.Muted

    local toggle = Create("TextButton", {
        Size = UDim2.fromOffset(45, 24),
        Position = UDim2.new(1, -60, 0.5, -12),
        BackgroundColor3 = C.Secondary,
        Text = "OFF",
        TextSize = 9,
        Font = Enum.Font.GothamBold,
        TextColor3 = C.White,
        AutoButtonColor = false,
    }, card)
    Corner(toggle, 7)

    local enabled = false
    toggle.Activated:Connect(function()
        enabled = not enabled
        toggle.Text = enabled and "ON" or "OFF"
        Tween(toggle, T.Fast, { BackgroundColor3 = enabled and C.Accent or C.Secondary })
    end)
end

ModuleCard("Module One", "Example module placeholder")
ModuleCard("Module Two", "Example module placeholder")
ModuleCard("Module Three", "Example module placeholder")

-- SETTINGS
local Settings = NewPage("Settings")
Section(Settings, "CONFIGURATION / INTERFACE")

SliderCard(Settings, "UI TRANSPARENCY", 0, 80, 0, function(value)
    Main.BackgroundTransparency = value / 100
end)

SliderCard(Settings, "UI SCALE", 0.8, 1.2, 1, function(value)
    Main.Size = UDim2.fromOffset(700 * value, 460 * value)
    Main.Position = UDim2.new(0.5, -350 * value, 0.5, -230 * value)
end)

ToggleCard(Settings, "SNAKE BORDER", true, function(state)
    Main:FindFirstChildOfClass("UIStroke").Enabled = state
end)

ToggleCard(Settings, "ANIMATIONS", true)
ToggleCard(Settings, "BLUR EFFECT", false)

-- ABOUT
local About = NewPage("About")
Section(About, "INFORMATION")

local AboutCard = Card(About, 130)
local AboutTitle = Label(AboutCard, "KAEVY HUB", 20, true)
AboutTitle.Position = UDim2.fromOffset(16, 15)
AboutTitle.Size = UDim2.new(1, -30, 0, 30)

local AboutDesc = Label(AboutCard,
    "Modern Dark Control Center\nVersion 5.4.0\nRoblox Luau Interface",
    12, false
)
AboutDesc.Position = UDim2.fromOffset(16, 50)
AboutDesc.Size = UDim2.new(1, -30, 0, 65)
AboutDesc.TextColor3 = C.Muted

--========================================================
-- NAVIGATION
--========================================================

local Navigation = {
    { Name = "Overview", Icon = "⌂" },
    { Name = "Modules",  Icon = "▦" },
    { Name = "Settings", Icon = "⚙" },
    { Name = "About",    Icon = "ⓘ" },
}

local NavButtons = {}

for index, item in ipairs(Navigation) do
    local button = Create("TextButton", {
        Name = item.Name,
        Size = UDim2.fromOffset(42, 42),
        BackgroundColor3 = index == 1 and C.Accent or C.Card,
        BackgroundTransparency = 0.1,
        Text = item.Icon,
        TextSize = 20,
        TextColor3 = C.White,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = false,
        LayoutOrder = index,
    }, Sidebar)
    Corner(button, 10)
    NavButtons[item.Name] = button

    button.MouseEnter:Connect(function()
        if CurrentPage ~= Pages[item.Name] then
            Tween(button, T.Fast, { BackgroundTransparency = 0 })
        end
    end)
    button.MouseLeave:Connect(function()
        if CurrentPage ~= Pages[item.Name] then
            Tween(button, T.Fast, { BackgroundTransparency = 0.1 })
        end
    end)

    button.Activated:Connect(function()
        SwitchPage(item.Name)
        for name, nb in pairs(NavButtons) do
            Tween(nb, T.Fast, {
                BackgroundColor3 = (name == item.Name) and C.Accent or C.Card,
            })
        end
    end)
end

SwitchPage("Overview")

--========================================================
-- DRAG
--========================================================

local dragging, dragStart, startPosition

Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = Main.Position
    end
end)

Bind(UserInputService.InputChanged:Connect(function(input)
    if not dragging then return end
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(
            startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
        )
    end
end))

Bind(UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end))

--========================================================
-- MINIMIZE / RESTORE
--========================================================

local DynamicBar = Create("TextButton", {
    Name = "DynamicBar",
    Size = UDim2.fromOffset(260, 38),
    Position = UDim2.new(0.5, -130, 0, 15),
    BackgroundColor3 = C.Background,
    BackgroundTransparency = 0.05,
    Text = "",
    Visible = false,
    AutoButtonColor = false,
}, Screen)
Corner(DynamicBar, 12)
Stroke(DynamicBar)

local BarTitle = Label(DynamicBar, "K  KAEVY HUB", 11, true)
BarTitle.Position = UDim2.fromOffset(13, 0)
BarTitle.Size = UDim2.fromOffset(115, 38)

local RestoreText = Label(DynamicBar, "RESTORE  +", 10, true)
RestoreText.Position = UDim2.new(1, -90, 0, 0)
RestoreText.Size = UDim2.fromOffset(78, 38)
RestoreText.TextXAlignment = Enum.TextXAlignment.Center

DynamicBar.MouseEnter:Connect(function()
    Tween(DynamicBar, T.Fast, { BackgroundTransparency = 0 })
end)
DynamicBar.MouseLeave:Connect(function()
    Tween(DynamicBar, T.Fast, { BackgroundTransparency = 0.05 })
end)

local function Minimize()
    Main.Visible = false
    DynamicBar.Visible = true
end

local function Restore()
    DynamicBar.Visible = false
    Main.Visible = true
end

MinButton.Activated:Connect(Minimize)
DynamicBar.Activated:Connect(Restore)

--========================================================
-- FLOATING ICON
--========================================================

local Floating = Create("TextButton", {
    Name = "FloatingIcon",
    Size = UDim2.fromOffset(42, 42),
    Position = UDim2.new(0, 20, 0.5, -21),
    BackgroundColor3 = C.Accent,
    Text = "K",
    TextColor3 = C.White,
    TextSize = 20,
    Font = Enum.Font.GothamBold,
    Visible = false,
    AutoButtonColor = false,
}, Screen)
Corner(Floating, 13)
Stroke(Floating)

HideButton.Activated:Connect(function()
    Main.Visible = false
    DynamicBar.Visible = false
    Floating.Visible = true
end)

Floating.Activated:Connect(function()
    Floating.Visible = false
    Main.Visible = true
end)

--========================================================
-- CLOSE + CLEANUP
--========================================================

CloseButton.Activated:Connect(function()
    Tween(Main, T.Normal, { BackgroundTransparency = 1 })
    task.wait(T.Normal)
    for _, c in ipairs(Connections) do pcall(function() c:Disconnect() end) end
    Screen:Destroy()
end)

--========================================================
-- PERFORMANCE DISPLAY
--========================================================

local frameCount = 0
local lastTime = os.clock()

Bind(RunService.RenderStepped:Connect(function()
    frameCount += 1
    local now = os.clock()
    if now - lastTime >= 1 then
        FPSValue.Text = tostring(math.floor(frameCount / (now - lastTime)))
        frameCount = 0
        lastTime = now

        local ping = "--"
        pcall(function()
            ping = math.floor(
                game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue()
            ) .. " ms"
        end)
        PingValue.Text = ping
    end
end))

print("KAEVY HUB GUI v5.4 loaded")