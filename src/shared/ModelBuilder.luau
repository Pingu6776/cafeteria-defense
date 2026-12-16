-- ModelBuilder.luau — all self-made multi-part models (towers/enemies), assembled purely from Parts, no external assets.
-- Silhouette first: every tower/enemy has a distinct outline and palette; upgrades add accessories (chef's hat/gold fork/twin barrels).

local ModelBuilder = {}

-- collide=true for structural parts (floors/walls/counters/tables): players
-- stand on them and the mouse raycast can hit them. Decor stays non-collide.
local function part(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material?, shape: Enum.PartType?, collide: boolean?): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	if shape then
		p.Shape = shape
	end
	p.Anchored = true
	p.CanCollide = collide == true
	p.CanTouch = false
	p.CanQuery = collide == true
	p.CastShadow = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end
ModelBuilder.Part = part

local function ball(parent, name, diameter, pos, color, material)
	return part(parent, name, Vector3.new(diameter, diameter, diameter), CFrame.new(pos), color, material, Enum.PartType.Ball)
end

local function cyl(parent, name, height, diameter, cf, color, material)
	-- Cylinder axis is X; callers rotate via CFrame
	return part(parent, name, Vector3.new(height, diameter, diameter), cf, color, material, Enum.PartType.Cylinder)
end

local SILVER = Color3.fromRGB(205, 210, 218)
local DARK = Color3.fromRGB(38, 36, 46)
local CREAM = Color3.fromRGB(250, 243, 228)
local GOLD = Color3.fromRGB(255, 196, 64)
local LEAF = Color3.fromRGB(84, 180, 84)
local STEM = Color3.fromRGB(110, 72, 40)

-- A fork: handle + neck + 4 tines, horizontal facing +Z or upright depending on cf (locally: handle along Y, tines at the top)
local function fork(parent: Instance, cf: CFrame, scale: number, color: Color3)
	local g = Instance.new("Model")
	g.Name = "Fork"
	g.Parent = parent
	local s = scale
	part(g, "Handle", Vector3.new(0.34 * s, 2.6 * s, 0.14 * s), cf * CFrame.new(0, 0, 0), color, Enum.Material.Metal)
	part(g, "Neck", Vector3.new(0.85 * s, 0.5 * s, 0.14 * s), cf * CFrame.new(0, 1.5 * s, 0), color, Enum.Material.Metal)
	for i = -1.5, 1.5 do
		part(g, "Tine", Vector3.new(0.13 * s, 1.0 * s, 0.12 * s), cf * CFrame.new(i * 0.24 * s, 2.2 * s, 0), color, Enum.Material.Metal)
	end
	return g
end
ModelBuilder.Fork = fork

-- Apple: sphere + stem + leaf + highlight sphere
local function apple(parent: Instance, pos: Vector3, diameter: number, color: Color3)
	local g = Instance.new("Model")
	g.Name = "Apple"
	g.Parent = parent
	ball(g, "Body", diameter, pos, color, Enum.Material.SmoothPlastic)
	local stem = cyl(g, "Stem", diameter * 0.42, diameter * 0.09,
		CFrame.new(pos + Vector3.new(0, diameter * 0.55, 0)) * CFrame.Angles(0, 0, math.rad(80)), STEM, Enum.Material.Wood)
	stem.CastShadow = false
	local leaf = ball(g, "Leaf", diameter * 0.42, pos + Vector3.new(diameter * 0.28, diameter * 0.58, 0), LEAF)
	leaf.Size = Vector3.new(diameter * 0.55, diameter * 0.14, diameter * 0.3)
	leaf.CFrame = CFrame.new(leaf.Position) * CFrame.Angles(0, 0, math.rad(-25))
	local shine = ball(g, "Shine", diameter * 0.22, pos + Vector3.new(-diameter * 0.26, diameter * 0.24, diameter * 0.38), Color3.fromRGB(255, 255, 255), Enum.Material.Neon)
	shine.Transparency = 0.35
	shine.CastShadow = false
	return g
end
ModelBuilder.Apple = apple

-- Chef's hat (upgrade accessory)
local function chefHat(parent: Instance, pos: Vector3, scale: number)
	local g = Instance.new("Model")
	g.Name = "ChefHat"
	g.Parent = parent
	cyl(g, "Band", 0.55 * scale, 1.7 * scale, CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90)), CREAM)
	ball(g, "Puff", 1.9 * scale, pos + Vector3.new(0, 0.75 * scale, 0), CREAM)
	ball(g, "PuffL", 1.2 * scale, pos + Vector3.new(-0.7 * scale, 0.45 * scale, 0), CREAM)
	ball(g, "PuffR", 1.2 * scale, pos + Vector3.new(0.7 * scale, 0.45 * scale, 0), CREAM)
	return g
end

-- Tower base: disc + rim ring + four bolts
local function towerBase(parent: Instance, accent: Color3)
	cyl(parent, "Base", 0.5, 3.6, CFrame.new(0, 0.25, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(70, 68, 82), Enum.Material.Metal)
	cyl(parent, "BaseRing", 0.28, 3.85, CFrame.new(0, 0.14, 0) * CFrame.Angles(0, 0, math.rad(90)), accent, Enum.Material.Neon)
	for i = 0, 3 do
		local a = math.rad(45 + i * 90)
		ball(parent, "Bolt", 0.32, Vector3.new(math.cos(a) * 1.55, 0.55, math.sin(a) * 1.55), SILVER, Enum.Material.Metal)
	end
end

-- Apple-fork monster body: apple + fork legs (shared tower motif)
local function appleForkBody(parent: Instance, y: number, appleColor: Color3, forkColor: Color3, legs: number)
	for i = 1, legs do
		local a = (i / legs) * math.pi * 2 + 0.4
		local lx, lz = math.cos(a) * 0.95, math.sin(a) * 0.95
		fork(parent, CFrame.new(lx, y - 1.15, lz) * CFrame.Angles(math.rad(180), -a, 0), 0.62, forkColor)
	end
	apple(parent, Vector3.new(0, y, 0), 2.5, appleColor)
	-- Eyes
	for _, sx in { -0.45, 0.45 } do
		ball(parent, "EyeWhite", 0.52, Vector3.new(sx, y + 0.25, 1.12), CREAM)
		ball(parent, "Pupil", 0.26, Vector3.new(sx, y + 0.25, 1.36), DARK)
	end
end

local TOWER_BUILDERS = {}

TOWER_BUILDERS.Launcher = function(model: Model, level: number)
	towerBase(model, Color3.fromRGB(235, 64, 64))
	appleForkBody(model, 2.5, Color3.fromRGB(226, 48, 48), level >= 3 and GOLD or SILVER, 4)
	-- Barrels (facing +Z; the whole tower turns when firing)
	local barrels = level >= 2 and 2 or 1
	for i = 1, barrels do
		local x = barrels == 1 and 0 or (i == 1 and -0.55 or 0.55)
		cyl(model, "Barrel", 2.2, 0.62, CFrame.new(x, 3.1, 1.5) * CFrame.Angles(0, math.rad(90), 0), DARK, Enum.Material.Metal)
		cyl(model, "MuzzleRing", 0.35, 0.78, CFrame.new(x, 3.1, 2.55) * CFrame.Angles(0, math.rad(90), 0), level >= 3 and GOLD or SILVER, Enum.Material.Metal)
	end
	-- Ammo fork stuck in its back
	fork(model, CFrame.new(0.8, 4.1, -0.7) * CFrame.Angles(math.rad(-30), 0, math.rad(-20)), 0.8, SILVER)
	if level >= 3 then
		chefHat(model, Vector3.new(-0.5, 4.15, -0.3), 0.85)
	end
	part(model, "Muzzle", Vector3.new(0.2, 0.2, 0.2), CFrame.new(0, 3.1, 2.8), DARK).Transparency = 1
end

TOWER_BUILDERS.Ladle = function(model: Model, level: number)
	towerBase(model, Color3.fromRGB(245, 166, 35))
	-- Big soup pot body
	cyl(model, "Pot", 2.0, 3.1, CFrame.new(0, 1.6, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(60, 58, 72), Enum.Material.Metal)
	cyl(model, "PotRim", 0.35, 3.35, CFrame.new(0, 2.65, 0) * CFrame.Angles(0, 0, math.rad(90)), SILVER, Enum.Material.Metal)
	local soup = cyl(model, "Soup", 0.22, 2.95, CFrame.new(0, 2.72, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(255, 140, 40), Enum.Material.Neon)
	soup.CastShadow = false
	-- Bubbles on the soup surface and a floating apple
	for i = 1, 5 do
		local a = i * 1.7
		ball(model, "Bubble", 0.42, Vector3.new(math.cos(a) * 0.95, 2.9, math.sin(a) * 0.95), Color3.fromRGB(255, 190, 90), Enum.Material.Neon).CastShadow = false
	end
	apple(model, Vector3.new(0.7, 3.05, 0.4), 0.95, Color3.fromRGB(226, 48, 48))
	-- Giant soup ladle (stuck in at an angle)
	local ladle = Instance.new("Model")
	ladle.Name = "LadleArm"
	ladle.Parent = model
	part(ladle, "Handle", Vector3.new(0.3, 4.4, 0.3), CFrame.new(-0.9, 4.3, -0.4) * CFrame.Angles(0, 0, math.rad(28)), level >= 3 and GOLD or SILVER, Enum.Material.Metal)
	ball(ladle, "Scoop", 1.7, Vector3.new(-2.0, 6.2, -0.4), SILVER, Enum.Material.Metal).Size = Vector3.new(1.7, 0.8, 1.7)
	ball(ladle, "ScoopSoup", 1.35, Vector3.new(-2.0, 6.45, -0.4), Color3.fromRGB(255, 140, 40), Enum.Material.Neon).Size = Vector3.new(1.35, 0.4, 1.35)
	-- Steam particle anchor
	local steam = part(model, "SteamAnchor", Vector3.new(0.2, 0.2, 0.2), CFrame.new(0, 3.1, 0), DARK)
	steam.Transparency = 1
	-- Eyes on the pot body
	for _, sx in { -0.6, 0.6 } do
		ball(model, "EyeWhite", 0.55, Vector3.new(sx, 1.9, 1.5), CREAM)
		ball(model, "Pupil", 0.28, Vector3.new(sx, 1.9, 1.75), DARK)
	end
	if level >= 2 then
		-- Handles on both sides
		for _, sx in { -1.75, 1.75 } do
			cyl(model, "PotHandle", 0.25, 0.9, CFrame.new(sx, 2.2, 0), GOLD, Enum.Material.Metal)
		end
	end
	if level >= 3 then
		chefHat(model, Vector3.new(1.15, 3.3, -0.8), 0.8)
	end
	part(model, "Muzzle", Vector3.new(0.2, 0.2, 0.2), CFrame.new(-2.0, 6.6, -0.4), DARK).Transparency = 1
end

TOWER_BUILDERS.Sniper = function(model: Model, level: number)
	towerBase(model, Color3.fromRGB(90, 200, 250))
	-- Tall tripod stand
	for i = 0, 2 do
		local a = math.rad(i * 120 + 30)
		part(model, "TripodLeg", Vector3.new(0.28, 3.4, 0.28),
			CFrame.new(math.cos(a) * 0.85, 1.9, math.sin(a) * 0.85) * CFrame.Angles(math.sin(a) * 0.32, 0, -math.cos(a) * 0.32),
			Color3.fromRGB(90, 70, 50), Enum.Material.Wood)
	end
	appleForkBody(model, 4.3, Color3.fromRGB(90, 190, 90), SILVER, 3)
	-- Giant chopsticks (twin-barrel long gun)
	for _, sx in { -0.32, 0.32 } do
		part(model, "Chopstick", Vector3.new(0.3, 0.3, 5.6), CFrame.new(sx, 5.0, 2.2), Color3.fromRGB(150, 100, 60), Enum.Material.Wood)
		part(model, "ChopstickTip", Vector3.new(0.18, 0.18, 0.9), CFrame.new(sx, 5.0, 5.3), level >= 3 and GOLD or SILVER, Enum.Material.Metal)
	end
	-- Scope
	cyl(model, "Scope", 1.1, 0.42, CFrame.new(0, 5.65, 1.4) * CFrame.Angles(0, math.rad(90), 0), DARK, Enum.Material.Metal)
	ball(model, "Lens", 0.34, Vector3.new(0, 5.65, 1.98), Color3.fromRGB(120, 220, 255), Enum.Material.Neon).CastShadow = false
	-- Headband
	cyl(model, "Headband", 0.5, 2.62, CFrame.new(0, 4.85, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(235, 64, 64))
	if level >= 2 then
		part(model, "Banner", Vector3.new(0.1, 1.6, 0.9), CFrame.new(-1.5, 4.6, -0.6) * CFrame.Angles(0, 0, math.rad(12)), Color3.fromRGB(235, 64, 64))
	end
	if level >= 3 then
		chefHat(model, Vector3.new(0, 6.15, -0.4), 0.75)
	end
	part(model, "Muzzle", Vector3.new(0.2, 0.2, 0.2), CFrame.new(0, 5.0, 5.8), DARK).Transparency = 1
end

TOWER_BUILDERS.Freezer = function(model: Model, level: number)
	towerBase(model, Color3.fromRGB(170, 225, 255))
	-- Milk carton body (carton + folded roof)
	part(model, "Carton", Vector3.new(2.5, 3.0, 2.5), CFrame.new(0, 2.1, 0), CREAM)
	part(model, "CartonStripe", Vector3.new(2.56, 0.9, 2.56), CFrame.new(0, 1.5, 0), Color3.fromRGB(90, 170, 240))
	part(model, "CartonRoofL", Vector3.new(2.5, 0.16, 1.6), CFrame.new(0, 3.95, -0.62) * CFrame.Angles(math.rad(38), 0, 0), Color3.fromRGB(90, 170, 240))
	part(model, "CartonRoofR", Vector3.new(2.5, 0.16, 1.6), CFrame.new(0, 3.95, 0.62) * CFrame.Angles(math.rad(-38), 0, 0), Color3.fromRGB(120, 195, 250))
	part(model, "CartonFin", Vector3.new(2.5, 0.55, 0.14), CFrame.new(0, 4.5, 0), Color3.fromRGB(90, 170, 240))
	-- Apple design on the carton face (relief)
	apple(model, Vector3.new(0, 2.55, 1.32), 1.15, Color3.fromRGB(226, 48, 48))
	-- Straw barrel
	cyl(model, "Straw", 2.6, 0.42, CFrame.new(0.75, 4.6, 0.9) * CFrame.Angles(math.rad(52), 0, math.rad(-18)), Color3.fromRGB(235, 64, 64))
	cyl(model, "StrawStripe", 0.5, 0.46, CFrame.new(0.98, 5.25, 1.62) * CFrame.Angles(math.rad(52), 0, math.rad(-18)), CREAM)
	-- Ice crystal decor
	for i = 1, level + 2 do
		local a = i * 2.1
		local crystal = part(model, "IceCrystal", Vector3.new(0.4, 1.1 + level * 0.25, 0.4),
			CFrame.new(math.cos(a) * 1.55, 0.9, math.sin(a) * 1.55) * CFrame.Angles(math.rad(18), a, math.rad(12)),
			Color3.fromRGB(190, 235, 255), Enum.Material.Glass)
		crystal.Transparency = 0.25
	end
	-- Eyes
	for _, sx in { -0.55, 0.55 } do
		ball(model, "EyeWhite", 0.5, Vector3.new(sx, 3.25, 1.28), CREAM)
		ball(model, "Pupil", 0.25, Vector3.new(sx, 3.25, 1.52), DARK)
	end
	if level >= 3 then
		-- Snowman scarf
		cyl(model, "Scarf", 0.5, 2.7, CFrame.new(0, 3.55, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(235, 64, 64))
	end
	part(model, "Muzzle", Vector3.new(0.2, 0.2, 0.2), CFrame.new(1.1, 5.6, 2.0), DARK).Transparency = 1
end

TOWER_BUILDERS.TrayStacker = function(model: Model, level: number)
	towerBase(model, Color3.fromRGB(120, 220, 140))
	-- Tray return rack
	for _, sx in { -1.35, 1.35 } do
		part(model, "RackPost", Vector3.new(0.3, 4.6, 0.3), CFrame.new(sx, 2.6, -1.1), SILVER, Enum.Material.Metal)
		part(model, "RackPostF", Vector3.new(0.3, 4.6, 0.3), CFrame.new(sx, 2.6, 1.1), SILVER, Enum.Material.Metal)
	end
	part(model, "RackTop", Vector3.new(3.1, 0.3, 2.7), CFrame.new(0, 4.95, 0), Color3.fromRGB(70, 68, 82), Enum.Material.Metal)
	-- Stacked trays (higher level = more trays, and gold ones)
	local trays = 3 + level * 2
	for i = 1, trays do
		local trayColor = (level >= 3 and i > trays - 2) and GOLD or Color3.fromRGB(240, 120, 60)
		part(model, "Tray", Vector3.new(2.7, 0.18, 2.0), CFrame.new(0, 0.85 + i * 0.42, 0) * CFrame.Angles(0, math.rad((i % 2) * 6 - 3), 0), trayColor)
		part(model, "TrayLip", Vector3.new(2.7, 0.3, 0.14), CFrame.new(0, 0.98 + i * 0.42, 1.0), trayColor)
	end
	-- Apple-fork mascot on top
	appleForkBody(model, 6.35, Color3.fromRGB(245, 190, 60), GOLD, 4)
	-- Fork currency relief (front)
	fork(model, CFrame.new(0, 2.2, 1.45), 0.9, GOLD)
	part(model, "Muzzle", Vector3.new(0.2, 0.2, 0.2), CFrame.new(0, 6.4, 0), DARK).Transparency = 1
end

TOWER_BUILDERS.Bell = function(model: Model, level: number)
	towerBase(model, Color3.fromRGB(255, 215, 90))
	-- Wooden posts + beam
	for _, sx in { -1.3, 1.3 } do
		part(model, "Post", Vector3.new(0.42, 5.2, 0.42), CFrame.new(sx, 2.9, 0), Color3.fromRGB(120, 82, 52), Enum.Material.Wood)
	end
	part(model, "Beam", Vector3.new(3.6, 0.5, 0.6), CFrame.new(0, 5.65, 0), Color3.fromRGB(140, 96, 60), Enum.Material.Wood)
	part(model, "RoofL", Vector3.new(4.2, 0.18, 2.0), CFrame.new(0, 6.45, -0.8) * CFrame.Angles(math.rad(32), 0, 0), Color3.fromRGB(200, 70, 60))
	part(model, "RoofR", Vector3.new(4.2, 0.18, 2.0), CFrame.new(0, 6.45, 0.8) * CFrame.Angles(math.rad(-32), 0, 0), Color3.fromRGB(220, 85, 70))
	-- Gold bell (flattened sphere + skirt + clapper)
	local bell = ball(model, "BellBody", 2.3, Vector3.new(0, 4.15, 0), GOLD, Enum.Material.Metal)
	bell.Size = Vector3.new(2.3, 2.5, 2.3)
	cyl(model, "BellSkirt", 0.55, 2.75, CFrame.new(0, 3.05, 0) * CFrame.Angles(0, 0, math.rad(90)), GOLD, Enum.Material.Metal)
	ball(model, "Clapper", 0.6, Vector3.new(0, 2.7, 0), Color3.fromRGB(160, 110, 30), Enum.Material.Metal)
	part(model, "Rope", Vector3.new(0.14, 1.1, 0.14), CFrame.new(0, 5.15, 0), STEM, Enum.Material.Fabric)
	-- Apple relief on the bell face
	apple(model, Vector3.new(0, 4.3, 1.18), 0.95, Color3.fromRGB(226, 48, 48))
	-- Sound-wave ring anchor (particles attached by the server)
	local anchor = part(model, "RingAnchor", Vector3.new(0.2, 0.2, 0.2), CFrame.new(0, 3.4, 0), DARK)
	anchor.Transparency = 1
	if level >= 2 then
		for _, sx in { -1.3, 1.3 } do
			ball(model, "SideBell", 0.95, Vector3.new(sx, 4.9, 0), GOLD, Enum.Material.Metal)
		end
	end
	if level >= 3 then
		chefHat(model, Vector3.new(0, 7.15, 0), 0.9)
	end
	part(model, "Muzzle", Vector3.new(0.2, 0.2, 0.2), CFrame.new(0, 4.2, 0), DARK).Transparency = 1
end

function ModelBuilder.BuildTower(towerId: string, level: number): Model
	local model = Instance.new("Model")
	model.Name = towerId
	local builder = TOWER_BUILDERS[towerId]
	if builder then
		builder(model, level)
	end
	return model
end

-- ===== Enemies =====
-- Humanoid base: legs (can swing, named LegL/LegR), torso, arms (ArmL/ArmR), head, face
local function humanoid(model: Model, opts)
	local s = opts.Scale or 1
	local skin = opts.Skin or Color3.fromRGB(245, 205, 170)
	local shirt = opts.Shirt
	local pants = opts.Pants
	-- Legs: pivot at the hip, Part center shifted down; rotation handled via CFrame pivot (server stores the original CFrame)
	for _, side in { { "LegL", -0.42 }, { "LegR", 0.42 } } do
		local leg = part(model, side[1], Vector3.new(0.62 * s, 1.5 * s, 0.7 * s),
			CFrame.new(side[2] * s, 0.95 * s, 0), pants)
		part(model, side[1] .. "Shoe", Vector3.new(0.66 * s, 0.32 * s, 1.05 * s),
			CFrame.new(side[2] * s, 0.16 * s, 0.16 * s), DARK)
		leg:SetAttribute("HipY", 1.7 * s)
	end
	-- Torso (two sections for a slight taper)
	part(model, "Torso", Vector3.new(1.7 * s, 1.9 * s, 0.95 * s), CFrame.new(0, 2.65 * s, 0), shirt)
	part(model, "Belt", Vector3.new(1.76 * s, 0.34 * s, 1.0 * s), CFrame.new(0, 1.82 * s, 0), DARK)
	if opts.Tie then
		part(model, "Tie", Vector3.new(0.34 * s, 1.25 * s, 0.12 * s), CFrame.new(0, 2.85 * s, 0.53 * s), opts.Tie)
		part(model, "ShirtV", Vector3.new(0.7 * s, 0.8 * s, 0.1 * s), CFrame.new(0, 3.3 * s, 0.5 * s), CREAM)
	end
	if opts.Apron then
		part(model, "Apron", Vector3.new(1.5 * s, 1.7 * s, 0.12 * s), CFrame.new(0, 2.5 * s, 0.54 * s), CREAM)
	end
	-- Arms
	for _, side in { { "ArmL", -1.18 }, { "ArmR", 1.18 } } do
		part(model, side[1], Vector3.new(0.55 * s, 1.7 * s, 0.6 * s),
			CFrame.new(side[2] * s, 2.7 * s, 0), shirt)
		ball(model, side[1] .. "Hand", 0.55 * s, Vector3.new(side[2] * s, 1.78 * s, 0), skin)
	end
	-- Head
	ball(model, "Head", 1.35 * s, Vector3.new(0, 4.35 * s, 0), skin)
	-- Eyes (angry brows)
	for _, sx in { -0.3, 0.3 } do
		ball(model, "Eye", 0.17 * s, Vector3.new(sx * s, 4.48 * s, 0.62 * s), DARK).CastShadow = false
		part(model, "Brow", Vector3.new(0.34 * s, 0.09 * s, 0.08 * s),
			CFrame.new(sx * s, 4.72 * s, 0.64 * s) * CFrame.Angles(0, 0, math.rad(sx < 0 and -28 or 28)), DARK).CastShadow = false
	end
	-- Mouth (shouting O shape)
	local mouth = ball(model, "Mouth", 0.34 * s, Vector3.new(0, 4.05 * s, 0.62 * s), Color3.fromRGB(120, 50, 50))
	mouth.Size = Vector3.new(0.34 * s, 0.42 * s, 0.16 * s)
	mouth.CastShadow = false
	return s
end

local ENEMY_BUILDERS = {}

ENEMY_BUILDERS.Monitor = function(model: Model)
	humanoid(model, { Scale = 1, Shirt = Color3.fromRGB(60, 110, 200), Pants = Color3.fromRGB(50, 52, 70) })
	-- Hall monitor armband + whistle + name clipboard
	part(model, "Armband", Vector3.new(0.62, 0.5, 0.68), CFrame.new(-1.18, 3.25, 0), Color3.fromRGB(235, 64, 64))
	part(model, "Clipboard", Vector3.new(1.0, 1.35, 0.12), CFrame.new(1.35, 2.2, 0.45) * CFrame.Angles(math.rad(-12), math.rad(-18), 0), Color3.fromRGB(170, 130, 85), Enum.Material.Wood)
	part(model, "Paper", Vector3.new(0.85, 1.15, 0.06), CFrame.new(1.35, 2.22, 0.53) * CFrame.Angles(math.rad(-12), math.rad(-18), 0), CREAM)
	ball(model, "Whistle", 0.3, Vector3.new(0.25, 3.35, 0.55), GOLD, Enum.Material.Metal)
	-- Cap
	cyl(model, "Cap", 0.4, 1.45, CFrame.new(0, 4.95, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(40, 80, 170))
	part(model, "CapBrim", Vector3.new(1.1, 0.12, 0.8), CFrame.new(0, 4.82, 0.85), Color3.fromRGB(40, 80, 170))
end

ENEMY_BUILDERS.Runner = function(model: Model)
	humanoid(model, { Scale = 0.95, Shirt = Color3.fromRGB(250, 190, 60), Pants = Color3.fromRGB(70, 160, 90) })
	-- Backpack + toast in mouth + sweat drops
	part(model, "Backpack", Vector3.new(1.25, 1.55, 0.65), CFrame.new(0, 2.85, -0.8), Color3.fromRGB(235, 100, 60))
	part(model, "BackpackFlap", Vector3.new(1.3, 0.55, 0.7), CFrame.new(0, 3.5, -0.8), Color3.fromRGB(200, 75, 45))
	part(model, "Toast", Vector3.new(0.75, 0.75, 0.16), CFrame.new(0.15, 3.95, 0.72) * CFrame.Angles(math.rad(8), 0, math.rad(-10)), Color3.fromRGB(245, 215, 160))
	part(model, "ToastCrust", Vector3.new(0.82, 0.3, 0.17), CFrame.new(0.15, 4.3, 0.72) * CFrame.Angles(math.rad(8), 0, math.rad(-10)), Color3.fromRGB(190, 130, 70))
	for i = 1, 3 do
		ball(model, "Sweat", 0.2, Vector3.new(-0.75 + i * 0.35, 4.95 + (i % 2) * 0.25, 0.3), Color3.fromRGB(140, 210, 255), Enum.Material.Neon).CastShadow = false
	end
	-- Hair cowlick
	part(model, "HairTuft", Vector3.new(0.2, 0.7, 0.2), CFrame.new(0.2, 5.25, 0) * CFrame.Angles(0, 0, math.rad(-25)), Color3.fromRGB(70, 50, 35))
end

ENEMY_BUILDERS.Swarm = function(model: Model)
	local shirts = { Color3.fromRGB(120, 200, 120), Color3.fromRGB(250, 150, 180), Color3.fromRGB(150, 180, 250), Color3.fromRGB(250, 220, 130) }
	humanoid(model, { Scale = 0.85, Shirt = shirts[math.random(1, #shirts)], Pants = Color3.fromRGB(80, 80, 110) })
	-- Holding a tray
	part(model, "Tray", Vector3.new(1.7, 0.14, 1.2), CFrame.new(0, 2.35, 0.95), Color3.fromRGB(240, 120, 60))
	apple(model, Vector3.new(-0.4, 2.75, 0.95), 0.6, Color3.fromRGB(226, 48, 48))
	cyl(model, "MilkCup", 0.55, 0.45, CFrame.new(0.45, 2.7, 0.95) * CFrame.Angles(0, 0, math.rad(90)), CREAM)
end

ENEMY_BUILDERS.ShieldTeacher = function(model: Model)
	humanoid(model, { Scale = 1.1, Shirt = Color3.fromRGB(130, 90, 180), Pants = Color3.fromRGB(60, 55, 80), Apron = true })
	-- Giant tray shield
	part(model, "Shield", Vector3.new(2.6, 3.2, 0.22), CFrame.new(0, 2.6, 1.05), Color3.fromRGB(240, 120, 60))
	part(model, "ShieldRim", Vector3.new(2.8, 0.3, 0.26), CFrame.new(0, 4.3, 1.05), Color3.fromRGB(205, 95, 45))
	part(model, "ShieldRimB", Vector3.new(2.8, 0.3, 0.26), CFrame.new(0, 0.95, 1.05), Color3.fromRGB(205, 95, 45))
	apple(model, Vector3.new(0, 2.9, 1.25), 1.0, Color3.fromRGB(226, 48, 48))
	-- Hair bun + glasses
	ball(model, "Bun", 0.8, Vector3.new(0, 5.35, -0.25), Color3.fromRGB(90, 60, 45))
	for _, sx in { -0.36, 0.36 } do
		cyl(model, "Glasses", 0.08, 0.52, CFrame.new(sx, 4.93, 0.72), DARK, Enum.Material.Metal)
	end
end

ENEMY_BUILDERS.Undercover = function(model: Model)
	humanoid(model, { Scale = 1, Shirt = Color3.fromRGB(45, 45, 60), Pants = Color3.fromRGB(35, 35, 48), Tie = Color3.fromRGB(160, 40, 50) })
	-- Sunglasses + trench coat collar + fake mustache (whole model made semi-transparent by the server)
	part(model, "Sunglasses", Vector3.new(1.15, 0.34, 0.14), CFrame.new(0, 4.52, 0.66), DARK, Enum.Material.Metal)
	part(model, "CollarL", Vector3.new(0.5, 0.9, 0.14), CFrame.new(-0.55, 3.75, 0.45) * CFrame.Angles(0, math.rad(25), math.rad(18)), Color3.fromRGB(35, 35, 48))
	part(model, "CollarR", Vector3.new(0.5, 0.9, 0.14), CFrame.new(0.55, 3.75, 0.45) * CFrame.Angles(0, math.rad(-25), math.rad(-18)), Color3.fromRGB(35, 35, 48))
	part(model, "Mustache", Vector3.new(0.85, 0.2, 0.14), CFrame.new(0, 4.22, 0.68), Color3.fromRGB(60, 45, 35))
	cyl(model, "Hat", 0.55, 1.5, CFrame.new(0, 5.05, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(35, 35, 48))
	cyl(model, "HatBrim", 0.1, 2.0, CFrame.new(0, 4.82, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(35, 35, 48))
end

ENEMY_BUILDERS.Drone = function(model: Model)
	-- Confiscation Drone: body + four rotors + claw gripping a fork + red eye
	part(model, "Body", Vector3.new(1.7, 0.8, 2.2), CFrame.new(0, 3.4, 0), Color3.fromRGB(70, 72, 88), Enum.Material.Metal)
	ball(model, "Eye", 0.55, Vector3.new(0, 3.45, 1.12), Color3.fromRGB(255, 60, 60), Enum.Material.Neon).CastShadow = false
	part(model, "Stripe", Vector3.new(1.76, 0.3, 2.26), CFrame.new(0, 3.15, 0), Color3.fromRGB(245, 190, 60))
	for _, corner in { { -1.25, -1.25 }, { 1.25, -1.25 }, { -1.25, 1.25 }, { 1.25, 1.25 } } do
		part(model, "Arm", Vector3.new(0.22, 0.22, 0.22), CFrame.new(corner[1] * 0.72, 3.65, corner[2] * 0.72), DARK, Enum.Material.Metal)
		local rotor = cyl(model, "Rotor", 0.08, 1.7, CFrame.new(corner[1], 3.85, corner[2]) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(200, 205, 215), Enum.Material.Metal)
		rotor.Transparency = 0.45
		rotor.CastShadow = false
		cyl(model, "Motor", 0.4, 0.4, CFrame.new(corner[1], 3.7, corner[2]) * CFrame.Angles(0, 0, math.rad(90)), DARK, Enum.Material.Metal)
	end
	-- Claw + confiscated fork
	part(model, "ClawArm", Vector3.new(0.2, 1.0, 0.2), CFrame.new(0, 2.55, 0), DARK, Enum.Material.Metal)
	for _, sx in { -0.35, 0.35 } do
		part(model, "Claw", Vector3.new(0.16, 0.8, 0.16), CFrame.new(sx, 1.95, 0) * CFrame.Angles(0, 0, math.rad(sx < 0 and 22 or -22)), SILVER, Enum.Material.Metal)
	end
	fork(model, CFrame.new(0, 1.55, 0) * CFrame.Angles(0, 0, math.rad(90)), 0.75, GOLD)
end

local function principalLook(model: Model, scale: number, suit: Color3, tie: Color3)
	humanoid(model, { Scale = scale, Shirt = suit, Pants = Color3.fromRGB(40, 40, 52), Tie = tie })
	-- Bald shine + hair on the sides
	local shine = ball(model, "BaldShine", 0.5 * scale, Vector3.new(-0.3 * scale, 4.95 * scale, 0.35 * scale), Color3.fromRGB(255, 255, 255), Enum.Material.Neon)
	shine.Transparency = 0.5
	shine.CastShadow = false
	for _, sx in { -0.68, 0.68 } do
		ball(model, "SideHair", 0.55 * scale, Vector3.new(sx * scale, 4.55 * scale, -0.1 * scale), Color3.fromRGB(150, 150, 155))
	end
	-- Glasses
	for _, sx in { -0.32, 0.32 } do
		cyl(model, "Glasses", 0.07 * scale, 0.5 * scale, CFrame.new(sx * scale, 4.5 * scale, 0.66 * scale), DARK, Enum.Material.Metal)
	end
	part(model, "GlassesBridge", Vector3.new(0.3 * scale, 0.07 * scale, 0.07 * scale), CFrame.new(0, 4.52 * scale, 0.66 * scale), DARK)
	-- Briefcase
	part(model, "Briefcase", Vector3.new(1.5 * scale, 1.1 * scale, 0.45 * scale), CFrame.new(1.35 * scale, 1.55 * scale, 0), Color3.fromRGB(120, 80, 50), Enum.Material.Leather)
	part(model, "BriefcaseHandle", Vector3.new(0.7 * scale, 0.16 * scale, 0.16 * scale), CFrame.new(1.35 * scale, 2.2 * scale, 0), DARK)
	part(model, "BriefcaseClasp", Vector3.new(0.3 * scale, 0.25 * scale, 0.1 * scale), CFrame.new(1.35 * scale, 1.75 * scale, 0.26 * scale), GOLD, Enum.Material.Metal)
end

ENEMY_BUILDERS.VicePrincipal = function(model: Model)
	principalLook(model, 1.35, Color3.fromRGB(80, 70, 110), Color3.fromRGB(90, 160, 220))
	-- Megaphone (source of the tower stun)
	cyl(model, "Megaphone", 1.3, 1.15, CFrame.new(-1.9, 3.9, 0.5) * CFrame.Angles(math.rad(78), 0, math.rad(20)), Color3.fromRGB(235, 64, 64))
	cyl(model, "MegaphoneMouth", 0.3, 0.5, CFrame.new(-1.55, 3.35, 0.15) * CFrame.Angles(math.rad(78), 0, math.rad(20)), CREAM)
end

ENEMY_BUILDERS.Principal = function(model: Model)
	principalLook(model, 1.7, Color3.fromRGB(38, 38, 52), Color3.fromRGB(200, 40, 55))
	-- Epaulettes + gold badge + bundle of confiscated forks on his back
	for _, sx in { -1.05, 1.05 } do
		part(model, "Epaulette", Vector3.new(0.85, 0.28, 0.95), CFrame.new(sx * 1.7, 3.72 * 1.7, 0), GOLD, Enum.Material.Metal)
	end
	ball(model, "Badge", 0.55, Vector3.new(-0.75, 5.35, 0.85), GOLD, Enum.Material.Metal)
	for i = -1, 1 do
		fork(model, CFrame.new(i * 0.85, 5.6, -1.05) * CFrame.Angles(math.rad(-18), 0, math.rad(i * 16)), 1.15, SILVER)
	end
	-- Red cape
	part(model, "Cape", Vector3.new(2.6, 4.6, 0.16), CFrame.new(0, 3.6, -1.15) * CFrame.Angles(math.rad(7), 0, 0), Color3.fromRGB(180, 35, 50), Enum.Material.Fabric)
end

function ModelBuilder.BuildEnemy(enemyId: string): Model
	local model = Instance.new("Model")
	model.Name = enemyId
	local builder = ENEMY_BUILDERS[enemyId]
	if builder then
		builder(model)
	end
	return model
end

-- ===== Signs / name tags (shared by lobby and map) =====
-- Wooden board + SurfaceGui text. cf sets position and orientation (text is on the Front face, the reverse side when looking out along -Z)
function ModelBuilder.SignBoard(parent: Instance, name: string, size: Vector3, cf: CFrame, bg: Color3, text: string, textColor: Color3, material: Enum.Material?): Part
	local board = part(parent, name, size, cf, bg, material or Enum.Material.Wood)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Back -- cf +Z side faces the viewer
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.Parent = board
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = textColor
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.TextWrapped = true
	label.Parent = gui
	return board
end

-- NPC overhead name tag (BillboardGui, always faces the player)
function ModelBuilder.NameTag(parent: Instance, pos: Vector3, name: string, role: string, accent: Color3)
	local anchor = part(parent, "NameTagAnchor", Vector3.new(0.2, 0.2, 0.2), CFrame.new(pos), accent)
	anchor.Transparency = 1
	anchor.CastShadow = false
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(190, 52)
	gui.AlwaysOnTop = true
	gui.MaxDistance = 70
	gui.Parent = anchor
	local bg = Instance.new("Frame")
	bg.Size = UDim2.fromScale(1, 1)
	bg.BackgroundColor3 = Color3.fromRGB(28, 26, 34)
	bg.BackgroundTransparency = 0.22
	bg.BorderSizePixel = 0
	bg.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = bg
	local stroke = Instance.new("UIStroke")
	stroke.Color = accent
	stroke.Thickness = 2
	stroke.Transparency = 0.25
	stroke.Parent = bg
	local nameLabel = Instance.new("TextLabel")
	nameLabel.Size = UDim2.new(1, 0, 0, 28)
	nameLabel.BackgroundTransparency = 1
	nameLabel.Text = name
	nameLabel.TextColor3 = Color3.fromRGB(250, 243, 228)
	nameLabel.Font = Enum.Font.GothamBlack
	nameLabel.TextSize = 19
	nameLabel.Parent = bg
	local roleLabel = Instance.new("TextLabel")
	roleLabel.Size = UDim2.new(1, 0, 0, 20)
	roleLabel.Position = UDim2.fromOffset(0, 28)
	roleLabel.BackgroundTransparency = 1
	roleLabel.Text = role
	roleLabel.TextColor3 = accent
	roleLabel.Font = Enum.Font.GothamBold
	roleLabel.TextSize = 14
	roleLabel.Parent = bg
	return anchor
end

return ModelBuilder
