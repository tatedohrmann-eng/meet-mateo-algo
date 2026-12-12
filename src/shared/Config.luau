--!strict
-- All the numbers you might want to tweak live here.

local Config = {}

-- How the line works -------------------------------------------------------
Config.ServeSeconds = 4 -- every this many seconds, the person at the front meets Mateo
Config.FanTarget = 45 -- the game keeps about this many pretend fans in the line
Config.FanJoinSeconds = 3 -- how often a new pretend fan joins the back of the line
Config.MeetSeconds = 11 -- how long a player's meeting with Mateo lasts (the line pauses meanwhile)
Config.FanMeetSeconds = 1.6 -- how long a pretend fan's meeting lasts
Config.EventEverySeconds = { 35, 60 } -- a random line event happens between these many seconds

-- Patience points (you earn them while standing in line) -------------------
Config.PatiencePerSecond = 1
Config.MeetBonus = 50
Config.BribeCost = 150 -- patience points to swap places with the person ahead of you

-- Robux items. Put the real IDs here after you create them on the Creator Dashboard.
-- While an ID is 0, clicking it inside Studio gives it to you for free (for testing).
Config.StudioFreePurchases = true

Config.GamePasses = {
	VIP = { id = 0, name = "VIP Launch Pass", priceHint = 99, about = "Join the line 15 spots further up every time, plus a gold name tag" },
	DoublePatience = { id = 0, name = "2x Patience", priceHint = 49, about = "Earn double patience points" },
}

Config.Products = {
	Skip10 = { id = 0, name = "Skip 10 Spots", priceHint = 15, about = "Jump ahead 10 people" },
	SkipToFront = { id = 0, name = "Skip to the Front", priceHint = 49, about = "Go straight to the front of the line" },
}

Config.VipSkip = 15

-- Saving -------------------------------------------------------------------
Config.DataStoreName = "MeetMateo_v1"

-- Mateo's picture -----------------------------------------------------------
-- Upload your picture of Mateo to Roblox (see README, "Add Mateo's picture"), then put
-- its ID here, like "rbxassetid://1234567890". While it's 0 the frame shows a placeholder.
Config.MateoImage = "rbxassetid://105009743242993"

-- Mateo's statue look (colors) ----------------------------------------------------
Config.Look = {
	MateoSkin = Color3.fromRGB(141, 92, 62),
	MateoHair = Color3.fromRGB(30, 24, 22),
	Suit = Color3.fromRGB(236, 236, 232),
	SuitTrim = Color3.fromRGB(150, 156, 165),
	DadSkin = Color3.fromRGB(120, 78, 54),
	DadHair = Color3.fromRGB(214, 214, 210),
	DadJacket = Color3.fromRGB(32, 40, 62),
	Tears = Color3.fromRGB(150, 220, 255),
}

return Config
