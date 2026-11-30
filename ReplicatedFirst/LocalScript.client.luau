local sg = Instance.new("ScreenGui")
sg.Name = "LoadingScreen"
sg.DisplayOrder = 110
sg.ResetOnSpawn = false
sg.IgnoreGuiInset = true
sg.SafeAreaCompatibility = Enum.SafeAreaCompatibility.FullscreenExtension

local TweenService = game:GetService("TweenService")

local function story(frame: ScreenGui)
	-- Cozy, dark background

	local bg = Instance.new("Frame")
	bg.Name = "LoadingScreen"
	bg.Size = UDim2.fromScale(1.5, 1.5)
	bg.Position = UDim2.fromScale(0.5, 0.5)
	bg.AnchorPoint = Vector2.new(0.5, 0.5)
	bg.BackgroundColor3 = Color3.fromRGB(38, 28, 21) -- Deep espresso brown
	bg.BorderSizePixel = 0
	bg.ClipsDescendants = true -- Prevents the oversized overlay from spilling out
	bg.Parent = frame

	-- Tiled Scrolling Overlay
	local overlay = Instance.new("ImageLabel")
	overlay.Name = "PatternOverlay"
	overlay.Size = UDim2.new(0, 8000, 0, 8000)
	overlay.Position = UDim2.new(0, 0, 0, 0)
	overlay.AnchorPoint = Vector2.new(0, 0)
	overlay.ScaleType = Enum.ScaleType.Tile
	overlay.TileSize = UDim2.new(0, 200, 0, 200)
	overlay.Image = "rbxassetid://84364030718064" -- Subtle noise/pattern
	overlay.ImageTransparency = 0.92
	overlay.BackgroundTransparency = 1
	overlay.ZIndex = 1
	overlay.Parent = bg

	-- Main Title
	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.Text = "Loading..."
	title.Font = Enum.Font.GothamBlack
	title.TextSize = 52
	title.TextColor3 = Color3.fromRGB(240, 222, 195) -- Warm cream
	title.BackgroundTransparency = 1
	title.Position = UDim2.fromScale(0.5, 0.45)
	title.AnchorPoint = Vector2.new(0.5, 0.5)
	title.ZIndex = 2
	title.Parent = bg

	-- Pulsing Subtitle
	local subtitle = Instance.new("TextLabel")
	subtitle.Name = "Subtitle"
	subtitle.Text = "Brewing up the menu..."
	subtitle.Font = Enum.Font.GothamMedium
	subtitle.TextSize = 20
	subtitle.TextColor3 = Color3.fromRGB(196, 164, 132) -- Light mocha
	subtitle.BackgroundTransparency = 1
	subtitle.Position = UDim2.fromScale(0.5, 0.55)
	subtitle.AnchorPoint = Vector2.new(0.5, 0.5)
	subtitle.ZIndex = 2
	subtitle.Parent = bg

	-- Progress Bar Container
	local barBg = Instance.new("Frame")
	barBg.Name = "ProgressBarBg"
	barBg.Size = UDim2.fromScale(0.4, 0.02)
	barBg.Position = UDim2.fromScale(0.5, 0.65)
	barBg.AnchorPoint = Vector2.new(0.5, 0.5)
	barBg.BackgroundColor3 = Color3.fromRGB(25, 18, 13)
	barBg.BorderSizePixel = 0
	barBg.ZIndex = 2
	barBg.Parent = bg

	local barCorner = Instance.new("UICorner")
	barCorner.CornerRadius = UDim.new(1, 0)
	barCorner.Parent = barBg

	-- Progress Bar Fill
	local barFill = Instance.new("Frame")
	barFill.Name = "Fill"
	barFill.Size = UDim2.fromScale(0, 1)
	barFill.BackgroundColor3 = Color3.fromRGB(212, 154, 106) -- Caramel accent
	barFill.BorderSizePixel = 0
	barFill.ZIndex = 3
	barFill.Parent = barBg

	local fillCorner = Instance.new("UICorner")
	fillCorner.CornerRadius = UDim.new(1, 0)
	fillCorner.Parent = barFill

	-- Skip button (revealed after 5 seconds)
	local skipButton = Instance.new("TextButton")
	skipButton.Name = "SkipButton"
	skipButton.Size = UDim2.fromOffset(160, 44)
	skipButton.Position = UDim2.fromScale(0.5, 0.74)
	skipButton.AnchorPoint = Vector2.new(0.5, 0.5)
	skipButton.BackgroundColor3 = Color3.fromRGB(58, 43, 32) -- Dark roast
	skipButton.BackgroundTransparency = 0
	skipButton.BorderSizePixel = 0
	skipButton.AutoButtonColor = true
	skipButton.Font = Enum.Font.GothamBold
	skipButton.Text = "Skip"
	skipButton.TextSize = 20
	skipButton.TextColor3 = Color3.fromRGB(240, 222, 195) -- Warm cream
	skipButton.ZIndex = 3
	skipButton.Visible = false
	skipButton.Parent = bg

	local skipCorner = Instance.new("UICorner")
	skipCorner.CornerRadius = UDim.new(0, 10)
	skipCorner.Parent = skipButton

	-- Animation: Diagonal scrolling for the overlay
	local overlayTweenInfo = TweenInfo.new(36, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
	local overlayTween = TweenService:Create(overlay, overlayTweenInfo, {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, 0, 1, 0),
	})
	overlayTween:Play()

	-- Animation: Looping progress bar for the story preview
	local barTweenInfo = TweenInfo.new(2.5, Enum.EasingStyle.Cubic, Enum.EasingDirection.InOut, -1, true)
	local progressTween = TweenService:Create(barFill, barTweenInfo, { Size = UDim2.fromScale(1, 1) })
	progressTween:Play()

	-- Animation: Gentle pulse effect on the subtitle text
	local textTweenInfo = TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
	local pulseTween = TweenService:Create(subtitle, textTweenInfo, { TextTransparency = 0.6 })
	pulseTween:Play()

	local dismissed = false
	local dismiss

	local function teardown()
		if dismissed then
			return
		end
		dismissed = true
		overlayTween:Cancel()
		progressTween:Cancel()
		pulseTween:Cancel()
		if bg and bg.Parent then
			bg:Destroy()
		end
	end

	dismiss = function()
		if dismissed then
			return
		end
		if not bg or not bg.Parent then
			dismissed = true
			return
		end
		dismissed = true
		overlayTween:Cancel()
		progressTween:Cancel()
		pulseTween:Cancel()

		local fadeInfo = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		local fades = {
			TweenService:Create(bg, fadeInfo, { BackgroundTransparency = 1 }),
			TweenService:Create(overlay, fadeInfo, { ImageTransparency = 1 }),
			TweenService:Create(title, fadeInfo, { TextTransparency = 1 }),
			TweenService:Create(subtitle, fadeInfo, { TextTransparency = 1 }),
			TweenService:Create(barBg, fadeInfo, { BackgroundTransparency = 1 }),
			TweenService:Create(barFill, fadeInfo, { BackgroundTransparency = 1 }),
			TweenService:Create(skipButton, fadeInfo, { TextTransparency = 1, BackgroundTransparency = 1 }),
		}
		for _, tween in ipairs(fades) do
			tween:Play()
		end
		task.delay(0.3, function()
			if bg and bg.Parent then
				bg:Destroy()
			end
		end)
	end

	-- Real preload progress replaces the looping preview animation once available
	local realProgress = false
	local function setProgress(alpha: number)
		if dismissed then
			return
		end
		if not realProgress then
			realProgress = true
			progressTween:Cancel()
		end
		local clamped = math.clamp(alpha, 0, 1)
		barFill.Size = UDim2.fromScale(clamped, 1)
		if clamped >= 1 then
			dismiss()
		end
	end

	skipButton.Activated:Connect(dismiss)

	-- Only allow skipping after 5 seconds of loading
	task.delay(5, function()
		if not dismissed then
			skipButton.Visible = true
		end
	end)

	-- Cleanup function for the story viewer
	return teardown,
		setProgress
end

local _, setProgress = story(sg)
local player = game.Players.LocalPlayer
sg.Parent = player:WaitForChild("PlayerGui")

local function updateProgress()
	local alpha = sg:GetAttribute("PreloadProgress")
	if typeof(alpha) == "number" then
		setProgress(alpha)
	end
end

sg:GetAttributeChangedSignal("PreloadProgress"):Connect(updateProgress)
updateProgress()
