-- ReplicatedStorage/Shared/ReactComponents/CafeBase.luau
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Packages.React)
local ReactRoblox = require(ReplicatedStorage.Packages.ReactRoblox)
local Promise = require(ReplicatedStorage.Packages.Promise)

local UIState = require(ReplicatedStorage.Shared.producers.UIState)
local GlobalState = require(ReplicatedStorage.Shared.producers.GlobalState)
local CafeTypes = require(ReplicatedStorage.Shared.CafeTypes)
local BuildersIcon = require(ReplicatedStorage.Shared.Utils.BuildersIcon)
local useInputDevice = require(ReplicatedStorage.Shared.Hooks.useInputDevice)

local ScreenPromptButton = require(script.Parent.ui.ScreenPromptButton)
local SmallText = require(script.Parent.ui.SmallText)

local e = React.createElement
local useState = React.useState
local useEffect = React.useEffect

local player = Players.LocalPlayer
local playerId = player and tostring(player.UserId) or "MockUser"

-- FIX: Increased to 30 seconds. Network replication varies heavily per player.
local TIMEOUT = 30

local function findMailboxPrompt(base: Model): ProximityPrompt?
	local mailbox = base:FindFirstChild("Mailbox")
	if not mailbox then
		return nil
	end

	return mailbox:FindFirstChildWhichIsA("ProximityPrompt", true)
end

local MailboxPrompt = function(props: { Base: CafeTypes.CafeBase })
	local prompt, setPrompt = useState(nil)
	local shown, setShown = useState(false)
	local visible, setVisible = useState(true)
	local playerPhase, setPlayerPhase = useState("mainMenu")
	local currentInput = useInputDevice()

	-- 1. Take the prompt straight off this base (no ProximityPromptService)
	useEffect(function()
		if not props.Base then
			return
		end

		setPrompt(findMailboxPrompt(props.Base))

		local conn = props.Base.DescendantAdded:Connect(function(descendant)
			if descendant:IsA("ProximityPrompt") or (descendant:IsA("Model") and descendant.Name == "Mailbox") then
				local found = findMailboxPrompt(props.Base)
				if found then
					setPrompt(found)
				end
			end
		end)

		return function()
			conn:Disconnect()
			setPrompt(nil)
		end
	end, { props.Base })

	-- 2. Hide the button while a panel is open
	useEffect(function()
		local function selectPanel(state)
			return state.panel
		end
		local unsub = UIState:subscribe(selectPanel, function(panel)
			setVisible(panel == "none")
		end)
		setVisible(selectPanel(UIState:getState()) == "none")
		return unsub
	end, {})

	-- 3. Mirror StationPrompts: only show prompts during the playing phase
	useEffect(function()
		local function selectPhase(state: GlobalState.GlobalState)
			local stats = state.Stats[playerId]
			return stats and stats.PlayerPhase or "mainMenu"
		end
		local unsub = GlobalState:subscribe(selectPhase, setPlayerPhase)
		setPlayerPhase(selectPhase(GlobalState:getState()))
		return unsub
	end, {})

	-- 4. Swap the default proximity UI for the custom screen button
	local activePrompt = prompt and prompt.Parent and prompt or nil
	useEffect(function()
		if not activePrompt then
			return
		end
		activePrompt.Style = Enum.ProximityPromptStyle.Custom
		local conn1 = activePrompt.PromptShown:Connect(function()
			setShown(true)
		end)
		local conn2 = activePrompt.PromptHidden:Connect(function()
			setShown(false)
		end)
		local wasEnabled = activePrompt.Enabled
		activePrompt.Enabled = false
		task.delay(0.1, function()
			if activePrompt.Parent then
				activePrompt.Enabled = wasEnabled
			end
		end)
		return function()
			setShown(false)
			conn1:Disconnect()
			conn2:Disconnect()
		end
	end, { activePrompt })

	local active = playerPhase == "playing"
	local mailbox = props.Base and props.Base:FindFirstChild("Mailbox") or nil

	return e(React.Fragment, {}, {
		PromptButton = e(ScreenPromptButton, {
			ProximityPrompt = prompt,
			Position = UDim2.new(1, -200, 1, -200),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(200, 50),
			Visible = active and visible and shown,
			Image = "rbxassetid://128846321008253",
			HoverScale = true,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(50, 50, 54, 57),
			BackgroundTransparency = 1,
			Triggered = function()
				local ownerId = props.Base:GetAttribute("OwnerId")
				if not ownerId then
					return
				end

				ownerId = tostring(ownerId)
				if ownerId == playerId then
					UIState.toggle("settings")
				else
					UIState.setReportTargetId(ownerId)
					UIState.toggle("profile")
				end
			end,
		}, {
			e(SmallText, {
				Size = UDim2.new(1, 0, 1, 0),
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center,
				Text = prompt and (BuildersIcon.GetPromptText(
					currentInput == "Gamepad" and prompt.GamepadKeyCode or prompt.KeyboardKeyCode,
					currentInput
				) .. " " .. prompt.ActionText) or "",
				RichText = true,
			}),
		}),

		Highlight = mailbox and ReactRoblox.createPortal({
			e("Highlight", {
				Adornee = mailbox,
				Enabled = active and visible and shown,
				FillColor = Color3.new(1, 1, 1),
				FillTransparency = 0.8,
				OutlineColor = Color3.new(),
			}),
		}, props.Base) or nil,
	})
end

-- Renders a mailbox prompt for every plot, so other players' mailboxes can be reported too
local MailboxPrompts = function()
	local bases, setBases = useState({})

	useEffect(function()
		local connections = {}
		local basesModel = workspace:FindFirstChild("Bases")

		local function refresh()
			if not basesModel then
				return
			end

			local list = {}
			for _, base in basesModel:GetChildren() do
				if base:IsA("Model") then
					table.insert(list, base)
				end
			end
			setBases(list)
		end

		local function watchBases(model)
			basesModel = model
			refresh()
			table.insert(connections, model.ChildAdded:Connect(refresh))
			table.insert(connections, model.ChildRemoved:Connect(refresh))
		end

		if basesModel then
			watchBases(basesModel)
		else
			local conn
			conn = workspace.ChildAdded:Connect(function(child)
				if child.Name == "Bases" then
					conn:Disconnect()
					watchBases(child)
				end
			end)
			table.insert(connections, conn)
		end

		return function()
			for _, connection in connections do
				connection:Disconnect()
			end
		end
	end, {})

	local TutorialCompleted, setTutorialCompleted = useState(nil)
	useEffect(function() -- probably theres a better way
		local unsub = GlobalState:subscribe(function(state)
			return state.Stats and state.Stats[playerId]
		end, function(stats)
			if stats and stats.TutorialCompleted then
				setTutorialCompleted(stats.TutorialCompleted)
			end
		end)
		local state = GlobalState:getState()
		setTutorialCompleted(
			state and state.Stats and state.Stats[playerId] and state.Stats[playerId].TutorialCompleted
		)
		return unsub
	end, {})

	if #bases == 0 then
		return nil
	end

	local children = {}
	for _, base in bases do
		table.insert(children, TutorialCompleted and e(MailboxPrompt, { Base = base }))
	end

	return e(React.Fragment, {}, children)
end

local CafeBase = function(props: {})
	useEffect(function()
		local promise = Promise.defer(function(resolve, reject)
			local basesModel = workspace:WaitForChild("Bases")
			local bases = basesModel:GetChildren()

			local found
			local startTime = workspace:GetServerTimeNow()
			local elapsed = 0

			repeat
				for _, base: CafeTypes.CafeBase in bases do
					local ownerId = base:GetAttribute("OwnerId")
					if ownerId == playerId then
						found = base
						return resolve(base)
					end
				end

				if not found then
					task.wait()
					elapsed = workspace:GetServerTimeNow() - startTime
					if elapsed >= TIMEOUT then
						return reject("Get base timeout")
					end
				end
			until found or elapsed >= TIMEOUT

			return reject("Get base timeout")
		end)

		promise
			:andThen(function(resolvedBase)
				-- Wait for the SERVER to replicate the dynamic Part to the Client
				local plotPart = resolvedBase:WaitForChild("Part", TIMEOUT)
				if plotPart then
					-- warn('Set',resolvedBase)
					UIState.setCafeBase(resolvedBase)
				else
					warn("[CafeBase] Timeout waiting for Server to replicate the dynamic Part.", resolvedBase)
				end
			end)
			:catch(function(err)
				warn(`[CafeBase] Failed to resolve base: {err}`)
			end)

		return function()
			promise:cancel()
			UIState.setCafeBase(nil)
		end
	end, {})

	return e(MailboxPrompts)
end

return CafeBase
