-- ServerScriptService/Server/Services/PhysicalLeaderboardService.luau
-- Drives the in-world (physical) leaderboard models. Each model is discovered
-- through the "LeaderboardBoardId" attribute and rendered from the same data
-- that backs the in-game leaderboard panel.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local LeaderboardConfig = require(ReplicatedStorage.Shared.Configs.LeaderboardConfig)
local LeaderboardService = require(script.Parent.LeaderboardService)

local PhysicalLeaderboardService = {}
PhysicalLeaderboardService._connections = {}
PhysicalLeaderboardService._threads = {}
PhysicalLeaderboardService._boards = {}
PhysicalLeaderboardService._thumbnailCache = {}
PhysicalLeaderboardService._warned = {}

local BOARD_ATTRIBUTE = LeaderboardConfig.Physical.Attribute
local REFRESH_SECONDS = LeaderboardConfig.Physical.RefreshSeconds
local THUMBNAIL_FALLBACK = LeaderboardConfig.Physical.ThumbnailFallback
local MAX_ROWS = LeaderboardConfig.DisplayCount

local function warnOnce(key: string, message: string)
	if PhysicalLeaderboardService._warned[key] then
		return
	end
	PhysicalLeaderboardService._warned[key] = true
	warn(`[PhysicalLeaderboardService] {message}`)
end

local function formatValue(board, value: number): string
	return tostring(math.floor(value or 0)) .. (board.ValueSuffix or "")
end

local function formatResetTimer(): string
	local now = DateTime.now()
	local utc = now:ToUniversalTime()
	local todayMidnight = DateTime.fromUniversalTime(utc.Year, utc.Month, utc.Day)
	local seconds = math.max(0, todayMidnight.UnixTimestamp + 86400 - now.UnixTimestamp)
	local hours = math.floor(seconds / 3600)
	local minutes = math.floor((seconds % 3600) / 60)
	return `Resets in {hours}h {minutes}m`
end

local function getThumbnail(userId: string): string
	local numericId = tonumber(userId)
	if not numericId or numericId <= 0 then
		return THUMBNAIL_FALLBACK
	end

	local key = tostring(numericId)
	local cached = PhysicalLeaderboardService._thumbnailCache[key]
	if cached then
		return cached
	end

	local ok, url = pcall(function()
		return Players:GetUserThumbnailAsync(numericId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
	end)

	if ok and url and url ~= "" then
		PhysicalLeaderboardService._thumbnailCache[key] = url
		return url
	end

	return THUMBNAIL_FALLBACK
end

local function setWarning(warningGui, visible: boolean)
	if not warningGui then
		return
	end
	warningGui.Enabled = visible
	local label = warningGui:FindFirstChild("Warning")
	if label then
		label.Visible = visible
	end
end

local function getWarning(scoreBlock, name: string)
	return scoreBlock and scoreBlock:FindFirstChild(name) or nil
end

local function findTimerLabel(model)
	local timer = model:FindFirstChild("UpdateBoardTimer")
	local timerGui = timer and timer:FindFirstChild("Timer")
	return timerGui and timerGui:FindFirstChild("TextLabel") or nil
end

local function setupAvatar(model): any?
	local folder = model:FindFirstChild("First Place Avatar")
	if not folder then
		return nil
	end

	local rig = folder:FindFirstChild("Rig")
	local pedestal = folder:FindFirstChild("Pedestal")
	local animation = folder:FindFirstChild("AnimationToPlay")
	local tag = folder:FindFirstChild("FirstPlaceTag")

	if not (rig and pedestal and animation and tag) then
		return nil
	end

	return {
		folder = folder,
		template = rig:Clone(),
		pedestal = pedestal,
		animation = animation,
		tag = tag,
		rig = rig,
		currentUserId = false,
		track = nil,
	}
end

local function fitToPedestal(rig, pedestal)
	if not rig or not rig.PrimaryPart or not pedestal then
		return
	end

	local leftFoot = rig:FindFirstChild("LeftFoot")
	local footAttachment = leftFoot and leftFoot:FindFirstChild("LeftFootAttachment")
	local currentPivot = rig:GetPivot()
	local pivotPosition = currentPivot.Position

	if footAttachment then
		pivotPosition = Vector3.new(currentPivot.Position.X, footAttachment.WorldPosition.Y, currentPivot.Position.Z)
	end

	local pivotCFrame = CFrame.new(pivotPosition) * currentPivot.Rotation
	rig.PrimaryPart.PivotOffset = rig.PrimaryPart.CFrame:ToObjectSpace(pivotCFrame)
	rig:PivotTo(pedestal:GetPivot())
end

local function clearAvatar(state)
	if state.track then
		pcall(function()
			state.track:Stop()
		end)
		state.track = nil
	end

	if state.rig then
		state.rig:Destroy()
		state.rig = nil
	end
end

local function updateAvatar(state, userId: number?, displayName: string?)
	userId = tonumber(userId)
	if userId and userId <= 0 then
		userId = nil
	end

	if state.currentUserId == userId then
		return
	end

	clearAvatar(state)
	state.currentUserId = userId

	if not userId then
		return
	end

	local rig = state.template:Clone()
	rig.Parent = state.folder
	state.rig = rig

	local humanoid = rig:FindFirstChildOfClass("Humanoid")
	local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")

	if animator and state.animation then
		local ok, track = pcall(function()
			local loaded = animator:LoadAnimation(state.animation)
			loaded.Looped = true
			loaded:Play()
			return loaded
		end)
		if ok then
			state.track = track
		end
	end

	local myRig = rig
	local myHumanoid = humanoid

	task.spawn(function()
		local description
		for _ = 1, 3 do
			if state.currentUserId ~= userId or state.rig ~= myRig then
				return
			end

			local ok, result = pcall(function()
				return Players:GetHumanoidDescriptionFromUserIdAsync(userId)
			end)

			if ok and result then
				description = result
				break
			end

			task.wait(5)
		end

		if not description or state.currentUserId ~= userId or state.rig ~= myRig then
			return
		end
		if not myHumanoid or not myHumanoid.Parent then
			return
		end

		pcall(function()
			myHumanoid:ApplyDescriptionResetAsync(description)
		end)
		myHumanoid.DisplayName = displayName or "Player"

		local head = myRig:FindFirstChild("Head")
		if head and state.tag then
			local tagClone = state.tag:Clone()
			tagClone.Enabled = true
			tagClone.Parent = head
		end

		fitToPedestal(myRig, state.pedestal)
	end)
end

local function setRow(state, index: number, entry, board)
	local nameLabel = state.names:FindFirstChild(`Name{index}`)
	local photo = state.photos:FindFirstChild(`Photo{index}`)
	local score = state.scores:FindFirstChild(`Score{index}`)
	local visible = entry ~= nil

	if nameLabel then
		nameLabel.Visible = visible
		if entry then
			nameLabel.Text = entry.Name
		end
	end

	if photo then
		photo.Visible = visible
		if entry then
			photo.Image = getThumbnail(entry.UserId)
		end
	end

	if score then
		score.Visible = visible
		if entry then
			score.Text = formatValue(board, entry.Value)
		end
	end
end

local function updateBackside(state, hasData: boolean)
	local existing = state.scoreBlock:FindFirstChild("_backside")
	if existing then
		existing:Destroy()
	end

	if not hasData then
		return
	end

	local backside = state.leaderboard:Clone()
	backside.Name = "_backside"
	backside.Face = Enum.NormalId.Back
	backside.Parent = state.scoreBlock
end

local function renderBoard(state)
	local board = LeaderboardConfig.GetBoard(state.boardId)
	if not board then
		return
	end

	local data = LeaderboardService.GetEntries(state.boardId)
	local entries = if data.Available then data.Entries else {}

	for index = 1, MAX_ROWS do
		setRow(state, index, entries[index], board)
	end

	local hasData = data.Available and #entries > 0

	setWarning(state.noDataFound, data.Available and #entries == 0)
	setWarning(state.noApiServices, not data.Available)
	setWarning(state.waitingSync, false)

	state.leaderboard.Enabled = hasData
	if state.credits then
		state.credits.Enabled = data.Available
	end
	if state.timerLabel then
		state.timerLabel.Text = if board.Daily then formatResetTimer() else "All-time rankings"
	end

	updateBackside(state, hasData)

	if data.Available and state.avatar then
		local top = entries[1]
		updateAvatar(state.avatar, top and tonumber(top.UserId) or nil, top and top.Name or nil)
	end
end

function PhysicalLeaderboardService.RefreshAll()
	for _, state in pairs(PhysicalLeaderboardService._boards) do
		local ok, err = pcall(renderBoard, state)
		if not ok then
			warnOnce(`render:{state.boardId}`, `failed to render {state.boardId}: {err}`)
		end
	end
end

local function registerModel(instance)
	if not instance:IsA("Model") or PhysicalLeaderboardService._boards[instance] then
		return
	end

	local boardId = instance:GetAttribute(BOARD_ATTRIBUTE)
	if typeof(boardId) ~= "string" then
		return
	end

	local scoreBlock = instance:FindFirstChild("ScoreBlock")
	local leaderboard = scoreBlock and scoreBlock:FindFirstChild("Leaderboard")
	if not (scoreBlock and leaderboard) then
		warnOnce(`model:{instance:GetFullName()}`, `{instance:GetFullName()} is missing ScoreBlock.Leaderboard`)
		return
	end

	local names = leaderboard:FindFirstChild("Names")
	local photos = leaderboard:FindFirstChild("Photos")
	local scores = leaderboard:FindFirstChild("Score")
	if not (names and photos and scores) then
		warnOnce(`model:{instance:GetFullName()}`, `{instance:GetFullName()} is missing Names/Photos/Score`)
		return
	end

	local state = {
		model = instance,
		boardId = boardId,
		scoreBlock = scoreBlock,
		leaderboard = leaderboard,
		names = names,
		photos = photos,
		scores = scores,
		noDataFound = getWarning(scoreBlock, "NoDataFound"),
		noApiServices = getWarning(scoreBlock, "NoAPIServices"),
		waitingSync = getWarning(scoreBlock, "WaitingSync"),
		credits = scoreBlock:FindFirstChild("Credits"),
		timerLabel = findTimerLabel(instance),
		avatar = setupAvatar(instance),
	}

	PhysicalLeaderboardService._boards[instance] = state

	task.spawn(function()
		local ok, err = pcall(renderBoard, state)
		if not ok then
			warnOnce(`render:{boardId}`, `failed to render {boardId}: {err}`)
		end
	end)
end

function PhysicalLeaderboardService.initialize()
	-- for _, descendant in ipairs(Workspace:GetDescendants()) do -- why descendants
	for _, descendant in ipairs(Workspace:GetChildren()) do
		registerModel(descendant)
		-- warn("done for", descendant)
	end

	table.insert(
		PhysicalLeaderboardService._connections,
		Workspace.DescendantAdded:Connect(function(instance)
			if instance:IsA("Model") then
				registerModel(instance)
			end
		end)
	)

	table.insert(
		PhysicalLeaderboardService._threads,
		task.spawn(function()
			while true do
				task.wait(REFRESH_SECONDS)
				for model, state in pairs(PhysicalLeaderboardService._boards) do
					if not model.Parent then
						PhysicalLeaderboardService._boards[model] = nil
						continue
					end

					local ok, err = pcall(renderBoard, state)
					if not ok then
						warnOnce(`render:{state.boardId}`, `failed to render {state.boardId}: {err}`)
					end
				end
			end
		end)
	)
end

function PhysicalLeaderboardService.cleanup()
	for _, connection in ipairs(PhysicalLeaderboardService._connections) do
		connection:Disconnect()
	end
	for _, thread in ipairs(PhysicalLeaderboardService._threads) do
		pcall(task.cancel, thread)
	end
	table.clear(PhysicalLeaderboardService._connections)
	table.clear(PhysicalLeaderboardService._threads)
	table.clear(PhysicalLeaderboardService._boards)
	table.clear(PhysicalLeaderboardService._thumbnailCache)
	table.clear(PhysicalLeaderboardService._warned)
end

return PhysicalLeaderboardService
