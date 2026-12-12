--!strict
-- Builds the launch site: the floor, the winding line with ropes, the stage with
-- Mateo's picture, the big facts screen and the rocket. All made from parts when the game starts.
-- Everything goes in Workspace.LaunchSite, which is rebuilt each time the game starts.

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local LineLayout = require(Shared.LineLayout)
local CharacterBuilder = require(Shared.CharacterBuilder)

local WorldBuilder = {}

export type World = {
	folder: Folder,
	mateo: Model,
	dad: Model,
	factsLabel: TextLabel,
	rocket: Model,
	entrance: BasePart,
}

local folder: Folder

local function block(name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material?, parent: Instance?): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent or folder
	return p
end

local function textOn(p: BasePart, faceId: Enum.NormalId, text: string, color: Color3, bg: Color3?, font: Enum.Font?): TextLabel
	local gui = Instance.new("SurfaceGui")
	gui.Face = faceId
	gui.PixelsPerStud = 40
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.LightInfluence = 0 -- readable at night
	gui.Parent = p
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = if bg then 0 else 1
	label.BackgroundColor3 = bg or Color3.new(1, 1, 1)
	label.TextColor3 = color
	label.TextScaled = true
	label.TextWrapped = true
	label.Font = font or Enum.Font.FredokaOne
	label.Text = text
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0.04, 0)
	pad.PaddingRight = UDim.new(0.04, 0)
	pad.PaddingTop = UDim.new(0.04, 0)
	pad.PaddingBottom = UDim.new(0.04, 0)
	pad.Parent = label
	label.Parent = gui
	return label
end

-- A sign on a post. Text faces "facing" direction.
local function sign(text: string, at: Vector3, facing: Vector3, width: number, height: number, color: Color3?)
	local postH = 4
	block("SignPost", Vector3.new(0.4, postH + height / 2, 0.4), CFrame.new(at + Vector3.new(0, (postH + height / 2) / 2, 0)), Color3.fromRGB(90, 90, 95), Enum.Material.Metal)
	local board = block("Sign", Vector3.new(width, height, 0.3), CFrame.lookAt(at + Vector3.new(0, postH + height / 2, 0), at + Vector3.new(0, postH + height / 2, 0) + facing), color or Color3.fromRGB(30, 50, 110))
	textOn(board, Enum.NormalId.Front, text, Color3.new(1, 1, 1))
	textOn(board, Enum.NormalId.Back, text, Color3.new(1, 1, 1))
end

-- A velvet rope fence from a to b (on the floor), with posts.
local function rope(a: Vector3, b: Vector3)
	local len = (b - a).Magnitude
	if len < 0.5 then
		return
	end
	local posts = math.max(1, math.floor(len / 8))
	for i = 0, posts do
		local p = a:Lerp(b, i / posts)
		local post = block("Post", Vector3.new(3, 0.5, 0.5), CFrame.new(p + Vector3.new(0, 1.5, 0)) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(220, 180, 60), Enum.Material.Metal)
		post.Shape = Enum.PartType.Cylinder
		post.CanCollide = false
		local base = block("PostBase", Vector3.new(0.3, 1.2, 1.2), CFrame.new(p + Vector3.new(0, 0.15, 0)) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(60, 60, 60), Enum.Material.Metal)
		base.Shape = Enum.PartType.Cylinder
		base.CanCollide = false
	end
	local mid = (a + b) / 2 + Vector3.new(0, 2.6, 0)
	local r = block("Rope", Vector3.new(0.25, 0.25, len), CFrame.lookAt(mid, mid + (b - a)), Color3.fromRGB(170, 20, 40), Enum.Material.Fabric)
	r.CanCollide = false
end

local function buildFloor()
	block("Ground", Vector3.new(400, 2, 400), CFrame.new(0, -1, 0), Color3.fromRGB(110, 160, 80), Enum.Material.Grass)
	block("Plaza", Vector3.new(90, 0.2, 110), CFrame.new(0, -0.05, -10), Color3.fromRGB(190, 190, 185), Enum.Material.Concrete)
	block("PathToPad", Vector3.new(16, 0.2, 80), CFrame.new(0, -0.04, -110), Color3.fromRGB(150, 150, 150), Enum.Material.Concrete)
	block("Lobby", Vector3.new(60, 0.2, 30), CFrame.new(0, -0.05, 58), Color3.fromRGB(200, 195, 185), Enum.Material.Concrete)
	block("ExitArea", Vector3.new(24, 0.2, 30), CFrame.new(LineLayout.ExitSpot + Vector3.new(0, -0.05, 4)), Color3.fromRGB(200, 195, 185), Enum.Material.Concrete)

	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "LobbySpawn"
	spawn.Size = Vector3.new(10, 1, 10)
	spawn.CFrame = CFrame.new(LineLayout.LobbySpawn + Vector3.new(0, 0.5, 0))
	spawn.Anchored = true
	spawn.Color = Color3.fromRGB(80, 140, 230)
	spawn.Material = Enum.Material.Neon
	spawn.Transparency = 0.3
	spawn.Duration = 0
	spawn.Parent = folder
end

local function buildLine(): BasePart
	local y = LineLayout.FloorY
	local w = LineLayout.RowHalfWidth + 4
	local half = LineLayout.RowGap / 2
	local first = LineLayout.FirstRowZ
	local last = first + (LineLayout.RowCount - 1) * LineLayout.RowGap

	-- front fence, with a gap in the middle that leads to the stage
	rope(Vector3.new(-w, y, first - half), Vector3.new(-4, y, first - half))
	rope(Vector3.new(4, y, first - half), Vector3.new(w, y, first - half))
	rope(Vector3.new(-4, y, first - half), Vector3.new(-4, y, -41))
	rope(Vector3.new(4, y, first - half), Vector3.new(4, y, -41))
	-- side fences
	rope(Vector3.new(-w, y, first - half), Vector3.new(-w, y, last + half))
	rope(Vector3.new(w, y, first - half), Vector3.new(w, y, last + half))
	-- dividers between rows, open at the end where the line turns
	for row = 0, LineLayout.RowCount - 2 do
		local z = first + row * LineLayout.RowGap + half
		if LineLayout.turnX(row) < 0 then
			rope(Vector3.new(-w + 8, y, z), Vector3.new(w, y, z))
		else
			rope(Vector3.new(-w, y, z), Vector3.new(w - 8, y, z))
		end
	end
	-- back fence, open at the entrance
	local entranceX = LineLayout.Entrance.X
	rope(Vector3.new(-w, y, last + half), Vector3.new(entranceX - 4, y, last + half))
	rope(Vector3.new(entranceX + 4, y, last + half), Vector3.new(w, y, last + half))

	-- the entrance pad
	local pad = block("LineEntrance", Vector3.new(8, 0.4, 6), CFrame.new(LineLayout.Entrance + Vector3.new(0, 0.2, 2)), Color3.fromRGB(255, 200, 40), Enum.Material.Neon)
	pad.CanCollide = false
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "JoinPrompt"
	prompt.ActionText = "Join the line"
	prompt.ObjectText = "Meet Mateo"
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	prompt.Parent = pad
	sign("LINE STARTS HERE\nMeet MATEO before he leaves for Jupiter!", LineLayout.Entrance + Vector3.new(7, 0, 4), Vector3.new(0, 0, 1), 10, 4, Color3.fromRGB(200, 40, 60))

	-- funny signs along the line
	local jokes = {
		"WAIT TIME FROM HERE: yes",
		"You are closer than you were before",
		"Please do not feed the astronaut",
		"Crying is allowed in this line",
		"Fun fact: you are standing",
		"Almost there! (not really)",
		"Jupiter: 600,000,000 km  /  Mateo: a lot closer",
	}
	for i, text in jokes do
		local row = i % LineLayout.RowCount
		local z = first + row * LineLayout.RowGap + half
		local side = if i % 2 == 0 then -w - 3 else w + 3
		sign(text, Vector3.new(side, y, z), Vector3.new(-math.sign(side), 0, 0), 7, 3, Color3.fromRGB(30, 50, 110))
	end
	return pad
end

local function buildStage(): (Model, Model)
	local c = LineLayout.StageCenter
	local size = LineLayout.StageSize
	block("Stage", size, CFrame.new(c.X, size.Y / 2, c.Z), Color3.fromRGB(40, 45, 70), Enum.Material.SmoothPlastic)
	block("StageEdge", Vector3.new(size.X, 0.4, 0.6), CFrame.new(c.X, size.Y + 0.1, c.Z + size.Z / 2 - 0.3), Color3.fromRGB(255, 200, 40), Enum.Material.Neon)
	-- steps up to the stage
	for i = 1, 3 do
		block("Step", Vector3.new(8, i, 1), CFrame.new(0, i / 2, c.Z + size.Z / 2 + (3 - i) + 0.5), Color3.fromRGB(60, 65, 90))
	end
	-- red carpet
	block("Carpet", Vector3.new(6, 0.1, 14), CFrame.new(0, size.Y + 0.05, c.Z + 1), Color3.fromRGB(180, 20, 40), Enum.Material.Fabric)

	-- the big frame with Mateo's picture
	local p = LineLayout.PictureCenter
	block("FrameBack", Vector3.new(26, 26, 1), CFrame.new(p + Vector3.new(0, 0, 0.6)), Color3.fromRGB(220, 175, 60), Enum.Material.Metal)
	local canvas = block("Picture", Vector3.new(23, 23, 0.4), CFrame.new(p), Color3.fromRGB(20, 20, 30))
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.PixelsPerStud = 30
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.LightInfluence = 0
	gui.Parent = canvas
	-- the picture itself is drawn by each player's game (see client/Main and shared/PixelPicture)
	gui.Name = "PictureGui"
	for _, x in { -13.5, 13.5 } do
		block("FramePillar", Vector3.new(1.5, p.Y + 13, 1.5), CFrame.new(x, (p.Y + 13) / 2, p.Z + 0.6), Color3.fromRGB(220, 175, 60), Enum.Material.Metal)
	end
	local banner = block("Banner", Vector3.new(30, 4, 0.6), CFrame.new(p + Vector3.new(0, 15.5, 0.4)), Color3.fromRGB(200, 40, 60))
	textOn(banner, Enum.NormalId.Front, "MEET MATEO  -  BOUND FOR JUPITER", Color3.new(1, 1, 1))

	local mateo = CharacterBuilder.mateo(CFrame.lookAt(LineLayout.MateoSpot + Vector3.new(0, 3.4, 0), LineLayout.MateoSpot + Vector3.new(0, 3.4, 10)))
	mateo.Parent = folder
	local dad = CharacterBuilder.dad(CFrame.lookAt(LineLayout.DadSpot + Vector3.new(0, 3, 0), LineLayout.DadSpot + Vector3.new(0, 3, 10)))
	dad.Parent = folder
	return mateo, dad
end

local function buildFactsScreen(): TextLabel
	local at = Vector3.new(-46, 14, -20)
	block("ScreenPole", Vector3.new(1.5, 14, 1.5), CFrame.new(at.X, 5, at.Z), Color3.fromRGB(60, 60, 65), Enum.Material.Metal)
	local screen = block("FactsScreen", Vector3.new(24, 10, 1), CFrame.lookAt(at, at + Vector3.new(1, 0, 0.35)), Color3.fromRGB(10, 10, 20))
	return textOn(screen, Enum.NormalId.Front, "Welcome to the Mateo launch!", Color3.fromRGB(120, 230, 255), Color3.fromRGB(10, 15, 35), Enum.Font.GothamBold)
end

local function buildRocket(): Model
	local base = LineLayout.RocketBase
	block("LaunchPad", Vector3.new(40, 4, 40), CFrame.new(base + Vector3.new(0, 2, 0)), Color3.fromRGB(120, 120, 125), Enum.Material.Concrete)

	-- launch tower (stays behind when the rocket launches)
	for _, dx in { -1, 1 } do
		for _, dz in { -1, 1 } do
			block("TowerLeg", Vector3.new(1, 80, 1), CFrame.new(base + Vector3.new(16 + dx * 3, 44, dz * 3)), Color3.fromRGB(180, 70, 40), Enum.Material.Metal)
		end
	end
	for h = 10, 80, 10 do
		block("TowerFloor", Vector3.new(7, 0.6, 7), CFrame.new(base + Vector3.new(16, 4 + h, 0)), Color3.fromRGB(150, 60, 35), Enum.Material.DiamondPlate)
	end
	block("Arm", Vector3.new(8, 1.5, 2), CFrame.new(base + Vector3.new(9, 64, 0)), Color3.fromRGB(150, 60, 35), Enum.Material.Metal)

	local rocket = Instance.new("Model")
	rocket.Name = "Rocket"
	local function piece(name: string, size: Vector3, offset: Vector3, color: Color3, shape: Enum.PartType?, rot: CFrame?): Part
		local p = block(name, size, CFrame.new(base + offset) * (rot or CFrame.new()), color, Enum.Material.SmoothPlastic, rocket)
		if shape then
			p.Shape = shape
		end
		return p
	end
	local upright = CFrame.Angles(0, 0, math.rad(90))
	local body = piece("Body", Vector3.new(60, 9, 9), Vector3.new(0, 34, 0), Color3.fromRGB(245, 245, 245), Enum.PartType.Cylinder, upright)
	piece("Stripe1", Vector3.new(4, 9.2, 9.2), Vector3.new(0, 20, 0), Color3.fromRGB(240, 120, 30), Enum.PartType.Cylinder, upright)
	piece("Stripe2", Vector3.new(2, 9.2, 9.2), Vector3.new(0, 50, 0), Color3.fromRGB(240, 120, 30), Enum.PartType.Cylinder, upright)
	-- pointy nose from stacked rings
	for i = 0, 5 do
		local d = 9 - i * 1.5
		piece("Nose", Vector3.new(1.6, d, d), Vector3.new(0, 64.8 + i * 1.6, 0), Color3.fromRGB(240, 120, 30), Enum.PartType.Cylinder, upright)
	end
	piece("Window", Vector3.new(0.4, 2.6, 2.6), Vector3.new(0, 56, -4.4), Color3.fromRGB(80, 170, 230), Enum.PartType.Cylinder, CFrame.Angles(0, math.rad(90), 0))
	for i = 0, 3 do
		local a = math.rad(45 + 90 * i)
		local dir = Vector3.new(math.cos(a), 0, math.sin(a))
		piece("Fin", Vector3.new(0.6, 10, 5), Vector3.new(0, 9, 0) + dir * 6, Color3.fromRGB(200, 40, 60), nil, CFrame.Angles(0, -a + math.rad(90), 0))
		local b = math.rad(90 * i)
		piece("Booster", Vector3.new(20, 3, 3), Vector3.new(0, 14, 0) + Vector3.new(math.cos(b), 0, math.sin(b)) * 5.8, Color3.fromRGB(230, 230, 230), Enum.PartType.Cylinder, upright)
	end
	local nameplate = piece("Name", Vector3.new(7, 2, 0.2), Vector3.new(0, 36, -4.6), Color3.new(1, 1, 1))
	nameplate.Transparency = 1
	textOn(nameplate, Enum.NormalId.Front, "JUPITER ONE", Color3.fromRGB(20, 40, 90))
	local engine = piece("Engine", Vector3.new(2, 6, 6), Vector3.new(0, 4.5, 0), Color3.fromRGB(70, 70, 75), Enum.PartType.Cylinder, upright)
	local fire = Instance.new("Fire")
	fire.Enabled = false
	fire.Size = 25
	fire.Heat = -25
	fire.Parent = engine
	local smoke = Instance.new("Smoke")
	smoke.Enabled = false
	smoke.Size = 30
	smoke.RiseVelocity = -10
	smoke.Opacity = 0.4
	smoke.Parent = engine
	rocket.PrimaryPart = body
	rocket.Parent = folder

	-- path sign to the pad
	sign("LAUNCH PAD\n(please don't touch the rocket)", Vector3.new(10, 0, -78), Vector3.new(0, 0, 1), 9, 3.5, Color3.fromRGB(30, 50, 110))
	return rocket
end

local function buildExit()
	sign("Thanks for meeting Mateo!\nWant to do it again? The line starts at the back.", LineLayout.ExitSpot + Vector3.new(0, 0, 10), Vector3.new(0, 0, -1), 12, 4, Color3.fromRGB(40, 140, 80))
end

-- Night sky full of stars, with Jupiter (where Mateo is going) hanging in the sky.
local function setLighting()
	Lighting.ClockTime = 0
	Lighting.Brightness = 1
	Lighting.Ambient = Color3.fromRGB(90, 90, 120)
	Lighting.OutdoorAmbient = Color3.fromRGB(150, 150, 190)
	Lighting.EnvironmentDiffuseScale = 0.5
	Lighting.GlobalShadows = true
	Lighting.FogEnd = 100000
	for _, child in Lighting:GetChildren() do
		if child:IsA("Atmosphere") or child:IsA("Sky") or child:IsA("Clouds") then
			child:Destroy()
		end
	end
	local sky = Instance.new("Sky")
	sky.StarCount = 5000
	sky.CelestialBodiesShown = true
	sky.MoonAngularSize = 14
	sky.Parent = Lighting
	local bloom = Instance.new("BloomEffect")
	bloom.Intensity = 0.6
	bloom.Size = 30
	bloom.Threshold = 1.6
	bloom.Parent = Lighting
end

-- A banded planet built from stacked discs.
local function planet(center: Vector3, radius: number, bands: { Color3 }, tilt: number): Model
	local model = Instance.new("Model")
	model.Name = "Planet"
	local slices = 18
	local thick = radius * 2 / slices
	local base = CFrame.new(center) * CFrame.Angles(0, 0, math.rad(tilt))
	for i = 0, slices - 1 do
		local y = -radius + thick * (i + 0.5)
		local r = math.sqrt(math.max(radius * radius - y * y, 1))
		local disc = block("Band", Vector3.new(thick + 0.2, r * 2, r * 2), base * CFrame.new(0, y, 0) * CFrame.Angles(0, 0, math.rad(90)), bands[i % #bands + 1], Enum.Material.Neon, model)
		disc.Shape = Enum.PartType.Cylinder
		disc.CanCollide = false
		disc.CastShadow = false
	end
	model.Parent = folder
	return model
end

local function buildSpace()
	-- Jupiter, with its big red spot
	local jupiterAt = Vector3.new(-380, 320, -800)
	planet(jupiterAt, 150, {
		Color3.fromRGB(150, 110, 80), Color3.fromRGB(200, 170, 130), Color3.fromRGB(170, 120, 85),
		Color3.fromRGB(215, 190, 155), Color3.fromRGB(140, 95, 70),
	}, 12)
	local spot = block("RedSpot", Vector3.new(30, 24, 30), CFrame.new(jupiterAt + Vector3.new(50, -40, 135)), Color3.fromRGB(170, 70, 50), Enum.Material.Neon)
	spot.Shape = Enum.PartType.Ball
	spot.CanCollide = false
	-- a ringed planet
	local ringedAt = Vector3.new(520, 260, -420)
	planet(ringedAt, 60, { Color3.fromRGB(110, 140, 190), Color3.fromRGB(140, 170, 215) }, -20)
	local ring = block("Ring", Vector3.new(2, 230, 230), CFrame.new(ringedAt) * CFrame.Angles(0, 0, math.rad(-20 + 90)), Color3.fromRGB(190, 180, 150), Enum.Material.Neon)
	ring.Shape = Enum.PartType.Cylinder
	ring.Transparency = 0.5
	ring.CanCollide = false
	-- a small red planet
	planet(Vector3.new(250, 420, 600), 35, { Color3.fromRGB(190, 80, 50), Color3.fromRGB(160, 60, 40) }, 5)

	-- lamps so the launch site isn't dark
	local lampSpots = {
		Vector3.new(-40, 0, -40), Vector3.new(40, 0, -40), Vector3.new(-40, 0, 0), Vector3.new(40, 0, 0),
		Vector3.new(-40, 0, 32), Vector3.new(40, 0, 32), Vector3.new(0, 0, 46), Vector3.new(44, 0, -30),
	}
	for _, at in lampSpots do
		block("LampPost", Vector3.new(0.8, 16, 0.8), CFrame.new(at + Vector3.new(0, 8, 0)), Color3.fromRGB(60, 60, 70), Enum.Material.Metal)
		local bulb = block("Lamp", Vector3.new(2.2, 2.2, 2.2), CFrame.new(at + Vector3.new(0, 16.5, 0)), Color3.fromRGB(255, 230, 170), Enum.Material.Neon)
		bulb.Shape = Enum.PartType.Ball
		local light = Instance.new("PointLight")
		light.Range = 45
		light.Brightness = 1.6
		light.Color = Color3.fromRGB(255, 225, 180)
		light.Shadows = false
		light.Parent = bulb
	end
	-- spotlights on the stage and the picture
	for _, x in { -14, 14 } do
		local holder = block("StageLight", Vector3.new(1.5, 1.5, 1.5), CFrame.lookAt(Vector3.new(x, 14, -40), Vector3.new(0, 8, -58)), Color3.fromRGB(40, 40, 45), Enum.Material.Metal)
		local spotLight = Instance.new("SpotLight")
		spotLight.Range = 40
		spotLight.Angle = 50
		spotLight.Brightness = 3
		spotLight.Face = Enum.NormalId.Front
		spotLight.Parent = holder
	end
	-- the rocket glows a little
	local rocketLight = block("PadLight", Vector3.new(1, 1, 1), CFrame.new(LineLayout.RocketBase + Vector3.new(0, 6, -20)), Color3.new(1, 1, 1), Enum.Material.Neon)
	rocketLight.Transparency = 1
	local pl = Instance.new("PointLight")
	pl.Range = 60
	pl.Brightness = 2
	pl.Parent = rocketLight
end

function WorldBuilder.build(): World
	local existing = workspace:FindFirstChild("LaunchSite")
	if existing then
		existing:Destroy()
	end
	folder = Instance.new("Folder")
	folder.Name = "LaunchSite"
	folder.Parent = workspace

	-- remove the template baseplate if there is one
	local baseplate = workspace:FindFirstChild("Baseplate")
	if baseplate then
		baseplate:Destroy()
	end
	local oldSpawn = workspace:FindFirstChild("SpawnLocation")
	if oldSpawn then
		oldSpawn:Destroy()
	end

	setLighting()
	buildFloor()
	local entrance = buildLine()
	local mateo, dad = buildStage()
	local facts = buildFactsScreen()
	local rocket = buildRocket()
	buildExit()
	buildSpace()

	local fans = Instance.new("Folder")
	fans.Name = "Fans"
	fans.Parent = folder

	return {
		folder = folder,
		mateo = mateo,
		dad = dad,
		factsLabel = facts,
		rocket = rocket,
		entrance = entrance,
	}
end

return WorldBuilder
