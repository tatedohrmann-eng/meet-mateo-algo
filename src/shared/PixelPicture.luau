--!strict
-- Draws Mateo's picture out of small colored frames (no image upload needed).
-- If you upload the picture to Roblox and set Config.MateoImage, the real image is used instead.

local Config = require(script.Parent.Config)
local MateoPixels = require(script.Parent.MateoPixels)

local PixelPicture = {}

function PixelPicture.hasUploadedImage(): boolean
	return Config.MateoImage ~= "rbxassetid://0" and Config.MateoImage ~= ""
end

-- Fills `parent` (any GuiObject or SurfaceGui) with the picture.
function PixelPicture.draw(parent: Instance, zIndex: number?)
	if PixelPicture.hasUploadedImage() then
		local img = Instance.new("ImageLabel")
		img.Size = UDim2.fromScale(1, 1)
		img.BackgroundTransparency = 1
		img.Image = Config.MateoImage
		img.ScaleType = Enum.ScaleType.Fit
		img.ZIndex = zIndex or 1
		img.Parent = parent
		return
	end
	local holder = Instance.new("Frame")
	holder.Name = "MateoPixels"
	holder.Size = UDim2.fromScale(1, 1)
	holder.BackgroundTransparency = 1
	holder.ZIndex = zIndex or 1
	local n = MateoPixels.size
	for y, row in MateoPixels.rows do
		local x = 0
		for i = 1, #row, 2 do
			local colorIndex, len = row[i], row[i + 1]
			local f = Instance.new("Frame")
			f.BorderSizePixel = 0
			f.BackgroundColor3 = MateoPixels.palette[colorIndex]
			f.Position = UDim2.fromScale(x / n, (y - 1) / n)
			-- 1 extra pixel each way hides thin gaps between frames
			f.Size = UDim2.new(len / n, 1, 1 / n, 1)
			f.ZIndex = zIndex or 1
			f.Parent = holder
			x += len
		end
	end
	holder.Parent = parent
end

return PixelPicture
