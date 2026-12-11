--!strict
-- Where everything is. The line winds back and forth in rows (like at a theme park).
-- Spot 1 is the front of the line, right by the stage.

local LineLayout = {}

LineLayout.FloorY = 0
LineLayout.RowCount = 8
LineLayout.RowHalfWidth = 28 -- rows go from x = -28 to x = 28
LineLayout.FirstRowZ = -34
LineLayout.RowGap = 8
LineLayout.SpotGap = 3.5

LineLayout.StageCenter = Vector3.new(0, 0, -54)
LineLayout.StageSize = Vector3.new(44, 3, 18)
LineLayout.StageTop = 3
LineLayout.MeetSpot = Vector3.new(0, 3, -50) -- where you stand when you meet Mateo
LineLayout.MateoSpot = Vector3.new(-3.5, 3, -57)
LineLayout.DadSpot = Vector3.new(3.5, 3, -57)
LineLayout.PictureCenter = Vector3.new(0, 20, -62.5)
LineLayout.ExitSpot = Vector3.new(44, 0, -44) -- where you go after meeting Mateo
LineLayout.LobbySpawn = Vector3.new(0, 0, 52)
LineLayout.RocketBase = Vector3.new(0, 0, -130)

-- The corners of the path the line follows, starting at the front.
local function pathPoints(): { Vector3 }
	local y = LineLayout.FloorY
	local w = LineLayout.RowHalfWidth
	local points = { Vector3.new(0, y, -39), Vector3.new(0, y, LineLayout.FirstRowZ) }
	local x = 0
	for row = 0, LineLayout.RowCount - 1 do
		local z = LineLayout.FirstRowZ + row * LineLayout.RowGap
		if row > 0 then
			table.insert(points, Vector3.new(x, y, z))
		end
		x = if row % 2 == 0 then -w else w
		table.insert(points, Vector3.new(x, y, z))
	end
	-- the entrance at the very back
	local lastZ = LineLayout.FirstRowZ + (LineLayout.RowCount - 1) * LineLayout.RowGap
	table.insert(points, Vector3.new(x, y, lastZ + 10))
	return points
end

LineLayout.Path = pathPoints()
LineLayout.Entrance = LineLayout.Path[#LineLayout.Path] + Vector3.new(0, 0, 3)

-- The x position where row i turns into row i + 1 (0-based).
function LineLayout.turnX(row: number): number
	return if row % 2 == 0 then -LineLayout.RowHalfWidth else LineLayout.RowHalfWidth
end

-- Evenly spaced standing spots along the path.
local function makeSpots(): { Vector3 }
	local spots = {}
	local path = LineLayout.Path
	local carry = 0
	for i = 1, #path - 1 do
		local a, b = path[i], path[i + 1]
		local len = (b - a).Magnitude
		local dir = (b - a).Unit
		local d = carry
		while d <= len do
			table.insert(spots, a + dir * d)
			d += LineLayout.SpotGap
		end
		carry = d - len
	end
	return spots
end

LineLayout.Spots = makeSpots()

-- Position for place n in line. Places past the last spot queue up behind the entrance.
function LineLayout.spot(n: number): Vector3
	local spots = LineLayout.Spots
	if n <= #spots then
		return spots[n]
	end
	local extra = n - #spots
	return LineLayout.Entrance + Vector3.new(((extra % 4) - 1.5) * 3, 0, 4 + math.floor(extra / 4) * 3)
end

-- Which way someone at place n should face (towards the person ahead).
function LineLayout.facing(n: number): Vector3
	local here = LineLayout.spot(n)
	local ahead = if n <= 1 then LineLayout.MeetSpot else LineLayout.spot(n - 1)
	local flat = Vector3.new(ahead.X - here.X, 0, ahead.Z - here.Z)
	if flat.Magnitude < 0.01 then
		return Vector3.new(0, 0, -1)
	end
	return flat.Unit
end

return LineLayout
