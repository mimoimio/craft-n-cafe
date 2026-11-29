-- Shared/ReactComponents/ShopPanel/UpgradeSubTabs.luau
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Packages.React)

local Primitives = ReplicatedStorage.Shared.ReactComponents.ui
local HStack = require(Primitives.HStack)
local SmallButton = require(Primitives.SmallButton)
local SmallText = require(Primitives.SmallText)

local e = React.createElement

local UpgradeSubTabs = {}

UpgradeSubTabs.Tabs = {
	{ id = "cash", label = "Cash" },
	{ id = "ingredients", label = "Ingredients" },
	{ id = "expansion", label = "Expansion" },
}

UpgradeSubTabs.DefaultSubTab = "ingredients"

function UpgradeSubTabs.Component(props: {
	subTab: string,
	mobile: boolean,
	onSelectSubTab: (string) -> (),
})
	local subTabButtons = {}
	for index, tab in ipairs(UpgradeSubTabs.Tabs) do
		local isActive = props.subTab == tab.id
		subTabButtons[tab.id] = e(SmallButton, {
			LayoutOrder = index,
			Size = UDim2.new(0, 0, 0, 32),
			AutomaticSize = Enum.AutomaticSize.X,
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
			[React.Event.Activated] = function()
				props.onSelectSubTab(tab.id)
			end,
		}, {
			e(SmallText, {
				Text = tab.label,
				Size = UDim2.new(1, 0, 1, 0),
				TextSize = props.mobile and (isActive and 15 or 11) or (isActive and 17 or 13),
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center,
				TextTransparency = isActive and 0 or 0.4,
				Thickness = isActive and 3 or nil,
			}),
		})
	end

	return e(HStack, {
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, props.mobile and 28 or 40),
		AutomaticSize = Enum.AutomaticSize.None,
		Spacing = UDim.new(0, 6),
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalFlex = Enum.UIFlexAlignment.None,
		Padding = { All = UDim.new(0, 0) },
		-- BackgroundTransparency = 0,
	}, subTabButtons)
end

return UpgradeSubTabs
