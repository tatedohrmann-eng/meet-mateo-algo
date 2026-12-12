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

-- order = where it shows in the store. priceHint = the price to set on the Creator Dashboard.
Config.GamePasses = {
	VIP = { id = 2122304901, order = 1, name = "VIP Launch Pass", priceHint = 149, about = "Every time you join, start 15 spots closer. Gold VIP tag." },
	AstronautSuit = { id = 2120330962, order = 2, name = "Astronaut Suit", priceHint = 99, about = "Wear a shiny space helmet and suit, just like Mateo." },
	DoublePatience = { id = 2121428924, order = 3, name = "2x Patience", priceHint = 49, about = "Earn double patience points forever." },
	Megaphone = { id = 2121668850, order = 4, name = "Megaphone", priceHint = 49, about = "Your jokes show up on everyone's screen." },
}

Config.Products = {
	Skip5 = { id = 3743685936, order = 1, kind = "skip", amount = 5, name = "Skip 5 Spots", priceHint = 10, about = "Jump ahead 5 people." },
	Skip10 = { id = 3743686562, order = 2, kind = "skip", amount = 10, name = "Skip 10 Spots", priceHint = 19, about = "Jump ahead 10 people." },
	Skip25 = { id = 3743687043, order = 3, kind = "skip", amount = 25, name = "Skip 25 Spots", priceHint = 39, about = "Jump ahead 25 people." },
	SkipToFront = { id = 3743687468, order = 4, kind = "skip", amount = math.huge, name = "Skip to the Front", priceHint = 79, about = "Go straight to the front and meet Mateo next." },
	TipSmall = { id = 3743687918, order = 5, kind = "tip", amount = 10, name = "Tip Mateo 10", priceHint = 10, about = "Say thanks. Everyone sees your tip!" },
	TipMedium = { id = 3743688251, order = 6, kind = "tip", amount = 50, name = "Tip Mateo 50", priceHint = 50, about = "A big thank you. Everyone sees your tip!" },
	TipBig = { id = 3743688501, order = 7, kind = "tip", amount = 250, name = "Tip Mateo 250", priceHint = 250, about = "Mega supporter! Everyone sees your tip!" },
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
