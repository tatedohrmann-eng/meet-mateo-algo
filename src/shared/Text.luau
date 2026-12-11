--!strict
-- Every joke, fact and ending in the game. Add your own lines here!

local Text = {}

-- Shown on the big screen above the launch pad, one at a time.
Text.Facts = {
	"MATEO FACT: Mateo has never been to space. This is his first time.",
	"MATEO FACT: Mateo packed 47 snacks and 0 socks.",
	"MATEO FACT: Jupiter is 600 million km away. Mateo asked if they're there yet.",
	"MATEO FACT: Mateo's helmet is fogged up from crying. He can't see you.",
	"MATEO FACT: Mateo's dad got the last ticket. Mateo is fine. Mateo is NOT fine.",
	"MATEO FACT: Mateo practised his wave for 3 years.",
	"MATEO FACT: The rocket is named 'Big Steve'. Nobody knows why.",
	"MATEO FACT: Mateo cries at launches, landings and sandwiches.",
	"MATEO FACT: Mateo has signed 1,000,000 autographs. They all say 'Mateo'.",
	"MATEO FACT: Astronaut food is just regular food that's very far away.",
	"MATEO FACT: Mateo can hold his breath for 9 seconds. In space that's a problem.",
	"MATEO FACT: This line is visible from space.",
}

-- Random line events. kind tells the server what to do.
Text.Events = {
	{ kind = "pause", seconds = 8, text = "Mateo is crying again. The line is paused for a tissue break." },
	{ kind = "pause", seconds = 6, text = "Countdown delayed: Mateo forgot his helmet." },
	{ kind = "pause", seconds = 6, text = "Dad is hugging Mateo. Nobody can interrupt." },
	{ kind = "fast", seconds = 15, text = "Mission Control is rushing things! The line moves 2x FASTER!" },
	{ kind = "fast", seconds = 12, text = "Mateo found his signing pen! The line speeds up!" },
	{ kind = "snack", amount = 10, text = "Space snacks are falling from the sky! Everyone in line gets +10 patience." },
	{ kind = "snack", amount = 25, text = "Dad is handing out freeze-dried ice cream! +25 patience." },
	{ kind = "pigeon", text = "A pigeon cut in line! Nobody wants to say anything." },
}

-- What a player says when they press the Joke button.
Text.Jokes = {
	"Why did the astronaut cry? Because space is in-tears-stellar.",
	"How do you throw a party in space? You planet.",
	"I've been in this line so long I have a beard now.",
	"What's an astronaut's favourite key? The space bar.",
	"Is this the line for the bathroom?",
	"I'm not even a fan. I just like lines.",
	"Jupiter called. It said 'hurry up'.",
	"My patience is out of this world.",
	"Why don't aliens eat clowns? They taste funny.",
	"This is my 12th time in line. I have no regrets.",
}

-- Random chatter from the pretend fans.
Text.FanChatter = {
	"MATEOOOO!!",
	"I'm gonna cry too",
	"Is he really going to Jupiter??",
	"I brought him a sandwich",
	"How long is this line",
	"I love you Mateo!!",
	"I can see the rocket!",
	"my feet hurt",
	"I made him a sign",
	"Do you think his dad will sign stuff too",
	"10/10 line",
	"I've been here since Tuesday",
	"I hope he packed socks",
}

-- Mateo shouts these at the fans now and then.
Text.MateoShouts = {
	"Thank you all for coming! *sniff*",
	"Next!",
	"I'll miss you guys!!",
	"Dad, stop crying, you're making ME cry",
	"Has anyone seen my helmet?",
	"Jupiter, here I come! ...soon!",
}

-- What Mateo says to a pretend fan when it meets him.
Text.FanMeetLines = { "Thank you! *sniff*", "Love the sign!", "Bye bye!", "You're the best!", "*sobbing*" }

Text.FanNames = {
	"Ava", "Liam", "Zoe", "Noah", "Mia", "Leo", "Ivy", "Max", "Ruby", "Sam",
	"Nia", "Eli", "Kai", "Lola", "Finn", "Rosa", "Ben", "Jade", "Omar", "Tess",
}

Text.FanSigns = { "I <3 MATEO", "GO MATEO!", "JUPITER OR BUST", "MATEO 4 EVER", "BRING ME A ROCK", "HI MATEO" }

-- The endings. One is picked at random (bigger weight = more likely).
-- who = "Mateo", "Dad" or "You". launch = true makes the rocket take off with you watching.
Text.Endings = {
	{
		id = "autograph",
		weight = 30,
		souvenir = "Tear-Stained Autograph",
		lines = {
			{ who = "Mateo", text = "You... you waited all this time... for ME?" },
			{ who = "You", text = "Yeah!" },
			{ who = "Mateo", text = "*sobbing* Nobody has ever waited in a line for me!" },
			{ who = "Mateo", text = "Here, have an autograph. Sorry it's a bit wet." },
		},
	},
	{
		id = "ticket",
		weight = 22,
		souvenir = "Dad's Ticket Stub",
		lines = {
			{ who = "Dad", text = "Son... they only had ONE ticket to Jupiter." },
			{ who = "Mateo", text = "Dad, I'm the astronaut. Why do YOU have the ticket?" },
			{ who = "Dad", text = "*holds up ticket* It says DAD - JUPITER." },
			{ who = "Mateo", text = "*cries harder*" },
			{ who = "Dad", text = "Here, you can have the stub. *sniff*" },
		},
	},
	{
		id = "hug",
		weight = 18,
		souvenir = "Puffy Hug",
		lines = {
			{ who = "Mateo", text = "Come here, give me a hug!" },
			{ who = "You", text = "*bounces off the puffy space suit*" },
			{ who = "Mateo", text = "...that counts. That counts as a hug." },
		},
	},
	{
		id = "map",
		weight = 15,
		souvenir = "Upside-Down Space Map",
		lines = {
			{ who = "Mateo", text = "Quick question. Which way is Jupiter?" },
			{ who = "Dad", text = "*points at the floor*" },
			{ who = "Mateo", text = "Dad, that's the ground." },
			{ who = "Dad", text = "Then it must be the other way! Here, take this map, we don't need it." },
		},
	},
	{
		id = "tissues",
		weight = 12,
		souvenir = "Box of Tissues",
		lines = {
			{ who = "Mateo", text = "*sniff*" },
			{ who = "Dad", text = "*sniff*" },
			{ who = "You", text = "Are you guys okay?" },
			{ who = "Mateo", text = "WAAAAAAAAAH" },
			{ who = "Dad", text = "WAAAAAAAAAH" },
			{ who = "You", text = "*hands them a box of tissues and slowly backs away*" },
		},
	},
	{
		id = "launch",
		weight = 8,
		launch = true,
		souvenir = "Jupiter Ticket",
		lines = {
			{ who = "Mateo", text = "WAIT. You're my ONE MILLIONTH fan!" },
			{ who = "Dad", text = "You know what that means..." },
			{ who = "Mateo", text = "3... 2... 1..." },
			{ who = "Mateo", text = "LIFTOFF!!! I'll send you a postcard from Jupiter!" },
		},
	},
}

return Text
