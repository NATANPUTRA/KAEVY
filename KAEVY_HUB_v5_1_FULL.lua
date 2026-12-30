--========================================================
-- SIDEBAR + CONTENT
--========================================================

local Sidebar = New("Frame", {
	Size = UDim2.new(0, 68, 1, -62),
	Position = UDim2.fromOffset(0, 52),
	BackgroundTransparency = 1,
	ZIndex = 3,
}, Main)

local Content = New("Frame", {
	Size = UDim2.new(1, -88, 1, -72),
	Position = UDim2.fromOffset(78, 62),
	BackgroundTransparency = 1,
	ClipsDescendants = true,
	ZIndex = 3,
}, Main)

local Pages, PageButtons = {}, {}
local CurrentPage

local function CreatePage(name)
	local p = New("ScrollingFrame", {
		Name = name,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = Theme.Secondary,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		Visible = false,
		ZIndex = 3,
	}, Content)
	New("UIPadding", { PaddingBottom = UDim.new(0, 15), PaddingRight = UDim.new(0, 8) }, p)
	Pages[name] = p
	return p
end

local function CreateNav(name, icon, index)
	local b = New("TextButton", {
		Size = UDim2.fromOffset(44, 44),
		Position = UDim2.fromOffset(12, 10 + (index - 1) * 54),
		BackgroundColor3 = Theme.Secondary,
		BackgroundTransparency = 0.1,
		BorderSizePixel = 0,
		Text = icon,
		TextColor3 = Theme.Text,
		TextSize = 18,
		Font = Enum.Font.GothamBold,
		AutoButtonColor = false,
		ZIndex = 6,
	}, Sidebar)
	Corner(b, 9)
	PageButtons[name] = b
	b.Activated:Connect(function()
		for pn, page in pairs(Pages) do page.Visible = (pn == name) end
		for pn, nb in pairs(PageButtons) do
			nb.BackgroundColor3 = (pn == name) and Theme.Accent or Theme.Secondary
		end
		CurrentPage = name
	end)
	return b
end

local PageCombat = CreatePage("Combat")
local PageVisuals = CreatePage("Visuals")
local PageSkins = CreatePage("Skins")
local PagePlayer = CreatePage("Player")
local PageClip = CreatePage("Clipfarming")
local PageMisc = CreatePage("Misc")

CreateNav("Combat", "⚔", 1)
CreateNav("Visuals", "◉", 2)
CreateNav("Skins", "◈", 3)
CreateNav("Player", "☺", 4)
CreateNav("Clipfarming", "▶", 5)
CreateNav("Misc", "⚙", 6)

--========================================================
-- WIDGETS
--========================================================

local function SectionLabel(parent, text, y)
	return New("TextLabel", {
		Size = UDim2.new(1, -10, 0, 26),
		Position = UDim2.fromOffset(5, y),
		BackgroundTransparency = 1,
		Text = text,
		TextColor3 = Theme.Accent,
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 4,
	}, parent)
end

local function Label(parent, text, y)
	return New("TextLabel", {
		Size = UDim2.new(1, -15, 0, 34),
		Position = UDim2.fromOffset(5, y),
		BackgroundTransparency = 1,
		Text = text,
		TextColor3 = Theme.Text,
		TextTransparency = 0.35,
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 5,
	}, parent)
end

local function Toggle(parent, text, y, initial, callback)
	local lbl = New("TextLabel", {
		Size = UDim2.new(1, -70, 0, 28),
		Position = UDim2.fromOffset(5, y),
		BackgroundTransparency = 1,
		Text = text,
		TextColor3 = Theme.Text,
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 5,
	}, parent)

	local b = New("TextButton", {
		Size = UDim2.fromOffset(54, 26),
		Position = UDim2.new(1, -64, 0, y - 1),
		BackgroundColor3 = initial and Theme.Accent or Theme.Secondary,
		BackgroundTransparency = 0.1,
		BorderSizePixel = 0,
		Text = initial and "ON" or "OFF",
		TextColor3 = Theme.Text,
		Font = Enum.Font.GothamBold,
		TextSize = 10,
		AutoButtonColor = false,
		ZIndex = 6,
	}, parent)
	Corner(b, 7)

	local state = initial
	b.Activated:Connect(function()
		state = not state
		b.Text = state and "ON" or "OFF"
		Tween(b, { BackgroundColor3 = state and Theme.Accent or Theme.Secondary }, 0.12)
		if callback then callback(state) end
	end)
	return b
end

local function Slider(parent, text, y, min, max, initial, dec, callback)
	local val = initial
	local lbl = New("TextLabel", {
		Size = UDim2.new(1, -70, 0, 20),
		Position = UDim2.fromOffset(5, y),
		BackgroundTransparency = 1,
		Text = text .. ": " .. tostring(initial),
		TextColor3 = Theme.Text,
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 5,
	}, parent)

	local track = New("Frame", {
		Size = UDim2.new(1, -20, 0, 7),
		Position = UDim2.fromOffset(5, y + 26),
		BackgroundColor3 = Theme.Secondary,
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
		ZIndex = 5,
	}, parent)
	Corner(track, 4)

	local fill = New("Frame", {
		Size = UDim2.fromScale(math.clamp((initial - min) / (max - min), 0, 1), 1),
		BackgroundColor3 = Theme.Accent,
		BorderSizePixel = 0,
		ZIndex = 6,
	}, track)
	Corner(fill, 4)

	local hit = New("TextButton", {
		Size = UDim2.new(1, 0, 0, 28),
		Position = UDim2.fromOffset(0, -10),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 7,
	}, track)

	local activeTouch, activeMouse = nil, false
	local function setVal(input)
		local pct = math.clamp((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
		local v = min + pct * (max - min)
		local mult = 10 ^ (dec or 0)
		v = math.floor(v * mult + 0.5) / mult
		val = v
		fill.Size = UDim2.fromScale(pct, 1)
		lbl.Text = text .. ": " .. tostring(v)
		if callback then callback(v) end
	end
	hit.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch then activeTouch = input; setVal(input)
		elseif input.UserInputType == Enum.UserInputType.MouseButton1 then activeMouse = true; setVal(input) end
	end)
	UIS.InputChanged:Connect(function(input)
		if activeTouch and input == activeTouch then setVal(input)
		elseif activeMouse and input.UserInputType == Enum.UserInputType.MouseMovement and UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then setVal(input) end
	end)
	UIS.InputEnded:Connect(function(input)
		if input == activeTouch then activeTouch = nil end
		if input.UserInputType == Enum.UserInputType.MouseButton1 then activeMouse = false end
	end)
	return function(newV)
		local pct = math.clamp((newV - min) / (max - min), 0, 1)
		val = newV
		fill.Size = UDim2.fromScale(pct, 1)
		lbl.Text = text .. ": " .. tostring(newV)
	end
end

local function Dropdown(parent, text, y, items, initial, callback)
	local lbl = New("TextLabel", {
		Size = UDim2.new(1, -15, 0, 22),
		Position = UDim2.fromOffset(5, y),
		BackgroundTransparency = 1,
		Text = text,
		TextColor3 = Theme.Text,
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 5,
	}, parent)

	local b = New("TextButton", {
		Size = UDim2.new(1, -20, 0, 28),
		Position = UDim2.fromOffset(5, y + 24),
		BackgroundColor3 = Theme.Secondary,
		BackgroundTransparency = 0.15,
		BorderSizePixel = 0,
		Text = tostring(initial) .. "  ▼",
		TextColor3 = Theme.Text,
		Font = Enum.Font.Gotham,
		TextSize = 12,
		AutoButtonColor = false,
		ZIndex = 6,
	}, parent)
	Corner(b, 7)

	local idx = 1
	for i, v in ipairs(items) do if v == initial then idx = i break end end

	local function pick()
		idx = idx % #items + 1
		b.Text = tostring(items[idx]) .. "  ▼"
		if callback then callback(items[idx]) end
	end
	b.Activated:Connect(pick)
	return b
end

local function Textbox(parent, text, y, initial, callback)
	local lbl = New("TextLabel", {
		Size = UDim2.new(1, -15, 0, 22),
		Position = UDim2.fromOffset(5, y),
		BackgroundTransparency = 1,
		Text = text,
		TextColor3 = Theme.Text,
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 5,
	}, parent)
	local box = New("TextBox", {
		Size = UDim2.new(1, -20, 0, 28),
		Position = UDim2.fromOffset(5, y + 24),
		BackgroundColor3 = Theme.Secondary,
		BackgroundTransparency = 0.15,
		BorderSizePixel = 0,
		Text = tostring(initial or ""),
		PlaceholderText = text,
		TextColor3 = Theme.Text,
		PlaceholderColor3 = Color3.fromRGB(180, 180, 180),
		Font = Enum.Font.Gotham,
		TextSize = 12,
		ClearTextOnFocus = false,
		ZIndex = 6,
	}, parent)
	Corner(box, 7)
	box.FocusLost:Connect(function()
		if callback then callback(box.Text) end
	end)
	return box
end

local function Button(parent, text, y, callback)
	local b = New("TextButton", {
		Size = UDim2.new(1, -20, 0, 32),
		Position = UDim2.fromOffset(5, y),
		BackgroundColor3 = Theme.Secondary,
		BackgroundTransparency = 0.1,
		BorderSizePixel = 0,
		Text = text,
		TextColor3 = Theme.Text,
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		AutoButtonColor = false,
		ZIndex = 6,
	}, parent)
	Corner(b, 8)
	b.MouseEnter:Connect(function() Tween(b, { BackgroundTransparency = 0 }, 0.12) end)
	b.MouseLeave:Connect(function() Tween(b, { BackgroundTransparency = 0.1 }, 0.12) end)
	b.Activated:Connect(callback)
	return b
end

--========================================================
-- FITUR (logika asli, tidak diubah)
--========================================================

local function fighterOf(plr) return FC and FC._player_to_fighter and FC._player_to_fighter[plr] end
local function fighterAlive(f) if not f then return false end local ok, v = pcall(f.IsAlive, f) return ok and v end
local function isEnemy(plr)
	if plr == LP then return false end
	if not cfg.teamCheck then return true end
	local mine, theirs = LP:GetAttribute("TeamID"), plr:GetAttribute("TeamID")
	if mine == nil or theirs == nil then return true end
	return mine ~= theirs
end

local DUMMIES = { ["Dummy"] = true, ["DPS Dummy"] = true }
local function liveEnemies()
	local list = {}
	for _, plr in ipairs(Players:GetPlayers()) do
		local c = plr.Character
		if plr ~= LP and c and isEnemy(plr) and fighterAlive(fighterOf(plr)) then
			local hum = c:FindFirstChildOfClass("Humanoid")
			if hum and hum.Health > 0 then
				table.insert(list, { model = c, hum = hum, name = plr.DisplayName, fighter = fighterOf(plr) })
			end
		end
	end
	local range = workspace:FindFirstChild("ShootingRangeEntities")
	local myRoot = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
	if range and myRoot then
		for _, m in ipairs(range:GetChildren()) do
			if DUMMIES[m.Name] then
				local hum = m:FindFirstChildOfClass("Humanoid")
				local head = m:FindFirstChild("Head")
				if hum and hum.Health > 0 and head and (head.Position - myRoot.Position).Magnitude < 250 then
					table.insert(list, { model = m, hum = hum, name = m.Name })
				end
			end
		end
	end
	return list
end

local function deflecting(t)
	local it = cfg.antiKatana and t.fighter and t.fighter.EquippedItem
	if not it or type(it.Info) ~= "table" or not it.Info.DeflectDuration then return false end
	if type(it._deflect_cooldown) == "number" and tick() < it._deflect_cooldown - (it.Info.DeflectCooldown or 0) then return true end
	local ok, fov = pcall(it.Get, it, "FOVOffset")
	return ok and fov == 5
end

local function localFighter() return FC and FC.LocalFighter end
local function iAmAlive() return fighterAlive(localFighter()) end

local function rayParams()
	local ex = { Camera }
	if LP.Character then table.insert(ex, LP.Character) end
	local vms = workspace:FindFirstChild("ViewModels")
	if vms then table.insert(ex, vms) end
	local p = RaycastParams.new()
	p.FilterType = Enum.RaycastFilterType.Exclude
	p.FilterDescendantsInstances = ex
	p.IgnoreWater = true
	return p
end

local function visible(part, model, params)
	local origin = Camera.CFrame.Position
	local hit = workspace:Raycast(origin, part.Position - origin, params)
	return hit == nil or hit.Instance:IsDescendantOf(model)
end

local fovCircle
pcall(function()
	fovCircle = Drawing.new("Circle")
	fovCircle.Thickness = 1
	fovCircle.NumSides = 64
	fovCircle.Filled = false
	fovCircle.Color = Color3.fromRGB(255, 255, 255)
	fovCircle.Transparency = 0.7
	fovCircle.Visible = false
end)

local function aimHeld()
	if cfg.aimKey == "Always" then return true end
	local btn = cfg.aimKey == "Left Mouse" and Enum.UserInputType.MouseButton1 or Enum.UserInputType.MouseButton2
	return UIS:IsMouseButtonPressed(btn)
end

local function aimPartOf(model)
	if cfg.aimPart == "Torso" then return model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso") or model:FindFirstChild("HumanoidRootPart") end
	return model:FindFirstChild("Head")
end

local function bestTarget(forceWallCheck)
	local vp = Camera.ViewportSize
	local center = Vector2.new(vp.X / 2, vp.Y / 2)
	local params = (cfg.wallCheck or forceWallCheck) and rayParams()
	local bestPart, bestDist
	for _, t in ipairs(liveEnemies()) do
		local part = aimPartOf(t.model)
		if part and not deflecting(t) then
			local pos, onScreen = Camera:WorldToViewportPoint(part.Position)
			if onScreen then
				local d = (Vector2.new(pos.X, pos.Y) - center).Magnitude
				if d <= cfg.aimFov and (not bestDist or d < bestDist) and (not params or visible(part, t.model, params)) then
					bestPart, bestDist = part, d
				end
			end
		end
	end
	return bestPart
end

local function wrapAngle(a) return (a + math.pi) % (2 * math.pi) - math.pi end

local function aimAt(pos, k)
	local dir = (pos - Camera.CFrame.Position).Unit
	local look = Camera.CFrame.LookVector
	local cur = CC.Rotation
	CC:SetRotation(Vector2.new(
		cur.X + (math.asin(math.clamp(dir.Y, -1, 1)) - math.asin(math.clamp(look.Y, -1, 1))) * k,
		cur.Y + wrapAngle(math.atan2(-dir.X, -dir.Z) - math.atan2(-look.X, -look.Z)) * k
	))
end

local function stepAim()
	if fovCircle then
		local vp = Camera.ViewportSize
		fovCircle.Visible = (cfg.aim or cfg.silent) and cfg.showFov
		fovCircle.Position = Vector2.new(vp.X / 2, vp.Y / 2)
		fovCircle.Radius = cfg.aimFov
	end
	if not cfg.aim or not CC or not aimHeld() or not iAmAlive() then return end
	local part = bestTarget()
	if not part then return end
	aimAt(part.Position, 1 / math.max(cfg.aimSmooth, 1))
end

local function hookFighter(lf)
	if not lf or S.hooked[lf] then return end
	local mt = getmetatable(lf)
	local orig = mt and mt.__index and mt.__index.Input
	if type(orig) ~= "function" then return end
	S.hooked[lf] = true
	lf.Input = function(self, action, ...)
		if action == "StartShooting" and cfg.silent and alive() then
			local ok, part = pcall(bestTarget, true)
			if ok and part then
				local cam = workspace.CurrentCamera
				local old = cam.CFrame
				cam.CFrame = CFrame.lookAt(old.Position, part.Position)
				local r = table.pack(pcall(orig, self, action, ...))
				cam.CFrame = old
				if not r[1] then error(r[2], 0) end
				return table.unpack(r, 2, r.n)
			end
		end
		return orig(self, action, ...)
	end
end

local onTargetSince
local function stepTrigger()
	if not cfg.trigger or not iAmAlive() then onTargetSince = nil return end
	local cf = Camera.CFrame
	local hit = workspace:Raycast(cf.Position, cf.LookVector * 2000, rayParams())
	local onEnemy = false
	if hit then
		for _, t in ipairs(liveEnemies()) do
			if hit.Instance:IsDescendantOf(t.model) then onEnemy = not deflecting(t) break end
		end
	end
	if not onEnemy then onTargetSince = nil return end
	onTargetSince = onTargetSince or os.clock()
	if os.clock() - onTargetSince < cfg.triggerDelay / 1000 then return end
	local lf = localFighter()
	if lf then pcall(lf.Input, lf, "StartShooting") end
end

local RECOIL_KEYS = { ShootRecoil = 0, ShootCameraDisplacementRecoil = Vector2.zero, ShootCameraDisplacementRecoilWhileAiming = Vector2.zero }
local SPREAD_KEYS = { ShootSpread = 0, QuickShotSpread = 0, ShootSpreadPerVelocityUnit = 0, ShootSpreadPerVelocityLimit = 0 }

local function applyGunMods()
	if not ItemLib or not ItemLib.Items then return end
	for _, info in pairs(ItemLib.Items) do
		if type(info) == "table" and info.Type == "Gun" then
			local orig = S.orig[info] or {}
			S.orig[info] = orig
			for keys, on in pairs({ [RECOIL_KEYS] = cfg.noRecoil, [SPREAD_KEYS] = cfg.noSpread }) do
				for k, v in pairs(keys) do
					if info[k] ~= nil or orig[k] ~= nil then
						if on then
							if orig[k]