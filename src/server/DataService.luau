--!strict
-- Loads and saves each player's patience points, meets and souvenirs.
-- To test saving in Studio: Game Settings > Security > "Enable Studio Access to API Services".

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared").Config)

export type PlayerData = {
	patience: number,
	meets: number,
	souvenirs: { [string]: boolean },
	testPasses: { [string]: boolean }, -- passes "bought" for free while testing in Studio
	tipped: number, -- Robux tipped to Mateo
}

local DataService = {}
DataService.changed = Instance.new("BindableEvent") -- fires (player) when data changes

local store: DataStore? = nil
pcall(function()
	store = DataStoreService:GetDataStore(Config.DataStoreName)
end)

local profiles: { [Player]: PlayerData } = {}
local canSave: { [Player]: boolean } = {}

local function key(player: Player): string
	return "player_" .. player.UserId
end

local function fresh(): PlayerData
	return { patience = 0, meets = 0, souvenirs = {}, testPasses = {}, tipped = 0 }
end

function DataService.get(player: Player): PlayerData?
	return profiles[player]
end

function DataService.load(player: Player)
	local data = fresh()
	local ok = store == nil
	if store then
		local success, result = pcall(function()
			return (store :: DataStore):GetAsync(key(player))
		end)
		ok = success
		if success and type(result) == "table" then
			data.patience = tonumber(result.patience) or 0
			data.meets = tonumber(result.meets) or 0
			data.tipped = tonumber(result.tipped) or 0
			if type(result.souvenirs) == "table" then
				data.souvenirs = result.souvenirs
			end
		elseif not success then
			warn("[Data] Could not load", player.Name, result)
		end
	end
	profiles[player] = data
	canSave[player] = ok and store ~= nil

	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	local patience = Instance.new("IntValue")
	patience.Name = "Patience"
	patience.Value = data.patience
	patience.Parent = stats
	local meets = Instance.new("IntValue")
	meets.Name = "Meets"
	meets.Value = data.meets
	meets.Parent = stats
	stats.Parent = player
	DataService.changed:Fire(player)
end

-- Call after changing a player's data, to update leaderstats and the client.
function DataService.touch(player: Player)
	local data = profiles[player]
	local stats = player:FindFirstChild("leaderstats")
	if data and stats then
		(stats :: any).Patience.Value = math.floor(data.patience);
		(stats :: any).Meets.Value = data.meets
	end
	DataService.changed:Fire(player)
end

function DataService.save(player: Player)
	local data = profiles[player]
	if not data or not canSave[player] or not store then
		return
	end
	local payload = { patience = math.floor(data.patience), meets = data.meets, souvenirs = data.souvenirs, tipped = data.tipped }
	local ok, err = pcall(function()
		(store :: DataStore):SetAsync(key(player), payload)
	end)
	if not ok then
		warn("[Data] Could not save", player.Name, err)
	end
end

function DataService.start()
	Players.PlayerRemoving:Connect(function(player)
		DataService.save(player)
		profiles[player] = nil
		canSave[player] = nil
	end)
	game:BindToClose(function()
		for _, player in Players:GetPlayers() do
			task.spawn(DataService.save, player)
		end
		task.wait(2)
	end)
	task.spawn(function()
		while true do
			task.wait(120)
			for _, player in Players:GetPlayers() do
				task.spawn(DataService.save, player)
			end
		end
	end)
end

return DataService
