-- SettingsPanel.luau
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Packages.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local e = React.createElement
local useState = React.useState
local useSpring = ReactFlow.useSpring

local useBinding = React.useBinding
local useEffect = React.useEffect
local useRef = React.useRef
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local CoffeeModule = require(ReplicatedStorage.Shared.CoffeeModule)
local GlobalState = require(ReplicatedStorage.Shared.producers.GlobalState)
local UIState = require(ReplicatedStorage.Shared.producers.UIState)
local GroupRewardConfig = require(ReplicatedStorage.Shared.Configs.GroupRewardConfig)
local FeedbackPromptController = require(ReplicatedStorage.Shared.Controllers.FeedbackPromptController)

-- Require the controllers so UI can update them directly
local MusicController = require(ReplicatedStorage.Shared.Controllers.MusicController)
local SoundController = require(ReplicatedStorage.Shared.Controllers.SoundController)

local Primitives = ReplicatedStorage.Shared.ReactComponents.ui
local DefaultScrollFrame = require(script.Parent.DefaultScrollFrame)
local Toasts = require(script.Parent.Toasts)
local useToast = Toasts.useToast
local Panel = require(Primitives.Panel)
local SmallButton = require(Primitives.SmallButton)
local SmallText = require(Primitives.SmallText)
local VStack = require(Primitives.VStack)
local HStack = require(Primitives.HStack)
local useBreakpoint = require(script.Parent.Parent.Hooks.useBreakpoint)
local Slider = require(Primitives.Slider)

local player = game:GetService("Players").LocalPlayer
local RunService = game:GetService("RunService")
local playerId = player and tostring(player.UserId) or "MockUser"

local function GroupRewards(props: {
	OnClose: () -> (),
})
	local toast = useToast()

	local stats, setStats = useState(nil)

	useEffect(function()
		local unsub = GlobalState:subscribe(function(state: GlobalState.GlobalState)
			return state.Stats[playerId]
		end, function(playersStats)
			setStats(playersStats)
		end)
		local state = GlobalState:getState()
		local playersStats = state.Stats[playerId]
		if playersStats then
			setStats(playersStats)
		end
		return unsub
	end, {})

	local function claimGroupReward()
		if stats and stats.GroupRewardClaimed then
			toast.open("Group reward already claimed.", 3)
			return
		end

		task.spawn(function()
			local ok, isInGroup = pcall(function()
				return player:IsInGroupAsync(GroupRewardConfig.GroupId)
			end)

			if not ok then
				toast.open("Could not check group membership. Try again.", 3, Color3.fromRGB(255, 90, 90))
				return
			end

			if not isInGroup then
				toast.open("Like the game and join the group first, then claim your reward.", 4)
				return
			end

			local claimedOk, claimed = pcall(function()
				return Remotes.ClaimGroupReward:InvokeServer()
			end)

			if claimedOk and claimed then
				toast.open(`Group reward claimed! +{GroupRewardConfig.Cash} cash`, 4, Color3.fromRGB(255, 211, 110))
			else
				toast.open("Could not claim the group reward. Try again later.", 4, Color3.fromRGB(255, 90, 90))
			end
		end)
	end

	local function requestFeedback()
		local started = FeedbackPromptController.request()
		if not started and FeedbackPromptController.isStudio() then
			toast.open("Feedback is only available in the published game.", 4)
		end
	end

	local position, setPosition = useSpring({
		start = -1,
		target = -1,
		speed = 1,
		damper = 1,
	})

	local visible, setVisible = useState(false)
	useEffect(function()
		if visible then
			setPosition({ target = 0, speed = 30, damper = 0.6 })
		else
			setPosition({ target = -1, speed = 30, damper = 0.6 })
		end
	end, { visible })
	useEffect(function()
		local unsub = UIState:subscribe(function(state)
			return state.panel
		end, function(panel)
			setVisible(panel == "group")
		end)
		setVisible(UIState:getState().panel == "group")
		return unsub
	end, {})
	local xs, sm, md = useBreakpoint()
	local mobile = xs or sm or md
	local stepBinding, setStepBinding = React.useBinding(0)

	React.useEffect(function()
		local conn = RunService.Heartbeat:Connect(function()
			local currentStep = (workspace:GetServerTimeNow() * 100)
			setStepBinding(currentStep)
		end)

		return function()
			conn:Disconnect()
		end
	end, {})

	local function stepRow(order: number, text: string)
		return e(HStack, {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			HorizontalFlex = Enum.UIFlexAlignment.None,
			VerticalFlex = Enum.UIFlexAlignment.None,
			Spacing = UDim.new(0, 10),
			LayoutOrder = order,
		}, {
			e("Frame", {
				LayoutOrder = 1,
				Size = UDim2.fromOffset(26, 26),
				BackgroundColor3 = Color3.fromRGB(255, 211, 110),
				BackgroundTransparency = 0.15,
				BorderSizePixel = 0,
			}, {
				e("UICorner", { CornerRadius = UDim.new(1, 0) }),
				e("TextLabel", {
					Text = tostring(order),
					Font = Enum.Font.FredokaOne,
					TextSize = 16,
					TextColor3 = Color3.fromRGB(80, 55, 20),
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 1),
				}),
			}),
			e(SmallText, {
				LayoutOrder = 2,
				Text = text,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
			}),
		})
	end

	return e(Panel, {
		Title = "Free Rewards!",
		Open = visible,
		Size = mobile and UDim2.fromScale(0.96, 0.92) or UDim2.fromScale(0.9, 0.88),
		Spacing = UDim.new(0, 8),
		Padding = { All = UDim.new(0, 12) },
		ScaleType = Enum.ScaleType.Slice,

		BackgroundImage = "rbxassetid://99700456312840",
		SliceCenter = Rect.new(8, 8, 92, 92),
		-- BackgroundImage = "rbxassetid://136108798032529",
		-- SliceCenter = Rect.new(140, 150, 142, 152),

		-- BackgroundImage = "rbxassetid://120520009441669",

		BackgroundImageColor3 = Color3.fromRGB(180, 170, 160),
		OpenPosition = UDim2.fromScale(0.5, 0.5),
		HiddenPosition = UDim2.fromScale(0.5, 1.5),
		BackgroundImageTransparency = 0.15,
		OnClose = function()
			UIState.toggle("none")
		end,
		MaxSize = Vector2.new(mobile and 600 or 720, 600),
		HorizontalFlex = Enum.UIFlexAlignment.None,
		VerticalFlex = Enum.UIFlexAlignment.None,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
	}, {
		e(HStack, {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			HorizontalFlex = Enum.UIFlexAlignment.Fill,
			VerticalFlex = "Fill",
			ClipsDescendants = false,
			Spacing = UDim.new(0, 8),
			BackgroundImage = "rbxassetid://76169596898587",
			SliceCenter = Rect.new(8, 8, 92, 92),
			ScaleType = "Slice",
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			Padding = { All = UDim.new(0, 8) },
		}, {
			e("Frame", {
				-- BackgroundTransparency = 1,
				Position = UDim2.new(0.5, 0, 0.5, 0),
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0.5, 0.5),
			}, {
				e("ImageLabel", {
					Image = "rbxassetid://79369083399182",
					Size = UDim2.new(0, mobile and 300 or 600, 0, mobile and 300 or 600),
					BackgroundTransparency = 1,
					ImageColor3 = Color3.new(1, 1, 1),
					LayoutOrder = 2,
					Position = UDim2.new(0.5, 0, 0.5, 0),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Rotation = stepBinding:map(function(n)
						return n % 360
					end),
				}),
				e("ImageLabel", {
					Image = "rbxassetid://85744869465341",
					Size = UDim2.new(0, mobile and 250 or 500, 0, mobile and 250 or 500),
					BackgroundTransparency = 1,
					ImageColor3 = Color3.new(1, 1, 0),
					LayoutOrder = 2,
					Position = UDim2.new(0.5, 0, 0.5, 0),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Rotation = stepBinding:map(function(n)
						return n / 3 % 360
					end),
				}),
				e("ImageLabel", {
					Image = "rbxassetid://92007471074094",
					Size = UDim2.new(
						mobile and 0.5 or 0,
						mobile and 20 or 300,
						mobile and 0.5 or 0,
						mobile and 20 or 300
					),
					SizeConstraint = Enum.SizeConstraint.RelativeXX,
					BackgroundTransparency = 1,
					LayoutOrder = 1,
					Position = UDim2.new(0.5, 0, 0.5, 0),
					AnchorPoint = Vector2.new(0.5, 0.5),
				}, { e("UICorner", { CornerRadius = UDim.new(0, 12) }) }),
			}),
			e(VStack, {
				ZIndex = 2,
				Spacing = UDim.new(0, 12),
				Size = UDim2.new(0, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.XY,
				VerticalFlex = Enum.UIFlexAlignment.None,
				HorizontalFlex = Enum.UIFlexAlignment.None,
			}, {
				e(VStack, {
					LayoutOrder = 1,
					VerticalFlex = Enum.UIFlexAlignment.None,
					HorizontalFlex = Enum.UIFlexAlignment.None,
					Size = UDim2.new(0, 0, 0, 0),
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					AutomaticSize = Enum.AutomaticSize.XY,
					Spacing = UDim.new(0, 14),
				}, {

					e(SmallText, {
						Text = "Mio's Cafe Group",
						TextXAlignment = Enum.TextXAlignment.Center,
						TextYAlignment = Enum.TextYAlignment.Center,
						LayoutOrder = 2,
					}),
					e(VStack, {
						LayoutOrder = 3,
						Size = UDim2.new(0, mobile and 240 or 320, 0, 0),
						AutomaticSize = Enum.AutomaticSize.Y,
						HorizontalAlignment = Enum.HorizontalAlignment.Left,
						HorizontalFlex = Enum.UIFlexAlignment.None,
						VerticalFlex = Enum.UIFlexAlignment.None,
						Spacing = UDim.new(0, 8),
					}, {
						stepRow(1, "Like the game"),
						stepRow(2, "Join the group"),
						stepRow(3, "Claim your reward"),
					}),
					e(HStack, {
						LayoutOrder = 4,
						Size = UDim2.new(0, 0, 0, 0),
						AutomaticSize = Enum.AutomaticSize.XY,
						HorizontalFlex = Enum.UIFlexAlignment.None,
						VerticalFlex = Enum.UIFlexAlignment.None,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						Spacing = UDim.new(0, 6),
						Visible = not (stats and stats.GroupRewardClaimed),
					}, {
						e(SmallText, {
							LayoutOrder = 1,
							Text = `Reward: +{GroupRewardConfig.Cash}`,
							TextXAlignment = Enum.TextXAlignment.Center,
							TextYAlignment = Enum.TextYAlignment.Center,
						}),
						e("ImageLabel", {
							Image = "rbxassetid://15402844695",
							Size = UDim2.new(0, mobile and 28 or 36, 0, mobile and 28 or 36),
							BackgroundTransparency = 1,
							LayoutOrder = 2,
						}),
					}),
					e(SmallButton, {
						Size = UDim2.new(0, mobile and 110 or 150, 0, 40),
						AutomaticSize = Enum.AutomaticSize.None,
						BackgroundTransparency = 1,
						Image = "rbxassetid://128846321008253",
						HoverScale = true,
						ScaleType = Enum.ScaleType.Slice,
						SliceCenter = Rect.new(50, 50, 54, 57),
						LayoutOrder = 5,
						Rounded = false,
						[React.Event.Activated] = claimGroupReward,
					}, {
						e(HStack, {
							VerticalFlex = "Fill",
							Size = UDim2.new(1, 0, 1, 0),
							HorizontalFlex = "Fill",
						}, {
							e(SmallText, {
								Text = stats and stats.GroupRewardClaimed and "Reward Claimed" or "Claim Reward",
								TextXAlignment = Enum.TextXAlignment.Center,
								TextYAlignment = Enum.TextYAlignment.Center,
							}),
						}),
					}),
				}),
			}),
		}),
	})
end

return GroupRewards
