-- Shared/ReactComponents/StorePanel.luau
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Packages.React)
local GlobalState = require(ReplicatedStorage.Shared.producers.GlobalState)
local UIState = require(ReplicatedStorage.Shared.producers.UIState)
local MonetizationConfig = require(ReplicatedStorage.Shared.Configs.MonetizationConfig)
local PaintConfig = require(ReplicatedStorage.Shared.Configs.PaintConfig)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local useBreakpoint = require(ReplicatedStorage.Shared.Hooks.useBreakpoint)

local Primitives = ReplicatedStorage.Shared.ReactComponents.ui
local Grid = require(Primitives.Grid)
local HStack = require(Primitives.HStack)
local Panel = require(Primitives.Panel)
local SmallButton = require(Primitives.SmallButton)
local SmallText = require(Primitives.SmallText)
local VStack = require(Primitives.VStack)

local e = React.createElement
local useEffect = React.useEffect
local useState = React.useState

local player = Players.LocalPlayer
local playerId = player and tostring(player.UserId) or "MockUser"

local function StoreCard(props: {
	Title: string,
	Description: string,
	PriceText: string,
	ActionText: string,
	ActionDisabled: boolean?,
	AccentColor: Color3?,
	Icon: string?,
	LayoutOrder: number,
	OnAction: (() -> ())?,
	children: { [string]: any }?,
})
	local cardChildren = {
		-- UICorner = e("UICorner", { CornerRadius = UDim.new(0, 10) }),
		Title = e(SmallText, {
			Text = props.Title,
			TextSize = 20,
			TextColor3 = props.AccentColor or Color3.fromRGB(255, 222, 150),
			LayoutOrder = 1,
		}),
		Description = e(SmallText, {
			Text = props.Description,
			TextSize = 14,
			TextWrapped = true,
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.new(1, 0, 0, 0),
			TextColor3 = Color3.fromRGB(200, 200, 210),
			LayoutOrder = 2,
		}),
		Action = e(HStack, {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			HorizontalFlex = "SpaceBetween",
			VerticalFlex = "None",
			Spacing = UDim.new(0, 8),
			LayoutOrder = 10,
		}, {
			Price = e(SmallText, {
				Text = props.PriceText,
				TextSize = 16,
				TextColor3 = Color3.fromRGB(255, 222, 150),
				LayoutOrder = 1,
			}),
			Action = e(SmallButton, {
				Size = UDim2.fromOffset(150, 40),
				AutomaticSize = Enum.AutomaticSize.None,
				Image = not props.ActionDisabled and "rbxassetid://128846321008253" or "rbxassetid://91750414973277",
				HoverScale = true,
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(50, 50, 54, 57),

				-- BackgroundColor3 = props.ActionDisabled and Color3.fromRGB(80, 80, 80) or Color3.fromRGB(40, 150, 90),
				BackgroundTransparency = 1,
				Rounded = false,
				LayoutOrder = 2,
				[React.Event.Activated] = if props.ActionDisabled then nil else props.OnAction,
				Padding = { All = UDim.new(0, 0) },
			}, {
				e(SmallText, {
					Text = props.ActionText,
					RichText = true,
					Size = UDim2.new(1, 0, 1, 0),
					TextXAlignment = "Center",
					TextYAlignment = "Center",
				}),
			}),
		}),
	}

	if props.children then
		for key, value in pairs(props.children) do
			cardChildren[key] = value
		end
	end

	-- warn("mobile", props.mobile)
	return e(HStack, {
		Size = UDim2.new(1, 0, 0, props.mobile and 160 or 200),
		AutomaticSize = Enum.AutomaticSize.None,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		HorizontalFlex = "None",
		VerticalFlex = "None",
		Spacing = UDim.new(0, 6),
		BackgroundColor3 = Color3.fromRGB(30, 28, 34),
		-- BackgroundTransparency = 0.15,
		BackgroundImage = "rbxassetid://76169596898587",
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(8, 8, 92, 92),
		LayoutOrder = props.LayoutOrder,
	}, {
		Icon = props.Icon and e("ImageLabel", {
			Image = props.Icon,
			Size = UDim2.fromScale(1, 1),
			SizeConstraint = Enum.SizeConstraint.RelativeYY,
			BackgroundTransparency = 1,
			ScaleType = Enum.ScaleType.Fit,

			LayoutOrder = 1,
		}) or nil,
		Content = e(VStack, {
			Size = UDim2.fromScale(0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			FlexMode = "Fill",
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			HorizontalFlex = "None",
			VerticalFlex = "None",
			-- BackgroundTransparency = 0,
			Spacing = UDim.new(0, 6),
			Padding = { All = UDim.new(0, 12) },
			LayoutOrder = 2,
		}, cardChildren),
	})
end

local function StorePanel(props: { Embedded: boolean? }?)
	props = props or {}
	local embedded = props.Embedded == true

	local xs, sm, md = useBreakpoint()
	local mobile = xs or sm or md
	local isOpen, setIsOpen = useState(embedded)
	local tab, setTab = useState("cash")
	local stats, setStats = useState(nil)
	local prices, setPrices = useState({})

	useEffect(function()
		if embedded then
			setIsOpen(true)
			return
		end

		local unsub = UIState:subscribe(function(state)
			return state.panel == "store"
		end, setIsOpen)

		setIsOpen(UIState:getState().panel == "store")
		return unsub
	end, { embedded })

	useEffect(function()
		if isOpen then
			Remotes.LogShopFunnel:FireServer(1)
		end
	end, { isOpen })

	useEffect(function()
		if isOpen then
			UIState.setPanelCleared("store", true)
		end
	end, { isOpen })

	useEffect(function()
		local unsub = GlobalState:subscribe(function(state)
			return state.Stats[playerId]
		end, setStats)

		setStats(GlobalState:getState().Stats[playerId])
		return unsub
	end, {})

	useEffect(function()
		local function updatePrices()
			local fetched = {}
			local infoTypeProduct = Enum.InfoType.Product
			local infoTypeGamePass = Enum.InfoType.GamePass

			for _, product in ipairs(MonetizationConfig.CashProducts) do
				fetched[product.Key] =
					MonetizationConfig.GetCachedPrice(product.ProductId, infoTypeProduct, product.PriceHint)
			end

			local starter = MonetizationConfig.StarterProduct
			fetched[starter.Key] =
				MonetizationConfig.GetCachedPrice(starter.ProductId, infoTypeProduct, starter.PriceHint)

			for _, pass in pairs(MonetizationConfig.GamePasses) do
				fetched[pass.Key] = MonetizationConfig.GetCachedPrice(pass.PassId, infoTypeGamePass, pass.PriceHint)
			end

			setPrices(fetched)
		end

		local unsub = MonetizationConfig.SubscribePrices(updatePrices)
		updatePrices()
		return unsub
	end, {})

	local ownedPasses = stats and stats.OwnedGamePasses or {}
	local purchasedProducts = stats and stats.PurchasedProducts or {}
	local cash = stats and stats.Cash or 0
	local starterOwned = purchasedProducts[MonetizationConfig.StarterProduct.Key] == true

	local function promptProduct(productId: number)
		if not player or not MonetizationConfig.IsConfigured(productId) then
			return
		end
		Remotes.LogShopFunnel:FireServer(2)
		MarketplaceService:PromptProductPurchase(player, productId)
	end

	local function promptPass(passId: number)
		if not player or not MonetizationConfig.IsConfigured(passId) then
			return
		end
		Remotes.LogShopFunnel:FireServer(2)
		MarketplaceService:PromptGamePassPurchase(player, passId)
	end

	local cashTabChildren = {}
	local order = 1

	if not starterOwned then
		local starter = MonetizationConfig.StarterProduct
		table.insert(
			cashTabChildren,
			e(StoreCard, {
				mobile = mobile,
				Title = starter.DisplayName,
				Description = starter.Description .. ` Includes {starter.Cash} cash.`,
				PriceText = prices[starter.Key] or "Loading...",
				ActionText = MonetizationConfig.IsConfigured(starter.ProductId) and "Get Pack" or "Setup required",
				ActionDisabled = not MonetizationConfig.IsConfigured(starter.ProductId),
				AccentColor = Color3.fromRGB(255, 190, 80),
				Icon = starter.Icon,
				LayoutOrder = order,
				OnAction = function()
					promptProduct(starter.ProductId)
				end,
			})
		)
		order += 1
	end

	for _, product in ipairs(MonetizationConfig.CashProducts) do
		table.insert(
			cashTabChildren,
			e(StoreCard, {
				mobile = mobile,
				Title = product.DisplayName,
				Description = `{product.Cash} cash. {product.BestValue and "Best value." or ""}`,
				PriceText = prices[product.Key] or "Loading...",
				ActionText = MonetizationConfig.IsConfigured(product.ProductId) and "Buy" or "Setup required",
				ActionDisabled = not MonetizationConfig.IsConfigured(product.ProductId),
				Icon = product.Icon,
				LayoutOrder = order,
				OnAction = function()
					promptProduct(product.ProductId)
				end,
			})
		)
		order += 1
	end

	local doubleCash = MonetizationConfig.GamePasses.DoubleCash
	local doubleCashOwned = ownedPasses[doubleCash.Key] == true
	local premiumPaint = MonetizationConfig.GamePasses.PremiumPaint
	local premiumPaintOwned = ownedPasses[premiumPaint.Key] == true

	local perksTabChildren = {
		e(StoreCard, {
			mobile = mobile,
			Title = doubleCash.DisplayName,
			Description = doubleCash.Description,
			PriceText = doubleCashOwned and "Active" or (prices[doubleCash.Key] or "Loading..."),
			ActionText = doubleCashOwned and "Owned"
				or (MonetizationConfig.IsConfigured(doubleCash.PassId) and "Unlock" or "Setup required"),
			ActionDisabled = doubleCashOwned or not MonetizationConfig.IsConfigured(doubleCash.PassId),
			AccentColor = Color3.fromRGB(120, 220, 150),
			Icon = doubleCash.Icon,
			LayoutOrder = 1,
			OnAction = function()
				promptPass(doubleCash.PassId)
			end,
		}),
	}

	local swatchCells = {}
	for index, swatch in ipairs(PaintConfig.SwatchList) do
		local locked = swatch.Premium and not premiumPaintOwned
		if not swatch.Premium then
			continue
		end
		swatchCells[swatch.Name] = e("Frame", {
			Size = UDim2.fromOffset(mobile and 24 or 30, mobile and 24 or 30),
			BackgroundColor3 = swatch.Color,
			BackgroundTransparency = locked and 0.35 or 0,
			LayoutOrder = index,
		}, {
			UICorner = e("UICorner", { CornerRadius = UDim.new(0, 4) }),
			locked and e(SmallText, {
				Text = "•",
				TextSize = 10,
				Size = UDim2.fromScale(1, 1),
				-- AutomaticSize = Enum.AutomaticSize.None,
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center,
				TextColor3 = Color3.new(1, 1, 1),
			}) or nil,
		})
	end

	local styleTabChildren = {
		e(StoreCard, {
			mobile = mobile,
			Title = premiumPaint.DisplayName,
			Description = premiumPaint.Description,
			PriceText = premiumPaintOwned and "Active" or (prices[premiumPaint.Key] or "Loading..."),
			ActionText = premiumPaintOwned and "Owned"
				or (MonetizationConfig.IsConfigured(premiumPaint.PassId) and "Unlock" or "Setup required"),
			ActionDisabled = premiumPaintOwned or not MonetizationConfig.IsConfigured(premiumPaint.PassId),
			AccentColor = Color3.fromRGB(220, 160, 255),
			Icon = premiumPaint.Icon,
			LayoutOrder = 1,
			OnAction = function()
				promptPass(premiumPaint.PassId)
			end,
		}, {
			Swatches = e(HStack, {
				Size = UDim2.new(0, 0320, 0, 0),
				AutomaticSize = Enum.AutomaticSize.XY,
				-- CellSize = UDim2.fromOffset(mobile and 24 or 30, mobile and 24 or 30),
				-- CellPadding = UDim2.fromOffset(6, 6),
				Spacing = UDim.new(0, 6),
				-- BackgroundTransparency = 0,
				VerticalFlex = "None",
				HorizontalFlex = "None",
				-- FillDirectionMaxCells = mobile and 8 or 10,
				LayoutOrder = 5,
				Wraps = true,
			}, swatchCells),
		}),
	}

	local tabContent = if tab == "cash"
		then cashTabChildren
		elseif tab == "perks" then perksTabChildren
		else styleTabChildren

	local contentRoot = e(VStack, {
		Size = UDim2.fromScale(1, 1),
		AutomaticSize = Enum.AutomaticSize.None,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		HorizontalFlex = "Fill",
		VerticalFlex = "None",
		Spacing = UDim.new(0, 10),
		LayoutOrder = 1,
	}, {
		Tabs = e(HStack, {
			Size = UDim2.new(1, 0, 0, mobile and 28 or 40),
			AutomaticSize = Enum.AutomaticSize.None,
			HorizontalFlex = "Fill",
			Spacing = UDim.new(0, 8),
			LayoutOrder = 1,
		}, {
			Cash = e(SmallButton, {
				Size = UDim2.new(0, 0, 1, 0),
				AutomaticSize = Enum.AutomaticSize.None,
				BackgroundTransparency = 1,
				LayoutOrder = 1,
				Image = "rbxassetid://75739845148535",
				ImageColor3 = tab ~= "cash" and Color3.new(0.4, 0.4, 0.4) or nil,
				HoverScale = true,
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(50, 50, 54, 57),

				[React.Event.Activated] = function()
					setTab("cash")
				end,
				Rounded = false,
			}, {
				e(SmallText, {
					Text = "Cash",
					Size = UDim2.new(1, 0, 1, 0),
					TextXAlignment = Enum.TextXAlignment.Center,
					TextYAlignment = Enum.TextYAlignment.Center,
				}),
			}),
			Perks = e(SmallButton, {
				Size = UDim2.new(0, 0, 1, 0),
				AutomaticSize = Enum.AutomaticSize.None,
				BackgroundTransparency = 1,
				LayoutOrder = 2,
				Image = "rbxassetid://75739845148535",
				ImageColor3 = tab ~= "perks" and Color3.new(0.4, 0.4, 0.4) or nil,
				HoverScale = true,
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(50, 50, 54, 57),

				[React.Event.Activated] = function()
					setTab("perks")
				end,
				Rounded = false,
			}, {
				e(SmallText, {
					Text = "Perks",
					Size = UDim2.new(1, 0, 1, 0),
					TextXAlignment = Enum.TextXAlignment.Center,
					TextYAlignment = Enum.TextYAlignment.Center,
				}),
			}),
			Style = e(SmallButton, {
				Size = UDim2.new(0, 0, 1, 0),
				AutomaticSize = Enum.AutomaticSize.None,
				BackgroundTransparency = 1,
				LayoutOrder = 3,
				Image = "rbxassetid://75739845148535",
				ImageColor3 = tab ~= "style" and Color3.new(0.4, 0.4, 0.4) or nil,
				HoverScale = true,
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(50, 50, 54, 57),

				[React.Event.Activated] = function()
					setTab("style")
				end,
				Rounded = false,
			}, {
				e(SmallText, {
					Text = "Style",
					Size = UDim2.new(1, 0, 1, 0),
					TextXAlignment = Enum.TextXAlignment.Center,
					TextYAlignment = Enum.TextYAlignment.Center,
				}),
			}),
		}),
		Balance = e(SmallText, {
			Text = `Your cash: {cash}`,
			TextSize = 14,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			TextColor3 = Color3.fromRGB(200, 200, 210),
			LayoutOrder = 2,
		}),
		Content = e("ScrollingFrame", {
			Size = UDim2.new(1, 0, 1, -80),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 8,
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			CanvasSize = UDim2.new(0, 0, 0, 0),
			ScrollingDirection = Enum.ScrollingDirection.Y,
			LayoutOrder = 3,
		}, {
			List = e(VStack, {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				HorizontalFlex = "None",
				VerticalFlex = "None",
				Spacing = UDim.new(0, 8),
				Padding = { Right = UDim.new(0, 12) },
			}, tabContent),
		}),
	})

	if embedded then
		return contentRoot
	end

	return e(Panel, {
		Title = "Cafe Store",
		Open = isOpen,
		Size = mobile and UDim2.fromScale(0.82, 0.78) or UDim2.fromScale(0.55, 0.72),
		Spacing = UDim.new(0, 10),
		Padding = { All = UDim.new(0, 12) },
		BackgroundImage = "rbxassetid://120520009441669",
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(8, 8, 92, 92),
		BackgroundImageColor3 = Color3.fromRGB(180, 170, 160),
		OpenPosition = UDim2.fromScale(0.5, 0.5),
		HiddenPosition = UDim2.fromScale(0.5, 1.5),
		BackgroundImageTransparency = 0.15,
		OnClose = function()
			UIState.toggle("none")
		end,
	}, {
		ContentRoot = contentRoot,
	})
end

return StorePanel
