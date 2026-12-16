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
local lobby = Instance.new("Folder")
lobby.Name = "Lobby"
lobby.Parent = workspace

-- Palette (matches the match map, with warmer accents)
local CREAM_WALL = Color3.fromRGB(246, 236, 218)
local TEAL = Color3.fromRGB(62, 150, 148)
local TEAL_DARK = Color3.fromRGB(44, 112, 112)
local WOOD = Color3.fromRGB(168, 118, 76)
local WOOD_DARK = Color3.fromRGB(128, 86, 54)
local RED = Color3.fromRGB(205, 60, 55)
local RED_DARK = Color3.fromRGB(168, 44, 48)
local CHARCOAL = Color3.fromRGB(52, 50, 64)
local SILVER = Color3.fromRGB(205, 210, 218)
local GOLD = Color3.fromRGB(255, 196, 64)
local CREAM = Color3.fromRGB(250, 243, 228)
local APPLE_RED = Color3.fromRGB(226, 48, 48)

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

-- ===== Floor: base + warm checkerboard + central red carpet =====
box("LobbyFloorBase", 120, 2, 90, 0, -0.88, 0, Color3.fromRGB(120, 116, 110), Enum.Material.Concrete)
for gx = -14, 14 do
	for gz = -10, 10 do
		local light = (gx + gz) % 2 == 0
		local tile = decor("LobbyTile", 4, 0.18, 4, gx * 4, 0.09, gz * 4,
			light and Color3.fromRGB(242, 232, 210) or Color3.fromRGB(222, 196, 168),
			Enum.Material.SmoothPlastic)
		tile.CastShadow = false
	end
end
-- Red carpet walkway (spawn → shrine → portal) + gold trim
local carpet = decor("LobbyCarpet", 11, 0.3, 84, 0, 0.2, -1, RED_DARK, Enum.Material.Fabric)
carpet.CastShadow = false
for _, sx in { -5.3, 5.3 } do
	decor("CarpetTrim", 0.5, 0.34, 84, sx, 0.22, -1, GOLD, Enum.Material.Metal).CastShadow = false
end
-- Circular medallion in front of the shrine
cyl("Medallion", 0.34, 17, 0, 0.2, 0, Color3.fromRGB(120, 40, 44), Enum.Material.Fabric)
cyl("MedallionRing", 0.38, 18.2, 0, 0.18, 0, GOLD, Enum.Material.Metal)

-- ===== Walls (cream walls + teal wainscoting + wooden cornice) =====
local WALL_H = 18
local function wallRun(name, sx, sz, x, z)
	box(name, sx, WALL_H, sz, x, WALL_H / 2, z, CREAM_WALL)
	local inward = 1.3
	if sx > sz then
		local iz = z > 0 and z - inward or z + inward
		decor(name .. "Wainscot", sx, 5.4, 0.5, x, 2.7, iz, TEAL, Enum.Material.SmoothPlastic)
		decor(name .. "Skirting", sx, 0.9, 0.7, x, 0.45, iz, TEAL_DARK)
		decor(name .. "Cornice", sx, 1.2, 0.9, x, WALL_H - 0.6, iz, WOOD_DARK, Enum.Material.Wood)
		decor(name .. "TrimLine", sx, 0.4, 0.65, x, 5.6, iz, GOLD, Enum.Material.Metal)
	else
		local ix = x > 0 and x - inward or x + inward
		decor(name .. "Wainscot", 0.5, 5.4, sz, ix, 2.7, z, TEAL, Enum.Material.SmoothPlastic)
		decor(name .. "Skirting", 0.7, 0.9, sz, ix, 0.45, z, TEAL_DARK)
		decor(name .. "Cornice", 0.9, 1.2, sz, ix, WALL_H - 0.6, z, WOOD_DARK, Enum.Material.Wood)
		decor(name .. "TrimLine", 0.65, 0.4, sz, ix, 5.6, z, GOLD, Enum.Material.Metal)
	end
end
wallRun("LobbyWallNorth", 122, 2, 0, -45)
wallRun("LobbyWallSouth", 122, 2, 0, 45)
wallRun("LobbyWallWest", 2, 92, -60, 0)
wallRun("LobbyWallEast", 2, 92, 60, 0)

-- High windows (east/west walls + both sides of the south wall): glass + wooden frames + fake light
local function window_(x, z, ry)
	local g = Instance.new("Model")
	g.Name = "LobbyWindow"
	g.Parent = lobby
	local base = CFrame.new(CX + x, 12.2, z) * CFrame.Angles(0, math.rad(ry), 0)
	local glass = P(g, "Glass", Vector3.new(12, 6.4, 0.35), base, Color3.fromRGB(196, 232, 250), Enum.Material.Glass)
	glass.Transparency = 0.28
	glass.CastShadow = false
	P(g, "FrameT", Vector3.new(12.8, 0.7, 0.6), base * CFrame.new(0, 3.5, 0.1), WOOD_DARK, Enum.Material.Wood)
	P(g, "FrameB", Vector3.new(12.8, 0.7, 0.6), base * CFrame.new(0, -3.5, 0.1), WOOD_DARK, Enum.Material.Wood)
	for _, sx in { -6.2, 0, 6.2 } do
		P(g, "Mullion", Vector3.new(0.55, 6.4, 0.55), base * CFrame.new(sx, 0, 0.1), WOOD_DARK, Enum.Material.Wood)
	end
end
window_(-58.8, -18, 90)
window_(-58.8, 18, 90)
window_(58.8, -18, -90)
window_(58.8, 18, -90)
window_(-30, 43.8, 180)
window_(30, 43.8, 180)

-- ===== Ceiling beams + pendant lamps + shrine chandelier =====
for i = -2, 2 do
	box("LobbyBeam", 118, 1.5, 1.9, 0, WALL_H - 0.3, i * 18, WOOD_DARK, Enum.Material.Wood, nil, false)
end
local lampIdx = 0
for ix = -2, 2 do
	for iz = -1, 1 do
		if not (ix == 0 and iz == 0) then
			lampIdx += 1
			local x, z = ix * 24, iz * 26
			decor("LampCord", 0.14, 3.2, 0.14, x, WALL_H - 2, z, CHARCOAL).CastShadow = false
			local shade = P(lobby, "LampShade", Vector3.new(2.6, 3.6, 3.6),
				CFrame.new(CX + x, WALL_H - 4.2, z) * CFrame.Angles(0, 0, math.rad(90)),
				TEAL_DARK, Enum.Material.Metal, Enum.PartType.Cylinder)
			shade.CastShadow = false
			local bulb = ball("LampBulb", 1.15, x, WALL_H - 5, z, Color3.fromRGB(255, 226, 160), Enum.Material.Neon)
			bulb.CastShadow = false
			if lampIdx % 2 == 1 then
				local light = Instance.new("PointLight")
				light.Color = Color3.fromRGB(255, 222, 170)
				light.Brightness = 0.8
				light.Range = 36
				light.Shadows = false
				light.Parent = bulb
			end
		end
	end
end
-- Ring chandelier above the shrine
do
	decor("ChandelierCord", 0.18, 4.5, 0.18, 0, WALL_H - 2.4, 0, CHARCOAL).CastShadow = false
	local ring = cyl("ChandelierRing", 0.45, 9, 0, WALL_H - 4.8, 0, GOLD, Enum.Material.Metal)
	ring.CastShadow = false
	for i = 1, 8 do
		local a = (i / 8) * math.pi * 2
		local bulb = ball("ChandelierBulb", 0.85, math.cos(a) * 4.1, WALL_H - 4.4, math.sin(a) * 4.1,
			Color3.fromRGB(255, 230, 175), Enum.Material.Neon)
		bulb.CastShadow = false
	end
	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(255, 228, 180)
	light.Brightness = 1.1
	light.Range = 44
	light.Shadows = false
	local anchor = ball("ChandelierLight", 0.3, 0, WALL_H - 5.4, 0, GOLD, Enum.Material.Neon)
	anchor.Transparency = 1
	light.Parent = anchor
end

-- ===== Entrance archway (south side, behind the spawn point) =====
do
	for _, sx in { -9, 9 } do
		box("ArchPillar", 2.4, 13, 2.4, sx, 6.5, 40, TEAL_DARK, Enum.Material.Wood)
		box("ArchPillarBase", 3.2, 1.6, 3.2, sx, 0.8, 40, CHARCOAL, Enum.Material.Concrete)
		box("ArchPillarCap", 3.2, 1.1, 3.2, sx, 13.4, 40, GOLD, Enum.Material.Metal, nil, false)
		local finial = ModelBuilder.Apple(lobby, Vector3.new(CX + sx, 15.3, 40), 2.2, APPLE_RED)
		finial.Name = "ArchApple"
	end
	box("ArchBeam", 23, 2.6, 2.8, 0, 14.6, 40, WOOD_DARK, Enum.Material.Wood, nil, false)
	sign("ArchSign", 20, 3.4, 0, 14.6, 38.4, 180, RED, "CAFETERIA DEFENSE", Color3.fromRGB(255, 240, 210))
	sign("ArchSubSign", 15, 1.9, 0, 11.9, 38.6, 180, CHARCOAL, "F STUDENTS ARE INVENTORS", GOLD)
	-- Double doors behind the archway (decor, closed)
	for _, sx in { -3.4, 3.4 } do
		box("LobbyDoor", 6.4, 10.5, 0.5, sx, 5.25, 43.6, TEAL_DARK, Enum.Material.Wood)
		local win = decor("LobbyDoorWindow", 3.6, 4.2, 0.55, sx, 7.4, 43.6, Color3.fromRGB(190, 230, 250), Enum.Material.Glass)
		win.Transparency = 0.3
		win.CastShadow = false
		ball("DoorKnob", 0.55, sx > 0 and 0.7 or -0.7, 5, 43.1, GOLD, Enum.Material.Metal)
	end
	-- Decorative ring around the spawn pad (static LobbySpawn at 400,0.62,32)
	cyl("SpawnRing", 0.42, 13.5, 0, 0.22, 32, TEAL, Enum.Material.SmoothPlastic)
	cyl("SpawnRingTrim", 0.46, 14.6, 0, 0.2, 32, GOLD, Enum.Material.Metal)
	sign("WelcomeSign", 13, 2.4, -13, 4.6, 30, 100, TEAL_DARK, "Welcome to the cafeteria lobby!\nHead forward to see the towers; the PLAY portal is to the north", CREAM)
	box("WelcomeSignPost", 0.5, 4.6, 0.5, -13, 2.3, 30.6, WOOD_DARK, Enum.Material.Wood)
end

-- ===== Central shrine: giant apple-fork (slowly rotating) =====
local shrineSpinner
do
	cyl("ShrineStep1", 0.9, 15, 0, 0.45, 0, CHARCOAL, Enum.Material.Concrete, true)
	cyl("ShrineStep2", 0.9, 12, 0, 1.3, 0, Color3.fromRGB(84, 80, 96), Enum.Material.Concrete, true)
	cyl("ShrineTrim", 0.5, 12.7, 0, 1.85, 0, GOLD, Enum.Material.Metal)
	box("ShrinePedestal", 5.6, 2.4, 5.6, 0, 2.9, 0, CHARCOAL, Enum.Material.Concrete)
	decor("ShrinePedestalTrim", 6.1, 0.5, 6.1, 0, 4.25, 0, GOLD, Enum.Material.Metal)
	sign("ShrinePlaque", 6.6, 1.7, 0, 2.9, 3.05, 0, GOLD, "APPLE-FORK SHRINE", Color3.fromRGB(60, 40, 10), Enum.Material.Metal)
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
end

-- ===== PLAY portal (center of the north wall) =====
local portalGlow
do
	-- Stepped platform
	box("PortalStep1", 20, 0.8, 7, 0, 0.4, -38.5, CHARCOAL, Enum.Material.Concrete)
	box("PortalStep2", 16, 0.8, 5, 0, 1.1, -39.5, Color3.fromRGB(84, 80, 96), Enum.Material.Concrete)
	decor("PortalStepTrim", 16.4, 0.4, 5.4, 0, 1.55, -39.5, GOLD, Enum.Material.Metal)
	-- Pillars + beam
	for _, sx in { -6.4, 6.4 } do
		box("PortalPillar", 2.6, 14.5, 2.6, sx, 7.25, -42.4, TEAL_DARK, Enum.Material.Wood)
		box("PortalPillarBase", 3.6, 1.8, 3.6, sx, 0.9, -42.4, CHARCOAL, Enum.Material.Concrete)
		decor("PortalPillarTrim", 3.0, 0.8, 3.0, sx, 13.2, -42.4, GOLD, Enum.Material.Metal)
		ModelBuilder.Apple(lobby, Vector3.new(CX + sx, 15.6, -42.4), 2.4, APPLE_RED)
		-- Torch-style light orbs on the pillars
		local torch = ball("PortalTorch", 1.05, sx * 0.78, 10.6, -40.9, Color3.fromRGB(255, 214, 130), Enum.Material.Neon)
		torch.CastShadow = false
		local light = Instance.new("PointLight")
		light.Color = Color3.fromRGB(255, 205, 140)
		light.Brightness = 0.9
		light.Range = 26
		light.Shadows = false
		light.Parent = torch
	end
	box("PortalBeam", 17.5, 2.8, 3.0, 0, 15.2, -42.4, WOOD_DARK, Enum.Material.Wood, nil, false)
	sign("PortalSign", 15.5, 3.2, 0, 15.2, -40.7, 0, Color3.fromRGB(46, 160, 80), "PLAY", Color3.fromRGB(240, 255, 240))
	-- Glowing portal face (pulsing) + inner frame
	portalGlow = decor("PortalGlow", 10.2, 12.6, 0.4, 0, 7.6, -43.2, Color3.fromRGB(90, 255, 190), Enum.Material.Neon)
	portalGlow.Transparency = 0.32
	portalGlow.CastShadow = false
	local inner = decor("PortalInner", 8.6, 11.2, 0.3, 0, 7.2, -43.0, Color3.fromRGB(200, 255, 230), Enum.Material.Neon)
	inner.Transparency = 0.55
	inner.CastShadow = false
	for _, sx in { -5.1, 5.1 } do
		decor("PortalFrameSide", 0.7, 12.8, 0.8, sx, 7.6, -42.9, GOLD, Enum.Material.Metal)
	end
	decor("PortalFrameTop", 10.9, 0.7, 0.8, 0, 14.1, -42.9, GOLD, Enum.Material.Metal)
	-- Fork relief in front of the portal
	ModelBuilder.Fork(lobby, CFrame.new(CX, 8.2, -42.6), 2.0, GOLD)
	local pr = prompt(portalGlow, "Play", "Cafeteria Defense", 14)
	pr.Triggered:Connect(function(player)
		OpenScreen:FireClient(player, "LevelSelect")
	end)
end

-- ===== Serving counter (northwest) + menu wall =====
do
	box("LobbyCounterBody", 30, 3.7, 5.2, -38, 1.85, -39.5, TEAL_DARK, Enum.Material.Metal)
	box("LobbyCounterTop", 31, 0.5, 6.0, -38, 3.95, -39.5, SILVER, Enum.Material.Metal)
	decor("LobbyCounterStripe", 30, 0.55, 0.3, -38, 1.1, -36.75, GOLD, Enum.Material.Metal)
	for i = -2, 2 do
		local fx = -38 + i * 5.8
		box("LobbyFoodWell", 4.6, 0.4, 3.2, fx, 4.25, -38.6, CHARCOAL, Enum.Material.Metal)
		decor("LobbyFood", 4.0, 0.28, 2.6, fx, 4.5, -38.6,
			i % 2 == 0 and Color3.fromRGB(255, 150, 60) or Color3.fromRGB(120, 200, 110), Enum.Material.Neon).CastShadow = false
	end
	for _, sx in { -52.5, -23.5 } do
		decor("SneezePost", 0.35, 3.2, 0.35, sx, 5.8, -39.5, SILVER, Enum.Material.Metal)
	end
	local guard = decor("SneezeGuard", 29, 2.8, 0.18, -38, 6.3, -39.5, Color3.fromRGB(200, 235, 250), Enum.Material.Glass)
	guard.Transparency = 0.55
	guard.CastShadow = false
	sign("LobbyMenuBoard", 24, 6.2, -38, 11.6, -43.6, 0, Color3.fromRGB(44, 66, 58),
		"TODAY\'S MENU\nApple Fork … FREE\nHot Soup … FREE\nSecond Fork … CONFISCATED!", Color3.fromRGB(235, 245, 235))
	-- Queue railings (posts + red rope)
	for i = 0, 3 do
		local x = -50 + i * 8
		cyl("QueuePost", 3.0, 0.42, x, 1.5, -32.5, GOLD, Enum.Material.Metal, true)
		ball("QueuePostTop", 0.62, x, 3.15, -32.5, GOLD, Enum.Material.Metal)
		if i < 3 then
			local rope = P(lobby, "QueueRope", Vector3.new(8, 0.3, 0.3),
				CFrame.new(CX + x + 4, 2.75, -32.5) * CFrame.Angles(0, 0, math.rad(4)),
				RED, Enum.Material.Fabric, Enum.PartType.Cylinder)
			rope.CastShadow = false
		end
	end
	-- Tray stack + cash register
	for i = 1, 6 do
		decor("TrayStack", 2.6, 0.2, 1.9, -51, 4.35 + i * 0.3, -40.5, Color3.fromRGB(240, 120, 60))
	end
	box("Register", 2.4, 1.6, 2.2, -25, 5.0, -40.3, CHARCOAL, Enum.Material.Metal)
	decor("RegisterScreen", 2.0, 1.5, 0.18, -25, 6.6, -40.9, Color3.fromRGB(120, 255, 190), Enum.Material.Neon).CastShadow = false
end

-- ===== Level select wall (northeast) =====
do
	box("LevelBoardFrame", 30, 13, 0.8, 38, 8.6, -43.4, WOOD_DARK, Enum.Material.Wood, nil, false)
	sign("LevelBoard", 28, 11.4, 38, 8.6, -42.9, 0, CHARCOAL,
		"LEVELS\n\nCafeteria Classic  ★\nGymnasium  (Coming Soon)\nLibrary  (Coming Soon)\n\nStep into the PLAY portal to start!",
		Color3.fromRGB(255, 232, 180))
	local boardPart = lobby:FindFirstChild("LevelBoard")
	if boardPart then
		local pr = prompt(boardPart, "Levels", "Level Board", 14)
		pr.Triggered:Connect(function(player)
			OpenScreen:FireClient(player, "LevelSelect")
		end)
	end
end

-- ===== Tower showcase stands (3 west + 3 east, facing the center) =====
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
	-- Base step + cylindrical pedestal + neon ring
	gp("StandStep", Vector3.new(11, 0.8, 11), CFrame.new(0, 0.4, 0), CHARCOAL, Enum.Material.Concrete, nil, true)
	gp("StandPedestal", Vector3.new(2.4, 7.6, 7.6), CFrame.new(0, 2.0, 0) * CFrame.Angles(0, 0, math.rad(90)),
		Color3.fromRGB(84, 80, 96), Enum.Material.Concrete, Enum.PartType.Cylinder, true)
	local ring = gp("StandRing", Vector3.new(0.5, 8.3, 8.3), CFrame.new(0, 3.15, 0) * CFrame.Angles(0, 0, math.rad(90)),
		def.Color, Enum.Material.Neon, Enum.PartType.Cylinder)
	ring.CastShadow = false
	-- Backdrop banner pole + flag
	gp("BannerPole", Vector3.new(0.4, 15, 0.4), CFrame.new(0, 7.5, -4.6), WOOD_DARK, Enum.Material.Wood)
	local flag = gp("BannerFlag", Vector3.new(5.6, 8.5, 0.25), CFrame.new(0, 10.6, -4.6), def.Color, Enum.Material.Fabric)
	flag.CastShadow = false
	gp("BannerFlagTrim", Vector3.new(5.6, 0.7, 0.3), CFrame.new(0, 6.7, -4.6), GOLD, Enum.Material.Metal)
	ModelBuilder.Apple(g, (base * CFrame.new(0, 11.6, -4.2)).Position, 2.6, APPLE_RED)
	-- The tower itself (level 3 look)
	local tower = ModelBuilder.BuildTower(towerId, 3)
	tower:PivotTo(base * CFrame.new(0, 3.35, 0))
	tower.Parent = g
	-- Name plaque (slanted) + role badge
	local plaque = ModelBuilder.SignBoard(g, "StandPlaque", Vector3.new(8.6, 2.3, 0.4),
		base * CFrame.new(0, 1.55, 5.1) * CFrame.Angles(math.rad(-16), 0, 0),
		CHARCOAL, def.Name .. "\n" .. def.Role, CREAM)
	local pr = prompt(plaque, "View Tower", def.Name, 13)
	pr.Triggered:Connect(function(player)
		OpenScreen:FireClient(player, "Towers", towerId)
	end)
	-- Showcase light
	local lampBall = gp("StandLamp", Vector3.new(0.8, 0.8, 0.8), CFrame.new(0, 14.2, 1.5),
		Color3.fromRGB(255, 232, 185), Enum.Material.Neon, Enum.PartType.Ball)
	lampBall.CastShadow = false
	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(255, 228, 185)
	light.Brightness = 0.55
	light.Range = 17
	light.Shadows = false
	light.Parent = lampBall
end

-- ===== Dining tables and benches (four sets) =====
local function diningTable(cx, cz, ry)
	local g = Instance.new("Model")
	g.Name = "LobbyTable"
	g.Parent = lobby
	local base = CFrame.new(CX + cx, 0, cz) * CFrame.Angles(0, math.rad(ry), 0)
	P(g, "TableTop", Vector3.new(10, 0.45, 4.6), base * CFrame.new(0, 2.9, 0), WOOD, Enum.Material.WoodPlanks, nil, true)
	P(g, "TableEdge", Vector3.new(10.3, 0.3, 4.9), base * CFrame.new(0, 2.6, 0), WOOD_DARK, Enum.Material.Wood)
	for _, sx in { -4.4, 4.4 } do
		for _, sz in { -1.9, 1.9 } do
			P(g, "TableLeg", Vector3.new(0.45, 2.7, 0.45), base * CFrame.new(sx, 1.35, sz), CHARCOAL, Enum.Material.Metal)
		end
	end
	for _, sz in { -3.6, 3.6 } do
		P(g, "Bench", Vector3.new(9.2, 0.4, 1.6), base * CFrame.new(0, 1.7, sz), WOOD, Enum.Material.WoodPlanks, nil, true)
		for _, sx in { -4, 4 } do
			P(g, "BenchLeg", Vector3.new(0.4, 1.6, 1.3), base * CFrame.new(sx, 0.8, sz), CHARCOAL, Enum.Material.Metal)
		end
	end
	for i = -1, 1 do
		local px = i * 3.1
		local pz = (i % 2) * 1.7 - 0.85
		P(g, "Tray", Vector3.new(2.0, 0.14, 1.5), base * CFrame.new(px, 3.2, pz), Color3.fromRGB(240, 120, 60))
		local a = ModelBuilder.Apple(g, Vector3.zero, 0.8, APPLE_RED)
		a:PivotTo(base * CFrame.new(px - 0.5, 3.7, pz))
		P(g, "MilkBox", Vector3.new(0.65, 1.0, 0.65), base * CFrame.new(px + 0.6, 3.8, pz), CREAM)
		P(g, "MilkStripe", Vector3.new(0.69, 0.34, 0.69), base * CFrame.new(px + 0.6, 3.55, pz), Color3.fromRGB(90, 170, 240))
	end
	ModelBuilder.Fork(g, base * CFrame.new(1.6, 3.35, 1.0) * CFrame.Angles(math.rad(90), 0, math.rad(30)), 0.55, SILVER)
end
diningTable(-26, 26, 0)
diningTable(26, 26, 0)
diningTable(-26, -14, 90)
diningTable(26, -14, 90)

-- ===== Wall decor: posters / clock / banners =====
sign("Poster1", 7, 9, -58.6, 10.5, -36, 90, CREAM, "Wash your hands\nbefore you eat!", TEAL_DARK)
sign("Poster2", 7, 9, -58.6, 10.5, 36, 90, RED, "No playing with food\n(forks excepted)", Color3.fromRGB(255, 240, 210))
sign("Poster3", 7, 9, 58.6, 10.5, -36, -90, TEAL, "Line up for lunch\nHead northwest", CREAM)
sign("Poster4", 7, 9, 58.6, 10.5, 36, -90, CREAM, "Today\'s special\nApple Fork", RED)
sign("PrincipalNotice", 20, 3.2, 0, 15.8, 43.6, 180, CHARCOAL, "Principal's notice: one fork per person!", GOLD)
do -- Clock (center of the east wall)
	local clockFace = P(lobby, "Clock", Vector3.new(0.5, 5.4, 5.4),
		CFrame.new(CX + 58.6, 14.6, 0) * CFrame.Angles(0, math.rad(90), 0), CREAM, nil, Enum.PartType.Cylinder)
	clockFace.CastShadow = false
	P(lobby, "ClockRim", Vector3.new(0.4, 5.9, 5.9),
		CFrame.new(CX + 58.75, 14.6, 0) * CFrame.Angles(0, math.rad(90), 0), CHARCOAL, Enum.Material.Metal, Enum.PartType.Cylinder)
	decor("ClockHour", 0.16, 1.8, 0.16, 58.25, 15.15, 0, CHARCOAL)
	local minute = decor("ClockMinute", 0.16, 0.16, 2.4, 58.25, 14.6, 0.9, RED)
	minute.CastShadow = false
end
-- Hanging banners on both sides of the walkway
for _, sx in { -12, 12 } do
	decor("AisleBannerCord", 0.12, 2.6, 0.12, sx, WALL_H - 2.2, 18, CHARCOAL).CastShadow = false
	sign("AisleBanner", 4.6, 8.5, sx, 11.4, 18, 180, sx < 0 and RED or TEAL_DARK,
		sx < 0 and "CAFETERIA" or "DEFENSE", CREAM, Enum.Material.Fabric)
	decor("AisleBannerTrim", 4.6, 0.6, 0.45, sx, 7.4, 18, GOLD, Enum.Material.Metal)
end

-- ===== Corner props: potted plants / trash bins / tray return rack / crates / janitor's closet door =====
for _, pos in { { -54, -38 }, { 54, -38 }, { -54, 38 }, { 54, 38 }, { -14, -40 }, { 14, -40 } } do
	cyl("PlantPot", 2.7, 3.1, pos[1], 1.35, pos[2], Color3.fromRGB(190, 100, 70), Enum.Material.Concrete, true)
	for i = 1, 6 do
		local a = i * 1.05
		local leaf = ball("PlantLeaf", 1.8, pos[1] + math.cos(a) * 0.95, 3.7 + (i % 3) * 0.55, pos[2] + math.sin(a) * 0.95,
			Color3.fromRGB(70, 160, 85), Enum.Material.Grass)
		leaf.CastShadow = false
	end
end
for _, pos in { { -18, 38, CHARCOAL }, { -14.5, 38, TEAL }, { 18, 38, CHARCOAL } } do
	cyl("TrashBin", 3.1, 3.5, pos[1], 1.75, pos[2], pos[3], Enum.Material.Metal, true)
	cyl("TrashRim", 0.4, 3.8, pos[1], 3.6, pos[2], SILVER, Enum.Material.Metal)
end
do -- Tray return rack (southeast)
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
		for i = -1, 1 do
			P(g, "ReturnedTray", Vector3.new(2.0, 0.18, 1.5),
				base * CFrame.new(i * 2.4, 1.95 + level * 2.6, 0) * CFrame.Angles(0, math.rad(i * 7), 0),
				Color3.fromRGB(240, 120, 60))
		end
	end
	ModelBuilder.SignBoard(g, "TrayReturnSign", Vector3.new(7.6, 1.7, 0.35),
		base * CFrame.new(0, 8.6, 0), TEAL_DARK, "TRAY RETURN", CREAM)
end
for i, pos in { { -52, 1.6, 30 }, { -48.5, 1.6, 31 }, { -50.2, 4.7, 30.4 } } do
	box("Crate", 3.2, 3.2, 3.2, pos[1], pos[2], pos[3], Color3.fromRGB(196, 158, 110), Enum.Material.Wood, i * 14)
end
do -- Janitor's closet door (south side of the east wall)
	box("JanitorDoor", 0.5, 9.5, 5.4, 58.7, 4.75, 14, Color3.fromRGB(110, 130, 140), Enum.Material.Wood)
	sign("JanitorSign", 4.6, 1.6, 58.3, 8.2, 14, -90, CHARCOAL, "Janitor's Closet", CREAM)
	ball("JanitorKnob", 0.5, 58.2, 4.6, 11.8, GOLD, Enum.Material.Metal)
end

-- ===== NPCs (simple greeting dialogue, no quest system) =====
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
	-- Legs + shoes
	for _, sx in { -0.42, 0.42 } do
		np("Leg", Vector3.new(0.62, 1.5, 0.7), CFrame.new(sx, 0.95, 0), CHARCOAL)
		np("Shoe", Vector3.new(0.66, 0.32, 1.05), CFrame.new(sx, 0.16, 0.16), Color3.fromRGB(38, 36, 46))
	end
	buildFn(np, base, skin, g)
	-- Head + face (friendly version: round eyes + smile)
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

-- Lunch Lady Mei (behind the counter)
makeNPC("Lunch Lady Mei", "Serving Counter · Lunch Lady", GOLD, -38, -42.6, 0, function(np, base, skin, g)
	np("Torso", Vector3.new(1.8, 1.95, 1.0), CFrame.new(0, 2.68, 0), Color3.fromRGB(240, 140, 90))
	np("Apron", Vector3.new(1.55, 1.8, 0.14), CFrame.new(0, 2.5, 0.55), CREAM)
	np("ApronPocket", Vector3.new(0.8, 0.6, 0.16), CFrame.new(0, 2.05, 0.58), Color3.fromRGB(235, 225, 205))
	for _, sx in { -1.22, 1.22 } do
		np("Arm", Vector3.new(0.55, 1.7, 0.6), CFrame.new(sx, 2.72, 0) * CFrame.Angles(math.rad(-18), 0, math.rad(sx < 0 and 10 or -10)),
			Color3.fromRGB(240, 140, 90))
		np("Hand", Vector3.new(0.55, 0.55, 0.55), CFrame.new(sx * 1.08, 1.95, 0.3), skin, nil, Enum.PartType.Ball)
	end
	-- Chef's hat + hair bun
	np("HatBand", Vector3.new(0.6, 1.75, 1.75), CFrame.new(0, 5.25, 0) * CFrame.Angles(0, 0, math.rad(90)), CREAM, nil, Enum.PartType.Cylinder)
	np("HatPuff", Vector3.new(1.95, 1.95, 1.95), CFrame.new(0, 6.0, 0), CREAM, nil, Enum.PartType.Ball)
	np("HatPuffL", Vector3.new(1.25, 1.25, 1.25), CFrame.new(-0.72, 5.68, 0), CREAM, nil, Enum.PartType.Ball)
	np("HatPuffR", Vector3.new(1.25, 1.25, 1.25), CFrame.new(0.72, 5.68, 0), CREAM, nil, Enum.PartType.Ball)
	-- Holding a soup ladle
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
	-- Hair + cowlick + toast in mouth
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
	-- Cap + mustache
	np("Cap", Vector3.new(0.45, 1.55, 1.55), CFrame.new(0, 5.12, 0) * CFrame.Angles(0, 0, math.rad(90)), TEAL_DARK, nil, Enum.PartType.Cylinder)
	np("CapBrim", Vector3.new(1.15, 0.12, 0.85), CFrame.new(0, 4.98, 0.88), TEAL_DARK)
	np("Mustache", Vector3.new(0.8, 0.2, 0.14), CFrame.new(0, 4.24, 0.66), Color3.fromRGB(200, 200, 205))
	-- Mop + bucket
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

-- Dust motes in the air (atmosphere)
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
