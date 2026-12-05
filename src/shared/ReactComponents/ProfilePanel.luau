-- ProfilePanel.luau
local GroupService = game:GetService("GroupService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Packages.React)
local Mionum = require(ReplicatedStorage.Packages.Mionum)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local Promise = require(ReplicatedStorage.Packages.Promise)
local e = React.createElement
local useState = React.useState
local useSpring = ReactFlow.useSpring

local useBinding = React.useBinding
local useEffect = React.useEffect
local useRef = React.useRef
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local CoffeeModule = require(ReplicatedStorage.Shared.CoffeeModule)
local LevelConfig = require(ReplicatedStorage.Shared.Configs.LevelConfig)
local Types = require(ReplicatedStorage.Shared.Types)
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
local playerId = player and tostring(player.UserId) or "MockUser"

local namecache = {}

local function ProfilePanel(props: {
	OnClose: () -> (),
})
	local toast = useToast()

	local publicProfile: Types.PublicEntity, setPublicProfile = useState(nil)
	local ownerId, setOwnerId = useState(nil)

	useEffect(function()
		local unsub = GlobalState:subscribe(function(state: GlobalState.GlobalState)
			return state.Public[ownerId]
		end, function(playersStats)
			setPublicProfile(playersStats)
		end)
		local state = GlobalState:getState()
		local playersStats = state.Public[ownerId]
		setPublicProfile(playersStats)
		return unsub
	end, { ownerId })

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
			setVisible(panel == "profile")
		end)
		setVisible(UIState:getState().panel == "profile")
		return unsub
	end, {})
	useEffect(function()
		local unsub = UIState:subscribe(function(state)
			return state.reportTargetId
		end, function(ownerId)
			setOwnerId(ownerId)
		end)
		setOwnerId(UIState:getState().reportTargetId)
		return unsub
	end, {})
	local xs, sm, md = useBreakpoint()
	local mobile = xs or sm or md
	local connref = useRef(nil)
	local onmount = React.useCallback(function(rbx: ImageLabel)
		if connref.current then
			connref.current:Disconnect()
		end
		-- connref.current = rbx.Changed:Connect(function(p)
		-- 	warn(rbx[p])
		-- end)
	end, {})
	local name, setname = useState(nil)
	useEffect(function()
		if not ownerId then
			setname(nil)
			return
		end
		local fetchUserName = Promise.defer(function(resolve, reject, onCancel)
			if namecache[ownerId] then
				return resolve(namecache[ownerId])
			end
			local name = game.Players:GetNameFromUserIdAsync(ownerId)
			return resolve(name)
		end)
			:andThen(setname)
			:catch(function(err)
				warn(err)
			end)

		return function()
			fetchUserName:cancel()
		end
	end, { ownerId })
	return e(Panel, {
		Title = name,
		Open = visible,
		Size = mobile and UDim2.fromScale(0.96, 0.92) or UDim2.fromScale(0.9, 0.88),
		Spacing = UDim.new(0, 8),
		Padding = { All = UDim.new(0, 12) },
		BackgroundImage = "rbxassetid://99700456312840",
		SliceCenter = Rect.new(8, 8, 92, 92),
		ScaleType = Enum.ScaleType.Slice,
		BackgroundImageColor3 = Color3.fromRGB(180, 170, 160),
		OpenPosition = UDim2.fromScale(0.5, 0.5),
		HiddenPosition = UDim2.fromScale(0.5, 1.5),
		BackgroundImageTransparency = 0,
		OnClose = function()
			UIState.toggle("none")
		end,
		MaxSize = Vector2.new(mobile and 320 or 600, 600),
		ClipsDescendants = true,
	}, {
		DefaultScrollFrame = e(DefaultScrollFrame, {
			ScrollBarThickness = 4,
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Padding = { All = UDim.new(0, 8) },
			ClipsDescendants = true,
		}, {
			e(VStack, {
				Spacing = UDim.new(0, 12),
				Size = UDim2.new(1, 0, 1, 0),
				AutomaticSize = Enum.AutomaticSize.XY,
				VerticalFlex = Enum.UIFlexAlignment.None,
				HorizontalFlex = Enum.UIFlexAlignment.None,
				ClipsDescendants = true,
			}, {

				Head = e(HStack, {
					Size = UDim2.new(1, 0, 0, 0),
					VerticalFlex = "None",
					AutomaticSize = Enum.AutomaticSize.Y,
					-- BackgroundTransparency = 0.4,
					HorizontalFlex = Enum.UIFlexAlignment.None,
					ClipsDescendants = true,
					Spacing = UDim.new(0, 8),
					BackgroundImage = "rbxassetid://76169596898587",
					SliceCenter = Rect.new(8, 8, 92, 92),
					ScaleType = "Slice",
					VerticalAlignment = Enum.VerticalAlignment.Top,
					Padding = { All = UDim.new(0, 8) },
				}, {

					ImageLabel = e("ImageLabel", {
						Image = `rbxthumb://type=AvatarHeadShot&id={ownerId}&w=150&h=150`,
						Size = UDim2.new(0, mobile and 80 or 150, 0, mobile and 80 or 150),
						BackgroundTransparency = 0.2,
						AutomaticSize = Enum.AutomaticSize.None,
						ref = onmount,
						SizeConstraint = Enum.SizeConstraint.RelativeXX,
						LayoutOrder = 1,
					}, {
						UICorner = e("UICorner", { CornerRadius = UDim.new(1, 0) }),
					}),
					e(HStack, {
						LayoutOrder = 2,
						Size = UDim2.new(0, 0, 0, mobile and 80 or 150),
						AutomaticSize = Enum.AutomaticSize.XY,
						FlexMode = "Fill",
						VerticalAlignment = Enum.VerticalAlignment.Center,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						HorizontalFlex = "Fill",
						VerticalFlex = "Fill",
						-- BackgroundTransparency = 0,
						Spacing = UDim.new(0, 6),
						Padding = { All = UDim.new(0, 0) },
					}, {
						e("UIFlexItem", {
							FlexMode = "Fill",
							ItemLineAlignment = Enum.ItemLineAlignment.Center,
						}),
						e(HStack, {
							Size = UDim2.new(1, 0, 0, 0),
							VerticalFlex = "None",
							AutomaticSize = Enum.AutomaticSize.Y,
							-- BackgroundTransparency = 0.4,
							HorizontalFlex = Enum.UIFlexAlignment.None,
							ClipsDescendants = false,
							Spacing = UDim.new(0, 8),
							LayoutOrder = 2,
							BackgroundImage = "rbxassetid://76169596898587",
							SliceCenter = Rect.new(8, 8, 92, 92),
							ScaleType = "Slice",
							VerticalAlignment = Enum.VerticalAlignment.Top,
							Padding = { All = UDim.new(0, 8) },
						}, {

							e(VStack, {
								LayoutOrder = 2,
								-- Size = UDim2.new(0, 0, 0, mobile and 80 or 150),
								AutomaticSize = Enum.AutomaticSize.XY,
								FlexMode = "Fill",
								VerticalAlignment = Enum.VerticalAlignment.Center,
								HorizontalAlignment = Enum.HorizontalAlignment.Center,
								HorizontalFlex = "None",
								VerticalFlex = "Fill",
								-- BackgroundTransparency = 0,
								Spacing = UDim.new(0, 6),
								Padding = { All = UDim.new(0, 0) },
							}, {
								e(HStack, {
									Size = UDim2.new(1, 0, 0, 0),
									AutomaticSize = Enum.AutomaticSize.Y,
									-- BackgroundTransparency = 0.4,
									HorizontalFlex = Enum.UIFlexAlignment.None,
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
									ImageLabel = e("ImageLabel", {
										Image = `rbxassetid://15402964203`,
										Size = UDim2.new(0, mobile and 32 or 40, 0, mobile and 32 or 40),
										BackgroundTransparency = 1,
										AutomaticSize = Enum.AutomaticSize.None,
										ref = onmount,
										SizeConstraint = Enum.SizeConstraint.RelativeXX,
										LayoutOrder = 1,
									}, {}),
									e(SmallText, {
										Text = `{Mionum.new(
											publicProfile
													and publicProfile.EXP
													and LevelConfig.GetLevel(publicProfile.EXP)
												or 0
										):toString()}`,
										TextYAlignment = Enum.TextYAlignment.Center,
										TextXAlignment = Enum.TextXAlignment.Center,
										Size = UDim2.new(0, 0, 0, 0),
									}),
								}),
								e(SmallText, {
									Text = `Lvl`,
									LayoutOrder = 2,
									Size = UDim2.new(1, 0, 0, 0),
									TextYAlignment = Enum.TextYAlignment.Center,
									TextXAlignment = Enum.TextXAlignment.Center,
									TextSize = mobile and 18 or 22,
									TextWrapped = true,
								}, {}),
							}),
						}),
						e(HStack, {
							Size = UDim2.new(1, 0, 0, 0),
							VerticalFlex = "None",
							AutomaticSize = Enum.AutomaticSize.Y,
							-- BackgroundTransparency = 0.4,
							HorizontalFlex = Enum.UIFlexAlignment.None,
							ClipsDescendants = false,
							Spacing = UDim.new(0, 8),
							LayoutOrder = 2,
							BackgroundImage = "rbxassetid://76169596898587",
							SliceCenter = Rect.new(8, 8, 92, 92),
							ScaleType = "Slice",
							VerticalAlignment = Enum.VerticalAlignment.Top,
							Padding = { All = UDim.new(0, 8) },
						}, {

							e(VStack, {
								LayoutOrder = 2,
								-- Size = UDim2.new(0, 0, 0, mobile and 80 or 150),
								AutomaticSize = Enum.AutomaticSize.XY,
								FlexMode = "Fill",
								VerticalAlignment = Enum.VerticalAlignment.Center,
								HorizontalAlignment = Enum.HorizontalAlignment.Center,
								HorizontalFlex = "None",
								VerticalFlex = "Fill",
								-- BackgroundTransparency = 0,
								Spacing = UDim.new(0, 6),
								Padding = { All = UDim.new(0, 0) },
							}, {
								e(HStack, {
									Size = UDim2.new(1, 0, 0, 0),
									AutomaticSize = Enum.AutomaticSize.Y,
									-- BackgroundTransparency = 0.4,
									HorizontalFlex = Enum.UIFlexAlignment.None,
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
									ImageLabel = e("ImageLabel", {
										Image = `rbxassetid://15402858705`,
										Size = UDim2.new(0, mobile and 32 or 40, 0, mobile and 32 or 40),
										BackgroundTransparency = 1,
										AutomaticSize = Enum.AutomaticSize.None,
										ref = onmount,
										SizeConstraint = Enum.SizeConstraint.RelativeXX,
										LayoutOrder = 1,
									}, {}),
									e(SmallText, {
										Text = `{Mionum.new(publicProfile and publicProfile.Cash or 0):toString()}`,
										TextYAlignment = Enum.TextYAlignment.Center,
										TextXAlignment = Enum.TextXAlignment.Center,
										Size = UDim2.new(0, 0, 0, 0),
									}),
								}),
								e(SmallText, {
									Text = `Cash`,
									LayoutOrder = 2,
									Size = UDim2.new(1, 0, 0, 0),
									TextYAlignment = Enum.TextYAlignment.Center,
									TextXAlignment = Enum.TextXAlignment.Center,
									TextSize = mobile and 18 or 22,
									TextWrapped = true,
								}, {}),
							}),
						}),
					}),
				}),
				Perfect = e(HStack, {
					Size = UDim2.new(1, 0, 0, 0),
					VerticalFlex = "None",
					AutomaticSize = Enum.AutomaticSize.Y,
					-- BackgroundTransparency = 0.4,
					HorizontalFlex = Enum.UIFlexAlignment.None,
					ClipsDescendants = false,
					Spacing = UDim.new(0, 8),
					LayoutOrder = 2,
					BackgroundImage = "rbxassetid://76169596898587",
					SliceCenter = Rect.new(8, 8, 92, 92),
					ScaleType = "Slice",
					VerticalAlignment = Enum.VerticalAlignment.Top,
					Padding = { All = UDim.new(0, 8) },
				}, {

					e(VStack, {
						LayoutOrder = 2,
						-- Size = UDim2.new(0, 0, 0, mobile and 80 or 150),
						AutomaticSize = Enum.AutomaticSize.XY,
						FlexMode = "Fill",
						VerticalAlignment = Enum.VerticalAlignment.Center,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						HorizontalFlex = "None",
						VerticalFlex = "Fill",
						-- BackgroundTransparency = 0,
						Spacing = UDim.new(0, 6),
						Padding = { All = UDim.new(0, 0) },
					}, {
						e(HStack, {
							Size = UDim2.new(1, 0, 0, 0),
							AutomaticSize = Enum.AutomaticSize.Y,
							-- BackgroundTransparency = 0.4,
							HorizontalFlex = Enum.UIFlexAlignment.None,
							VerticalFlex = "Fill",
							ClipsDescendants = true,
							Spacing = UDim.new(0, 8),
							BackgroundImage = "rbxassetid://76169596898587",
							SliceCenter = Rect.new(8, 8, 92, 92),
							ScaleType = "Slice",
							HorizontalAlignment = Enum.HorizontalAlignment.Center,
							VerticalAlignment = Enum.VerticalAlignment.Top,
							Padding = { All = UDim.new(0, 8) },
						}, {
							ImageLabel = e("ImageLabel", {
								Image = `rbxassetid://15403047368`,
								Size = UDim2.new(0, mobile and 32 or 40, 0, mobile and 32 or 40),
								BackgroundTransparency = 1,
								AutomaticSize = Enum.AutomaticSize.None,
								ref = onmount,
								SizeConstraint = Enum.SizeConstraint.RelativeXX,
								LayoutOrder = 1,
							}, {
								e("UIFlexItem", { FlexMode = "None" }),
							}),
							e(SmallText, {
								Text = `{Mionum.new(publicProfile and publicProfile.PerfectCupsServed or 0):toString()}`,
								TextYAlignment = Enum.TextYAlignment.Center,
								TextXAlignment = Enum.TextXAlignment.Center,
								Size = UDim2.new(0, 0, 0, 0),
							}),
						}),
						e(SmallText, {
							Text = `Perfect cups served`,
							LayoutOrder = 2,
							Size = UDim2.new(1, 0, 0, 0),
							TextYAlignment = Enum.TextYAlignment.Center,
							TextXAlignment = Enum.TextXAlignment.Center,
							TextSize = mobile and 18 or 22,
							TextWrapped = true,
						}, {}),
					}),
				}),
				Customers = e(HStack, {
					Size = UDim2.new(1, 0, 0, 0),
					VerticalFlex = "None",
					AutomaticSize = Enum.AutomaticSize.Y,
					-- BackgroundTransparency = 0.4,
					HorizontalFlex = Enum.UIFlexAlignment.None,
					ClipsDescendants = true,
					Spacing = UDim.new(0, 8),
					LayoutOrder = 2,
					BackgroundImage = "rbxassetid://76169596898587",
					SliceCenter = Rect.new(8, 8, 92, 92),
					ScaleType = "Slice",
					VerticalAlignment = Enum.VerticalAlignment.Top,
					Padding = { All = UDim.new(0, 8) },
				}, {

					e(VStack, {
						LayoutOrder = 2,
						-- Size = UDim2.new(0, 0, 0, mobile and 80 or 150),
						AutomaticSize = Enum.AutomaticSize.XY,
						FlexMode = "Fill",
						VerticalAlignment = Enum.VerticalAlignment.Center,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						HorizontalFlex = "None",
						VerticalFlex = "Fill",
						-- BackgroundTransparency = 0,
						Spacing = UDim.new(0, 6),
						Padding = { All = UDim.new(0, 0) },
					}, {
						e(HStack, {
							Size = UDim2.new(1, 0, 0, 0),
							AutomaticSize = Enum.AutomaticSize.Y,
							-- BackgroundTransparency = 0.4,
							HorizontalFlex = Enum.UIFlexAlignment.None,
							VerticalFlex = "Fill",
							ClipsDescendants = true,
							Spacing = UDim.new(0, 8),
							BackgroundImage = "rbxassetid://76169596898587",
							SliceCenter = Rect.new(8, 8, 92, 92),
							ScaleType = "Slice",
							HorizontalAlignment = Enum.HorizontalAlignment.Center,
							VerticalAlignment = Enum.VerticalAlignment.Top,
							Padding = { All = UDim.new(0, 8) },
						}, {
							ImageLabel = e("ImageLabel", {
								Image = `rbxassetid://17368071983`,
								Size = UDim2.new(0, mobile and 32 or 40, 0, mobile and 32 or 40),
								BackgroundTransparency = 1,
								AutomaticSize = Enum.AutomaticSize.None,
								ref = onmount,
								SizeConstraint = Enum.SizeConstraint.RelativeXX,
								LayoutOrder = 1,
							}, {
								e("UIFlexItem", { FlexMode = "None" }),
								UICorner = e("UICorner", { CornerRadius = UDim.new(1, 0) }),
							}),
							e(SmallText, {
								Text = `{Mionum.new(publicProfile and publicProfile.PlayerCustomersServed or 0)
									:toString()}`,
								TextYAlignment = Enum.TextYAlignment.Center,
								TextXAlignment = Enum.TextXAlignment.Center,
								Size = UDim2.new(0, 0, 0, 0),
							}),
						}),
						e(SmallText, {
							Text = `Customers Served by {name}`,
							LayoutOrder = 2,
							Size = UDim2.new(1, 0, 0, 0),
							TextYAlignment = Enum.TextYAlignment.Center,
							TextXAlignment = Enum.TextXAlignment.Center,
							TextSize = mobile and 18 or 22,
							TextWrapped = true,
						}, {}),
					}),
				}),
				d = e(SmallButton, {
					[React.Event.Activated] = function()
						UIState.toggle("reportMenu")
					end,
					Text = "huh",
					Image = "rbxassetid://128846321008253",
					ImageColor3 = Color3.new(1, 0.4, 0.4),
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(50, 50, 54, 57),
					Rounded = false,
					BackgroundTransparency = 1,
					Padding = {
						-- All = UDim.new(0, 0),
						Right = UDim.new(0, 12),
						Left = UDim.new(0, 12),
					},
					LayoutOrder = 5,
				}, {
					e("UIFlexItem", {
						FlexMode = "None",
					}),

					e(SmallText, {
						Text = `Report Player's Base`,
						LayoutOrder = 2,
						Size = UDim2.new(1, 0, 1, 0),
						TextYAlignment = Enum.TextYAlignment.Center,
						TextXAlignment = Enum.TextXAlignment.Center,
						TextSize = mobile and 10 or 12,
						TextWrapped = true,
					}, {}),
				}),

				-- e(VStack, {
				-- 	Size = UDim2.new(0, 0, 0, 0),
				-- 	AutomaticSize = Enum.AutomaticSize.XY,
				-- 	LayoutOrder = 50,
				-- 	Padding = { All = UDim.new(0, 24) },
				-- 	Spacing = UDim.new(0, 24),
				-- }, {
				-- 	e(SmallText, {
				-- 		TextWrapped = true,
				-- 		Text = "Have any feedbacks, suggestions, or anything to say? Feel free to",
				-- 		TextXAlignment = "Center",
				-- 	}),
				-- 	Feedback = e(SmallButton, {
				-- 		LayoutOrder = 2,
				-- 		Image = "rbxassetid://128846321008253",
				-- 		HoverScale = true,
				-- 		ScaleType = Enum.ScaleType.Slice,
				-- 		SliceCenter = Rect.new(50, 50, 54, 57),
				-- 		Text = "Send Feedback",
				-- 		MinTextSize = 14,
				-- 		BackgroundTransparency = 1,
				-- 		ImageColor3 = Color3.new(0, 1, 0),
				-- 		[React.Event.Activated] = requestFeedback,
				-- 		Rounded = false,
				-- 	}, {
				-- 		e(SmallText, {
				-- 			TextWrapped = true,
				-- 			Size = UDim2.new(1, 0, 1, 0),
				-- 			Text = "Send Feedback",
				-- 			TextXAlignment = "Center",
				-- 			TextYAlignment = "Center",
				-- 		}),
				-- 	}),
				-- }),
			}),
		}),
	})
end

return ProfilePanel
