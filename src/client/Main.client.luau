-- Main.client.luau — Cafeteria Defense client: polished game UI + placement preview
-- Dark glass panels, rounded outlined gradients, ViewportFrame tower icons (zero emoji), tween animations.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameData = require(Shared:WaitForChild("GameData"))
local ModelBuilder = require(Shared:WaitForChild("ModelBuilder"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

-- State shared across sections (declared first so closures don't capture a global nil)
local currentMaxWave = 15
local currentSpeed = 1
local inMatch = false
local settings = { Music = true, Sfx = true, DamageNumbers = true }

-- ===== Design tokens =====
local PANEL = Color3.fromRGB(28, 26, 34)
local PANEL_LIGHT = Color3.fromRGB(44, 41, 54)
local CREAM = Color3.fromRGB(250, 243, 228)
local MUTED = Color3.fromRGB(178, 172, 190)
local APPLE_RED = Color3.fromRGB(235, 64, 64)
local GOLD = Color3.fromRGB(255, 196, 64)
local TEAL = Color3.fromRGB(62, 190, 180)
local GREEN = Color3.fromRGB(110, 230, 120)

local gui = Instance.new("ScreenGui")
gui.Name = "CafeteriaDefenseUI"
gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local function corner(parent: Instance, radius: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
	return c
end

local function stroke(parent: Instance, color: Color3, thickness: number, transparency: number?)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness
	s.Transparency = transparency or 0
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

local function gradient(parent: Instance, top: Color3, bottom: Color3)
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new(top, bottom)
	g.Rotation = 90
	g.Parent = parent
	return g
end

local function label(parent: Instance, text: string, size: UDim2, pos: UDim2, textSize: number, color: Color3, font: Enum.Font?, align: Enum.TextXAlignment?)
	local l = Instance.new("TextLabel")
	l.Size = size
	l.Position = pos
	l.BackgroundTransparency = 1
	l.Text = text
	l.TextColor3 = color
	l.TextSize = textSize
	l.Font = font or Enum.Font.GothamBold
	l.TextXAlignment = align or Enum.TextXAlignment.Center
	l.TextYAlignment = Enum.TextYAlignment.Center
	l.Parent = parent
	return l
end

local function panel(parent: Instance, size: UDim2, pos: UDim2, anchor: Vector2?): Frame
	local f = Instance.new("Frame")
	f.Size = size
	f.Position = pos
	f.AnchorPoint = anchor or Vector2.zero
	f.BackgroundColor3 = PANEL
	f.BackgroundTransparency = 0.12
	f.BorderSizePixel = 0
	f.Parent = parent
	corner(f, 16)
	stroke(f, Color3.fromRGB(255, 255, 255), 2, 0.78)
	gradient(f, PANEL_LIGHT, PANEL)
	return f
end

local function tween(obj: Instance, time: number, props: { [string]: any }, style: Enum.EasingStyle?, dir: Enum.EasingDirection?)
	local t = TweenService:Create(obj, TweenInfo.new(time, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
	t:Play()
	return t
end

local function addButtonFeel(button: GuiButton)
	local scale = Instance.new("UIScale")
	scale.Parent = button
	button.MouseEnter:Connect(function()
		tween(scale, 0.15, { Scale = 1.06 })
	end)
	button.MouseLeave:Connect(function()
		tween(scale, 0.15, { Scale = 1 })
	end)
	button.MouseButton1Down:Connect(function()
		tween(scale, 0.08, { Scale = 0.94 })
	end)
	button.MouseButton1Up:Connect(function()
		tween(scale, 0.12, { Scale = 1.03 })
	end)
	return scale
end

-- Hand-drawn fork icon (assembled from Frames, no emoji)
local function forkIcon(parent: Instance, size: number, color: Color3)
	local holder = Instance.new("Frame")
	holder.Size = UDim2.fromOffset(size, size)
	holder.BackgroundTransparency = 1
	holder.Parent = parent
	local u = size / 10
	for i = 0, 3 do
		local tine = Instance.new("Frame")
		tine.Size = UDim2.fromOffset(u * 1.1, u * 3.6)
		tine.Position = UDim2.fromOffset(u * (1.2 + i * 2.1), 0)
		tine.BackgroundColor3 = color
		tine.BorderSizePixel = 0
		tine.Parent = holder
		corner(tine, 2)
	end
	local neck = Instance.new("Frame")
	neck.Size = UDim2.fromOffset(u * 7.6, u * 1.4)
	neck.Position = UDim2.fromOffset(u * 1.2, u * 3.4)
	neck.BackgroundColor3 = color
	neck.BorderSizePixel = 0
	neck.Parent = holder
	corner(neck, 2)
	local handle = Instance.new("Frame")
	handle.Size = UDim2.fromOffset(u * 1.8, u * 5.2)
	handle.Position = UDim2.fromOffset(u * 4.1, u * 4.6)
	handle.BackgroundColor3 = color
	handle.BorderSizePixel = 0
	handle.Parent = holder
	corner(handle, 3)
	return holder
end

local function heartIcon(parent: Instance, size: number, color: Color3)
	local holder = Instance.new("Frame")
	holder.Size = UDim2.fromOffset(size, size)
	holder.BackgroundTransparency = 1
	holder.Parent = parent
	for _, x in { 0.08, 0.48 } do
		local lobe = Instance.new("Frame")
		lobe.Size = UDim2.fromScale(0.46, 0.46)
		lobe.Position = UDim2.fromScale(x, 0.08)
		lobe.BackgroundColor3 = color
		lobe.BorderSizePixel = 0
		lobe.Parent = holder
		corner(lobe, 100)
	end
	local tip = Instance.new("Frame")
	tip.Size = UDim2.fromScale(0.62, 0.62)
	tip.Position = UDim2.fromScale(0.19, 0.3)
	tip.Rotation = 45
	tip.BackgroundColor3 = color
	tip.BorderSizePixel = 0
	tip.Parent = holder
	corner(tip, 4)
	return holder
end

-- ===== Top HUD =====
local hud = panel(gui, UDim2.fromOffset(430, 58), UDim2.new(0.5, 0, 0, 14), Vector2.new(0.5, 0))
local cashIconHolder = Instance.new("Frame")
cashIconHolder.Size = UDim2.fromOffset(30, 30)
cashIconHolder.Position = UDim2.fromOffset(16, 14)
cashIconHolder.BackgroundTransparency = 1
cashIconHolder.Parent = hud
forkIcon(cashIconHolder, 30, GOLD)
local cashLabel = label(hud, "260", UDim2.fromOffset(90, 40), UDim2.fromOffset(50, 9), 26, GOLD, Enum.Font.GothamBlack, Enum.TextXAlignment.Left)
local heartHolder = Instance.new("Frame")
heartHolder.Size = UDim2.fromOffset(28, 28)
heartHolder.Position = UDim2.fromOffset(150, 15)
heartHolder.BackgroundTransparency = 1
heartHolder.Parent = hud
heartIcon(heartHolder, 28, APPLE_RED)
local livesLabel = label(hud, "20", UDim2.fromOffset(60, 40), UDim2.fromOffset(184, 9), 26, CREAM, Enum.Font.GothamBlack, Enum.TextXAlignment.Left)
local waveLabel = label(hud, "Get Ready", UDim2.fromOffset(170, 40), UDim2.fromOffset(248, 9), 22, TEAL, Enum.Font.GothamBlack)
local hudScale = Instance.new("UIScale")
hudScale.Parent = hud

-- ===== Tower hotbar =====
local hotbar = panel(gui, UDim2.fromOffset(6 * 108 + 30, 138), UDim2.new(0.5, 0, 1, -16), Vector2.new(0.5, 1))
local cards = {}
local selectedTowerType = nil

local function towerViewport(parent: Instance, towerId: string)
	local vp = Instance.new("ViewportFrame")
	vp.Size = UDim2.fromOffset(86, 72)
	vp.Position = UDim2.fromOffset(7, 4)
	vp.BackgroundTransparency = 1
	vp.Parent = parent
	local world = Instance.new("WorldModel")
	world.Parent = vp
	local model = ModelBuilder.BuildTower(towerId, 3)
	model:PivotTo(CFrame.new(0, -2.6, 0) * CFrame.Angles(0, math.rad(28), 0))
	model.Parent = world
	local cam = Instance.new("Camera")
	cam.FieldOfView = 38
	cam.CFrame = CFrame.lookAt(Vector3.new(0, 3.4, 15.5), Vector3.new(0, 1.2, 0))
	cam.Parent = vp
	vp.CurrentCamera = cam
	return vp
end

local selectTowerType -- forward declaration (used by card click closures)
for i, towerId in GameData.TowerOrder do
	local def = GameData.Towers[towerId]
	local card = Instance.new("TextButton")
	card.Name = towerId
	card.Size = UDim2.fromOffset(100, 122)
	card.Position = UDim2.fromOffset(12 + (i - 1) * 108, 8)
	card.BackgroundColor3 = PANEL_LIGHT
	card.BorderSizePixel = 0
	card.Text = ""
	card.AutoButtonColor = false
	card.Parent = hotbar
	corner(card, 12)
	local cardStroke = stroke(card, def.Color, 2.5, 0.35)
	gradient(card, Color3.fromRGB(58, 54, 72), Color3.fromRGB(34, 32, 44))
	towerViewport(card, towerId)
	label(card, def.Name, UDim2.fromOffset(96, 20), UDim2.fromOffset(2, 76), 13, CREAM, Enum.Font.GothamBlack)
	local costRow = Instance.new("Frame")
	costRow.Size = UDim2.fromOffset(70, 20)
	costRow.Position = UDim2.fromOffset(15, 97)
	costRow.BackgroundTransparency = 1
	costRow.Parent = card
	forkIcon(costRow, 17, GOLD).Position = UDim2.fromOffset(2, 1)
	label(costRow, tostring(def.Levels[1].Cost), UDim2.fromOffset(48, 20), UDim2.fromOffset(22, 0), 16, GOLD, Enum.Font.GothamBlack, Enum.TextXAlignment.Left)
	-- Role badge
	local badge = Instance.new("Frame")
	badge.Size = UDim2.fromOffset(44, 18)
	badge.Position = UDim2.fromOffset(4, 4)
	badge.BackgroundColor3 = def.Color
	badge.BorderSizePixel = 0
	badge.Parent = card
	corner(badge, 9)
	label(badge, def.Role, UDim2.fromScale(1, 1), UDim2.zero, 11, Color3.fromRGB(24, 22, 30), Enum.Font.GothamBlack)
	addButtonFeel(card)
	cards[towerId] = { Button = card, Stroke = cardStroke }
	card.MouseButton1Click:Connect(function()
		selectTowerType(selectedTowerType == towerId and nil or towerId)
	end)
end

-- ===== Bottom-right controls: start wave / speed =====
local waveButton = Instance.new("TextButton")
waveButton.Size = UDim2.fromOffset(190, 64)
waveButton.Position = UDim2.new(1, -206, 1, -170)
waveButton.BackgroundColor3 = APPLE_RED
waveButton.BorderSizePixel = 0
waveButton.Text = ""
waveButton.AutoButtonColor = false
waveButton.Parent = gui
corner(waveButton, 16)
stroke(waveButton, Color3.fromRGB(255, 255, 255), 2, 0.6)
gradient(waveButton, Color3.fromRGB(255, 96, 84), Color3.fromRGB(205, 44, 44))
local waveButtonLabel = label(waveButton, "Start Wave 1", UDim2.fromScale(1, 1), UDim2.zero, 24, Color3.fromRGB(255, 248, 235), Enum.Font.GothamBlack)
addButtonFeel(waveButton)

local speedButton = Instance.new("TextButton")
speedButton.Size = UDim2.fromOffset(86, 52)
speedButton.Position = UDim2.new(1, -102, 1, -98)
speedButton.BackgroundColor3 = PANEL_LIGHT
speedButton.BorderSizePixel = 0
speedButton.Text = ""
speedButton.AutoButtonColor = false
speedButton.Parent = gui
corner(speedButton, 14)
stroke(speedButton, TEAL, 2, 0.4)
gradient(speedButton, Color3.fromRGB(58, 54, 72), PANEL)
local speedLabel = label(speedButton, "1x Speed", UDim2.fromScale(1, 1), UDim2.zero, 18, TEAL, Enum.Font.GothamBlack)
addButtonFeel(speedButton)

local modeButton = Instance.new("TextButton")
modeButton.Size = UDim2.fromOffset(190, 46)
modeButton.Position = UDim2.new(1, -206, 1, -98)
modeButton.BackgroundColor3 = PANEL_LIGHT
modeButton.BorderSizePixel = 0
modeButton.Text = ""
modeButton.AutoButtonColor = false
modeButton.Parent = gui
corner(modeButton, 14)
stroke(modeButton, GOLD, 2, 0.45)
gradient(modeButton, Color3.fromRGB(58, 54, 72), PANEL)
local modeLabel = label(modeButton, "Quick · 15 Waves", UDim2.fromScale(1, 1), UDim2.zero, 17, GOLD, Enum.Font.GothamBlack)
addButtonFeel(modeButton)

-- ===== Tutorial hint =====
local hint = panel(gui, UDim2.fromOffset(520, 52), UDim2.new(0.5, 0, 0, 86), Vector2.new(0.5, 0))
local hintLabel = label(hint, "Tap a tower card, then tap the floor to place it. Defend the Fork Vault from the Principal!",
	UDim2.fromScale(0.96, 1), UDim2.fromScale(0.02, 0), 17, CREAM, Enum.Font.GothamBold)
hintLabel.TextWrapped = true
task.delay(14, function()
	if not inMatch then
		return
	end
	tween(hint, 0.6, { BackgroundTransparency = 1 })
	tween(hintLabel, 0.6, { TextTransparency = 1 })
	task.delay(0.7, function()
		hint:Destroy()
	end)
end)

-- ===== Banner (wave / boss / victory) =====
local banner = label(gui, "", UDim2.fromOffset(800, 90), UDim2.new(0.5, 0, 0.3, 0), 54, CREAM, Enum.Font.GothamBlack)
banner.AnchorPoint = Vector2.new(0.5, 0.5)
banner.TextTransparency = 1
local bannerStroke = Instance.new("UIStroke")
bannerStroke.Color = Color3.fromRGB(24, 22, 30)
bannerStroke.Thickness = 3
bannerStroke.Transparency = 1
bannerStroke.Parent = banner
local bannerScale = Instance.new("UIScale")
bannerScale.Parent = banner

local function showBanner(text: string, color: Color3)
	banner.Text = text
	banner.TextColor3 = color
	bannerScale.Scale = 0.6
	banner.TextTransparency = 0
	bannerStroke.Transparency = 0
	tween(bannerScale, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
	task.delay(1.9, function()
		tween(banner, 0.5, { TextTransparency = 1 })
		tween(bannerStroke, 0.5, { Transparency = 1 })
	end)
end

-- ===== Placed-tower panel (upgrade / sell / targeting) =====
local towerPanel = panel(gui, UDim2.fromOffset(250, 300), UDim2.new(1, 20, 0.5, 0), Vector2.new(0, 0.5))
towerPanel.Visible = false
local tpTitle = label(towerPanel, "", UDim2.fromOffset(230, 34), UDim2.fromOffset(10, 10), 20, CREAM, Enum.Font.GothamBlack)
local tpLevel = label(towerPanel, "", UDim2.fromOffset(230, 24), UDim2.fromOffset(10, 46), 15, GOLD, Enum.Font.GothamBold)
local tpStats = label(towerPanel, "", UDim2.fromOffset(226, 92), UDim2.fromOffset(12, 74), 15, MUTED, Enum.Font.GothamMedium)
tpStats.TextWrapped = true
tpStats.TextYAlignment = Enum.TextYAlignment.Top

local function actionButton(parent, text, y, bg, fg)
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromOffset(222, 46)
	b.Position = UDim2.fromOffset(14, y)
	b.BackgroundColor3 = bg
	b.BorderSizePixel = 0
	b.Text = ""
	b.AutoButtonColor = false
	b.Parent = parent
	corner(b, 12)
	stroke(b, Color3.fromRGB(255, 255, 255), 1.5, 0.7)
	local l = label(b, text, UDim2.fromScale(1, 1), UDim2.zero, 17, fg, Enum.Font.GothamBlack)
	addButtonFeel(b)
	return b, l
end

local upgradeBtn, upgradeLabel = actionButton(towerPanel, "Upgrade", 172, GREEN, Color3.fromRGB(24, 40, 26))
local targetBtn, targetLabel = actionButton(towerPanel, "Targeting: First", 226, PANEL_LIGHT, TEAL)
-- Sell mini-button
local sellBtn = Instance.new("TextButton")
sellBtn.Size = UDim2.fromOffset(222, 36)
sellBtn.Position = UDim2.fromOffset(14, 282 - 24)
sellBtn.BackgroundTransparency = 1
sellBtn.Text = ""
sellBtn.AutoButtonColor = false
sellBtn.Parent = towerPanel
local sellLabel = label(sellBtn, "Sell", UDim2.fromScale(1, 1), UDim2.zero, 15, APPLE_RED, Enum.Font.GothamBold)

local selectedTowerId = nil
local selectedTowerModel = nil
local targetModes = { "First", "Strong", "Last" }
local targetModeNames = { First = "Targeting: First", Strong = "Targeting: Strongest", Last = "Targeting: Last" }
local currentTargetMode = "First"

local function refreshTowerPanel()
	if not selectedTowerModel or not selectedTowerModel.Parent then
		towerPanel.Visible = false
		selectedTowerId = nil
		return
	end
	local towerType = selectedTowerModel:GetAttribute("TowerType")
	local level = selectedTowerModel:GetAttribute("Level")
	local def = GameData.Towers[towerType]
	local stats = def.Levels[level]
	tpTitle.Text = def.Name
	tpLevel.Text = "Lv." .. level .. (level >= 3 and " (MAX)" or "")
	local lines = { def.Desc }
	if stats.Damage then
		table.insert(lines, ("Damage %d · Range %d"):format(stats.Damage, stats.Range))
	end
	if stats.Income then
		table.insert(lines, ("Generates %d forks per wave"):format(stats.Income))
	end
	if stats.FireRateBuff then
		table.insert(lines, ("Fire rate +%d%% · Damage +%d%%"):format(stats.FireRateBuff * 100, stats.DamageBuff * 100))
	end
	tpStats.Text = table.concat(lines, "\n")
	if level >= 3 then
		upgradeLabel.Text = "Max Level"
	else
		upgradeLabel.Text = ("Upgrade Lv.%d · %d forks"):format(level + 1, def.Levels[level + 1].Cost)
	end
	targetLabel.Text = targetModeNames[currentTargetMode]
	local invested = 0
	for l = 1, level do
		invested += def.Levels[l].Cost
	end
	sellLabel.Text = ("Sell (refund %d forks)"):format(math.floor(invested * GameData.SellRefund))
end

local function openTowerPanel(model: Model)
	selectedTowerModel = model
	selectedTowerId = model:GetAttribute("TowerId")
	currentTargetMode = "First"
	refreshTowerPanel()
	towerPanel.Visible = true
	towerPanel.Position = UDim2.new(1, 20, 0.5, 0)
	tween(towerPanel, 0.3, { Position = UDim2.new(1, -266, 0.5, 0) }, Enum.EasingStyle.Back)
end

local function closeTowerPanel()
	tween(towerPanel, 0.22, { Position = UDim2.new(1, 20, 0.5, 0) })
	task.delay(0.24, function()
		if towerPanel.Position.X.Offset > 0 then
			towerPanel.Visible = false
		end
	end)
	selectedTowerId = nil
	selectedTowerModel = nil
end

upgradeBtn.MouseButton1Click:Connect(function()
	if selectedTowerId then
		Remotes.UpgradeTower:FireServer(selectedTowerId)
		task.delay(0.15, refreshTowerPanel)
	end
end)
sellBtn.MouseButton1Click:Connect(function()
	if selectedTowerId then
		Remotes.SellTower:FireServer(selectedTowerId)
		closeTowerPanel()
	end
end)
targetBtn.MouseButton1Click:Connect(function()
	local idx = table.find(targetModes, currentTargetMode) or 1
	currentTargetMode = targetModes[idx % #targetModes + 1]
	if selectedTowerId then
		Remotes.SetTargetMode:FireServer(selectedTowerId, currentTargetMode)
	end
	refreshTowerPanel()
end)

-- ===== Results screen =====
local endPanel = panel(gui, UDim2.fromOffset(460, 408), UDim2.new(0.5, 0, 0.5, 0), Vector2.new(0.5, 0.5))
endPanel.Visible = false
local endTitle = label(endPanel, "", UDim2.fromOffset(420, 70), UDim2.fromOffset(20, 28), 44, GOLD, Enum.Font.GothamBlack)
local endBody = label(endPanel, "", UDim2.fromOffset(400, 110), UDim2.fromOffset(30, 108), 19, CREAM, Enum.Font.GothamBold)
endBody.TextWrapped = true
local restartBtn, _ = actionButton(endPanel, "Play Again", 240, APPLE_RED, Color3.fromRGB(255, 248, 235))
restartBtn.Size = UDim2.fromOffset(280, 56)
restartBtn.Position = UDim2.fromOffset(90, 240)
restartBtn.MouseButton1Click:Connect(function()
	Remotes.RestartGame:FireServer()
	endPanel.Visible = false
end)

-- ===== Placement preview (ghost + range ring) =====
local ghost = nil
local ghostRing = nil
local ghostValid = false
local ghostGrid = Vector2.zero

local function clearGhost()
	if ghost then
		ghost:Destroy()
		ghost = nil
	end
	if ghostRing then
		ghostRing:Destroy()
		ghostRing = nil
	end
end

selectTowerType = function(towerId: string?)
	selectedTowerType = towerId
	clearGhost()
	for id, card in cards do
		local active = id == towerId
		card.Stroke.Thickness = active and 4 or 2.5
		card.Stroke.Transparency = active and 0 or 0.35
		card.Stroke.Color = active and GOLD or GameData.Towers[id].Color
	end
	if towerId then
		closeTowerPanel()
		ghost = ModelBuilder.BuildTower(towerId, 1)
		for _, d in ghost:GetDescendants() do
			if d:IsA("BasePart") then
				d.Transparency = math.max(d.Transparency, 0.45)
				d.CastShadow = false
			end
		end
		ghost.Parent = workspace
		local range = GameData.Towers[towerId].Levels[1].Range
		if range then
			ghostRing = Instance.new("Part")
			ghostRing.Shape = Enum.PartType.Cylinder
			ghostRing.Size = Vector3.new(0.3, range * 2, range * 2)
			ghostRing.Material = Enum.Material.Neon
			ghostRing.Transparency = 0.85
			ghostRing.Anchored = true
			ghostRing.CanCollide = false
			ghostRing.CanTouch = false
			ghostRing.CanQuery = false
			ghostRing.CastShadow = false
			ghostRing.Parent = workspace
		end
	end
end

local mouse = player:GetMouse()
RunService.RenderStepped:Connect(function()
	if not ghost or not selectedTowerType then
		return
	end
	local hit = mouse.Hit
	if not hit then
		return
	end
	local gx, gz = GameData.SnapToGrid(hit.Position)
	ghostGrid = Vector2.new(gx, gz)
	local canPlace, groundY = GameData.CanPlace(selectedTowerType, gx, gz)
	ghostValid = canPlace
	ghost:PivotTo(CFrame.new(gx, groundY, gz))
	local tint = canPlace and GREEN or APPLE_RED
	for _, d in ghost:GetDescendants() do
		if d:IsA("BasePart") and d.Name ~= "Muzzle" then
			d.Color = d.Color:Lerp(tint, 0.35)
		end
	end
	if ghostRing then
		ghostRing.CFrame = CFrame.new(gx, groundY + 0.4, gz) * CFrame.Angles(0, 0, math.rad(90))
		ghostRing.Color = tint
	end
end)

UserInputService.InputBegan:Connect(function(input, processed)
	if processed or not inMatch then
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		if selectedTowerType and ghost then
			if ghostValid then
				Remotes.PlaceTower:FireServer(selectedTowerType, ghostGrid.X, ghostGrid.Y)
				if not UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
					selectTowerType(nil)
				end
			else
				-- Rejection shake
				local card = cards[selectedTowerType].Button
				local orig = card.Position
				tween(card, 0.05, { Position = orig + UDim2.fromOffset(5, 0) })
				task.delay(0.06, function()
					tween(card, 0.05, { Position = orig - UDim2.fromOffset(5, 0) })
				end)
				task.delay(0.12, function()
					tween(card, 0.05, { Position = orig })
				end)
			end
		else
			-- Select a placed tower
			local target = mouse.Target
			local model = target and target:FindFirstAncestorOfClass("Model")
			if model and model:GetAttribute("TowerId") then
				openTowerPanel(model)
			elseif target then
				closeTowerPanel()
			end
		end
	elseif input.KeyCode == Enum.KeyCode.Escape then
		selectTowerType(nil)
		closeTowerPanel()
	elseif input.KeyCode.Value >= Enum.KeyCode.One.Value and input.KeyCode.Value <= Enum.KeyCode.Six.Value then
		local idx = input.KeyCode.Value - Enum.KeyCode.One.Value + 1
		local towerId = GameData.TowerOrder[idx]
		selectTowerType(selectedTowerType == towerId and nil or towerId)
	elseif input.KeyCode == Enum.KeyCode.Space then
		Remotes.StartWave:FireServer(currentMaxWave)
	end
end)

-- ===== Control buttons =====
waveButton.MouseButton1Click:Connect(function()
	Remotes.StartWave:FireServer(currentMaxWave)
end)
speedButton.MouseButton1Click:Connect(function()
	currentSpeed = currentSpeed == 1 and 2 or 1
	Remotes.SetSpeed:FireServer(currentSpeed)
end)
modeButton.MouseButton1Click:Connect(function()
	currentMaxWave = currentMaxWave == 15 and 20 or 15
	modeLabel.Text = currentMaxWave == 15 and "Quick · 15 Waves" or "Full · 20 Waves"
end)

-- ===== State sync =====
local lastCash = GameData.StartCash
Remotes.GameState.OnClientEvent:Connect(function(s)
	local cash = s.Cash[player.UserId] or 0
	if cash ~= lastCash then
		lastCash = cash
		cashLabel.Text = tostring(cash)
		hudScale.Scale = 1.07
		tween(hudScale, 0.22, { Scale = 1 }, Enum.EasingStyle.Back)
	end
	livesLabel.Text = tostring(s.Lives)
	currentSpeed = s.Speed
	speedLabel.Text = s.Speed .. "x Speed"
	if s.Phase == "Lobby" then
		waveLabel.Text = s.Wave == 0 and "Get Ready" or ("Wave %d/%d cleared"):format(s.Wave, s.MaxWave)
		waveButtonLabel.Text = "Start Wave " .. (s.Wave + 1)
		waveButton.Visible = true
	elseif s.Phase == "Wave" then
		waveLabel.Text = ("Wave %d/%d · %d left"):format(s.Wave, s.MaxWave, s.EnemiesLeft)
		waveButton.Visible = false
	elseif s.Phase == "Victory" then
		waveLabel.Text = "Victory!"
		waveButton.Visible = false
	elseif s.Phase == "Defeat" then
		waveLabel.Text = "Vault Breached"
		waveButton.Visible = false
	end
	for towerId, card in cards do
		local cost = GameData.Towers[towerId].Levels[1].Cost
		card.Button.BackgroundTransparency = cash >= cost and 0 or 0.45
	end
	refreshTowerPanel()
end)

-- ===== Effects (client particles / damage numbers / banners) =====
local function burst(pos: Vector3, color: Color3, count: number, speed: number, size: number, gravity: number?)
	local anchor = Instance.new("Part")
	anchor.Size = Vector3.new(0.3, 0.3, 0.3)
	anchor.CFrame = CFrame.new(pos)
	anchor.Transparency = 1
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanTouch = false
	anchor.CanQuery = false
	anchor.CastShadow = false
	anchor.Parent = workspace
	local emitter = Instance.new("ParticleEmitter")
	emitter.Color = ColorSequence.new(color)
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, size),
		NumberSequenceKeypoint.new(1, 0),
	})
	emitter.Transparency = NumberSequence.new(0.1, 1)
	emitter.Lifetime = NumberRange.new(0.35, 0.7)
	emitter.Speed = NumberRange.new(speed * 0.5, speed)
	emitter.SpreadAngle = Vector2.new(180, 180)
	emitter.Acceleration = Vector3.new(0, gravity or -22, 0)
	emitter.LightEmission = 0.7
	emitter.Parent = anchor
	emitter:Emit(count)
	task.delay(1.2, function()
		anchor:Destroy()
	end)
end

local damagePool = {}
local function damageNumber(pos: Vector3, amount: number, crit: boolean)
	if not settings.DamageNumbers then
		return
	end
	local guiObj = table.remove(damagePool)
	if not guiObj then
		local anchor = Instance.new("Part")
		anchor.Size = Vector3.new(0.2, 0.2, 0.2)
		anchor.Transparency = 1
		anchor.Anchored = true
		anchor.CanCollide = false
		anchor.CanTouch = false
		anchor.CanQuery = false
		anchor.CastShadow = false
		local bb = Instance.new("BillboardGui")
		bb.Size = UDim2.fromOffset(70, 34)
		bb.AlwaysOnTop = true
		bb.Parent = anchor
		local l = Instance.new("TextLabel")
		l.Size = UDim2.fromScale(1, 1)
		l.BackgroundTransparency = 1
		l.Font = Enum.Font.GothamBlack
		l.Parent = bb
		local st = Instance.new("UIStroke")
		st.Color = Color3.fromRGB(24, 22, 30)
		st.Thickness = 2
		st.Parent = l
		guiObj = { Anchor = anchor, Label = l }
	end
	guiObj.Anchor.CFrame = CFrame.new(pos + Vector3.new((math.random() - 0.5) * 1.6, 0, 0))
	guiObj.Anchor.Parent = workspace
	guiObj.Label.Text = tostring(amount)
	guiObj.Label.TextSize = crit and 30 or 20
	guiObj.Label.TextColor3 = crit and GOLD or CREAM
	guiObj.Label.TextTransparency = 0
	local startPos = guiObj.Anchor.Position
	task.spawn(function()
		local t0 = os.clock()
		while os.clock() - t0 < 0.7 do
			local t = (os.clock() - t0) / 0.7
			guiObj.Anchor.CFrame = CFrame.new(startPos + Vector3.new(0, t * 2.6, 0))
			guiObj.Label.TextTransparency = t * t
			RunService.RenderStepped:Wait()
		end
		guiObj.Anchor.Parent = nil
		table.insert(damagePool, guiObj)
	end)
end

Remotes.Fx.OnClientEvent:Connect(function(kind: string, a: any, b: any, c: any)
	if kind == "DamageNumber" then
		damageNumber(a, b, c)
	elseif kind == "HitBurst" then
		local colors = {
			Launcher = Color3.fromRGB(255, 120, 100),
			Ladle = Color3.fromRGB(255, 160, 60),
			Sniper = Color3.fromRGB(160, 230, 255),
			Freezer = Color3.fromRGB(190, 235, 255),
		}
		burst(a, colors[b] or CREAM, 12, 11, 0.42)
	elseif kind == "MuzzleFlash" then
		burst(a, Color3.fromRGB(255, 230, 160), 5, 6, 0.5, 0)
	elseif kind == "EnemyDeath" then
		burst(a + Vector3.new(0, 2.6, 0), Color3.fromRGB(250, 243, 228), b and 42 or 16, b and 16 or 10, 0.55)
		burst(a + Vector3.new(0, 2.6, 0), GOLD, b and 26 or 8, 9, 0.4)
	elseif kind == "PlacePuff" then
		burst(a + Vector3.new(0, 0.6, 0), Color3.fromRGB(220, 210, 190), 18, 8, 0.6)
	elseif kind == "UpgradeBurst" then
		burst(a + Vector3.new(0, 3, 0), GOLD, 30, 10, 0.45, 6)
	elseif kind == "TowerStunned" then
		burst(a + Vector3.new(0, 5.5, 0), Color3.fromRGB(255, 240, 120), 14, 7, 0.4, 4)
	elseif kind == "VaultHit" then
		showBanner("The Vault is breached! -" .. tostring(a), APPLE_RED)
	elseif kind == "WaveStart" then
		showBanner("Wave " .. tostring(a), TEAL)
	elseif kind == "WaveClear" then
		showBanner(("Wave %d cleared! +%d forks"):format(a, b), GREEN)
	elseif kind == "BossLine" then
		showBanner("The Principal: \"" .. tostring(a) .. "\"", APPLE_RED)
	elseif kind == "BossBanner" then
		showBanner(tostring(a) .. " is here! Forks are limited!", APPLE_RED)
	elseif kind == "Victory" then
		endTitle.Text = "Vault Defended!"
		endTitle.TextColor3 = GOLD
		endBody.Text = "The Principal retreated with his confiscation list.\nThe Fork Vault is untouched — the F students prove once again: they're inventors."
		endPanel.Visible = true
		local s = Instance.new("UIScale")
		s.Scale = 0.8
		s.Parent = endPanel
		tween(s, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
	elseif kind == "Defeat" then
		endTitle.Text = "The Vault Has Fallen…"
		endTitle.TextColor3 = APPLE_RED
		endBody.Text = ("You held out until wave %d. The Principal confiscated every fork,\nbut inventors never give up — adjust your tower placement and try again!"):format(a)
		endPanel.Visible = true
	end
end)


-- =====================================================================
-- Lobby UI (v0.2): profile corner / left menu / level select / tower collection / settings /
-- NPC dialogue / toasts. The TD HUD only shows during a match (toggled by setMatchUI).
-- =====================================================================

local lobbyUI = Instance.new("Frame")
lobbyUI.Name = "LobbyUI"
lobbyUI.Size = UDim2.fromScale(1, 1)
lobbyUI.BackgroundTransparency = 1
lobbyUI.Parent = gui

-- Small icons (hand-drawn with Frames, zero emoji)
local function squaresIcon(parent: Instance, size: number, color: Color3)
	local holder = Instance.new("Frame")
	holder.Size = UDim2.fromOffset(size, size)
	holder.BackgroundTransparency = 1
	holder.Parent = parent
	for i, pos in { { 0.05, 0.55 }, { 0.52, 0.55 }, { 0.28, 0.08 } } do
		local sq = Instance.new("Frame")
		sq.Size = UDim2.fromScale(0.42, 0.42)
		sq.Position = UDim2.fromScale(pos[1], pos[2])
		sq.BackgroundColor3 = color
		sq.BorderSizePixel = 0
		sq.Parent = holder
		corner(sq, 3)
	end
	return holder
end

local function scrollIcon(parent: Instance, size: number, color: Color3)
	local holder = Instance.new("Frame")
	holder.Size = UDim2.fromOffset(size, size)
	holder.BackgroundTransparency = 1
	holder.Parent = parent
	local body = Instance.new("Frame")
	body.Size = UDim2.fromScale(0.62, 0.9)
	body.Position = UDim2.fromScale(0.19, 0.05)
	body.BackgroundColor3 = color
	body.BorderSizePixel = 0
	body.Parent = holder
	corner(body, 4)
	for i = 0, 2 do
		local line = Instance.new("Frame")
		line.Size = UDim2.fromScale(0.4, 0.09)
		line.Position = UDim2.fromScale(0.3, 0.24 + i * 0.24)
		line.BackgroundColor3 = PANEL
		line.BorderSizePixel = 0
		line.Parent = holder
		corner(line, 2)
	end
	return holder
end

local function gearIcon(parent: Instance, size: number, color: Color3)
	local holder = Instance.new("Frame")
	holder.Size = UDim2.fromOffset(size, size)
	holder.BackgroundTransparency = 1
	holder.Parent = parent
	for i = 0, 5 do
		local spoke = Instance.new("Frame")
		spoke.Size = UDim2.fromScale(0.2, 0.96)
		spoke.Position = UDim2.fromScale(0.4, 0.02)
		spoke.Rotation = i * 30
		spoke.BackgroundColor3 = color
		spoke.BorderSizePixel = 0
		spoke.Parent = holder
		corner(spoke, 3)
	end
	local hub = Instance.new("Frame")
	hub.Size = UDim2.fromScale(0.52, 0.52)
	hub.Position = UDim2.fromScale(0.24, 0.24)
	hub.BackgroundColor3 = color
	hub.BorderSizePixel = 0
	hub.Parent = holder
	corner(hub, 100)
	local hole = Instance.new("Frame")
	hole.Size = UDim2.fromScale(0.24, 0.24)
	hole.Position = UDim2.fromScale(0.38, 0.38)
	hole.BackgroundColor3 = PANEL
	hole.BorderSizePixel = 0
	hole.Parent = holder
	corner(hole, 100)
	return holder
end

local function lockIcon(parent: Instance, size: number, color: Color3)
	local holder = Instance.new("Frame")
	holder.Size = UDim2.fromOffset(size, size)
	holder.BackgroundTransparency = 1
	holder.Parent = parent
	local shackle = Instance.new("Frame")
	shackle.Size = UDim2.fromScale(0.52, 0.52)
	shackle.Position = UDim2.fromScale(0.24, 0.06)
	shackle.BackgroundTransparency = 1
	shackle.BorderSizePixel = 0
	shackle.Parent = holder
	corner(shackle, 100)
	stroke(shackle, color, math.max(3, size * 0.09))
	local body = Instance.new("Frame")
	body.Size = UDim2.fromScale(0.78, 0.58)
	body.Position = UDim2.fromScale(0.11, 0.4)
	body.BackgroundColor3 = color
	body.BorderSizePixel = 0
	body.Parent = holder
	corner(body, 6)
	local keyhole = Instance.new("Frame")
	keyhole.Size = UDim2.fromScale(0.18, 0.3)
	keyhole.Position = UDim2.fromScale(0.41, 0.56)
	keyhole.BackgroundColor3 = PANEL
	keyhole.BorderSizePixel = 0
	keyhole.Parent = holder
	corner(keyhole, 100)
	return holder
end

-- ===== Toast notifications =====
local toastHolder = Instance.new("Frame")
toastHolder.Size = UDim2.fromOffset(460, 300)
toastHolder.Position = UDim2.new(0.5, 0, 0, 84)
toastHolder.AnchorPoint = Vector2.new(0.5, 0)
toastHolder.BackgroundTransparency = 1
toastHolder.ZIndex = 20
toastHolder.Parent = gui
local toastLayout = Instance.new("UIListLayout")
toastLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
toastLayout.Padding = UDim.new(0, 8)
toastLayout.Parent = toastHolder

local function showToast(text: string, kind: string?)
	local colors = { Reward = GOLD, LevelUp = GREEN, Info = TEAL, Error = APPLE_RED }
	local toast = panel(toastHolder, UDim2.fromOffset(430, 48), UDim2.zero)
	toast.BackgroundTransparency = 0.05
	local dot = Instance.new("Frame")
	dot.Size = UDim2.fromOffset(14, 14)
	dot.Position = UDim2.fromOffset(16, 17)
	dot.BackgroundColor3 = colors[kind] or TEAL
	dot.BorderSizePixel = 0
	dot.Parent = toast
	corner(dot, 100)
	local textLabel = label(toast, text, UDim2.fromOffset(386, 48), UDim2.fromOffset(40, 0), 17, CREAM, Enum.Font.GothamBold, Enum.TextXAlignment.Left)
	textLabel.TextWrapped = true
	local scale = Instance.new("UIScale")
	scale.Scale = 0.85
	scale.Parent = toast
	tween(scale, 0.28, { Scale = 1 }, Enum.EasingStyle.Back)
	task.delay(3.2, function()
		tween(toast, 0.4, { BackgroundTransparency = 1 })
		tween(textLabel, 0.4, { TextTransparency = 1 })
		tween(dot, 0.4, { BackgroundTransparency = 1 })
		task.delay(0.45, function()
			toast:Destroy()
		end)
	end)
end
Remotes.Toast.OnClientEvent:Connect(showToast)

-- ===== Profile corner (top-left) =====
local profilePanel = panel(lobbyUI, UDim2.fromOffset(316, 92), UDim2.fromOffset(16, 16))
local avatarFrame = Instance.new("Frame")
avatarFrame.Size = UDim2.fromOffset(68, 68)
avatarFrame.Position = UDim2.fromOffset(12, 12)
avatarFrame.BackgroundColor3 = PANEL_LIGHT
avatarFrame.BorderSizePixel = 0
avatarFrame.Parent = profilePanel
corner(avatarFrame, 14)
stroke(avatarFrame, GOLD, 2.5, 0.25)
local avatarImage = Instance.new("ImageLabel")
avatarImage.Size = UDim2.fromScale(1, 1)
avatarImage.BackgroundTransparency = 1
avatarImage.Image = ("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150"):format(player.UserId)
avatarImage.Parent = avatarFrame
corner(avatarImage, 14)
local profileName = label(profilePanel, player.DisplayName, UDim2.fromOffset(150, 26), UDim2.fromOffset(92, 10), 19, CREAM, Enum.Font.GothamBlack, Enum.TextXAlignment.Left)
profileName.TextTruncate = Enum.TextTruncate.AtEnd
local levelBadge = Instance.new("Frame")
levelBadge.Size = UDim2.fromOffset(62, 24)
levelBadge.Position = UDim2.fromOffset(242, 11)
levelBadge.BackgroundColor3 = GOLD
levelBadge.BorderSizePixel = 0
levelBadge.Parent = profilePanel
corner(levelBadge, 12)
local levelLabel = label(levelBadge, "Lv.1", UDim2.fromScale(1, 1), UDim2.zero, 15, Color3.fromRGB(60, 40, 10), Enum.Font.GothamBlack)
-- XP bar
local xpBarBg = Instance.new("Frame")
xpBarBg.Size = UDim2.fromOffset(212, 14)
xpBarBg.Position = UDim2.fromOffset(92, 42)
xpBarBg.BackgroundColor3 = Color3.fromRGB(20, 18, 26)
xpBarBg.BorderSizePixel = 0
xpBarBg.Parent = profilePanel
corner(xpBarBg, 7)
local xpBarFill = Instance.new("Frame")
xpBarFill.Size = UDim2.fromScale(0, 1)
xpBarFill.BackgroundColor3 = TEAL
xpBarFill.BorderSizePixel = 0
xpBarFill.Parent = xpBarBg
corner(xpBarFill, 7)
gradient(xpBarFill, Color3.fromRGB(120, 235, 220), Color3.fromRGB(62, 190, 180))
local xpLabel = label(profilePanel, "0 / 120 XP", UDim2.fromOffset(212, 16), UDim2.fromOffset(92, 57), 12, MUTED, Enum.Font.GothamBold, Enum.TextXAlignment.Left)
-- Coins
local coinIconHolder = Instance.new("Frame")
coinIconHolder.Size = UDim2.fromOffset(20, 20)
coinIconHolder.Position = UDim2.fromOffset(196, 64)
coinIconHolder.BackgroundTransparency = 1
coinIconHolder.Parent = profilePanel
forkIcon(coinIconHolder, 20, GOLD)
local coinLabel = label(profilePanel, "150", UDim2.fromOffset(84, 22), UDim2.fromOffset(220, 63), 17, GOLD, Enum.Font.GothamBlack, Enum.TextXAlignment.Left)

local profileData = { Coins = 150, XP = 0, Level = 1, Wins = 0, Games = 0 }
local questsStatsLabel -- quest screen stats (created below)
Remotes.ProfileUpdate.OnClientEvent:Connect(function(data)
	profileData = data
	levelLabel.Text = "Lv." .. data.Level
	coinLabel.Text = tostring(data.Coins)
	xpLabel.Text = ("%d / %d XP"):format(data.XPIntoLevel, data.XPForNext)
	local frac = data.XPForNext > 0 and math.clamp(data.XPIntoLevel / data.XPForNext, 0, 1) or 0
	tween(xpBarFill, 0.5, { Size = UDim2.fromScale(frac, 1) })
	if questsStatsLabel then
		questsStatsLabel.Text = ("Lv.%d · Wins %d / %d · Coins %d"):format(data.Level, data.Wins, data.Games, data.Coins)
	end
end)

-- ===== Screen framework (LevelSelect / Towers / Quests / Settings) =====
local dim = Instance.new("TextButton")
dim.Size = UDim2.fromScale(1, 1)
dim.BackgroundColor3 = Color3.fromRGB(10, 9, 14)
dim.BackgroundTransparency = 0.45
dim.Text = ""
dim.AutoButtonColor = false
dim.Visible = false
dim.Parent = gui

local screens = {}
local openScreenName = nil
local function closeScreens()
	for _, screen in screens do
		screen.Visible = false
	end
	dim.Visible = false
	openScreenName = nil
end
dim.MouseButton1Click:Connect(closeScreens)

local function makeScreen(name: string, title: string, subtitle: string): Frame
	local screen = panel(gui, UDim2.fromScale(0.8, 0.84), UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))
	screen.Visible = false
	local constraint = Instance.new("UISizeConstraint")
	constraint.MaxSize = Vector2.new(940, 660)
	constraint.MinSize = Vector2.new(330, 420)
	constraint.Parent = screen
	label(screen, title, UDim2.new(0.7, 0, 0, 44), UDim2.fromOffset(28, 16), 30, CREAM, Enum.Font.GothamBlack, Enum.TextXAlignment.Left)
	label(screen, subtitle, UDim2.new(0.7, 0, 0, 24), UDim2.fromOffset(28, 58), 15, MUTED, Enum.Font.GothamBold, Enum.TextXAlignment.Left)
	local closeBtn = Instance.new("TextButton")
	closeBtn.Size = UDim2.fromOffset(42, 42)
	closeBtn.Position = UDim2.new(1, -58, 0, 16)
	closeBtn.BackgroundColor3 = PANEL_LIGHT
	closeBtn.BorderSizePixel = 0
	closeBtn.Text = ""
	closeBtn.AutoButtonColor = false
	closeBtn.Parent = screen
	corner(closeBtn, 12)
	stroke(closeBtn, APPLE_RED, 2, 0.3)
	for _, rot in { 45, -45 } do
		local bar = Instance.new("Frame")
		bar.Size = UDim2.fromOffset(22, 4)
		bar.Position = UDim2.fromOffset(10, 19)
		bar.Rotation = rot
		bar.BackgroundColor3 = APPLE_RED
		bar.BorderSizePixel = 0
		bar.Parent = closeBtn
		corner(bar, 2)
	end
	addButtonFeel(closeBtn)
	closeBtn.MouseButton1Click:Connect(closeScreens)
	local content = Instance.new("Frame")
	content.Name = "Content"
	content.Size = UDim2.new(1, -40, 1, -112)
	content.Position = UDim2.fromOffset(20, 96)
	content.BackgroundTransparency = 1
	content.Parent = screen
	screens[name] = screen
	return content
end

local function openScreen(name: string)
	closeScreens()
	local screen = screens[name]
	if not screen then
		return
	end
	dim.Visible = true
	screen.Visible = true
	openScreenName = name
	local scale = screen:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
	scale.Parent = screen
	scale.Scale = 0.92
	tween(scale, 0.28, { Scale = 1 }, Enum.EasingStyle.Back)
end

-- ===== Left menu =====
local menu = Instance.new("Frame")
menu.Size = UDim2.fromOffset(232, 320)
menu.Position = UDim2.fromOffset(16, 122)
menu.BackgroundTransparency = 1
menu.Parent = lobbyUI
local menuScale = Instance.new("UIScale")
menuScale.Parent = menu

local function menuButton(text: string, sub: string, y: number, height: number, bgTop: Color3, bgBottom: Color3, iconFn, iconColor: Color3, onClick)
	local button = Instance.new("TextButton")
	button.Size = UDim2.fromOffset(232, height)
	button.Position = UDim2.fromOffset(0, y)
	button.BackgroundColor3 = bgBottom
	button.BorderSizePixel = 0
	button.Text = ""
	button.AutoButtonColor = false
	button.Parent = menu
	corner(button, 16)
	stroke(button, Color3.fromRGB(255, 255, 255), 2, 0.65)
	gradient(button, bgTop, bgBottom)
	local iconHolder = Instance.new("Frame")
	iconHolder.Size = UDim2.fromOffset(36, 36)
	iconHolder.Position = UDim2.fromOffset(16, (height - 36) / 2)
	iconHolder.BackgroundTransparency = 1
	iconHolder.Parent = button
	iconFn(iconHolder, 36, iconColor)
	label(button, text, UDim2.fromOffset(160, 30), UDim2.fromOffset(64, height / 2 - 26), 22, CREAM, Enum.Font.GothamBlack, Enum.TextXAlignment.Left)
	label(button, sub, UDim2.fromOffset(160, 20), UDim2.fromOffset(64, height / 2 + 4), 13, Color3.fromRGB(230, 225, 240), Enum.Font.GothamBold, Enum.TextXAlignment.Left)
	addButtonFeel(button)
	button.MouseButton1Click:Connect(onClick)
	return button
end

menuButton("Play", "DEFEND THE VAULT", 0, 68, Color3.fromRGB(120, 235, 140), Color3.fromRGB(52, 175, 84),
	function(holder, size, color) forkIcon(holder, size, color) end, Color3.fromRGB(255, 248, 235),
	function() openScreen("LevelSelect") end)
menuButton("My Towers", "TOWER COLLECTION", 82, 56, PANEL_LIGHT, PANEL, squaresIcon, TEAL,
	function() openScreen("Towers") end)
menuButton("Quests", "COMING SOON", 150, 56, PANEL_LIGHT, PANEL, scrollIcon, GOLD,
	function() openScreen("Quests") end)
menuButton("Settings", "OPTIONS", 218, 56, PANEL_LIGHT, PANEL, gearIcon, MUTED,
	function() openScreen("Settings") end)

local lobbyHint = panel(lobbyUI, UDim2.fromOffset(430, 46), UDim2.new(0.5, 0, 1, -18), Vector2.new(0.5, 1))
local lobbyHintLabel = label(lobbyHint, "Move with WASD · Walk to the PLAY portal up north, or hit Play on the left",
	UDim2.fromScale(0.96, 1), UDim2.fromScale(0.02, 0), 16, CREAM, Enum.Font.GothamBold)
lobbyHintLabel.TextWrapped = true

-- ===== Level select =====
local levelContent = makeScreen("LevelSelect", "Level Select", "Defend the Fork Vault — don't let the Principal confiscate your forks")
local selDifficulty = "Normal"
local selWaves = 15

local function mapCard(xScale: number, playable: boolean, title: string, enTitle: string, desc: string, accent: Color3)
	local card = Instance.new("TextButton")
	card.Size = UDim2.new(0.315, 0, 0.66, 0)
	card.Position = UDim2.fromScale(xScale, 0)
	card.BackgroundColor3 = PANEL_LIGHT
	card.BorderSizePixel = 0
	card.Text = ""
	card.AutoButtonColor = false
	card.Parent = levelContent
	corner(card, 16)
	stroke(card, accent, 2.5, playable and 0.1 or 0.55)
	gradient(card, Color3.fromRGB(58, 54, 72), Color3.fromRGB(30, 28, 40))
	-- Thumbnail area (hand-drawn Frame scene)
	local thumb = Instance.new("Frame")
	thumb.Size = UDim2.new(1, -20, 0.46, 0)
	thumb.Position = UDim2.fromOffset(10, 10)
	thumb.BackgroundColor3 = playable and Color3.fromRGB(120, 200, 205) or Color3.fromRGB(52, 50, 64)
	thumb.BorderSizePixel = 0
	thumb.ClipsDescendants = true
	thumb.Parent = card
	corner(thumb, 12)
	if playable then
		gradient(thumb, Color3.fromRGB(170, 228, 240), Color3.fromRGB(240, 220, 185))
		-- Checkerboard floor
		for gx = 0, 7 do
			for gz = 0, 2 do
				local sq = Instance.new("Frame")
				sq.Size = UDim2.fromScale(0.125, 0.16)
				sq.Position = UDim2.fromScale(gx * 0.125, 0.55 + gz * 0.16)
				sq.BackgroundColor3 = (gx + gz) % 2 == 0 and CREAM or Color3.fromRGB(196, 214, 208)
				sq.BorderSizePixel = 0
				sq.Parent = thumb
			end
		end
		-- Red-carpet S path
		for i, seg in { { 0.02, 0.62, 0.62, 0.09 }, { 0.58, 0.62, 0.09, 0.2 }, { 0.3, 0.76, 0.37, 0.09 }, { 0.3, 0.76, 0.09, 0.18 }, { 0.3, 0.9, 0.6, 0.09 } } do
			local path = Instance.new("Frame")
			path.Size = UDim2.fromScale(seg[3], seg[4])
			path.Position = UDim2.fromScale(seg[1], seg[2])
			path.BackgroundColor3 = Color3.fromRGB(168, 44, 48)
			path.BorderSizePixel = 0
			path.Parent = thumb
			corner(path, 3)
		end
		-- Apple + fork
		local apple = Instance.new("Frame")
		apple.Size = UDim2.fromOffset(52, 52)
		apple.Position = UDim2.new(0.5, -26, 0.08, 0)
		apple.BackgroundColor3 = APPLE_RED
		apple.BorderSizePixel = 0
		apple.Parent = thumb
		corner(apple, 100)
		local leaf = Instance.new("Frame")
		leaf.Size = UDim2.fromOffset(24, 11)
		leaf.Position = UDim2.new(0.5, 2, 0.08, -4)
		leaf.Rotation = -28
		leaf.BackgroundColor3 = Color3.fromRGB(84, 180, 84)
		leaf.BorderSizePixel = 0
		leaf.Parent = thumb
		corner(leaf, 100)
		local forkHolder = Instance.new("Frame")
		forkHolder.Size = UDim2.fromOffset(30, 30)
		forkHolder.Position = UDim2.new(0.5, 18, 0.3, 0)
		forkHolder.BackgroundTransparency = 1
		forkHolder.Parent = thumb
		forkIcon(forkHolder, 30, GOLD)
	else
		local lockHolder = Instance.new("Frame")
		lockHolder.Size = UDim2.fromOffset(64, 64)
		lockHolder.Position = UDim2.new(0.5, -32, 0.5, -32)
		lockHolder.BackgroundTransparency = 1
		lockHolder.Parent = thumb
		lockIcon(lockHolder, 64, MUTED)
	end
	label(card, title, UDim2.new(1, -16, 0, 34), UDim2.new(0, 8, 0.5, 6), 24, playable and CREAM or MUTED, Enum.Font.GothamBlack)
	label(card, enTitle, UDim2.new(1, -16, 0, 22), UDim2.new(0, 8, 0.5, 42), 14, accent, Enum.Font.GothamBold)
	local descLabel = label(card, desc, UDim2.new(1, -28, 0.2, 0), UDim2.new(0, 14, 0.5, 70), 14, MUTED, Enum.Font.GothamMedium)
	descLabel.TextWrapped = true
	descLabel.TextYAlignment = Enum.TextYAlignment.Top
	local badge = Instance.new("Frame")
	badge.Size = UDim2.fromOffset(88, 26)
	badge.Position = UDim2.new(0.5, -44, 1, -38)
	badge.BackgroundColor3 = playable and GREEN or PANEL
	badge.BorderSizePixel = 0
	badge.Parent = card
	corner(badge, 13)
	label(badge, playable and "Playable" or "Coming Soon", UDim2.fromScale(1, 1), UDim2.zero, 14,
		playable and Color3.fromRGB(24, 40, 26) or MUTED, Enum.Font.GothamBlack)
	if playable then
		addButtonFeel(card)
	else
		card.MouseButton1Click:Connect(function()
			showToast("This level is still under construction — stay tuned!", "Info")
		end)
	end
	return card
end

mapCard(0.005, true, "Cafeteria Classic", "THE ORIGINAL", "S-shaped red-carpet path · 6 towers · The Principal himself comes for your forks", GOLD)
mapCard(0.342, false, "Gymnasium", "GYM CLASS MAYHEM", "Bouncing basketballs, and a track that speeds enemies up…", TEAL)
mapCard(0.68, false, "Library", "SHHH... STAY QUIET", "A bookshelf maze with invisible librarians…", Color3.fromRGB(190, 150, 255))

-- Difficulty / length toggles + start button
local function segmented(parent: Instance, xScale: number, caption: string, options, getValue, setValue)
	label(parent, caption, UDim2.fromScale(0.2, 0.07), UDim2.fromScale(xScale, 0.7), 15, MUTED, Enum.Font.GothamBold, Enum.TextXAlignment.Left)
	local holder = Instance.new("Frame")
	holder.Size = UDim2.fromScale(0.3, 0.11)
	holder.Position = UDim2.fromScale(xScale, 0.78)
	holder.BackgroundColor3 = Color3.fromRGB(20, 18, 26)
	holder.BorderSizePixel = 0
	holder.Parent = parent
	corner(holder, 12)
	stroke(holder, Color3.fromRGB(255, 255, 255), 1.5, 0.8)
	local buttons = {}
	local function refresh()
		for value, btn in buttons do
			local active = getValue() == value
			btn.BackgroundColor3 = active and TEAL or Color3.fromRGB(20, 18, 26)
			btn.TextColor3 = active and Color3.fromRGB(18, 34, 34) or MUTED
		end
	end
	for i, option in options do
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(0.5, -4, 1, -8)
		btn.Position = UDim2.new((i - 1) * 0.5, 4, 0, 4)
		btn.BorderSizePixel = 0
		btn.Text = option[2]
		btn.Font = Enum.Font.GothamBlack
		btn.TextSize = 16
		btn.AutoButtonColor = false
		btn.Parent = holder
		corner(btn, 9)
		buttons[option[1]] = btn
		btn.MouseButton1Click:Connect(function()
			setValue(option[1])
			refresh()
		end)
	end
	refresh()
	return refresh
end

segmented(levelContent, 0.005, "DIFFICULTY", { { "Normal", "Normal" }, { "Hard", "Hard +rewards" } },
	function() return selDifficulty end, function(v) selDifficulty = v end)
segmented(levelContent, 0.335, "LENGTH", { { 15, "Quick · 15 waves" }, { 20, "Full · 20 waves" } },
	function() return selWaves end, function(v) selWaves = v end)

local soloButton = Instance.new("TextButton")
soloButton.Size = UDim2.fromScale(0.315, 0.2)
soloButton.Position = UDim2.fromScale(0.68, 0.7)
soloButton.BackgroundColor3 = Color3.fromRGB(52, 175, 84)
soloButton.BorderSizePixel = 0
soloButton.Text = ""
soloButton.AutoButtonColor = false
soloButton.Parent = levelContent
corner(soloButton, 16)
stroke(soloButton, Color3.fromRGB(255, 255, 255), 2, 0.55)
gradient(soloButton, Color3.fromRGB(120, 235, 140), Color3.fromRGB(52, 175, 84))
label(soloButton, "Start Solo", UDim2.fromScale(1, 0.55), UDim2.zero, 28, Color3.fromRGB(245, 255, 245), Enum.Font.GothamBlack)
label(soloButton, "ONE PLAYER", UDim2.fromScale(1, 0.35), UDim2.fromScale(0, 0.55), 15, Color3.fromRGB(225, 255, 230), Enum.Font.GothamBold)
addButtonFeel(soloButton)
soloButton.MouseButton1Click:Connect(function()
	currentMaxWave = selWaves
	modeLabel.Text = selWaves == 15 and "Quick · 15 Waves" or "Full · 20 Waves"
	closeScreens()
	Remotes.StartMatch:FireServer(selDifficulty, selWaves)
end)

-- ===== Tower collection =====
local towersContent = makeScreen("Towers", "Tower Collection", "Tap a tower to see its stats (all owned)")
local towerGrid = Instance.new("Frame")
towerGrid.Size = UDim2.fromScale(0.56, 1)
towerGrid.BackgroundTransparency = 1
towerGrid.Parent = towersContent
local detailPanel = panel(towersContent, UDim2.fromScale(0.415, 1), UDim2.fromScale(0.585, 0))

local function bigViewport(parent: Instance, towerId: string, level: number)
	local vp = Instance.new("ViewportFrame")
	vp.Size = UDim2.new(1, -24, 0.4, 0)
	vp.Position = UDim2.fromOffset(12, 12)
	vp.BackgroundColor3 = Color3.fromRGB(38, 36, 48)
	vp.BorderSizePixel = 0
	vp.Parent = parent
	corner(vp, 14)
	local world = Instance.new("WorldModel")
	world.Parent = vp
	local model = ModelBuilder.BuildTower(towerId, level)
	model:PivotTo(CFrame.new(0, -2.4, 0) * CFrame.Angles(0, math.rad(30), 0))
	model.Parent = world
	local cam = Instance.new("Camera")
	cam.FieldOfView = 36
	cam.CFrame = CFrame.lookAt(Vector3.new(0, 3.6, 16), Vector3.new(0, 1.4, 0))
	cam.Parent = vp
	vp.CurrentCamera = cam
	return vp
end

local detailViewport = nil
local detailTitle = label(detailPanel, "", UDim2.new(1, -24, 0, 36), UDim2.new(0, 12, 0.42, 4), 24, CREAM, Enum.Font.GothamBlack, Enum.TextXAlignment.Left)
local detailSub = label(detailPanel, "", UDim2.new(1, -24, 0, 22), UDim2.new(0, 12, 0.42, 40), 14, TEAL, Enum.Font.GothamBold, Enum.TextXAlignment.Left)
local detailBody = label(detailPanel, "", UDim2.new(1, -28, 0.34, 0), UDim2.new(0, 14, 0.42, 66), 15, MUTED, Enum.Font.GothamMedium, Enum.TextXAlignment.Left)
detailBody.TextWrapped = true
detailBody.TextYAlignment = Enum.TextYAlignment.Top
local ownedBadge = Instance.new("Frame")
ownedBadge.Size = UDim2.fromOffset(92, 28)
ownedBadge.Position = UDim2.new(1, -106, 0, 14)
ownedBadge.BackgroundColor3 = GREEN
ownedBadge.BorderSizePixel = 0
ownedBadge.ZIndex = 5
ownedBadge.Parent = detailPanel
corner(ownedBadge, 14)
label(ownedBadge, "Owned", UDim2.fromScale(1, 1), UDim2.zero, 15, Color3.fromRGB(24, 40, 26), Enum.Font.GothamBlack)

local towerCardStrokes = {}
local function selectCollectionTower(towerId: string)
	local def = GameData.Towers[towerId]
	for id, cardStroke in towerCardStrokes do
		cardStroke.Color = id == towerId and GOLD or GameData.Towers[id].Color
		cardStroke.Thickness = id == towerId and 4 or 2.5
		cardStroke.Transparency = id == towerId and 0 or 0.35
	end
	if detailViewport then
		detailViewport:Destroy()
	end
	detailViewport = bigViewport(detailPanel, towerId, 3)
	detailTitle.Text = def.Name
	local tags = { def.Role }
	if def.HillOnly then table.insert(tags, "High ground only") end
	if def.CanHitHidden then table.insert(tags, "Hits hidden") end
	if def.CanHitFlying then table.insert(tags, "Hits flying") end
	detailSub.Text = table.concat(tags, " · ")
	local lines = { def.Desc, "" }
	for level = 1, 3 do
		local stats = def.Levels[level]
		local parts = { ("Lv.%d  %d forks"):format(level, stats.Cost) }
		if stats.Damage then table.insert(parts, ("DMG %d"):format(stats.Damage)) end
		if stats.Range then table.insert(parts, ("Range %d"):format(stats.Range)) end
		if stats.Cooldown then table.insert(parts, ("%.2fs"):format(stats.Cooldown)) end
		if stats.Splash then table.insert(parts, ("Splash %s"):format(tostring(stats.Splash))) end
		if stats.SlowFactor then table.insert(parts, ("Slow %d%%"):format((1 - stats.SlowFactor) * 100)) end
		if stats.Income then table.insert(parts, ("+%d forks/wave"):format(stats.Income)) end
		if stats.FireRateBuff then table.insert(parts, ("Fire rate +%d%% DMG +%d%%"):format(stats.FireRateBuff * 100, stats.DamageBuff * 100)) end
		table.insert(lines, table.concat(parts, " · "))
	end
	table.insert(lines, "")
	table.insert(lines, ("Max %d placed at once"):format(def.Cap))
	detailBody.Text = table.concat(lines, "\n")
end

for i, towerId in GameData.TowerOrder do
	local def = GameData.Towers[towerId]
	local col = (i - 1) % 3
	local row = math.floor((i - 1) / 3)
	local card = Instance.new("TextButton")
	card.Size = UDim2.new(0.315, 0, 0.485, 0)
	card.Position = UDim2.fromScale(col * 0.342, row * 0.515)
	card.BackgroundColor3 = PANEL_LIGHT
	card.BorderSizePixel = 0
	card.Text = ""
	card.AutoButtonColor = false
	card.Parent = towerGrid
	corner(card, 14)
	towerCardStrokes[towerId] = stroke(card, def.Color, 2.5, 0.35)
	gradient(card, Color3.fromRGB(58, 54, 72), Color3.fromRGB(34, 32, 44))
	local vp = Instance.new("ViewportFrame")
	vp.Size = UDim2.new(1, -12, 0.58, 0)
	vp.Position = UDim2.fromOffset(6, 6)
	vp.BackgroundTransparency = 1
	vp.Parent = card
	local world = Instance.new("WorldModel")
	world.Parent = vp
	local model = ModelBuilder.BuildTower(towerId, 3)
	model:PivotTo(CFrame.new(0, -2.6, 0) * CFrame.Angles(0, math.rad(28), 0))
	model.Parent = world
	local cam = Instance.new("Camera")
	cam.FieldOfView = 38
	cam.CFrame = CFrame.lookAt(Vector3.new(0, 3.4, 15.5), Vector3.new(0, 1.2, 0))
	cam.Parent = vp
	vp.CurrentCamera = cam
	label(card, def.Name, UDim2.new(1, -8, 0, 24), UDim2.new(0, 4, 0.62, 2), 16, CREAM, Enum.Font.GothamBlack)
	local roleBadge = Instance.new("Frame")
	roleBadge.Size = UDim2.fromOffset(52, 20)
	roleBadge.Position = UDim2.new(0.5, -26, 0.62, 30)
	roleBadge.BackgroundColor3 = def.Color
	roleBadge.BorderSizePixel = 0
	roleBadge.Parent = card
	corner(roleBadge, 10)
	label(roleBadge, def.Role, UDim2.fromScale(1, 1), UDim2.zero, 12, Color3.fromRGB(24, 22, 30), Enum.Font.GothamBlack)
	label(card, ("Build: %d forks"):format(def.Levels[1].Cost), UDim2.new(1, -8, 0, 22), UDim2.new(0, 4, 0.62, 56), 14, GOLD, Enum.Font.GothamBold)
	addButtonFeel(card)
	card.MouseButton1Click:Connect(function()
		selectCollectionTower(towerId)
	end)
end
selectCollectionTower("Launcher")

-- ===== Quests (placeholder) =====
local questsContent = makeScreen("Quests", "Quests", "The quest system is coming soon")
do
	local iconHolder = Instance.new("Frame")
	iconHolder.Size = UDim2.fromOffset(84, 84)
	iconHolder.Position = UDim2.new(0.5, -42, 0.06, 0)
	iconHolder.BackgroundTransparency = 1
	iconHolder.Parent = questsContent
	scrollIcon(iconHolder, 84, GOLD)
	label(questsContent, "Quests Under Construction", UDim2.fromScale(1, 0.1), UDim2.fromScale(0, 0.26), 30, CREAM, Enum.Font.GothamBlack)
	label(questsContent, "Go defend the Vault for now — quests are coming soon.", UDim2.fromScale(1, 0.07), UDim2.fromScale(0, 0.37), 17, MUTED, Enum.Font.GothamBold)
	questsStatsLabel = label(questsContent, "Lv.1 · Wins 0 / 0 · Coins 150", UDim2.fromScale(1, 0.07), UDim2.fromScale(0, 0.46), 17, TEAL, Enum.Font.GothamBold)
	local upcoming = {
		"Golden Fork Hunt — find the golden forks hidden around the lobby",
		"Daily Quests — fresh challenges and rewards every day",
		"Achievement Badges — proof you held the Vault",
	}
	for i, text in upcoming do
		local rowFrame = panel(questsContent, UDim2.fromScale(0.72, 0.11), UDim2.fromScale(0.14, 0.57 + (i - 1) * 0.14))
		rowFrame.BackgroundTransparency = 0.35
		local lockHolder = Instance.new("Frame")
		lockHolder.Size = UDim2.fromOffset(30, 30)
		lockHolder.Position = UDim2.new(0, 18, 0.5, -15)
		lockHolder.BackgroundTransparency = 1
		lockHolder.Parent = rowFrame
		lockIcon(lockHolder, 30, MUTED)
		label(rowFrame, text, UDim2.new(1, -70, 1, 0), UDim2.fromOffset(60, 0), 16, MUTED, Enum.Font.GothamBold, Enum.TextXAlignment.Left)
	end
end

-- ===== Settings =====
local settingsContent = makeScreen("Settings", "Settings", "Only affects your own screen and sound")
local function settingRow(yScale: number, title: string, desc: string, key: string, onToggle)
	local rowFrame = panel(settingsContent, UDim2.fromScale(0.8, 0.17), UDim2.fromScale(0.1, yScale))
	label(rowFrame, title, UDim2.new(0.7, 0, 0.45, 0), UDim2.fromOffset(24, 8), 21, CREAM, Enum.Font.GothamBlack, Enum.TextXAlignment.Left)
	label(rowFrame, desc, UDim2.new(0.7, 0, 0.35, 0), UDim2.fromOffset(24, 42), 14, MUTED, Enum.Font.GothamMedium, Enum.TextXAlignment.Left)
	local toggle = Instance.new("TextButton")
	toggle.Size = UDim2.fromOffset(76, 40)
	toggle.Position = UDim2.new(1, -100, 0.5, -20)
	toggle.BorderSizePixel = 0
	toggle.Text = ""
	toggle.AutoButtonColor = false
	toggle.Parent = rowFrame
	corner(toggle, 20)
	local knob = Instance.new("Frame")
	knob.Size = UDim2.fromOffset(32, 32)
	knob.BorderSizePixel = 0
	knob.BackgroundColor3 = CREAM
	knob.Parent = toggle
	corner(knob, 100)
	local function refresh()
		local on = settings[key]
		toggle.BackgroundColor3 = on and GREEN or Color3.fromRGB(70, 66, 84)
		tween(knob, 0.18, { Position = UDim2.fromOffset(on and 40 or 4, 4) })
	end
	knob.Position = UDim2.fromOffset(settings[key] and 40 or 4, 4)
	toggle.BackgroundColor3 = settings[key] and GREEN or Color3.fromRGB(70, 66, 84)
	addButtonFeel(toggle)
	toggle.MouseButton1Click:Connect(function()
		settings[key] = not settings[key]
		refresh()
		if onToggle then
			onToggle(settings[key])
		end
	end)
end
settingRow(0.04, "Music", "Lobby background music (coming soon — preference saved)", "Music", function(on)
	showToast(on and "Music: On" or "Music: Off", "Info")
end)
settingRow(0.26, "SFX", "Shooting, hit, and wave sounds (muted locally)", "Sfx", function(on)
	showToast(on and "SFX: On" or "SFX: Off", "Info")
end)
settingRow(0.48, "Damage Numbers", "Damage numbers that pop above enemies", "DamageNumbers")
label(settingsContent, "Controls: WASD move · Click to place · 1-6 pick tower · Space start wave · Esc cancel",
	UDim2.fromScale(0.9, 0.08), UDim2.fromScale(0.05, 0.74), 15, MUTED, Enum.Font.GothamBold)

-- Local SFX mute: newly created sounds are zeroed out while SFX is off
workspace.DescendantAdded:Connect(function(descendant)
	if descendant:IsA("Sound") and not settings.Sfx then
		descendant.Volume = 0
	end
end)

-- ===== NPC dialogue box =====
local dialoguePanel = panel(gui, UDim2.new(0.62, 0, 0, 158), UDim2.new(0.5, 0, 1, -24), Vector2.new(0.5, 1))
local dialogueConstraint = Instance.new("UISizeConstraint")
dialogueConstraint.MaxSize = Vector2.new(680, 158)
dialogueConstraint.MinSize = Vector2.new(320, 158)
dialogueConstraint.Parent = dialoguePanel
dialoguePanel.ZIndex = 15
dialoguePanel.Visible = false
local dialogueName = label(dialoguePanel, "", UDim2.new(0.7, 0, 0, 30), UDim2.fromOffset(24, 14), 21, GOLD, Enum.Font.GothamBlack, Enum.TextXAlignment.Left)
local dialogueRole = label(dialoguePanel, "", UDim2.new(0.7, 0, 0, 20), UDim2.fromOffset(24, 44), 13, TEAL, Enum.Font.GothamBold, Enum.TextXAlignment.Left)
local dialogueText = label(dialoguePanel, "", UDim2.new(1, -48, 0, 52), UDim2.fromOffset(24, 68), 18, CREAM, Enum.Font.GothamMedium, Enum.TextXAlignment.Left)
dialogueText.TextWrapped = true
dialogueText.TextYAlignment = Enum.TextYAlignment.Top
local dialogueNext, dialogueNextLabel = actionButton(dialoguePanel, "Next", 0, GREEN, Color3.fromRGB(24, 40, 26))
dialogueNext.Size = UDim2.fromOffset(150, 42)
dialogueNext.Position = UDim2.new(1, -174, 1, -56)
local dialogueClose, _ = actionButton(dialoguePanel, "Close", 0, PANEL_LIGHT, MUTED)
dialogueClose.Size = UDim2.fromOffset(100, 42)
dialogueClose.Position = UDim2.new(1, -286, 1, -56)

local dialogueLines = {}
local dialogueIndex = 1
local dialogueTyping = false
local function showDialogueLine()
	local line = dialogueLines[dialogueIndex]
	if not line then
		dialoguePanel.Visible = false
		return
	end
	dialogueNextLabel.Text = dialogueIndex >= #dialogueLines and "Got It" or "Next"
	-- Typewriter effect (utf8-safe)
	dialogueTyping = true
	dialogueText.Text = ""
	task.spawn(function()
		local shown = ""
		for _, code in utf8.codes(line) do
			if not dialogueTyping then
				return
			end
			shown ..= utf8.char(code)
			dialogueText.Text = shown
			task.wait(0.018)
		end
		dialogueTyping = false
	end)
end
dialogueNext.MouseButton1Click:Connect(function()
	if dialogueTyping then
		dialogueTyping = false
		dialogueText.Text = dialogueLines[dialogueIndex] or ""
		return
	end
	dialogueIndex += 1
	if dialogueIndex > #dialogueLines then
		dialoguePanel.Visible = false
	else
		showDialogueLine()
	end
end)
dialogueClose.MouseButton1Click:Connect(function()
	dialogueTyping = false
	dialoguePanel.Visible = false
end)
Remotes.NpcDialogue.OnClientEvent:Connect(function(data)
	if type(data) ~= "table" or type(data.Lines) ~= "table" then
		return
	end
	closeScreens()
	dialogueName.Text = data.Name or ""
	dialogueRole.Text = data.Role or ""
	dialogueLines = data.Lines
	dialogueIndex = 1
	dialoguePanel.Visible = true
	showDialogueLine()
end)

-- Server asks to open a screen (portal / tower showcase / level wall)
Remotes.OpenScreen.OnClientEvent:Connect(function(screenName: string, arg: any)
	if inMatch then
		return
	end
	if screenName == "Towers" and type(arg) == "string" and GameData.Towers[arg] then
		selectCollectionTower(arg)
	end
	openScreen(screenName)
end)

-- ===== Results screen: back-to-lobby button =====
local lobbyReturnBtn, _ = actionButton(endPanel, "Back to Lobby", 312, TEAL, Color3.fromRGB(18, 34, 34))
lobbyReturnBtn.Size = UDim2.fromOffset(280, 56)
lobbyReturnBtn.Position = UDim2.fromOffset(90, 312)
lobbyReturnBtn.MouseButton1Click:Connect(function()
	endPanel.Visible = false
	Remotes.ReturnToLobby:FireServer()
end)

-- ===== Lobby / match UI switching =====
local hintShownInMatch = false
local function setMatchUI(match: boolean, phase: string?)
	inMatch = match
	lobbyUI.Visible = not match
	hud.Visible = match
	hotbar.Visible = match
	speedButton.Visible = match
	modeButton.Visible = match
	waveButton.Visible = match and phase == "Lobby"
	if match then
		closeScreens()
		dialoguePanel.Visible = false
		if hint and hint.Parent and not hintShownInMatch then
			hintShownInMatch = true
			hint.Visible = true
			task.delay(14, function()
				if hint and hint.Parent then
					tween(hint, 0.6, { BackgroundTransparency = 1 })
					tween(hintLabel, 0.6, { TextTransparency = 1 })
					task.delay(0.7, function()
						if hint then hint:Destroy() end
					end)
				end
			end)
		end
	else
		selectTowerType(nil)
		closeTowerPanel()
		endPanel.Visible = false
		if hint and hint.Parent then
			hint.Visible = false
		end
	end
end
setMatchUI(false)

Remotes.GameState.OnClientEvent:Connect(function(s)
	local match = s.InMatchPlayers ~= nil and s.InMatchPlayers[player.UserId] == true
	if match ~= inMatch or (match and s.Phase == "Lobby") then
		setMatchUI(match, s.Phase)
	elseif match then
		waveButton.Visible = s.Phase == "Lobby"
	end
end)

-- Esc closes screens/dialogue (lobby)
UserInputService.InputBegan:Connect(function(input, processed)
	if processed or inMatch then
		return
	end
	if input.KeyCode == Enum.KeyCode.Escape then
		if openScreenName then
			closeScreens()
		elseif dialoguePanel.Visible then
			dialogueTyping = false
			dialoguePanel.Visible = false
		end
	end
end)

-- ===== Responsive scaling (mobile) =====
local hotbarScale = Instance.new("UIScale")
hotbarScale.Parent = hotbar
local function applyResponsive()
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local width = camera.ViewportSize.X
	hotbarScale.Scale = math.clamp(width / 780, 0.52, 1)
	menuScale.Scale = math.clamp(width / 1150, 0.68, 1)
end
if workspace.CurrentCamera then
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(applyResponsive)
end
applyResponsive()

Remotes.RequestSync:FireServer()

print("[Client] Cafeteria Defense UI ready")
