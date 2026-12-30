-- KAEVY HUB v5.3 | Standalone LocalScript for your own Roblox experience
-- Place in: StarterPlayer > StarterPlayerScripts
-- Note: This is a clean rebuild, not a patch of the unavailable original v5.3 source.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local Lighting = game:GetService("Lighting")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")
local Camera = workspace.CurrentCamera

local old = PlayerGui:FindFirstChild("KAEVY_HUB")
if old then old:Destroy() end

local Config = {
    Theme = "Slate",
    Transparency = 0,
    Scale = 1,
    SnakeBorder = false,
    Animations = true,
    Blur = false,
}

local Themes = {
    Slate  = { Background = Color3.fromRGB(42, 51, 65), Secondary = Color3.fromRGB(105, 113, 116), Accent = Color3.fromRGB(79, 80, 58), Text = Color3.fromRGB(255,255,255) },
    Olive  = { Background = Color3.fromRGB(42, 48, 39), Secondary = Color3.fromRGB(105, 113, 91), Accent = Color3.fromRGB(79, 80, 58), Text = Color3.fromRGB(255,255,255) },
    Purple = { Background = Color3.fromRGB(47, 42, 62), Secondary = Color3.fromRGB(112, 101, 133), Accent = Color3.fromRGB(91, 75, 117), Text = Color3.fromRGB(255,255,255) },
    Dark   = { Background = Color3.fromRGB(25, 27, 31), Secondary = Color3.fromRGB(70, 74, 80), Accent = Color3.fromRGB(91, 96, 105), Text = Color3.fromRGB(255,255,255) },
}

local function tween(obj, duration, props)
    if not obj then return end
    if not Config.Animations then
        for k,v in pairs(props) do obj[k] = v end
        return
    end
    local t = TweenService:Create(obj, TweenInfo.new(duration or 0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), props)
    t:Play()
    return t
end

local function corner(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 10)
    c.Parent = obj
    return c
end

local function stroke(obj, color, thickness, transparency)
    local s = Instance.new("UIStroke")
    s.Color = color or Color3.fromRGB(255,255,255)
    s.Thickness = thickness or 1
    s.Transparency = transparency or 0.78
    s.Parent = obj
    return s
end

local function make(class, props, parent)
    local obj = Instance.new(class)
    for k,v in pairs(props or {}) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local Screen = make("ScreenGui", {
    Name = "KAEVY_HUB", ResetOnSpawn = false, IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, PlayerGui)

local Blur = Lighting:FindFirstChild("KAEVY_Blur")
if Blur then Blur:Destroy() end
Blur = make("BlurEffect", {Name="KAEVY_Blur", Size=0, Enabled=false}, Lighting)

-- Spotify-inspired Pulse Bar: curved wave marks on both sides, three-second intro.
local Loading = make("Frame", {
    Name="Loading", AnchorPoint=Vector2.new(0.5,0.5), Position=UDim2.fromScale(0.5,0.5),
    Size=UDim2.fromOffset(250,54), BackgroundTransparency=1, BorderSizePixel=0,
}, Screen)
local PulseTrack = make("Frame", {
    AnchorPoint=Vector2.new(0.5,0.5), Position=UDim2.fromScale(0.5,0.5),
    Size=UDim2.fromOffset(92,8), BackgroundColor3=Color3.fromRGB(105,113,116),
    BackgroundTransparency=0.12, BorderSizePixel=0,
}, Loading)
corner(PulseTrack, 10)
local PulseFill = make("Frame", {Size=UDim2.new(0.22,0,1,0), BackgroundColor3=Color3.new(1,1,1), BorderSizePixel=0}, PulseTrack)
corner(PulseFill, 10)
local PulseWaves = {}
for i=1,2 do
    local waveSize=22-(i-1)*3
    local leftWave=make("TextLabel", {
        BackgroundTransparency=1, AnchorPoint=Vector2.new(0.5,0.5),
        Position=UDim2.new(0,36+(i-1)*12,0.5,0), Size=UDim2.fromOffset(44,34),
        Font=Enum.Font.GothamBlack, Text=")))", TextColor3=Color3.new(1,1,1),
        TextSize=waveSize, TextTransparency=0.15+(i-1)*0.18, Rotation=180,
        TextXAlignment=Enum.TextXAlignment.Center,
    }, Loading)
    local rightWave=make("TextLabel", {
        BackgroundTransparency=1, AnchorPoint=Vector2.new(0.5,0.5),
        Position=UDim2.new(1,-36-(i-1)*12,0.5,0), Size=UDim2.fromOffset(44,34),
        Font=Enum.Font.GothamBlack, Text=")))", TextColor3=Color3.new(1,1,1),
        TextSize=waveSize, TextTransparency=0.15+(i-1)*0.18,
        TextXAlignment=Enum.TextXAlignment.Center,
    }, Loading)
    table.insert(PulseWaves,leftWave); table.insert(PulseWaves,rightWave)
end
task.spawn(function()
    local started=time(); local direction=1
    while Loading.Parent and time()-started<3 do
        local alpha=direction==1 and 0.78 or 0.18
        tween(PulseFill,0.28,{Size=UDim2.new(alpha,0,1,0),Position=UDim2.new(direction==1 and 0 or 1-alpha,0,0,0)})
        for index,wave in ipairs(PulseWaves) do
            local offset=(index%2)*0.07
            tween(wave,0.24,{TextTransparency=direction==1 and 0.12+offset or 0.48+offset,TextSize=direction==1 and 23 or 19})
        end
        direction=-direction
        task.wait(0.27)
    end
end)

local Main = make("Frame", {
    Name="Main", AnchorPoint=Vector2.new(0.5,0.5), Position=UDim2.fromScale(0.5,0.5),
    Size=UDim2.fromOffset(660,420), BackgroundColor3=Themes[Config.Theme].Background,
    BackgroundTransparency=Config.Transparency/100, BorderSizePixel=0, Visible=false,
}, Screen)
corner(Main, 18)
local MainStroke = stroke(Main, Themes[Config.Theme].Secondary, 1, 0.18)
local MainScale = make("UIScale", {Scale=Config.Scale}, Main)

local Header = make("Frame", {Name="Header", Size=UDim2.new(1,0,0,54), BackgroundTransparency=1}, Main)
local Brand = make("TextLabel", {
    BackgroundTransparency=1, Position=UDim2.fromOffset(20,0), Size=UDim2.new(1,-180,1,0),
    Font=Enum.Font.GothamBold, Text="KAEVY HUB", TextColor3=Themes[Config.Theme].Text,
    TextSize=16, TextXAlignment=Enum.TextXAlignment.Left,
}, Header)
local SubBrand = make("TextLabel", {
    BackgroundTransparency=1, Position=UDim2.fromOffset(20,29), Size=UDim2.new(1,-180,0,15),
    Font=Enum.Font.Gotham, Text="CONTROL CENTER", TextColor3=Color3.fromRGB(190,195,198),
    TextSize=9, TextXAlignment=Enum.TextXAlignment.Left,
}, Header)

local function headerButton(text, x, width)
    local b = make("TextButton", {Size=UDim2.fromOffset(width,30), Position=UDim2.new(1,x,0,12), AnchorPoint=Vector2.new(1,0),
        BackgroundColor3=Themes[Config.Theme].Secondary, Text=text, TextColor3=Color3.new(1,1,1),
        Font=Enum.Font.GothamBold, TextSize=13, AutoButtonColor=false, BorderSizePixel=0}, Header)
    corner(b,8)
    return b
end
local MinButton = headerButton("—", -104, 28)
local HideButton = headerButton("K", -62, 28)
local CloseButton = headerButton("×", -20, 28)

local Sidebar = make("Frame", {Position=UDim2.fromOffset(14,66), Size=UDim2.fromOffset(50,342), BackgroundTransparency=1}, Main)
local Content = make("Frame", {Position=UDim2.fromOffset(78,66), Size=UDim2.new(1,-92,1,-80), BackgroundTransparency=1, ClipsDescendants=true}, Main)

local Pages = {}
local PageButtons = {}
local CurrentPage = "General"
local function newPage(name)
    local p = make("ScrollingFrame", {Name=name, Size=UDim2.fromScale(1,1), BackgroundTransparency=1,
        BorderSizePixel=0, ScrollBarThickness=3, ScrollBarImageColor3=Themes[Config.Theme].Secondary,
        CanvasSize=UDim2.new(0,0,0,0), AutomaticCanvasSize=Enum.AutomaticSize.Y,
        Visible=false}, Content)
    make("UIPadding", {PaddingBottom=UDim.new(0,12), PaddingRight=UDim.new(0,8)}, p)
    make("UIListLayout", {Padding=UDim.new(0,10), SortOrder=Enum.SortOrder.LayoutOrder}, p)
    Pages[name] = p
    return p
end
local GeneralPage = newPage("General")
local ThemesPage = newPage("Themes")
local SettingsPage = newPage("Settings")

local function section(parent, title)
    return make("TextLabel", {Size=UDim2.new(1,-4,0,24), BackgroundTransparency=1,
        Font=Enum.Font.GothamBold, Text=title, TextColor3=Themes[Config.Theme].Text,
        TextSize=11, TextXAlignment=Enum.TextXAlignment.Left}, parent)
end
local function card(parent, height)
    local f = make("Frame", {Size=UDim2.new(1,-4,0,height or 84), BackgroundColor3=Themes[Config.Theme].Secondary,
        BackgroundTransparency=0.35, BorderSizePixel=0}, parent)
    corner(f,13); stroke(f,Themes[Config.Theme].Text,1,0.86)
    return f
end
local function label(parent, text, pos, size, textSize, color)
    return make("TextLabel", {BackgroundTransparency=1, Position=pos, Size=size, Font=Enum.Font.Gotham,
        Text=text, TextColor3=color or Themes[Config.Theme].Text, TextSize=textSize or 12,
        TextXAlignment=Enum.TextXAlignment.Left}, parent)
end
local function actionButton(parent, text, callback, size)
    local b = make("TextButton", {Size=size or UDim2.new(1,-20,0,36), BackgroundColor3=Themes[Config.Theme].Secondary,
        Text=text, TextColor3=Themes[Config.Theme].Text, Font=Enum.Font.GothamSemibold, TextSize=11,
        AutoButtonColor=false, BorderSizePixel=0}, parent)
    corner(b,9)
    b.MouseEnter:Connect(function() tween(b,0.12,{BackgroundColor3=Themes[Config.Theme].Accent}) end)
    b.MouseLeave:Connect(function() tween(b,0.12,{BackgroundColor3=Themes[Config.Theme].Secondary}) end)
    b.Activated:Connect(function()
        tween(b,0.08,{Size=b.Size - UDim2.fromOffset(2,2)})
        task.delay(0.09,function() if b.Parent then tween(b,0.12,{Size=size or UDim2.new(1,-20,0,36)}) end end)
        if callback then callback() end
    end)
    return b
end

-- Sidebar icon navigation
local navs = {{"General","⌂"},{"Themes","◐"},{"Settings","⚙"}}
for i,item in ipairs(navs) do
    local b = make("TextButton", {Position=UDim2.fromOffset(2,(i-1)*48), Size=UDim2.fromOffset(42,40),
        BackgroundColor3=Themes[Config.Theme].Secondary, BackgroundTransparency=0.35,
        Text=item[2], TextColor3=Themes[Config.Theme].Text, Font=Enum.Font.GothamBold,
        TextSize=18, AutoButtonColor=false, BorderSizePixel=0}, Sidebar)
    corner(b,12); stroke(b,Themes[Config.Theme].Text,1,0.94); PageButtons[item[1]]=b
    b.Activated:Connect(function()
        if CurrentPage == item[1] then return end
        Pages[CurrentPage].Visible=false
        CurrentPage=item[1]
        Pages[CurrentPage].Visible=true
        for name,btn in pairs(PageButtons) do
            tween(btn,0.15,{BackgroundColor3=(name==CurrentPage and Themes[Config.Theme].Accent or Themes[Config.Theme].Secondary)})
        end
        Pages[CurrentPage].Position=UDim2.fromOffset(8,0)
        tween(Pages[CurrentPage],0.2,{Position=UDim2.fromOffset(0,0)})
    end)
end
Pages.General.Visible=true
PageButtons.General.BackgroundColor3=Themes[Config.Theme].Accent

-- General page
section(GeneralPage,"OVERVIEW")
local Metrics = card(GeneralPage,86)
local FPSLabel = label(Metrics,"FPS  --",UDim2.fromOffset(16,15),UDim2.new(0.5,-20,0,24),16)
local PingLabel = label(Metrics,"PING  --",UDim2.new(0.5,0,0,15),UDim2.new(0.5,-12,0,24),16)
label(Metrics,"LIVE PERFORMANCE",UDim2.fromOffset(16,53),UDim2.new(1,-32,0,14),9,Color3.fromRGB(195,200,202))
section(GeneralPage,"QUICK ACTIONS")
local Quick = card(GeneralPage,112)
local FlyButton
local FlyEnabled = false
local function setButtonText(button, on, name)
    if button then button.Text = name .. (on and "  •  ON" or "  •  OFF") end
end
FlyButton = actionButton(Quick,"FLY  •  OFF",function() end,UDim2.new(1,-24,0,36))
FlyButton.Position=UDim2.fromOffset(12,12)
local RespawnButton = actionButton(Quick,"RESPAWN CHARACTER",function()
    local char=Player.Character
    local hum=char and char:FindFirstChildOfClass("Humanoid")
    if hum then hum.Health=0 end
end,UDim2.new(1,-24,0,32))
RespawnButton.Position=UDim2.fromOffset(12,60)

-- Fly uses the normal character controls; on mobile, thumbstick movement is supported.
local FlyVelocity, FlyGyro, FlyAttachment
local FlyConnection
local function stopFly()
    FlyEnabled=false
    if FlyConnection then FlyConnection:Disconnect(); FlyConnection=nil end
    if FlyVelocity then FlyVelocity:Destroy(); FlyVelocity=nil end
    if FlyGyro then FlyGyro:Destroy(); FlyGyro=nil end
    if FlyAttachment then FlyAttachment:Destroy(); FlyAttachment=nil end
    local char=Player.Character
    local hum=char and char:FindFirstChildOfClass("Humanoid")
    if hum then hum.PlatformStand=false; hum:ChangeState(Enum.HumanoidStateType.GettingUp) end
    setButtonText(FlyButton,false,"FLY")
end
local function startFly()
    local char=Player.Character
    local root=char and char:FindFirstChild("HumanoidRootPart")
    local hum=char and char:FindFirstChildOfClass("Humanoid")
    if not root or not hum then return end
    stopFly()
    FlyEnabled=true
    hum.PlatformStand=true
    FlyAttachment=Instance.new("Attachment"); FlyAttachment.Name="KAEVY_FlyAttachment"; FlyAttachment.Parent=root
    FlyVelocity=Instance.new("LinearVelocity")
    FlyVelocity.Name="KAEVY_FlyVelocity"; FlyVelocity.Attachment0=FlyAttachment
    FlyVelocity.RelativeTo=Enum.ActuatorRelativeTo.World
    FlyVelocity.MaxForce=math.huge; FlyVelocity.VectorVelocity=Vector3.zero; FlyVelocity.Parent=root
    FlyGyro=Instance.new("AlignOrientation")
    FlyGyro.Name="KAEVY_FlyOrientation"; FlyGyro.Attachment0=FlyAttachment
    FlyGyro.Mode=Enum.OrientationAlignmentMode.OneAttachment
    FlyGyro.MaxTorque=math.huge; FlyGyro.Responsiveness=18; FlyGyro.Parent=root
    setButtonText(FlyButton,true,"FLY")
    FlyConnection=RunService.RenderStepped:Connect(function()
        if not FlyEnabled or not root.Parent then stopFly(); return end
        local move=hum.MoveDirection
        local look=Camera.CFrame.LookVector
        local horizontal=Vector3.new(move.X,0,move.Z)
        local vertical=0
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then vertical=1 end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.C) then vertical=-1 end
        -- On touch devices, forward movement while looking up/down changes altitude.
        if UserInputService.TouchEnabled and horizontal.Magnitude>0.05 then
            vertical=math.clamp(look.Y*1.25,-1,1)
        end
        local speed=48
        local velocity=horizontal*speed + Vector3.new(0,vertical*speed,0)
        FlyVelocity.VectorVelocity=velocity
        local face=Vector3.new(look.X,0,look.Z)
        if face.Magnitude>0.01 then FlyGyro.CFrame=CFrame.lookAt(root.Position,root.Position+face.Unit) end
    end)
end
FlyButton.Activated:Connect(function()
    if FlyEnabled then stopFly() else startFly() end
end)
Player.CharacterAdded:Connect(function() if FlyEnabled then stopFly() end end)

-- Themes page
section(ThemesPage,"CHOOSE THEME")
for _,themeName in ipairs({"Slate","Olive","Purple","Dark"}) do
    local c=card(ThemesPage,58)
    local swatch=make("Frame",{Position=UDim2.fromOffset(14,13),Size=UDim2.fromOffset(30,30),BackgroundColor3=Themes[themeName].Background,BorderSizePixel=0},c)
    corner(swatch,8)
    label(c,themeName,UDim2.fromOffset(58,0),UDim2.new(1,-150,1,0),12)
    local select=actionButton(c,"SELECT",function() Config.Theme=themeName end,UDim2.fromOffset(82,30))
    select.Position=UDim2.new(1,-96,0,14)
end

-- Settings page helpers
section(SettingsPage,"INTERFACE")
local SettingControls={}
local function settingRow(title, description)
    local c=card(SettingsPage,64)
    label(c,title,UDim2.fromOffset(14,10),UDim2.new(1,-120,0,18),11)
    label(c,description,UDim2.fromOffset(14,32),UDim2.new(1,-120,0,16),9,Color3.fromRGB(195,200,202))
    return c
end
local function makeToggle(title, description, initial, callback)
    local row=settingRow(title,description)
    local state=initial
    local b
    b=actionButton(row,state and "ON" or "OFF",function()
        state=not state; b.Text=state and "ON" or "OFF"; callback(state)
    end,UDim2.fromOffset(70,30))
    b.Position=UDim2.new(1,-84,0,17)
    SettingControls[title]={set=function(v) state=v; b.Text=v and "ON" or "OFF"; callback(v) end, default=initial}
end
local function makeSlider(title, description, initial, min, max, callback)
    local row=card(SettingsPage,78)
    label(row,title,UDim2.fromOffset(14,8),UDim2.new(1,-130,0,18),11)
    local valueText=label(row,tostring(initial),UDim2.new(1,-75,0,8),UDim2.fromOffset(58,18),10)
    label(row,description,UDim2.fromOffset(14,29),UDim2.new(1,-28,0,14),9,Color3.fromRGB(195,200,202))
    local track=make("Frame",{Position=UDim2.fromOffset(14,55),Size=UDim2.new(1,-28,0,6),BackgroundColor3=Themes[Config.Theme].Background,BorderSizePixel=0},row)
    corner(track,5)
    local fill=make("Frame",{Size=UDim2.new((initial-min)/(max-min),0,1,0),BackgroundColor3=Themes[Config.Theme].Accent,BorderSizePixel=0},track)
    corner(fill,5)
    local knob=make("TextButton",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.new((initial-min)/(max-min),0,0.5,0),Size=UDim2.fromOffset(15,15),BackgroundColor3=Themes[Config.Theme].Text,Text="",AutoButtonColor=false,BorderSizePixel=0},track)
    corner(knob,20)
    local value=initial
    local dragging=false
    local function update(x)
        local alpha=math.clamp((x-track.AbsolutePosition.X)/track.AbsoluteSize.X,0,1)
        value=math.floor((min+(max-min)*alpha)*100+0.5)/100
        fill.Size=UDim2.new(alpha,0,1,0); knob.Position=UDim2.new(alpha,0,0.5,0)
        valueText.Text=tostring(value)..(title=="UI Transparency" and "%" or "")
        callback(value)
    end
    knob.InputBegan:Connect(function(input) if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then dragging=true; update(input.Position.X) end end)
    track.InputBegan:Connect(function(input) if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then dragging=true; update(input.Position.X) end end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch) then update(input.Position.X) end
    end)
    UserInputService.InputEnded:Connect(function(input) if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then dragging=false end end)
    SettingControls[title]={set=function(v) value=v; local a=(v-min)/(max-min); fill.Size=UDim2.new(a,0,1,0); knob.Position=UDim2.new(a,0,0.5,0); valueText.Text=tostring(v)..(title=="UI Transparency" and "%" or ""); callback(v) end, default=initial}
end

makeSlider("UI Transparency","Panel opacity",0,0,80,function(v)
    Config.Transparency=v; Main.BackgroundTransparency=v/100
end)
makeToggle("Snake Border","Animated border accent",false,function(v) Config.SnakeBorder=v end)
makeSlider("UI Scale","Interface size",1,0.8,1.2,function(v) Config.Scale=v; MainScale.Scale=v end)
makeToggle("Animations","Button and page transitions",true,function(v) Config.Animations=v end)
makeToggle("Blur Effect","Background blur while panel is open",false,function(v)
    Config.Blur=v; Blur.Enabled=v; tween(Blur,0.2,{Size=v and 12 or 0})
end)
local resetCard=card(SettingsPage,54)
local reset=actionButton(resetCard,"RESET SETTINGS",function()
    Config.Theme="Slate"
    for title,control in pairs(SettingControls) do control.set(control.default) end
    Main.BackgroundColor3=Themes.Slate.Background
    MainStroke.Color=Themes.Slate.Secondary
    for name,btn in pairs(PageButtons) do btn.BackgroundColor3=(name==CurrentPage and Themes.Slate.Accent or Themes.Slate.Secondary) end
    Blur.Enabled=false; Blur.Size=0
end,UDim2.new(1,-24,0,32))
reset.Position=UDim2.fromOffset(12,11)

-- Dynamic Bar and floating K icon
local DynamicBar=make("Frame",{Name="DynamicBar",AnchorPoint=Vector2.new(0.5,0),Position=UDim2.new(0.5,0,0,-38),Size=UDim2.fromOffset(224,30),BackgroundColor3=Themes[Config.Theme].Background,BorderSizePixel=0,Visible=false},Screen)
corner(DynamicBar,15); stroke(DynamicBar,Themes[Config.Theme].Secondary,1,0.25)
local DynamicK=label(DynamicBar,"K",UDim2.fromOffset(9,0),UDim2.fromOffset(20,30),11)
DynamicK.Font=Enum.Font.GothamBold
local DynamicFPS=label(DynamicBar,"FPS --",UDim2.fromOffset(36,0),UDim2.fromOffset(52,30),9)
local DynamicPing=label(DynamicBar,"PING --",UDim2.fromOffset(94,0),UDim2.fromOffset(60,30),9)
local RestoreButton=make("TextButton",{Position=UDim2.new(1,-31,0,4),Size=UDim2.fromOffset(24,22),BackgroundColor3=Themes[Config.Theme].Secondary,Text="+",TextColor3=Themes[Config.Theme].Text,Font=Enum.Font.GothamBold,TextSize=16,AutoButtonColor=false,BorderSizePixel=0},DynamicBar)
corner(RestoreButton,9)
local Floating=make("TextButton",{Name="FloatingK",AnchorPoint=Vector2.new(0,0),Position=UDim2.new(0,20,0.5,0),Size=UDim2.fromOffset(42,42),BackgroundColor3=Themes[Config.Theme].Background,Text="K",TextColor3=Themes[Config.Theme].Text,Font=Enum.Font.GothamBold,TextSize=17,Visible=false,AutoButtonColor=false,BorderSizePixel=0},Screen)
corner(Floating,13); stroke(Floating,Themes[Config.Theme].Secondary,1,0.2)

local function restoreMain()
    Floating.Visible=false; DynamicBar.Visible=false; Main.Visible=true
    Main.BackgroundTransparency=1
    tween(Main,0.22,{BackgroundTransparency=Config.Transparency/100})
    if Config.Blur then Blur.Enabled=true; tween(Blur,0.2,{Size=12}) end
end
RestoreButton.Activated:Connect(restoreMain)
Floating.Activated:Connect(restoreMain)
MinButton.Activated:Connect(function()
    Main.Visible=false; DynamicBar.Visible=true
    DynamicBar.Position=UDim2.new(0.5,0,0,-38)
    tween(DynamicBar,0.25,{Position=UDim2.new(0.5,0,0,8)})
end)
HideButton.Activated:Connect(function()
    Main.Visible=false; DynamicBar.Visible=false; Floating.Visible=true
    if Config.Blur then Blur.Enabled=false; Blur.Size=0 end
end)
CloseButton.Activated:Connect(function()
    stopFly(); tween(Main,0.18,{BackgroundTransparency=1})
    task.delay(0.2,function() if Screen then Screen:Destroy() end; if Blur then Blur:Destroy() end end)
end)

-- Drag only from header; buttons remain independently clickable.
local dragging=false; local dragStart; local startPos
Header.InputBegan:Connect(function(input)
    if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
        dragging=true; dragStart=input.Position; startPos=Main.Position
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch) then
        local delta=input.Position-dragStart
        Main.Position=UDim2.new(startPos.X.Scale,startPos.X.Offset+delta.X,startPos.Y.Scale,startPos.Y.Offset+delta.Y)
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then dragging=false end
end)

local function makeDraggable(button)
    local active=false; local origin; local pos
    button.InputBegan:Connect(function(input)
        if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then active=true; origin=input.Position; pos=button.Position end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if active and (input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch) then
            local d=input.Position-origin; button.Position=UDim2.new(pos.X.Scale,pos.X.Offset+d.X,pos.Y.Scale,pos.Y.Offset+d.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(input) if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then active=false end end)
end
makeDraggable(Floating)

-- Theme application across all major UI elements.
local function ApplyTheme(name)
    local t=Themes[name]; if not t then return end
    Config.Theme=name
    Main.BackgroundColor3=t.Background; MainStroke.Color=t.Secondary
    DynamicBar.BackgroundColor3=t.Background; Floating.BackgroundColor3=t.Background
    PulseTrack.BackgroundColor3=t.Secondary
    for _,wave in ipairs(PulseWaves) do wave.TextColor3=t.Text end
    for _,obj in ipairs(Screen:GetDescendants()) do
        if obj:IsA("TextLabel") or obj:IsA("TextButton") then obj.TextColor3=t.Text end
        if obj:IsA("TextButton") and obj.Parent==Sidebar then obj.BackgroundColor3=(obj==PageButtons[CurrentPage] and t.Accent or t.Secondary) end
    end
    for _,p in pairs(Pages) do p.ScrollBarImageColor3=t.Secondary end
    for _,obj in ipairs({MinButton,HideButton,CloseButton,RestoreButton}) do obj.BackgroundColor3=t.Secondary end
end
for _,child in ipairs(ThemesPage:GetChildren()) do
    if child:IsA("Frame") then
        local btn=child:FindFirstChildOfClass("TextButton")
        if btn then
            local name=child:FindFirstChildOfClass("TextLabel")
            local themeName=name and name.Text
            btn.Activated:Connect(function() if Themes[themeName] then ApplyTheme(themeName) end end)
        end
    end
end

-- Performance monitor
local frames=0; local last=time(); local fps=0
local perfConnection=RunService.RenderStepped:Connect(function()
    frames+=1
    local now=time()
    if now-last>=1 then
        fps=math.floor(frames/(now-last)); frames=0; last=now
        local ping="--"
        pcall(function()
            local item=Stats.Network.ServerStatsItem["Data Ping"]
            ping=math.floor(item:GetValue())
        end)
        FPSLabel.Text="FPS  "..fps
        PingLabel.Text="PING  "..tostring(ping).." ms"
        DynamicFPS.Text="FPS "..fps
        DynamicPing.Text="PING "..tostring(ping)
    end
end)

-- Optional subtle moving border accent (kept lightweight).
local SnakeDot=make("Frame",{Size=UDim2.fromOffset(7,7),BackgroundColor3=Themes[Config.Theme].Accent,BorderSizePixel=0,Visible=false,ZIndex=10},Main)
corner(SnakeDot,10)
local snakeConnection=RunService.RenderStepped:Connect(function()
    SnakeDot.Visible=Config.SnakeBorder and Main.Visible
    if not SnakeDot.Visible then return end
    local w,h=Main.AbsoluteSize.X,Main.AbsoluteSize.Y
    local t=time()%4
    local perimeter=2*(w+h)
    local d=(t/4)*perimeter
    local x,y
    if d<w then x=d; y=0 elseif d<w+h then x=w; y=d-w elseif d<2*w+h then x=w-(d-w-h); y=h else x=0; y=h-(d-2*w-h) end
    SnakeDot.Position=UDim2.fromOffset(x-3,y-3)
end)

-- Finish loading, then reveal the main panel.
task.delay(3,function()
    if not Screen.Parent then return end
    for _,obj in ipairs(Loading:GetDescendants()) do
        if obj:IsA("Frame") then tween(obj,0.18,{BackgroundTransparency=1}) end
        if obj:IsA("TextLabel") then tween(obj,0.18,{TextTransparency=1}) end
    end
    task.wait(0.2)
    Loading:Destroy()
    Main.Visible=true
    Main.BackgroundTransparency=1
    tween(Main,0.25,{BackgroundTransparency=Config.Transparency/100})
end)

Screen.Destroying:Connect(function()
    stopFly()
    if perfConnection then perfConnection:Disconnect() end
    if snakeConnection then snakeConnection:Disconnect() end
    if Blur then Blur:Destroy() end
end)

print("KAEVY HUB v5.3 loaded")
