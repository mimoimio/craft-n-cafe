-- Shared/ReactComponents/BuildPanel/ItemSubTabs.luau
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Packages.React)

local UIState = require(ReplicatedStorage.Shared.producers.UIState)
local PlaceablesModule = require(ReplicatedStorage.Shared.PlaceablesModule)
local Primitives = ReplicatedStorage.Shared.ReactComponents.ui
local VStack = require(Primitives.VStack)
local HStack = require(Primitives.HStack)
local SmallButton = require(Primitives.SmallButton)
local SmallText = require(Primitives.SmallText)

local e = React.createElement

local CategoryLabels = {
	Station = "Stations",
	Cashier = "Registers",
	Furniture = "Furniture",
	Seat = "Seats",
	Wall = "Walls",
	Floor = "Floors",
	Roof = "Roofs",
	Decoration = "Decor",
}

local COLUMNS = 5
local ROW_HEIGHT_MOBILE = 32
local ROW_HEIGHT_DESKTOP = 40
local ROW_SPACING = 6

-- Build a stable sub-tab order from the config array (first appearance wins).
local subTabs = { "All" }
do
	local seen = { All = true }
	for _, config in ipairs(PlaceablesModule.Array) do
		local category = config.Category
		if category and not seen[category] then
			seen[category] = true
			table.insert(subTabs, category)
		end
	end
end

local function getRowHeight(mobile: boolean): number
	return mobile and ROW_HEIGHT_MOBILE or ROW_HEIGHT_DESKTOP
end

local function getSubTabsHeight(mobile: boolean): number
	local rows = math.ceil(#subTabs / COLUMNS)
	return rows * getRowHeight(mobile) + math.max(0, rows - 1) * ROW_SPACING
end

local function Component(props: {
	mobile: boolean,
	subTab: string,
	onSelectSubTab: (string) -> (),
})
	local rowHeight = getRowHeight(props.mobile)
	local spacing = props.mobile and 4 or 6
	-- Each button takes an equal share of the row, minus its share of the gaps.
	local buttonWidth = UDim.new(1 / COLUMNS, -(spacing * (COLUMNS - 1)) / COLUMNS)

	-- Chunk the sub-tabs into rows of COLUMNS so the 5th/9th/etc. drop to a new row.
	local rows = {}
	local currentRow = nil
	for index, category in ipairs(subTabs) do
		local column = (index - 1) % COLUMNS
		if column == 0 then
			currentRow = {}
			table.insert(rows, currentRow)
		end

		local isActive = props.subTab == category
		currentRow[category] = e(SmallButton, {
			LayoutOrder = column,
			Size = UDim2.new(buttonWidth.Scale, buttonWidth.Offset, 1, 0),
			AutomaticSize = Enum.AutomaticSize.None,
			BackgroundTransparency = 1,
			Image = "rbxassetid://128846321008253",
			ImageColor3 = not isActive and Color3.new(0.4, 0.4, 0.6) or nil,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(50, 50, 54, 57),
			Rounded = false,
			-- HoverScale = true,
			Padding = {
				Right = UDim.new(0, 8),
				Left = UDim.new(0, 8),
				All = UDim.new(0, 0),
			},
			ClipsDescendants = false,
			OnMount = function(rbx)
				UIState.setTutorialTarget("BuildSubTab_" .. category, rbx)
			end,
			[React.Event.Activated] = function()
				props.onSelectSubTab(category)
			end,
		}, {
			Label = e(SmallText, {
				Text = CategoryLabels[category] or category,
				TextSize = props.mobile and (isActive and 15 or 11) or (isActive and 17 or 13),
				Size = UDim2.new(1, 0, 1, 0),
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center,
				TextTransparency = isActive and 0 or 0.4,
				Thickness = isActive and 3 or nil,
				AutomaticSize = "None",
				BackgroundTransparency = 1,
				ClipsDescendants = false,
			}),
		})
	end

	local rowElements = {}
	for rowIndex, children in ipairs(rows) do
		rowElements["Row" .. rowIndex] = e(HStack, {
			LayoutOrder = rowIndex,
			Size = UDim2.new(1, 0, 0, rowHeight),
			AutomaticSize = Enum.AutomaticSize.None,
			Spacing = UDim.new(0, spacing),
			VerticalAlignment = Enum.VerticalAlignment.Center,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalFlex = "None",
			HorizontalFlex = "None",
			BackgroundTransparency = 1,
		}, children)
	end

	return e(VStack, {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Spacing = UDim.new(0, ROW_SPACING),
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Top,
		HorizontalFlex = "None",
		VerticalFlex = "None",
		BackgroundTransparency = 1,
		LayoutOrder = 2,
	}, rowElements)
end

local ItemSubTabs = {
	Component = Component,
	GetHeight = getSubTabsHeight,
}

return ItemSubTabs
