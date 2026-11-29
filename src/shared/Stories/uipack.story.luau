-- GeneralHud.story.luau
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local UserInputService = game:GetService("UserInputService")
local React = require(ReplicatedStorage.Packages.React)
local e = React.createElement
local ReactRoblox = require(ReplicatedStorage.Packages.ReactRoblox)

local GlobalState = require(ReplicatedStorage.Shared.producers.GlobalState)
local UIState = require(ReplicatedStorage.Shared.producers.UIState)
local Grid = require(ReplicatedStorage.Shared.Grid)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local ViewportController = require(ReplicatedStorage.Shared.Controllers.ViewportController)
local Main = require(ReplicatedStorage.Shared.ReactComponents.Main)
local scoregui = require(ReplicatedStorage.Shared.ReactComponents.scoregui)
local App = require(ReplicatedStorage.Shared.ReactComponents.App)
local HStack = require(ReplicatedStorage.Shared.ReactComponents.ui.HStack)
local SmallButton = require(ReplicatedStorage.Shared.ReactComponents.ui.SmallButton)
local SmallText = require(ReplicatedStorage.Shared.ReactComponents.ui.SmallText)
local PlotConfig = require(ReplicatedStorage.Shared.Configs.PlotConfig:Clone())

local InputAdapter = require(ReplicatedStorage.Shared.Controllers.InputAdapter)
local uipack: { Instance } = workspace.Asprekt_UI_Essentials_Free:GetDescendants()

local UIButton = function(props: { Name: string })
	return e(SmallButton, {
		HoverScale = true,
		Position = UDim2.new(0.5, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.new(0, 60, 0, 60),
		Image = props.Instance.Image,
		[React.Event.Activated] = function()
			game:GetService("Selection"):Set({ props.Instance })
		end,
	}, {
		e(SmallText, {
			Text = props.Name,
			Position = UDim2.new(0.5, 0, 1, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
		}),
	})
end
local function story(frame: Frame)
	local root = ReactRoblox.createRoot(frame)
	root:render(e("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
	}, {
		e(function()
			local children = {}
			local ids = {}
			for i, imageLabel: ImageLabel in uipack do
				if not imageLabel:IsA("ImageLabel") then
					continue
				end
				if ids[imageLabel.Image] then
					table.insert(ids[imageLabel.Image], imageLabel)
				else
					ids[imageLabel.Image] = {
						imageLabel,
					}
				end
			end

			for id, t: { Instance } in ids do
				children[id] = e("Frame", {
					Size = UDim2.new(0, 60, 0, 60),
					BackgroundTransparency = 1,
				}, {
					e(UIButton, {
						Name = t[1].Name,
						Instance = t[1],
					}),
				})
			end
			return e(HStack, {
				LayoutOrder = 1,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.XY,
				Wraps = true,
				Spacing = UDim.new(0, 8),
				BackgroundTransparency = 1,
				VerticalAlignment = Enum.VerticalAlignment.Top,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalFlex = "None",
				HorizontalFlex = "None",
				Padding = { All = UDim.new(0, 12) },
			}, children)
		end),
	}))

	return function()
		root:unmount()
		ViewportController.cleanup()
		GlobalState:resetState()
		UIState:resetState()
	end
end

return story
