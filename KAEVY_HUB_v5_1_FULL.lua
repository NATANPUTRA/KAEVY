--========================================================
-- KAEVY HUB v5.0 | CLEAN REBUILD
-- LocalScript
-- StarterPlayer > StarterPlayerScripts
--========================================================

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Stats = game:GetService("Stats")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

--========================================================
-- CONFIG
--========================================================

local Themes = {
    Slate = {
        Background = Color3.fromRGB(42, 51, 65),
        Secondary = Color3.fromRGB(105, 113, 116),
        Accent = Color3.fromRGB(79, 80, 58),
        Text = Color3.fromRGB(255, 255, 255)
    },

    Olive = {
        Background = Color3.fromRGB(43, 49, 39),
        Secondary = Color3.fromRGB(105, 113, 100),
        Accent = Color3.fromRGB(79, 80, 58),
        Text = Color3.fromRGB(255, 255, 255)
    },

    Purple = {
        Background = Color3.fromRGB(48, 40, 65),
        Secondary = Color3.fromRGB(105, 96, 125),
        Accent = Color3.fromRGB(91, 70, 125),
        Text = Color3.fromRGB(255, 255, 255)
    },

    Dark = {
        Background = Color3.fromRGB(25, 28, 34),
        Secondary = Color3.fromRGB(65, 70, 78),
        Accent = Color3.fromRGB(79, 80, 58),
        Text = Color3.fromRGB(255, 255, 255)
    }
}

local Config = {
    Theme = "Slate",
    Transparency = 0,
    Scale = 1,
    Animation = true,
    Blur = false,
    Snake = true
}

local Theme = Themes.Slate
local CurrentPage = "General"

local FlyEnabled = false
local FlySpeed = 55

local FlyAttachment
local FlyVelocity
local FlyConnection
local PreviousAutoRotate = true

local Main
local MainScale
local MainStroke
local FloatingButton
local DynamicBar
local FlyButton
local FPSLabel
local PingLabel

local function Tween(object, properties, duration)
    if not Config.Animation then
        for property, value in pairs(properties) do
            object[property] = value
        end
        return
    end

    local tween = TweenService:Create(
        object,
        TweenInfo.new(
            duration or 0.2,
            Enum.EasingStyle.Quart,
            Enum.EasingDirection.Out
        ),
        properties
    )

    tween:Play()
    return tween
end

local function New(class, properties, parent)
    local object = Instance.new(class)

    for key, value in pairs(properties or {}) do
        object[key] = value
    end

    object.Parent = parent
    return object
end

local function Corner(object, radius)
    New("UICorner", {
        CornerRadius = UDim.new(0, radius or 9)
    }, object)
end

local function Border(object, color, transparency)
    return New("UIStroke", {
        Color = color,
        Thickness = 1,
        Transparency = transparency or 0.4
    }, object)
end

--========================================================
-- SCREEN
--========================================================

local Screen = New("ScreenGui", {
    Name = "KAEVY_HUB",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, PlayerGui)

--========================================================
-- LOADING: DYNAMIC ISLAND | EXACTLY 3 SECONDS
--========================================================

local Loading = New("Frame", {
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = Theme.Background,
    BorderSizePixel = 0,
    ZIndex = 100
}, Screen)

local Island = New("Frame", {
    Size = UDim2.fromOffset(14, 14),
    Position = UDim2.new(0.5, -7, 0.5, -7),
    BackgroundColor3 = Color3.fromRGB(10, 12, 15),
    BorderSizePixel = 0,
    ZIndex = 101
}, Loading)

Corner(Island, 999)

local Runner = New("Frame", {
    Size = UDim2.fromOffset(7, 7),
    Position = UDim2.fromOffset(4, 3.5),
    BackgroundColor3 = Theme.Secondary,
    BorderSizePixel = 0,
    ZIndex = 102
}, Island)

Corner(Runner, 999)

local LoadingStarted = os.clock()
local LoadingDuration = 3

-- Expand the capsule, then move the small pulse from left to right.
task.spawn(function()
    local expand = TweenService:Create(
        Island,
        TweenInfo.new(0.45, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
        {
            Size = UDim2.fromOffset(190, 14),
            Position = UDim2.new(0.5, -95, 0.5, -7)
        }
    )

    expand:Play()
    expand.Completed:Wait()

    while os.clock() - LoadingStarted < LoadingDuration do
        local remaining = LoadingDuration - (os.clock() - LoadingStarted)
        local duration = math.min(0.55, remaining)
        if duration <= 0 then break end

        local forward = TweenService:Create(
            Runner,
            TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
            {Position = UDim2.new(1, -11, 0, 3.5)}
        )

        forward:Play()
        forward.Completed:Wait()

        if os.clock() - LoadingStarted >= LoadingDuration then
            break
        end

        Runner.Position = UDim2.fromOffset(4, 3.5)
    end
end)

task.wait(math.max(0, LoadingDuration - (os.clock() - LoadingStarted)))

--========================================================
-- MAIN WINDOW
--========================================================

Main = New("Frame", {
    Size = UDim2.fromOffset(650, 410),
    Position = UDim2.new(0.5, -325, 0.5, -205),
    BackgroundColor3 = Theme.Background,
    BackgroundTransparency = Config.Transparency / 100,
    BorderSizePixel = 0,
    Visible = false,
    ClipsDescendants = true,
    ZIndex = 2
}, Screen)

Corner(Main, 14)
MainStroke = Border(Main, Theme.Secondary, 0.35)

MainScale = New("UIScale", {
    Scale = Config.Scale
}, Main)

--========================================================
-- HEADER
--========================================================

local Header = New("Frame", {
    Size = UDim2.new(1, 0, 0, 55),
    BackgroundTransparency = 1,
    ZIndex = 3
}, Main)

New("TextLabel", {
    Size = UDim2.fromOffset(150, 40),
    Position = UDim2.fromOffset(18, 7),
    BackgroundTransparency = 1,
    Text = "KAEVY HUB",
    TextColor3 = Theme.Text,
    Font = Enum.Font.GothamBold,
    TextSize = 17,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 5
}, Header)

local DragArea = New("TextButton", {
    Size = UDim2.new(1, -190, 1, 0),
    BackgroundTransparency = 1,
    Text = "",
    AutoButtonColor = false,
    ZIndex = 4
}, Header)

local Controls = New("Frame", {
    Size = UDim2.fromOffset(130, 36),
    Position = UDim2.new(1, -140, 0, 9),
    BackgroundTransparency = 1,
    ZIndex = 8
}, Header)

local function Button(parent, text, size, position)
    local button = New("TextButton", {
        Size = size,
        Position = position,
        BackgroundColor3 = Theme.Secondary,
        BackgroundTransparency = 0.1,
        BorderSizePixel = 0,
        Text = text,
        TextColor3 = Theme.Text,
        TextSize = 13,
        Font = Enum.Font.GothamMedium,
        AutoButtonColor = false,
        ZIndex = 6
    }, parent)

    Corner(button, 8)

    button.MouseEnter:Connect(function()
        Tween(button, {
            BackgroundTransparency = 0
        }, 0.12)
    end)

    button.MouseLeave:Connect(function()
        Tween(button, {
            BackgroundTransparency = 0.1
        }, 0.12)
    end)

    return button
end

local MinButton = Button(
    Controls, "—",
    UDim2.fromOffset(34, 30),
    UDim2.fromOffset(0, 0)
)

local HideButton = Button(
    Controls, "○",
    UDim2.fromOffset(34, 30),
    UDim2.fromOffset(42, 0)
)

local CloseButton = Button(
    Controls, "×",
    UDim2.fromOffset(34, 30),
    UDim2.fromOffset(84, 0)
)

--========================================================
-- DRAG SYSTEM
-- Only the dedicated header area can move the window.
--========================================================

local Dragging = false
local DragInput
local DragStart
local StartPosition

DragArea.InputBegan:Connect(function(input)
    if input.UserInputType ~= Enum.UserInputType.MouseButton1
        and input.UserInputType ~= Enum.UserInputType.Touch then
        return
    end

    Dragging = true
    DragInput = input
    DragStart = input.Position
    StartPosition = Main.Position
end)

UserInputService.InputChanged:Connect(function(input)
    if not Dragging then return end

    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input == DragInput then

        local delta = input.Position - DragStart

        Main.Position = UDim2.new(
            StartPosition.X.Scale,
            StartPosition.X.Offset + delta.X,
            StartPosition.Y.Scale,
            StartPosition.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input == DragInput
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
        Dragging = false
        DragInput = nil
    end
end)

--========================================================
-- SIDEBAR & CONTENT
--========================================================

local Sidebar = New("Frame", {
    Size = UDim2.new(0, 68, 1, -65),
    Position = UDim2.fromOffset(0, 55),
    BackgroundTransparency = 1,
    ZIndex = 3
}, Main)

local Content = New("Frame", {
    Size = UDim2.new(1, -88, 1, -75),
    Position = UDim2.fromOffset(78, 65),
    BackgroundTransparency = 1,
    ClipsDescendants = true,
    ZIndex = 3
}, Main)

local Pages = {}
local PageButtons = {}

local function CreatePage(name)
    local page = New("ScrollingFrame", {
        Name = name,
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Theme.Secondary,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(),
        Visible = false,
        ZIndex = 3
    }, Content)

    New("UIPadding", {
        PaddingBottom = UDim.new(0, 15),
        PaddingRight = UDim.new(0, 8)
    }, page)

    Pages[name] = page
    return page
end

local function CreateNav(name, icon, index)
    local button = Button(
        Sidebar,
        icon,
        UDim2.fromOffset(44, 44),
        UDim2.fromOffset(12, 12 + (index - 1) * 58)
    )

    button.TextSize = 19
    PageButtons[name] = button

    button.Activated:Connect(function()
        for pageName, page in pairs(Pages) do
            page.Visible = pageName == name
        end

        for pageName, navButton in pairs(PageButtons) do
            navButton.BackgroundColor3 =
                pageName == name and Theme.Accent or Theme.Secondary
        end

        CurrentPage = name
    end)
end

local General = CreatePage("General")
local ThemesPage = CreatePage("Themes")
local SettingsPage = CreatePage("Settings")

CreateNav("General", "⌂", 1)
CreateNav("Themes", "◐", 2)
CreateNav("Settings", "⚙", 3)

local function Section(parent, text, y)
    return New("TextLabel", {
        Size = UDim2.new(1, -10, 0, 28),
        Position = UDim2.fromOffset(5, y),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = Theme.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 4
    }, parent)
end

--========================================================
-- GENERAL PAGE
--========================================================

Section(General, "OVERVIEW", 5)

local function InfoCard(parent, title, position)
    local card = New("Frame", {
        Size = UDim2.fromOffset(220, 82),
        Position = position,
        BackgroundColor3 = Theme.Secondary,
        BackgroundTransparency = 0.25,
        BorderSizePixel = 0,
        ZIndex = 4
    }, parent)

    Corner(card, 10)

    New("TextLabel", {
        Size = UDim2.new(1, -20, 0, 24),
        Position = UDim2.fromOffset(12, 10),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = Theme.Text,
        TextTransparency = 0.25,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 5
    }, card)

    return New("TextLabel", {
        Size = UDim2.new(1, -20, 0, 30),
        Position = UDim2.fromOffset(12, 37),
        BackgroundTransparency = 1,
        Text = "--",
        TextColor3 = Theme.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 19,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 5
    }, card)
end

FPSLabel = InfoCard(
    General, "FPS",
    UDim2.fromOffset(5, 40)
)

PingLabel = InfoCard(
    General, "PING",
    UDim2.fromOffset(240, 40)
)

Section(General, "QUICK ACTIONS", 145)

FlyButton = Button(
    General, "FLY : OFF",
    UDim2.fromOffset(130, 38),
    UDim2.fromOffset(5, 185)
)

--========================================================
-- FLY SYSTEM
-- For the owner's own experience.
--========================================================

local function StopFly()
    FlyEnabled = false

    if FlyConnection then
        FlyConnection:Disconnect()
        FlyConnection = nil
    end

    if FlyVelocity then
        FlyVelocity:Destroy()
        FlyVelocity = nil
    end

    if FlyAttachment then
        FlyAttachment:Destroy()
        FlyAttachment = nil
    end

    local character = Player.Character
    local humanoid = character
        and character:FindFirstChildOfClass("Humanoid")

    if humanoid then
        humanoid.AutoRotate = PreviousAutoRotate
    end

    FlyButton.Text = "FLY : OFF"
    FlyButton.BackgroundColor3 = Theme.Secondary
end

local function StartFly()
    local character = Player.Character
    local humanoid = character
        and character:FindFirstChildOfClass("Humanoid")
    local root = character
        and character:FindFirstChild("HumanoidRootPart")

    if not humanoid or not root or humanoid.Health <= 0 then
        return
    end

    StopFly()

    FlyEnabled = true
    PreviousAutoRotate = humanoid.AutoRotate
    humanoid.AutoRotate = false

    FlyAttachment = Instance.new("Attachment")
    FlyAttachment.Name = "KaevyFlyAttachment"
    FlyAttachment.Parent = root

    FlyVelocity = Instance.new("LinearVelocity")
    FlyVelocity.Name = "KaevyFlyVelocity"
    FlyVelocity.Attachment0 = FlyAttachment
    FlyVelocity.RelativeTo = Enum.ActuatorRelativeTo.World
    FlyVelocity.MaxForce = 100000
    FlyVelocity.VectorVelocity = Vector3.zero
    FlyVelocity.Parent = root

    FlyButton.Text = "FLY : ON"
    FlyButton.BackgroundColor3 = Theme.Accent

    FlyConnection = RunService.Heartbeat:Connect(function()
        if not FlyEnabled or not root.Parent then
            StopFly()
            return
        end

        local camera = workspace.CurrentCamera
        if not camera then return end

        local move = humanoid.MoveDirection
        local look = camera.CFrame.LookVector

        local flatLook = Vector3.new(look.X, 0, look.Z)

        if flatLook.Magnitude > 0.001 then
            flatLook = flatLook.Unit
        end

        local forward = move:Dot(flatLook)
        local horizontal = Vector3.new(move.X, 0, move.Z)
        local vertical = math.clamp(forward * look.Y, -1, 1)

        local direction = Vector3.new(
            horizontal.X,
            vertical,
            horizontal.Z
        )

        if direction.Magnitude > 1 then
            direction = direction.Unit
        end

        FlyVelocity.VectorVelocity = direction * FlySpeed

        if horizontal.Magnitude > 0.05 then
            root.CFrame = CFrame.lookAt(
                root.Position,
                root.Position + horizontal
            )
        end
    end)
end

FlyButton.Activated:Connect(function()
    if FlyEnabled then
        StopFly()
    else
        StartFly()
    end
end)

Player.CharacterAdded:Connect(function()
    StopFly()
end)

--========================================================
-- THEME PAGE
--========================================================

Section(ThemesPage, "CHOOSE THEME", 5)

local ThemeNames = {"Slate", "Olive", "Purple", "Dark"}

local function ApplyTheme(name)
    if not Themes[name] then return end

    Config.Theme = name
    Theme = Themes[name]

    Tween(Main, {
        BackgroundColor3 = Theme.Background
    }, 0.2)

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
        Size = UDim2.fromScale(
            (initial - minimum) / (maximum - minimum), 1
        ),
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
            (input.Position.X - track.AbsolutePosition.X)
                / track.AbsoluteSize.X,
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

    table.insert(SliderRegistry, {
        Set = SetSliderValue,
        Default = initial
    })

    return SetSliderValue
end

local SetTransparency
local SetScale

SetTransparency = MakeSlider(
    SettingsPage,
    "UI TRANSPARENCY",
    42,
    0, 80,
    Config.Transparency,
    function(value)
        Config.Transparency = value
        Main.BackgroundTransparency = value / 100
    end
)

MakeToggle(
    SettingsPage,
    "SNAKE BORDER",
    105,
    Config.Snake,
    function(value)
        Config.Snake = value
        MainStroke.Enabled = value
    end
)

SetScale = MakeSlider(
    SettingsPage,
    "UI SCALE",
    160,
    0.8, 1.2,
    Config.Scale,
    function(value)
        Config.Scale = value
        MainScale.Scale = value
    end
)

MakeToggle(
    SettingsPage,
    "ANIMATIONS",
    225,
    Config.Animation,
    function(value)
        Config.Animation = value
    end
)

MakeToggle(
    SettingsPage,
    "BLUR EFFECT",
    270,
    Config.Blur,
    function(value)
        Config.Blur = value

        local blur = Lighting:FindFirstChild("KaevyBlur")

        if value then
            if not blur then
                blur = Instance.new("BlurEffect")
                blur.Name = "KaevyBlur"
                blur.Size = 0
                blur.Parent = Lighting
            end

            Tween(blur, {Size = 12}, 0.2)
        elseif blur then
            blur:Destroy()
        end
    end
)

local ResetButton = Button(
    SettingsPage,
    "RESET SETTINGS",
    UDim2.fromOffset(150, 36),
    UDim2.fromOffset(5, 325)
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

RunService.RenderStepped:Connect(function()
    frameCount += 1

    local now = os.clock()

    if now - lastTime >= 1 then
        local fps = math.floor(
            frameCount / (now - lastTime)
        )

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

Tween(Main, {
    BackgroundTransparency = Config.Transparency / 100
}, 0.3)

Tween(Loading, {
    BackgroundTransparency = 1
}, 0.3)

Tween(Track, {
    BackgroundTransparency = 1
}, 0.3)

Tween(Island, {
    BackgroundTransparency = 1
}, 0.3)

Tween(Runner, {
    BackgroundTransparency = 1
}, 0.3)

task.wait(0.35)
Loading:Destroy()

print("KAEVY HUB v5.0 loaded")