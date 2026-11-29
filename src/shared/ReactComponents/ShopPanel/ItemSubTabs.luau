-- Shared/ReactComponents/ShopPanel/ItemSubTabs.luau
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local React = require(ReplicatedStorage.Packages.React)

local UIState = require(ReplicatedStorage.Shared.producers.UIState)
local Primitives = ReplicatedStorage.Shared.ReactComponents.ui
local HStack = require(Primitives.HStack)
local SmallButton = require(Primitives.SmallButton)
local SmallText = require(Primitives.SmallText)
local ShopTabConfig = require(script.Parent.ShopTabConfig)
local RedDot = require(script.Parent.Parent.RedDot).RedDot

local e = React.createElement

local conn
local function ItemSubTabs(props: {
	mobile: boolean,
	subTab: string,
	categoryHasUnacked: { [string]: boolean }?,
	onSelectSubTab: (string) -> (),
	onClearCategory: ((string) -> ())?,
})
	local subTabButtons = {}
	for index, category in ipairs(ShopTabConfig.getItemSubTabs()) do
		local isActive = props.subTab == category
		local hasUnacked = props.categoryHasUnacked and props.categoryHasUnacked[category] == true
		subTabButtons[category] = e(SmallButton, {
			LayoutOrder = index,
			Size = UDim2.new(1, 0, 0, 32),
			AutomaticSize = Enum.AutomaticSize.None,
			-- AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			Image = "rbxassetid://128846321008253",
			ImageColor3 = not isActive and Color3.new(0.4, 0.4, 0.6) or nil,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(50, 50, 54, 57),
			Rounded = false,
			HoverScale = true,
			Padding = {
				Right = UDim.new(0, 8),
				Left = UDim.new(0, 8),
				All = UDim.new(0, 0),
			},
			ClipsDescendants = false,
			OnMount = function(rbx)
				UIState.setTutorialTarget("ShopSubTab_" .. category, rbx)
				if not rbx then
					return
				end
				if props.onClearCategory then
					rbx.SelectionGained:Connect(function()
						props.onClearCategory(category)
					end)
				end
			end,
			[React.Event.Activated] = function()
				props.onSelectSubTab(category)
				if props.onClearCategory then
					props.onClearCategory(category)
				end
			end,
		}, {
			--   13:39:21.126   ▶ Center: 181.253174, 139.861542 (x126)  -  Edit - RegisterTutorial:50
			--   13:39:45.942   ▶ Center: 276, 30 (x197)  -  Edit - RegisterTutorial:50

			Label = e(SmallText, {
				Text = ShopTabConfig.getCategoryLabel(category),
				TextSize = props.mobile and (isActive and 15 or 11) or (isActive and 17 or 13),
				Size = UDim2.new(1, 0, 1, 0),
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center,
				TextTransparency = isActive and 0 or 0.4,
				Thickness = isActive and 3 or nil,
				AutomaticSize = "None",
				BackgroundTransparency = 1,
				ClipsDescendants = false,
			}, {
				e("Frame", {
					BackgroundTransparency = 1,
					Size = UDim2.new(0, 0, 0, 0),
					AutomaticSize = "None",
					ClipsDescendants = false,
				}, {
					Dot = hasUnacked and e(RedDot, {
						-- Position = UDim2.new(0, 0, 0, 0),
						-- AnchorPoint = Vector2.new(0, 0),
						SizeNum = 26,
					}) or nil,
				}),
			}),
		})
	end

	return e("ScrollingFrame", {
		Size = UDim2.new(1, 0, 0, props.mobile and 32 or 40),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 0,
		ScrollingDirection = Enum.ScrollingDirection.X,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.X,
		Selectable = false,
		ClipsDescendants = false,
		LayoutOrder = 1,
	}, {
		Buttons = e(HStack, {
			Size = UDim2.new(1, 0, 1, 0),
			AutomaticSize = Enum.AutomaticSize.X,
			Spacing = UDim.new(0, props.mobile and 4 or 6),
			VerticalAlignment = Enum.VerticalAlignment.Center,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalFlex = "None",
			BackgroundTransparency = 1,
			ClipsDescendants = false,
			HorizontalFlex = "Fill",
		}, subTabButtons),
	})
end

return ItemSubTabs
