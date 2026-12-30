--========================================================
-- THEME PAGE
--========================================================

Section(ThemesPage, "CHOOSE THEME", 5)

local ThemeNames = {"Slate", "Olive", "Purple", "Dark"}

local function ApplyTheme(name)
    if not Themes[name] then return end

    Config.Theme = name
    Theme = Themes[name]

    Tween(Main, { BackgroundColor3 = Theme.Background }, 0.2)
    MainStroke.Color = Theme.Secondary

    for pageName, button in pairs(PageButtons) do
        button.BackgroundColor3 =
            pageName == CurrentPage and Theme.Accent or Theme.Secondary
    end

    FlyButton.BackgroundColor3 =
        FlyEnabled and Theme.Accent or Theme.Secondary
end

for index, name in ipairs(ThemeNames) do
    local button = Button(
        ThemesPage,
        name,
        UDim2.fromOffset(180, 42),
        UDim2.fromOffset(5, 42 + (index - 1) * 53)
    )

    button.Activated:Connect(function()
        ApplyTheme(name)
    end)
end

--========================================================
-- SETTINGS PAGE
--========================================================

Section(SettingsPage, "INTERFACE", 5)

local function SettingLabel(parent, text, y)
    return New("TextLabel", {
        Size = UDim2.new(1, -15, 0, 25),
        Position = UDim2.fromOffset(5, y),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = Theme.Text,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 5
    }, parent)
end

local function MakeToggle(parent, label, y, initial, callback)
    SettingLabel(parent, label, y)

    local button = Button(
        parent,
        initial and "ON" or "OFF",
        UDim2.fromOffset(65, 28),
        UDim2.new(1, -80, 0, y - 2)
    )

    button.Activated:Connect(function()
        initial = not initial
        button.Text = initial and "ON" or "OFF"
        callback(initial)
    end)

    return button
end

local SliderRegistry = {}

local function MakeSlider(parent, label, y, minimum, maximum, initial, callback)
    SettingLabel(parent, label, y)

    local valueLabel = New("TextLabel", {
        Size = UDim2.fromOffset(65, 24),
        Position = UDim2.new(1, -75, 0, y),
        BackgroundTransparency = 1,
        Text = tostring(initial),
        TextColor3 = Theme.Text,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Right,
        ZIndex = 5
    }, parent)

    local track = New("Frame", {
        Size = UDim2.new(1, -20, 0, 7),
        Position = UDim2.fromOffset(5, y + 32),
        BackgroundColor3 = Theme.Secondary,
        BorderSizePixel = 0,
        ZIndex = 5
    }, parent)

    Corner(track, 5)

    local fill = New("Frame", {
        Size = UDim2.fromScale((initial - minimum) / (maximum - minimum), 1),
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0,
        ZIndex = 6
    }, track)

    Corner(fill, 5)

    local hitbox = New("TextButton", {
        Size = UDim2.new(1, 0, 0, 30),
        Position = UDim2.fromOffset(0, -11),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 7
    }, track)

    local activeTouch = nil
    local activeMouse = false

    local function SetValue(input)
        local percent = math.clamp(
            (input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X,
            0, 1
        )

        local value = minimum + percent * (maximum - minimum)
        value = math.floor(value * 100 + 0.5) / 100

        fill.Size = UDim2.fromScale(percent, 1)
        valueLabel.Text = tostring(value)
        callback(value)
    end

    hitbox.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch then
            activeTouch = input
            SetValue(input)
        elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
            activeMouse = true
            SetValue(input)
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if activeTouch and input == activeTouch then
            SetValue(input)
        elseif activeMouse
            and input.UserInputType == Enum.UserInputType.MouseMovement
            and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
            SetValue(input)
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input == activeTouch then
            activeTouch = nil
        end
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            activeMouse = false
        end
    end)

    local function SetSliderValue(value)
        value = math.clamp(value, minimum, maximum)
        local percent = (value - minimum) / (maximum - minimum)
        fill.Size = UDim2.fromScale(percent, 1)
        valueLabel.Text = tostring(value)
        callback(value)
    end

    table.insert(SliderRegistry, { Set = SetSliderValue, Default = initial })
    return SetSliderValue
end

local SetTransparency
local SetScale

SetTransparency = MakeSlider(
    SettingsPage, "UI TRANSPARENCY", 42, 0, 80, Config.Transparency,
    function(value)
        Config.Transparency = value
        Main.BackgroundTransparency = value / 100
    end
)

MakeToggle(SettingsPage, "SNAKE BORDER", 105, Config.Snake, function(value)
    Config.Snake = value
    MainStroke.Enabled = value
end)

SetScale = MakeSlider(
    SettingsPage, "UI SCALE", 160, 0.8, 1.2, Config.Scale,
    function(value)
        Config.Scale = value
        MainScale.Scale = value
    end
)

MakeToggle(SettingsPage, "ANIMATIONS", 225, Config.Animation, function(value)
    Config.Animation = value
end)

MakeToggle(SettingsPage, "BLUR EFFECT", 270, Config.Blur, function(value)
    Config.Blur = value

    local blur = Lighting:FindFirstChild("KaevyBlur")

    if value then
        if not blur then
            blur = Instance.new("BlurEffect")
            blur.Name = "KaevyBlur"
            blur.Size = 0
            blur.Parent = Lighting
        end
        Tween(blur, { Size = 12 }, 0.2)
    elseif blur then
        blur:Destroy()
    end
end)

local ResetButton = Button(
    SettingsPage, "RESET SETTINGS",
    UDim2.fromOffset(150, 36), UDim2.fromOffset(5, 325)
)

ResetButton.Activated:Connect(function()
    Config.Transparency = 0
    Config.Scale = 1
    Config.Animation = true
    Config.Blur = false
    Config.Snake = true

    ApplyTheme("Slate")

    SetTransparency(0)
    SetScale(1)

    Main.BackgroundTransparency = 0
    MainScale.Scale = 1
    MainStroke.Enabled = true

    local blur = Lighting:FindFirstChild("KaevyBlur")
    if blur then
        blur:Destroy()
    end
end)

--========================================================
-- DYNAMIC BAR
--========================================================

DynamicBar = New("Frame", {
    Size = UDim2.fromOffset(230, 38),
    Position = UDim2.new(0.5, -115, 0, 8),
    BackgroundColor3 = Theme.Background,
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = 20
}, Screen)

Corner(DynamicBar, 12)
Border(DynamicBar, Theme.Secondary, 0.3)

local DynamicK = New("TextButton", {
    Size = UDim2.fromOffset(35, 30),
    Position = UDim2.fromOffset(5, 4),
    BackgroundTransparency = 1,
    Text = "K",
    TextColor3 = Theme.Text,
    Font = Enum.Font.GothamBold,
    TextSize = 16,
    ZIndex = 21
}, DynamicBar)

local DynamicFPS = New("TextLabel", {
    Size = UDim2.fromOffset(65, 30),
    Position = UDim2.fromOffset(48, 4),
    BackgroundTransparency = 1,
    Text = "FPS --",
    TextColor3 = Theme.Text,
    Font = Enum.Font.Gotham,
    TextSize = 11,
    ZIndex = 21
}, DynamicBar)

local DynamicPing = New("TextLabel", {
    Size = UDim2.fromOffset(65, 30),
    Position = UDim2.fromOffset(112, 4),
    BackgroundTransparency = 1,
    Text = "PING --",
    TextColor3 = Theme.Text,
    Font = Enum.Font.Gotham,
    TextSize = 11,
    ZIndex = 21
}, DynamicBar)

local RestoreButton = New("TextButton", {
    Size = UDim2.fromOffset(35, 30),
    Position = UDim2.fromOffset(185, 4),
    BackgroundTransparency = 1,
    Text = "+",
    TextColor3 = Theme.Text,
    Font = Enum.Font.GothamBold,
    TextSize = 19,
    ZIndex = 21
}, DynamicBar)

--========================================================
-- FLOATING K
--========================================================

FloatingButton = New("TextButton", {
    Size = UDim2.fromOffset(48, 48),
    Position = UDim2.new(0, 20, 0.5, -24),
    BackgroundColor3 = Theme.Background,
    Text = "K",
    TextColor3 = Theme.Text,
    TextSize = 18,
    Font = Enum.Font.GothamBold,
    Visible = false,
    ZIndex = 30
}, Screen)

Corner(FloatingButton, 15)
Border(FloatingButton, Theme.Secondary, 0.2)

local function Restore()
    Main.Visible = true
    DynamicBar.Visible = false
    FloatingButton.Visible = false
end

DynamicK.Activated:Connect(Restore)
RestoreButton.Activated:Connect(Restore)
FloatingButton.Activated:Connect(Restore)

--========================================================
-- WINDOW ACTIONS
--========================================================

MinButton.Activated:Connect(function()
    Main.Visible = false
    DynamicBar.Visible = true
    FloatingButton.Visible = false
end)

HideButton.Activated:Connect(function()
    Main.Visible = false
    DynamicBar.Visible = false
    FloatingButton.Visible = true
end)

CloseButton.Activated:Connect(function()
    StopFly()

    if FPSConnection then
        FPSConnection:Disconnect()
        FPSConnection = nil
    end

    local blur = Lighting:FindFirstChild("KaevyBlur")
    if blur then
        blur:Destroy()
    end

    Screen:Destroy()
end)

--========================================================
-- PERFORMANCE MONITOR
--========================================================

local frameCount = 0
local lastTime = os.clock()

FPSConnection = RunService.RenderStepped:Connect(function()
    frameCount += 1

    local now = os.clock()

    if now - lastTime >= 1 then
        local fps = math.floor(frameCount / (now - lastTime))

        frameCount = 0
        lastTime = now

        local ping = "--"

        pcall(function()
            ping = math.floor(
                Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
            ) .. " ms"
        end)

        FPSLabel.Text = tostring(fps)
        PingLabel.Text = ping

        DynamicFPS.Text = "FPS " .. fps
        DynamicPing.Text = "PING " .. ping
    end
end)

--========================================================
-- SHOW MAIN
--========================================================

Main.Visible = true
Main.BackgroundTransparency = 1

Tween(Main, { BackgroundTransparency = Config.Transparency / 100 }, 0.3)
Tween(Loading, { BackgroundTransparency = 1 }, 0.3)

task.wait(0.35)
Loading:Destroy()

print("KAEVY HUB v5.3 loaded")