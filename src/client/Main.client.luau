--!strict
-- The player's screen: place in line, buttons, event banners and the meeting with Mateo.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Text = require(Shared.Text)
local LineLayout = require(Shared.LineLayout)
local Remotes = require(Shared.Remotes)
local PixelPicture = require(Shared.PixelPicture)

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

-- UI helpers ----------------------------------------------------------------

local gui = Instance.new("ScreenGui")
gui.Name = "MateoHud"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = player:WaitForChild("PlayerGui")

local function corner(parent: Instance, r: number?)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 12)
	c.Parent = parent
end

local function label(parent: Instance, text: string, size: UDim2, pos: UDim2, color: Color3?): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Size = size
	l.Position = pos
	l.Text = text
	l.TextScaled = true
	l.Font = Enum.Font.FredokaOne
	l.TextColor3 = color or Color3.new(1, 1, 1)
	l.Parent = parent
	return l
end

local function button(parent: Instance, text: string, color: Color3, onClick: () -> ()): TextButton
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0, 150, 1, 0)
	b.BackgroundColor3 = color
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.FredokaOne
	b.TextScaled = true
	b.Text = text
	b.AutoButtonColor = true
	corner(b, 10)
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 6)
	pad.PaddingRight = UDim.new(0, 6)
	pad.PaddingTop = UDim.new(0, 4)
	pad.PaddingBottom = UDim.new(0, 4)
	pad.Parent = b
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 2
	stroke.Color = Color3.new(0, 0, 0)
	stroke.Transparency = 0.6
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = b
	b.Activated:Connect(onClick)
	b.Parent = parent
	return b
end

-- Top panel: place in line and stats ------------------------------------------

local top = Instance.new("Frame")
top.Size = UDim2.new(0, 420, 0, 96)
top.Position = UDim2.new(0.5, -210, 0, 46)
top.BackgroundColor3 = Color3.fromRGB(20, 30, 70)
top.BackgroundTransparency = 0.15
top.Parent = gui
corner(top, 14)
local placeLabel = label(top, "", UDim2.new(1, -20, 0, 44), UDim2.fromOffset(10, 6), Color3.fromRGB(255, 220, 80))
local subLabel = label(top, "", UDim2.new(1, -20, 0, 22), UDim2.fromOffset(10, 50))
local statsLabel = label(top, "", UDim2.new(1, -20, 0, 18), UDim2.fromOffset(10, 74), Color3.fromRGB(170, 210, 255))

-- Event banner ----------------------------------------------------------------

local banner = Instance.new("TextLabel")
banner.Size = UDim2.new(0.7, 0, 0, 44)
banner.Position = UDim2.new(0.15, 0, 0, 150)
banner.BackgroundColor3 = Color3.fromRGB(200, 40, 60)
banner.TextColor3 = Color3.new(1, 1, 1)
banner.Font = Enum.Font.FredokaOne
banner.TextScaled = true
banner.Visible = false
banner.Parent = gui
corner(banner, 10)
local bannerToken = 0

local function showBanner(text: string)
	bannerToken += 1
	local my = bannerToken
	banner.Text = text
	banner.Visible = true
	banner.BackgroundTransparency = 0
	banner.TextTransparency = 0
	task.delay(5, function()
		if my == bannerToken then
			banner.Visible = false
		end
	end)
end
Remotes.event("Banner").OnClientEvent:Connect(showBanner)

-- Bottom buttons ----------------------------------------------------------------

local bar = Instance.new("Frame")
bar.Size = UDim2.new(1, -20, 0, 50)
bar.Position = UDim2.new(0, 10, 1, -62)
bar.BackgroundTransparency = 1
bar.Parent = gui
local layout = Instance.new("UIListLayout")
layout.FillDirection = Enum.FillDirection.Horizontal
layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
layout.Padding = UDim.new(0, 8)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = bar

local danceButton = button(bar, "Dance", Color3.fromRGB(70, 130, 230), function()
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not char or not hum then
		return
	end
	local ok, played = pcall(function()
		return hum:PlayEmote("dance")
	end)
	if ok and played then
		return
	end
	-- no dance emote equipped: use the dance from Roblox's default animation script
	local animate = char:FindFirstChild("Animate")
	local danceFolder = animate and animate:FindFirstChild("dance")
	local anim = danceFolder and danceFolder:FindFirstChildOfClass("Animation")
	local animator = hum:FindFirstChildOfClass("Animator")
	if anim and animator then
		animator:LoadAnimation(anim):Play()
	end
end)
danceButton.LayoutOrder = 1
local jokeButton = button(bar, "Tell a Joke", Color3.fromRGB(230, 90, 150), function()
	Remotes.event("Joke"):FireServer()
end)
jokeButton.LayoutOrder = 2
local bribeButton = button(bar, "Bribe (" .. Config.BribeCost .. " patience)", Color3.fromRGB(60, 150, 140), function()
	Remotes.event("Bribe"):FireServer()
end)
bribeButton.LayoutOrder = 3
local joinButton = button(bar, "Join the Line", Color3.fromRGB(230, 170, 30), function()
	Remotes.event("JoinLine"):FireServer()
end)
joinButton.LayoutOrder = 4
local leaveButton = button(bar, "Leave Line", Color3.fromRGB(150, 60, 60), function()
	Remotes.event("LeaveLine"):FireServer()
end)
leaveButton.LayoutOrder = 5

-- State -----------------------------------------------------------------------

local myData: any = { patience = 0, meets = 0, souvenirs = {}, souvenirTotal = #Text.Endings, passes = {} }

local function formatTime(seconds: number): string
	seconds = math.max(0, math.floor(seconds))
	return string.format("%d:%02d", seconds // 60, seconds % 60)
end

-- A Robux item shows only once its ID is set in Config (or for free testing in Studio).
local function onSale(key: string): boolean
	local info = Config.Products[key] or Config.GamePasses[key]
	return info.id ~= 0 or (Config.StudioFreePurchases and RunService:IsStudio())
end


local function buy(key: string)
	Remotes.event("Buy"):FireServer(key)
end

local GOLD = Color3.fromRGB(255, 196, 40)
local GREEN = Color3.fromRGB(40, 170, 90)

-- Big STORE button on the left side
local storeButton = button(gui, "STORE", GOLD, function() end)
storeButton.Size = UDim2.fromOffset(150, 70)
storeButton.Position = UDim2.new(0, 14, 0.5, -35)
storeButton.TextColor3 = Color3.fromRGB(60, 30, 0)
task.spawn(function()
	while true do
		TweenService:Create(storeButton, TweenInfo.new(0.6), { Size = UDim2.fromOffset(162, 76) }):Play()
		task.wait(0.6)
		TweenService:Create(storeButton, TweenInfo.new(0.6), { Size = UDim2.fromOffset(150, 70) }):Play()
		task.wait(0.6)
	end
end)

-- Quick skip buttons, shown while you're in line
local quick = Instance.new("Frame")
quick.Size = UDim2.new(0, 520, 0, 52)
quick.Position = UDim2.new(0.5, -260, 1, -124)
quick.BackgroundTransparency = 1
quick.Parent = gui
local quickLayout = Instance.new("UIListLayout")
quickLayout.FillDirection = Enum.FillDirection.Horizontal
quickLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
quickLayout.Padding = UDim.new(0, 8)
quickLayout.Parent = quick
local quickKeys = { "Skip5", "Skip10", "Skip25", "SkipToFront" }
local quickButtons: { [string]: TextButton } = {}
for i, key in quickKeys do
	local info = Config.Products[key]
	local b = button(quick, info.name .. "\nR$ " .. info.priceHint, if key == "SkipToFront" then Color3.fromRGB(230, 120, 30) else GREEN, function()
		buy(key)
	end)
	b.Size = UDim2.new(0, 122, 1, 0)
	b.LayoutOrder = i
	quickButtons[key] = b
end

-- The store window
local storePanel = Instance.new("Frame")
storePanel.Size = UDim2.fromOffset(640, 440)
storePanel.Position = UDim2.new(0.5, -320, 0.5, -220)
storePanel.BackgroundColor3 = Color3.fromRGB(18, 22, 50)
storePanel.Visible = false
storePanel.ZIndex = 20
storePanel.Parent = gui
corner(storePanel, 18)
local storeStroke = Instance.new("UIStroke")
storeStroke.Color = GOLD
storeStroke.Thickness = 3
storeStroke.Parent = storePanel
local title = label(storePanel, "MATEO STORE", UDim2.new(1, -120, 0, 44), UDim2.fromOffset(20, 10), GOLD)
title.TextXAlignment = Enum.TextXAlignment.Left
title.ZIndex = 21
local close = button(storePanel, "X", Color3.fromRGB(200, 50, 60), function()
	storePanel.Visible = false
end)
close.Size = UDim2.fromOffset(44, 44)
close.Position = UDim2.new(1, -56, 0, 10)
close.ZIndex = 21

local tabs = Instance.new("Frame")
tabs.Size = UDim2.new(1, -40, 0, 40)
tabs.Position = UDim2.fromOffset(20, 62)
tabs.BackgroundTransparency = 1
tabs.ZIndex = 21
tabs.Parent = storePanel
local tabLayout = Instance.new("UIListLayout")
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.Padding = UDim.new(0, 8)
tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
tabLayout.Parent = tabs

local list = Instance.new("ScrollingFrame")
list.Size = UDim2.new(1, -40, 1, -122)
list.Position = UDim2.fromOffset(20, 112)
list.BackgroundTransparency = 1
list.ScrollBarThickness = 8
list.AutomaticCanvasSize = Enum.AutomaticSize.Y
list.CanvasSize = UDim2.new()
list.ZIndex = 21
list.Parent = storePanel
local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 8)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Parent = list

local currentTab = "skip"

local function itemsFor(tab: string): { { key: string, info: any, pass: boolean } }
	local out = {}
	if tab == "pass" then
		for key, info in Config.GamePasses do
			table.insert(out, { key = key, info = info, pass = true })
		end
	else
		for key, info in Config.Products do
			if info.kind == tab then
				table.insert(out, { key = key, info = info, pass = false })
			end
		end
	end
	table.sort(out, function(a, b)
		return a.info.order < b.info.order
	end)
	return out
end

local function drawList()
	for _, child in list:GetChildren() do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end
	for i, item in itemsFor(currentTab) do
		local card = Instance.new("Frame")
		card.Size = UDim2.new(1, -12, 0, 74)
		card.BackgroundColor3 = Color3.fromRGB(35, 42, 85)
		card.LayoutOrder = i
		card.ZIndex = 22
		card.Parent = list
		corner(card, 12)
		local name = label(card, item.info.name, UDim2.new(1, -190, 0, 32), UDim2.fromOffset(14, 6), Color3.new(1, 1, 1))
		name.TextXAlignment = Enum.TextXAlignment.Left
		name.ZIndex = 23
		local about = label(card, item.info.about, UDim2.new(1, -190, 0, 26), UDim2.fromOffset(14, 40), Color3.fromRGB(180, 200, 255))
		about.TextXAlignment = Enum.TextXAlignment.Left
		about.Font = Enum.Font.GothamMedium
		about.ZIndex = 23
		local owned = item.pass and myData.passes[item.key]
		local available = onSale(item.key)
		local text = if owned then "OWNED" elseif available then "R$ " .. item.info.priceHint else "Soon"
		local b = button(card, text, if owned or not available then Color3.fromRGB(90, 90, 110) else GREEN, function()
			if not owned and available then
				buy(item.key)
			end
		end)
		b.Size = UDim2.fromOffset(150, 54)
		b.Position = UDim2.new(1, -164, 0, 10)
		b.ZIndex = 23
	end
end

local tabDefs = { { "skip", "Skip the Line" }, { "pass", "Passes" }, { "tip", "Tip Mateo" } }
local tabButtons = {}
for i, def in tabDefs do
	local b = button(tabs, def[2], Color3.fromRGB(60, 70, 130), function()
		currentTab = def[1]
		for id, tb in tabButtons do
			tb.BackgroundColor3 = if id == currentTab then GOLD else Color3.fromRGB(60, 70, 130)
		end
		drawList()
	end)
	b.Size = UDim2.new(0, 190, 1, 0)
	b.LayoutOrder = i
	b.ZIndex = 22
	tabButtons[def[1]] = b
end
tabButtons.skip.BackgroundColor3 = GOLD

local function openStore(tab: string?)
	if tab then
		currentTab = tab
		for id, tb in tabButtons do
			tb.BackgroundColor3 = if id == currentTab then GOLD else Color3.fromRGB(60, 70, 130)
		end
	end
	drawList()
	storePanel.Visible = true
end
storeButton.Activated:Connect(function()
	if storePanel.Visible then
		storePanel.Visible = false
	else
		openStore()
	end
end)

local function anyOnSale(): boolean
	for key in Config.Products do
		if onSale(key) then
			return true
		end
	end
	for key in Config.GamePasses do
		if onSale(key) then
			return true
		end
	end
	return false
end

local function refreshStore(inLine: boolean, meeting: boolean)
	storeButton.Visible = anyOnSale() and not meeting
	quick.Visible = inLine and not meeting
	for key, b in quickButtons do
		b.Visible = onSale(key)
	end
	if storePanel.Visible then
		drawList()
	end
	if meeting then
		storePanel.Visible = false
	end
end

-- When you join the line, offer a skip (once per time in line)
local offerShown = false
player:GetAttributeChangedSignal("InLine"):Connect(function()
	if player:GetAttribute("InLine") then
		if not offerShown and anyOnSale() then
			offerShown = true
			task.delay(1.5, function()
				if player:GetAttribute("InLine") then
					local place = player:GetAttribute("Place") or 0
					showBanner("You're #" .. tostring(place) .. " in line. Short on time? Open the STORE to skip ahead!")
				end
			end)
		end
	else
		offerShown = false
	end
end)

local function refresh()
	local inLine = player:GetAttribute("InLine") == true
	local meeting = player:GetAttribute("Meeting") == true
	local place = player:GetAttribute("Place") :: number?
	if meeting then
		placeLabel.Text = "Meeting Mateo!"
		subLabel.Text = "Say something nice!"
	elseif inLine and place then
		placeLabel.Text = "You are #" .. place .. " in line"
		subLabel.Text = "About " .. formatTime((place - 1) * Config.ServeSeconds + Config.ServeSeconds) .. " until you meet Mateo"
	else
		placeLabel.Text = "Meet Mateo before he leaves for Jupiter!"
		subLabel.Text = "Walk to the yellow LINE STARTS HERE pad"
	end
	statsLabel.Text = string.format("Patience: %d   |   Met Mateo: %d   |   Souvenirs: %d/%d",
		myData.patience, myData.meets, #myData.souvenirs, myData.souvenirTotal)

	joinButton.Visible = not inLine and not meeting
	leaveButton.Visible = inLine
	bribeButton.Visible = inLine
	refreshStore(inLine, meeting)
	bar.Visible = not meeting
end

Remotes.event("Data").OnClientEvent:Connect(function(data)
	myData = data
	refresh()
end)
player:GetAttributeChangedSignal("InLine"):Connect(refresh)
player:GetAttributeChangedSignal("Place"):Connect(refresh)
player:GetAttributeChangedSignal("Meeting"):Connect(refresh)

-- While in line (or meeting Mateo) the game walks you, so turn off the movement keys.
local controls: any = nil
task.spawn(function()
	local ok, module = pcall(function()
		return require((player:WaitForChild("PlayerScripts") :: any):WaitForChild("PlayerModule"))
	end)
	if ok and module then
		controls = module:GetControls()
	end
end)
local function updateControls()
	if not controls then
		return
	end
	if player:GetAttribute("InLine") or player:GetAttribute("Meeting") then
		controls:Disable()
	else
		controls:Enable()
	end
end
player:GetAttributeChangedSignal("InLine"):Connect(updateControls)
player:GetAttributeChangedSignal("Meeting"):Connect(updateControls)
task.spawn(function()
	while true do
		task.wait(1)
		updateControls()
	end
end)

-- The meeting with Mateo ----------------------------------------------------------

local overlay = Instance.new("Frame")
overlay.Size = UDim2.fromScale(1, 1)
overlay.BackgroundColor3 = Color3.new(0, 0, 0)
overlay.BackgroundTransparency = 1
overlay.Visible = false
overlay.ZIndex = 10
overlay.Parent = gui

local frame = Instance.new("Frame")
frame.Size = UDim2.fromScale(0.42, 0.55)
frame.Position = UDim2.fromScale(0.29, 0.06)
frame.BackgroundColor3 = Color3.fromRGB(220, 175, 60)
frame.ZIndex = 11
frame.Parent = overlay
local aspect = Instance.new("UIAspectRatioConstraint")
aspect.AspectRatio = 1
aspect.Parent = frame
local picture = Instance.new("Frame")
picture.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
picture.BorderSizePixel = 0
picture.Size = UDim2.new(1, -16, 1, -16)
picture.Position = UDim2.fromOffset(8, 8)
picture.ZIndex = 12
picture.ClipsDescendants = true
picture.Parent = frame
PixelPicture.draw(picture, 12)

-- Mateo's picture on the big gold frame on the stage
task.spawn(function()
	local site = workspace:WaitForChild("LaunchSite")
	local canvas = site:WaitForChild("Picture")
	local surface = canvas:WaitForChild("PictureGui")
	PixelPicture.draw(surface, 1)
end)

local dialog = Instance.new("Frame")
dialog.Size = UDim2.new(0.7, 0, 0, 120)
dialog.Position = UDim2.new(0.15, 0, 1, -150)
dialog.BackgroundColor3 = Color3.fromRGB(250, 250, 245)
dialog.ZIndex = 11
dialog.Parent = overlay
corner(dialog, 16)
local speaker = label(dialog, "", UDim2.new(1, -30, 0, 34), UDim2.fromOffset(15, 8), Color3.fromRGB(200, 40, 60))
speaker.TextXAlignment = Enum.TextXAlignment.Left
speaker.ZIndex = 12
local line = label(dialog, "", UDim2.new(1, -30, 0, 66), UDim2.fromOffset(15, 44), Color3.fromRGB(30, 30, 40))
line.TextXAlignment = Enum.TextXAlignment.Left
line.TextYAlignment = Enum.TextYAlignment.Top
line.TextWrapped = true
line.Font = Enum.Font.GothamMedium
line.ZIndex = 12

local souvenirCard = label(overlay, "", UDim2.new(0.6, 0, 0, 60), UDim2.new(0.2, 0, 0.62, 0), Color3.fromRGB(255, 220, 80))
souvenirCard.TextStrokeTransparency = 0
souvenirCard.ZIndex = 12

local function findEnding(id: string): any
	for _, e in Text.Endings do
		if e.id == id then
			return e
		end
	end
	return Text.Endings[1]
end

local function typeLine(who: string, text: string, seconds: number)
	speaker.Text = if who == "You" then player.DisplayName elseif who == "Dad" then "Mateo's Dad" else "Mateo"
	line.Text = ""
	local shown = 0
	local stepTime = math.min(0.03, (seconds * 0.6) / math.max(1, #text))
	while shown < #text do
		shown += 1
		line.Text = string.sub(text, 1, shown)
		task.wait(stepTime)
	end
	task.wait(math.max(0.3, seconds - stepTime * #text))
end

Remotes.event("MeetStart").OnClientEvent:Connect(function(endingId: string)
	local ending = findEnding(endingId)
	-- camera looks at the stage
	camera.CameraType = Enum.CameraType.Scriptable
	local eye = LineLayout.MeetSpot + Vector3.new(6, 7, 12)
	local focus = LineLayout.MateoSpot + Vector3.new(3, 5, 0)
	camera.CFrame = CFrame.lookAt(eye, focus)
	TweenService:Create(camera, TweenInfo.new(Config.MeetSeconds, Enum.EasingStyle.Sine), {
		CFrame = CFrame.lookAt(eye + Vector3.new(-6, -1, -4), focus),
	}):Play()

	overlay.Visible = true
	frame.Visible = true
	dialog.Visible = true
	souvenirCard.Text = ""
	overlay.BackgroundTransparency = 1
	TweenService:Create(overlay, TweenInfo.new(0.5), { BackgroundTransparency = 0.45 }):Play()

	local talkTime = Config.MeetSeconds - 2.5
	local per = talkTime / #ending.lines
	for _, l in ending.lines do
		typeLine(l.who, l.text, per)
	end

	souvenirCard.Text = "Souvenir: " .. ending.souvenir .. "!"
	task.wait(2)

	if ending.launch then
		frame.Visible = false
		dialog.Visible = false
		souvenirCard.Text = ""
		overlay.BackgroundTransparency = 1
		local pad = LineLayout.RocketBase
		local camPos = Vector3.new(60, 20, -40)
		camera.CFrame = CFrame.lookAt(camPos, pad + Vector3.new(0, 40, 0))
		local rocket = workspace:FindFirstChild("LaunchSite") and (workspace :: any).LaunchSite:FindFirstChild("Rocket")
		local t0 = os.clock()
		while os.clock() - t0 < 7.5 do
			if rocket then
				camera.CFrame = CFrame.lookAt(camPos, rocket:GetPivot().Position)
			end
			task.wait()
		end
	end

	overlay.Visible = false
	camera.CameraType = Enum.CameraType.Custom
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then
		camera.CameraSubject = hum
	end
end)

refresh()
Remotes.event("RequestData"):FireServer()
