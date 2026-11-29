-- Shared/Configs/MonetizationConfig.luau
-- All Robux product IDs live here. Fill the placeholder 0s after creating the
-- passes/products on the Roblox Creator Dashboard.

local MarketplaceService = game:GetService("MarketplaceService")

export type GamePassConfig = {
	Key: string,
	DisplayName: string,
	Description: string,
	PassId: number,
	PriceHint: number,
	Icon: string?,
}

export type CashProductConfig = {
	Key: string,
	DisplayName: string,
	Description: string,
	ProductId: number,
	Cash: number,
	PriceHint: number,
	Icon: string?,
	BestValue: boolean?,
}

export type StarterProductConfig = {
	Key: string,
	DisplayName: string,
	Description: string,
	ProductId: number,
	Cash: number,
	Items: { string },
	PriceHint: number,
	Icon: string?,
}

local MonetizationConfig = {}

MonetizationConfig.Enabled = true

MonetizationConfig.GamePasses = {
	DoubleCash = {
		Key = "DoubleCash",
		DisplayName = "2x Cash",
		Description = "Earn double cash from every customer, forever.",
		PassId = 2064104886,
		PriceHint = 299,
		Icon = "rbxassetid://15402844695",
	},
	PremiumPaint = {
		Key = "PremiumPaint",
		DisplayName = "Premium Paint",
		Description = "Unlock the full paint palette for your cafe.",
		PassId = 2064029158,
		PriceHint = 99,
		Icon = "rbxassetid://103478691850846",
	},
} :: { [string]: GamePassConfig }

MonetizationConfig.CashProducts = {
	{
		Key = "PocketChange",
		DisplayName = "Pocket Change",
		Description = "A small boost for the next upgrade.",
		ProductId = 3726511535,
		Cash = 2000,
		PriceHint = 49,
	},
	{
		Key = "CafeFund",
		DisplayName = "Cafe Fund",
		Description = "Enough to hire help or expand your menu.",
		ProductId = 3726512339,
		Cash = 10000,
		PriceHint = 199,
		BestValue = true,
	},
	{
		Key = "Investor",
		DisplayName = "Investor",
		Description = "A serious boost for a growing cafe.",
		ProductId = 3726513426,
		Cash = 50000,
		PriceHint = 699,
	},
} :: { CashProductConfig }

MonetizationConfig.StarterProduct = {
	Key = "OpeningDayPack",
	DisplayName = "Opening Day Boost",
	Description = "A small one-time cash boost for your first day.",
	ProductId = 3726514456,
	Cash = 500,
	Items = {},
	PriceHint = 19,
	Icon = "rbxassetid://15402844695",
} :: StarterProductConfig

local priceCache = {}
local priceFetches = {}
local priceListeners = {}

local iconEntries: { [number]: any } = {}

local function indexIconEntry(id: number?, entry: any)
	if type(id) == "number" and id > 0 then
		iconEntries[id] = entry
	end
end

for _, product in ipairs(MonetizationConfig.CashProducts) do
	indexIconEntry(product.ProductId, product)
end
indexIconEntry(MonetizationConfig.StarterProduct.ProductId, MonetizationConfig.StarterProduct)
for _, pass in pairs(MonetizationConfig.GamePasses) do
	indexIconEntry(pass.PassId, pass)
end

local function formatPrice(price: number): string
	return `R$ {price}`
end

local function getPriceKey(productId: number, infoType): string
	return `{infoType.Name}:{productId}`
end

local function notifyPriceListeners()
	for _, listener in ipairs(table.clone(priceListeners)) do
		listener()
	end
end

local function fetchPrice(productId: number, infoType, fallbackPrice: number?)
	local cacheKey = getPriceKey(productId, infoType)
	if priceCache[cacheKey] ~= nil or priceFetches[cacheKey] then
		return
	end

	priceFetches[cacheKey] = true
	task.spawn(function()
		local ok, info = pcall(function()
			return MarketplaceService:GetProductInfoAsync(productId, infoType)
		end)

		if ok and info and type(info.IconImageAssetId) == "number" and info.IconImageAssetId > 0 then
			local entry = iconEntries[productId]
			if entry then
				entry.Icon = "rbxassetid://" .. tostring(info.IconImageAssetId)
			end
		end

		if ok and info and type(info.PriceInRobux) == "number" then
			priceCache[cacheKey] = formatPrice(info.PriceInRobux)
		else
			priceCache[cacheKey] = fallbackPrice and formatPrice(fallbackPrice) or "Buy"
		end

		priceFetches[cacheKey] = nil
		notifyPriceListeners()
	end)
end

function MonetizationConfig.GetCachedPrice(productId: number, infoType, fallbackPrice: number?): string
	if not MonetizationConfig.IsConfigured(productId) then
		return "Setup required"
	end

	local cacheKey = getPriceKey(productId, infoType)
	local cached = priceCache[cacheKey]
	if cached ~= nil then
		return cached
	end

	fetchPrice(productId, infoType, fallbackPrice)
	return fallbackPrice and formatPrice(fallbackPrice) or "Buy"
end

function MonetizationConfig.SubscribePrices(listener: () -> ()): () -> ()
	table.insert(priceListeners, listener)
	return function()
		local index = table.find(priceListeners, listener)
		if index then
			table.remove(priceListeners, index)
		end
	end
end

function MonetizationConfig.PrefetchPrices()
	for _, product in ipairs(MonetizationConfig.CashProducts) do
		MonetizationConfig.GetCachedPrice(product.ProductId, Enum.InfoType.Product, product.PriceHint)
	end

	local starter = MonetizationConfig.StarterProduct
	MonetizationConfig.GetCachedPrice(starter.ProductId, Enum.InfoType.Product, starter.PriceHint)

	for _, pass in pairs(MonetizationConfig.GamePasses) do
		MonetizationConfig.GetCachedPrice(pass.PassId, Enum.InfoType.GamePass, pass.PriceHint)
	end
end

function MonetizationConfig.IsConfigured(id: number?): boolean
	return type(id) == "number" and id > 0
end

function MonetizationConfig.GetGamePass(key: string): GamePassConfig?
	return MonetizationConfig.GamePasses[key]
end

function MonetizationConfig.GetGamePassByProductId(passId: number): GamePassConfig?
	if not MonetizationConfig.IsConfigured(passId) then
		return nil
	end
	for _, pass in pairs(MonetizationConfig.GamePasses) do
		if pass.PassId == passId then
			return pass
		end
	end
	return nil
end

function MonetizationConfig.GetCashProductByProductId(productId: number): CashProductConfig?
	if not MonetizationConfig.IsConfigured(productId) then
		return nil
	end
	for _, product in ipairs(MonetizationConfig.CashProducts) do
		if product.ProductId == productId then
			return product
		end
	end
	return nil
end

function MonetizationConfig.IsStarterProduct(productId: number): boolean
	return MonetizationConfig.IsConfigured(MonetizationConfig.StarterProduct.ProductId)
		and MonetizationConfig.StarterProduct.ProductId == productId
end

function MonetizationConfig.GetCashMultiplier(ownedPasses: { [string]: boolean }?): number
	local passes = ownedPasses or {}
	return passes.DoubleCash and 2 or 1
end

return MonetizationConfig
