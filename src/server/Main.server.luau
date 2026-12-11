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
	local tag = head:FindFirstChild("FanTag") :: BillboardGui?
	if data.meets <= 0 and not vip then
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
	if data.meets > 0 then
		table.insert(parts, "Met Mateo x" .. data.meets)
	end
	label.Text = table.concat(parts, "  |  ")
	label.TextColor3 = if vip then Color3.fromRGB(255, 210, 60) else Color3.fromRGB(150, 230, 255)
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
		passes = ShopService.ownedList(player),
	})
	updateTag(player)
end

DataService.changed.Event:Connect(sendData)
ShopService.passesChanged.Event:Connect(sendData)

local function onPlayer(player: Player)
	player.CharacterAdded:Connect(function()
		task.wait(0.5)
		updateTag(player)
	end)
	DataService.load(player)
end

Players.PlayerAdded:Connect(onPlayer)
for _, p in Players:GetPlayers() do
	task.spawn(onPlayer, p)
end

-- The client asks for its data once its UI is ready.
Remotes.event("RequestData").OnServerEvent:Connect(sendData)
