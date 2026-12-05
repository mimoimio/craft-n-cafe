-- GeneralHud.story.luau
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local UserInputService = game:GetService("UserInputService")
local React = require(ReplicatedStorage.Packages.React)
local e = React.createElement
local useState = React.useState
local useEffect = React.useEffect
local ReactRoblox = require(ReplicatedStorage.Packages.ReactRoblox)

local GlobalState = require(ReplicatedStorage.Shared.producers.GlobalState)
local UIState = require(ReplicatedStorage.Shared.producers.UIState)
local Grid = require(ReplicatedStorage.Shared.Grid)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local PlaceablesModule = require(ReplicatedStorage.Shared.PlaceablesModule)
local ViewportController = require(ReplicatedStorage.Shared.Controllers.ViewportController)
local Main = require(ReplicatedStorage.Shared.ReactComponents.Main)
local App = require(ReplicatedStorage.Shared.ReactComponents.App)
local PlotConfig = require(ReplicatedStorage.Shared.Configs.PlotConfig:Clone())

local VStack = require(ReplicatedStorage.Shared.ReactComponents.ui.VStack)
local SmallButton = require(ReplicatedStorage.Shared.ReactComponents.ui.SmallButton)

local InputAdapter = require(ReplicatedStorage.Shared.Controllers.InputAdapter)

local CafeRenderingService = require(ServerScriptService.Server.Services.CafeRenderingService)

local function getPlot()
	PlotConfig.FirstPlot.plotSize = 32
	return PlotConfig.FirstPlot
end

local function StoryApp(props: {})
	local textBox: TextBox, setTextBox = useState(nil)
	useEffect(function()
		if not textBox then
			return
		end
		local conn = textBox:GetPropertyChangedSignal("Text"):Connect(function()
			local value = textBox.Text
			local numberValue: number = tonumber(value)
			if not numberValue then
				return
			end
			GlobalState._addExp("MockUser", 0, numberValue)
		end)

		return function()
			conn:Disconnect()
		end
	end, { textBox })
	return e(React.Fragment, nil, {
		ProfilePanel = e(require(ReplicatedStorage.Shared.ReactComponents.RedDot).RedDotProvider, nil, {
			e(require(ReplicatedStorage.Shared.ReactComponents.ProfilePanel)),
			e(require(ReplicatedStorage.Shared.ReactComponents.ReportPanel)),
		}),
		GroupRewards = e(
			require(ReplicatedStorage.Shared.ReactComponents.RedDot).RedDotProvider,
			nil,
			{ e(require(ReplicatedStorage.Shared.ReactComponents.GroupRewards)) }
		),
		e(require(ReplicatedStorage.Shared.ReactComponents.ConsoleApp)),
		e(VStack, {
			Size = UDim2.new(0, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.XY,
		}, {

			-- LevelSetter = e("TextBox", {
			-- 	Text = "5",
			-- 	Size = UDim2.new(0, 200, 0, 50),
			-- 	ref = setTextBox,
			-- }),
			-- e(SmallButton, {
			-- 	Text = "console",
			-- 	[React.Event.Activated] = function()
			-- 		UIState.toggle("admin")
			-- 	end,
			-- }),
			-- e(SmallButton, {
			-- 	Text = "settings",
			-- 	[React.Event.Activated] = function()
			-- 		UIState.toggle("settings")
			-- 	end,
			-- }),
			e(SmallButton, {
				Text = "profile",
				[React.Event.Activated] = function()
					UIState.toggle("profile")
				end,
			}),
			e(SmallButton, {
				Text = "toggle target someone",
				[React.Event.Activated] = function()
					UIState.setReportTargetId(not UIState:getState().reportTargetId and "1" or nil)
					-- UIState.setReportTargetId(not UIState:getState().reportTargetId and "5470482596" or nil)
				end,
			}),
		}),
	})
end
local function story(frame: Frame)
	local inventory = {}
	for i, config in PlaceablesModule.Array do
		inventory[config.Id] = math.min(32, config.MaxAllowed)
	end
	UIState.toggle("profile")
	GlobalState.startPlayerSession("MockUser", {
		Plot = getPlot(),
		Stats = { EXP = 44, Level = 4, Cash = 500000 },
		Inventory = inventory,

		Ingredients = {},
		Customers = {},
		Workers = {},
		Cups = {},
		DiscoveredDrinks = {},
	})
	for i = 1, 5 do
		GlobalState.startPlayerSession(tostring(i), {
			Plot = getPlot(),
			Stats = {
				EXP = 19999,
				Level = 19999,
				Cash = 500000,
				TutorialCompleted = false,
				CafeOpen = true,
				PlayerPhase = "playing",
			},
			Inventory = inventory,
			Ingredients = {},
			Customers = {},
			Workers = {},
			Cups = {},
		})
		GlobalState.expandPlot(tostring(i), {
			newSize = 72,
			cost = 0,
		})
	end
	local root = ReactRoblox.createRoot(frame)
	root:render(e(StoryApp))
	ViewportController.initialize()
	local ShopService = require(ServerScriptService.Server.Services.ShopService)
	ShopService.initialize()

	return function()
		ShopService.cleanup()
		root:unmount()
		ViewportController.cleanup()
		GlobalState:resetState()
		UIState:resetState()
	end
end

return story
