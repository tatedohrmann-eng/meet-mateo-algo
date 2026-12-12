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

local shop = Instance.new("Frame")
shop.Size = UDim2.new(0, 170, 0, 230)
shop.Position = UDim2.new(1, -180, 0.5, -115)
shop.BackgroundTransparency = 1
shop.Parent = gui
local shopLayout = Instance.new("UIListLayout")
shopLayout.Padding = UDim.new(0, 8)
shopLayout.SortOrder = Enum.SortOrder.LayoutOrder
shopLayout.Parent = shop

local function robuxText(key: string): string
	local info = Config.Products[key] or Config.GamePasses[key]
	return info.name .. "  R$" .. info.priceHint
end

local function shopButton(key: string, color: Color3, order: number): TextButton
	local b = button(shop, robuxText(key), color, function()
		Remotes.event("Buy"):FireServer(key)
	end)
	b.Size = UDim2.new(1, 0, 0, 48)
	b.LayoutOrder = order
	return b
end

local skip10 = shopButton("Skip10", Color3.fromRGB(40, 170, 90), 1)
local skipFront = shopButton("SkipToFront", Color3.fromRGB(230, 140, 30), 2)
local vipButton = shopButton("VIP", Color3.fromRGB(200, 160, 30), 3)
local doubleButton = shopButton("DoublePatience", Color3.fromRGB(120, 80, 210), 4)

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
	skip10.Visible = not meeting and onSale("Skip10")
	skipFront.Visible = not meeting and onSale("SkipToFront")
	vipButton.Visible = not myData.passes.VIP and onSale("VIP")
	doubleButton.Visible = not myData.passes.DoublePatience and onSale("DoublePatience")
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
