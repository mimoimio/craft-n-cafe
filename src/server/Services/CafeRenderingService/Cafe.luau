-- ServerScriptService/Server/Services/CafeRenderingService/Cafe.luau
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local React = require(ReplicatedStorage.Packages.React)
local ReactRoblox = require(ReplicatedStorage.Packages.ReactRoblox)
local Reflex = require(ReplicatedStorage.Packages.Reflex)
local createSelector = Reflex.createSelector
local e = React.createElement
local useState = React.useState
local useEffect = React.useEffect

local CafeTypes = require(ReplicatedStorage.Shared.CafeTypes)
local Types = require(ReplicatedStorage.Shared.Types)
type CashierItem = Types.PlacedItem | Types.SpatialItem
type CashierItems = { [string]: CashierItem }
local GlobalState = require(ReplicatedStorage.Shared.producers.GlobalState)
local PlaceablesModule = require(ReplicatedStorage.Shared.PlaceablesModule)

local PlacedItemsManager = require(script.Parent.PlacedItemsManager)
local Customers = require(script.Parent.Customers)
local Workers = require(script.Parent.Workers)

local function Cafe(props: { BaseModel: CafeTypes.CafeBase, PlayerId: string })
	local plotSizeNum, setPlotSizeNum = useState(32)
	local plotPart, setPlotPart = useState(nil)
	local cashiers: CashierItems, setCashiers: (CashierItem | (prev: CashierItems) -> CashierItems) -> () = useState({})
	local stations, setStations = useState({}) -- NEW: Store extracted stations
	local ownerName, setOwnerName = useState(props.PlayerId)
	local cafeOpen, setCafeOpen = useState(true)

	useEffect(function()
		local userId = tonumber(props.PlayerId)
		if not userId then
			return
		end

		local player = Players:GetPlayerByUserId(userId)
		if player then
			setOwnerName(player.Name)
			return
		end

		local ok, name = pcall(function()
			return Players:GetNameFromUserIdAsync(userId)
		end)
		if ok and name then
			setOwnerName(name)
		end
	end, { props.PlayerId })

	useEffect(function()
		local function selectPlotState(state)
			return state.Plot and state.Plot[props.PlayerId] or nil
		end

		local selectPlotSize = createSelector({ selectPlotState }, function(plotState)
			return plotState and plotState.plotSize or 32
		end)

		local selectCafeOpen = function(state: GlobalState.GlobalState)
			local stats = state.Stats[props.PlayerId]
			return stats and stats.CafeOpen or false
		end

		-- OBSERVE CASHIERS
		local selectCashiers = function(state: GlobalState.GlobalState)
			local plotState = state.Plot[props.PlayerId]
			local newCashiers = {}
			if not plotState then
				return newCashiers
			end

			for uuid, item in pairs(plotState.placedItems or {}) do
				local config = PlaceablesModule.GetConfig(item.id)
				if config and config.Category == "Cashier" then
					newCashiers[uuid] = { itemData = item, type = "Grid" }
				end
			end
			for uuid, item in pairs(plotState.spatialItems or {}) do
				local config = PlaceablesModule.GetConfig(item.id)
				if config and config.Category == "Cashier" then
					newCashiers[uuid] = { itemData = item, type = "Spatial" }
				end
			end
			return newCashiers
		end

		local getUuid = function(_: CashierItem, key)
			return key
		end
		local unsubCashiers = GlobalState:observe(
			selectCashiers,
			getUuid,
			function(cashierItem: CashierItem, cashierUuid)
				setCashiers(function(prev: CashierItem)
					local newCashiers = table.clone(prev)
					newCashiers[cashierUuid] = cashierItem
					return newCashiers
				end)
				return function()
					setCashiers(function(prev: CashierItem)
						local cashier = prev[cashierUuid]
						if not cashier then
							return prev
						end
						local newCashiers = table.clone(prev)
						newCashiers[cashierUuid] = nil
						return newCashiers
					end)
				end
			end
		)

		-- OBSERVE STATIONS
		local selectStations = function(state: GlobalState.GlobalState)
			local plotState = state.Plot[props.PlayerId]
			local newStations = {}
			if not plotState then
				return newStations
			end

			-- Map string names (e.g. "espresso_station") to their physical UUID
			for uuid, item in pairs(plotState.placedItems or {}) do
				newStations[item.id] = uuid
			end
			for uuid, item in pairs(plotState.spatialItems or {}) do
				newStations[item.id] = uuid
			end
			return newStations
		end

		local unsubStations = GlobalState:observe(selectStations, function(uuid: string, stationId: string)
			-- Discriminator: Observe changes based on the station's name (e.g. "espresso_station")
			return stationId
		end, function(uuid: string, stationId: string)
			-- On Add / On Change
			setStations(function(prev)
				local nextStations = table.clone(prev)
				nextStations[stationId] = uuid
				return nextStations
			end)
			-- On Remove
			return function()
				setStations(function(prev)
					local nextStations = table.clone(prev)
					nextStations[stationId] = nil
					return nextStations
				end)
			end
		end)

		local unsubSize = GlobalState:subscribe(selectPlotSize, setPlotSizeNum)
		local unsubCafeOpen = GlobalState:subscribe(selectCafeOpen, setCafeOpen)

		-- Initialize state immediately
		setPlotSizeNum(selectPlotSize(GlobalState:getState()))
		setCafeOpen(selectCafeOpen(GlobalState:getState()))

		return function()
			unsubSize()
			unsubCashiers()
			unsubStations()
			unsubCafeOpen()
		end
	end, { props.PlayerId })

	local anchor = props.BaseModel:FindFirstChild("Anchor")
	local plotCFrame = anchor and anchor.CFrame or CFrame.new(0, 0, 0)
	useEffect(function()
		if not plotPart then
			return
		end
		local entrance = props.BaseModel.Entrance
		local mailbox = props.BaseModel.Mailbox
		local entranceSize = entrance.Size
		local plotSize = plotPart.Size

		local originalEntranceCFrame = entrance.CFrame
		local newEntranceCFrame = plotCFrame
			* CFrame.new(Vector3.new(0, plotSize.Y / 2 - entranceSize.Y / 2, -(plotSize.Z / 2 + entranceSize.Z / 2)))

		local _, mailboxSize = mailbox:GetBoundingBox()
		local originalMailboxCFrame = mailbox:GetPivot()
		local newMailboxCFrame = plotCFrame
			* CFrame.new(Vector3.new(6, -plotSize.Y / 2, -(plotSize.Z / 2 + mailboxSize.Z / 2 + 12)))

		entrance:PivotTo(newEntranceCFrame)
		mailbox:PivotTo(newMailboxCFrame)

		return function()
			entrance:PivotTo(originalEntranceCFrame)
			mailbox:PivotTo(originalMailboxCFrame)
		end
	end, { plotPart, anchor, plotCFrame, plotSizeNum })

	local children = {}

	children.DynamicPlot = props.BaseModel
			and props.BaseModel.Parent
			and ReactRoblox.createPortal({
				Part = e("Part", {
					Anchored = true,
					Size = Vector3.new(plotSizeNum, 1, plotSizeNum),
					CFrame = plotCFrame,
					Color = Color3.fromRGB(120, 180, 100),
					Material = Enum.Material.Grass,
					Parent = props.BaseModel,
					ref = setPlotPart,
				}),
			}, props.BaseModel)
		or nil

	children.PlacedItems = e(PlacedItemsManager, {
		PlayerId = props.PlayerId,
		BaseModel = props.BaseModel,
		GridSize = 4,
	})

	children.Customers = e(Customers, {
		PlayerId = props.PlayerId,
		BaseModel = props.BaseModel,
		Cashiers = cashiers,
	})

	children.Workers = e(Workers, {
		PlayerId = props.PlayerId,
		BaseModel = props.BaseModel,
		Stations = stations, -- Pass the strictly observed stations
	})

	local mailbox = props.BaseModel and props.BaseModel:FindFirstChild("Mailbox")
	local billboardOffset = Vector3.new(0, 3, 0)
	if mailbox then
		local _, mailboxSize = mailbox:GetBoundingBox()
		billboardOffset = Vector3.new(0, mailboxSize.Y / 2 + 3, 0)
	end

	children.MailboxThumbnail = mailbox
			and ReactRoblox.createPortal({
				Billboard = e("BillboardGui", {
					Adornee = mailbox,
					Size = UDim2.fromScale(4, 4),
					StudsOffset = billboardOffset,
					LightInfluence = 0,
					ResetOnSpawn = false,
				}, {
					Thumbnail = e("ImageLabel", {
						Size = UDim2.fromScale(1, 0.7),
						BackgroundTransparency = 1,
						Image = "rbxthumb://type=AvatarHeadShot&id=" .. props.PlayerId .. "&w=420&h=420",
						ScaleType = Enum.ScaleType.Fit,
					}),
					Name = e("TextLabel", {
						Size = UDim2.fromScale(1, 0.15),
						Position = UDim2.fromScale(0, 0.7),
						BackgroundTransparency = 1,
						Text = ownerName,
						TextScaled = true,
						Font = "FredokaOne",
						TextColor3 = Color3.new(1, 1, 1),
						TextStrokeTransparency = 0.4,
						TextWrapped = true,
					}),
					Status = e("TextLabel", {
						Size = UDim2.fromScale(1, 0.15),
						Position = UDim2.fromScale(0, 0.85),
						BackgroundTransparency = 1,
						Text = cafeOpen and "Open" or "Closed",
						TextScaled = true,
						Font = "FredokaOne",
						TextColor3 = cafeOpen and Color3.fromRGB(90, 235, 120) or Color3.fromRGB(255, 90, 90),
						TextStrokeTransparency = 0.4,
					}),
				}),
			}, mailbox)
		or nil

	return e(React.Fragment, nil, children)
end

return Cafe
