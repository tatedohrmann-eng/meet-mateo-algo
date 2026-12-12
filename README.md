# Meet Mateo

A silly Roblox line game. Mateo is an astronaut about to blast off to Jupiter, and
everyone wants to meet him before he goes. Wait in a long, winding line at the launch
site, kill time with jokes and dances, survive the line events, and when you finally
reach the front... something ridiculous happens.

- A night-time launch site under a starry sky, with Jupiter hanging overhead
- Mateo's picture on a giant gold frame on the stage
- A winding theme-park line with velvet ropes, joke signs and a "Mateo Facts" screen
- About 45 pretend fans in line with you, chatting and holding signs (and a pigeon who cuts)
- Random line events: tissue breaks, "Mission Control speeds things up", space snack drops
- **Patience points** for every second you wait (saved), shown on the leaderboard
- 6 different endings when you meet Mateo, each gives a **souvenir** to collect (6 total).
  The rarest one launches the rocket for the whole server to watch
- A "Met Mateo x3" tag over your head
- **A big Robux store:** 4 skip sizes (5, 10, 25, to the front), VIP Launch Pass, Astronaut Suit,
  2x Patience, Megaphone, and a Tip Mateo jar (tips are announced to the whole server)
- Free in-game way to move up: **Bribe** the person ahead with 150 patience points

---

## Part 1: One-time setup (about 15 minutes)

You need three free things: **Roblox Studio**, **VS Code**, and **Rojo** (it copies
these code files into Studio). Skip this if you already set them up for your other game.

1. Install Roblox Studio: https://create.roblox.com (click "Start Creating").
2. Install VS Code: https://code.visualstudio.com
3. Download this project. On the GitHub page click **Code > Download ZIP**, then
   unzip it somewhere easy, like your Documents folder.
4. Open the unzipped folder in VS Code (**File > Open Folder**).
5. In VS Code, open the Extensions tab (the four squares on the left), search
   **Rojo**, and install "Rojo - Roblox Studio Sync" by evaera.
6. In VS Code press `Ctrl+Shift+P`, type **Rojo: Install Roblox Studio plugin** and
   press Enter. Restart Studio afterwards.

## Part 2: Play it in Studio

**Quick try:** open `MeetMateoTest.rbxlx` (Claude puts a copy in your Downloads folder)
in Studio and press **Play**.

**Working on the real game:**

1. In Roblox Studio, create a new **Baseplate** place.
2. In VS Code press `Ctrl+Shift+P`, type **Rojo: Open menu**, and click
   **default.project.json** to start the server.
3. In Studio, open the **Plugins** tab, click **Rojo**, then **Connect**.
4. Press **Play** (F5).

The launch site is built when the game starts, so the place looks empty while editing.
That's normal.

### How to play

1. Walk to the yellow **LINE STARTS HERE** pad (or click **Join the Line**).
2. The game walks you forward as the line moves. Your place and the wait time show at the top.
3. While you wait: **Dance**, **Tell a Joke** (everyone sees it in a speech bubble),
   **Bribe** the person ahead, or use the Robux buttons on the right.
4. At the front you meet Mateo and get a souvenir. Collect all 6!

**Testing purchases:** while every ID in `Config.luau` is still `0`, clicking any Robux
button inside Studio gives it to you for free, so you can try everything. That never
happens in a published game.

## Part 3: Mateo's picture

Mateo's photo is uploaded to your Roblox account (Image ID `105009743242993`) and set in
`Config.MateoImage`. It shows on the big gold frame on the stage and when you meet Mateo.

- Roblox reviews every upload. If the frame looks blank, it's still being reviewed
  (usually a few minutes), or it was rejected. Check it in Studio's **Window > Asset Manager**.
- **Changing the picture:** upload the new one in Asset Manager (**Import**), right-click it,
  **Copy ID to Clipboard**, and paste the number into `Config.MateoImage`.
- **Backup:** if you set `Config.MateoImage = "rbxassetid://0"`, the game draws a pixel version
  of `assets/Mateo.png` instead (made by `python3 tools/gen_pixels.py`), no upload needed.

## Part 4: Publish to Roblox

1. In Studio: **File > Publish to Roblox**. Give it a name and description.
2. Go to https://create.roblox.com/dashboard/creations and click your game.
3. Make it public in its settings and fill out the maturity questionnaire.
4. Turn on saving: **File > Game Settings > Security > Enable Studio Access to API
   Services** (only needed to test saving inside Studio).
5. Every time you change the code: keep Rojo connected, then publish again.

### Set up the Robux items (to earn money)

The store has 4 passes and 7 products. Each one only shows in the live game once its
real ID is in `src/shared/Config.luau` (in Studio they're always free to test).

1. On the Creator Dashboard, open your game, then **Monetization > Passes**. Create:
   VIP Launch Pass, Astronaut Suit, 2x Patience, Megaphone. Set each **On Sale** at its
   `priceHint`, and copy its ID into `Config.GamePasses`.
2. Under **Monetization > Developer Products**, create: Skip 5 / 10 / 25 Spots, Skip to the
   Front, Tip Mateo 10 / 50 / 250. Copy each ID into `Config.Products`.
3. Save, let Rojo sync, publish again.

Roblox takes a cut of each sale and pays you in Robux. Your account needs to be 13+
and follow Roblox's monetization rules.

---

## Where things are (for changes)

```
src/
  shared/                (used by server and client)
    Config.luau            line speed, prices, Robux IDs, Mateo's picture ID
    Text.luau              every joke, fact, line event and ending (add your own!)
    LineLayout.luau        where the line, stage and rocket are
    PixelPicture.luau      draws Mateo's picture (MateoPixels.luau is generated)
    CharacterBuilder.luau  builds the fans, the pigeon, Mateo's statue and his dad
  server/
    Main.server.luau       starts everything, the "Met Mateo" head tag
    WorldBuilder.luau      builds the launch site
    LineService.luau       runs the line, meetings, events and skips
    ShopService.luau       Robux passes and products
    DataService.luau       saving patience points, meets and souvenirs
  client/
    Main.client.luau       the screen: place in line, buttons, meeting scene
assets/
  Mateo.png              Mateo's picture (Part 3)
tools/
  gen_pixels.py          turns Mateo.png into MateoPixels.luau
```

**Make the line faster or slower:** change `Config.ServeSeconds` (seconds per person)
and `Config.FanTarget` (how many pretend fans are in line).

**Add an ending:** copy one of the blocks in `Text.Endings` and change the lines.
