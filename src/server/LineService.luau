--!strict
-- Runs the line: pretend fans, real players, moving up, meeting Mateo,
-- random line events, patience points and skipping.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local LineLayout = require(Shared.LineLayout)
local Text = require(Shared.Text)
local Remotes = require(Shared.Remotes)
local CharacterBuilder = require(Shared.CharacterBuilder)
local DataService = require(script.Parent.DataService)
local ShopService = require(script.Parent.ShopService)

type Entry = {
	kind: "fan" | "pigeon" | "player",
	model: Model?,
	player: Player?,
}

local LineService = {}

local world: any
local queue: { Entry } = {}
local rng = Random.new()
local pausedUntil = 0
local fastUntil = 0
local meetingBusy = false
local lastJoke: { [Player]: number } = {}

local MeetStart = Remotes.event("MeetStart")
local Banner = Remotes.event("Banner")

local function now(): number
	return os.clock()
end

local function indexOfPlayer(player: Player): number?
	for i, e in queue do
		if e.player == player then
			return i
		end
	end
	return nil
end

local function head(model: Model): BasePart?
	return model:FindFirstChild("Head") :: BasePart?
end

local function standCFrame(n: number, height: number): CFrame
	local pos = LineLayout.spot(n) + Vector3.new(0, height, 0)
	return CFrame.lookAt(pos, pos + LineLayout.facing(n))
end

local function characterOf(player: Player): (Model?, Humanoid?, BasePart?)
	local char = player.Character
	if not char then
		return nil, nil, nil
	end
	return char, char:FindFirstChildOfClass("Humanoid"), char:FindFirstChild("HumanoidRootPart") :: BasePart?
end

-- Walk a player towards their spot (teleport if they are far away, e.g. after respawning).
local function placePlayer(player: Player, n: number)
	local char, hum, root = characterOf(player)
	if not char or not hum or not root then
		return
	end
	local target = LineLayout.spot(n)
	local flatDist = (Vector3.new(root.Position.X, 0, root.Position.Z) - Vector3.new(target.X, 0, target.Z)).Magnitude
	if flatDist > 45 then
		char:PivotTo(standCFrame(n, 3))
	elseif flatDist > 1 then
		hum.WalkSpeed = 12
		hum:MoveTo(target)
	end
end

-- Move everyone to their current place in line.
local function reflow()
	for i, e in queue do
		if e.kind == "player" and e.player then
			e.player:SetAttribute("Place", i)
			placePlayer(e.player, i)
		elseif e.model and e.model.PrimaryPart then
			local goal = standCFrame(i, 3)
			local root = e.model.PrimaryPart :: BasePart
			if (root.Position - goal.Position).Magnitude > 0.05 then
				TweenService:Create(root, TweenInfo.new(0.9, Enum.EasingStyle.Sine), { CFrame = goal }):Play()
			end
		end
	end
end

local function fanCount(): number
	local n = 0
	for _, e in queue do
		if e.kind ~= "player" then
			n += 1
		end
	end
	return n
end

local function addFan(place: number?)
	local index = place or (#queue + 1)
	local name = Text.FanNames[rng:NextInteger(1, #Text.FanNames)]
	local signText = if rng:NextNumber() < 0.25 then Text.FanSigns[rng:NextInteger(1, #Text.FanSigns)] else nil
	local start = if place then standCFrame(index, 3) else CFrame.new(LineLayout.Entrance + Vector3.new(0, 3, 6))
	local model = CharacterBuilder.fan(name, signText, start, rng)
	model.Parent = world.folder.Fans
	table.insert(queue, index, { kind = "fan", model = model })
end

local function addPigeon()
	-- the pigeon cuts in front of a random real player if there is one, otherwise somewhere in the middle
	local index = math.max(1, math.floor(#queue / 2))
	local players = {}
	for i, e in queue do
		if e.kind == "player" and i > 1 then
			table.insert(players, i)
		end
	end
	if #players > 0 then
		index = players[rng:NextInteger(1, #players)]
	end
	local model = CharacterBuilder.pigeon(standCFrame(index, 3))
	model.Parent = world.folder.Fans
	table.insert(queue, index, { kind = "pigeon", model = model })
	local h = head(model)
	if h then
		CharacterBuilder.say(h, "coo.", 4)
	end
end

local function setInLine(player: Player, inLine: boolean)
	player:SetAttribute("InLine", inLine)
	if not inLine then
		player:SetAttribute("Place", nil)
		local _, hum = characterOf(player)
		if hum then
			hum.WalkSpeed = 16
		end
	end
end

function LineService.join(player: Player): boolean
	if indexOfPlayer(player) or player:GetAttribute("Meeting") then
		return false
	end
	local index = #queue + 1
	if ShopService.owns(player, "VIP") then
		index = math.max(1, index - Config.VipSkip)
	end
	table.insert(queue, index, { kind = "player", player = player })
	setInLine(player, true)
	reflow()
	return true
end

function LineService.leave(player: Player)
	local i = indexOfPlayer(player)
	if i then
		table.remove(queue, i)
		setInLine(player, false)
		reflow()
		local char = player.Character
		if char then
			char:PivotTo(CFrame.new(LineLayout.LobbySpawn + Vector3.new(0, 4, 0)))
		end
	end
end

-- Move a player forward by `by` places (math.huge = to the front).
function LineService.skip(player: Player, by: number): boolean
	local i = indexOfPlayer(player)
	if not i then
		LineService.join(player)
		i = indexOfPlayer(player)
	end
	if not i then
		return false
	end
	local entry = table.remove(queue, i) :: Entry
	local target = math.max(1, i - by)
	table.insert(queue, target, entry)
	reflow()
	return true
end

local function grantProduct(player: Player, key: string): boolean
	local info = Config.Products[key]
	if not info then
		return false
	end
	if info.kind == "skip" then
		LineService.skip(player, info.amount)
		if info.amount == math.huge then
			Banner:FireAllClients(player.DisplayName .. " skipped to the FRONT of the line!")
		else
			Banner:FireAllClients(player.DisplayName .. " skipped " .. info.amount .. " spots!")
		end
		return true
	elseif info.kind == "tip" then
		local data = DataService.get(player)
		if data then
			data.tipped += info.amount
			DataService.touch(player)
		end
		Banner:FireAllClients(player.DisplayName .. " tipped Mateo " .. info.amount .. " Robux! Mateo: *sniff* THANK YOU!")
		local mh = head(world.mateo)
		if mh then
			CharacterBuilder.say(mh, "Thank you " .. player.DisplayName .. "!! *happy sobbing*", 4)
		end
		return true
	end
	return false
end

local function bribe(player: Player)
	local data = DataService.get(player)
	local i = indexOfPlayer(player)
	if not data or not i or i <= 1 or data.patience < Config.BribeCost then
		return
	end
	data.patience -= Config.BribeCost
	DataService.touch(player)
	local ahead = queue[i - 1]
	queue[i - 1], queue[i] = queue[i], queue[i - 1]
	if ahead.model then
		local h = head(ahead.model)
		if h then
			CharacterBuilder.say(h, "Fine, go ahead. Thanks for the patience points!", 3)
		end
	end
	reflow()
end

local function pickEnding(): any
	local total = 0
	for _, e in Text.Endings do
		total += e.weight
	end
	local roll = rng:NextNumber() * total
	for _, e in Text.Endings do
		roll -= e.weight
		if roll <= 0 then
			return e
		end
	end
	return Text.Endings[1]
end

local function launchRocket()
	local rocket: Model = world.rocket
	local engine = rocket:FindFirstChild("Engine")
	local fire = engine and engine:FindFirstChildOfClass("Fire")
	local smoke = engine and engine:FindFirstChildOfClass("Smoke")
	if fire then
		fire.Enabled = true
	end
	if smoke then
		smoke.Enabled = true
	end
	local start = rocket:GetPivot()
	local t0 = now()
	local conn
	conn = RunService.Heartbeat:Connect(function()
		local t = now() - t0
		local rise = 0.5 * 9 * t * t -- speeds up as it goes
		rocket:PivotTo(start + Vector3.new(0, rise, 0))
		if t > 9 then
			conn:Disconnect()
			if fire then
				fire.Enabled = false
			end
			if smoke then
				smoke.Enabled = false
			end
			-- a new rocket rolls in after a while
			task.delay(12, function()
				rocket:PivotTo(start)
			end)
		end
	end)
end

local function meetPlayer(player: Player)
	meetingBusy = true
	setInLine(player, false)
	player:SetAttribute("Meeting", true)
	local char = player.Character
	if char then
		local pos = LineLayout.MeetSpot + Vector3.new(0, 3, 0)
		char:PivotTo(CFrame.lookAt(pos, Vector3.new(0, pos.Y, LineLayout.MateoSpot.Z)))
	end
	local ending = pickEnding()
	MeetStart:FireClient(player, ending.id)
	Banner:FireAllClients(player.DisplayName .. " is meeting Mateo!")
	local duration = Config.MeetSeconds + (if ending.launch then 7 else 0)
	if ending.launch then
		task.delay(Config.MeetSeconds - 1, function()
			Banner:FireAllClients("LIFTOFF! " .. player.DisplayName .. " sent Mateo to Jupiter!")
			launchRocket()
		end)
	end
	task.wait(duration)

	local data = DataService.get(player)
	if data then
		data.meets += 1
		data.patience += Config.MeetBonus
		data.souvenirs[ending.id] = true
		DataService.touch(player)
	end
	player:SetAttribute("Meeting", nil)
	if player.Parent and player.Character then
		local pos = LineLayout.ExitSpot + Vector3.new(rng:NextNumber(-4, 4), 3, rng:NextNumber(-2, 2))
		player.Character:PivotTo(CFrame.lookAt(pos, pos + Vector3.new(0, 0, 1)))
	end
	meetingBusy = false
end

local function meetFan(entry: Entry)
	local model = entry.model
	if not model or not model.PrimaryPart then
		return
	end
	local root = model.PrimaryPart :: BasePart
	local meet = LineLayout.MeetSpot + Vector3.new(0, 3, 0)
	TweenService:Create(root, TweenInfo.new(0.8), { CFrame = CFrame.lookAt(meet, Vector3.new(0, meet.Y, LineLayout.MateoSpot.Z)) }):Play()
	task.delay(0.9, function()
		local mateoHead = head(world.mateo)
		if mateoHead and rng:NextNumber() < 0.5 then
			CharacterBuilder.say(mateoHead, Text.FanMeetLines[rng:NextInteger(1, #Text.FanMeetLines)], 2)
		end
	end)
	task.delay(Config.FanMeetSeconds, function()
		local away = LineLayout.ExitSpot + Vector3.new(0, 3, 0)
		local tween = TweenService:Create(root, TweenInfo.new(2.5, Enum.EasingStyle.Linear), { CFrame = CFrame.lookAt(away, away + Vector3.new(1, 0, 0)) })
		tween:Play()
		tween.Completed:Wait()
		model:Destroy()
	end)
end

local function serveFront()
	local front = queue[1]
	if not front then
		return
	end
	table.remove(queue, 1)
	if front.kind == "player" and front.player then
		reflow()
		meetPlayer(front.player)
	else
		meetFan(front)
		reflow()
	end
end

local function runEvent()
	local ev = Text.Events[rng:NextInteger(1, #Text.Events)]
	if ev.kind == "pause" then
		pausedUntil = now() + (ev.seconds or 6)
	elseif ev.kind == "fast" then
		fastUntil = now() + (ev.seconds or 12)
	elseif ev.kind == "snack" then
		for _, e in queue do
			if e.player then
				local data = DataService.get(e.player)
				if data then
					data.patience += ev.amount or 10
					DataService.touch(e.player)
				end
			end
		end
	elseif ev.kind == "pigeon" then
		addPigeon()
		reflow()
	end
	Banner:FireAllClients(ev.text)
end

local function onCharacter(player: Player, char: Model)
	-- respawned while in line: put them back in their spot
	task.wait(0.2)
	local i = indexOfPlayer(player)
	if i then
		char:PivotTo(standCFrame(i, 3))
	end
end

function LineService.start(builtWorld: any)
	world = builtWorld
	ShopService.grantProduct = grantProduct

	for _ = 1, Config.FanTarget do
		addFan(#queue + 1)
	end
	reflow()

	Remotes.event("JoinLine").OnServerEvent:Connect(function(player)
		LineService.join(player)
	end)
	Remotes.event("LeaveLine").OnServerEvent:Connect(function(player)
		LineService.leave(player)
	end)
	Remotes.event("Bribe").OnServerEvent:Connect(bribe)
	Remotes.event("Joke").OnServerEvent:Connect(function(player)
		if now() - (lastJoke[player] or 0) < 4 then
			return
		end
		lastJoke[player] = now()
		local char = player.Character
		local h = char and char:FindFirstChild("Head") :: BasePart?
		local joke = Text.Jokes[rng:NextInteger(1, #Text.Jokes)]
		if h then
			CharacterBuilder.say(h, joke, 5)
		end
		if ShopService.owns(player, "Megaphone") then
			Banner:FireAllClients("[MEGAPHONE] " .. player.DisplayName .. ": " .. joke)
		end
	end)

	local prompt = world.entrance:FindFirstChild("JoinPrompt") :: ProximityPrompt?
	if prompt then
		prompt.Triggered:Connect(function(player)
			LineService.join(player)
		end)
	end
	world.entrance.Touched:Connect(function(hit)
		local player = Players:GetPlayerFromCharacter(hit.Parent)
		if player then
			LineService.join(player)
		end
	end)

	Players.PlayerAdded:Connect(function(player)
		player.CharacterAdded:Connect(function(char)
			onCharacter(player, char)
		end)
	end)
	Players.PlayerRemoving:Connect(function(player)
		local i = indexOfPlayer(player)
		if i then
			table.remove(queue, i)
			reflow()
		end
		lastJoke[player] = nil
	end)

	-- the front of the line meets Mateo every few seconds
	task.spawn(function()
		while true do
			local wait = Config.ServeSeconds / (if now() < fastUntil then 2 else 1)
			task.wait(wait)
			if not meetingBusy and now() >= pausedUntil then
				serveFront()
			end
		end
	end)

	-- new fans keep arriving at the back
	task.spawn(function()
		while true do
			task.wait(Config.FanJoinSeconds)
			if fanCount() < Config.FanTarget then
				addFan()
				reflow()
			end
		end
	end)

	-- patience points, and keep players walking to their spot
	task.spawn(function()
		while true do
			task.wait(1)
			for i, e in queue do
				local player = e.player
				if player then
					local data = DataService.get(player)
					if data then
						local gain = Config.PatiencePerSecond * (if ShopService.owns(player, "DoublePatience") then 2 else 1)
						data.patience += gain
						DataService.touch(player)
					end
					placePlayer(player, i)
				end
			end
		end
	end)

	-- random line events
	task.spawn(function()
		while true do
			task.wait(rng:NextNumber(Config.EventEverySeconds[1], Config.EventEverySeconds[2]))
			runEvent()
		end
	end)

	-- fans chatter, Mateo shouts, the big screen shows facts
	task.spawn(function()
		local factIndex = 0
		local tick = 0
		while true do
			task.wait(2.5)
			tick += 1
			local fan = queue[rng:NextInteger(1, math.max(1, #queue))]
			if fan and fan.kind == "fan" and fan.model then
				local h = head(fan.model)
				if h then
					CharacterBuilder.say(h, Text.FanChatter[rng:NextInteger(1, #Text.FanChatter)], 3)
				end
			end
			if tick % 4 == 0 then
				factIndex = factIndex % #Text.Facts + 1
				world.factsLabel.Text = Text.Facts[factIndex]
			end
			if tick % 7 == 0 and not meetingBusy then
				local mh = head(world.mateo)
				if mh then
					CharacterBuilder.say(mh, Text.MateoShouts[rng:NextInteger(1, #Text.MateoShouts)], 3)
				end
			end
		end
	end)
end

-- For the client: how many people are ahead, and the estimated wait.
function LineService.serveSeconds(): number
	return Config.ServeSeconds
end

return LineService
