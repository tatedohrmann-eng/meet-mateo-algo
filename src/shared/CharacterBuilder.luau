--!strict
-- Builds simple blocky people out of parts: the pretend fans, Mateo's statue and his dad.
-- Every model has an anchored, invisible "Root" part. Move the model by moving Root.

local Config = require(script.Parent.Config)

local CharacterBuilder = {}

local SKIN_TONES = {
	Color3.fromRGB(255, 220, 180), Color3.fromRGB(234, 184, 146), Color3.fromRGB(198, 140, 100),
	Color3.fromRGB(141, 92, 62), Color3.fromRGB(96, 62, 42), Color3.fromRGB(250, 200, 150),
}
local HAIR = {
	Color3.fromRGB(30, 24, 22), Color3.fromRGB(90, 56, 30), Color3.fromRGB(200, 160, 80),
	Color3.fromRGB(160, 60, 30), Color3.fromRGB(60, 60, 60), Color3.fromRGB(240, 120, 200),
}
local SHIRTS = {
	Color3.fromRGB(230, 70, 70), Color3.fromRGB(70, 140, 230), Color3.fromRGB(80, 200, 120),
	Color3.fromRGB(250, 200, 60), Color3.fromRGB(170, 90, 220), Color3.fromRGB(250, 140, 50),
	Color3.fromRGB(240, 240, 240), Color3.fromRGB(40, 200, 200),
}
local PANTS = { Color3.fromRGB(40, 50, 90), Color3.fromRGB(30, 30, 30), Color3.fromRGB(110, 90, 70), Color3.fromRGB(70, 70, 80) }

local function pick<T>(list: { T }, rng: Random): T
	return list[rng:NextInteger(1, #list)]
end

local function part(model: Model, root: BasePart, name: string, size: Vector3, offset: CFrame, color: Color3, shape: Enum.PartType?): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then
		p.Shape = shape
	end
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Massless = true
	p.Anchored = false
	p.CFrame = root.CFrame * offset
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = root
	weld.Part1 = p
	weld.Parent = p
	p.Parent = model
	return p
end

local function newRoot(model: Model, at: CFrame): Part
	local root = Instance.new("Part")
	root.Name = "Root"
	root.Size = Vector3.new(1, 1, 1)
	root.Transparency = 1
	root.Anchored = true
	root.CanCollide = false
	root.CanQuery = false
	root.CanTouch = false
	root.CFrame = at
	root.Parent = model
	model.PrimaryPart = root
	return root
end

-- Draws a simple face (two eyes and a smile) on the front of a head.
local function face(head: BasePart, sad: boolean?)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.CanvasSize = Vector2.new(100, 100)
	gui.LightInfluence = 1
	gui.Parent = head
	local function dot(x: number, y: number, w: number, h: number, color: Color3)
		local f = Instance.new("Frame")
		f.Position = UDim2.fromScale(x, y)
		f.Size = UDim2.fromScale(w, h)
		f.BackgroundColor3 = color
		f.BorderSizePixel = 0
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0.5, 0)
		c.Parent = f
		f.Parent = gui
	end
	dot(0.26, 0.32, 0.12, 0.16, Color3.new(0.08, 0.08, 0.08))
	dot(0.62, 0.32, 0.12, 0.16, Color3.new(0.08, 0.08, 0.08))
	dot(0.33, 0.66, 0.34, 0.07, Color3.new(0.25, 0.1, 0.1))
	if sad then
		-- happy tears
		dot(0.27, 0.5, 0.06, 0.22, Config.Look.Tears)
		dot(0.67, 0.5, 0.06, 0.22, Config.Look.Tears)
	end
end

-- A blocky body. Root sits at the middle of the torso, 3 studs above the floor.
local function body(model: Model, root: BasePart, skin: Color3, shirt: Color3, pants: Color3, hair: Color3?, armOut: boolean?): Part
	part(model, root, "Torso", Vector3.new(2, 2, 1), CFrame.new(0, 0, 0), shirt)
	part(model, root, "LeftLeg", Vector3.new(0.95, 2, 1), CFrame.new(-0.5, -2, 0), pants)
	part(model, root, "RightLeg", Vector3.new(0.95, 2, 1), CFrame.new(0.5, -2, 0), pants)
	part(model, root, "LeftArm", Vector3.new(1, 2, 1), CFrame.new(-1.5, 0, 0), shirt)
	part(model, root, "LeftHand", Vector3.new(0.9, 0.5, 0.9), CFrame.new(-1.5, -1.2, 0), skin)
	if armOut then
		-- right arm held out in front
		part(model, root, "RightArm", Vector3.new(1, 2, 1), CFrame.new(1.5, 0.5, -0.8) * CFrame.Angles(math.rad(80), 0, 0), shirt)
		part(model, root, "RightHand", Vector3.new(0.9, 0.9, 0.5), CFrame.new(1.5, 0.7, -1.9), skin)
	else
		part(model, root, "RightArm", Vector3.new(1, 2, 1), CFrame.new(1.5, 0, 0), shirt)
		part(model, root, "RightHand", Vector3.new(0.9, 0.5, 0.9), CFrame.new(1.5, -1.2, 0), skin)
	end
	local head = part(model, root, "Head", Vector3.new(1.3, 1.3, 1.3), CFrame.new(0, 1.65, 0), skin)
	if hair then
		part(model, root, "Hair", Vector3.new(1.4, 0.4, 1.4), CFrame.new(0, 2.35, 0.05), hair)
	end
	return head
end

-- A name tag floating above a head.
function CharacterBuilder.nameTag(head: BasePart, text: string, color: Color3?)
	local bb = Instance.new("BillboardGui")
	bb.Name = "NameTag"
	bb.Size = UDim2.fromOffset(120, 24)
	bb.StudsOffset = Vector3.new(0, 1.8, 0)
	bb.MaxDistance = 60
	bb.Adornee = head
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextScaled = true
	label.Font = Enum.Font.GothamBold
	label.TextColor3 = color or Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0.4
	label.Parent = bb
	bb.Parent = head
end

-- A speech bubble that disappears after a few seconds.
function CharacterBuilder.say(head: BasePart, text: string, seconds: number?)
	local old = head:FindFirstChild("Speech")
	if old then
		old:Destroy()
	end
	local bb = Instance.new("BillboardGui")
	bb.Name = "Speech"
	bb.Size = UDim2.fromOffset(220, 60)
	bb.StudsOffset = Vector3.new(0, 4, 0)
	bb.MaxDistance = 80
	bb.Adornee = head
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3 = Color3.new(1, 1, 1)
	label.TextColor3 = Color3.new(0.1, 0.1, 0.1)
	label.Font = Enum.Font.GothamMedium
	label.TextWrapped = true
	label.TextScaled = true
	label.Text = text
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = label
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 8)
	pad.PaddingRight = UDim.new(0, 8)
	pad.PaddingTop = UDim.new(0, 4)
	pad.PaddingBottom = UDim.new(0, 4)
	pad.Parent = label
	label.Parent = bb
	bb.Parent = head
	task.delay(seconds or 4, function()
		if bb.Parent then
			bb:Destroy()
		end
	end)
end

-- A pretend fan in the line.
function CharacterBuilder.fan(name: string, sign: string?, at: CFrame, rng: Random): Model
	local model = Instance.new("Model")
	model.Name = "Fan_" .. name
	local root = newRoot(model, at)
	local head = body(model, root, pick(SKIN_TONES, rng), pick(SHIRTS, rng), pick(PANTS, rng), pick(HAIR, rng))
	face(head)
	if rng:NextNumber() < 0.3 then
		-- a cap
		part(model, root, "Cap", Vector3.new(1.45, 0.35, 1.45), CFrame.new(0, 2.45, 0), pick(SHIRTS, rng))
		part(model, root, "Brim", Vector3.new(1.3, 0.15, 0.7), CFrame.new(0, 2.3, -0.9), pick(SHIRTS, rng))
	end
	if sign then
		local board = part(model, root, "Sign", Vector3.new(2.6, 1.4, 0.15), CFrame.new(0, 3.8, -0.3), Color3.new(1, 1, 1))
		part(model, root, "Stick", Vector3.new(0.15, 2, 0.15), CFrame.new(0, 2.6, -0.3), Color3.fromRGB(140, 100, 60))
		for _, faceId in { Enum.NormalId.Front, Enum.NormalId.Back } do
			local gui = Instance.new("SurfaceGui")
			gui.Face = faceId
			gui.Parent = board
			local t = Instance.new("TextLabel")
			t.Size = UDim2.fromScale(1, 1)
			t.BackgroundTransparency = 1
			t.TextScaled = true
			t.Font = Enum.Font.FredokaOne
			t.TextColor3 = Color3.fromRGB(220, 40, 60)
			t.Text = sign
			t.Parent = gui
		end
	end
	CharacterBuilder.nameTag(head, name)
	return model
end

-- A pigeon that cuts in line.
function CharacterBuilder.pigeon(at: CFrame): Model
	local model = Instance.new("Model")
	model.Name = "Pigeon"
	local root = newRoot(model, at)
	local grey = Color3.fromRGB(130, 135, 150)
	part(model, root, "Body", Vector3.new(1.2, 1.1, 1.8), CFrame.new(0, -2.2, 0), grey, Enum.PartType.Ball)
	local head = part(model, root, "Head", Vector3.new(0.7, 0.7, 0.7), CFrame.new(0, -1.5, -0.7), Color3.fromRGB(90, 120, 110), Enum.PartType.Ball)
	part(model, root, "Beak", Vector3.new(0.2, 0.2, 0.35), CFrame.new(0, -1.55, -1.15), Color3.fromRGB(240, 170, 60))
	part(model, root, "LegL", Vector3.new(0.12, 0.6, 0.12), CFrame.new(-0.25, -2.75, 0), Color3.fromRGB(230, 120, 120))
	part(model, root, "LegR", Vector3.new(0.12, 0.6, 0.12), CFrame.new(0.25, -2.75, 0), Color3.fromRGB(230, 120, 120))
	CharacterBuilder.nameTag(head, "Pigeon", Color3.fromRGB(200, 200, 200))
	return model
end

-- Mateo as a still statue in his space suit (his real picture is on the big frame).
function CharacterBuilder.mateo(at: CFrame): Model
	local look = Config.Look
	local model = Instance.new("Model")
	model.Name = "Mateo"
	local root = newRoot(model, at)
	-- puffy suit is a bit bigger than a normal body
	part(model, root, "Torso", Vector3.new(2.6, 2.4, 1.5), CFrame.new(0, 0, 0), look.Suit)
	part(model, root, "Pack", Vector3.new(2.2, 2.2, 0.8), CFrame.new(0, 0.1, 1.1), look.SuitTrim)
	part(model, root, "LeftLeg", Vector3.new(1.2, 2.2, 1.3), CFrame.new(-0.65, -2.2, 0), look.Suit)
	part(model, root, "RightLeg", Vector3.new(1.2, 2.2, 1.3), CFrame.new(0.65, -2.2, 0), look.Suit)
	part(model, root, "LeftBoot", Vector3.new(1.3, 0.6, 1.5), CFrame.new(-0.65, -3.1, -0.1), look.SuitTrim)
	part(model, root, "RightBoot", Vector3.new(1.3, 0.6, 1.5), CFrame.new(0.65, -3.1, -0.1), look.SuitTrim)
	part(model, root, "LeftArm", Vector3.new(1.2, 2.3, 1.3), CFrame.new(-1.9, -0.05, 0), look.Suit)
	part(model, root, "RightArm", Vector3.new(1.2, 2.3, 1.3), CFrame.new(1.9, -0.05, 0), look.Suit)
	part(model, root, "LeftGlove", Vector3.new(1.1, 0.6, 1.1), CFrame.new(-1.9, -1.4, 0), look.SuitTrim)
	part(model, root, "RightGlove", Vector3.new(1.1, 0.6, 1.1), CFrame.new(1.9, -1.4, 0), look.SuitTrim)
	part(model, root, "NeckRing", Vector3.new(0.4, 2, 2), CFrame.new(0, 1.35, 0) * CFrame.Angles(0, 0, math.rad(90)), look.SuitTrim, Enum.PartType.Cylinder)
	local head = part(model, root, "Head", Vector3.new(1.5, 1.5, 1.5), CFrame.new(0, 2.25, 0), look.MateoSkin)
	part(model, root, "Hair", Vector3.new(1.6, 0.3, 1.6), CFrame.new(0, 3.05, 0.05), look.MateoHair)
	face(head, true)
	-- name patch
	local patch = part(model, root, "Patch", Vector3.new(1.4, 0.45, 0.05), CFrame.new(-0.4, 0.6, -0.77), Color3.new(1, 1, 1))
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.Parent = patch
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.TextScaled = true
	t.Font = Enum.Font.GothamBlack
	t.TextColor3 = Color3.fromRGB(20, 40, 90)
	t.Text = "MATEO"
	t.Parent = gui
	part(model, root, "MissionBadge", Vector3.new(0.05, 0.6, 0.6), CFrame.new(0.7, 0.6, -0.77) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(40, 70, 160), Enum.PartType.Cylinder)
	CharacterBuilder.nameTag(head, "MATEO", Color3.fromRGB(255, 220, 80))
	return model
end

-- Mateo's dad, holding his ticket to Jupiter.
function CharacterBuilder.dad(at: CFrame): Model
	local look = Config.Look
	local model = Instance.new("Model")
	model.Name = "Dad"
	local root = newRoot(model, at)
	local head = body(model, root, look.DadSkin, look.DadJacket, Color3.fromRGB(40, 40, 45), look.DadHair, true)
	face(head, true)
	local ticket = part(model, root, "Ticket", Vector3.new(1.8, 0.9, 0.05), CFrame.new(1.5, 1.2, -2.05), Color3.fromRGB(250, 215, 120))
	for _, faceId in { Enum.NormalId.Front, Enum.NormalId.Back } do
		local gui = Instance.new("SurfaceGui")
		gui.Face = faceId
		gui.Parent = ticket
		local t = Instance.new("TextLabel")
		t.Size = UDim2.fromScale(1, 1)
		t.BackgroundTransparency = 1
		t.TextScaled = true
		t.Font = Enum.Font.GothamBold
		t.TextColor3 = Color3.fromRGB(60, 40, 20)
		t.Text = "DAD - JUPITER"
		t.Parent = gui
	end
	CharacterBuilder.nameTag(head, "Mateo's Dad", Color3.fromRGB(180, 210, 255))
	return model
end

return CharacterBuilder
