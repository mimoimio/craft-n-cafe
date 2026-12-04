-- Shared/Types.luau
--v3

export type GridStud = number
export type HalfGridStud = number
export type PlacedItem = {
	id: string,
	itemType: string, -- "Solid", "Wall_V", or "Wall_H"
	x: GridStud,
	z: GridStud,
	w: GridStud,
	l: GridStud,
	r: number,
	primaryColor: string?, -- NEW: Preset ID or Hex string
	secondaryColor: string?, -- NEW: Preset ID or Hex string
}
export type PlotState = {
	[PlayerId]: PlotEntity,
}
export type PlotEntity = {
	grid: { [string]: string }, -- The Half-Grid matrix for structural stuff
	placedItems: { [string]: PlacedItem }, -- Grid-based items (Tables, Walls)
	spatialItems: { [string]: SpatialItem }, -- Free-placed items (Decorations, Cups)
	nextId: number,
	plotSize: number,
}

export type SpatialItem = {
	id: string,
	parentUuid: string,
	cframe: { number }, -- Array of 12 numbers for DataStore serialization
	primaryColor: string?, -- NEW
	secondaryColor: string?, -- NEW
}

export type GridPlacementPayload = {
	itemId: string,
	placementType: "Grid",
	itemType: string,
	startX: GridStud,
	startZ: GridStud,
	width: GridStud,
	length: GridStud,
	rotation: number,
	primaryColor: string?, -- NEW
	secondaryColor: string?, -- NEW
}
export type GridPlacementRemotePayload = {
	itemId: string,
	startX: GridStud,
	startZ: GridStud,
	width: GridStud,
	length: GridStud,
	rotation: number,
	primaryColor: string?, -- NEW
	secondaryColor: string?, -- NEW
}

export type FreePlacementStatePayload = {
	itemId: string,
	placementType: "Free",
	cframe: { number },
	parentUuid: string,
	primaryColor: string?, -- NEW
	secondaryColor: string?, -- NEW
}
export type ExpandPlotPayload = {
	newSize: number,
	cost: number,
}
export type ExpandPlotRemotePayload = {} -- Empty because the server calculates the next tier securely!
export type FreePlacementRemotePayload = {
	itemId: string,
	placementType: "Free",
	cframe: CFrame,
	parentUuid: string,
	primaryColor: string?, -- NEW
	secondaryColor: string?, -- NEW
}
export type BuyItemRemotePayload = {
	itemId: string,
	amount: number,
}

-- NEW PAINT PAYLOADS
export type PaintItemPayload = {
	uuid: string,
	primaryColor: string?,
	secondaryColor: string?,
}
export type PaintItemRemotePayload = {
	uuid: string,
	primaryColor: string?,
	secondaryColor: string?,
}

export type PlaceItemPayload = GridPlacementPayload | FreePlacementStatePayload
export type PlaceItemRemotePayload = GridPlacementRemotePayload | FreePlacementRemotePayload
export type DestroyItemPayload = {
	uuid: string,
	itemId: string,
}
export type PlayerData = {
	Stats: StatsEntity,
	Inventory: { [string]: number },
	Ingredients: { [string]: number },
	DiscoveredDrinks: DiscoveredDrinksEntity,
	Customers: { CustomerEntity },
	Plot: {},
	Workers: { WorkerEntity },
	PurchaseHistory: { [string]: number }?,
}
export type PlayerId = string
export type VariationId = string
export type DrinkId = string

-- Discovered drinks are stored flat per player: a quick count plus drinkId -> true
export type DiscoveredDrinksEntity = {
	_Count: number,
	[DrinkId]: boolean | number,
}
export type DiscoveredDrinksState = {
	[PlayerId]: DiscoveredDrinksEntity,
}

export type InventoryState = {
	[PlayerId]: {
		[string]: number, -- e.g. ["Wall_Brick"] = 15
	},
}
export type PlayerPhase = "mainMenu" | "playing"

-- public stuffs
export type PublicState = {
	[PlayerId]: PublicEntity,
}
export type PublicEntity = {
	Cash: number,
	EXP: number,
	PerfectCupsServed: number,
	PlayerCustomersServed: number,
	DailyPerfectCups: number,
	DailyPlayerCustomers: number,
	DiscoveredDrinks: number,
}
export type PublicProfilePatch = {
	Cash: number?,
	EXP: number?,
	PerfectCupsServed: number?,
	PlayerCustomersServed: number?,
	DailyPerfectCups: number?,
	DailyPlayerCustomers: number?,
	DiscoveredDrinks: number?,
}

-- Stats
export type StatsEntity = {
	Cash: number,
	EXP: number,
	PlayerPhase: PlayerPhase,

	SfxVolume: number,
	SfxOn: boolean,
	MusicVolume: number,
	MusicOn: boolean,
	ParticleOn: boolean,
	CafeOpen: boolean,
	TutorialCompleted: boolean,
	CustomersServed: number,
	Level: number,

	OwnedGamePasses: { [string]: boolean }?,
	PurchasedProducts: { [string]: boolean }?,
	CashPurchased: number?,
	CashPurchases: { [string]: number }?,
	LifetimeCash: number?,
	Upgrades: { [string]: number }?, -- Tracks global & ingredient upgrade levels
	PerfectCupsServed: number?,
	PlayerCustomersServed: number?,
	DailyPerfectCups: number?,
	DailyPlayerCustomers: number?,
	DailyKey: string?,
	GroupRewardClaimed: boolean?,
	FeedbackPromptedAt: number?,
}

export type CupsState = {
	[PlayerId]: {
		[string]: CupEntity?,
	},
}

export type CupEntity = {
	drinkId: string,
	score: number,
	status: number,
}

export type IngredientsState = {
	[PlayerId]: {
		[string]: number,
	},
}
export type CustomerEntity = {
	id: string,
	customerId: string?,
	order: string?,
	targetCounterUuid: string?,
	targetSeatUuid: string?,
	customerAction: "entering" | "walking" | "queuing" | "waiting" | "sitting" | "leaving" | "paid" | "emptyHanded",
	servedBy: ("player" | string)?,
	actionStartTime: number,
	secondsWaited: number,
}

-- Worker Types
export type WorkerAction =
	"idle"
	| "walkingToCashier"
	| "takingOrder"
	| "walkingToStation"
	| "crafting"
	| "serving"
	| "trashing"

export type WorkerStatType = "walkSpeed" | "craftSpeed" | "quality"

export type WorkerEntity = {
	id: string,
	name: string?,
	action: WorkerAction,
	targetUuid: string?,
	assignedCustomerUid: string?,
	recipeQueue: { string }, -- E.g. {"cup_station", "espresso_station", "milk_station"}
	lastTend: number,
	lastAssignedAt: number?,
	walkSpeedLevel: number?, -- Default 1
	craftSpeedLevel: number?, -- Default 1
	qualityLevel: number?, -- Default 1 (gives score 1, upgrades to 2 and 3)
}

export type WorkersState = {
	[PlayerId]: { WorkerEntity },
}

export type SpawnCustomerPayload = {
	targetCounterUuid: string,
	customerUid: string,
	customerId: string,
	order: string?,
	timestamp: number,
}

export type CustomersState = {
	[PlayerId]: { CustomerEntity },
}

-- Action Payloads
export type AddIngredientPayload = {
	workerUid: string?,
	ingredient: string,
	newDrinkId: string,
	score: number,
}
export type DiscoverDrinkPayload = {
	drinkId: DrinkId,
}
export type ServeCustomerPayload = {
	customerUid: string,
	cash: number,
	workerUid: string?,
	customerId: string?,
	targetSeatUuid: string?,
	timestamp: number,
	level: number,
	EXP: number,
	perfectCup: boolean?,
	dayKey: string?,
}
export type FinishDiningPayload = {
	customerUid: string,
	timestamp: number,
}
export type TrashCupPayload = {
	workerUid: string?,
}
export type TakeCustomerOrderPayload = {
	customerUid: string,
	workerUid: string?,
	order: string,
	timestamp: number,
	recipeQueue: { string }?,
	nextTargetUuid: string?,
}

export type WrongOrderPayload = {
	customerUid: string,
	workerUid: string?,
	customerId: string?,
	timestamp: number,
	nextTargetUuid: string?,
}
export type QueueCustomerPayload = {
	customerUid: string,
	timestamp: number,
}
export type BuyIngredientPayload = {
	ingredientId: string,
	amount: number,
	cost: number,
}
export type PlayerReceivePaymentPayload = {
	customerUid: string,
	Cash: number,
}
export type BuyItemPayload = {
	itemId: string,
	amount: number,
	totalCost: number,
}

-- Upgrade Action Payloads
export type BuyUpgradePayload = {
	upgradeId: string,
	cost: number,
}
export type BuyUpgradeRemotePayload = {
	upgradeId: string,
}

-- Worker Action Payloads
export type HireWorkerPayload = {
	id: string,
	name: string?,
}
export type FireWorkerPayload = {
	workerUid: string,
}
export type UpgradeWorkerPayload = {
	workerUid: string,
	statType: WorkerStatType,
	cost: number,
}
export type UpgradeWorkerRemotePayload = {
	workerUid: string,
	statType: WorkerStatType,
}
export type AssignWorkerTaskPayload = {
	workerUid: string,
	customerUid: string,
	targetCounterUuid: string,
}
export type UpdateWorkerActionPayload = {
	workerUid: string,
	action: WorkerAction,
	targetUuid: string?,
}
export type SetWorkerRecipePayload = {
	workerUid: string,
	recipeQueue: { string },
}
export type PopWorkerRecipePayload = {
	workerUid: string,
	nextTargetUuid: string?,
}
export type ResetWorkerPayload = {
	workerUid: string,
}

export type StartPlayerSessionPayload = {}

export type CombinedActions = {
	-- Session & Stats Core
	setPlayerPhase: (playerId: string, playerPhase: PlayerPhase) -> (),
	startPlayerSession: (playerId: PlayerId, data: PlayerData, payload: StartPlayerSessionPayload) -> (),
	endPlayerSession: (playerId: PlayerId) -> (),
	levelUp: (playerId: PlayerId, payload: { Level: number }) -> (),
	Add500: (playerId: string) -> (),
	_addExp: (playerId: string, exp: number, lvl: number) -> (),
	patchPublic: (playerId: string, payload: PublicProfilePatch) -> (),

	-- Toggles & Settings
	toggleCafeOpen: (playerId: PlayerId) -> (),
	toggleMusic: (playerId: PlayerId) -> (),
	toggleSfx: (playerId: PlayerId) -> (),
	toggleParticle: (playerId: PlayerId) -> (),
	setSfxVolume: (playerId: PlayerId, volume: number) -> (),
	setMusicVolume: (playerId: PlayerId, volume: number) -> (),
	completeTutorial: (playerId: PlayerId) -> (),

	-- Economy & Upgrades
	buyItem: (playerId: PlayerId, payload: BuyItemPayload) -> (),
	buyIngredient: (playerId: PlayerId, payload: BuyIngredientPayload) -> (),
	buyUpgrade: (playerId: PlayerId, payload: BuyUpgradePayload) -> (),
	playerReceivePayment: (playerId: PlayerId, payload: PlayerReceivePaymentPayload) -> (),
	grantCash: (playerId: PlayerId, payload: { Cash: number, Source: string? }) -> (),
	setGamePassOwnership: (playerId: PlayerId, payload: { passKey: string, owned: boolean }) -> (),
	markProductPurchased: (playerId: PlayerId, payload: { productKey: string }) -> (),
	recordCashPurchase: (playerId: PlayerId, payload: { productKey: string, cash: number }) -> (),
	markGroupRewardClaimed: (playerId: PlayerId) -> (),
	markFeedbackPrompted: (playerId: PlayerId, timestamp: number) -> (),

	-- Plot Building
	placeItem: (playerId: string, payload: PlaceItemPayload) -> (),
	destroyItem: (playerId: string, payload: DestroyItemPayload) -> (),
	expandPlot: (playerId: PlayerId, payload: ExpandPlotPayload) -> (),
	paintItem: (playerId: PlayerId, payload: PaintItemPayload) -> (), -- NEW

	-- Cups & Ingredients
	getCup: (playerId: PlayerId, workerUid: string?) -> (),
	addIngredient: (playerId: PlayerId, payload: AddIngredientPayload) -> (),
	trashCup: (playerId: string, payload: TrashCupPayload) -> (),
	discoverDrink: (playerId: PlayerId, payload: DiscoverDrinkPayload) -> (),

	-- Customers
	spawnCustomer: (playerId: PlayerId, payload: SpawnCustomerPayload) -> (),
	queueCustomer: (playerId: PlayerId, payload: QueueCustomerPayload) -> (),
	takeCustomerOrder: (playerId: PlayerId, payload: TakeCustomerOrderPayload) -> (),
	serveCustomer: (playerId: PlayerId, payload: ServeCustomerPayload) -> (),
	wrongOrder: (playerId: PlayerId, payload: WrongOrderPayload) -> (),
	timeOut: (playerId: PlayerId, payload: { customerUid: string, timestamp: number }) -> (),
	removeCustomer: (playerId: PlayerId, uid: string) -> (),
	tickCustomer: (playerId: PlayerId) -> (),
	finishDining: (playerId: PlayerId, payload: FinishDiningPayload) -> (),

	-- Workers
	hireCashier: (playerId: PlayerId, payload: HireWorkerPayload) -> (),
	fireCashier: (playerId: PlayerId, payload: FireWorkerPayload) -> (),
	upgradeWorker: (playerId: PlayerId, payload: UpgradeWorkerPayload) -> (),
	assignWorkerTask: (playerId: PlayerId, payload: AssignWorkerTaskPayload) -> (),
	updateWorkerAction: (playerId: PlayerId, payload: UpdateWorkerActionPayload) -> (),
	setWorkerRecipe: (playerId: PlayerId, payload: SetWorkerRecipePayload) -> (),
	popWorkerRecipe: (playerId: PlayerId, payload: PopWorkerRecipePayload) -> (),
	resetWorker: (playerId: PlayerId, payload: ResetWorkerPayload) -> (),
}

-- Coffee Modules
export type CoffeeModule = {
	IngredientLookup: { [string]: IngredientConfig },
	IngredientConfigs: { IngredientConfig },
	Config: { [string]: CoffeeConfigType },
	Array: { CoffeeConfigType },

	Craft: (ingredients: { string }) -> CoffeeConfigType?,
	GetId: (ingredients: { string }) -> string,
}

export type CoffeeConfigType = {
	Id: string,
	DisplayName: string,
	Ingredients: { string }?,
	Instruction: string?, -- Flat hint list (e.g. "Espresso + Milk")
	Image: string?,
	Price: number, -- Automatically calculated as sum of ingredient prices
}

export type IngredientConfig = {
	Id: string,
	DisplayName: string,
	Price: number,
	ItemTip: string?,
	Image: string?,
}

-- Placeables Modules
export type PlaceableCategory =
	"Wall"
	| "Seat"
	| "Floor"
	| "Roof"
	| "Surface"
	| "Cashier"
	| "Station"
	| "Furniture"
	| "Decoration"

export type PlaceableConfig = {
	Id: string,
	DisplayName: string,
	Category: PlaceableCategory,
	Price: number,
	UnlockLevel: number,
	MaxAllowed: number, -- Use math.huge for infinite
	Image: string?,
}

export type PlaceablesModule = {
	Config: { [string]: PlaceableConfig },
	Array: { PlaceableConfig },

	GetConfig: (id: string) -> PlaceableConfig?,
	GetUnlockedItems: (level: number) -> { PlaceableConfig },
}

return {}
