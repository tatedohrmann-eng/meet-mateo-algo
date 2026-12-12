--!strict
-- Starts the game.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared.Remotes)
local Text = require(Shared.Text)

local DataService = require(script.Parent.DataService)
local ShopService = require(script.Parent.ShopService)
local LineService = require(script.Parent.LineService)
local WorldBuilder = require(script.Parent.WorldBuilder)

-- Create every remote up front so clients can find them.
local DataRemote = Remotes.event("Data")
for _, name in { "Banner", "MeetStart", "JoinLine", "LeaveLine", "Bribe", "Joke", "Buy" } do
	Remotes.event(name)
end

local world = WorldBuilder.build()
DataService.start()
ShopService.start()
LineService.start(world)

-- Overhead tag: "Met Mateo x3", gold for VIPs.
local function updateTag(player: Player)
	local char = player.Character
	local head = char and char:FindFirstChild("Head")
	local data = DataService.get(player)
	if not head or not data then
		return
	end
	local vip = ShopService.owns(player, "VIP")
	local supporter = data.tipped > 0
	local tag = head:FindFirstChild("FanTag") :: BillboardGui?
	if data.meets <= 0 and not vip and not supporter then
		if tag then
			tag:Destroy()
		end
		return
	end
	if not tag then
		local bb = Instance.new("BillboardGui")
		bb.Name = "FanTag"
		bb.Size = UDim2.fromOffset(160, 26)
		bb.StudsOffset = Vector3.new(0, 2.6, 0)
		bb.MaxDistance = 70
		local label = Instance.new("TextLabel")
		label.Name = "Label"
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.TextScaled = true
		label.Font = Enum.Font.FredokaOne
		label.TextStrokeTransparency = 0.3
		label.Parent = bb
		bb.Parent = head
		tag = bb
	end
	local label = (tag :: BillboardGui):FindFirstChild("Label") :: TextLabel
	local parts = {}
	if vip then
		table.insert(parts, "VIP")
	end
	if supporter then
		table.insert(parts, "Supporter")
	end
	if data.meets > 0 then
		table.insert(parts, "Met Mateo x" .. data.meets)
	end
	label.Text = table.concat(parts, "  |  ")
	label.TextColor3 = if vip then Color3.fromRGB(255, 210, 60) else Color3.fromRGB(150, 230, 255)
end

-- Astronaut Suit pass: white suit, glass helmet and an air tank.
local function dressAstronaut(player: Player)
	local char = player.Character
	if not char or char:FindFirstChild("AstroHelmet") or not ShopService.owns(player, "AstronautSuit") then
		return
	end
	local head = char:FindFirstChild("Head") :: BasePart?
	local torso = (char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")) :: BasePart?
	if not head or not torso then
		return
	end
	for _, part in char:GetChildren() do
		if part:IsA("BasePart") and part.Name ~= "Head" and part.Name ~= "HumanoidRootPart" then
			part.Color = Color3.fromRGB(236, 236, 232)
		end
	end
	for _, item in char:GetChildren() do
		if item:IsA("Shirt") or item:IsA("Pants") or item:IsA("ShirtGraphic") then
			item:Destroy()
		end
	end
	local function attach(name: string, size: Vector3, offset: CFrame, to: BasePart, color: Color3, transparency: number, shape: Enum.PartType?)
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size
		p.Color = color
		p.Transparency = transparency
		p.Material = if transparency > 0 then Enum.Material.Glass else Enum.Material.SmoothPlastic
		if shape then
			p.Shape = shape
		end
		p.CanCollide = false
		p.Massless = true
		p.CFrame = to.CFrame * offset
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = to
		weld.Part1 = p
		weld.Parent = p
		p.Parent = char
	end
	attach("AstroHelmet", Vector3.new(2.3, 2.3, 2.3), CFrame.new(0, 0.1, 0), head, Color3.fromRGB(200, 230, 255), 0.6, Enum.PartType.Ball)
	attach("AstroTank", Vector3.new(1.6, 1.8, 0.7), CFrame.new(0, 0.1, 0.85), torso, Color3.fromRGB(150, 156, 165), 0)
end

local function sendData(player: Player)
	local data = DataService.get(player)
	if not data then
		return
	end
	local souvenirs = {}
	for _, ending in Text.Endings do
		if data.souvenirs[ending.id] then
			table.insert(souvenirs, ending.souvenir)
		end
	end
	DataRemote:FireClient(player, {
		patience = math.floor(data.patience),
		meets = data.meets,
		souvenirs = souvenirs,
		souvenirTotal = #Text.Endings,
		tipped = data.tipped,
		passes = ShopService.ownedList(player),
	})
	updateTag(player)
	dressAstronaut(player)
end

DataService.changed.Event:Connect(sendData)
ShopService.passesChanged.Event:Connect(sendData)

local function onPlayer(player: Player)
	player.CharacterAdded:Connect(function()
		task.wait(0.5)
		updateTag(player)
		dressAstronaut(player)
	end)
	DataService.load(player)
end

Players.PlayerAdded:Connect(onPlayer)
for _, p in Players:GetPlayers() do
	task.spawn(onPlayer, p)
end

-- The client asks for its data once its UI is ready.
Remotes.event("RequestData").OnServerEvent:Connect(sendData)
