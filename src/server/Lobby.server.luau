-- Lobby.server.luau — Cafeteria lobby (spawn point / tower showcase / PLAY portal / NPCs)
-- On the east side of the map at X=400, completely separate from the match map (at the origin); all Parts are self-built, no external assets.
-- Structural parts have CanCollide=true; decor is non-collidable. The spawn point is the static LobbySpawn in project.json,
-- so even if this script errors, players land on the static safety floor.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Shared = ReplicatedStorage:WaitForChild("Shared", 10)
local GameData = require(Shared:WaitForChild("GameData", 10))
local ModelBuilder = require(Shared:WaitForChild("ModelBuilder", 10))
local P = ModelBuilder.Part

local Remotes = ReplicatedStorage:WaitForChild("Remotes", 10)
local NpcDialogue = Remotes:WaitForChild("NpcDialogue", 10)
local OpenScreen = Remotes:WaitForChild("OpenScreen", 10)

local CX = 400 -- lobby center X
local WALL_H = 18
local lobby = Instance.new("Folder")
lobby.Name = "Lobby"
lobby.Parent = workspace

-- Palette (matches the match map, with warmer accents and material contrast)
local CREAM_WALL = Color3.fromRGB(246, 236, 218)
local CREAM = Color3.fromRGB(250, 243, 228)
local CREAM_WARM = Color3.fromRGB(234, 220, 196)
local TEAL = Color3.fromRGB(62, 150, 148)
local TEAL_DARK = Color3.fromRGB(44, 112, 112)
local TEAL_DEEP = Color3.fromRGB(30, 82, 84)
local SAGE = Color3.fromRGB(132, 186, 170)
local WOOD = Color3.fromRGB(168, 118, 76)
local WOOD_WARM = Color3.fromRGB(190, 138, 88)
local WOOD_DARK = Color3.fromRGB(124, 82, 50)
local RED = Color3.fromRGB(205, 60, 55)
local RED_DARK = Color3.fromRGB(168, 44, 48)
local BURGUNDY = Color3.fromRGB(126, 32, 38)
local CHARCOAL = Color3.fromRGB(52, 50, 64)
local SLATE_STONE = Color3.fromRGB(74, 74, 88)
local SILVER = Color3.fromRGB(205, 210, 218)
local GOLD = Color3.fromRGB(255, 196, 64)
local BRASS = Color3.fromRGB(222, 174, 68)
local COPPER = Color3.fromRGB(196, 118, 72)
local APPLE_RED = Color3.fromRGB(226, 48, 48)
local WARM_BULB = Color3.fromRGB(255, 226, 165)

-- box: collidable by default (structural); pass collide=false for decor
local function box(name, sx, sy, sz, x, y, z, color, material, ry, collide)
	local cf = CFrame.new(CX + x, y, z)
	if ry then
		cf = cf * CFrame.Angles(0, math.rad(ry), 0)
	end
	return P(lobby, name, Vector3.new(sx, sy, sz), cf, color, material, nil, collide ~= false)
end

local function decor(name, sx, sy, sz, x, y, z, color, material, ry)
	return box(name, sx, sy, sz, x, y, z, color, material, ry, false)
end

local function partCF(parent, name, sx, sy, sz, cf, color, material, shape, collide)
	return P(parent, name, Vector3.new(sx, sy, sz), cf, color, material, shape, collide == true)
end

local function cyl(name, height, diameter, x, y, z, color, material, collide)
	return P(lobby, name, Vector3.new(height, diameter, diameter),
		CFrame.new(CX + x, y, z) * CFrame.Angles(0, 0, math.rad(90)),
		color, material, Enum.PartType.Cylinder, collide == true)
end

local function ball(name, diameter, x, y, z, color, material)
	return P(lobby, name, Vector3.new(diameter, diameter, diameter),
		CFrame.new(CX + x, y, z), color, material, Enum.PartType.Ball, false)
end

local function sign(name, sx, sy, x, y, z, ry, bg, text, fg, material)
	return ModelBuilder.SignBoard(lobby, name, Vector3.new(sx, sy, 0.4),
		CFrame.new(CX + x, y, z) * CFrame.Angles(0, math.rad(ry), 0), bg, text, fg, material)
end

local function prompt(parent: Instance, action: string, object: string, dist: number): ProximityPrompt
	local pr = Instance.new("ProximityPrompt")
	pr.ActionText = action
	pr.ObjectText = object
	pr.HoldDuration = 0
	pr.MaxActivationDistance = dist or 11
	pr.RequiresLineOfSight = false
	pr.Parent = parent
	return pr
end

local function addLight(parent: Instance, lightType: string, color: Color3, brightness: number, range: number, shadows: boolean?, angle: number?)
	local light
	if lightType == "Spot" then
		light = Instance.new("SpotLight")
		light.Face = Enum.NormalId.Bottom
		light.Angle = angle or 65
	else
		light = Instance.new("PointLight")
	end
	light.Color = color
	light.Brightness = brightness
	light.Range = range
	light.Shadows = shadows == true
	light.Parent = parent
	return light
end

-- Framed sign with wooden border, brass corner pins, and optional overhead picture lamp
local function framedSign(name, sx, sy, x, y, z, ry, bg, text, fg, frameColor, hasLamp)
	local g = Instance.new("Model")
	g.Name = name .. "_Framed"
	g.Parent = lobby
	local base = CFrame.new(CX + x, y, z) * CFrame.Angles(0, math.rad(ry), 0)
	local board = ModelBuilder.SignBoard(g, name, Vector3.new(sx, sy, 0.36), base, bg, text, fg)
	board.CanCollide = false
	board.CanQuery = false
	local fc = frameColor or WOOD_DARK
	local bw = 0.42
	for _, dy in { -sy / 2 - bw / 2, sy / 2 + bw / 2 } do
		partCF(g, "FrameH", sx + bw * 2, bw, 0.55, base * CFrame.new(0, dy, 0.04), fc, Enum.Material.Wood).CastShadow = false
	end
	for _, dx in { -sx / 2 - bw / 2, sx / 2 + bw / 2 } do
		partCF(g, "FrameV", bw, sy, 0.55, base * CFrame.new(dx, 0, 0.04), fc, Enum.Material.Wood).CastShadow = false
		for _, dy in { -sy / 2 - bw / 2, sy / 2 + bw / 2 } do
			partCF(g, "CornerPin", 0.35, 0.35, 0.62, base * CFrame.new(dx, dy, 0.06), BRASS, Enum.Material.Metal).CastShadow = false
		end
	end
	if hasLamp then
		partCF(g, "LampArm", 0.18, 0.18, 1.3, base * CFrame.new(0, sy / 2 + 0.55, 0.65), BRASS, Enum.Material.Metal).CastShadow = false
		local hood = partCF(g, "LampHood", 2.2, 0.45, 0.7, base * CFrame.new(0, sy / 2 + 0.42, 1.25), TEAL_DARK, Enum.Material.Metal)
		hood.CastShadow = false
		local bulb = partCF(g, "LampGlow", 1.8, 0.16, 0.45, base * CFrame.new(0, sy / 2 + 0.18, 1.25), WARM_BULB, Enum.Material.Neon)
		bulb.CastShadow = false
	end
	return board
end

-- ===== Floor: base + dual-material checkerboard + slate/brass border + layered red carpet =====
box("LobbyFloorBase", 120, 2, 90, 0, -0.88, 0, Color3.fromRGB(120, 116, 110), Enum.Material.Concrete)
for gx = -14, 14 do
	for gz = -10, 10 do
		local light = (gx + gz) % 2 == 0
		-- Subtle per-tile shade jitter so large floor runs read rich rather than flat
		local jitter = ((gx * 7 + gz * 13) % 5) - 2
		local col = light
			and Color3.fromRGB(242 + jitter, 232 + jitter, 212 + jitter)
			or Color3.fromRGB(220 + jitter, 194 + jitter, 166 + jitter)
		local mat = light and Enum.Material.Marble or Enum.Material.SmoothPlastic
		local tile = decor("LobbyTile", 4, 0.18, 4, gx * 4, 0.09, gz * 4, col, mat)
		tile.CastShadow = false
	end
end
-- Perimeter slate border + brass inlay (butt-jointed at corners to prevent Z-fighting)
for _, z in { -42.4, 42.4 } do
	decor("FloorBorderNS", 117.8, 0.21, 3.0, 0, 0.105, z, SLATE_STONE, Enum.Material.Slate).CastShadow = false
	decor("FloorBrassNS", 112.08, 0.23, 0.28, 0, 0.115, z > 0 and z - 1.5 or z + 1.5, BRASS, Enum.Material.Metal).CastShadow = false
end
for _, x in { -57.4, 57.4 } do
	decor("FloorBorderEW", 3.0, 0.21, 81.8, x, 0.105, 0, SLATE_STONE, Enum.Material.Slate).CastShadow = false
	decor("FloorBrassEW", 0.28, 0.23, 81.52, x > 0 and x - 1.5 or x + 1.5, 0.115, 0, BRASS, Enum.Material.Metal).CastShadow = false
end

-- Red carpet walkway (spawn -> shrine -> portal) with inner runner and brass crossbars
local carpet = decor("LobbyCarpet", 11, 0.30, 84, 0, 0.19, -1, RED_DARK, Enum.Material.Fabric)
carpet.CastShadow = false
decor("LobbyCarpetInner", 6.2, 0.32, 82, 0, 0.20, -1, BURGUNDY, Enum.Material.Fabric).CastShadow = false
for _, sx in { -5.35, 5.35 } do
	decor("CarpetTrim", 0.5, 0.34, 84, sx, 0.21, -1, GOLD, Enum.Material.Metal).CastShadow = false
end
for _, z in { -32, -20, -12, 12, 22 } do
	decor("CarpetCrossBar", 10.6, 0.34, 0.45, 0, 0.21, z, BRASS, Enum.Material.Metal).CastShadow = false
end
-- Circular medallion under the shrine (monotonically stepped Y to avoid Z-fighting)
cyl("MedallionRing", 0.36, 18.2, 0, 0.22, 0, GOLD, Enum.Material.Metal).CastShadow = false
cyl("Medallion", 0.37, 17, 0, 0.225, 0, BURGUNDY, Enum.Material.Fabric).CastShadow = false
cyl("MedallionInner", 0.38, 13.6, 0, 0.23, 0, RED_DARK, Enum.Material.Fabric).CastShadow = false
for _, ry in { 0, 90 } do
	decor("MedallionAxis", 17.4, 0.39, 0.35, 0, 0.235, 0, BRASS, Enum.Material.Metal, ry).CastShadow = false
end

-- ===== Walls (cream walls + teal wainscot panels + wooden cornice + pilasters) =====
local function wallRun(name, sx, sz, x, z)
	box(name, sx, WALL_H, sz, x, WALL_H / 2, z, CREAM_WALL)
	local inward = 1.3
	if sx > sz then
		local iz = z > 0 and z - inward or z + inward
		local relief = z > 0 and -0.22 or 0.22
		decor(name .. "Wainscot", sx, 5.4, 0.5, x, 2.7, iz, TEAL, Enum.Material.SmoothPlastic).CastShadow = false
		decor(name .. "Skirting", sx, 0.9, 0.7, x, 0.45, iz, TEAL_DARK, Enum.Material.Slate).CastShadow = false
		decor(name .. "Cornice", sx, 1.2, 0.9, x, WALL_H - 0.6, iz, WOOD_DARK, Enum.Material.Wood)
		decor(name .. "TrimLine", sx, 0.4, 0.65, x, 5.6, iz, GOLD, Enum.Material.Metal).CastShadow = false
		decor(name .. "PictureRail", sx, 0.36, 0.45, x, 14.8, iz, WOOD_WARM, Enum.Material.Wood).CastShadow = false
		for bx = -sx / 2 + 6, sx / 2 - 6, 8 do
			if not (math.abs(x + bx) < 11) then -- clear of center doors and portal
				decor(name .. "Batten", 0.32, 4.2, 0.22, x + bx, 3.05, iz + relief, TEAL_DEEP, Enum.Material.SmoothPlastic).CastShadow = false
			end
		end
	else
		local ix = x > 0 and x - inward or x + inward
		local relief = x > 0 and -0.22 or 0.22
		decor(name .. "Wainscot", 0.5, 5.4, sz, ix, 2.7, z, TEAL, Enum.Material.SmoothPlastic).CastShadow = false
		decor(name .. "Skirting", 0.7, 0.9, sz, ix, 0.45, z, TEAL_DARK, Enum.Material.Slate).CastShadow = false
		decor(name .. "Cornice", 0.9, 1.2, sz, ix, WALL_H - 0.6, z, WOOD_DARK, Enum.Material.Wood)
		decor(name .. "TrimLine", 0.65, 0.4, sz, ix, 5.6, z, GOLD, Enum.Material.Metal).CastShadow = false
		decor(name .. "PictureRail", 0.45, 0.36, sz, ix, 14.8, z, WOOD_WARM, Enum.Material.Wood).CastShadow = false
		for bz = -sz / 2 + 6, sz / 2 - 6, 8 do
			if not (x > 0 and math.abs(z + bz - 14) < 4) then -- clear of janitor closet door
				decor(name .. "Batten", 0.22, 4.2, 0.32, ix + relief, 3.05, z + bz, TEAL_DEEP, Enum.Material.SmoothPlastic).CastShadow = false
			end
		end
	end
end
wallRun("LobbyWallNorth", 122, 2, 0, -45)
wallRun("LobbyWallSouth", 122, 2, 0, 45)
wallRun("LobbyWallWest", 2, 92, -60, 0)
wallRun("LobbyWallEast", 2, 92, 60, 0)

-- Wall pilasters + brass wall sconces (placed between doors, windows, and boards)
local function pilaster(x, z, ry, withSconce)
	local g = Instance.new("Model")
	g.Name = "WallPilaster"
	g.Parent = lobby
	local base = CFrame.new(CX + x, 0, z) * CFrame.Angles(0, math.rad(ry), 0)
	partCF(g, "Plinth", 2.6, 1.1, 1.6, base * CFrame.new(0, 0.55, 0), SLATE_STONE, Enum.Material.Slate, nil, true)
	partCF(g, "LowerWrap", 2.2, 4.6, 1.35, base * CFrame.new(0, 3.3, 0), TEAL_DARK, Enum.Material.SmoothPlastic)
	partCF(g, "Shaft", 1.85, WALL_H - 7.0, 1.15, base * CFrame.new(0, 11.4, 0), CREAM_WARM, Enum.Material.Marble)
	partCF(g, "MidBand", 2.35, 0.42, 1.45, base * CFrame.new(0, 5.65, 0), BRASS, Enum.Material.Metal)
	partCF(g, "Capital", 2.6, 1.1, 1.6, base * CFrame.new(0, WALL_H - 1.1, 0), WOOD_DARK, Enum.Material.Wood)
	if withSconce then
		partCF(g, "SconcePlate", 0.9, 1.3, 0.2, base * CFrame.new(0, 8.6, 0.65), BRASS, Enum.Material.Metal).CastShadow = false
		partCF(g, "SconceArm", 0.2, 0.2, 0.75, base * CFrame.new(0, 8.5, 1.0), BRASS, Enum.Material.Metal).CastShadow = false
		local shade = partCF(g, "SconceShade", 0.75, 0.95, 0.95, base * CFrame.new(0, 9.05, 1.25) * CFrame.Angles(0, 0, math.rad(90)),
			WARM_BULB, Enum.Material.Neon, Enum.PartType.Cylinder)
		shade.Transparency = 0.15
		shade.CastShadow = false
		partCF(g, "SconceCap", 0.22, 1.1, 1.1, base * CFrame.new(0, 9.58, 1.25) * CFrame.Angles(0, 0, math.rad(90)),
			TEAL_DARK, Enum.Material.Metal, Enum.PartType.Cylinder).CastShadow = false
	end
end
for _, px in { -56, -18, 18, 56 } do
	pilaster(px, -43.3, 0, math.abs(px) == 18)
	pilaster(px, 43.3, 180, math.abs(px) == 18)
end
for _, pz in { -42, -28, 0, 28, 42 } do
	pilaster(-58.3, pz, 90, pz == 0 or math.abs(pz) == 28)
	if pz ~= 0 then -- east wall center holds the wall clock
		pilaster(58.3, pz, -90, math.abs(pz) == 28)
	end
end

-- High windows (east/west walls + south flanks): glass + wood sills/crowns + sky glow + afternoon light shafts
local function window_(x, z, ry, hasShaft)
	local g = Instance.new("Model")
	g.Name = "LobbyWindow"
	g.Parent = lobby
	local base = CFrame.new(CX + x, 12.2, z) * CFrame.Angles(0, math.rad(ry), 0)
	local sky = partCF(g, "SkyBackdrop", 12.2, 6.6, 0.18, base * CFrame.new(0, 0, -0.3), Color3.fromRGB(210, 236, 255), Enum.Material.Neon)
	sky.Transparency = 0.25
	sky.CastShadow = false
	local glass = partCF(g, "Glass", 12, 6.4, 0.32, base, Color3.fromRGB(196, 232, 250), Enum.Material.Glass)
	glass.Transparency = 0.45
	glass.CastShadow = false
	partCF(g, "FrameT", 13.2, 0.75, 0.75, base * CFrame.new(0, 3.5, 0.12), WOOD_DARK, Enum.Material.Wood)
	partCF(g, "Crown", 13.8, 0.4, 0.9, base * CFrame.new(0, 3.95, 0.18), WOOD_WARM, Enum.Material.Wood)
	partCF(g, "FrameB", 13.4, 0.65, 1.1, base * CFrame.new(0, -3.45, 0.25), WOOD_DARK, Enum.Material.Wood)
	partCF(g, "SillTrim", 13.8, 0.25, 1.3, base * CFrame.new(0, -3.75, 0.32), WOOD_WARM, Enum.Material.Wood)
	for _, sx in { -6.2, 0, 6.2 } do
		partCF(g, "Mullion", 0.52, 6.4, 0.55, base * CFrame.new(sx, 0, 0.1), WOOD_DARK, Enum.Material.Wood)
	end
	partCF(g, "TransomBar", 12.2, 0.35, 0.5, base * CFrame.new(0, 0.8, 0.1), WOOD_DARK, Enum.Material.Wood).CastShadow = false
	if hasShaft then
		local shaft = partCF(g, "LightShaft", 10.6, 0.2, 22,
			base * CFrame.new(0, -5.2, 10.2) * CFrame.Angles(math.rad(-26), 0, 0),
			Color3.fromRGB(255, 238, 196), Enum.Material.Neon)
		shaft.Transparency = 0.92
		shaft.CastShadow = false
	end
end
window_(-58.8, -18, 90, true)
window_(-58.8, 18, 90, true)
window_(58.8, -18, -90, true)
window_(58.8, 18, -90, true)
window_(-30, 43.8, 180, false)
window_(30, 43.8, 180, false)

-- ===== Ceiling: timber beams + corbels + side coffers + central glass skylight =====
for i = -2, 2 do
	decor("LobbyBeam", 118, 1.5, 1.9, 0, WALL_H - 0.3, i * 18, WOOD_DARK, Enum.Material.Wood)
	for _, sx in { -57.4, 57.4 } do
		decor("BeamCorbel", 2.2, 1.5, 1.4, sx, WALL_H - 1.5, i * 18, WOOD_DARK, Enum.Material.Wood)
	end
end
for _, sx in { -18, 18 } do
	decor("LobbyPurlin", 1.4, 1.2, 88, sx, WALL_H - 0.2, 0, WOOD_DARK, Enum.Material.Wood)
end
-- Side ceiling panels (CastShadow=false keeps interior warm and bright)
for _, sx in { -39, 39 } do
	local panel = decor("CeilingSidePanel", 41, 0.5, 90, sx, WALL_H + 0.55, 0, CREAM_WARM, Enum.Material.SmoothPlastic)
	panel.CastShadow = false
end
-- Central glass skylight
do
	local skylight = decor("SkylightGlass", 34.8, 0.25, 88, 0, WALL_H + 0.65, 0, Color3.fromRGB(220, 240, 255), Enum.Material.Glass)
	skylight.Transparency = 0.55
	skylight.CastShadow = false
	for _, gz in { -27, -9, 9, 27 } do
		decor("SkylightMullion", 35, 0.35, 0.45, 0, WALL_H + 0.45, gz, WOOD_DARK, Enum.Material.Wood).CastShadow = false
	end
end

-- ===== Pendant lamps + central double-ring chandelier =====
local lampIdx = 0
for ix = -2, 2 do
	for iz = -1, 1 do
		if not (ix == 0 and iz == 0) then
			lampIdx += 1
			local x, z = ix * 24, iz * 26
			local canopy = cyl("LampCanopy", 0.35, 1.4, x, WALL_H - 0.1, z, BRASS, Enum.Material.Metal)
			canopy.CastShadow = false
			decor("LampCord", 0.16, 3.6, 0.16, x, WALL_H - 2.0, z, CHARCOAL).CastShadow = false
			local neck = cyl("LampNeck", 0.8, 1.1, x, WALL_H - 3.6, z, BRASS, Enum.Material.Metal)
			neck.CastShadow = false
			local shade = cyl("LampShade", 1.8, 3.8, x, WALL_H - 4.4, z, TEAL_DARK, Enum.Material.Metal)
			shade.CastShadow = false
			local rim = cyl("LampRim", 0.24, 4.1, x, WALL_H - 5.2, z, BRASS, Enum.Material.Metal)
			rim.CastShadow = false
			local bulb = ball("LampBulb", 1.25, x, WALL_H - 5.25, z, WARM_BULB, Enum.Material.Neon)
			bulb.CastShadow = false
			if lampIdx % 2 == 1 then
				addLight(bulb, "Point", Color3.fromRGB(255, 222, 170), 0.78, 36, false)
			end
		end
	end
end

-- Double-ring chandelier above the shrine (shadow-casting hero light #1)
do
	local rosette = cyl("ChandelierRosette", 0.45, 3.2, 0, WALL_H - 0.1, 0, BRASS, Enum.Material.Metal)
	rosette.CastShadow = false
	decor("ChandelierCord", 0.22, 4.8, 0.22, 0, WALL_H - 2.5, 0, BRASS, Enum.Material.Metal).CastShadow = false
	local ring = cyl("ChandelierRing", 0.48, 9.6, 0, WALL_H - 4.8, 0, GOLD, Enum.Material.Metal)
	ring.CastShadow = false
	local innerRing = cyl("ChandelierInnerRing", 0.36, 5.2, 0, WALL_H - 4.5, 0, BRASS, Enum.Material.Metal)
	innerRing.CastShadow = false
	for i = 1, 4 do
		local a = (i / 4) * math.pi * 2 + math.pi / 4
		local strut = partCF(lobby, "ChandelierStrut", 0.12, 4.8, 0.12,
			CFrame.new(CX + math.cos(a) * 2.2, WALL_H - 2.6, math.sin(a) * 2.2)
				* CFrame.Angles(math.sin(a) * 0.55, 0, -math.cos(a) * 0.55),
			BRASS, Enum.Material.Metal)
		strut.CastShadow = false
	end
	for i = 1, 8 do
		local a = (i / 8) * math.pi * 2
		local bx, bz = math.cos(a) * 4.4, math.sin(a) * 4.4
		cyl("ChandelierCup", 0.38, 0.95, bx, WALL_H - 4.45, bz, BRASS, Enum.Material.Metal).CastShadow = false
		local bulb = ball("ChandelierBulb", 0.85, bx, WALL_H - 4.0, bz, Color3.fromRGB(255, 234, 180), Enum.Material.Neon)
		bulb.CastShadow = false
	end
	local finial = ball("ChandelierFinial", 1.1, 0, WALL_H - 5.3, 0, GOLD, Enum.Material.Metal)
	finial.CastShadow = false
	local anchor = ball("ChandelierLight", 0.3, 0, WALL_H - 5.8, 0, GOLD, Enum.Material.Neon)
	anchor.Transparency = 1
	addLight(anchor, "Point", Color3.fromRGB(255, 228, 182), 1.15, 48, true)
end

-- ===== Entrance archway (south side, behind the spawn point) =====
do
	for _, sx in { -9, 9 } do
		box("ArchPillar", 2.4, 13, 2.4, sx, 6.5, 40, TEAL_DARK, Enum.Material.Wood)
		box("ArchPillarBase", 3.4, 1.6, 3.4, sx, 0.8, 40, SLATE_STONE, Enum.Material.Slate)
		decor("ArchPillarBand", 2.7, 0.45, 2.7, sx, 5.6, 40, BRASS, Enum.Material.Metal)
		box("ArchPillarCap", 3.2, 1.1, 3.2, sx, 13.4, 40, GOLD, Enum.Material.Metal, nil, false)
		local finial = ModelBuilder.Apple(lobby, Vector3.new(CX + sx, 15.3, 40), 2.2, APPLE_RED)
		finial.Name = "ArchApple"
		-- Lanterns facing north into the lobby
		decor("ArchLanternArm", 0.25, 0.25, 1.0, sx, 9.2, 38.4, BRASS, Enum.Material.Metal).CastShadow = false
		local globe = ball("ArchLanternGlow", 0.85, sx, 9.75, 38.0, WARM_BULB, Enum.Material.Neon)
		globe.CastShadow = false
		cyl("ArchLanternCap", 0.35, 1.15, sx, 10.25, 38.0, TEAL_DARK, Enum.Material.Metal).CastShadow = false
	end
	box("ArchBeam", 23, 2.6, 2.8, 0, 14.6, 40, WOOD_DARK, Enum.Material.Wood, nil, false)
	decor("ArchBeamTrim", 23.4, 0.45, 3.0, 0, 16.05, 40, BRASS, Enum.Material.Metal).CastShadow = false
	sign("ArchSign", 20, 3.4, 0, 14.6, 38.4, 180, RED, "CAFETERIA DEFENSE", Color3.fromRGB(255, 240, 210))
	sign("ArchSubSign", 15, 1.9, 0, 11.9, 38.6, 180, CHARCOAL, "F STUDENTS ARE INVENTORS", GOLD)
	-- Double doors behind the archway (decor, closed) + doormat
	decor("DoorMat", 11.6, 0.14, 3.6, 0, 0.25, 41.4, CHARCOAL, Enum.Material.Fabric).CastShadow = false
	decor("DoorMatTrim", 10.8, 0.16, 2.8, 0, 0.26, 41.4, TEAL_DARK, Enum.Material.Fabric).CastShadow = false
	for _, sx in { -3.4, 3.4 } do
		box("LobbyDoor", 6.4, 10.5, 0.5, sx, 5.25, 43.6, TEAL_DARK, Enum.Material.Wood)
		decor("DoorKickPlate", 5.8, 1.4, 0.56, sx, 0.9, 43.6, BRASS, Enum.Material.Metal).CastShadow = false
		decor("DoorGlassFrame", 4.1, 4.7, 0.58, sx, 7.4, 43.6, WOOD_DARK, Enum.Material.Wood).CastShadow = false
		local win = decor("LobbyDoorWindow", 3.5, 4.1, 0.62, sx, 7.4, 43.6, Color3.fromRGB(190, 230, 250), Enum.Material.Glass)
		win.Transparency = 0.35
		win.CastShadow = false
		ball("DoorKnob", 0.55, sx > 0 and 0.7 or -0.7, 5, 43.1, GOLD, Enum.Material.Metal)
	end
	-- Decorative ring around the spawn pad (static LobbySpawn at 400, 0.62, 32) + forward chevrons
	cyl("SpawnRingOuter", 0.41, 15.6, 0, 0.205, 32, SLATE_STONE, Enum.Material.Slate).CastShadow = false
	cyl("SpawnRing", 0.43, 13.5, 0, 0.215, 32, TEAL, Enum.Material.SmoothPlastic).CastShadow = false
	cyl("SpawnRingTrim", 0.45, 14.6, 0, 0.225, 32, GOLD, Enum.Material.Metal).CastShadow = false
	for _, angle in { -35, 35 } do
		decor("SpawnChevron", 0.4, 0.38, 2.2, angle > 0 and 0.65 or -0.65, 0.25, 24.4, GOLD, Enum.Material.Neon, angle).CastShadow = false
	end
	framedSign("WelcomeSign", 13, 2.6, -13, 4.7, 30, 100, TEAL_DARK,
		"Welcome to the cafeteria lobby!\nHead forward to see the towers; the PLAY portal is to the north", CREAM, WOOD_DARK, true)
	box("WelcomeSignPost", 0.55, 4.6, 0.55, -13, 2.3, 30.6, WOOD_DARK, Enum.Material.Wood)
	box("WelcomeSignFoot", 1.8, 0.5, 1.8, -13, 0.35, 30.6, SLATE_STONE, Enum.Material.Slate)
end

-- ===== Central shrine: giant apple-fork (slowly rotating) =====
local shrineSpinner
do
	cyl("ShrineStep1", 0.9, 15.4, 0, 0.45, 0, SLATE_STONE, Enum.Material.Slate, true)
	cyl("ShrineStep2", 0.9, 12.2, 0, 1.3, 0, Color3.fromRGB(92, 88, 104), Enum.Material.Slate, true)
	cyl("ShrineTrim", 0.5, 12.8, 0, 1.85, 0, GOLD, Enum.Material.Metal)
	for i = 0, 3 do
		local a = math.rad(45 + i * 90)
		local bx, bz = math.cos(a) * 6.8, math.sin(a) * 6.8
		cyl("ShrineBollard", 1.6, 0.85, bx, 1.1, bz, CHARCOAL, Enum.Material.Metal, true)
		ball("ShrineBollardCap", 0.9, bx, 1.95, bz, GOLD, Enum.Material.Metal)
		local upLamp = ball("ShrineUplight", 0.45, math.cos(a) * 5.2, 1.85, math.sin(a) * 5.2, WARM_BULB, Enum.Material.Neon)
		upLamp.CastShadow = false
		if i % 2 == 0 then
			addLight(upLamp, "Point", Color3.fromRGB(255, 224, 168), 0.42, 14, false)
		end
	end
	box("ShrinePedestal", 5.6, 2.4, 5.6, 0, 2.9, 0, CHARCOAL, Enum.Material.Concrete)
	decor("ShrinePedestalBase", 6.2, 0.45, 6.2, 0, 1.95, 0, SLATE_STONE, Enum.Material.Slate)
	decor("ShrinePedestalTrim", 6.1, 0.5, 6.1, 0, 4.25, 0, GOLD, Enum.Material.Metal)
	sign("ShrinePlaque", 6.6, 1.7, 0, 2.9, 3.05, 0, GOLD, "APPLE-FORK SHRINE", Color3.fromRGB(60, 40, 10), Enum.Material.Metal)
	sign("ShrinePlaqueN", 6.6, 1.7, 0, 2.9, -3.05, 180, CHARCOAL, "F STUDENTS ARE INVENTORS", GOLD, Enum.Material.Metal)
	shrineSpinner = Instance.new("Model")
	shrineSpinner.Name = "ShrineSpinner"
	shrineSpinner.Parent = lobby
	for i = 1, 8 do
		local a = (i / 8) * math.pi * 2 + 0.2
		ModelBuilder.Fork(shrineSpinner,
			CFrame.new(CX + math.cos(a) * 2.6, 5.6, math.sin(a) * 2.6) * CFrame.Angles(math.rad(180), -a, 0),
			1.7, i % 2 == 0 and GOLD or SILVER)
	end
	local bigApple = ModelBuilder.Apple(shrineSpinner, Vector3.zero, 6.4, APPLE_RED)
	bigApple:PivotTo(CFrame.new(CX, 8.6, 0))
	for _, sx in { -1.2, 1.2 } do
		P(shrineSpinner, "ShrineEye", Vector3.new(1.3, 1.3, 1.3), CFrame.new(CX + sx, 9.3, 2.9), CREAM, nil, Enum.PartType.Ball)
		P(shrineSpinner, "ShrinePupil", Vector3.new(0.62, 0.62, 0.62), CFrame.new(CX + sx, 9.3, 3.5), CHARCOAL, nil, Enum.PartType.Ball)
	end
	local halo = cyl("ShrineHalo", 0.3, 9.6, 0, 12.6, 0, GOLD, Enum.Material.Neon)
	halo.Transparency = 0.35
	halo.CastShadow = false
	halo.Parent = shrineSpinner
	shrineSpinner.WorldPivot = CFrame.new(CX, 0, 0)
	local sparkleAnchor = decor("ShrineSparkleAnchor", 4, 1, 4, 0, 7.5, 0, GOLD)
	sparkleAnchor.Transparency = 1
	sparkleAnchor.CastShadow = false
	local sparkle = Instance.new("ParticleEmitter")
	sparkle.Color = ColorSequence.new(GOLD, WARM_BULB)
	sparkle.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.12), NumberSequenceKeypoint.new(1, 0.02) })
	sparkle.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 1) })
	sparkle.Lifetime = NumberRange.new(2.2, 3.8)
	sparkle.Rate = 6
	sparkle.Speed = NumberRange.new(0.6, 1.3)
	sparkle.EmissionDirection = Enum.NormalId.Top
	sparkle.SpreadAngle = Vector2.new(35, 35)
	sparkle.LightEmission = 0.8
	sparkle.Parent = sparkleAnchor
end

-- ===== PLAY portal (center of the north wall; shadow-casting hero light #2) =====
local portalGlow
do
	box("PortalStep1", 20, 0.8, 7.2, 0, 0.4, -38.5, SLATE_STONE, Enum.Material.Slate)
	box("PortalStep2", 16, 0.8, 5.2, 0, 1.1, -39.5, Color3.fromRGB(92, 88, 104), Enum.Material.Slate)
	decor("PortalStepTrim", 16.4, 0.4, 5.6, 0, 1.55, -39.5, GOLD, Enum.Material.Metal)
	-- Illuminated step strips
	for _, z in { -37.2, -39.0 } do
		decor("PortalStepGlow", 7.4, 0.14, 0.3, 0, z > -38 and 0.82 or 1.52, z, Color3.fromRGB(90, 255, 190), Enum.Material.Neon).CastShadow = false
	end
	for _, sx in { -6.4, 6.4 } do
		box("PortalPillar", 2.6, 14.5, 2.6, sx, 7.25, -42.4, TEAL_DARK, Enum.Material.Wood)
		box("PortalPillarBase", 3.6, 1.8, 3.6, sx, 0.9, -42.4, SLATE_STONE, Enum.Material.Slate)
		decor("PortalPillarMid", 2.85, 0.45, 2.85, sx, 5.6, -42.4, BRASS, Enum.Material.Metal)
		decor("PortalPillarTrim", 3.0, 0.8, 3.0, sx, 13.2, -42.4, GOLD, Enum.Material.Metal)
		ModelBuilder.Apple(lobby, Vector3.new(CX + sx, 15.6, -42.4), 2.4, APPLE_RED)
		-- Caged pillar lanterns
		local lx = sx * 0.78
		decor("PortalLanternArm", 0.25, 0.25, 1.2, lx, 11.4, -41.4, BRASS, Enum.Material.Metal).CastShadow = false
		cyl("PortalLanternTop", 0.35, 1.4, lx, 11.15, -40.9, TEAL_DARK, Enum.Material.Metal).CastShadow = false
		local torch = ball("PortalTorch", 1.05, lx, 10.55, -40.9, Color3.fromRGB(255, 214, 130), Enum.Material.Neon)
		torch.CastShadow = false
		cyl("PortalLanternBot", 0.28, 1.25, lx, 9.95, -40.9, BRASS, Enum.Material.Metal).CastShadow = false
		addLight(torch, "Point", Color3.fromRGB(255, 205, 140), 0.95, 26, sx < 0)
	end
	box("PortalBeam", 17.5, 2.8, 3.0, 0, 15.2, -42.4, WOOD_DARK, Enum.Material.Wood, nil, false)
	decor("PortalCrown", 18.6, 0.55, 3.4, 0, 16.85, -42.4, BRASS, Enum.Material.Metal).CastShadow = false
	sign("PortalSign", 15.5, 3.2, 0, 15.2, -40.7, 0, Color3.fromRGB(46, 160, 80), "PLAY", Color3.fromRGB(240, 255, 240))
	portalGlow = decor("PortalGlow", 10.2, 12.6, 0.4, 0, 7.6, -43.2, Color3.fromRGB(90, 255, 190), Enum.Material.Neon)
	portalGlow.Transparency = 0.32
	portalGlow.CastShadow = false
	addLight(portalGlow, "Point", Color3.fromRGB(110, 255, 200), 1.0, 24, false)
	local inner = decor("PortalInner", 8.6, 11.2, 0.3, 0, 7.2, -43.0, Color3.fromRGB(200, 255, 230), Enum.Material.Neon)
	inner.Transparency = 0.55
	inner.CastShadow = false
	for _, sx in { -5.1, 5.1 } do
		decor("PortalFrameSide", 0.7, 12.8, 0.8, sx, 7.6, -42.9, GOLD, Enum.Material.Metal)
	end
	decor("PortalFrameTop", 10.9, 0.7, 0.8, 0, 14.1, -42.9, GOLD, Enum.Material.Metal)
	ModelBuilder.Fork(lobby, CFrame.new(CX, 8.2, -42.6), 2.0, GOLD)
	local motes = Instance.new("ParticleEmitter")
	motes.Color = ColorSequence.new(Color3.fromRGB(140, 255, 210), GOLD)
	motes.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.16), NumberSequenceKeypoint.new(1, 0.03) })
	motes.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 1) })
	motes.Lifetime = NumberRange.new(1.8, 3.0)
	motes.Rate = 10
	motes.Speed = NumberRange.new(1.2, 2.4)
	motes.EmissionDirection = Enum.NormalId.Front
	motes.SpreadAngle = Vector2.new(30, 30)
	motes.LightEmission = 0.85
	motes.Parent = portalGlow
	local pr = prompt(portalGlow, "Play", "Cafeteria Defense", 14)
	pr.Triggered:Connect(function(player)
		OpenScreen:FireClient(player, "LevelSelect")
	end)
end

-- ===== Serving counter (northwest): paneled front / tray slide rails / 3D food wells / heat lamps / back prep shelves =====
do
	box("LobbyCounterBody", 30, 3.7, 5.2, -38, 1.85, -39.5, TEAL_DARK, Enum.Material.Metal)
	box("LobbyCounterTop", 31, 0.5, 6.0, -38, 3.95, -39.5, SILVER, Enum.Material.Metal)
	decor("LobbyCounterBase", 30.2, 0.45, 5.4, -38, 0.28, -39.5, SLATE_STONE, Enum.Material.Slate).CastShadow = false
	decor("LobbyCounterStripe", 30, 0.48, 0.3, -38, 0.95, -36.75, GOLD, Enum.Material.Metal).CastShadow = false
	-- Front decorative panels + stainless steel 3-rail tray slide
	for i = -2, 2 do
		local px = -38 + i * 5.8
		decor("CounterPanel", 4.6, 2.0, 0.18, px, 2.35, -36.82, TEAL_DEEP, Enum.Material.SmoothPlastic).CastShadow = false
		decor("CounterPanelTrim", 4.8, 0.12, 0.22, px, 3.4, -36.82, BRASS, Enum.Material.Metal).CastShadow = false
		decor("TrayRailBracket", 0.24, 0.28, 0.85, px, 2.85, -36.4, SILVER, Enum.Material.Metal).CastShadow = false
	end
	for _, rz in { -36.0, -36.26, -36.52 } do
		decor("TrayRailBar", 30.2, 0.14, 0.14, -38, 2.98, rz, SILVER, Enum.Material.Metal).CastShadow = false
	end

	-- 5 steam-table food wells with distinct 3D dishes and copper heat lamps
	for i = -2, 2 do
		local fx = -38 + i * 5.8
		box("LobbyFoodWell", 4.6, 0.4, 3.2, fx, 4.25, -38.6, CHARCOAL, Enum.Material.Metal)
		if i == -2 then
			-- 1. Hot soup well (ladle + gentle steam)
			local soup = decor("WellSoup", 4.0, 0.28, 2.6, fx, 4.48, -38.6, Color3.fromRGB(255, 164, 62), Enum.Material.Neon)
			soup.CastShadow = false
			decor("WellLadle", 0.18, 1.5, 0.18, fx + 0.9, 4.95, -38.3, SILVER, Enum.Material.Metal, 20).CastShadow = false
			local steam = Instance.new("ParticleEmitter")
			steam.Color = ColorSequence.new(CREAM)
			steam.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 0.9) })
			steam.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.65), NumberSequenceKeypoint.new(1, 1) })
			steam.Lifetime = NumberRange.new(1.2, 2.0)
			steam.Rate = 4
			steam.Speed = NumberRange.new(0.6, 1.1)
			steam.Parent = soup
		elseif i == -1 then
			-- 2. Golden curry & rice
			decor("WellCurry", 4.0, 0.24, 2.6, fx, 4.46, -38.6, Color3.fromRGB(218, 148, 44), Enum.Material.SmoothPlastic).CastShadow = false
			for dx = -1.1, 1.1, 1.1 do
				ball("WellRice", 0.95, fx + dx, 4.72, -38.6 + (dx == 0 and 0.2 or -0.2), CREAM, Enum.Material.SmoothPlastic)
			end
		elseif i == 0 then
			-- 3. Crisp apple garden salad
			decor("WellSaladBase", 4.0, 0.22, 2.6, fx, 4.45, -38.6, Color3.fromRGB(88, 168, 86), Enum.Material.Grass).CastShadow = false
			for k = -1, 1 do
				ball("WellSaladBall", 0.9, fx + k * 1.1, 4.72, -38.6 + (k % 2) * 0.4, Color3.fromRGB(115, 200, 105), Enum.Material.Grass)
				ball("WellAppleBit", 0.48, fx + k * 0.85 + 0.3, 4.92, -38.5, APPLE_RED, Enum.Material.SmoothPlastic)
			end
		elseif i == 1 then
			-- 4. Braised meatballs in gravy
			decor("WellGravy", 4.0, 0.22, 2.6, fx, 4.45, -38.6, Color3.fromRGB(130, 68, 42), Enum.Material.SmoothPlastic).CastShadow = false
			for gx = -1.2, 1.2, 0.8 do
				for gz = -0.5, 0.5, 1.0 do
					ball("WellMeatball", 0.68, fx + gx, 4.72, -38.6 + gz, Color3.fromRGB(165, 92, 56), Enum.Material.SmoothPlastic)
				end
			end
		else
			-- 5. Cinnamon rolls
			decor("WellPastryTray", 4.0, 0.18, 2.6, fx, 4.44, -38.6, SILVER, Enum.Material.Metal).CastShadow = false
			for px = -1.1, 1.1, 1.1 do
				for pz = -0.5, 0.5, 1.0 do
					cyl("WellRoll", 0.45, 0.82, fx + px, 4.7, -38.6 + pz, Color3.fromRGB(215, 155, 86), Enum.Material.SmoothPlastic).CastShadow = false
					cyl("WellIcing", 0.12, 0.56, fx + px, 4.95, -38.6 + pz, CREAM, Enum.Material.SmoothPlastic).CastShadow = false
				end
			end
		end

		-- Copper heat lamp under the top sneeze shelf
		decor("HeatLampCord", 0.1, 0.9, 0.1, fx, 7.25, -38.6, BRASS, Enum.Material.Metal).CastShadow = false
		cyl("HeatLampHood", 0.6, 1.15, fx, 6.75, -38.6, COPPER, Enum.Material.Metal).CastShadow = false
		local heatBulb = ball("HeatLampGlow", 0.55, fx, 6.45, -38.6, Color3.fromRGB(255, 195, 120), Enum.Material.Neon)
		heatBulb.CastShadow = false
		if i % 2 == 0 then
			addLight(heatBulb, "Point", Color3.fromRGB(255, 198, 130), 0.55, 14, false)
		end
	end

	-- Sneeze guard glass + stanchions + top stainless shelf
	for _, sx in { -52.5, -45.25, -38, -30.75, -23.5 } do
		decor("SneezePost", 0.3, 3.6, 0.3, sx, 5.9, -39.5, SILVER, Enum.Material.Metal).CastShadow = false
	end
	local guard = decor("SneezeGuard", 29, 2.9, 0.16, -38, 6.1, -39.5, Color3.fromRGB(200, 235, 250), Enum.Material.Glass)
	guard.Transparency = 0.55
	guard.CastShadow = false
	decor("SneezeTopShelf", 30.2, 0.28, 3.2, -38, 7.65, -38.9, SILVER, Enum.Material.Metal).CastShadow = false
	decor("SneezeTopTrim", 30.4, 0.18, 0.24, -38, 7.65, -37.25, BRASS, Enum.Material.Metal).CastShadow = false

	-- Framed menu board with overhead hood lamp
	framedSign("LobbyMenuBoard", 24, 6.2, -38, 11.6, -43.6, 0, Color3.fromRGB(44, 66, 58),
		"TODAY'S MENU\nApple Fork … FREE\nHot Soup … FREE\nSecond Fork … CONFISCATED!", Color3.fromRGB(235, 245, 235), WOOD_DARK, true)

	-- Back-wall prep shelves and hanging pans flanking Lunch Lady Mei (x=-38 left open)
	for _, sx in { -49, -27 } do
		box("BackShelf", 7.6, 0.32, 2.2, sx, 5.2, -43.0, SILVER, Enum.Material.Metal, nil, false)
		for _, bx in { -2.4, 0, 2.4 } do
			for lvl = 0, 2 do
				cyl("BackBowl", 0.38, 1.25 - lvl * 0.08, sx + bx, 5.55 + lvl * 0.32, -42.9, CREAM, Enum.Material.SmoothPlastic).CastShadow = false
			end
		end
		decor("UtensilRail", 6.8, 0.16, 0.16, sx, 7.2, -43.5, SILVER, Enum.Material.Metal).CastShadow = false
		for _, ux in { -2.0, 0, 2.0 } do
			decor("HangingPanHandle", 0.16, 1.3, 0.12, sx + ux, 6.5, -43.4, CHARCOAL, Enum.Material.Metal).CastShadow = false
			partCF(lobby, "HangingPan", 0.2, 1.35, 1.35,
				CFrame.new(CX + sx + ux, 5.85, -43.4) * CFrame.Angles(0, math.rad(90), 0),
				CHARCOAL, Enum.Material.Metal, Enum.PartType.Cylinder).CastShadow = false
		end
	end

	-- Queue railings (weighted brass bases + segmented catenary red velvet rope)
	for i = 0, 3 do
		local x = -50 + i * 8
		cyl("QueueBase", 0.24, 1.35, x, 0.24, -32.5, BRASS, Enum.Material.Metal, true)
		cyl("QueuePost", 3.0, 0.42, x, 1.65, -32.5, GOLD, Enum.Material.Metal, true)
		ball("QueuePostTop", 0.62, x, 3.3, -32.5, GOLD, Enum.Material.Metal)
		if i < 3 then
			local segs = 4
			local span = 8
			for s = 1, segs do
				local u0 = (s - 1) / segs
				local u1 = s / segs
				local x0, x1 = x + u0 * span, x + u1 * span
				local y0 = 2.95 - math.sin(u0 * math.pi) * 0.48
				local y1 = 2.95 - math.sin(u1 * math.pi) * 0.48
				local dx, dy = x1 - x0, y1 - y0
				local len = math.sqrt(dx * dx + dy * dy) + 0.08
				local rope = partCF(lobby, "QueueRope", len, 0.28, 0.28,
					CFrame.new(CX + (x0 + x1) / 2, (y0 + y1) / 2, -32.5) * CFrame.Angles(0, 0, math.atan2(dy, dx)),
					RED, Enum.Material.Fabric, Enum.PartType.Cylinder)
				rope.CastShadow = false
			end
		end
	end

	-- Alternating tray stack + napkin/cutlery station + detailed cash register
	for i = 1, 6 do
		decor("TrayStack", 2.6, 0.2, 1.9, -51, 4.35 + i * 0.28, -40.5,
			i % 2 == 0 and Color3.fromRGB(240, 120, 60) or SAGE, Enum.Material.SmoothPlastic, (i % 3 - 1) * 4).CastShadow = false
	end
	decor("NapkinBox", 1.1, 1.25, 0.9, -28.6, 4.82, -40.6, SILVER, Enum.Material.Metal).CastShadow = false
	decor("NapkinPaper", 0.9, 0.75, 0.96, -28.6, 4.85, -40.6, CREAM, Enum.Material.Fabric).CastShadow = false
	for _, cxOff in { -27.2, -26.4 } do
		cyl("CutleryCup", 1.0, 0.72, cxOff, 4.7, -40.7, SILVER, Enum.Material.Metal).CastShadow = false
		for k = -1, 1 do
			decor("CutleryStick", 0.1, 0.9, 0.08, cxOff + k * 0.14, 5.2, -40.7, SILVER, Enum.Material.Metal, k * 12).CastShadow = false
		end
	end
	box("Register", 2.4, 1.5, 2.2, -24.8, 4.95, -40.3, CHARCOAL, Enum.Material.Metal)
	decor("RegisterDrawer", 2.2, 0.45, 0.2, -24.8, 4.45, -39.15, SILVER, Enum.Material.Metal).CastShadow = false
	decor("RegisterKeys", 1.8, 0.16, 1.1, -24.8, 5.75, -39.7, SLATE_STONE, Enum.Material.Plastic).CastShadow = false
	decor("RegisterReceipt", 0.55, 0.65, 0.1, -25.4, 6.05, -40.6, CREAM, Enum.Material.SmoothPlastic).CastShadow = false
	decor("RegisterScreen", 2.0, 1.4, 0.18, -24.8, 6.5, -40.9, Color3.fromRGB(120, 255, 190), Enum.Material.Neon).CastShadow = false
end

-- ===== Level select wall (northeast) =====
do
	box("LevelBoardFrame", 30.4, 13.4, 0.9, 38, 8.6, -43.4, WOOD_DARK, Enum.Material.Wood, nil, false)
	decor("LevelBoardTrim", 29.2, 12.2, 0.95, 38, 8.6, -43.3, BRASS, Enum.Material.Metal).CastShadow = false
	local boardPart = sign("LevelBoard", 28, 11.4, 38, 8.6, -42.85, 0, CHARCOAL,
		"LEVELS\n\nCafeteria Classic  ★\nGymnasium  (Coming Soon)\nLibrary  (Coming Soon)\n\nStep into the PLAY portal to start!",
		Color3.fromRGB(255, 232, 180))
	for _, lx in { 30, 46 } do
		decor("LevelLightArm", 0.2, 0.2, 1.4, lx, 15.6, -42.3, BRASS, Enum.Material.Metal).CastShadow = false
		local hood = decor("LevelLightHood", 2.8, 0.45, 0.75, lx, 15.45, -41.7, TEAL_DARK, Enum.Material.Metal)
		hood.CastShadow = false
		local bulb = decor("LevelLightGlow", 2.4, 0.18, 0.48, lx, 15.2, -41.7, WARM_BULB, Enum.Material.Neon)
		bulb.CastShadow = false
		addLight(bulb, "Point", Color3.fromRGB(255, 224, 175), 0.55, 16, false)
	end
	ModelBuilder.Fork(lobby, CFrame.new(CX + 38, 15.8, -42.6) * CFrame.Angles(0, 0, math.rad(90)), 1.3, GOLD)
	if boardPart then
		local pr = prompt(boardPart, "Levels", "Level Board", 14)
		pr.Triggered:Connect(function(player)
			OpenScreen:FireClient(player, "LevelSelect")
		end)
	end
end

-- ===== Tower showcase stands (3 west + 3 east, facing center) =====
local function buildStandProps(g: Model, base: CFrame, towerId: string)
	local function sp(name, size, offset, color, material, shape)
		local p = P(g, name, size, base * offset, color, material, shape, false)
		p.CastShadow = false
		return p
	end
	if towerId == "Launcher" then
		-- Apple crate + mini fork rack
		sp("PropCrate", Vector3.new(2.0, 1.4, 1.6), CFrame.new(-3.9, 1.69, -2.5) * CFrame.Angles(0, math.rad(14), 0), WOOD_WARM, Enum.Material.Wood)
		for k = -1, 1 do
			local ap = ModelBuilder.Apple(g, Vector3.zero, 0.72, APPLE_RED)
			ap:PivotTo(base * CFrame.new(-3.9 + k * 0.55, 2.75, -2.5 + (k % 2) * 0.25))
		end
		sp("PropRack", Vector3.new(1.5, 0.3, 1.0), CFrame.new(3.9, 1.14, 2.0), WOOD_DARK, Enum.Material.Wood)
		for k = -1, 1 do
			ModelBuilder.Fork(g, base * CFrame.new(3.9 + k * 0.42, 1.85, 2.0), 0.48, SILVER)
		end
	elseif towerId == "Ladle" then
		-- Copper soup pot + stacked ceramic bowls
		sp("PropPot", Vector3.new(1.5, 1.9, 1.9), CFrame.new(-3.9, 1.74, -2.4) * CFrame.Angles(0, 0, math.rad(90)), COPPER, Enum.Material.Metal, Enum.PartType.Cylinder)
		sp("PropSoup", Vector3.new(0.2, 1.65, 1.65), CFrame.new(-3.9, 2.48, -2.4) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(255, 150, 60), Enum.Material.Neon, Enum.PartType.Cylinder)
		for lvl = 0, 2 do
			sp("PropBowl", Vector3.new(0.38, 1.25 - lvl * 0.08, 1.25 - lvl * 0.08),
				CFrame.new(3.9, 1.18 + lvl * 0.34, 2.1) * CFrame.Angles(0, 0, math.rad(90)), CREAM, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
		end
	elseif towerId == "Freezer" then
		-- Ice crystal cluster + stacked milk cartons
		for k, ang in { -22, 5, 28 } do
			sp("PropIce", Vector3.new(0.6, 1.5 + (k % 2) * 0.45, 0.6),
				CFrame.new(-4.1 + (k - 2) * 0.55, 1.68, -2.5) * CFrame.Angles(math.rad(ang * 0.4), 0, math.rad(ang)),
				Color3.fromRGB(165, 230, 255), Enum.Material.Ice)
		end
		for idx, off in { Vector3.new(3.6, 1.49, 2.0), Vector3.new(4.3, 1.49, 2.1), Vector3.new(3.95, 2.49, 2.05) } do
			sp("PropMilk", Vector3.new(0.65, 1.0, 0.65), CFrame.new(off) * CFrame.Angles(0, math.rad(idx * 12), 0), CREAM)
			sp("PropMilkBand", Vector3.new(0.68, 0.3, 0.68), CFrame.new(off - Vector3.new(0, 0.2, 0)) * CFrame.Angles(0, math.rad(idx * 12), 0), Color3.fromRGB(90, 170, 240))
		end
	elseif towerId == "Sniper" then
		-- Chopstick quiver + wooden bullseye target
		sp("PropQuiver", Vector3.new(1.5, 1.1, 1.1), CFrame.new(-3.9, 1.74, -2.5) * CFrame.Angles(0, 0, math.rad(90)), WOOD_DARK, Enum.Material.Wood, Enum.PartType.Cylinder)
		for k = -1, 1 do
			sp("PropChopstick", Vector3.new(0.1, 2.2, 0.1), CFrame.new(-3.9 + k * 0.18, 2.55, -2.5) * CFrame.Angles(math.rad(k * 8), 0, math.rad(k * 10)), WOOD_WARM, Enum.Material.Wood)
		end
		sp("PropTargetPost", Vector3.new(0.25, 2.0, 0.25), CFrame.new(3.9, 1.99, 2.2), WOOD_DARK, Enum.Material.Wood)
		sp("PropTarget", Vector3.new(0.22, 1.6, 1.6), CFrame.new(3.9, 2.55, 2.2) * CFrame.Angles(0, math.rad(90), 0), CREAM, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
		sp("PropBullseye", Vector3.new(0.26, 0.75, 0.75), CFrame.new(3.9, 2.55, 2.24) * CFrame.Angles(0, math.rad(90), 0), RED, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
	elseif towerId == "TrayStacker" then
		-- Miniature tray tower + gold token stacks
		for lvl = 0, 5 do
			sp("PropMiniTray", Vector3.new(1.8, 0.16, 1.35),
				CFrame.new(-3.9, 1.07 + lvl * 0.22, -2.4) * CFrame.Angles(0, math.rad((lvl % 3 - 1) * 6), 0),
				lvl % 2 == 0 and Color3.fromRGB(240, 120, 60) or SAGE)
		end
		for lvl = 0, 3 do
			sp("PropToken", Vector3.new(0.22, 1.0, 1.0), CFrame.new(3.9, 1.1 + lvl * 0.24, 2.1) * CFrame.Angles(0, 0, math.rad(90)), GOLD, Enum.Material.Metal, Enum.PartType.Cylinder)
		end
	elseif towerId == "Bell" then
		-- Brass bell post + golden apple stack
		sp("PropBellStand", Vector3.new(0.22, 2.1, 0.22), CFrame.new(-3.9, 2.04, -2.5), BRASS, Enum.Material.Metal)
		sp("PropBellDome", Vector3.new(0.95, 1.1, 1.1), CFrame.new(-3.9, 3.04, -2.5) * CFrame.Angles(0, 0, math.rad(90)), GOLD, Enum.Material.Metal, Enum.PartType.Cylinder)
		for k = -1, 1 do
			local gap = ModelBuilder.Apple(g, Vector3.zero, 0.75, GOLD)
			gap:PivotTo(base * CFrame.new(3.9 + k * 0.45, 1.37 + (k == 0 and 0.45 or 0), 2.1))
		end
	end
end

local standPositions = {
	{ x = -46, z = -24, ry = 90 }, { x = -46, z = 0, ry = 90 }, { x = -46, z = 24, ry = 90 },
	{ x = 46, z = -24, ry = -90 }, { x = 46, z = 0, ry = -90 }, { x = 46, z = 24, ry = -90 },
}
for i, towerId in GameData.TowerOrder do
	local def = GameData.Towers[towerId]
	local pos = standPositions[i]
	local g = Instance.new("Model")
	g.Name = "TowerStand_" .. towerId
	g.Parent = lobby
	local base = CFrame.new(CX + pos.x, 0, pos.z) * CFrame.Angles(0, math.rad(pos.ry), 0)
	local function gp(name, size, offset, color, material, shape, collide)
		return P(g, name, size, base * offset, color, material, shape, collide == true)
	end
	-- Two-tier plinth + corner brass bollards + cylindrical pedestal + neon ring
	gp("StandStep", Vector3.new(11, 0.8, 11), CFrame.new(0, 0.4, 0), SLATE_STONE, Enum.Material.Slate, nil, true)
	gp("StandStepUpper", Vector3.new(9.6, 0.22, 9.6), CFrame.new(0, 0.88, 0), CHARCOAL, Enum.Material.Slate, nil, true)
	for _, cxOff in { -4.9, 4.9 } do
		for _, czOff in { -4.9, 4.9 } do
			gp("StandPost", Vector3.new(1.1, 0.55, 0.55), CFrame.new(cxOff, 1.35, czOff) * CFrame.Angles(0, 0, math.rad(90)),
				CHARCOAL, Enum.Material.Metal, Enum.PartType.Cylinder)
			gp("StandPostCap", Vector3.new(0.62, 0.62, 0.62), CFrame.new(cxOff, 1.95, czOff), BRASS, Enum.Material.Metal, Enum.PartType.Ball)
		end
	end
	gp("StandPedestal", Vector3.new(2.4, 7.6, 7.6), CFrame.new(0, 2.05, 0) * CFrame.Angles(0, 0, math.rad(90)),
		Color3.fromRGB(84, 80, 96), Enum.Material.Concrete, Enum.PartType.Cylinder, true)
	gp("StandPedestalCollar", Vector3.new(0.32, 8.1, 8.1), CFrame.new(0, 1.15, 0) * CFrame.Angles(0, 0, math.rad(90)),
		BRASS, Enum.Material.Metal, Enum.PartType.Cylinder)
	local ring = gp("StandRing", Vector3.new(0.45, 8.35, 8.35), CFrame.new(0, 3.18, 0) * CFrame.Angles(0, 0, math.rad(90)),
		def.Color, Enum.Material.Neon, Enum.PartType.Cylinder)
	ring.CastShadow = false

	-- Backdrop banner pole + crossbar + trimmed swallowtail banner
	gp("BannerPole", Vector3.new(0.42, 15.2, 0.42), CFrame.new(0, 7.6, -4.6), WOOD_DARK, Enum.Material.Wood)
	gp("BannerCrossbar", Vector3.new(6.8, 0.34, 0.34), CFrame.new(0, 14.9, -4.6), BRASS, Enum.Material.Metal)
	for _, bx in { -3.55, 3.55 } do
		gp("BannerFinial", Vector3.new(0.62, 0.62, 0.62), CFrame.new(bx, 14.9, -4.6), GOLD, Enum.Material.Metal, Enum.PartType.Ball)
	end
	local flag = gp("BannerFlag", Vector3.new(5.6, 8.4, 0.25), CFrame.new(0, 10.6, -4.6), def.Color, Enum.Material.Fabric)
	flag.CastShadow = false
	gp("BannerSideTrimL", Vector3.new(0.32, 8.4, 0.28), CFrame.new(-2.8, 10.6, -4.6), GOLD, Enum.Material.Metal).CastShadow = false
	gp("BannerSideTrimR", Vector3.new(0.32, 8.4, 0.28), CFrame.new(2.8, 10.6, -4.6), GOLD, Enum.Material.Metal).CastShadow = false
	gp("BannerFlagTrim", Vector3.new(5.9, 0.7, 0.3), CFrame.new(0, 6.7, -4.6), GOLD, Enum.Material.Metal)
	for _, sx in { -1.4, 1.4 } do
		gp("BannerTab", Vector3.new(1.4, 1.4, 0.24), CFrame.new(sx, 6.0, -4.6) * CFrame.Angles(0, 0, math.rad(45)), def.Color, Enum.Material.Fabric).CastShadow = false
	end
	ModelBuilder.Apple(g, (base * CFrame.new(0, 11.6, -4.2)).Position, 2.6, APPLE_RED)

	-- Level 3 tower model
	local tower = ModelBuilder.BuildTower(towerId, 3)
	tower:PivotTo(base * CFrame.new(0, 3.35, 0))
	tower.Parent = g

	-- Tower-specific storytelling props on the stand corners
	buildStandProps(g, base, towerId)

	-- Lectern nameplate with brass bezel
	gp("PlaqueStand", Vector3.new(1.2, 1.3, 1.0), CFrame.new(0, 1.05, 4.9), CHARCOAL, Enum.Material.Metal)
	gp("PlaqueBezel", Vector3.new(9.1, 2.7, 0.34), CFrame.new(0, 1.55, 5.05) * CFrame.Angles(math.rad(-16), 0, 0), BRASS, Enum.Material.Metal)
	local plaque = ModelBuilder.SignBoard(g, "StandPlaque", Vector3.new(8.6, 2.3, 0.4),
		base * CFrame.new(0, 1.55, 5.15) * CFrame.Angles(math.rad(-16), 0, 0),
		CHARCOAL, def.Name .. "\n" .. def.Role, CREAM)
	local pr = prompt(plaque, "View Tower", def.Name, 13)
	pr.Triggered:Connect(function(player)
		OpenScreen:FireClient(player, "Towers", towerId)
	end)

	-- Cantilevered showcase spotlight mounted to the banner pole
	gp("LampArmV", 0.22, 0.45, 0.22, CFrame.new(0, 15.2, -4.6), BRASS, Enum.Material.Metal).CastShadow = false
	gp("LampArmH", 0.22, 0.22, 5.9, CFrame.new(0, 15.35, -1.7), BRASS, Enum.Material.Metal).CastShadow = false
	gp("LampHousing", 1.5, 1.9, 1.9, CFrame.new(0, 14.55, 1.1) * CFrame.Angles(0, 0, math.rad(90)),
		TEAL_DARK, Enum.Material.Metal, Enum.PartType.Cylinder).CastShadow = false
	gp("LampBezel", 0.24, 2.1, 2.1, CFrame.new(0, 13.85, 1.1) * CFrame.Angles(0, 0, math.rad(90)),
		BRASS, Enum.Material.Metal, Enum.PartType.Cylinder).CastShadow = false
	local lampBall = gp("StandLamp", Vector3.new(0.85, 0.85, 0.85), CFrame.new(0, 13.8, 1.1),
		Color3.fromRGB(255, 232, 185), Enum.Material.Neon, Enum.PartType.Ball)
	lampBall.CastShadow = false
	addLight(lampBall, "Spot", Color3.fromRGB(255, 230, 185), 1.65, 18, false, 68)
	addLight(lampBall, "Point", Color3.fromRGB(255, 228, 185), 0.35, 14, false)
end

-- ===== Dining tables and benches (four sets with condiment caddies & varied dishes) =====
local function diningTable(cx, cz, ry, variant)
	local g = Instance.new("Model")
	g.Name = "LobbyTable"
	g.Parent = lobby
	local base = CFrame.new(CX + cx, 0, cz) * CFrame.Angles(0, math.rad(ry), 0)
	P(g, "TableTop", Vector3.new(10, 0.45, 4.6), base * CFrame.new(0, 2.9, 0), WOOD, Enum.Material.WoodPlanks, nil, true)
	P(g, "TableEdge", Vector3.new(10.3, 0.3, 4.9), base * CFrame.new(0, 2.6, 0), WOOD_DARK, Enum.Material.Wood)
	P(g, "TableStretcher", Vector3.new(8.6, 0.24, 0.32), base * CFrame.new(0, 0.95, 0), CHARCOAL, Enum.Material.Metal).CastShadow = false
	for _, sx in { -4.4, 4.4 } do
		for _, sz in { -1.9, 1.9 } do
			P(g, "TableLeg", Vector3.new(0.45, 2.7, 0.45), base * CFrame.new(sx, 1.35, sz), CHARCOAL, Enum.Material.Metal)
			P(g, "TableFoot", Vector3.new(0.62, 0.16, 0.62), base * CFrame.new(sx, 0.26, sz), BRASS, Enum.Material.Metal).CastShadow = false
		end
	end
	for _, sz in { -3.6, 3.6 } do
		P(g, "Bench", Vector3.new(9.2, 0.4, 1.6), base * CFrame.new(0, 1.7, sz), WOOD, Enum.Material.WoodPlanks, nil, true)
		P(g, "BenchEdge", Vector3.new(9.4, 0.22, 1.72), base * CFrame.new(0, 1.48, sz), WOOD_DARK, Enum.Material.Wood).CastShadow = false
		for _, sx in { -4, 4 } do
			P(g, "BenchLeg", Vector3.new(0.4, 1.6, 1.3), base * CFrame.new(sx, 0.8, sz), CHARCOAL, Enum.Material.Metal)
		end
	end

	-- Condiment caddy + napkin holder
	local caddyX = variant % 2 == 0 and -0.4 or 0.5
	P(g, "CaddyBase", Vector3.new(1.5, 0.14, 1.0), base * CFrame.new(caddyX, 3.2, 0), SILVER, Enum.Material.Metal).CastShadow = false
	P(g, "Ketchup", Vector3.new(0.75, 0.38, 0.38), base * CFrame.new(caddyX - 0.38, 3.6, -0.2) * CFrame.Angles(0, 0, math.rad(90)),
		RED, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder).CastShadow = false
	P(g, "Mustard", Vector3.new(0.7, 0.36, 0.36), base * CFrame.new(caddyX - 0.38, 3.58, 0.22) * CFrame.Angles(0, 0, math.rad(90)),
		GOLD, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder).CastShadow = false
	P(g, "NapkinHolder", Vector3.new(0.5, 0.65, 0.8), base * CFrame.new(caddyX + 0.35, 3.56, 0), SILVER, Enum.Material.Metal).CastShadow = false

	-- Varied lunch trays per seat
	local trayColors = { Color3.fromRGB(240, 120, 60), SAGE, CREAM_WARM }
	for i = -1, 1 do
		local px = i * 3.1
		local pz = ((i + variant) % 2 == 0) and 1.15 or -1.15
		local yaw = ((i * 7 + variant * 5) % 15) - 7
		local trayCF = base * CFrame.new(px, 3.2, pz) * CFrame.Angles(0, math.rad(yaw), 0)
		local tc = trayColors[((i + variant) % #trayColors) + 1]
		P(g, "Tray", Vector3.new(2.0, 0.14, 1.5), trayCF, tc).CastShadow = false

		if (i + variant) % 3 == 0 then
			-- Soup bowl + apple
			P(g, "SoupBowl", Vector3.new(0.4, 0.95, 0.95), trayCF * CFrame.new(-0.38, 0.25, 0) * CFrame.Angles(0, 0, math.rad(90)),
				CREAM, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder).CastShadow = false
			P(g, "BowlSoup", Vector3.new(0.14, 0.78, 0.78), trayCF * CFrame.new(-0.38, 0.42, 0) * CFrame.Angles(0, 0, math.rad(90)),
				Color3.fromRGB(255, 160, 60), Enum.Material.Neon, Enum.PartType.Cylinder).CastShadow = false
			local ap = ModelBuilder.Apple(g, Vector3.zero, 0.68, APPLE_RED)
			ap:PivotTo(trayCF * CFrame.new(0.55, 0.42, 0.15))
		elseif (i + variant) % 3 == 1 then
			-- Toast sandwich + milk carton + straw
			P(g, "ToastPlate", Vector3.new(0.1, 1.05, 1.05), trayCF * CFrame.new(-0.4, 0.12, 0) * CFrame.Angles(0, 0, math.rad(90)),
				CREAM, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder).CastShadow = false
			P(g, "Sandwich", Vector3.new(0.68, 0.28, 0.68), trayCF * CFrame.new(-0.4, 0.28, 0) * CFrame.Angles(0, math.rad(25), 0),
				Color3.fromRGB(242, 204, 138), Enum.Material.SmoothPlastic, Enum.PartType.Wedge).CastShadow = false
			P(g, "MilkBox", Vector3.new(0.62, 0.95, 0.62), trayCF * CFrame.new(0.55, 0.54, -0.1), CREAM).CastShadow = false
			P(g, "MilkStripe", Vector3.new(0.66, 0.32, 0.66), trayCF * CFrame.new(0.55, 0.32, -0.1), Color3.fromRGB(90, 170, 240)).CastShadow = false
			P(g, "Straw", Vector3.new(0.08, 0.5, 0.08), trayCF * CFrame.new(0.62, 1.12, -0.05) * CFrame.Angles(0, 0, math.rad(-18)), RED).CastShadow = false
		else
			-- Classic apple + milk carton
			local ap = ModelBuilder.Apple(g, Vector3.zero, 0.78, APPLE_RED)
			ap:PivotTo(trayCF * CFrame.new(-0.45, 0.46, 0))
			P(g, "MilkBox", Vector3.new(0.65, 1.0, 0.65), trayCF * CFrame.new(0.58, 0.56, 0), CREAM).CastShadow = false
			P(g, "MilkStripe", Vector3.new(0.69, 0.34, 0.69), trayCF * CFrame.new(0.58, 0.34, 0), Color3.fromRGB(90, 170, 240)).CastShadow = false
		end
	end
	ModelBuilder.Fork(g, base * CFrame.new(1.6, 3.35, 1.0) * CFrame.Angles(math.rad(90), 0, math.rad(30)), 0.55, SILVER)

	-- Jay's inventor notebook & pencil at the southeast table
	if variant == 2 then
		P(g, "Notebook", Vector3.new(1.4, 0.14, 1.8), base * CFrame.new(-3.6, 3.22, -1.3) * CFrame.Angles(0, math.rad(-22), 0),
			TEAL, Enum.Material.SmoothPlastic).CastShadow = false
		P(g, "NotebookPage", Vector3.new(1.22, 0.16, 1.6), base * CFrame.new(-3.6, 3.24, -1.3) * CFrame.Angles(0, math.rad(-22), 0),
			CREAM, Enum.Material.SmoothPlastic).CastShadow = false
		P(g, "Pencil", Vector3.new(0.1, 1.1, 0.1), base * CFrame.new(-2.8, 3.25, -0.8) * CFrame.Angles(math.rad(90), 0, math.rad(42)),
			GOLD, Enum.Material.Wood, Enum.PartType.Cylinder).CastShadow = false
	end
end
diningTable(-26, 26, 0, 1)
diningTable(26, 26, 0, 2)
diningTable(-26, -14, 90, 3)
diningTable(26, -14, 90, 4)

-- ===== Wall decor: framed posters / west-facing clock / aisle banners / cork bulletin board =====
framedSign("Poster1", 7, 9, -58.6, 10.5, -36, 90, CREAM, "Wash your hands\nbefore you eat!", TEAL_DARK, WOOD_DARK, false)
framedSign("Poster2", 7, 9, -58.6, 10.5, 36, 90, RED, "No playing with food\n(forks excepted)", Color3.fromRGB(255, 240, 210), WOOD_DARK, false)
framedSign("Poster3", 7, 9, 58.6, 10.5, -36, -90, TEAL, "Line up for lunch\nHead northwest", CREAM, WOOD_DARK, false)
framedSign("Poster4", 7, 9, 58.6, 10.5, 36, -90, CREAM, "Today's special\nApple Fork", RED, WOOD_DARK, false)
framedSign("PrincipalNotice", 20, 3.2, 0, 15.8, 43.4, 180, CHARCOAL, "Principal's notice: one fork per person!", GOLD, BRASS, false)

-- Center east-wall clock (cylinder face oriented West -X, with hour ticks, 3:12 hands, and shelf)
do
	local rim = partCF(lobby, "ClockRim", 0.45, 6.2, 6.2,
		CFrame.new(CX + 58.65, 13.8, 0), CHARCOAL, Enum.Material.Metal, Enum.PartType.Cylinder)
	rim.CastShadow = false
	local bezel = partCF(lobby, "ClockBezel", 0.52, 5.75, 5.75,
		CFrame.new(CX + 58.55, 13.8, 0), BRASS, Enum.Material.Metal, Enum.PartType.Cylinder)
	bezel.CastShadow = false
	local clockFace = partCF(lobby, "Clock", 0.55, 5.2, 5.2,
		CFrame.new(CX + 58.45, 13.8, 0), CREAM, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
	clockFace.CastShadow = false
	for i = 0, 11 do
		local a = (i / 12) * math.pi * 2
		local tickLen = (i % 3 == 0) and 0.55 or 0.3
		local tickW = (i % 3 == 0) and 0.18 or 0.1
		partCF(lobby, "ClockTick", 0.14, tickLen, tickW,
			CFrame.new(CX + 58.15, 13.8 + math.cos(a) * 2.15, math.sin(a) * 2.15) * CFrame.Angles(a, 0, 0),
			CHARCOAL, Enum.Material.Metal).CastShadow = false
	end
	local hAng = math.rad(96)
	local mAng = math.rad(72)
	partCF(lobby, "ClockHour", 0.16, 1.45, 0.2,
		CFrame.new(CX + 58.08, 13.8 + math.cos(hAng) * 0.62, math.sin(hAng) * 0.62) * CFrame.Angles(hAng, 0, 0), CHARCOAL).CastShadow = false
	partCF(lobby, "ClockMinute", 0.14, 2.05, 0.14,
		CFrame.new(CX + 58.04, 13.8 + math.cos(mAng) * 0.9, math.sin(mAng) * 0.9) * CFrame.Angles(mAng, 0, 0), RED).CastShadow = false
	ball("ClockCenterPin", 0.4, 58.0, 13.8, 0, BRASS, Enum.Material.Metal)
	decor("ClockShelf", 1.2, 0.36, 7.2, 58.2, 9.8, 0, WOOD_DARK, Enum.Material.Wood).CastShadow = false
end

-- Hanging aisle banners (double brass cords, crossbar, double-sided lettering, diamond finials)
for _, sx in { -12, 12 } do
	for _, dx in { -1.6, 1.6 } do
		decor("AisleBannerCord", 0.1, 2.4, 0.1, sx + dx, WALL_H - 1.8, 18, BRASS, Enum.Material.Metal).CastShadow = false
	end
	decor("AisleBannerBar", 5.6, 0.24, 0.24, sx, 16.0, 18, BRASS, Enum.Material.Metal).CastShadow = false
	local bannerText = sx < 0 and "CAFETERIA" or "DEFENSE"
	local banner = sign("AisleBanner", 4.6, 8.5, sx, 11.4, 18, 0, sx < 0 and RED or TEAL_DARK,
		bannerText, CREAM, Enum.Material.Fabric)
	local backGui = Instance.new("SurfaceGui")
	backGui.Face = Enum.NormalId.Front
	backGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	backGui.PixelsPerStud = 40
	backGui.Parent = banner
	local backLabel = Instance.new("TextLabel")
	backLabel.Size = UDim2.fromScale(1, 1)
	backLabel.BackgroundTransparency = 1
	backLabel.Text = bannerText
	backLabel.TextColor3 = CREAM
	backLabel.Font = Enum.Font.GothamBlack
	backLabel.TextScaled = true
	backLabel.TextWrapped = true
	backLabel.Parent = backGui

	decor("AisleBannerTrim", 4.8, 0.55, 0.45, sx, 7.2, 18, GOLD, Enum.Material.Metal)
	for _, tx in { -1.4, 1.4 } do
		partCF(lobby, "AisleBannerTip", 1.2, 1.2, 0.35,
			CFrame.new(CX + sx + tx, 6.55, 18) * CFrame.Angles(0, 0, math.rad(45)),
			sx < 0 and RED or TEAL_DARK, Enum.Material.Fabric).CastShadow = false
	end
end

-- South-wall cork bulletin board (southeast wall, clear of window at x=30 and pilaster at x=56)
do
	framedSign("BulletinHeader", 10.4, 1.6, 45.5, 8.9, 43.18, 180, TEAL_DARK, "CLUBS & INVENTIONS", CREAM, WOOD_DARK, false)
	decor("CorkBoard", 10.4, 5.4, 0.3, 45.5, 5.3, 43.22, WOOD_WARM, Enum.Material.Wood).CastShadow = false
	for _, dy in { -2.85, 2.85 } do
		decor("CorkFrameH", 11.1, 0.35, 0.45, 45.5, 5.3 + dy, 43.18, WOOD_DARK, Enum.Material.Wood).CastShadow = false
	end
	for _, dx in { -5.375, 5.375 } do
		decor("CorkFrameV", 0.35, 5.35, 0.45, 45.5 + dx, 5.3, 43.18, WOOD_DARK, Enum.Material.Wood).CastShadow = false
	end
	local noteSpecs = {
		{ -3.2, 6.4, 1.9, 1.5, CREAM, 6 },
		{ -1.0, 5.2, 1.8, 2.0, Color3.fromRGB(255, 232, 150), -8 },
		{ 1.3, 6.2, 2.1, 1.6, Color3.fromRGB(190, 238, 226), 4 },
		{ 3.4, 4.9, 1.7, 2.1, Color3.fromRGB(250, 210, 205), -5 },
		{ -2.4, 3.9, 2.0, 1.3, Color3.fromRGB(220, 236, 255), 9 },
	}
	for _, n in noteSpecs do
		local noteCF = CFrame.new(CX + 45.5 + n[1], n[2], 43.0) * CFrame.Angles(0, 0, math.rad(n[6]))
		partCF(lobby, "BulletinNote", n[3], n[4], 0.08, noteCF, n[5], Enum.Material.SmoothPlastic).CastShadow = false
		partCF(lobby, "BulletinPin", 0.22, 0.22, 0.16, noteCF * CFrame.new(0, n[4] * 0.36, -0.05), RED, Enum.Material.Metal).CastShadow = false
	end
end

-- ===== Corner & perimeter storytelling props =====
-- Apple Soda vending machine (southwest along south wall)
do
	local g = Instance.new("Model")
	g.Name = "VendingMachine"
	g.Parent = lobby
	local base = CFrame.new(CX - 42, 0.18, 41.4) * CFrame.Angles(0, math.rad(180), 0)
	partCF(g, "Body", 5.2, 8.2, 3.2, base * CFrame.new(0, 4.1, 0), RED, Enum.Material.Metal, nil, true)
	partCF(g, "Header", 5.4, 1.2, 3.4, base * CFrame.new(0, 7.8, 0), TEAL_DARK, Enum.Material.Metal)
	partCF(g, "Backing", 3.2, 4.2, 0.4, base * CFrame.new(-0.6, 4.9, 1.3), CHARCOAL, Enum.Material.SmoothPlastic)
	local glass = partCF(g, "FrontGlass", 3.1, 4.1, 0.14, base * CFrame.new(-0.6, 4.9, 1.56), Color3.fromRGB(200, 238, 252), Enum.Material.Glass)
	glass.Transparency = 0.45
	glass.CastShadow = false
	for row = 0, 2 do
		partCF(g, "Shelf", 3.0, 0.12, 0.5, base * CFrame.new(-0.6, 3.55 + row * 1.25, 1.35), SILVER, Enum.Material.Metal).CastShadow = false
		for col = 0, 3 do
			local canCol = ({ APPLE_RED, TEAL, GOLD, Color3.fromRGB(120, 210, 110) })[(row + col) % 4 + 1]
			partCF(g, "Can", 0.58, 0.44, 0.44,
				base * CFrame.new(-1.65 + col * 0.7, 3.92 + row * 1.25, 1.35) * CFrame.Angles(0, 0, math.rad(90)),
				canCol, Enum.Material.Metal, Enum.PartType.Cylinder).CastShadow = false
		end
	end
	partCF(g, "Keypad", 1.1, 1.9, 0.2, base * CFrame.new(1.75, 4.7, 1.58), CHARCOAL, Enum.Material.Metal).CastShadow = false
	partCF(g, "Display", 0.85, 0.5, 0.22, base * CFrame.new(1.75, 5.4, 1.59), Color3.fromRGB(110, 255, 180), Enum.Material.Neon).CastShadow = false
	partCF(g, "DispenserSlot", 3.1, 1.25, 0.35, base * CFrame.new(-0.6, 1.45, 1.5), CHARCOAL, Enum.Material.Metal).CastShadow = false
	ModelBuilder.SignBoard(g, "VendingSign", Vector3.new(4.4, 0.85, 0.2), base * CFrame.new(0, 7.8, 1.72), GOLD, "APPLE SODA", Color3.fromRGB(60, 40, 10), Enum.Material.Metal)
end

-- Stainless water fountain (southeast along south wall)
do
	local g = Instance.new("Model")
	g.Name = "WaterFountain"
	g.Parent = lobby
	local base = CFrame.new(CX + 26, 0.18, 42.2) * CFrame.Angles(0, math.rad(180), 0)
	partCF(g, "Column", 2.0, 3.6, 1.8, base * CFrame.new(0, 1.8, 0), SILVER, Enum.Material.Metal, nil, true)
	partCF(g, "Basin", 2.4, 0.55, 2.1, base * CFrame.new(0, 3.7, 0.15), SILVER, Enum.Material.Metal, nil, true)
	partCF(g, "Bowl", 1.8, 0.2, 1.4, base * CFrame.new(0, 3.95, 0.2), CHARCOAL, Enum.Material.Metal).CastShadow = false
	partCF(g, "Spout", 0.22, 0.55, 0.22, base * CFrame.new(0, 4.2, -0.35) * CFrame.Angles(math.rad(25), 0, 0), SILVER, Enum.Material.Metal).CastShadow = false
	partCF(g, "TempLed", 0.28, 0.28, 0.15, base * CFrame.new(0.65, 3.1, 0.92), Color3.fromRGB(90, 200, 255), Enum.Material.Neon).CastShadow = false
end

-- Stacked spare cafeteria chairs (west wall recess)
do
	local g = Instance.new("Model")
	g.Name = "StackedChairs"
	g.Parent = lobby
	local base = CFrame.new(CX - 55.2, 0.18, 12) * CFrame.Angles(0, math.rad(76), 0)
	for lvl = 0, 3 do
		local y = 1.6 + lvl * 0.72
		local col = lvl % 2 == 0 and RED or TEAL
		partCF(g, "ChairSeat", 1.9, 0.22, 1.9, base * CFrame.new(0, y, -lvl * 0.08), col, Enum.Material.SmoothPlastic, nil, lvl == 0)
		partCF(g, "ChairBack", 1.9, 1.5, 0.22, base * CFrame.new(0, y + 0.85, -0.85 - lvl * 0.08), col, Enum.Material.SmoothPlastic).CastShadow = false
		if lvl == 0 then
			for _, lx in { -0.8, 0.8 } do
				for _, lz in { -0.8, 0.8 } do
					partCF(g, "ChairLeg", 0.18, 1.55, 0.18, base * CFrame.new(lx, 0.78, lz), SILVER, Enum.Material.Metal)
				end
			end
		end
	end
end

-- Potted plants (terracotta rim + soil + stem + two-tone foliage)
for _, pos in { { -54, -38 }, { 54, -38 }, { -54, 38 }, { 54, 38 }, { -14, -40 }, { 14, -40 } } do
	cyl("PlantPot", 2.7, 3.0, pos[1], 1.35, pos[2], Color3.fromRGB(190, 100, 70), Enum.Material.Concrete, true)
	cyl("PlantRim", 0.42, 3.4, pos[1], 2.55, pos[2], Color3.fromRGB(205, 114, 82), Enum.Material.Concrete)
	cyl("PlantSoil", 0.22, 2.75, pos[1], 2.72, pos[2], WOOD_DARK, Enum.Material.Slate).CastShadow = false
	decor("PlantStem", 0.35, 1.5, 0.35, pos[1], 3.3, pos[2], WOOD_DARK, Enum.Material.Wood).CastShadow = false
	for i = 1, 7 do
		local a = i * 0.9
		local col = i % 2 == 0 and Color3.fromRGB(70, 160, 85) or Color3.fromRGB(92, 182, 98)
		local leaf = ball("PlantLeaf", 1.75 - (i % 2) * 0.25, pos[1] + math.cos(a) * 0.95, 3.7 + (i % 3) * 0.55, pos[2] + math.sin(a) * 0.95,
			col, Enum.Material.Grass)
		leaf.CastShadow = false
	end
end

-- Trash & recycling bins (domed lids + flap + sorting bands)
for _, pos in { { -18, 38, CHARCOAL, TEAL }, { -14.5, 38, TEAL, GOLD }, { 18, 38, CHARCOAL, RED } } do
	cyl("TrashBin", 3.1, 3.5, pos[1], 1.75, pos[2], pos[3], Enum.Material.Metal, true)
	cyl("TrashBand", 0.45, 3.56, pos[1], 2.35, pos[2], pos[4], Enum.Material.SmoothPlastic).CastShadow = false
	cyl("TrashRim", 0.4, 3.8, pos[1], 3.45, pos[2], SILVER, Enum.Material.Metal)
	ball("TrashDome", 2.9, pos[1], 3.5, pos[2], pos[3], Enum.Material.Metal)
	decor("TrashFlap", 1.4, 0.9, 0.22, pos[1], 3.9, pos[2] - 1.15, SILVER, Enum.Material.Metal).CastShadow = false
end

-- Tray return rack (southeast: dishwashing tub + bowls + returned trays)
do
	local g = Instance.new("Model")
	g.Name = "TrayReturn"
	g.Parent = lobby
	local base = CFrame.new(CX + 52, 0, 30) * CFrame.Angles(0, math.rad(-90), 0)
	for _, sx in { -3.4, 3.4 } do
		P(g, "RackPost", Vector3.new(0.4, 7.6, 0.4), base * CFrame.new(sx, 3.8, -1.4), SILVER, Enum.Material.Metal, nil, true)
		P(g, "RackPostF", Vector3.new(0.4, 7.6, 0.4), base * CFrame.new(sx, 3.8, 1.4), SILVER, Enum.Material.Metal)
	end
	for level = 0, 2 do
		P(g, "RackShelf", Vector3.new(7.6, 0.3, 3.2), base * CFrame.new(0, 1.6 + level * 2.6, 0), WOOD_DARK, Enum.Material.Wood, nil, true)
		if level == 0 then
			partCF(g, "DishTub", 5.8, 1.0, 2.4, base * CFrame.new(0, 2.25, 0), SLATE_STONE, Enum.Material.Plastic).CastShadow = false
			for bx = -1.6, 1.6, 1.6 do
				partCF(g, "TubBowl", 0.42, 1.15, 1.15, base * CFrame.new(bx, 2.65, 0) * CFrame.Angles(0, 0, math.rad(90)), CREAM, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder).CastShadow = false
			end
		else
			for i = -1, 1 do
				P(g, "ReturnedTray", Vector3.new(2.0, 0.18, 1.5),
					base * CFrame.new(i * 2.4, 1.95 + level * 2.6, 0) * CFrame.Angles(0, math.rad(i * 7), 0),
					i == 0 and SAGE or Color3.fromRGB(240, 120, 60)).CastShadow = false
			end
		end
	end
	ModelBuilder.SignBoard(g, "TrayReturnSign", Vector3.new(7.6, 1.7, 0.35),
		base * CFrame.new(0, 8.6, 0), TEAL_DARK, "TRAY RETURN", CREAM)
end

-- Southwest supply crates (with wood strapping + open apple crate)
for i, pos in { { -52, 1.6, 30 }, { -48.5, 1.6, 31 }, { -50.2, 4.7, 30.4 } } do
	local ry = i * 14
	box("Crate", 3.2, 3.2, 3.2, pos[1], pos[2], pos[3], Color3.fromRGB(196, 158, 110), Enum.Material.Wood, ry)
	decor("CrateBand", 3.28, 0.36, 3.28, pos[1], pos[2] + 1.0, pos[3], WOOD_DARK, Enum.Material.Wood, ry).CastShadow = false
	if i == 3 then
		decor("CrateRim", 3.1, 0.25, 3.1, pos[1], pos[2] + 1.62, pos[3], CHARCOAL, Enum.Material.Wood, ry).CastShadow = false
		for _, ax in { -0.55, 0.55 } do
			local ap = ModelBuilder.Apple(lobby, Vector3.zero, 0.85, ax > 0 and APPLE_RED or Color3.fromRGB(120, 195, 85))
			ap:PivotTo(CFrame.new(CX + pos[1] + ax, pos[2] + 1.95, pos[3]))
		end
	end
end

-- Janitor's closet door (east wall, sized cleanly beneath the high window sill) + louvers + broom + wet floor sign
do
	box("JanitorDoorFrame", 0.7, 8.0, 6.0, 58.75, 4.0, 14, WOOD_DARK, Enum.Material.Wood)
	box("JanitorDoor", 0.5, 7.6, 5.2, 58.65, 3.8, 14, Color3.fromRGB(110, 130, 140), Enum.Material.Wood)
	for s = 0, 3 do
		decor("JanitorVent", 0.56, 0.2, 3.0, 58.6, 1.3 + s * 0.4, 14, CHARCOAL, Enum.Material.Metal).CastShadow = false
	end
	sign("JanitorSign", 4.4, 1.2, 58.2, 6.6, 14, -90, CHARCOAL, "Janitor's Closet", CREAM)
	ball("JanitorKnob", 0.5, 58.15, 3.7, 11.9, GOLD, Enum.Material.Metal)
	partCF(lobby, "BroomStick", 0.16, 4.4, 0.16,
		CFrame.new(CX + 57.6, 2.3, 18.2) * CFrame.Angles(0, 0, math.rad(-10)), WOOD, Enum.Material.Wood).CastShadow = false
	decor("BroomHead", 0.45, 0.75, 1.4, 57.3, 0.55, 18.2, Color3.fromRGB(220, 190, 120), Enum.Material.Fabric).CastShadow = false
	local wBase = CFrame.new(CX + 55.2, 0.18, 17.5) * CFrame.Angles(0, math.rad(-35), 0)
	partCF(lobby, "WetSignA", 1.4, 2.2, 0.14, wBase * CFrame.new(0, 1.05, 0.32) * CFrame.Angles(math.rad(-16), 0, 0), GOLD, Enum.Material.Plastic).CastShadow = false
	partCF(lobby, "WetSignB", 1.4, 2.2, 0.14, wBase * CFrame.new(0, 1.05, -0.32) * CFrame.Angles(math.rad(16), 0, 0), GOLD, Enum.Material.Plastic).CastShadow = false
	partCF(lobby, "WetSignTop", 1.45, 0.22, 0.24, wBase * CFrame.new(0, 2.1, 0), GOLD, Enum.Material.Plastic).CastShadow = false
end

-- ===== NPCs (greeting/tutorial dialogue, no quest system yet) =====
local npcs = {}
local function makeNPC(name: string, role: string, accent: Color3, x: number, z: number, ry: number, buildFn, lines: { string })
	local g = Instance.new("Model")
	g.Name = "NPC_" .. name
	g.Parent = lobby
	local base = CFrame.new(CX + x, 0.18, z) * CFrame.Angles(0, math.rad(ry), 0)
	local function np(partName, size, offset, color, material, shape)
		return P(g, partName, size, base * offset, color, material, shape)
	end
	local skin = Color3.fromRGB(245, 205, 170)
	for _, sx in { -0.42, 0.42 } do
		np("Leg", Vector3.new(0.62, 1.5, 0.7), CFrame.new(sx, 0.95, 0), CHARCOAL)
		np("Shoe", Vector3.new(0.66, 0.32, 1.05), CFrame.new(sx, 0.16, 0.16), Color3.fromRGB(38, 36, 46))
	end
	buildFn(np, base, skin, g)
	local head = np("Head", Vector3.new(1.4, 1.4, 1.4), CFrame.new(0, 4.4, 0), skin, nil, Enum.PartType.Ball)
	for _, sx in { -0.3, 0.3 } do
		np("Eye", Vector3.new(0.18, 0.24, 0.18), CFrame.new(sx, 4.55, 0.64), CHARCOAL, nil, Enum.PartType.Ball).CastShadow = false
		local cheek = np("Cheek", Vector3.new(0.34, 0.2, 0.12), CFrame.new(sx * 1.7, 4.28, 0.6), Color3.fromRGB(250, 170, 160), nil, Enum.PartType.Ball)
		cheek.CastShadow = false
	end
	np("Smile", Vector3.new(0.5, 0.12, 0.1), CFrame.new(0, 4.12, 0.67), Color3.fromRGB(150, 80, 70)).CastShadow = false
	ModelBuilder.NameTag(g, (base * CFrame.new(0, 6.15, 0)).Position, name, role, accent)
	local pr = prompt(head, "Talk", name, 11)
	pr.Triggered:Connect(function(player)
		NpcDialogue:FireClient(player, { Name = name, Role = role, Lines = lines })
	end)
	g.WorldPivot = base
	table.insert(npcs, { Model = g, Base = base, Phase = math.random() * 6 })
	return g
end

-- Lunch Lady Mei (behind the serving counter)
makeNPC("Lunch Lady Mei", "Serving Counter · Lunch Lady", GOLD, -38, -42.9, 0, function(np, base, skin, g)
	np("Torso", Vector3.new(1.8, 1.95, 1.0), CFrame.new(0, 2.68, 0), Color3.fromRGB(240, 140, 90))
	np("Apron", Vector3.new(1.55, 1.8, 0.14), CFrame.new(0, 2.5, 0.55), CREAM)
	np("ApronPocket", Vector3.new(0.8, 0.6, 0.16), CFrame.new(0, 2.05, 0.58), Color3.fromRGB(235, 225, 205))
	for _, sx in { -1.22, 1.22 } do
		np("Arm", Vector3.new(0.55, 1.7, 0.6), CFrame.new(sx, 2.72, 0) * CFrame.Angles(math.rad(-18), 0, math.rad(sx < 0 and 10 or -10)),
			Color3.fromRGB(240, 140, 90))
		np("Hand", Vector3.new(0.55, 0.55, 0.55), CFrame.new(sx * 1.08, 1.95, 0.3), skin, nil, Enum.PartType.Ball)
	end
	np("HatBand", Vector3.new(0.6, 1.75, 1.75), CFrame.new(0, 5.25, 0) * CFrame.Angles(0, 0, math.rad(90)), CREAM, nil, Enum.PartType.Cylinder)
	np("HatPuff", Vector3.new(1.95, 1.95, 1.95), CFrame.new(0, 6.0, 0), CREAM, nil, Enum.PartType.Ball)
	np("HatPuffL", Vector3.new(1.25, 1.25, 1.25), CFrame.new(-0.72, 5.68, 0), CREAM, nil, Enum.PartType.Ball)
	np("HatPuffR", Vector3.new(1.25, 1.25, 1.25), CFrame.new(0.72, 5.68, 0), CREAM, nil, Enum.PartType.Ball)
	np("LadleHandle", Vector3.new(0.16, 2.2, 0.16), CFrame.new(1.45, 2.9, 0.55) * CFrame.Angles(math.rad(-24), 0, math.rad(-14)), SILVER, Enum.Material.Metal)
	np("LadleCup", Vector3.new(0.85, 0.4, 0.85), CFrame.new(1.72, 3.95, 0.95), SILVER, Enum.Material.Metal, Enum.PartType.Ball)
	np("LadleSoup", Vector3.new(0.68, 0.26, 0.68), CFrame.new(1.72, 4.08, 0.95), Color3.fromRGB(255, 150, 60), Enum.Material.Neon, Enum.PartType.Ball)
end, {
	"Oh my, a new student! Welcome to the cafeteria lobby. Eat up — you'll need your strength to defend the Fork Vault.",
	"The Principal has ordered one fork per person again… so the students invented apple-fork towers. Clever, right?",
	"When you're ready, head through the PLAY portal to the north, or press the PLAY button on the left. And check out your towers on the showcase stands first!",
	"The soup is free. A second fork… shh, don't let the Principal hear.",
})

-- Student Jay (by the southeast dining table)
makeNPC("Jay", "Student", TEAL, 21, 21.5, -135, function(np, base, skin, g)
	np("Torso", Vector3.new(1.65, 1.85, 0.92), CFrame.new(0, 2.62, 0), Color3.fromRGB(250, 190, 60))
	np("Backpack", Vector3.new(1.3, 1.6, 0.68), CFrame.new(0, 2.85, -0.82), Color3.fromRGB(235, 100, 60))
	np("BackpackFlap", Vector3.new(1.35, 0.55, 0.72), CFrame.new(0, 3.52, -0.82), Color3.fromRGB(200, 75, 45))
	for _, sx in { -1.14, 1.14 } do
		np("Arm", Vector3.new(0.52, 1.62, 0.57), CFrame.new(sx, 2.68, 0), Color3.fromRGB(250, 190, 60))
		np("Hand", Vector3.new(0.52, 0.52, 0.52), CFrame.new(sx, 1.8, 0), skin, nil, Enum.PartType.Ball)
	end
	np("Hair", Vector3.new(1.5, 0.85, 1.5), CFrame.new(0, 4.95, -0.08), Color3.fromRGB(70, 50, 35), nil, Enum.PartType.Ball)
	np("HairTuft", Vector3.new(0.2, 0.75, 0.2), CFrame.new(0.22, 5.6, 0) * CFrame.Angles(0, 0, math.rad(-26)), Color3.fromRGB(70, 50, 35))
	np("Toast", Vector3.new(0.72, 0.72, 0.15), CFrame.new(0.28, 4.02, 0.72) * CFrame.Angles(math.rad(8), 0, math.rad(-12)), Color3.fromRGB(245, 215, 160))
	ModelBuilder.Fork(g, base * CFrame.new(-1.3, 1.9, 0.35) * CFrame.Angles(math.rad(160), 0, 0), 0.6, GOLD)
end, {
	"I just held out for 15 waves! The trick: put a Chopstick Sniper on the serving-counter high ground — it picks off the hidden Undercover Principal and the drones.",
	"The Milk Carton Freezer's slow is so good. Doesn't matter how fast a Late Runner runs.",
	"Place a Tray Stacker early — it produces forks every wave, and late-game upgrades all depend on it.",
	"Shh — I've got a second fork hidden in my backpack. F students are inventors, after all!",
})

-- Janitor Old Chen (by the janitor's closet on the east wall)
makeNPC("Old Chen", "Janitor", Color3.fromRGB(140, 200, 150), 52, 8, -90, function(np, base, skin, g)
	np("Torso", Vector3.new(1.75, 1.9, 0.98), CFrame.new(0, 2.65, 0), Color3.fromRGB(90, 140, 130))
	np("VestStripe", Vector3.new(1.8, 0.4, 1.02), CFrame.new(0, 2.45, 0), Color3.fromRGB(255, 220, 80), Enum.Material.Neon)
	for _, sx in { -1.18, 1.18 } do
		np("Arm", Vector3.new(0.55, 1.7, 0.6), CFrame.new(sx, 2.7, 0), Color3.fromRGB(90, 140, 130))
		np("Hand", Vector3.new(0.55, 0.55, 0.55), CFrame.new(sx, 1.82, 0), skin, nil, Enum.PartType.Ball)
	end
	np("Cap", Vector3.new(0.45, 1.55, 1.55), CFrame.new(0, 5.12, 0) * CFrame.Angles(0, 0, math.rad(90)), TEAL_DARK, nil, Enum.PartType.Cylinder)
	np("CapBrim", Vector3.new(1.15, 0.12, 0.85), CFrame.new(0, 4.98, 0.88), TEAL_DARK)
	np("Mustache", Vector3.new(0.8, 0.2, 0.14), CFrame.new(0, 4.24, 0.66), Color3.fromRGB(200, 200, 205))
	np("MopStick", Vector3.new(0.16, 4.6, 0.16), CFrame.new(1.55, 2.5, 0.4) * CFrame.Angles(math.rad(10), 0, math.rad(-12)), WOOD, Enum.Material.Wood)
	for i = 1, 5 do
		local a = i * 1.26
		np("MopStrand", Vector3.new(0.3, 1.15, 0.3),
			CFrame.new(1.95 + math.cos(a) * 0.32, 0.62, 0.72 + math.sin(a) * 0.32) * CFrame.Angles(math.cos(a) * 0.35, 0, math.sin(a) * 0.35),
			Color3.fromRGB(225, 220, 205), Enum.Material.Fabric)
	end
	np("Bucket", Vector3.new(1.7, 2.1, 2.1), CFrame.new(-1.9, 0.85, 0.7) * CFrame.Angles(0, 0, math.rad(90)),
		Color3.fromRGB(240, 190, 60), Enum.Material.Metal, Enum.PartType.Cylinder)
	np("BucketWater", Vector3.new(0.25, 1.85, 1.85), CFrame.new(-1.9, 1.62, 0.7) * CFrame.Angles(0, 0, math.rad(90)),
		Color3.fromRGB(140, 210, 240), Enum.Material.Glass, Enum.PartType.Cylinder)
end, {
	"Floor's just been mopped, mind you don't slip. …Kidding — this floor will never trip you up.",
	"I've swept this cafeteria for thirty years. The Principal's confiscated more forks than I've swept up dust.",
	"After a match, remember to rest in the lobby. As long as the vault holds, the cafeteria still belongs to the students.",
	"See that Apple-Fork Shrine? The students built it themselves. Inventors, the lot of them.",
})

-- ===== Animation: shrine rotation / portal pulsing / NPC idle =====
local t0 = os.clock()
RunService.Heartbeat:Connect(function()
	local t = os.clock() - t0
	if shrineSpinner and shrineSpinner.Parent then
		shrineSpinner:PivotTo(CFrame.new(CX, math.sin(t * 0.9) * 0.22, 0) * CFrame.Angles(0, t * 0.16, 0))
	end
	if portalGlow and portalGlow.Parent then
		portalGlow.Transparency = 0.3 + math.sin(t * 2.4) * 0.1
	end
	for _, npc in npcs do
		if npc.Model.Parent then
			local bob = math.sin(t * 1.7 + npc.Phase) * 0.07
			local sway = math.sin(t * 0.8 + npc.Phase) * 0.045
			npc.Model:PivotTo(npc.Base * CFrame.new(0, bob, 0) * CFrame.Angles(0, sway, 0))
		end
	end
end)

-- Ambient floating dust motes
do
	local anchor = decor("LobbyDustAnchor", 1, 1, 1, 0, 10, 0, CHARCOAL)
	anchor.Transparency = 1
	anchor.CastShadow = false
	local dust = Instance.new("ParticleEmitter")
	dust.Color = ColorSequence.new(Color3.fromRGB(255, 240, 210))
	dust.Size = NumberSequence.new(0.14)
	dust.Transparency = NumberSequence.new(0.74)
	dust.Lifetime = NumberRange.new(6, 10)
	dust.Rate = 12
	dust.Speed = NumberRange.new(0.4, 0.9)
	dust.SpreadAngle = Vector2.new(180, 180)
	dust.LightEmission = 0.6
	dust.Parent = anchor
end

print("[Lobby] Cafeteria lobby built:", #lobby:GetDescendants(), "instances")
