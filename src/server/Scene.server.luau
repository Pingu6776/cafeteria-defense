-- Scene.server.luau — cafeteria scene build (hand-built entirely from Parts)
-- Richness recipe: silhouette → trim → small palette → checkerboard floor → edge props that tell a story → landmark (giant apple-fork statue)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameData = require(Shared:WaitForChild("GameData"))
local ModelBuilder = require(Shared:WaitForChild("ModelBuilder"))
local P = ModelBuilder.Part

local scene = Instance.new("Folder")
scene.Name = "Cafeteria"
scene.Parent = workspace

local CREAM_WALL = Color3.fromRGB(242, 232, 214)
local TEAL = Color3.fromRGB(62, 150, 148)
local TEAL_DARK = Color3.fromRGB(44, 112, 112)
local WOOD = Color3.fromRGB(168, 118, 76)
local WOOD_DARK = Color3.fromRGB(128, 86, 54)
local RED = Color3.fromRGB(205, 60, 55)
local CHARCOAL = Color3.fromRGB(52, 50, 64)
local SILVER = Color3.fromRGB(205, 210, 218)
local GOLD = Color3.fromRGB(255, 196, 64)

local function box(name, sx, sy, sz, x, y, z, color, material, ry)
	local cf = CFrame.new(x, y, z)
	if ry then
		cf = cf * CFrame.Angles(0, math.rad(ry), 0)
	end
	return P(scene, name, Vector3.new(sx, sy, sz), cf, color, material)
end

local function noShadow(p: Part): Part
	p.CastShadow = false
	return p
end

-- ===== Lighting & atmosphere =====
Lighting.Technology = Enum.Technology.Future
Lighting.ClockTime = 15.2
Lighting.Brightness = 2.6
Lighting.ExposureCompensation = 0.15
Lighting.Ambient = Color3.fromRGB(88, 82, 78)
Lighting.OutdoorAmbient = Color3.fromRGB(150, 145, 135)
Lighting.EnvironmentDiffuseScale = 0.9
Lighting.EnvironmentSpecularScale = 0.7
Lighting.ShadowSoftness = 0.35
Lighting.GlobalShadows = true

local atmosphere = Instance.new("Atmosphere")
atmosphere.Density = 0.22
atmosphere.Offset = 0.35
atmosphere.Haze = 0.6
atmosphere.Glare = 0.15
atmosphere.Color = Color3.fromRGB(255, 244, 224)
atmosphere.Decay = Color3.fromRGB(214, 196, 170)
atmosphere.Parent = Lighting

local cc = Instance.new("ColorCorrectionEffect")
cc.Contrast = 0.12
cc.Saturation = 0.14
cc.TintColor = Color3.fromRGB(255, 246, 232)
cc.Parent = Lighting

local bloom = Instance.new("BloomEffect")
bloom.Intensity = 0.35
bloom.Size = 18
bloom.Threshold = 1.25
bloom.Parent = Lighting

local sunRays = Instance.new("SunRaysEffect")
sunRays.Intensity = 0.04
sunRays.Spread = 0.7
sunRays.Parent = Lighting

-- ===== Floor: checkerboard tiles =====
box("FloorBase", 132, 2, 92, 0, -0.88, 0, Color3.fromRGB(120, 116, 110), Enum.Material.Concrete)
for gx = -15, 15 do
	for gz = -10, 10 do
		local light = (gx + gz) % 2 == 0
		local tile = box("Tile", 4, 0.18, 4, gx * 4, 0.09, gz * 4,
			light and Color3.fromRGB(238, 230, 214) or Color3.fromRGB(196, 214, 208),
			Enum.Material.SmoothPlastic)
		noShadow(tile)
	end
end

-- ===== Path: red carpet + gold trim + direction arrows =====
local pts = GameData.PathPoints
for i = 1, #pts - 1 do
	local a, b = pts[i], pts[i + 1]
	local mid = (a + b) / 2
	local len = (b - a).Magnitude
	local horizontal = math.abs(b.X - a.X) > math.abs(b.Z - a.Z)
	local sx = horizontal and len + 7 or 7
	local sz = horizontal and 7 or len + 7
	noShadow(box("PathCarpet", sx, 0.3, sz, mid.X, 0.2, mid.Z, Color3.fromRGB(168, 44, 48), Enum.Material.Fabric))
	-- Gold trim strips
	if horizontal then
		noShadow(box("PathTrim", sx, 0.34, 0.45, mid.X, 0.22, mid.Z - 3.3, GOLD, Enum.Material.Metal))
		noShadow(box("PathTrim", sx, 0.34, 0.45, mid.X, 0.22, mid.Z + 3.3, GOLD, Enum.Material.Metal))
	else
		noShadow(box("PathTrim", 0.45, 0.34, sz, mid.X - 3.3, 0.22, mid.Z, GOLD, Enum.Material.Metal))
		noShadow(box("PathTrim", 0.45, 0.34, sz, mid.X + 3.3, 0.22, mid.Z, GOLD, Enum.Material.Metal))
	end
	-- Arrows (wedges)
	local dir = (b - a).Unit
	local steps = math.floor(len / 12)
	for s = 1, steps do
		local pos = a + dir * (s * 12)
		local arrow = P(scene, "PathArrow", Vector3.new(2.4, 0.36, 2.4),
			CFrame.lookAt(Vector3.new(pos.X, 0.24, pos.Z), Vector3.new(pos.X + dir.X, 0.24, pos.Z + dir.Z))
				* CFrame.Angles(0, math.rad(180), 0),
			Color3.fromRGB(255, 220, 130), Enum.Material.Neon, Enum.PartType.Wedge)
		noShadow(arrow)
	end
end

-- ===== Walls: cream wall + teal wainscot + skirting + cornice =====
local WALL_H = 17
local function wallRun(name, sx, sz, x, z)
	box(name, sx, WALL_H, sz, x, WALL_H / 2, z, CREAM_WALL)
	-- Wainscot (lower teal tile band)
	local inward = 0.55
	if sx > sz then
		local iz = z > 0 and z - inward or z + inward
		noShadow(box(name .. "Wainscot", sx, 5.2, 0.5, x, 2.6, iz, TEAL, Enum.Material.SmoothPlastic))
		noShadow(box(name .. "Skirting", sx, 0.8, 0.65, x, 0.4, iz, TEAL_DARK))
		noShadow(box(name .. "Cornice", sx, 1.1, 0.8, x, WALL_H - 0.55, iz, WOOD_DARK, Enum.Material.Wood))
		noShadow(box(name .. "TrimLine", sx, 0.35, 0.6, x, 5.35, iz, GOLD, Enum.Material.Metal))
	else
		local ix = x > 0 and x - inward or x + inward
		noShadow(box(name .. "Wainscot", 0.5, 5.2, sz, ix, 2.6, z, TEAL, Enum.Material.SmoothPlastic))
		noShadow(box(name .. "Skirting", 0.65, 0.8, sz, ix, 0.4, z, TEAL_DARK))
		noShadow(box(name .. "Cornice", 0.8, 1.1, sz, ix, WALL_H - 0.55, z, WOOD_DARK, Enum.Material.Wood))
		noShadow(box(name .. "TrimLine", 0.6, 0.35, sz, ix, 5.35, z, GOLD, Enum.Material.Metal))
	end
end
wallRun("WallNorth", 132, 2, 0, -44)
wallRun("WallSouth", 132, 2, 0, 44)
wallRun("WallEast", 2, 92, 64, 0)
-- West wall leaves an entrance doorway (10 wide at z=-26)
wallRun("WallWestA", 2, 26, -64, -33)
wallRun("WallWestB", 2, 58, -64, 15)
box("DoorLintel", 2, 7, 12, -64, 13.5, -26, CREAM_WALL)

-- Entrance double doors (open) + frame + sign
for _, side in { -1, 1 } do
	local door = box("EntranceDoor", 0.35, 9.5, 4.6, -62.5, 4.75, -26 + side * 4.6, TEAL_DARK, Enum.Material.Wood, side * 38)
	door.CanCollide = true
	local win = box("DoorWindow", 0.4, 3.2, 2.6, -62.5, 6.6, -26 + side * 4.6, Color3.fromRGB(180, 225, 245), Enum.Material.Glass, side * 38)
	win.Transparency = 0.35
	noShadow(win)
end
box("DoorFrameTop", 1.2, 1.2, 12.5, -63.4, 10.1, -26, WOOD_DARK, Enum.Material.Wood)
for _, side in { -1, 1 } do
	box("DoorFrameSide", 1.2, 10.4, 1.2, -63.4, 5.2, -26 + side * 5.7, WOOD_DARK, Enum.Material.Wood)
end

local function signBoard(name, sx, sy, x, y, z, ry, bg, text, textColor, textSize)
	local board = box(name, sx, sy, 0.4, x, y, z, bg, Enum.Material.Wood, ry)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Back -- boards are rotated to face viewers with +Z
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.Parent = board
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = textColor
	label.Font = Enum.Font.GothamBlack
	label.TextSize = textSize or 64
	label.TextScaled = true
	label.Parent = gui
	return board
end

signBoard("EntranceSign", 15, 3.2, -62.6, 12.3, -26, 90, RED, "CAFETERIA", Color3.fromRGB(255, 240, 210))
signBoard("ForkLimitSign", 17, 3.4, 0, 13.6, -42.6, 0, CHARCOAL, "Principal's notice: One fork per person!", Color3.fromRGB(255, 215, 90))
signBoard("MenuBoard", 15, 6.5, -34, 10.5, -42.6, 0, Color3.fromRGB(44, 66, 58),
	"TODAY\'S MENU\nApple fork … Free\nHot soup … Free\nSecond fork … Confiscated", Color3.fromRGB(235, 245, 235))
signBoard("MenuBoard2", 15, 6.5, 34, 10.5, 42.6, 180, Color3.fromRGB(44, 66, 58),
	"REMEMBER:\nF STUDENTS\nARE INVENTORS", Color3.fromRGB(255, 225, 150))

-- ===== Windows (north-wall clerestory + frames + fake light shafts) =====
for i = -2, 2 do
	local x = i * 24
	local glass = box("Window", 13, 6.5, 0.35, x, 11.5, -42.8, Color3.fromRGB(190, 230, 250), Enum.Material.Glass)
	glass.Transparency = 0.3
	noShadow(glass)
	box("WindowFrameT", 13.8, 0.7, 0.6, x, 14.95, -42.7, WOOD_DARK, Enum.Material.Wood)
	box("WindowFrameB", 13.8, 0.7, 0.6, x, 8.05, -42.7, WOOD_DARK, Enum.Material.Wood)
	for _, sx in { -6.6, 0, 6.6 } do
		box("WindowMullion", 0.55, 6.5, 0.55, x + sx, 11.5, -42.7, WOOD_DARK, Enum.Material.Wood)
	end
	if i % 2 == 0 then
		local shaft = P(scene, "LightShaft", Vector3.new(11, 0.2, 26),
			CFrame.new(x, 6.5, -31) * CFrame.Angles(math.rad(24), 0, 0),
			Color3.fromRGB(255, 240, 200), Enum.Material.Neon)
		shaft.Transparency = 0.88
		noShadow(shaft)
	end
end

-- ===== Ceiling beams + pendant lamps =====
for i = -2, 2 do
	box("CeilingBeam", 128, 1.4, 1.8, 0, WALL_H - 0.2, i * 18, WOOD_DARK, Enum.Material.Wood)
end
local lampPositions = {}
for ix = -2, 2 do
	for iz = -1, 1 do
		table.insert(lampPositions, { ix * 24, iz * 24 })
	end
end
for idx, pos in lampPositions do
	local x, z = pos[1], pos[2]
	noShadow(box("LampCord", 0.14, 3.4, 0.14, x, WALL_H - 1.9, z, CHARCOAL))
	local shade = P(scene, "LampShade", Vector3.new(2.6, 3.4, 3.4),
		CFrame.new(x, WALL_H - 4.1, z) * CFrame.Angles(0, 0, math.rad(90)),
		TEAL_DARK, Enum.Material.Metal, Enum.PartType.Cylinder)
	shade.CastShadow = false
	local bulb = P(scene, "LampBulb", Vector3.new(1.1, 1.1, 1.1),
		CFrame.new(x, WALL_H - 4.9, z), Color3.fromRGB(255, 226, 160), Enum.Material.Neon, Enum.PartType.Ball)
	bulb.CastShadow = false
	if idx % 3 == 1 then
		local light = Instance.new("PointLight")
		light.Color = Color3.fromRGB(255, 222, 170)
		light.Brightness = 0.85
		light.Range = 34
		light.Shadows = idx == 1
		light.Parent = bulb
	end
end

-- ===== Serving counters (high-ground zones) =====
for _, zone in GameData.HillZones do
	local cx = (zone.MinX + zone.MaxX) / 2
	local cz = (zone.MinZ + zone.MaxZ) / 2
	local w = zone.MaxX - zone.MinX + 4
	-- Counter body + stainless top (top surface = Hill TopY)
	box("CounterBody", w, zone.TopY - 0.5, 5.4, cx, (zone.TopY - 0.5) / 2, cz, TEAL_DARK, Enum.Material.Metal)
	box("CounterTop", w + 1, 0.5, 6.2, cx, zone.TopY - 0.25, cz, SILVER, Enum.Material.Metal)
	noShadow(box("CounterStripe", w, 0.5, 0.3, cx, 1.1, cz + (cz < 0 and 2.85 or -2.85), GOLD, Enum.Material.Metal))
	-- Food warming wells (glowing soup surface) + tray stacks
	for i = -2, 2 do
		local fx = cx + i * 10
		box("FoodWell", 6.5, 0.4, 3.6, fx, zone.TopY + 0.05, cz + (cz < 0 and 1.6 or -1.6), CHARCOAL, Enum.Material.Metal)
		noShadow(box("FoodSurface", 5.9, 0.25, 3.0, fx, zone.TopY + 0.28, cz + (cz < 0 and 1.6 or -1.6),
			i % 2 == 0 and Color3.fromRGB(255, 150, 60) or Color3.fromRGB(120, 200, 110), Enum.Material.Neon))
	end
	-- Glass sneeze guard (end posts + slanted glass)
	for _, sx in { -w / 2 + 1, w / 2 - 1 } do
		box("SneezePost", 0.35, 3.4, 0.35, cx + sx, zone.TopY + 1.7, cz, SILVER, Enum.Material.Metal)
	end
	local guard = box("SneezeGuard", w - 2, 3.0, 0.18, cx, zone.TopY + 2.2, cz, Color3.fromRGB(200, 235, 250), Enum.Material.Glass)
	guard.Transparency = 0.55
	noShadow(guard)
	-- Counter sign
	signBoard("CounterSign", 13, 2.2, cx, zone.TopY + 4.6, cz, cz < 0 and 0 or 180,
		RED, "SERVING AREA · SNIPER HIGH GROUND", Color3.fromRGB(255, 240, 210))
end

-- ===== Dining table clusters (decor + blocked zones) =====
local function diningTable(cx, cz, ry)
	local g = Instance.new("Model")
	g.Name = "DiningTable"
	g.Parent = scene
	local base = CFrame.new(cx, 0, cz) * CFrame.Angles(0, math.rad(ry), 0)
	P(g, "TableTop", Vector3.new(9, 0.45, 4.4), base * CFrame.new(0, 2.9, 0), WOOD, Enum.Material.WoodPlanks)
	P(g, "TableEdge", Vector3.new(9.3, 0.3, 4.7), base * CFrame.new(0, 2.62, 0), WOOD_DARK, Enum.Material.Wood)
	for _, sx in { -4, 4 } do
		for _, sz in { -1.8, 1.8 } do
			P(g, "TableLeg", Vector3.new(0.45, 2.7, 0.45), base * CFrame.new(sx, 1.35, sz), CHARCOAL, Enum.Material.Metal)
		end
	end
	for _, sz in { -3.4, 3.4 } do
		P(g, "Bench", Vector3.new(8.4, 0.4, 1.5), base * CFrame.new(0, 1.7, sz), WOOD, Enum.Material.WoodPlanks)
		for _, sx in { -3.6, 3.6 } do
			P(g, "BenchLeg", Vector3.new(0.4, 1.6, 1.2), base * CFrame.new(sx, 0.8, sz), CHARCOAL, Enum.Material.Metal)
		end
	end
	-- Trays, milk cartons and apples on the tables
	for i = -1, 1 do
		local px = i * 2.8
		P(g, "Tray", Vector3.new(1.9, 0.14, 1.4), base * CFrame.new(px, 3.2, (i % 2) * 1.6 - 0.8), Color3.fromRGB(240, 120, 60))
		local a = ModelBuilder.Apple(g, Vector3.zero, 0.75, Color3.fromRGB(226, 48, 48))
		a:PivotTo(base * CFrame.new(px - 0.45, 3.65, (i % 2) * 1.6 - 0.8))
		P(g, "MilkBox", Vector3.new(0.62, 0.95, 0.62), base * CFrame.new(px + 0.55, 3.75, (i % 2) * 1.6 - 0.8), Color3.fromRGB(250, 243, 228))
		P(g, "MilkStripe", Vector3.new(0.66, 0.32, 0.66), base * CFrame.new(px + 0.55, 3.5, (i % 2) * 1.6 - 0.8), Color3.fromRGB(90, 170, 240))
	end
	-- Little fork on the table (evidence a player left behind)
	ModelBuilder.Fork(g, base * CFrame.new(1.4, 3.3, 0.9) * CFrame.Angles(math.rad(90), 0, math.rad(35)), 0.55, SILVER)
	return g
end
diningTable(-46, -10, 0)
diningTable(-46, 10, 0)
diningTable(49, -8, 90)
diningTable(49, 8, 90)
diningTable(0, 0, 0)

-- ===== Center landmark: giant apple-fork statue =====
do
	local g = Instance.new("Model")
	g.Name = "AppleForkStatue"
	g.Parent = scene
	P(g, "Pedestal", Vector3.new(7, 1.6, 7), CFrame.new(0, 0.8, 0), CHARCOAL, Enum.Material.Concrete)
	P(g, "PedestalTrim", Vector3.new(7.5, 0.45, 7.5), CFrame.new(0, 1.7, 0), GOLD, Enum.Material.Metal)
	for i = 1, 5 do
		local a = (i / 5) * math.pi * 2 + 0.3
		ModelBuilder.Fork(g, CFrame.new(math.cos(a) * 2.1, 3.6, math.sin(a) * 2.1) * CFrame.Angles(math.rad(180), -a, 0), 1.5, SILVER)
	end
	local bigApple = ModelBuilder.Apple(g, Vector3.zero, 6.2, Color3.fromRGB(226, 48, 48))
	bigApple:PivotTo(CFrame.new(0, 6.6, 0))
	for _, sx in { -1.15, 1.15 } do
		P(g, "StatueEye", Vector3.new(1.25, 1.25, 1.25), CFrame.new(sx, 7.2, 2.8), Color3.fromRGB(250, 243, 228), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
		P(g, "StatuePupil", Vector3.new(0.6, 0.6, 0.6), CFrame.new(sx, 7.2, 3.4), Color3.fromRGB(38, 36, 46), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
	end
	local plaque = P(g, "Plaque", Vector3.new(6.4, 1.5, 0.35), CFrame.new(0, 1.0, 3.65), GOLD, Enum.Material.Metal)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Back -- boards are rotated to face viewers with +Z
	gui.PixelsPerStud = 40
	gui.Parent = plaque
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = "F STUDENTS ARE INVENTORS"
	label.TextColor3 = Color3.fromRGB(60, 40, 10)
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.Parent = gui
	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(255, 230, 190)
	light.Brightness = 0.7
	light.Range = 26
	light.Shadows = false
	local anchor = P(g, "StatueLight", Vector3.new(0.3, 0.3, 0.3), CFrame.new(0, 11, 4), GOLD)
	anchor.Transparency = 1
	light.Parent = anchor
end

-- ===== Fork Vault (defense core, end of the path) =====
do
	local g = Instance.new("Model")
	g.Name = "ForkVault"
	g.Parent = scene
	local vx, vz = 54, 26
	P(g, "VaultBody", Vector3.new(9, 11, 11), CFrame.new(vx, 5.5, vz), Color3.fromRGB(74, 78, 92), Enum.Material.Metal)
	P(g, "VaultRoof", Vector3.new(10, 1.2, 12), CFrame.new(vx, 11.6, vz), CHARCOAL, Enum.Material.Metal)
	-- Round vault door (faces -X toward the path)
	local door = P(g, "VaultDoor", Vector3.new(1.1, 7.6, 7.6), CFrame.new(vx - 4.6, 5.2, vz), SILVER, Enum.Material.Metal, Enum.PartType.Cylinder)
	door.CastShadow = true
	P(g, "VaultDoorRing", Vector3.new(0.7, 6.2, 6.2), CFrame.new(vx - 5.2, 5.2, vz), GOLD, Enum.Material.Metal, Enum.PartType.Cylinder)
	-- Wheel handle
	P(g, "VaultWheel", Vector3.new(0.5, 3.4, 3.4), CFrame.new(vx - 5.8, 5.2, vz), CHARCOAL, Enum.Material.Metal, Enum.PartType.Cylinder)
	for i = 0, 3 do
		local a = math.rad(i * 90 + 45)
		P(g, "VaultSpoke", Vector3.new(0.35, 3.6, 0.35),
			CFrame.new(vx - 5.85, 5.2, vz) * CFrame.Angles(a, 0, 0), GOLD, Enum.Material.Metal)
	end
	P(g, "VaultHub", Vector3.new(0.9, 0.9, 0.9), CFrame.new(vx - 5.9, 5.2, vz), GOLD, Enum.Material.Metal, Enum.PartType.Ball)
	-- Gold fork relief on the door + neon trim strips
	ModelBuilder.Fork(g, CFrame.new(vx - 6.1, 8.6, vz) * CFrame.Angles(0, math.rad(-90), 0), 1.0, GOLD)
	for _, sz in { -5.2, 5.2 } do
		local strip = P(g, "VaultNeon", Vector3.new(0.3, 10.6, 0.3), CFrame.new(vx - 4.4, 5.5, vz + sz), Color3.fromRGB(90, 255, 170), Enum.Material.Neon)
		strip.CastShadow = false
	end
	signBoard("VaultSign", 11, 2.6, vx - 1, 13.6, vz, -90, CHARCOAL, "FORK VAULT", GOLD)
end

-- ===== Kitchen corner (east): stoves, big pots, shelves, fridge =====
do
	local g = Instance.new("Model")
	g.Name = "Kitchen"
	g.Parent = scene
	-- Stove row
	for i = 0, 2 do
		local z = -12 + i * 9
		P(g, "Stove", Vector3.new(4.5, 3.4, 6.5), CFrame.new(59.5, 1.7, z), SILVER, Enum.Material.Metal)
		for _, dz in { -1.7, 1.7 } do
			P(g, "Burner", Vector3.new(0.3, 1.9, 1.9), CFrame.new(59.5, 3.55, z + dz) * CFrame.Angles(0, 0, math.rad(90)), CHARCOAL, Enum.Material.Metal, Enum.PartType.Cylinder)
		end
		P(g, "PotOnStove", Vector3.new(2.4, 2.6, 2.6), CFrame.new(59.5, 4.9, z - 1.7) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(60, 58, 72), Enum.Material.Metal, Enum.PartType.Cylinder)
		local soupTop = P(g, "PotSoup", Vector3.new(0.25, 2.3, 2.3), CFrame.new(59.5, 6.2, z - 1.7) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(255, 150, 60), Enum.Material.Neon, Enum.PartType.Cylinder)
		soupTop.CastShadow = false
	end
	-- Fridge
	P(g, "Fridge", Vector3.new(4.2, 9.5, 5), CFrame.new(59.8, 4.75, 16), Color3.fromRGB(225, 232, 238), Enum.Material.Metal)
	P(g, "FridgeDoorLine", Vector3.new(0.2, 0.25, 4.6), CFrame.new(57.65, 6.4, 16), CHARCOAL)
	P(g, "FridgeHandle", Vector3.new(0.25, 2.6, 0.3), CFrame.new(57.6, 5.2, 14.2), SILVER, Enum.Material.Metal)
	local fridgeApple = ModelBuilder.Apple(g, Vector3.zero, 1.3, Color3.fromRGB(226, 48, 48))
	fridgeApple:PivotTo(CFrame.new(57.5, 8.2, 16) * CFrame.Angles(0, math.rad(-90), 0))
	-- Shelves + cans/boxes
	for level = 0, 2 do
		P(g, "Shelf", Vector3.new(3.4, 0.3, 14), CFrame.new(60, 2.2 + level * 3, -30), WOOD_DARK, Enum.Material.Wood)
		for i = 0, 5 do
			local canColor = ({ RED, TEAL, GOLD, Color3.fromRGB(120, 200, 110) })[(i + level) % 4 + 1]
			P(g, "Can", Vector3.new(1.15, 1.5, 1.15), CFrame.new(60, 3.15 + level * 3, -35.5 + i * 2.3) * CFrame.Angles(0, 0, math.rad(90)), canColor, Enum.Material.Metal, Enum.PartType.Cylinder)
		end
	end
	for _, sx in { -36.8, -23.2 } do
		P(g, "ShelfPost", Vector3.new(3.2, 9.6, 0.4), CFrame.new(60, 4.8, sx), WOOD_DARK, Enum.Material.Wood)
	end
	-- Crate stack
	for i, pos in { { 52, 1.6, -34 }, { 55.5, 1.6, -33 }, { 53.8, 4.6, -33.6 } } do
		P(g, "Crate", Vector3.new(3.2, 3.2, 3.2), CFrame.new(pos[1], pos[2], pos[3]) * CFrame.Angles(0, math.rad(i * 14), 0), Color3.fromRGB(196, 158, 110), Enum.Material.Wood)
		P(g, "CrateTape", Vector3.new(3.3, 0.5, 0.7), CFrame.new(pos[1], pos[2] + 1.35, pos[3]) * CFrame.Angles(0, math.rad(i * 14), 0), Color3.fromRGB(170, 132, 88))
	end
end

-- ===== Wall decor: posters, clock, trophy case, plants =====
local function poster(x, y, z, ry, bg, text, fg)
	signBoard("Poster", 6.5, 8.5, x, y, z, ry, bg, text, fg)
end
poster(-20, 10.5, 42.6, 180, Color3.fromRGB(250, 243, 228), "WASH HANDS\nBEFORE EATING!", TEAL_DARK)
poster(20, 10.5, 42.6, 180, RED, "NO\nPLAYING WITH FOOD\n(forks excepted)", Color3.fromRGB(255, 240, 210))
poster(-62.6, 10.5, 8, 90, TEAL, "QUEUE HERE\nFOR FOOD\n→", Color3.fromRGB(255, 255, 255))
poster(-62.6, 10.5, -12, 90, Color3.fromRGB(250, 243, 228), "TODAY\'S SPECIAL\nAPPLE FORK", RED)

-- Clock (south wall)
do
	local clock = P(scene, "Clock", Vector3.new(0.5, 5.2, 5.2), CFrame.new(0, 13.8, 42.7) * CFrame.Angles(0, math.rad(90), 0), CREAM_WALL, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
	clock.CastShadow = false
	P(scene, "ClockRim", Vector3.new(0.4, 5.7, 5.7), CFrame.new(0, 13.8, 42.85) * CFrame.Angles(0, math.rad(90), 0), CHARCOAL, Enum.Material.Metal, Enum.PartType.Cylinder)
	P(scene, "ClockHour", Vector3.new(0.18, 1.7, 0.18), CFrame.new(0, 14.35, 42.35) * CFrame.Angles(0, 0, math.rad(-50)), CHARCOAL)
	P(scene, "ClockMinute", Vector3.new(0.14, 2.3, 0.14), CFrame.new(0, 14.6, 42.35) * CFrame.Angles(0, 0, math.rad(35)), RED)
end

-- Potted plants (corners)
for _, pos in { { -58, -38 }, { -58, 38 }, { 58, -38 }, { -58, 20 } } do
	local pot = P(scene, "PlantPot", Vector3.new(2.6, 3.0, 3.0), CFrame.new(pos[1], 1.3, pos[2]) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(190, 100, 70), Enum.Material.Concrete, Enum.PartType.Cylinder)
	pot.CastShadow = true
	for i = 1, 6 do
		local a = i * 1.05
		local leafBall = P(scene, "PlantLeaf", Vector3.new(1.7, 1.7, 1.7),
			CFrame.new(pos[1] + math.cos(a) * 0.9, 3.6 + (i % 3) * 0.55, pos[2] + math.sin(a) * 0.9),
			Color3.fromRGB(70, 160, 85), Enum.Material.Grass, Enum.PartType.Ball)
		leafBall.CastShadow = false
	end
end

-- Trash bins + recycling bin
for _, pos in { { -56, -18, CHARCOAL }, { -56, -14.5, TEAL }, { 40, 36, CHARCOAL } } do
	P(scene, "TrashBin", Vector3.new(3.0, 3.4, 3.4), CFrame.new(pos[1], 1.7, pos[2]) * CFrame.Angles(0, 0, math.rad(90)), pos[3], Enum.Material.Metal, Enum.PartType.Cylinder)
	P(scene, "TrashRim", Vector3.new(0.4, 3.7, 3.7), CFrame.new(pos[1], 3.5, pos[2]) * CFrame.Angles(0, 0, math.rad(90)), SILVER, Enum.Material.Metal, Enum.PartType.Cylinder)
end

-- Spawn point (west open area, facing the path)
local spawn = Instance.new("SpawnLocation")
spawn.Name = "MapSpawn"
spawn.Enabled = false -- Main.server enables this only during a match
spawn.Size = Vector3.new(10, 1, 10)
spawn.CFrame = CFrame.new(-52, 0.5, 26)
spawn.Color = TEAL
spawn.Material = Enum.Material.SmoothPlastic
spawn.Anchored = true
spawn.CanCollide = true
spawn.Neutral = true
spawn.AllowTeamChangeOnTouch = false
spawn.Duration = 0
spawn.Parent = scene
signBoard("SpawnSign", 12, 2.6, -52, 6.5, 32.5, 180, TEAL_DARK, "DEFENDER RALLY POINT", Color3.fromRGB(255, 255, 255))

-- Floating dust in the air (atmosphere particles)
do
	local anchor = box("DustAnchor", 1, 1, 1, 0, 9, 0, CHARCOAL)
	anchor.Transparency = 1
	noShadow(anchor)
	local dust = Instance.new("ParticleEmitter")
	dust.Color = ColorSequence.new(Color3.fromRGB(255, 240, 210))
	dust.Size = NumberSequence.new(0.14)
	dust.Transparency = NumberSequence.new(0.72)
	dust.Lifetime = NumberRange.new(6, 10)
	dust.Rate = 14
	dust.Speed = NumberRange.new(0.4, 0.9)
	dust.SpreadAngle = Vector2.new(180, 180)
	dust.LightEmission = 0.6
	dust.Parent = anchor
end

-- ===== Structural collision: floor/walls/counters/tables/vault etc. are standable & blocking; decor stays non-collidable =====
local STRUCTURAL = {
	"FloorBase", "Wall", "DoorLintel", "EntranceDoor", "CounterBody", "CounterTop",
	"TableTop", "Bench", "Pedestal", "VaultBody", "VaultRoof", "Stove", "Fridge",
	"Shelf", "Crate", "PlantPot", "TrashBin", "FoodWell",
}
for _, d in scene:GetDescendants() do
	if d:IsA("BasePart") then
		for _, prefix in STRUCTURAL do
			if d.Name:sub(1, #prefix) == prefix then
				d.CanCollide = true
				d.CanQuery = true
				break
			end
		end
	end
end

print("[Scene] Cafeteria built:", #scene:GetDescendants(), "instances")
