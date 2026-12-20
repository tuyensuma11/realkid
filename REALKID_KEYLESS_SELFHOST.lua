
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local TeleportService = game:GetService("TeleportService")
local Lighting = game:GetService("Lighting")
local StarterGui = game:GetService("StarterGui")
local VirtualInputManager = game:GetService("VirtualInputManager")
local VirtualUser = game:GetService("VirtualUser")
local Stats = game:GetService("Stats")

local plr = Players.LocalPlayer

getgenv().Configs = {
	["Auto Active Race V4"] = true,
	["Boost FPS"] = true,
	["FPS Limit"] = 15,
	Gun = {
		"Skull Guitar",
		"Kabucha",
		"Venom Bow",
		"Musket",
		"Flintlock",
		-- Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK]
		"Refined Slingshot",
		"Magma Blaster",
		"Dual Flintlock",
		"Cannon",
		"Bizarre Revolver",
		"Bazooka",
	},
	Quest = {
		["Evo Race V1"] = true,
		["Evo Race V2"] = true,
		["Pull Lerver"] = true,
		["RGB Haki"] = true,
	},
	Sword = {
		"Dual-Headed Blade",
		"Smoke Admiral",
		"Wardens Sword",
		"Cutlass",
		"Katana",
		"Dual Katana",
		"Triple Katana",
		"Iron Mace",
		"Saber",
		"Pole (1st Form)",
		"Gravity Blade",
		"Longsword",
		"Rengoku",
		"Midnight Blade",
		"Soul Cane",
		"Bisento",
		-- Leaked by SL | Join our Discord for more leaked sources: https://discord.gg/zNyHGU6eUK
		"Yama",
		"Tushita",
		"Cursed Dual Katana",
	},
	Webhook = {
		Interval = 300,
		URL = "",
	},
}
getgenv().RealKidHubRunning = true




local function GetBP(toolName)
	local bp = plr and plr:FindFirstChild("Backpack")
	if bp and bp:FindFirstChild(toolName) then
		return true
	end
	local char = plr and plr.Character
	if char and char:FindFirstChild(toolName) then
		return true
		-- [Source Leak] Leaked By SL | Join Discord: https://discord.gg/zNyHGU6eUK
	end
	return false
end

local function GetInventory(forceRefresh)
	local genv = getgenv()
	local cache = genv.RealKidInventoryCache
	if not forceRefresh then
		if
			type(cache) == "table"
			and type(cache.Items) == "table"
			and type(cache.ByName) == "table"
			and type(cache.ByType) == "table"
			and type(cache.Materials) == "table"
			and (tick() - (cache.Time or 0) < 3)
		then
			return cache.Items
		end
	end
	local ok, result = pcall(function()
		local mods = genv.RealKidInventoryModules
		if type(mods) ~= "table" then
			mods = {
				Service = require(ReplicatedStorage.ItemReplicationService),
				Config = require(ReplicatedStorage.ItemConfig),
				Keys = require(ReplicatedStorage.ItemReplicationService.KEYS),
			}
			genv.RealKidInventoryModules = mods
		end
		local items, byName, byType, materials = {}, {}, {}, {}
		-- More paid scripts leaked for free in SL Discord: https://discord.gg/zNyHGU6eUK
		for _, bag in pairs(mods.Service:GetClientInventoryIterator()) do
			for itemId, rawItem in pairs(bag) do
				local cfg = mods.Config[itemId]
				if type(cfg) == "table" then
					local name = cfg.Name or tostring(itemId)
					local itemType = cfg.Type or ""
					local count = tonumber(rawItem[mods.Keys.Count]) or 1
					local mastery = tonumber(rawItem[mods.Keys.Mastery]) or 0
					local entry = {
						Id = itemId,
						Name = name,
						DisplayName = cfg.DisplayName or name,
						Type = itemType,
						Count = count,
						Mastery = mastery,
						MasteryRequirements = cfg.MasteryRequirements,
						Rarity = cfg.Rarity or 0,
						Value = cfg.Value,
						Raw = rawItem,
						Config = cfg,
					}
					items[#items + 1] = entry
					byName[name] = entry
					if not byType[itemType] then
						byType[itemType] = {}
					end
					byType[itemType][name] = entry
					if itemType == "Material" then
						materials[name] = count
					end
					-- Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK]
				end
			end
		end
		genv.RealKidInventoryCache = {
			Time = tick(),
			Items = items,
			ByName = byName,
			ByType = byType,
			Materials = materials,
		}
		return items
	end)
	if ok and type(result) == "table" then
		return result
	end
	return (type(cache) == "table" and type(cache.Items) == "table") and cache.Items or {}
end

local function GetMaterialCount(materialName)
	GetInventory()
	local cache = getgenv().RealKidInventoryCache
	return (type(cache) == "table" and type(cache.Materials) == "table" and tonumber(cache.Materials[materialName])) or 0
end

local function HasItem(itemName)
	if GetBP(itemName) then
		return true
	end
	GetInventory()
	local cache = getgenv().RealKidInventoryCache
	-- Leaked by SL | Join our Discord for more leaked sources: https://discord.gg/zNyHGU6eUK
	return (type(cache) == "table" and type(cache.ByName) == "table" and cache.ByName[itemName] ~= nil) or false
end

local function GetItemsByType(itemType)
	GetInventory()
	local cache = getgenv().RealKidInventoryCache
	return (type(cache) == "table" and type(cache.ByType) == "table" and cache.ByType[itemType]) or {}
end

local activeTween = nil
local isFarming = false
local shouldTween = false
local targetTweenPos = Vector3.zero

local function TweenToTarget(targetCFrame)
	local ok, err = pcall(function()
		local char = plr and plr.Character
		if not char then
			return
		end
		local hum = char:FindFirstChildOfClass("Humanoid")
		local hrp = char:FindFirstChild("HumanoidRootPart")
		if not hum or not hrp or hum.Health <= 0 then
			return
		end
		if not targetCFrame then
			return
		end
		local destPos = targetCFrame.Position
		local dist = (destPos - hrp.Position).Magnitude
		-- SL | Source Leak [https://discord.gg/zNyHGU6eUK] - Join SL for more script leaks
		if dist <= 250 then
			if activeTween then
				pcall(function() activeTween:Cancel() end)
				activeTween = nil
			end
			hrp.CFrame = targetCFrame
			return
		end
		local speed = tonumber(getgenv().TweenSpeed) or 160
		local info = TweenInfo.new(dist / speed, Enum.EasingStyle.Linear)
		activeTween = TweenService:Create(hrp, info, { CFrame = targetCFrame })
		activeTween:Play()
	end)
	if not ok then
		warn("topos error:", err)
	end
end

local originalNamecall = getgenv().RealKidOriginalNamecall
local function AimbotNamecallHook(self, ...)
	local method = getnamecallmethod and getnamecallmethod() or ""
	local args = { ... }
	local aimCF = MousePos and (_G.AimMethod and getgenv().AimPos or CFrame.new(MousePos))
	local shouldRedirect = (
		method == "FireServer"
		and self.Name == "RemoteEvent"
		and aimCF
		and tostring(aimCF.X) ~= "nan"
		and (
			(_G.FarmMastery_G and not SoulGuitar)
			-- Source leaked by SL | Get more free hub sources at https://discord.gg/zNyHGU6eUK
			or _G.FarmMastery_Dev
			or _G.FarmBlazeEM
			or _G.Prehis_Skills
			or _G.SeaBeast1
			or _G.FishBoat
			or _G.PGB
			or _G.Leviathan1
			or _G.AutoTrialRace
			or _G.Defeating
			or _G.Auto_RaceV3
			or _G.AimMethod
		)
	)
	if shouldRedirect then
		if #args == 1 and typeof(args[1]) == "Vector3" then
			args[1] = aimCF.Position
			if originalNamecall then
				return originalNamecall(self, unpack(args))
			end
		elseif #args >= 1 and typeof(args[1]) == "CFrame" then
			args[1] = aimCF
			if originalNamecall then
				return originalNamecall(self, unpack(args))
			end
		end
	end
	if originalNamecall then
		return originalNamecall(self, ...)
	end
end
-- [SL] Leaked By SL | Source Leak - Join https://discord.gg/zNyHGU6eUK

local lastFarmCheckTick = 0
local hasFarmHighlight = false
local prevIsFarming = false
local FARM_GLOBAL_FLAGS = {
	"AutoFarm", "AutoFarmLevel", "AutoFarmNearest", "AutoFarmBone",
	"AutoFarmEctoplasm", "AutoFarmCakePrince", "AutoFarmBoss", "AutoRaid",
	"AutoDungeon", "AutoSeaEvent", "AutoMirage", "AutoKitsune", "AutoPrehistoric",
}

local function OnHeartbeatFarmUpdate()
	getgenv().OnFarm = shouldTween and true or false
	local char = plr and plr.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local now = tick()
	if now - lastFarmCheckTick < 0.1 then
		return
	end
	lastFarmCheckTick = now
	isFarming = false
	if _G.AutoMaterial or NextIs or senth or senth2 then
		isFarming = true
	else
		for _, flagName in ipairs(FARM_GLOBAL_FLAGS) do
			if _G[flagName] then
				isFarming = true
				break
			end
		end
	end
	-- Join SL Discord for more open-source & leaked scripts: https://discord.gg/zNyHGU6eUK
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum or hum.Health <= 0 then
		return
	end
	if isFarming then
		shouldTween = true
		local inBoat = hum.Sit and (_G.SailBoat_Hydra or _G.SailBoat_Tiki)
		if inBoat and hrp:FindFirstChild("BodyClip") then
			hrp.BodyClip:Destroy()
		elseif not inBoat and not hrp:FindFirstChild("BodyClip") then
			local bv = Instance.new("BodyVelocity")
			bv.Name = "BodyClip"
			bv.Parent = hrp
			bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
			bv.Velocity = Vector3.zero
		end
		if not hasFarmHighlight then
			local hl = Instance.new("Highlight", char)
			hl.Name = "highlight"
			hl.FillColor = Color3.fromRGB(0, 191, 255)
			hl.OutlineColor = Color3.fromRGB(255, 255, 255)
			hl.FillTransparency = 0.5
			hl.OutlineTransparency = 0.2
			hasFarmHighlight = true
		end
		for _, part in pairs(char:GetChildren()) do
			if part:IsA("BasePart") then
				part.CanCollide = false
			end
		end
		-- Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK] | More leaks in our Discord
	else
		shouldTween = false
		if activeTween then
			pcall(function() activeTween:Cancel() end)
			activeTween = nil
		end
		targetTweenPos = Vector3.zero
		if isFarming ~= prevIsFarming then
			for _, part in pairs(char:GetChildren()) do
				if part:IsA("BasePart") then
					part.CanCollide = true
				end
			end
		end
		if hrp:FindFirstChild("BodyClip") then
			hrp.BodyClip:Destroy()
		end
		if char:FindFirstChild("highlight") then
			char.highlight:Destroy()
			hasFarmHighlight = false
		end
	end
	prevIsFarming = isFarming
end

local function OnHeartbeatBoatAndTweenUpdate(dt)
	if not shouldTween then
		return
	end
	local char = plr and plr.Character
	--[[ Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK] - Join SL Discord ]]
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum or hum.Health <= 0 then
		return
	end
	local ghost = workspace:FindFirstChild("_TpGhost")
	if ghost and activeTween and (hrp.Position - targetTweenPos).Magnitude > 5 then
		hrp.CFrame = CFrame.new(ghost.Position) * (hrp.CFrame - hrp.Position)
	end
end

local function OnSteppedNoClipUpdate()
	if not shouldTween and not isFarming then
		getgenv().NoClip = false
		return
	end
	getgenv().NoClip = true
	local char = plr and plr.Character
	if char then
		for _, desc in pairs(char:GetDescendants()) do
			if desc:IsA("BasePart") then
				desc.CanCollide = false
			end
		end
	end -- [SL Source Leak] https://discord.gg/zNyHGU6eUK
end


local ConfigData = {
	AntiAFK = true,
	--[=[ SL | Source Leak [https://discord.gg/zNyHGU6eUK] - Join our Discord for more leaks ]=]
	AutoActiveRaceV3 = false,
	AutoActiveRaceV4 = false,
	AutoAwakening = false,
	AutoBartiloQuest = false,
	AutoBuyBoat = "Miracle",
	AutoBuyChip = false,
	AutoBuyLegendarySword = false,
	AutoBuySpy = false,
	AutoCakePrince = false,
	AutoChest = false,
	AutoCitizenQuest = false,
	AutoCollectBerry = false,
	AutoCollectEgg = false,
	AutoCollectFireFlowers = false,
	AutoCraftCommonScroll = false,
	AutoCraftLeviathanHeart = false,
	AutoCraftLeviathanShield = false,
	AutoCraftMonsterMagnet = false,
	AutoCraftMythicalScroll = false,
	AutoCraftRareScroll = false,
	AutoCraftTerrorJaw = false,
	AutoCraftTooth = false,
	AutoDarkDagger = false,
	AutoDeathStep = false,
	AutoDefeatBlazeEmber = false,
	AutoDestroyTree = true,
	AutoDojoTrainer = false,
	AutoDoughKing = false,
	AutoDragonTalon = false,
	AutoDragonstorm = false,
	-- Want more leaked hubs? Join SL | Source Leak: https://discord.gg/zNyHGU6eUK
	AutoDragoV1 = false,
	AutoDragoV3 = false,
	AutoDropFruits = false,
	AutoDungeon = false,
	AutoElectricClaw = false,
	AutoEliteHunter = false,
	AutoEnhance = false,
	AutoEvoRaceV2 = false,
	AutoFarmBerry = false,
	AutoFarmBlazeEmber = false,
	AutoFarmBone = false,
	AutoFarmBoss = false,
	AutoFarmChest = false,
	AutoFarmChestInstant = false,
	AutoFarmDragonScale = false,
	AutoFarmEctoplasm = false,
	AutoFarmFishCrew = false,
	AutoFarmFishTail = false,
	AutoFarmGunPowder = false,
	AutoFarmKitsune = false,
	AutoFarmLeather = false,
	AutoFarmMagmaOre = false,
	AutoFarmMiniTusk = false,
	AutoFarmMysticDroplet = false,
	AutoFarmObservation = false,
	AutoFarmPirateBrigade = false,
	AutoFarmPirateGrandBrigade = false,
	AutoFarmRadioactive = false,
	AutoFarmScrapMetal = false,
	AutoFarmSeaBeast = false,
	-- Free leaked sources daily in SL Discord: https://discord.gg/zNyHGU6eUK
	AutoFarmShark = false,
	AutoFarmSharkTooth = false,
	AutoFarmTerrorShark = false,
	AutoFarmVampireFang = false,
	AutoFarmYetiFur = false,
	AutoFish = false,
	AutoFishSlap = false,
	AutoFixLag = false,
	AutoFlyKitsune = false,
	AutoFreezingHydra = false,
	AutoGacha = false,
	AutoGetCDK = false,
	AutoGetCyborg = false,
	AutoGetGhoul = false,
	AutoGetHollowScythe = false,
	AutoGetPole = false,
	AutoGetRainbowHaki = false,
	AutoGetRengoku = false,
	AutoGetSaber = false,
	AutoGetSaddi = false,
	AutoGetSharkAnchor = false,
	AutoGetShisui = false,
	AutoGetSkullGuitar = false,
	AutoGetSoulGuitar = false,
	AutoGetSpikeyTrident = false,
	AutoGetTushita = false,
	AutoGetWando = false,
	AutoGetWardenSword = false,
	AutoGetYama = false,
	AutoGodhuman = false,
	-- SL Source Leak | https://discord.gg/zNyHGU6eUK | Join the server for more leaks
	AutoHakiColor = false,
	AutoHolyTorch = false,
	AutoHopKitsune = false,
	AutoHopMirage = false,
	AutoHopPrehistoric = false,
	AutoHopRipIndra = false,
	AutoIceAdmiral = false,
	AutoKen = false,
	AutoKillGolem = false,
	AutoKillLaw = false,
	AutoKillLeviathan = false,
	AutoKillPlayers = false,
	AutoKillSeaEvent = false,
	AutoKillTerrorshark = false,
	AutoKitsune = false,
	AutoLoadScript = true,
	AutoLookMoon = false,
	AutoLowCPU = false,
	AutoMasteryFruit = false,
	AutoMasteryGun = false,
	AutoMirrorFractal = false,
	AutoMob = false,
	AutoMusketeerHat = false,
	AutoNextIsland = false,
	AutoNumericStats = 1,
	AutoObservationV2 = false,
	AutoOpenLibraryDoor = false,
	AutoOpenWaterKey = false,
	AutoPaleScarf = false,
	AutoPickChest = false,
	-- Leaked by SL Community | Source Leak [https://discord.gg/zNyHGU6eUK]
	AutoPirateRaid = false,
	AutoPlushie = false,
	AutoPrehistoric = false,
	AutoPray = false,
	AutoPullLever = false,
	AutoQuestBoss = false,
	AutoQuestPrehistoric = false,
	AutoQuestYama = false,
	AutoRaceV3 = false,
	AutoRaceV4 = false,
	AutoRaid = false,
	AutoRandomBone = false,
	AutoRandomFruit = false,
	AutoRandomSurprise = false,
	AutoRejoin = true,
	AutoRelic = false,
	AutoRemoveFog = false,
	AutoRemoveLava = true,
	AutoremoveSkyFog = false,
	AutoRipIndra = false,
	AutoSaber = false,
	AutoSailBoat = false,
	AutoSanguineArt = false,
	AutoSaw = false,
	AutoSeabeast = false,
	AutoSecondSea = false,
	AutoSellFish = false,
	AutoSerpentBow = false,
	AutoSetSpawnPoint = true,
	AutoSharkmanKarate = false,
	-- [Source Leak] Leaked By SL | Join Discord: https://discord.gg/zNyHGU6eUK
	Autoskull = false,
	AutoSlapEvent = false,
	AutoSoulReaper = false,
	AutoSpawnCakePrince = false,
	AutoSpawnDoughKing = false,
	AutoStartRaid = false,
	AutoStatsDefense = false,
	AutoStatsFruit = false,
	AutoStatsGun = false,
	AutoStatsMelee = false,
	AutoStatsSword = false,
	AutoStoreFruit = false,
	AutoSuperhuman = false,
	AutoSwanGlasses = false,
	AutoTeleportBarista = false,
	AutoThirdSea = false,
	AutoTrainRace = false,
	AutoTravel = false,
	AutoTrial = false,
	AutoTushita = false,
	AutoTweenEventFishingSpot = false,
	AutoTwinHooks = false,
	AutoUnstoreFruit = false,
	AutoUpgradeAnchor = false,
	AutoUpgradeDrago = false,
	AutoUpgradeGun = false,
	AutoUpgradeRace = false,
	AutoUpgradeSword = false,
	AutoValkyrie = false,
	AutoVolcano = false,
	-- More paid scripts leaked for free in SL Discord: https://discord.gg/zNyHGU6eUK
	AutoYama = false,
	Berry = false,
	BringMobMax = "6",
	BringMode = "400",
	Bringmob = true,
	BusuAura = true,
	Chest = false,
	DisableNotify = false,
	DungeonAccountStart = false,
	DungeonAutoJoin = false,
	EspBerries = false,
	EspChests = false,
	EspFruits = false,
	EspIslandLocation = false,
	EspPlayers = false,
	FarmMastery_G = false,
	FastAttackPlayers = true,
	GoToSharkmanNPC = false,
	HopBerry = false,
	Initialize = true,
	JumpPower = false,
	KenAura2 = false,
	MagicFruits = false,
	MasterySword = false,
	RaceV3Aura = false,
	RaceV4Aura = false,
	RandomAround = false,
	RemoveDeathRespawnVFX = false,
	RemoveHitVFX = false,
	SafeMode = false,
	-- Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK]
	SpectatePlayer = false,
	StopWhenChalice = true,
	SwapDragoRace = false,
	TeleportToPlayer = false,
	TweenSpeedV4 = 190,
	WalkSpeed = false,
	accept_quests = false,
	account_pick_slot_raid = false,
	auto_buy_style = false,
	auto_destroy_lava = true,
	auto_factory_raid = false,
	auto_farm_general = false,
	auto_farm_materials = false,
	auto_farm_nearest = false,
	auto_farm_sea_event = false,
	auto_load_script = true,
	auto_low_cpu_once = false,
	auto_mastery_fruits = false,
	auto_multi_raid = false,
	auto_sea_event_friend = false,
	auto_training_dummy = false,
	auto_travel_dressrosa = false,
	auto_zou_quest = false,
	autoshootgun = true,
	autotwfruits = false,
	discord_fruit_rarities = { "Common", "Uncommon", "Rare", "Legendary", "Mythical" },
	discord_notice_frozen = false,
	discord_notice_mirage = false,
	discord_notice_prehistoric = false,
	discord_notice_profile = false,
	-- Leaked by SL | Join our Discord for more leaked sources: https://discord.gg/zNyHGU6eUK
	discord_notice_spy = false,
	discord_notice_stored_fruit = false,
	discord_ping_id = false,
	discord_ping_mode = "Không ping",
	discord_webhook_url = false,
	farm_m1_fruit_sea = false,
	farm_m1_gun_sea = false,
	global_skill_delay = 100,
	global_skill_hold_c = 10,
	global_skill_hold_f = 10,
	global_skill_hold_v = 10,
	global_skill_hold_x = 10,
	global_skill_hold_z = 10,
	global_skill_keys = { "Z", "X", "C" },
	global_skill_weapons = { "Melee", "Sword", "Blox Fruit", "Gun" },
	hopantirs = false,
	ignore_cake_prince = false,
	mastery_health_percent = 30,
	material_choice = false,
	multi_raid_players = {},
	raidnew = false,
	sea_event_friend = false,
	selected_farm_target = "Auto Level",
	selected_fighting_style = "Black Leg",
	selected_sea_events = {},
	selected_team = "Marines",
	toggle_portal_tp = true,
	weapon_choice = "Melee",
}

-- SL | Source Leak [https://discord.gg/zNyHGU6eUK] - Join SL for more script leaks
local function SaveConfig(key, value)
	if key ~= nil then
		ConfigData[key] = value
		if type(getgenv().Flags) == "table" then
			getgenv().Flags[key] = value
		end
	end
	pcall(function()
		local json = HttpService:JSONEncode(ConfigData)
		writefile("RealKidHub/save2/" .. Players.LocalPlayer.Name .. ".json", json)
	end)
end


getgenv().Team = "Marines"
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local function RK_Get(parent, name)
	if not parent then
		return nil
	end
	local ok, child = pcall(function()
		return parent:FindFirstChild(name)
	end)
	return ok and child or nil
end
local Remotes = RK_Get(ReplicatedStorage, "Remotes")
local CommF_ = RK_Get(Remotes, "CommF_")
local module
do
	local rep = RK_Get(ReplicatedStorage, "Reparent")
	if rep then
		local ok, m = pcall(require, rep)
		if ok and type(m) == "table" then
			module = m
			module.Unparent = function(arg, arg2)
			end
		end
	end
end
local Main
do
	local pg = Players.LocalPlayer and RK_Get(Players.LocalPlayer, "PlayerGui")
	Main = RK_Get(pg, "Main")
end
local Data = Players.LocalPlayer and RK_Get(Players.LocalPlayer, "Data")
local TeleportService = game:GetService("TeleportService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local VirtualInputManager = game:GetService("VirtualInputManager")
local VirtualUser = game:GetService("VirtualUser")
local Stats = game:GetService("Stats")
if Players.LocalPlayer then
	pcall(function()
		Players.LocalPlayer.CharacterAdded:Connect(function(character)
			pcall(function()
				character:WaitForChild("HumanoidRootPart", 10)
			end)
		end)
	end)
end
pcall(function()
	local Rocks = workspace:FindFirstChild("Rocks")
	if Rocks then
		Rocks:Destroy()
	end
end)
getgenv().RealKidOriginalNamecall = function(arg3, arg4)
end
pcall(function()
	if not workspace:FindFirstChild("_TpGhost") then
		local Part = Instance.new("Part")
		Part.Name = "_TpGhost"
		Part.Size = Vector3.new(1, 1, 1)
		Part.Anchored = true
		Part.CanCollide = false
		Part.CanTouch = false
		Part.Transparency = 1
		Part.Parent = workspace
	end
end)
pcall(function()
	RunService.Stepped:Connect(OnSteppedNoClipUpdate)
	RunService.Heartbeat:Connect(OnHeartbeatFarmUpdate)
	RunService.Heartbeat:Connect(OnHeartbeatBoatAndTweenUpdate)
end)
local Quests = RK_Get(ReplicatedStorage, "Quests")
if Quests then
	pcall(require, Quests)
end
-- Hien loi ra man hinh neu khong tai duoc UI
local function RK_ShowError(msg)
	pcall(function()
		local parent = gethui and gethui() or nil
		if not parent then
			local lp = Players.LocalPlayer
			parent = lp and lp:FindFirstChild("PlayerGui")
		end
		if not parent then
			return
		end
		local old = parent:FindFirstChild("RealKidHub_Error")
		if old then
			old:Destroy()
		end
		local gui = Instance.new("ScreenGui")
		gui.Name = "RealKidHub_Error"
		gui.ResetOnSpawn = false
		gui.DisplayOrder = 2147483647
		gui.Parent = parent
		local box = Instance.new("Frame")
		box.Size = UDim2.new(0, 520, 0, 140)
		box.Position = UDim2.new(0.5, -260, 0.5, -70)
		box.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
		box.BorderSizePixel = 0
		box.Parent = gui
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 10)
		corner.Parent = box
		local title = Instance.new("TextLabel")
		title.Size = UDim2.new(1, -24, 0, 34)
		title.Position = UDim2.new(0, 12, 0, 8)
		title.BackgroundTransparency = 1
		title.Text = "RealKid Hub - LOI TAI SCRIPT"
		title.TextColor3 = Color3.fromRGB(255, 80, 80)
		title.TextSize = 18
		title.Font = Enum.Font.GothamBold
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.Parent = box
		local body = Instance.new("TextLabel")
		body.Size = UDim2.new(1, -24, 1, -52)
		body.Position = UDim2.new(0, 12, 0, 44)
		body.BackgroundTransparency = 1
		body.Text = tostring(msg)
		body.TextColor3 = Color3.fromRGB(235, 235, 235)
		body.TextSize = 14
		body.Font = Enum.Font.Code
		body.TextWrapped = true
		body.TextXAlignment = Enum.TextXAlignment.Left
		body.TextYAlignment = Enum.TextYAlignment.Top
		body.Parent = box
	end)
end
-- RealKid Hub UI library (Obsidian) - embedded, no network needed
local RK_OBSIDIAN_SOURCE = [==[
local cloneref = (cloneref or clonereference or function(instance: any)
    return instance
end)
local CoreGui: CoreGui = cloneref(game:GetService("CoreGui"))
local GuiService: GuiService = cloneref(game:GetService("GuiService"))
local Players: Players = cloneref(game:GetService("Players"))
local RunService: RunService = cloneref(game:GetService("RunService"))
local SoundService: SoundService = cloneref(game:GetService("SoundService"))
local UserInputService: UserInputService = cloneref(game:GetService("UserInputService"))
local TextService: TextService = cloneref(game:GetService("TextService"))
local Teams: Teams = cloneref(game:GetService("Teams"))
local TweenService: TweenService = cloneref(game:GetService("TweenService"))

local getgenv = getgenv or function()
    return shared
end
local setclipboard = setclipboard or nil
local protectgui = protectgui or (syn and syn.protect_gui) or function() end
local gethui = gethui or function()
    return CoreGui
end

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()
local Mouse = cloneref(LocalPlayer:GetMouse())

local Labels = {}
local Buttons = {}
local Toggles = {}
local Options = {}
local Tooltips = {}

local BaseURL = "https://raw.githubusercontent.com/deividcomsono/Obsidian/refs/heads/main/"
local CustomImageManager = {}
local CustomImageManagerAssets = {
    TransparencyTexture = {
        RobloxId = 139785960036434,
        Path = "Obsidian/assets/TransparencyTexture.png",
        URL = BaseURL .. "assets/TransparencyTexture.png",

        Id = nil,
    },

    SaturationMap = {
        RobloxId = 4155801252,
        Path = "Obsidian/assets/SaturationMap.png",
        URL = BaseURL .. "assets/SaturationMap.png",

        Id = nil,
    },

    LoadingIcon = {
        RobloxId = 97544096941083,
        Path = "Obsidian/assets/LoadingIcon.png",
        URL = BaseURL .. "assets/LoadingIcon.png",

        Id = nil,
    },

    CheckIcon = {
        RobloxId = 97682394690683,
        Path = "Obsidian/assets/CheckIcon.png",
        URL = BaseURL .. "assets/CheckIcon.png",

        Id = nil,
    },
}
do
    local function RecursiveCreatePath(Path: string, IsFile: boolean?)
        if not isfolder or not makefolder then
            return
        end

        local Segments = Path:split("/")
        local TraversedPath = ""

        if IsFile then
            table.remove(Segments, #Segments)
        end

        for _, Segment in ipairs(Segments) do
            if not isfolder(TraversedPath .. Segment) then
                makefolder(TraversedPath .. Segment)
            end

            TraversedPath = TraversedPath .. Segment .. "/"
        end

        return TraversedPath
    end

    function CustomImageManager.AddAsset(
        AssetName: string,
        RobloxAssetId: number,
        URL: string,
        ForceRedownload: boolean?
    )
        if CustomImageManagerAssets[AssetName] ~= nil then
            error(string.format("Asset %q already exists", AssetName))
        end

        assert(typeof(RobloxAssetId) == "number", "RobloxAssetId must be a number")

        CustomImageManagerAssets[AssetName] = {
            RobloxId = RobloxAssetId,
            Path = string.format("Obsidian/custom_assets/%s", AssetName),
            URL = URL,

            Id = nil,
        }

        CustomImageManager.DownloadAsset(AssetName, ForceRedownload)
    end

    function CustomImageManager.GetAsset(AssetName: string)
        if not CustomImageManagerAssets[AssetName] then
            return nil
        end

        local AssetData = CustomImageManagerAssets[AssetName]
        if AssetData.Id then
            return AssetData.Id
        end

        local AssetID = string.format("rbxassetid://%s", AssetData.RobloxId)

        if getcustomasset then
            local Success, NewID = pcall(getcustomasset, AssetData.Path)

            if Success and NewID then
                AssetID = NewID
            end
        end

        AssetData.Id = AssetID
        return AssetID
    end

    function CustomImageManager.DownloadAsset(AssetName: string, ForceRedownload: boolean?)
        if not getcustomasset or not writefile or not isfile then
            return false, "missing functions"
        end

        local AssetData = CustomImageManagerAssets[AssetName]

        RecursiveCreatePath(AssetData.Path, true)

        if ForceRedownload ~= true and isfile(AssetData.Path) then
            return true, nil
        end

        local success, errorMessage = pcall(function()
            writefile(AssetData.Path, game:HttpGet(AssetData.URL))
        end)

        return success, errorMessage
    end

    for AssetName, _ in CustomImageManagerAssets do
        CustomImageManager.DownloadAsset(AssetName)
    end
end

local Library = {
    LocalPlayer = LocalPlayer,
    IsRobloxFocused = true,

    --// Device \\--
    DevicePlatform = nil,
    IsMobile = false,

    --// Obsidian Windows \\--
    ScreenGui = nil,
    Floats = nil,
    Overlay = nil,

    Window = nil,
    WindowContainer = nil,

    --// Search \\--
    SearchText = "",
    Searching = false,
    GlobalSearch = false,
    LastSearchTab = nil,

    --// Tabs \\--
    ActiveTab = nil,
    PreviousTab = nil,
    Tabs = {},
    TabButtons = {},

    --// Dependency Boxes \\--
    DependencyBoxes = {},

    --// Keybinds Frame \\--
    KeybindFrame = nil,
    KeybindContainer = nil,
    KeybindToggles = {},
    KeybindMenu = nil,

    --// Notifications \\--
    Notifications = {},
    NotifySide = "Right",
    NotifyTweenInfo = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),

    --// Dialogues \\--
    Dialogues = {},
    ActiveDialog = nil,

    --// Loading Window \\--
    ActiveLoading = nil,

    --// Context Menu \\--
    ContextMenus = {},

    --// Corners \\--
    Corners = {},
    SpecificCorners = {},

    --// Animations \\--
    TweenInfo = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),

    TabTransitionInfo = TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    TabSwipeOffset = 26,
    TabSwipeFrom = "bottom",

    WindowAnimationInfo = TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    DropdownTransitionInfo = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    KeyPickerTransitionInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    ColorPickerTransitionInfo = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),

    GroupboxTweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    RotatingChevronTweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out),

    Animations = {
        ToggleWindow = false,
        TabSwitch = false,
        Groupbox = false,
        Dropdown = false,
        KeyPicker = false,
        ColorPicker = false,
    },

    --// States \\--
    Toggled = false,
    Unloaded = false,

    --// Elements \\--
    Labels = Labels,
    Buttons = Buttons,
    Toggles = Toggles,
    Options = Options,

    --// Options \\--
    ToggleKeybind = Enum.KeyCode.RightControl,
    ShowToggleFrameInKeybinds = true,

    NotifyOnError = false,
    ShowCustomCursor = true,
    ForceCheckbox = false,

    CantDragForced = false,
    DraggableElements = {},

    --// Pop Out \\--
    PopOutSnapDistance = 80,
    PopOutDragThreshold = 8,
    PopOutHoldTime = 0.15,

    --// Signals \\--
    Signals = {},
    UnloadSignals = {},

    OriginalMinSize = Vector2.new(480, 360),
    MinSize = Vector2.new(480, 360),
    DPIScale = 1,
    CornerRadius = 4,

    --// Scheme \\--
    IsLightTheme = false,
    Scheme = {
        BackgroundColor = Color3.fromRGB(15, 15, 15),
        MainColor = Color3.fromRGB(25, 25, 25),
        AccentColor = Color3.fromRGB(125, 85, 255),
        OutlineColor = Color3.fromRGB(40, 40, 40),
        FontColor = Color3.new(1, 1, 1),
        Font = Font.fromEnum(Enum.Font.Code),

        RedColor = Color3.fromRGB(255, 50, 50),
        DestructiveColor = Color3.fromRGB(220, 38, 38),
        DarkColor = Color3.new(0, 0, 0),
        WhiteColor = Color3.new(1, 1, 1),

        BackgroundImage = ""
    },

    --// Registry \\--
    Registry = {},
    Scales = {},
    ScalesOffset = {},

    --// Mouse \\--
    OriginalMouseIconEnabled = UserInputService.MouseIconEnabled,
    ShowCursorBinding = string.sub(tostring({}), 10),

    --// Image Manager \\--
    ImageManager = CustomImageManager,

    --// Misc \\--
    Notify = nil, Toggle = nil -- we love luau lsp
}

if RunService:IsStudio() then
    if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then
        Library.IsMobile = true
        Library.OriginalMinSize = Vector2.new(480, 240)
    else
        Library.IsMobile = false
        Library.OriginalMinSize = Vector2.new(480, 360)
    end
else
    pcall(function()
        Library.DevicePlatform = UserInputService:GetPlatform()
    end)

    Library.IsMobile = (Library.DevicePlatform == Enum.Platform.Android or Library.DevicePlatform == Enum.Platform.IOS)
    Library.OriginalMinSize = Library.IsMobile and Vector2.new(480, 240) or Vector2.new(480, 360)
end

local Templates = {
    --// UI \\--
    Frame = {
        BorderSizePixel = 0,
    },
    ImageLabel = {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    },
    ImageButton = {
        AutoButtonColor = false,
        BorderSizePixel = 0,
    },
    ScrollingFrame = {
        BorderSizePixel = 0,
    },
    TextLabel = {
        BorderSizePixel = 0,
        FontFace = "Font",
        RichText = true,
        TextColor3 = "FontColor",
    },
    TextButton = {
        AutoButtonColor = false,
        BorderSizePixel = 0,
        FontFace = "Font",
        RichText = true,
        TextColor3 = "FontColor",
    },
    TextBox = {
        BorderSizePixel = 0,
        FontFace = "Font",
        PlaceholderColor3 = function()
            local H, S, V = Library.Scheme.FontColor:ToHSV()
            return Color3.fromHSV(H, S, V / 2)
        end,
        Text = "",
        TextColor3 = "FontColor",
    },
    UIListLayout = {
        SortOrder = Enum.SortOrder.LayoutOrder,
    },
    UIStroke = {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    },

    --// Library \\--
    Window = {
        Title = "No Title",
        Footer = "No Footer",

        Position = UDim2.fromOffset(6, 6),
        Size = UDim2.fromOffset(720, 600),
        IconSize = UDim2.fromOffset(30, 30),

        AutoShow = true,
        Center = true,
        Resizable = true,
        AlwaysOnTop = false,

        --// Window Snapping \\--
        Snapping = false,
        SnapDistance = 28,
        SnapMargin = 8,
        SnapAvoidCoreGui = true,

        SearchbarSize = UDim2.fromScale(1, 1),
        GlobalSearch = false,

        CornerRadius = 4,
        NotifySide = "Right",
        ShowCustomCursor = true,

        Font = Enum.Font.Code,
        ToggleKeybind = Enum.KeyCode.RightControl,

        ShowMobileButtons = true,
        MobileButtonsSide = "Left",

        UnlockMouseWhileOpen = true,

        EnableSidebarResize = false,
        EnableCompacting = true,
        DisableCompactingSnap = false,
        SidebarCompacted = false,
        MinContainerWidth = 256,

        --// Snapping \\--
        MinSidebarWidth = 128,
        SidebarCompactWidth = 48,
        SidebarCollapseThreshold = 0.5,

        --// Dragging \\--
        CompactWidthActivation = 128,

        --// Background \\--
        BackgroundImage = "",

        --// Animations \\--
        Animations = {
            ToggleWindow = false,
            TabSwitch = false,
            Groupbox = false,
            Dropdown = false,
            KeyPicker = false,
            ColorPicker = false,
        },

        TabTransitionTime = 0.22,
        TabSwipeOffset = 26,
        TabSwipeFrom = "bottom",
        TabButtonsStyle = {
            Gap = 0,
            Padding = 0,
            CornerRadius = 0,
            Indicator = false,
            IndicatorWidth = 2,
            IndicatorHeight = 20,
        },
    },
    Groupbox = {
        Side = 1,
        Name = "Groupbox",
        IconName = nil,
        Description = nil,
        Visible = true,
        Collapsed = false,
        DisableCollapsing = false,
        MaxHeight = nil,
        PopOut = true,
        MaxPopOutHeight = nil,
        PopOutWidth = nil,
    },
    Tabbox = {
        Side = 1,
        Name = nil,
        MaxHeight = nil,
        PopOut = true,
        MaxPopOutHeight = nil,
        PopOutWidth = nil,
    },
    Settings = {
        Width = nil,
    },
    Dialog = {
        Title = "Dialog",
        Description = "Description",
        AutoDismiss = true,
        OutsideClickDismiss = true,
        FooterButtons = {}
    },
    Loading = {
        Title = "mspaint",
        Icon = 95816097006870,
        IconSize = UDim2.fromOffset(30, 30),

        LoadingIcon = CustomImageManager.GetAsset("LoadingIcon"),
        LoadingIconColor = nil,
        LoadingIconTweenTime = 1,

        CurrentStep = 0,
        TotalSteps = 10,

        ShowSidebar = false,
        AutoResizeHeight = false,
        AlwaysOnTop = true,

        WindowWidth = 450,
        WindowHeight = 275,

        ContentWidth = 450,
        SidebarWidth = 250,
    },
    Toggle = {
        Text = "Toggle",
        Default = false,

        Callback = function() end,
        Changed = function() end,

        Risky = false,
        Disabled = false,
        Visible = true,
    },
    Input = {
        Text = "Input",
        Default = "",
        Finished = false,
        Numeric = false,
        ClearTextOnFocus = true,
        ClearTextOnBlur = false,
        Placeholder = "",
        AllowEmpty = true,
        EmptyReset = "---",

        Callback = function() end,
        Changed = function() end,
        VerifyValue = nil,

        Disabled = false,
        Visible = true,
    },
    Slider = {
        Text = "Slider",
        Default = 0,
        Min = 0,
        Max = 100,
        Rounding = 0,

        Prefix = "",
        Suffix = "",

        Callback = function() end,
        Changed = function() end,

        Disabled = false,
        Visible = true,

        AllowRightClickInput = true
    },
    Dropdown = {
        Values = {},
        DisabledValues = {},
        ValueImages = {},

        Multi = false,
        DragSelect = false,
        MaxVisibleDropdownItems = 8,
        KeepDisabledValuePosition = false,
        AutoWidth = false,

        Callback = function() end,
        Changed = function() end,

        Disabled = false,
        Visible = true,
    },
    Viewport = {
        Object = nil,
        Camera = nil,
        Clone = true,
        AutoFocus = true,
        Interactive = false,
        Height = 200,
        Visible = true,
    },
    Image = {
        Image = "",
        Transparency = 0,
        BackgroundTransparency = 0,
        Color = Color3.new(1, 1, 1),
        RectOffset = Vector2.zero,
        RectSize = Vector2.zero,
        ScaleType = Enum.ScaleType.Fit,
        Height = 200,
        Visible = true,
    },
    Video = {
        Video = "",
        Looped = false,
        Playing = false,
        Volume = 1,
        Height = 200,
        Visible = true,
    },
    UIPassthrough = {
        Instance = nil,
        Height = 24,
        Visible = true,
    },

    --// Addons \\-
    KeyPicker = {
        Text = "KeyPicker",

        Default = "None",
        DefaultModifiers = {},

        Blacklisted = {},
        BlacklistedModifiers = {},
        Whitelisted = {},
        WhitelistedModifiers = {},

        Mode = "Toggle",
        Modes = { "Always", "Toggle", "Hold" },
        SyncToggleState = false,

        Callback = function() end,
        ChangedCallback = function() end,
        Changed = function() end,
        Clicked = function() end,
    },
    ColorPicker = {
        Default = Color3.new(1, 1, 1),

        Resizable = true,

        Callback = function() end,
        Changed = function() end,
    },
}

local Places = {
    Bottom = { 0, 1 },
    Right = { 1, 0 },
}
local Sizes = {
    Left = { 0.5, 1 },
    Right = { 0.5, 1 },
}
local SideIndex = {
    left = 1,
    right = 2,
}

--// Scheme Functions \\--
local SchemeReplaceAlias = {
    RedColor = "Red",
    WhiteColor = "White",
    DarkColor = "Dark"
}

local SchemeAlias = {
    Red = "RedColor",
    White = "WhiteColor",
    Dark = "DarkColor"
}

local function GetSchemeValue(Index)
    if not Index then
        return nil
    end

    local ReplaceAliasIndex = SchemeReplaceAlias[Index]
    if ReplaceAliasIndex and Library.Scheme[ReplaceAliasIndex] ~= nil then
        Library.Scheme[Index] = Library.Scheme[ReplaceAliasIndex]
        Library.Scheme[ReplaceAliasIndex] = nil

        return Library.Scheme[Index]
    end

    local AliasIndex = SchemeAlias[Index]
    if AliasIndex and Library.Scheme[AliasIndex] ~= nil then
        warn(string.format("Scheme Value %q is deprecated, please use %q instead.", Index, AliasIndex))
        return Library.Scheme[AliasIndex]
    end

    return Library.Scheme[Index]
end

local function GetTextStrokeColor(): Color3
    local Color = Library.Scheme.FontColor
    return (Color.R * 0.299 + Color.G * 0.587 + Color.B * 0.114) > 0.5 and Library.Scheme.DarkColor or Library.Scheme.WhiteColor
end

--// Basic Functions \\--
local function WaitForEvent(Event, Timeout, Condition)
    local Bindable = Instance.new("BindableEvent")
    local Connection = Event:Once(function(...)
        if not Condition or typeof(Condition) == "function" and Condition(...) then
            Bindable:Fire(true)
        else
            Bindable:Fire(false)
        end
    end)
    task.delay(Timeout, function()
        Connection:Disconnect()
        Bindable:Fire(false)
    end)

    local Result = Bindable.Event:Wait()
    Bindable:Destroy()

    return Result
end

local function IsMouseInput(Input: InputObject, IncludeM2: boolean?)
    return Input.UserInputType == Enum.UserInputType.MouseButton1
        or (IncludeM2 == true and Input.UserInputType == Enum.UserInputType.MouseButton2)
        or Input.UserInputType == Enum.UserInputType.Touch
end
local function IsClickInput(Input: InputObject, IncludeM2: boolean?)
    return IsMouseInput(Input, IncludeM2)
        and Input.UserInputState == Enum.UserInputState.Begin
        and Library.IsRobloxFocused
end
local function IsHoverInput(Input: InputObject)
    return (Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch)
        and Input.UserInputState == Enum.UserInputState.Change
end
local function IsDragInput(Input: InputObject, IncludeM2: boolean?)
    return IsMouseInput(Input, IncludeM2)
        and (Input.UserInputState == Enum.UserInputState.Begin or Input.UserInputState == Enum.UserInputState.Change)
        and Library.IsRobloxFocused
end
local function IsMouseClickInput(Input: InputObject)
    return Input.UserInputType == Enum.UserInputType.MouseButton1 or
        Input.UserInputType == Enum.UserInputType.MouseButton2 or
        Input.UserInputType == Enum.UserInputType.MouseButton3
end
local function IsMovementInput(Input: InputObject)
    return (Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch)
        and Library.IsRobloxFocused
end

local function GetTableSize(Table: { [any]: any })
    local Size = 0

    for _, _ in Table do
        Size += 1
    end

    return Size
end
local function IsSequentialArray(Table: { [any]: any })
    for Key in Table do
        if typeof(Key) ~= "number" or Key < 1 or Key % 1 ~= 0 then
            return false
        end
    end

    return true
end

local function IsDropdownDivider(Value: any): boolean
    return typeof(Value) == "table" and Value.DropdownDivider == true
end

function Library:DropdownDivider(Title: string?)
    return { DropdownDivider = true, Title = Title }
end

local function StopTween(Tween: TweenBase, Destroy: boolean?)
    if not Tween then
        return
    end

    if Tween.PlaybackState == Enum.PlaybackState.Playing then
        Tween:Cancel()
    end

    if Destroy == true then
        pcall(Tween.Destroy, Tween)
    end
end

local function Trim(Text: string)
    return Text:match("^%s*(.-)%s*$")
end
local function IsNumberPrefix(Text: string)
    return Text ~= "" and tonumber(Text .. "0") ~= nil
end
local function Round(Value, Rounding)
    assert(Rounding >= 0, "Invalid rounding number.")

    if Rounding == 0 then
        return math.floor(Value)
    end

    return tonumber(string.format("%." .. Rounding .. "f", Value))
end
local function ToUDim(Offset: number, ParentLength: number)
    local Whole = math.floor(Offset)
    if Offset == Whole or ParentLength <= 0 then
        return UDim.new(0, Whole)
    end

    return UDim.new((Offset - Whole) / ParentLength, Whole)
end

--// Fuzzy Search \\--
local function LowerText(Text: string): string
    return (Text:lower():gsub("[\195\206\208][\128-\191]", function(Char)
        local Code = utf8.codepoint(Char)
        if (Code >= 0xC0 and Code <= 0xDE and Code ~= 0xD7) or (Code >= 0x391 and Code <= 0x3AB) or (Code >= 0x410 and Code <= 0x42F) then
            return utf8.char(Code + 32)
        elseif Code >= 0x400 and Code <= 0x40F then
            return utf8.char(Code + 80)
        end

        return Char
    end))
end

local function FuzzyScore(Text: string, Search: string): (boolean, number)
    if Search == "" then
        return true, 0
    end
    if Text == "" then
        return false, 0
    end

    --// Fast path: literal substring match (also the best possible score) \\--
    local ExactIdx = Text:find(Search, 1, true)
    if ExactIdx then
        local PrevChar = ExactIdx > 1 and Text:sub(ExactIdx - 1, ExactIdx - 1) or ""
        local AtBoundary = ExactIdx == 1 or PrevChar:match("[%s%p_]") ~= nil

        return true, 1e5 - ExactIdx + (AtBoundary and 500 or 0) + (Search:len() * 5)
    end

    --// Fallback: fuzzy, in-order, non-consecutive character matching \\--
    local TextChars, SearchChars = {}, {}
    for Char in Text:gmatch(utf8.charpattern) do table.insert(TextChars, Char) end
    for Char in Search:gmatch(utf8.charpattern) do table.insert(SearchChars, Char) end

    local TextLen, SearchLen = #TextChars, #SearchChars
    if SearchLen > TextLen then
        return false, 0
    end

    local SearchIdx = 1
    local Score = 0
    local RunLength = 0
    local LastMatchIdx = 0

    for TextIdx = 1, TextLen do
        if SearchIdx > SearchLen then
            break
        end

        if TextChars[TextIdx] == SearchChars[SearchIdx] then
            local PrevChar = TextIdx > 1 and TextChars[TextIdx - 1] or ""
            local AtBoundary = TextIdx == 1 or PrevChar:match("[%s%p_]") ~= nil

            RunLength = (LastMatchIdx == TextIdx - 1) and (RunLength + 1) or 1
            Score += 1 + (AtBoundary and 6 or 0) + math.min(RunLength - 1, 5) * 3

            LastMatchIdx = TextIdx
            SearchIdx += 1
        end
    end

    if SearchIdx <= SearchLen then
        return false, 0 --// Not every Search character was found, in order
    end

    Score -= (LastMatchIdx - SearchLen) * 0.05 --// Slightly favour tighter matches
    return true, Score
end

local function NormalizeSearch(Search: string): string
    return (Search:gsub("%s+", ""))
end

local function TryFuzzyMatch(Text: any, Search: string): (boolean, number)
    if typeof(Text) ~= "string" or Text == "" then
        return false, 0
    end

    return FuzzyScore(LowerText(Text), Search)
end

local function FuzzyMatchScore(Text: any, Search: string): number
    if typeof(Text) ~= "string" or Text == "" then
        return 0
    end

    local Normalized = NormalizeSearch(LowerText(Text))
    local Matched, Score = FuzzyScore(Normalized, Search)
    if not Matched then
        return 0
    end

    if Normalized == Search then
        Score += 1000
    end

    return Score
end

local function MatchesSearch(ElementInfo, Search: string, ForceMatch: boolean?): boolean
    if not ElementInfo then
        return false
    end
    if ForceMatch then
        return true
    end

    if TryFuzzyMatch(ElementInfo.Text, Search) then
        return true
    end
    if TryFuzzyMatch(ElementInfo.Tooltip, Search) then
        return true
    end
    if TryFuzzyMatch(ElementInfo.DisabledTooltip, Search) then
        return true
    end

    --// Optional: search inside Dropdown value lists, so e.g. searching a specific option name reveals the Dropdown that contains it \\--
    if typeof(ElementInfo.Values) == "table" then
        local Checked = 0
        for Key, Value in ElementInfo.Values do
            Checked += 1
            if Checked > 200 then
                break
            end

            if IsDropdownDivider(Value) then
                continue
            end

            if TryFuzzyMatch(Value, Search) or (typeof(Value) ~= "string" and TryFuzzyMatch(tostring(Value), Search)) then
                return true
            end
            if typeof(Key) == "string" and TryFuzzyMatch(Key, Search) then
                return true
            end
        end
    end

    return false
end

local function GetPlayers(ExcludeLocalPlayer: boolean?)
    local PlayerList = Players:GetPlayers()

    if ExcludeLocalPlayer then
        local Idx = table.find(PlayerList, LocalPlayer)
        if Idx then
            table.remove(PlayerList, Idx)
        end
    end

    table.sort(PlayerList, function(Player1, Player2)
        return Player1.Name:lower() < Player2.Name:lower()
    end)

    return PlayerList
end
local function GetTeams()
    local TeamList = Teams:GetTeams()

    table.sort(TeamList, function(Team1, Team2)
        return Team1.Name:lower() < Team2.Name:lower()
    end)

    return TeamList
end

--// Deferred Layout \\--
local QueuedResizes = {}
local ResizeFlushQueued = false
local SearchUpdateQueued = false
local DependencyUpdateQueued = false

local function IsTabShown(Tab): boolean
    if Tab.ParentTab then
        return Tab.ParentTab.ActiveSubTab == Tab and Library.ActiveTab == Tab.ParentTab
    end

    return Library.ActiveTab == Tab
end

local function FlushResizes()
    ResizeFlushQueued = false

    local Boxes = QueuedResizes
    QueuedResizes = {}

    if Library.Unloaded then
        return
    end

    for Box in Boxes do
        if not Box.Destroyed then
            Box:Resize()
        end
    end
end

local function QueueResize(Box)
    if not Box or Box.Destroyed or not Box.Resize then
        return
    end

    local Tab = Box.Tab
    if not Box.PoppedOut and typeof(Tab) == "table" and Tab.Groupboxes and not IsTabShown(Tab) then
        Tab.DirtyBoxes = Tab.DirtyBoxes or {}
        Tab.DirtyBoxes[Box] = true
        return
    end

    QueuedResizes[Box] = true
    if ResizeFlushQueued then
        return
    end

    ResizeFlushQueued = true
    task.defer(FlushResizes)
end

local function FlushTabLayout(Tab)
    if not Tab then
        return
    end

    local Boxes = Tab.DirtyBoxes
    if Boxes then
        Tab.DirtyBoxes = nil

        for Box in Boxes do
            if not Box.Destroyed then
                Box:Resize(true)
            end
        end
    end

    if Tab.ActiveSubTab then
        FlushTabLayout(Tab.ActiveSubTab)
    end
end

local function QueueSearchUpdate()
    if SearchUpdateQueued then
        return
    end

    SearchUpdateQueued = true
    task.defer(function()
        SearchUpdateQueued = false

        if Library.Searching and not Library.Unloaded then
            Library:UpdateSearch(Library.SearchText)
        end
    end)
end

function Library:UpdateDependencyBoxes(Immediate: boolean?)
    if not Immediate then
        if DependencyUpdateQueued then
            return
        end

        DependencyUpdateQueued = true
        task.defer(Library.UpdateDependencyBoxes, Library, true)
        return
    end

    DependencyUpdateQueued = false
    if Library.Unloaded then
        return
    end

    for _, Depbox in Library.DependencyBoxes do
        Depbox:Update(true)
    end

    if Library.Searching then
        Library:UpdateSearch(Library.SearchText)
    end
end

function Library:UpdateAddons(Parent)
    if not Parent or not Parent.Addons then
        return
    end

    for _, Addon in Parent.Addons do
        Addon:Update()
    end
end

local function CheckDepbox(Box, Search, ForceVisible: boolean?)
    local VisibleElements = 0
    local BestScore = 0

    for _, ElementInfo in Box.Elements do
        if ElementInfo.Type == "Divider" then
            ElementInfo.Holder.Visible = false
            continue
        elseif ElementInfo.SubButton then
            --// Check if any of the Buttons Name matches with Search
            local Visible = false

            --// Check if Search matches Element's Name and if Element is Visible
            if MatchesSearch(ElementInfo, Search, ForceVisible) and ElementInfo.Visible then
                Visible = true
                BestScore = math.max(BestScore, FuzzyMatchScore(ElementInfo.Text, Search))
            else
                ElementInfo.Base.Visible = false
            end
            if MatchesSearch(ElementInfo.SubButton, Search, ForceVisible) and ElementInfo.SubButton.Visible then
                Visible = true
                BestScore = math.max(BestScore, FuzzyMatchScore(ElementInfo.SubButton.Text, Search))
            else
                ElementInfo.SubButton.Base.Visible = false
            end
            ElementInfo.Holder.Visible = Visible
            if Visible then
                VisibleElements += 1
            end

            continue
        end

        --// Check if Search matches Element's Name and if Element is Visible
        if ElementInfo.Text and MatchesSearch(ElementInfo, Search, ForceVisible) and ElementInfo.Visible then
            ElementInfo.Holder.Visible = true
            VisibleElements += 1
            BestScore = math.max(BestScore, FuzzyMatchScore(ElementInfo.Text, Search))
        else
            ElementInfo.Holder.Visible = false
        end
    end

    for _, Depbox in Box.DependencyBoxes do
        if not Depbox.Visible then
            continue
        end

        local DepVisible, DepScore = CheckDepbox(Depbox, Search, ForceVisible)
        VisibleElements += DepVisible
        if DepScore > BestScore then
            BestScore = DepScore
        end
    end

    Box.Holder.Visible = VisibleElements > 0
    return VisibleElements, BestScore
end
local function RestoreDepbox(Box)
    for _, ElementInfo in Box.Elements do
        ElementInfo.Holder.Visible = ElementInfo.Visible ~= false

        if ElementInfo.SubButton then
            ElementInfo.Base.Visible = ElementInfo.Visible
            ElementInfo.SubButton.Base.Visible = ElementInfo.SubButton.Visible
        end
    end

    for _, Depbox in Box.DependencyBoxes do
        RestoreDepbox(Depbox)
    end

    Box.Holder.Visible = Box.Visible
    if Box.Visible then
        Box:Resize()
    end
end

--// Pop Out
function SyncPopOutVisibility(Box: any)
    if not Box.PopOutFloat then
        return
    end

    Box.PopOutFloat.Visible = Box.BoxHolder.Visible ~= false and Box.Visible ~= false
end

local function RegisterPopOutClone(Source: Instance, Clone: Instance)
    local SourceProps = Library.Registry[Source]
    if SourceProps then
        local CloneProps = {}
        for Property, Index in SourceProps do
            if Property ~= "FontFace" then
                CloneProps[Property] = Index
            end
        end
        if next(CloneProps) then
            Library.Registry[Clone] = CloneProps
        end
    end

    local SourceChildren = Source:GetChildren()
    local CloneChildren = Clone:GetChildren()
    for Index = 1, math.min(#SourceChildren, #CloneChildren) do
        RegisterPopOutClone(SourceChildren[Index], CloneChildren[Index])
    end
end

local function DimPopOutClone(Root: GuiObject)
    for _, Descendant in Root:QueryDescendants("TextLabel, TextButton, TextBox") do
        Descendant.TextTransparency = math.max(Descendant.TextTransparency, 0.45)
    end

    for _, Descendant in Root:QueryDescendants("ImageLabel, ImageButton") do
        Descendant.ImageTransparency = math.max(Descendant.ImageTransparency, 0.45)
    end

    for _, Descendant in Root:QueryDescendants("GuiButton") do
        Descendant.Active = false
        Descendant.AutoButtonColor = false
    end
end

local function IsScreenPointOutsideMain(Point: Vector2): boolean
    local MainFrame = Library.Window and Library.Window.MainFrame
    if not MainFrame or not Library.Toggled or not MainFrame.Visible then
        return true
    end

    return not Library:MouseIsOverFrame(MainFrame, Point)
end

local function GetTopFloatAt(Point: Vector2): GuiObject?
    local Best: GuiObject? = nil
    local BestOrder = -math.huge
    local Floats = Library.Floats

    for _, Surface in Library.DraggableElements do
        if not Surface or not Surface.Parent or not Surface.Visible then
            continue
        end
        if Floats and Surface.Parent ~= Floats then
            continue
        end
        if not Library:MouseIsOverFrame(Surface, Point) then
            continue
        end

        local SiblingIndex = tonumber(select(2, pcall(function() return Surface:GetSiblingIndex() end))) or 0
        local Order = Surface.ZIndex * 100000 + SiblingIndex
        if Order >= BestOrder then
            BestOrder = Order
            Best = Surface
        end
    end

    return Best
end

local function GetPopOutBodyMaxHeight(Box: any, Reserved: number): number
    local Float = Box.PopOutFloat
    local ScreenGui = Library.ScreenGui
    if not Float or not ScreenGui then
        return math.huge
    end

    local Gap = 12 * Library.DPIScale
    local MaxBottom = ScreenGui.AbsolutePosition.Y + ScreenGui.AbsoluteSize.Y - Gap
    local Available = math.min(MaxBottom - Float.AbsolutePosition.Y, ScreenGui.AbsoluteSize.Y * 0.9)
    local ScreenMax = math.max(0, Available / Library.DPIScale - Reserved)

    local CustomMax = Box.PopOutMaxHeight
    if typeof(CustomMax) == "number" then
        return math.min(ScreenMax, math.max(0, CustomMax))
    end

    return ScreenMax
end

--// Search
local function ApplySearchToTab(Tab, Search)
    if not Tab then
        return false, 0
    end

    local HasVisible = false
    local BestScore = 0

    --// If the Tab itself matches Search (by name/description), don't filter out its contents -- pull everything in the Tab along with it \\--
    local TabMatches = TryFuzzyMatch(Tab.Name, Search) or TryFuzzyMatch(Tab.Description, Search)
    BestScore = math.max(BestScore, FuzzyMatchScore(Tab.Name, Search), FuzzyMatchScore(Tab.Description, Search))

    for _, Groupbox in Tab.Groupboxes do
        if Groupbox.Visible == false then
            continue
        end

        --// Optional: matching the Groupbox's own name/description reveals every element inside it, without needing each one to match too
        local GroupboxMatches = TabMatches or (TryFuzzyMatch(Groupbox.Name, Search) or TryFuzzyMatch(Groupbox.Description, Search))
        BestScore = math.max(BestScore, FuzzyMatchScore(Groupbox.Name, Search), FuzzyMatchScore(Groupbox.Description, Search))

        local VisibleElements = 0
        for _, ElementInfo in Groupbox.Elements do
            if ElementInfo.Type == "Divider" then
                ElementInfo.Holder.Visible = false
                continue
            elseif ElementInfo.SubButton then
                --// Check if any of the Buttons Name matches with Search
                local Visible = false
                if MatchesSearch(ElementInfo, Search, GroupboxMatches) and ElementInfo.Visible then
                    Visible = true
                    BestScore = math.max(BestScore, FuzzyMatchScore(ElementInfo.Text, Search))
                else
                    ElementInfo.Base.Visible = false
                end

                if MatchesSearch(ElementInfo.SubButton, Search, GroupboxMatches) and ElementInfo.SubButton.Visible then
                    Visible = true
                    BestScore = math.max(BestScore, FuzzyMatchScore(ElementInfo.SubButton.Text, Search))
                else
                    ElementInfo.SubButton.Base.Visible = false
                end

                ElementInfo.Holder.Visible = Visible
                if Visible then
                    VisibleElements += 1
                end

                continue
            end

            --// Check if Search matches Element's Name and if Element is Visible
            if ElementInfo.Text and MatchesSearch(ElementInfo, Search, GroupboxMatches) and ElementInfo.Visible then
                ElementInfo.Holder.Visible = true
                VisibleElements += 1
                BestScore = math.max(BestScore, FuzzyMatchScore(ElementInfo.Text, Search))
            else
                ElementInfo.Holder.Visible = false
            end
        end

        for _, Depbox in Groupbox.DependencyBoxes do
            if not Depbox.Visible then
                continue
            end

            local DepVisible, DepScore = CheckDepbox(Depbox, Search, GroupboxMatches)
            VisibleElements += DepVisible
            if DepScore > BestScore then
                BestScore = DepScore
            end
        end

        --// Update Groupbox Size and Visibility if found any element
        if VisibleElements > 0 then
            QueueResize(Groupbox)
            HasVisible = true
        end
        Groupbox.BoxHolder.Visible = VisibleElements > 0
        SyncPopOutVisibility(Groupbox)
    end

    for _, Tabbox in Tab.Tabboxes do
        local VisibleTabs = 0
        local VisibleElements = {}
        local SubTabScores = {}

        for _, SubTab in Tabbox.Tabs do
            VisibleElements[SubTab] = 0

            --// Optional: matching a Tabbox sub-tab's own name reveals every element inside it, without needing each one to match too
            local SubTabMatches = TabMatches or TryFuzzyMatch(SubTab.Name, Search)
            local SubScore = FuzzyMatchScore(SubTab.Name, Search)
            BestScore = math.max(BestScore, SubScore)

            for _, ElementInfo in SubTab.Elements do
                if ElementInfo.Type == "Divider" then
                    ElementInfo.Holder.Visible = false
                    continue
                elseif ElementInfo.SubButton then
                    --// Check if any of the Buttons Name matches with Search
                    local Visible = false
                    if MatchesSearch(ElementInfo, Search, SubTabMatches) and ElementInfo.Visible then
                        Visible = true
                        local ElementScore = FuzzyMatchScore(ElementInfo.Text, Search)
                        SubScore = math.max(SubScore, ElementScore)
                        BestScore = math.max(BestScore, ElementScore)
                    else
                        ElementInfo.Base.Visible = false
                    end

                    if MatchesSearch(ElementInfo.SubButton, Search, SubTabMatches) and ElementInfo.SubButton.Visible then
                        Visible = true
                        local ElementScore = FuzzyMatchScore(ElementInfo.SubButton.Text, Search)
                        SubScore = math.max(SubScore, ElementScore)
                        BestScore = math.max(BestScore, ElementScore)
                    else
                        ElementInfo.SubButton.Base.Visible = false
                    end

                    ElementInfo.Holder.Visible = Visible
                    if Visible then
                        VisibleElements[SubTab] += 1
                    end

                    continue
                end

                --// Check if Search matches Element's Name and if Element is Visible
                if ElementInfo.Text and MatchesSearch(ElementInfo, Search, SubTabMatches) and ElementInfo.Visible then
                    ElementInfo.Holder.Visible = true
                    VisibleElements[SubTab] += 1
                    local ElementScore = FuzzyMatchScore(ElementInfo.Text, Search)
                    SubScore = math.max(SubScore, ElementScore)
                    BestScore = math.max(BestScore, ElementScore)
                else
                    ElementInfo.Holder.Visible = false
                end
            end

            for _, Depbox in SubTab.DependencyBoxes do
                if not Depbox.Visible then
                    continue
                end

                local DepVisible, DepScore = CheckDepbox(Depbox, Search, SubTabMatches)
                VisibleElements[SubTab] += DepVisible
                SubScore = math.max(SubScore, DepScore)
                BestScore = math.max(BestScore, DepScore)
            end

            SubTabScores[SubTab] = SubScore
        end

        local BestSubTab = nil
        local BestSubScore = -1

        for SubTab, Visible in VisibleElements do
            SubTab.ButtonHolder.Visible = Visible > 0
            if Visible > 0 then
                VisibleTabs += 1
                HasVisible = true

                local SubScore = SubTabScores[SubTab] or 0
                if SubScore > BestSubScore then
                    BestSubScore = SubScore
                    BestSubTab = SubTab
                end
            end
        end

        local ActiveSubTab = Tabbox.ActiveTab
        local ActiveSubVisible = ActiveSubTab and (VisibleElements[ActiveSubTab] or 0) > 0
        local ActiveSubScore = ActiveSubTab and (SubTabScores[ActiveSubTab] or -1) or -1

        if ActiveSubVisible and ActiveSubScore >= BestSubScore then
            ActiveSubTab:Resize()
        elseif BestSubTab then
            BestSubTab:Show()
        end

        --// Update Tabbox Visibility if any visible
        Tabbox.BoxHolder.Visible = VisibleTabs > 0
        SyncPopOutVisibility(Tabbox)
    end

    return HasVisible, BestScore
end

local function ResetTab(Tab)
    if not Tab then
        return
    end

    for _, Groupbox in Tab.Groupboxes do
        for _, ElementInfo in Groupbox.Elements do
            ElementInfo.Holder.Visible = ElementInfo.Visible ~= false

            if ElementInfo.SubButton then
                ElementInfo.Base.Visible = ElementInfo.Visible
                ElementInfo.SubButton.Base.Visible = ElementInfo.SubButton.Visible
            end
        end

        for _, Depbox in Groupbox.DependencyBoxes do
            RestoreDepbox(Depbox)
        end

        QueueResize(Groupbox)
        Groupbox.BoxHolder.Visible = Groupbox.Visible ~= false
        SyncPopOutVisibility(Groupbox)
    end

    for _, Tabbox in Tab.Tabboxes do
        for _, SubTab in Tabbox.Tabs do
            for _, ElementInfo in SubTab.Elements do
                ElementInfo.Holder.Visible = ElementInfo.Visible ~= false

                if ElementInfo.SubButton then
                    ElementInfo.Base.Visible = ElementInfo.Visible
                    ElementInfo.SubButton.Base.Visible = ElementInfo.SubButton.Visible
                end
            end

            for _, Depbox in SubTab.DependencyBoxes do
                RestoreDepbox(Depbox)
            end

            SubTab.ButtonHolder.Visible = true
        end

        if Tabbox.ActiveTab then
            Tabbox.ActiveTab:Resize()
        end
        Tabbox.BoxHolder.Visible = true
        SyncPopOutVisibility(Tabbox)
    end
end

function Library:UpdateSearch(SearchText)
    Library.SearchText = SearchText

    local TabsToSearch = {}
    for _, Tab in Library.Tabs do
        if typeof(Tab) == "table" and not Tab.IsKeyTab and not Tab.IsCustomTab and not Tab.HasSubTabs then
            table.insert(TabsToSearch, Tab)
        end
    end

    for _, Tab in TabsToSearch do
        ResetTab(Tab)
    end

    local Search = NormalizeSearch(LowerText(SearchText))
    if Trim(Search) == "" then
        Library.Searching = false
        Library.LastSearchTab = nil
        return
    end
    if not Library.GlobalSearch and Library.ActiveTab and Library.ActiveTab.IsKeyTab then
        Library.Searching = false
        Library.LastSearchTab = nil
        return
    end

    Library.Searching = true

    local BestTab = nil
    local BestScore = -1
    local ActiveScore = -1
    local ActiveHasVisible = false
    local CurrentTab = Library.ActiveTab and (Library.ActiveTab.ActiveSubTab or Library.ActiveTab)

    for _, Tab in TabsToSearch do
        local HasVisible, Score = ApplySearchToTab(Tab, Search)
        if not HasVisible then
            continue
        end

        if Tab == CurrentTab then
            ActiveHasVisible = true
            ActiveScore = Score
        end
        if Score > BestScore then
            BestScore = Score
            BestTab = Tab
        end
    end

    if not Library.GlobalSearch then
        for _, Tab in TabsToSearch do
            if Tab ~= BestTab then
                ResetTab(Tab)
            end
        end
    end

    local StayOnActive = ActiveHasVisible and ActiveScore >= BestScore
    if StayOnActive and Library.ActiveTab then
        Library.ActiveTab:RefreshSides()
    elseif BestTab then
        local SearchMarker = SearchText
        task.defer(function()
            if Library.SearchText ~= SearchMarker then
                return
            end

            local Current = Library.ActiveTab and (Library.ActiveTab.ActiveSubTab or Library.ActiveTab)
            if Current ~= BestTab then
                BestTab:Show()
            elseif Library.ActiveTab then
                Library.ActiveTab:RefreshSides()
            end
        end)
    end

    Library.LastSearchTab = nil
end

function Library:AddToRegistry(Instance, Properties)
    Library.Registry[Instance] = Properties
end

function Library:RemoveFromRegistry(Instance)
    Library.Registry[Instance] = nil
end

function Library:UpdateColorsUsingRegistry()
    for Instance, Properties in Library.Registry do
        for Property, Index in Properties do
            local SchemeValue = GetSchemeValue(Index)

            if SchemeValue or typeof(Index) == "function" then
                Instance[Property] = SchemeValue or Index()
            end
        end
    end
end

function Library:SetDPIScale(DPIScale: number)
    Library.DPIScale = DPIScale / 100
    Library.MinSize = Library.OriginalMinSize * Library.DPIScale

    for _, UIScale in Library.Scales do
        UIScale.Scale = Library.DPIScale - (tonumber(Library.ScalesOffset[UIScale]) or 0)
    end

    for _, Option in Options do
        if Option.Type == "Dropdown" then
            Option:RecalculateListSize()
            Option:RefreshPool()
        end
    end

    for _, Notification in Library.Notifications do
        Notification:Resize()
    end
end

function Library:GiveSignal(Connection: RBXScriptConnection | RBXScriptSignal)
    local ConnectionType = typeof(Connection)
    if Connection and (ConnectionType == "RBXScriptConnection" or ConnectionType == "RBXScriptSignal") then
        table.insert(Library.Signals, Connection)
    end

    return Connection
end

function IsValidCustomIcon(Icon: string)
    return typeof(Icon) == "string" and (Icon:match("^rbxasset://textures/") or Icon:match("roblox%.com/asset/%?id=") or Icon:match("rbxthumb://type="))
end

local function IsCustomAssetIcon(Icon: string, IncludeAssetId: boolean)
    return typeof(Icon) == "string" and (Icon:match("^content://") or (Icon:match("^rbxasset://%x+/") or Icon:match("^rbxasset://[^/]+/")) or (IncludeAssetId == true and Icon:match("^rbxassetid://")))
end

type Icon = {
    Url: string,
    Id: number,
    IconName: string,
    ImageRectOffset: Vector2,
    ImageRectSize: Vector2,
    FontFace: Font?,
    Text: string?,
    Custom: boolean?,
}

type IconModule = {
    Icons: { string },
    GetAsset: (Name: string) -> Icon?,
}

local FetchIcons = false
local Icons: IconModule | nil = nil

function Library:GetIcon(IconName: string): Icon?
    if not FetchIcons or not Icons then
        return nil
    end

    local Success, Icon = pcall(Icons.GetAsset, IconName)
    return if Success then Icon else nil
end

function Library:GetCustomIcon(IconName: string): any
    if not IconName then
        return nil
    end

    if tonumber(IconName) then
        IconName = string.format("rbxassetid://%s", tostring(IconName))
    end

    if IsCustomAssetIcon(IconName, true) then
        return {
            Url = IconName,
            ImageRectOffset = Vector2.zero,
            ImageRectSize = Vector2.zero,
        }
    elseif IsValidCustomIcon(IconName) then
        return {
            Url = IconName,
            ImageRectOffset = Vector2.zero,
            ImageRectSize = Vector2.zero,
            Custom = true,
        }
    end

    local LucideIcon = Library:GetIcon(IconName)
    if LucideIcon then
        return LucideIcon
    end

    return nil
end

function Library:Validate(Table: { [string]: any }, Template: { [string]: any }): { [string]: any }
    if typeof(Table) ~= "table" then
        return Template
    end

    for k, v in Template do
        if typeof(k) == "number" then
            continue
        end

        if typeof(v) == "table" then
            Table[k] = Library:Validate(Table[k], v)
        elseif Table[k] == nil then
            Table[k] = v
        end
    end

    return Table
end

--// Creator Functions \\--
local function FillInstance(Table: { [string]: any }, Instance: GuiObject)
    local ThemeProperties = Library.Registry[Instance] or {}

    for key, value in Table do
        if key == "Parent" then
            continue
        end

        if key ~= "Text" then
            local SchemeValue = GetSchemeValue(value)

            if SchemeValue or typeof(value) == "function" then
                ThemeProperties[key] = value
                value = SchemeValue or value()
            else
                ThemeProperties[key] = nil
            end
        end

        Instance[key] = value
    end

    if next(ThemeProperties) ~= nil then
        Library.Registry[Instance] = ThemeProperties
    end

    if Table.Parent ~= nil then
        Instance.Parent = Table.Parent
    end
end

local function New(ClassName: string, Properties: { [string]: any }): any
    local Instance = Instance.new(ClassName)

    if Templates[ClassName] then
        FillInstance(Templates[ClassName], Instance)
    end

    if Properties["Parent"] and not Properties["ZIndex"] then
        pcall(function()
            Instance.ZIndex = Properties.Parent.ZIndex
        end)
    end

    FillInstance(Properties, Instance)
    return Instance
end

--// Icon Instances \\--
local IconTextProperties = { ImageColor3 = "TextColor3", ImageTransparency = "TextTransparency" }
local IconSharedProperties = { "Name", "AnchorPoint", "Position", "Size", "SizeConstraint", "LayoutOrder", "ZIndex", "Visible", "Rotation", "ImageColor3", "ImageTransparency" }

local function IconProperties(ClassName: string, Properties: { [string]: any }): { [string]: any }
    if ClassName ~= "TextLabel" and ClassName ~= "TextButton" then
        return Properties
    end

    local Mapped: { [string]: any } = {}
    for Property, Value in Properties do
        Mapped[IconTextProperties[Property] or Property] = Value
    end

    return Mapped
end

local function IsFontIcon(Icon: Icon?): boolean
    return Icon ~= nil and Icon.FontFace ~= nil
end

local function ImageContent(Icon: Icon?): { [string]: any }
    return {
        Image = Icon and Icon.Url or "",
        ImageRectOffset = Icon and Icon.ImageRectOffset or Vector2.zero,
        ImageRectSize = Icon and Icon.ImageRectSize or Vector2.zero,
    }
end

local function SetIconProperties(Target: GuiObject, Properties: { [string]: any })
    FillInstance(IconProperties(Target.ClassName, Properties), Target)
end

local function TweenIcon(Target: GuiObject, Properties: { [string]: any }): Tween
    local Tween = TweenService:Create(Target, Library.TweenInfo, IconProperties(Target.ClassName, Properties))
    Tween:Play()

    return Tween
end

function Library:CreateIcon(Icon: Icon?, Properties: { [string]: any }?, IsButton: boolean?): GuiObject
    local IsFont = IsFontIcon(Icon)
    local ClassName = (if IsFont then "Text" else "Image") .. (if IsButton then "Button" else "Label")

    local Merged: { [string]: any } = {
        BackgroundTransparency = 1,
        ImageColor3 = Color3.new(1, 1, 1),
    }

    if not IsFont then
        Merged.ScaleType = Enum.ScaleType.Fit
    end

    if Properties then
        for Property, Value in Properties do
            Merged[Property] = Value
        end
    end

    return Library:ApplyIcon(New(ClassName, IconProperties(ClassName, Merged)), Icon)
end

function Library:ApplyIcon(Target: GuiObject, Icon: Icon?): GuiObject
    local IsFont = IsFontIcon(Icon)
    local IsText = Target:IsA("TextLabel") or Target:IsA("TextButton")

    if IsFont ~= IsText then
        local Theme = Library.Registry[Target] or {}
        local Properties: { [string]: any } = { Parent = Target.Parent }

        for _, Property in IconSharedProperties do
            local Source = if IsText then IconTextProperties[Property] or Property else Property
            Properties[Property] = if Theme[Source] ~= nil then Theme[Source] else (Target :: any)[Source]
        end

        local Replacement = Library:CreateIcon(Icon, Properties, Target:IsA("GuiButton"))
        Library:RemoveFromRegistry(Target)
        Target:Destroy()

        return Replacement
    end

    if IsFont and Icon then
        FillInstance({
            FontFace = Icon.FontFace,
            RichText = false,
            Text = Icon.Text,
            TextScaled = true,
        }, Target)

        if not Target:FindFirstChild("IconPadding") then
            New("UIPadding", {
                Name = "IconPadding",
                PaddingLeft = UDim.new(-0.5, -0.5),
                PaddingRight = UDim.new(-0.5, 0),
                Parent = Target,
            })
        end
    else
        FillInstance(ImageContent(Icon), Target)
    end

    return Target
end

--// DEPRECATED
function Library:ApplyLucideIcon(ImageGui: ImageLabel | ImageButton, Icon: Icon, Rotation: number?)
    warn("Obsidian:ApplyLucideIcon is deprecated, please use Obsidian:CreateIcon or Obsidian:ApplyIcon instead.")

    ImageGui.Rotation = Rotation or ImageGui.Rotation
    FillInstance(ImageContent(Icon), ImageGui)
end

--// Main Instances \\-
local function SafeParentUI(Instance: Instance, Parent: Instance | () -> Instance)
    local success, _error = pcall(function()
        if not Parent then
            Parent = CoreGui
        end

        local DestinationParent
        if typeof(Parent) == "function" then
            DestinationParent = Parent()
        else
            DestinationParent = Parent
        end

        Instance.Parent = DestinationParent
    end)

    if not (success and Instance.Parent) then
        Instance.Parent = Library.LocalPlayer:WaitForChild("PlayerGui", math.huge)
    end
end

local function ParentUI(UI: Instance, SkipHiddenUI: boolean?)
    if SkipHiddenUI then
        SafeParentUI(UI, CoreGui)
        return
    end

    pcall(protectgui, UI)
    SafeParentUI(UI, gethui)
end

local function SetAlwaysOnTop(Gui: ScreenGui, Enabled: boolean)
    if not Gui then
        return
    end

    pcall(function()
        if sethiddenproperty then
            sethiddenproperty(Gui, "OnTopOfCoreBlur", Enabled)
        elseif setscriptable then
            setscriptable(Gui, "OnTopOfCoreBlur", true)
            Gui.OnTopOfCoreBlur = Enabled
            setscriptable(Gui, "OnTopOfCoreBlur", false)
        end
    end)
end

local ScreenGui = New("ScreenGui", {
    Name = "Obsidian",
    DisplayOrder = 998,
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
ParentUI(ScreenGui)
Library.ScreenGui = ScreenGui

ScreenGui.DescendantRemoving:Connect(function(Instance)
    task.defer(function()
        if Instance.Parent and Instance:IsDescendantOf(ScreenGui) then
            return
        end

        Library:RemoveFromRegistry(Instance)
    end)
end)

local ModalElement = New("TextButton", {
    BackgroundTransparency = 1,
    Modal = false,
    Size = UDim2.fromScale(0, 0),
    AnchorPoint = Vector2.zero,
    Text = "",
    ZIndex = -999,
    Parent = ScreenGui,
})

--// Floats and Overlays
local Floats = New("Frame", {
    BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1),
    ZIndex = 10,
    Active = false,
    Parent = ScreenGui,
})

local Overlay = New("Frame", {
    BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1),
    ZIndex = 20,
    Active = false,
    Parent = ScreenGui,
})

Library.Floats = Floats
Library.Overlay = Overlay

--// Cursor
local Cursor
local CursorCross
local InnerCross = {}
local CursorCustomImage
do
    Cursor = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(1, 1),
        Visible = false,
        ZIndex = 11000,
        Parent = ScreenGui,
    })

    CursorCross = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(11, 11),
        Parent = Cursor,
    })

    New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = "DarkColor",
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(1, 0, 0, 3),
        ZIndex = 1,
        Parent = CursorCross,
    })
    table.insert(InnerCross, New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = "WhiteColor",
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(1, -2, 0, 1),
        ZIndex = 2,
        Parent = CursorCross,
    }))

    New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = "DarkColor",
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(0, 3, 1, 0),
        ZIndex = 1,
        Parent = CursorCross,
    })
    table.insert(InnerCross, New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = "WhiteColor",
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(0, 1, 1, -2),
        ZIndex = 2,
        Parent = CursorCross,
    }))

    CursorCustomImage = Library:CreateIcon(nil, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(20, 20),
        ZIndex = 3,
        Visible = false,
        Parent = Cursor,
    })
end

local function RestoreMouseIcon()
    pcall(function()
        RunService:UnbindFromRenderStep(Library.ShowCursorBinding)
        RunService.RenderStepped:Wait()
    end)

    UserInputService.MouseIconEnabled = Library.OriginalMouseIconEnabled
    if Cursor then Cursor.Visible = false end
end

--// Notification \\--
local NotificationArea
local NotifyOrder = {}
do
    NotificationArea = New("Frame", {
        AnchorPoint = Vector2.new(1, 0),
        BackgroundTransparency = 1,
        Position = UDim2.new(1, -6, 0, 6),
        Size = UDim2.new(0, 300, 1, -6),
        ZIndex = 200,
        Parent = ScreenGui,
    })
    table.insert(
        Library.Scales,
        New("UIScale", {
            Parent = NotificationArea,
        })
    )
end

--// Icons \\--
local CheckIcon, ArrowIcon, ResizeIcon, KeyIcon, MoveIcon, PopOutIcon, CloseIcon, SettingsIcon
function Library:SetIconModule(module: IconModule)
    FetchIcons = true
    Icons = module

    CheckIcon = Library:GetIcon("check")
    ArrowIcon = Library:GetIcon("chevron-up")
    ResizeIcon = Library:GetIcon("move-diagonal-2")
    KeyIcon = Library:GetIcon("key")
    MoveIcon = Library:GetIcon("move")
    PopOutIcon = Library:GetIcon("square-arrow-down-left")
    CloseIcon = Library:GetIcon("x")
    SettingsIcon = Library:GetIcon("settings")
end

local OnlineFetchIcons, OnlineIcons = pcall(function()
    return (loadstring(
        game:HttpGet("https://raw.githubusercontent.com/notpoiu/Molto/refs/heads/main/source.lua")
    ) :: () -> IconModule)()
end)
do
    if OnlineFetchIcons and OnlineIcons then
        OnlineIcons.SetProvider("lucide")
        Library:SetIconModule(OnlineIcons)
    else
        OnlineFetchIcons, OnlineIcons = pcall(function()
            return (loadstring(
                game:HttpGet("https://raw.githubusercontent.com/notpoiu/lucide-roblox-direct/refs/heads/main/source.lua")
            ) :: () -> IconModule)()
        end)

        if OnlineFetchIcons and OnlineIcons then
            Library:SetIconModule(OnlineIcons)
        end
    end
end

--// Lib Functions \\--
Library.Cursor = {}

function Library.Cursor:ResetCross()
    for _, Inner in InnerCross do
        Library.Registry[Inner].BackgroundColor3 = "WhiteColor"
        Inner.BackgroundColor3 = Library.Scheme.WhiteColor
    end
end

function Library.Cursor:ResetIcon()
    CursorCross.Visible = true
    CursorCustomImage.Visible = false
    CursorCustomImage.Size = UDim2.fromOffset(20, 20)
    SetIconProperties(CursorCustomImage, { ImageColor3 = Color3.new(1, 1, 1) })
end

function Library.Cursor:ResetCursor()
    Library.Cursor:ResetCross()
    Library.Cursor:ResetIcon()
end

function Library.Cursor:ChangeCrossColor(Color: Color3)
    assert(typeof(Color) == "Color3", "Color3 expected.")
    for _, Inner in InnerCross do
        Inner.BackgroundColor3 = Color
        Library.Registry[Inner].BackgroundColor3 = nil
    end
end

function Library.Cursor:ChangeIcon(ImageId: string)
    if not ImageId or ImageId == "" then
        Library.Cursor:ResetIcon()
        return
    end

    local Icon = Library:GetCustomIcon(ImageId)
    assert(Icon, "Image must be a valid Roblox asset or a valid URL or a valid lucide icon.")

    CursorCross.Visible = false
    CursorCustomImage = Library:ApplyIcon(CursorCustomImage, Icon)
    CursorCustomImage.Visible = true
end

function Library.Cursor:ChangeIconColor(Color: Color3)
    assert(typeof(Color) == "Color3", "Color3 expected.")
    SetIconProperties(CursorCustomImage, { ImageColor3 = Color })
end

function Library.Cursor:ChangeIconSize(Size: UDim2)
    assert(typeof(Size) == "UDim2", "UDim2 expected.")
    CursorCustomImage.Size = Size
end

--// DEPRECATED
function Library:ChangeCursorCrossColor(Color: Color3)
    warn("Obsidian:ChangeCursorCrossColor is deprecated, please use Obsidian.Cursor:ChangeCrossColor instead.")
    Library.Cursor:ChangeCrossColor(Color)
end

--// DEPRECATED
function Library:ResetCursorCross()
    warn("Obsidian:ResetCursorCross is deprecated, please use Obsidian.Cursor:ResetCross instead.")
    Library.Cursor:ResetCross()
end

--// DEPRECATED
function Library:ChangeCursorIcon(ImageId: string)
    warn("Obsidian:ChangeCursorIcon is deprecated, please use Obsidian.Cursor:ChangeIcon instead.")
    Library.Cursor:ChangeIcon(ImageId)
end

--// DEPRECATED
function Library:ChangeCursorIconColor(Color: Color3)
    warn("Obsidian:ChangeCursorIconColor is deprecated, please use Obsidian.Cursor:ChangeIconColor instead.")
    Library.Cursor:ChangeIconColor(Color)
end

--// DEPRECATED
function Library:ChangeCursorIconSize(Size: UDim2)
    warn("Obsidian:ChangeCursorIconSize is deprecated, please use Obsidian.Cursor:ChangeIconSize instead.")
    Library.Cursor:ChangeIconSize(Size)
end

--// DEPRECATED
function Library:ResetCursorIcon()
    warn("Obsidian:ResetCursorIcon is deprecated, please use Obsidian.Cursor:ResetIcon instead.")
    Library.Cursor:ResetIcon()
end

--// Colors \\--
function Library:GetBetterColor(Color: Color3, Add: number): Color3
    Add = Add * (Library.IsLightTheme and -4 or 2)
    return Color3.fromRGB(
        math.clamp(Color.R * 255 + Add, 0, 255),
        math.clamp(Color.G * 255 + Add, 0, 255),
        math.clamp(Color.B * 255 + Add, 0, 255)
    )
end

function Library:GetLighterColor(Color: Color3): Color3
    local H, S, V = Color:ToHSV()
    return Color3.fromHSV(H, math.max(0, S - 0.1), math.min(1, V + 0.1))
end

function Library:GetDarkerColor(Color: Color3): Color3
    local H, S, V = Color:ToHSV()
    return Color3.fromHSV(H, S, V / 2)
end

function Library:GetKeyString(KeyCode: Enum.KeyCode)
    if KeyCode.EnumType == Enum.KeyCode and KeyCode.Value > 33 and KeyCode.Value < 127 then
        return string.char(KeyCode.Value)
    end

    return KeyCode.Name
end

function Library:GetTextBounds(Text: string, Font: Font, Size: number, Width: number?): (number, number)
    local Scale = Library.DPIScale
    local Params = Instance.new("GetTextBoundsParams")
    Params.Text = Text
    Params.RichText = true
    Params.Font = Font
    Params.Size = Size * Scale
    if Width then
        Params.Width = Width * Scale
    else
        Params.Width = workspace.CurrentCamera.ViewportSize.X - 32
    end

    local Bounds = TextService:GetTextBoundsAsync(Params)
    return math.ceil(Bounds.X / Scale), math.ceil(Bounds.Y / Scale)
end

function Library:MouseIsOverFrame(Frame: GuiObject, Mouse: Vector2): boolean
    local AbsPos, AbsSize = Frame.AbsolutePosition, Frame.AbsoluteSize
    return Mouse.X >= AbsPos.X
        and Mouse.X <= AbsPos.X + AbsSize.X
        and Mouse.Y >= AbsPos.Y
        and Mouse.Y <= AbsPos.Y + AbsSize.Y
end

function Library:IsInsideFrame(ParentFrame: GuiObject, Frame: GuiObject)
    local GuiPos = Frame.AbsolutePosition
    local GuiSize = Frame.AbsoluteSize

    local FramePos = ParentFrame.AbsolutePosition
    local FrameSize = ParentFrame.AbsoluteSize

    return GuiPos.X >= FramePos.X
        and GuiPos.X + GuiSize.X <= FramePos.X + FrameSize.X
        and GuiPos.Y >= FramePos.Y
        and GuiPos.Y + GuiSize.Y <= FramePos.Y + FrameSize.Y
end

function Library:SafeCallback(Func: (...any) -> ...any, ...: any)
    if not (Func and typeof(Func) == "function") then
        return
    end

    local Result = table.pack(xpcall(Func, function(Error)
        task.defer(error, debug.traceback(Error, 2))
        if Library.NotifyOnError and Library.Notify then
            Library:Notify(Error)
        end

        return Error
    end, ...))

    if not Result[1] then
        return nil
    end

    return table.unpack(Result, 2, Result.n)
end

function GetOverlappingDraggable(UI: GuiObject, TargetPos: Vector2?)
    local Pos1 = TargetPos or UI.AbsolutePosition
    local Size1 = UI.AbsoluteSize

    for _, Other in ipairs(Library.DraggableElements) do
        if Other == UI or not Other.Visible or not Other.Parent then
            continue
        end

        local Pos2 = Other.AbsolutePosition
        local Size2 = Other.AbsoluteSize

        if Pos1.X < Pos2.X + Size2.X and
            Pos1.X + Size1.X > Pos2.X and
            Pos1.Y < Pos2.Y + Size2.Y and
            Pos1.Y + Size1.Y > Pos2.Y then
            return Other
        end
    end

    return nil
end

function GetNonOverlappingPosition(UI: GuiObject, StartPos: UDim2?)
    local ScreenSize = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)) - Vector2.new(100, 100)
    local Start = StartPos and Vector2.new(StartPos.X.Offset, StartPos.Y.Offset) or Vector2.new(6, 6)
    local Padding = 6

    local CurrentX = Start.X
    local CurrentY = Start.Y

    local Size = UI.AbsoluteSize
    if Size.X == 0 and Size.Y == 0 then
        RunService.RenderStepped:Wait()
        Size = UI.AbsoluteSize
    end

    if Size.X == 0 then Size = Vector2.new(150, 40) end

    local MaxXInColumn = Size.X

    while true do
        local Obstacle = GetOverlappingDraggable(UI, Vector2.new(CurrentX, CurrentY))
        if not Obstacle then
            break
        end

        if Obstacle.AbsoluteSize.X > MaxXInColumn then
            MaxXInColumn = Obstacle.AbsoluteSize.X
        end

        local NextY = Obstacle.AbsolutePosition.Y + Obstacle.AbsoluteSize.Y + Padding
        if NextY + Size.Y > ScreenSize.Y - Padding then
            local NextX = CurrentX + MaxXInColumn + Padding

            if NextX + Size.X > ScreenSize.X - Padding then
                break
            end

            CurrentY = Start.Y
            CurrentX = NextX
            MaxXInColumn = Size.X
        else
            CurrentY = NextY
        end
    end

    return UDim2.fromOffset(CurrentX, CurrentY)
end

function PositionDraggable(UI: GuiObject, StartPos: UDim2?)
    UI.Position = GetNonOverlappingPosition(UI, StartPos)
end

--// Window Snapping \\--
local function GetCoreGuiInset(): (Vector2, Vector2)
    local Success, TopLeft, BottomRight = pcall(function()
        return GuiService:GetGuiInset()
    end)

    if Success and TopLeft and BottomRight then
        return TopLeft, BottomRight
    end

    return Vector2.zero, Vector2.zero
end

local function GetSnapEdges(ElemSize: Vector2, ViewportSize: Vector2, Margin: number, AvoidCoreGui: boolean)
    local SafeMin, SafeMax = Vector2.zero, ViewportSize

    if AvoidCoreGui then
        local TopLeftInset, BottomRightInset = GetCoreGuiInset()
        SafeMin = TopLeftInset
        SafeMax = ViewportSize - BottomRightInset
    end

    local TargetsX = {
        LeftEdge = SafeMin.X + Margin,
        Center = SafeMin.X + (SafeMax.X - SafeMin.X - ElemSize.X) / 2,
        RightEdge = SafeMax.X - ElemSize.X - Margin,
    }
    local TargetsY = {
        TopEdge = SafeMin.Y + Margin,
        Center = SafeMin.Y + (SafeMax.Y - SafeMin.Y - ElemSize.Y) / 2,
        BottomEdge = SafeMax.Y - ElemSize.Y - Margin,
    }

    return TargetsX, TargetsY
end

local function GetClosestSnapTarget(Value: number, Targets: { [string]: number }, Distance: number): (number?, string?)
    local ClosestName, ClosestValue, ClosestDist = nil, nil, Distance

    for Name, Target in Targets do
        local Dist = math.abs(Value - Target)
        if Dist <= ClosestDist then
            ClosestDist = Dist
            ClosestName = Name
            ClosestValue = Target
        end
    end

    return ClosestValue, ClosestName
end

local function GetSnapGuideOffset(Name: string, SnappedValue: number, ElemDimension: number): number
    if Name == "RightEdge" or Name == "BottomEdge" then
        return SnappedValue + ElemDimension
    elseif Name == "Center" then
        return SnappedValue + ElemDimension / 2
    end

    return SnappedValue -- LeftEdge / TopEdge
end

function Library:MakeDraggable(
    UI: GuiObject,
    DragFrame: GuiObject,
    IgnoreToggled: boolean?,
    IsMainWindow: boolean?,
    SnapConfig: { Enabled: boolean, Distance: number?, Margin: number?, AvoidCoreGui: boolean? }?
)
    local StartPos
    local FramePos
    local Dragging = false
    local Changed
    local InputBegan
    local InputChanged

    local SnapGuideX, SnapGuideY

    local function GetSnapGuides()
        if not SnapGuideX then
            SnapGuideX = New("Frame", {
                BackgroundColor3 = "AccentColor",
                BackgroundTransparency = 0.25,
                BorderSizePixel = 0,
                AnchorPoint = Vector2.new(0.5, 0),
                Size = UDim2.new(0, 2, 1, 0),
                Visible = false,
                ZIndex = 10000,
                Parent = ScreenGui,
            })
        end

        if not SnapGuideY then
            SnapGuideY = New("Frame", {
                BackgroundColor3 = "AccentColor",
                BackgroundTransparency = 0.25,
                BorderSizePixel = 0,
                AnchorPoint = Vector2.new(0, 0.5),
                Size = UDim2.new(1, 0, 0, 2),
                Visible = false,
                ZIndex = 10000,
                Parent = ScreenGui,
            })
        end

        return SnapGuideX, SnapGuideY
    end

    local function HideSnapGuides()
        if SnapGuideX then
            SnapGuideX.Visible = false
        end
        if SnapGuideY then
            SnapGuideY.Visible = false
        end
    end

    InputBegan = DragFrame.InputBegan:Connect(function(Input: InputObject)
        if not IsClickInput(Input) or IsMainWindow and Library.CantDragForced then
            return
        end

        StartPos = Input.Position
        FramePos = UI.Position
        Dragging = true

        Changed = Input.Changed:Connect(function()
            if Input.UserInputState ~= Enum.UserInputState.End then
                return
            end

            Dragging = false
            HideSnapGuides()

            if Changed and Changed.Connected then
                Changed:Disconnect()
                Changed = nil
            end
        end)
    end)

    InputChanged = UserInputService.InputChanged:Connect(function(Input: InputObject)
        if
            (not IgnoreToggled and not Library.Toggled)
            or (IsMainWindow and Library.CantDragForced)
            or not (ScreenGui and ScreenGui.Parent)
        then
            Dragging = false
            HideSnapGuides()

            if Changed and Changed.Connected then
                Changed:Disconnect()
                Changed = nil
            end

            return
        end

        if Dragging and IsHoverInput(Input) then
            local Delta = Input.Position - StartPos
            local NewX = FramePos.X.Offset + Delta.X
            local NewY = FramePos.Y.Offset + Delta.Y

            if SnapConfig and SnapConfig.Enabled then
                local ViewportSize = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)
                local Distance = SnapConfig.Distance or 28
                local Margin = SnapConfig.Margin or 8

                local AbsX = FramePos.X.Scale * ViewportSize.X + NewX
                local AbsY = FramePos.Y.Scale * ViewportSize.Y + NewY

                local ElemSize = UI.AbsoluteSize
                local TargetsX, TargetsY = GetSnapEdges(ElemSize, ViewportSize, Margin, SnapConfig.AvoidCoreGui ~= false)
                local SnappedX, SnappedXName = GetClosestSnapTarget(AbsX, TargetsX, Distance)
                local SnappedY, SnappedYName = GetClosestSnapTarget(AbsY, TargetsY, Distance)

                if SnappedX then
                    NewX = SnappedX - FramePos.X.Scale * ViewportSize.X
                end
                if SnappedY then
                    NewY = SnappedY - FramePos.Y.Scale * ViewportSize.Y
                end

                local GuideX, GuideY = GetSnapGuides()
                GuideX.Visible = SnappedX ~= nil
                if SnappedX then
                    GuideX.Position = UDim2.fromOffset(GetSnapGuideOffset(SnappedXName, SnappedX, ElemSize.X), 0)
                end

                GuideY.Visible = SnappedY ~= nil
                if SnappedY then
                    GuideY.Position = UDim2.fromOffset(0, GetSnapGuideOffset(SnappedYName, SnappedY, ElemSize.Y))
                end
            end

            UI.Position = UDim2.new(FramePos.X.Scale, NewX, FramePos.Y.Scale, NewY)
        end
    end)

    Library:GiveSignal(InputChanged)
    Library:GiveSignal(InputBegan)

    UI.Destroying:Once(function()
        if InputChanged and InputChanged.Connected then
            InputChanged:Disconnect()
        end

        if InputBegan and InputBegan.Connected then
            InputBegan:Disconnect()
        end

        if Changed and Changed.Connected then
            Changed:Disconnect()
        end

        if SnapGuideX then
            SnapGuideX:Destroy()
        end
        if SnapGuideY then
            SnapGuideY:Destroy()
        end

        local IdxChanged = table.find(Library.Signals, InputChanged)
        if IdxChanged then
            table.remove(Library.Signals, IdxChanged)
        end

        local IdxBegan = table.find(Library.Signals, InputBegan)
        if IdxBegan then
            table.remove(Library.Signals, IdxBegan)
        end
    end)
end

function Library:MakeResizable(UI: GuiObject, DragFrame: GuiObject, Callback: () -> ()?)
    local StartPos
    local FrameSize
    local Dragging = false
    local Changed
    local InputBegan
    local InputChanged

    InputBegan = DragFrame.InputBegan:Connect(function(Input: InputObject)
        if not IsClickInput(Input) then
            return
        end

        StartPos = Input.Position
        FrameSize = UI.Size
        Dragging = true

        Changed = Input.Changed:Connect(function()
            if Input.UserInputState ~= Enum.UserInputState.End then
                return
            end

            Dragging = false
            if Changed and Changed.Connected then
                Changed:Disconnect()
                Changed = nil
            end
        end)
    end)

    InputChanged = UserInputService.InputChanged:Connect(function(Input: InputObject)
        if not UI.Visible or not (ScreenGui and ScreenGui.Parent) then
            Dragging = false
            if Changed and Changed.Connected then
                Changed:Disconnect()
                Changed = nil
            end

            return
        end

        if Dragging and IsHoverInput(Input) then
            local Delta = Input.Position - StartPos
            UI.Size = UDim2.new(
                FrameSize.X.Scale,
                math.clamp(FrameSize.X.Offset + Delta.X, Library.MinSize.X, math.huge),
                FrameSize.Y.Scale,
                math.clamp(FrameSize.Y.Offset + Delta.Y, Library.MinSize.Y, math.huge)
            )
            if Callback then
                Library:SafeCallback(Callback)
            end
        end
    end)

    Library:GiveSignal(InputChanged)
    Library:GiveSignal(InputBegan)

    UI.Destroying:Once(function()
        if InputChanged and InputChanged.Connected then
            InputChanged:Disconnect()
        end

        if InputBegan and InputBegan.Connected then
            InputBegan:Disconnect()
        end

        if Changed and Changed.Connected then
            Changed:Disconnect()
        end

        local IdxChanged = table.find(Library.Signals, InputChanged)
        if IdxChanged then
            table.remove(Library.Signals, IdxChanged)
        end

        local IdxBegan = table.find(Library.Signals, InputBegan)
        if IdxBegan then
            table.remove(Library.Signals, IdxBegan)
        end
    end)
end

function Library:MakeCover(Holder: GuiObject, Place: string)
    local Pos = Places[Place] or { 0, 0 }
    local Size = Sizes[Place] or { 1, 0.5 }

    local Cover = New("Frame", {
        AnchorPoint = Vector2.new(Pos[1], Pos[2]),
        BackgroundColor3 = Holder.BackgroundColor3,
        Position = UDim2.fromScale(Pos[1], Pos[2]),
        Size = UDim2.fromScale(Size[1], Size[2]),
        Parent = Holder,
    })

    return Cover
end

function Library:MakeLine(Frame: GuiObject, Info)
    local Line = New("Frame", {
        AnchorPoint = Info.AnchorPoint or Vector2.zero,
        BackgroundColor3 = "OutlineColor",
        LayoutOrder = Info.LayoutOrder or 0,
        Position = Info.Position,
        Size = Info.Size,
        ZIndex = Info.ZIndex or Frame.ZIndex,
        Parent = Frame,
    })

    return Line
end

function Library:AddOutline(Frame: GuiObject)
    local OutlineStroke = New("UIStroke", {
        Color = "OutlineColor",
        Thickness = 1,
        ZIndex = 2,
        Parent = Frame,
    })
    local ShadowStroke = New("UIStroke", {
        Color = "DarkColor",
        Thickness = 1.5,
        ZIndex = 1,
        Parent = Frame,
    })
    return OutlineStroke, ShadowStroke
end

function Library:AddBlank(Frame: GuiObject, Size: UDim2)
    return New("Frame", {
        BackgroundTransparency = 1,
        Size = Size or UDim2.fromScale(0, 0),
        Parent = Frame,
    })
end

--// Animations \\--
local ActiveTabTweens = setmetatable({}, { __mode = "k" })

function Library:PlayTabAnimation(Tab, Showing: boolean, OnComplete: (() -> ())?, PreviousTab: any?)
    if type(Tab) ~= "table" or not Tab.Container then
        if OnComplete then
            OnComplete()
        end

        return
    end

    local TabContainer = Tab.Container :: Frame
    local Existing = ActiveTabTweens[TabContainer]
    if Existing then
        StopTween(Existing, true)
        ActiveTabTweens[TabContainer] = nil
    end

    local BaseZIndex = TabContainer.ZIndex
    if not (Library.Animations and Library.Animations.TabSwitch) then
        TabContainer.Visible = Showing
        TabContainer.Position = UDim2.fromScale(0, 0)
        TabContainer.ZIndex = BaseZIndex

        if OnComplete then
            OnComplete()
        end

        return
    end

    if Showing then
        local TweenInfo = Library.TabTransitionInfo or TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        local Offset = Library.TabSwipeOffset or 26
        local SwipeFrom = string.lower(Library.TabSwipeFrom or "bottom")
        local StartPosition
        local StartingPositions = {
            Left = UDim2.fromOffset(-Offset, 0),
            Right = UDim2.fromOffset(Offset, 0),
            Top = UDim2.fromOffset(0, -Offset),
            Bottom = UDim2.fromOffset(0, Offset),
        }

        PreviousTab = PreviousTab or Library.PreviousTab
        if SwipeFrom == "auto" and PreviousTab then
            local CurrentOrder = Tab.Button.LayoutOrder
            local PreviousOrder = PreviousTab.Button.LayoutOrder
            if CurrentOrder and PreviousOrder and Tab.IsSubTab then
                StartPosition = CurrentOrder > PreviousOrder and StartingPositions.Right or StartingPositions.Left
            elseif CurrentOrder and PreviousOrder then -- this may be unnecessary but oh well
                StartPosition = CurrentOrder > PreviousOrder and StartingPositions.Top or StartingPositions.Bottom -- bigger order means its under the current button
            else
                StartPosition = StartingPositions.Bottom
            end
        elseif SwipeFrom == "left" then
            StartPosition = StartingPositions.Left
        elseif SwipeFrom == "top" then
            StartPosition = StartingPositions.Top
        elseif SwipeFrom == "right" then
            StartPosition = StartingPositions.Right
        else -- bottom (Default)
            StartPosition = StartingPositions.Bottom
        end

        TabContainer.ZIndex = BaseZIndex + 1
        TabContainer.Position = StartPosition
        TabContainer.Visible = true

        local Tween = TweenService:Create(TabContainer, TweenInfo, {
            Position = UDim2.fromScale(0, 0)
        })

        ActiveTabTweens[TabContainer] = Tween
        Tween:Play()

        local Connection; Connection = Tween.Completed:Connect(function(PlaybackState)
            if Connection then
                Connection:Disconnect()
            end

            if ActiveTabTweens[TabContainer] == Tween then
                ActiveTabTweens[TabContainer] = nil
            end

            if PlaybackState == Enum.PlaybackState.Cancelled then
                return
            end

            TabContainer.ZIndex = BaseZIndex
            if OnComplete then
                OnComplete()
            end
        end)
    else
        TabContainer.Visible = false
        TabContainer.Position = UDim2.fromScale(0, 0)
        TabContainer.ZIndex = BaseZIndex

        if OnComplete then
            OnComplete()
        end
    end
end

--// Pop Out \\--
function Library:MakeBoxPopOut(Box: any, Options: {
    Enabled: boolean?,
    Header: GuiObject?,
    Children: (() -> { GuiObject })?,
    Before: (() -> ())?,
    After: (() -> ())?,
    MaxPopOutHeight: number?,
    PopOutWidth: number?,
})
    Box.PoppedOut = false
    Box.PopOutEnabled = Options.Enabled ~= false
    Box.PopOutFloat = nil
    Box.PopOutPlaceholder = nil
    Box.PopOutMaxHeight = if typeof(Options.MaxPopOutHeight) == "number" then Options.MaxPopOutHeight else nil
    Box.PopOutWidth = if typeof(Options.PopOutWidth) == "number" then Options.PopOutWidth else nil

    if not Box.PopOutEnabled then
        function Box:SetPoppedOut(_Value: boolean, _SetPoppedOut: UDim2) end
        function Box:TogglePoppedOut() end
        function Box:RefreshPopOutPlaceholder() end
        function Box:SetMaxPopOutHeight(_Height: number?) end
        function Box:SetPopOutWidth(_Width: number?) end
        return
    end

    local BoxHolder = Box.BoxHolder
    local Holder = Box.Holder
    local Header = Options.Header

    local Placeholder
    local PlaceholderHeader
    local Float
    local FloatScale

    local HandledChildren: { GuiObject } = {}
    local OriginalParents: { [GuiObject]: Instance? } = {}
    local OriginalLayoutOrders: { [GuiObject]: number } = {}

    local DragState: "Idle" | "Holding" | "Dragging" = "Idle"
    local DragInput: InputObject?
    local PressMouse: Vector2?

    local DragStartPos: UDim2?
    local DragChanged: RBXScriptConnection?
    local DragDidMove = false

    --// UI Handler
    local function GetPopOutWidth(): number
        if typeof(Box.PopOutWidth) == "number" then
            return math.max(50, math.floor(Box.PopOutWidth + 0.5))
        end

        if typeof(Box.PopOutDockedWidth) == "number" then
            return math.max(50, math.floor(Box.PopOutDockedWidth + 0.5))
        end

        local Width = Holder.AbsoluteSize.X / Library.DPIScale
        if Width < 50 then
            Width = 200
        end

        return math.max(50, math.floor(Width + 0.5))
    end

    local function ApplyPopOutWidth()
        if not (Box.PoppedOut and Float) then
            return
        end

        Float.Size = UDim2.fromOffset(GetPopOutWidth(), Float.Size.Y.Offset)
        if Box.Resize then
            Box:Resize()
        end
    end

    local function RaiseFloat()
        if not Float or not Floats then
            return
        end

        local MaxZ = Float.ZIndex
        for _, Child in Floats:GetChildren() do
            if Child:IsA("GuiObject") and Child ~= Float then
                MaxZ = math.max(MaxZ, Child.ZIndex)
            end
        end

        Float.ZIndex = MaxZ + 1
        if Float.Parent == Floats then
            Float.Parent = Overlay
        end
        Float.Parent = Floats
    end

    local function CreatePlaceholder()
        local Frame = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = "BackgroundColor",
            BackgroundTransparency = 0.12,
            ClipsDescendants = true,
            Size = UDim2.new(1, 0, 0, 0),
            Parent = BoxHolder,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius),
                Parent = Frame,
            })
        )
        Library:AddOutline(Frame)

        PlaceholderHeader = Header:Clone()
        PlaceholderHeader.Parent = Frame
        RegisterPopOutClone(Header, PlaceholderHeader)
        DimPopOutClone(PlaceholderHeader)

        if PopOutIcon then
            local PlaceholderDockIcon = Library:CreateIcon(PopOutIcon, {
                AnchorPoint = Vector2.new(1, 0.5),
                ImageColor3 = "WhiteColor",
                Position = UDim2.new(1, -8, 0.5, 0),
                Size = UDim2.fromOffset(22, 22),
                ZIndex = PlaceholderHeader.ZIndex + 1,
                Parent = Frame,
            }, true)
            PlaceholderDockIcon.MouseButton1Click:Connect(function()
                Box:SetPoppedOut(false)
            end)
        end

        return Frame
    end

    function Box:RefreshPopOutPlaceholder()
        if not Box.PoppedOut or not Placeholder or not Header then
            return
        end

        if PlaceholderHeader then
            PlaceholderHeader:Destroy()
            PlaceholderHeader = nil
        end

        PlaceholderHeader = Header:Clone()
        PlaceholderHeader.Parent = Placeholder
        RegisterPopOutClone(Header, PlaceholderHeader)
        DimPopOutClone(PlaceholderHeader)
    end

    function Box:SetPoppedOut(Value: boolean, FloatPosition: UDim2?)
        if not Box.PopOutEnabled or Box.Destroyed then
            return
        end

        Value = Value == true
        if Box.PoppedOut == Value then
            if Value and FloatPosition and Float then
                Float.Position = FloatPosition
            end
            return
        end

        if Value then
            if Options.Before then
                Options.Before()
            end

            local BoxChildren = if Options.Children then Options.Children() else { Holder }
            HandledChildren = {}

            table.clear(OriginalParents)
            table.clear(OriginalLayoutOrders)

            for _, Child in BoxChildren do
                if not Child or not Child.Parent then
                    continue
                end

                table.insert(HandledChildren, Child)
                OriginalParents[Child] = Child.Parent
                OriginalLayoutOrders[Child] = Child.LayoutOrder
            end

            if #HandledChildren == 0 then
                return
            end

            local DockedWidth = Holder.AbsoluteSize.X / Library.DPIScale
            if DockedWidth < 50 then
                DockedWidth = 200
            end
            Box.PopOutDockedWidth = math.max(50, math.floor(DockedWidth + 0.5))

            local Width = GetPopOutWidth()

            local AbsolutePosition = Holder.AbsolutePosition
            Placeholder = CreatePlaceholder()
            Box.PopOutPlaceholder = Placeholder

            Float = New("Frame", {
                Active = true,
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Position = FloatPosition or UDim2.fromOffset(
                    AbsolutePosition.X / Library.DPIScale,
                    AbsolutePosition.Y / Library.DPIScale
                ),
                Size = UDim2.fromOffset(Width, 0),
                ZIndex = 1,
                Parent = Floats,
            })
            FloatScale = New("UIScale", {
                Parent = Float,
            })
            table.insert(Library.Scales, FloatScale)
            FloatScale.Scale = Library.DPIScale - (tonumber(Library.ScalesOffset[FloatScale]) or 0)

            New("UIListLayout", {
                Padding = UDim.new(0, 6),
                Parent = Float,
            })

            for _, Child in HandledChildren do
                Child.Parent = Float
            end

            if not table.find(Library.DraggableElements, Float) then
                table.insert(Library.DraggableElements, Float)
            end

            Box.PopOutFloat = Float
            Box.PoppedOut = true
            SyncPopOutVisibility(Box)
            RaiseFloat()

            Float:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
                Box:Resize()
            end)

            if Options.After then
                Options.After()
            end

            return
        end

        if Float then
            local DraggableIndex = table.find(Library.DraggableElements, Float)
            if DraggableIndex then
                table.remove(Library.DraggableElements, DraggableIndex)
            end
        end

        if FloatScale then
            local ScaleIndex = table.find(Library.Scales, FloatScale)
            if ScaleIndex then
                table.remove(Library.Scales, ScaleIndex)
            end

            FloatScale = nil
        end

        for _, Child in HandledChildren do
            if not Child or not Child.Parent then
                continue
            end

            Child.Parent = OriginalParents[Child] or BoxHolder
            Child.LayoutOrder = OriginalLayoutOrders[Child] or 0
        end

        if Placeholder then
            Placeholder:Destroy()
            Placeholder = nil
        end

        PlaceholderHeader = nil

        if Float then
            Float:Destroy()
            Float = nil
        end

        Box.PopOutFloat = nil
        Box.PopOutPlaceholder = nil
        Box.PopOutDockedWidth = nil
        Box.PoppedOut = false

        table.clear(HandledChildren)
        table.clear(OriginalParents)
        table.clear(OriginalLayoutOrders)

        if Options.After then
            Options.After()
        end
    end

    function Box:TogglePoppedOut()
        Box:SetPoppedOut(not Box.PoppedOut)
    end

    function Box:SetMaxPopOutHeight(Height: number?)
        if Height ~= nil then
            assert(typeof(Height) == "number", "Height must be a number or nil")
            assert(Height >= 0, "Height must be higher than 0")
        end

        Box.PopOutMaxHeight = Height
        if Box.PoppedOut and Box.Resize then
            Box:Resize()
        end
    end

    function Box:SetPopOutWidth(Width: number?)
        if Width ~= nil then
            assert(typeof(Width) == "number", "Width must be a number or nil")
            assert(Width >= 0, "Width must be higher than 0")
        end

        Box.PopOutWidth = Width
        ApplyPopOutWidth()
    end

    --// Drag Handler
    local function StopDrag()
        if DragState == "Idle" then
            return
        end

        local WasDragging = DragState == "Dragging"
        local DidMove = DragDidMove
        DragState = "Idle"
        DragInput = nil
        PressMouse = nil
        DragStartPos = nil
        DragDidMove = false

        if DragChanged and DragChanged.Connected then
            DragChanged:Disconnect()
            DragChanged = nil
        end

        if not WasDragging or not Box.PoppedOut or not Float then
            return
        end

        local FloatCenter = Float.AbsolutePosition + (Float.AbsoluteSize * 0.5)
        local NearPlaceholder = false
        if Library.Toggled and Placeholder and Placeholder.Parent then
            local PlaceholderCenter = Placeholder.AbsolutePosition + (Placeholder.AbsoluteSize * 0.5)
            NearPlaceholder = (FloatCenter - PlaceholderCenter).Magnitude <= Library.PopOutSnapDistance
        end

        if NearPlaceholder or (DidMove and not IsScreenPointOutsideMain(FloatCenter)) then
            Box:SetPoppedOut(false)
        end
    end

    local function BeginDrag(Input: InputObject)
        if DragState ~= "Idle" or Box.Destroyed or not (ScreenGui and ScreenGui.Parent) then
            return
        end

        local Point = Vector2.new(Input.Position.X, Input.Position.Y)
        local Top = GetTopFloatAt(Point)
        if Box.PoppedOut then
            if not Float or Top ~= Float then
                return
            end
        elseif Top ~= nil and not Header:IsDescendantOf(Top) then
            return
        end

        DragState = "Holding"
        DragInput = Input
        PressMouse = Vector2.new(Input.Position.X, Input.Position.Y)
        DragStartPos = nil
        DragDidMove = false

        if Box.PoppedOut and Float then
            RaiseFloat()
        end

        DragChanged = Input.Changed:Connect(function()
            if Input.UserInputState == Enum.UserInputState.End then
                StopDrag()
            end
        end)

        task.delay(Library.PopOutHoldTime, function()
            if (DragState :: any) ~= "Holding" or DragInput ~= Input then
                return
            end

            DragState = "Dragging"
            if Box.PoppedOut and Float then
                RaiseFloat()
                DragStartPos = Float.Position
            end
        end)
    end

    local function UpdateDrag(Input: InputObject)
        if DragState ~= "Dragging" or not PressMouse then
            return
        end
        if not (ScreenGui and ScreenGui.Parent) then
            StopDrag()
            return
        end

        local MousePosition = Vector2.new(Input.Position.X, Input.Position.Y)
        local Delta = MousePosition - PressMouse

        if not Box.PoppedOut then
            if Delta.Magnitude < Library.PopOutDragThreshold then
                return
            end

            Box:SetPoppedOut(true)
            if not Float then
                return
            end

            RaiseFloat()
            DragStartPos = Float.Position
            DragDidMove = true
        elseif Delta.Magnitude >= Library.PopOutDragThreshold then
            DragDidMove = true
        end

        if Float and DragStartPos then
            Float.Position = UDim2.new(
                DragStartPos.X.Scale,
                DragStartPos.X.Offset + Delta.X,
                DragStartPos.Y.Scale,
                DragStartPos.Y.Offset + Delta.Y
            )
        end
    end

    local function BindDragSource(Gui: GuiObject)
        Library:GiveSignal(Gui.InputBegan:Connect(function(Input: InputObject)
            if IsClickInput(Input) then
                BeginDrag(Input)
            end
        end))
    end

    BindDragSource(Header)
    for _, Descendant in Header:QueryDescendants("GuiObject:not(ImageButton)") do
        BindDragSource(Descendant)
    end

    Library:GiveSignal(Header.DescendantAdded:Connect(function(Descendant)
        if Descendant:IsA("GuiObject") and not Descendant:IsA("ImageButton") then
            BindDragSource(Descendant)
        end
    end))

    Library:GiveSignal(UserInputService.InputChanged:Connect(function(Input: InputObject)
        if IsHoverInput(Input) then
            UpdateDrag(Input)
        end
    end))
end

--// Deprecated \\--
function Library:MakeOutline(Frame: GuiObject, Corner: number?, ZIndex: number?)
    warn("Obsidian:MakeOutline is deprecated, please use Obsidian:AddOutline instead.")
    local Holder = New("Frame", {
        BackgroundColor3 = "DarkColor",
        Position = UDim2.fromOffset(-2, -2),
        Size = UDim2.new(1, 4, 1, 4),
        ZIndex = ZIndex,
        Parent = Frame,
    })

    local Outline = New("Frame", {
        BackgroundColor3 = "OutlineColor",
        Position = UDim2.fromOffset(1, 1),
        Size = UDim2.new(1, -2, 1, -2),
        ZIndex = ZIndex,
        Parent = Holder,
    })

    if Corner and Corner > 0 then
        New("UICorner", {
            CornerRadius = UDim.new(0, Corner + 1),
            Parent = Holder,
        })
        New("UICorner", {
            CornerRadius = UDim.new(0, Corner),
            Parent = Outline,
        })
    end

    return Holder, Outline
end

function Library:AddDraggableLabel(...)
    local Params = select(1, ...)
    local Text
    local Icon
    local IconPosition = "left"

    if typeof(Params) == "table" then
        Text = Params.Text
        Icon = Params.Icon
        IconPosition = Params.IconPosition or "left"
    elseif typeof(Params) == "string" then
        Text = Params
        Icon = select(2, ...)
        IconPosition = select(3, ...) or "left"
    end

    if typeof(IconPosition) ~= "string" then
        IconPosition = "left"
    end

    IconPosition = string.lower(IconPosition)
    assert(IconPosition == "left" or IconPosition == "right", "Icon Position needs to be either 'left' or 'right'.")

    local DraggableLabel = {
        Connections = {},
        Destroyed = false
    }

    local IconImage
    local Label = New("TextLabel", {
        AutomaticSize = Enum.AutomaticSize.XY,
        BackgroundColor3 = "BackgroundColor",
        Size = UDim2.fromOffset(0, 0),
        Position = UDim2.fromOffset(6, 6),
        Text = Text,
        TextSize = 15,
        ZIndex = 1,
        Parent = Floats,
    })

    table.insert(
        Library.Corners,
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Label,
        })
    )

    local Padding = New("UIPadding", {
        PaddingBottom = UDim.new(0, 6),
        PaddingLeft = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 12),
        PaddingTop = UDim.new(0, 6),
        Parent = Label,
    })
    table.insert(
        Library.Scales,
        New("UIScale", {
            Parent = Label,
        })
    )

    Library:AddOutline(Label)
    Library:MakeDraggable(Label, Label, true)

    function DraggableLabel:SetText(Text: string)
        Label.Text = Text
    end

    function DraggableLabel:SetIcon(NewIcon: string)
        Icon = NewIcon

        local IsNotEmpty = Icon and Trim(tostring(Icon)) ~= ""
        if IsNotEmpty then
            local CustomIcon = Library:GetCustomIcon(Icon)
            assert(CustomIcon, "Icon must be a valid Roblox asset or a valid URL or a valid lucide icon.")

            IconImage = if IconImage then Library:ApplyIcon(IconImage, CustomIcon) else Library:CreateIcon(CustomIcon, {
                ImageColor3 = "FontColor",
                Size = UDim2.fromOffset(16, 16),
                ZIndex = 2,
                Parent = Label,
            })
        end

        if IconImage then IconImage.Visible = IsNotEmpty end
        DraggableLabel:SetIconPosition(IconPosition)
    end

    function DraggableLabel:SetIconPosition(NewPosition: string)
        IconPosition = string.lower(NewPosition)
        assert(IconPosition == "left" or IconPosition == "right", "Icon Position needs to be either 'left' or 'right'.")

        local IsNotEmpty = Icon and Trim(tostring(Icon)) ~= ""
        Padding.PaddingLeft = UDim.new(0, (IsNotEmpty and IconPosition == "left") and 34 or 12)
        Padding.PaddingRight = UDim.new(0, (IsNotEmpty and IconPosition == "right") and 34 or 12)

        if IconImage then
            if IconPosition == "left" then
                IconImage.AnchorPoint = Vector2.new(0, 0.5)
                IconImage.Position = UDim2.new(0, -22, 0.5, 0)
            else
                IconImage.AnchorPoint = Vector2.new(1, 0.5)
                IconImage.Position = UDim2.new(1, 22, 0.5, 0)
            end
        end
    end

    function DraggableLabel:SetVisible(Visible: boolean)
        Label.Visible = Visible
    end

    DraggableLabel:SetIcon(Icon)
    DraggableLabel.Label = Label

    if not table.find(Library.DraggableElements, Label) then
        table.insert(Library.DraggableElements, Label)
    end

    PositionDraggable(Label, Label.Position)

    function DraggableLabel:Destroy()
        DraggableLabel.Destroyed = true

        if DraggableLabel.Connections then
            for _, connection in DraggableLabel.Connections do
                connection:Disconnect()
            end
        end

        local ElemIdx = table.find(Library.DraggableElements, Label)
        if ElemIdx then
            table.remove(Library.DraggableElements, ElemIdx)
        end

        if Label then
            Label:Destroy()
        end
    end

    return DraggableLabel
end

function Library:AddDraggableButton(...)
    local Params = select(1, ...)

    local Text
    local Func
    local ExcludeScaling
    local ExcludeDragging

    if typeof(Params) == "table" then
        Text = Params.Text
        Func = Params.Callback or Params.Func
        ExcludeScaling = Params.ExcludeScaling
        ExcludeDragging = Params.ExcludeDragging
    elseif typeof(Params) == "string" then
        Text = Params
        Func = select(2, ...)
        ExcludeScaling = select(3, ...)
        ExcludeDragging = select(4, ...)
    end

    local DraggableButton = {
        Connections = {},
        Destroyed = false
    }

    local Button = New("TextButton", {
        BackgroundColor3 = "BackgroundColor",
        Position = UDim2.fromOffset(6, 6),
        TextSize = 16,
        ZIndex = 1,
        Parent = Floats,
    })
    table.insert(
        Library.Corners,
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Button,
        })
    )
    if not ExcludeScaling then
        table.insert(
            Library.Scales,
            New("UIScale", {
                Parent = Button,
            })
        )
    end
    Library:AddOutline(Button)

    local PressPosition
    Button.InputBegan:Connect(function(Input: InputObject)
        if IsMouseInput(Input) then
            PressPosition = Button.AbsolutePosition
        end
    end)
    Button.Activated:Connect(function()
        if PressPosition and (Button.AbsolutePosition - PressPosition).Magnitude > 10 then
            return
        end

        Library:SafeCallback(Func, DraggableButton)
    end)

    function DraggableButton:SetText(Text: string)
        local X, Y = Library:GetTextBounds(Text, Library.Scheme.Font, 16)

        Button.Text = Text
        Button.Size = UDim2.fromOffset(X * 2, Y * 2)
    end

    if not ExcludeDragging then
        Library:MakeDraggable(Button, Button, true)
    end
    DraggableButton:SetText(Text)
    DraggableButton.Button = Button

    if not table.find(Library.DraggableElements, Button) then
        table.insert(Library.DraggableElements, Button)
    end

    PositionDraggable(Button, Button.Position)

    function DraggableButton:Destroy()
        DraggableButton.Destroyed = true

        if DraggableButton.Connections then
            for _, connection in DraggableButton.Connections do
                connection:Disconnect()
            end
        end

        local ElemIdx = table.find(Library.DraggableElements, Button)
        if ElemIdx then
            table.remove(Library.DraggableElements, ElemIdx)
        end

        if Button then
            Button:Destroy()
        end
    end

    return DraggableButton
end

function Library:AddDraggableMenu(Name: string)
    local Holder = New("Frame", {
        AutomaticSize = Enum.AutomaticSize.XY,
        BackgroundColor3 = "BackgroundColor",
        Position = UDim2.fromOffset(6, 6),
        Size = UDim2.fromOffset(0, 0),
        ZIndex = 1,
        Parent = Floats,
    })
    table.insert(
        Library.Corners,
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Holder,
        })
    )
    table.insert(
        Library.Scales,
        New("UIScale", {
            Parent = Holder,
        })
    )
    Library:AddOutline(Holder)

    local DividerLine = Library:MakeLine(Holder, {
        Position = UDim2.fromOffset(0, 34),
        Size = UDim2.new(1, 0, 0, 1),
    })

    local Label = New("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 34),
        Text = Name,
        TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = Holder,
    })
    local LabelPadding = New("UIPadding", {
        PaddingLeft = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 12),
        Parent = Label,
    })

    local Container = New("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 35),
        Size = UDim2.new(1, 0, 1, -35),
        Parent = Holder,
    })
    New("UIListLayout", {
        Padding = UDim.new(0, 7),
        Parent = Container,
    })
    New("UIPadding", {
        PaddingBottom = UDim.new(0, 7),
        PaddingLeft = UDim.new(0, 7),
        PaddingRight = UDim.new(0, 7),
        PaddingTop = UDim.new(0, 7),
        Parent = Container,
    })

    Library:MakeDraggable(Holder, Label, true)

    if not table.find(Library.DraggableElements, Holder) then
        table.insert(Library.DraggableElements, Holder)
    end

    PositionDraggable(Holder, Holder.Position)

    return Holder, Container, Label, DividerLine, LabelPadding
end

function Library:AddDraggableImageButton(...)
    local Params = select(1, ...)

    local Icon
    local IconSize
    local Func
    local ExcludeScaling
    local ExcludeDragging

    if typeof(Params) == "table" then
        Icon = Params.Icon
        IconSize = Params.IconSize or 24
        Func = Params.Callback or Params.Func
        ExcludeScaling = Params.ExcludeScaling
        ExcludeDragging = Params.ExcludeDragging
    elseif typeof(Params) == "string" or typeof(Params) == "number" then
        Icon = Params
        IconSize = select(2, ...)
        Func = select(3, ...)
        ExcludeScaling = select(4, ...)
        ExcludeDragging = select(5, ...)
    end

    local DraggableImageButton = {}

    local Button = New("TextButton", {
        BackgroundColor3 = "BackgroundColor",
        Position = UDim2.fromOffset(6, 6),
        Size = UDim2.fromOffset(IconSize + 12, IconSize + 12),
        Text = "",
        ZIndex = 1,
        Parent = Floats,
    })

    local IconImage = Library:CreateIcon(nil, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(IconSize, IconSize),
        ImageColor3 = "FontColor",
        ZIndex = 2,
        Parent = Button,
    })

    table.insert(
        Library.Corners,
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Button,
        })
    )
    if not ExcludeScaling then
        table.insert(
            Library.Scales,
            New("UIScale", {
                Parent = Button,
            })
        )
    end
    Library:AddOutline(Button)

    local PressPosition
    Button.InputBegan:Connect(function(Input: InputObject)
        if IsMouseInput(Input) then
            PressPosition = Button.AbsolutePosition
        end
    end)
    Button.Activated:Connect(function()
        if PressPosition and (Button.AbsolutePosition - PressPosition).Magnitude > 10 then
            return
        end

        Library:SafeCallback(Func, DraggableImageButton)
    end)

    function DraggableImageButton:SetIcon(NewIcon: string)
        Icon = NewIcon or Icon

        local CustomIcon = Library:GetCustomIcon(Icon)
        assert(CustomIcon, "Icon must be a valid Roblox asset or a valid URL or a valid lucide icon.")

        IconImage = Library:ApplyIcon(IconImage, CustomIcon)
    end

    function DraggableImageButton:SetIconSize(NewSize: number)
        IconSize = NewSize
        IconImage.Size = UDim2.fromOffset(IconSize, IconSize)
        Button.Size = UDim2.fromOffset(IconSize + 12, IconSize + 12)
    end

    if not ExcludeDragging then
        Library:MakeDraggable(Button, Button, true)
    end
    DraggableImageButton:SetIcon(Icon)
    DraggableImageButton.Button = Button

    if not table.find(Library.DraggableElements, Button) then
        table.insert(Library.DraggableElements, Button)
    end

    PositionDraggable(Button, Button.Position)

    return DraggableImageButton
end

--// Watermark - Deprecated \\--
do
    local WatermarkLabel = Library:AddDraggableLabel("")
    WatermarkLabel:SetVisible(false)

    function Library:SetWatermark(Text: string)
        warn("Watermark is deprecated, please use Library:AddDraggableLabel instead.")
        WatermarkLabel:SetText(Text)
    end

    function Library:SetWatermarkVisibility(Visible: boolean)
        warn("Watermark is deprecated, please use Library:AddDraggableLabel instead.")
        WatermarkLabel:SetVisible(Visible)
    end
end

--// Context Menu \\--
local CurrentMenu

local function CloseMenus(Until: any?, ShouldClose: ((Menu: any) -> boolean)?)
    local Closed = {}

    while CurrentMenu and CurrentMenu ~= Until and not Closed[CurrentMenu] do
        local Menu = CurrentMenu
        if ShouldClose and not ShouldClose(Menu) then
            break
        end

        Closed[Menu] = true
        Menu:Close()
    end
end

function Library:AddContextMenu(
    Holder: GuiObject,
    Size: UDim2 | () -> (),
    Offset: { [number]: number } | () -> {},
    List: number?,
    ActiveCallback: (Active: boolean) -> ()?,
    IgnoreCornerRadius: boolean?,
    SpecificCornersOnly: ("top" | "bottom" | "no_left" | "no_top_left")?, -- stupid way of doing this
    AnimationType: ("Dropdown" | "KeyPicker" | "ColorPicker" | "none")?
)
    local Menu
    local HolderGui = Holder:FindFirstAncestorOfClass("ScreenGui")
    local ParentGui = Overlay
    if HolderGui and HolderGui ~= ScreenGui and Library.ActiveLoading and HolderGui == Library.ActiveLoading.ScreenGui then
        ParentGui = HolderGui
    end

    if List then
        Menu = New("ScrollingFrame", {
            AutomaticCanvasSize = Enum.AutomaticSize.None,
            AutomaticSize = List == 1 and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
            BackgroundColor3 = "BackgroundColor",
            BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
            CanvasSize = UDim2.fromOffset(0, 0),
            ScrollBarImageColor3 = "OutlineColor",
            ScrollBarThickness = List == 2 and 2 or 0,
            Size = typeof(Size) == "function" and UDim2.new() or Size,
            TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
            Visible = false,
            ZIndex = 1,
            Parent = ParentGui,
        })
    else
        Menu = New("Frame", {
            BackgroundColor3 = "BackgroundColor",
            Size = typeof(Size) == "function" and UDim2.new() or Size,
            Visible = false,
            ZIndex = 1,
            Parent = ParentGui,
        })
    end
    table.insert(
        Library.Scales,
        New("UIScale", {
            Parent = Menu,
        })
    )

    New("UIStroke", {
        Color = "OutlineColor",
        Parent = Menu,
    })

    local Corner;
    if IgnoreCornerRadius ~= true then
        if SpecificCornersOnly == "top" then
            Corner = New("UICorner", {
                TopLeftRadius = UDim.new(0, Library.CornerRadius / 2),
                TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomRightRadius = UDim.new(0, 0),
                BottomLeftRadius = UDim.new(0, 0),
                Parent = Menu,
            }); table.insert(Library.SpecificCorners, Corner)
        elseif SpecificCornersOnly == "bottom" then
            Corner = New("UICorner", {
                TopLeftRadius = UDim.new(0, 0),
                TopRightRadius = UDim.new(0, 0),
                BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Menu,
            }); table.insert(Library.SpecificCorners, Corner)
        elseif SpecificCornersOnly == "no_left" then
            Corner = New("UICorner", {
                TopLeftRadius = UDim.new(0, 0),
                TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomLeftRadius = UDim.new(0, 0),
                Parent = Menu,
            }); table.insert(Library.SpecificCorners, Corner)
        elseif SpecificCornersOnly == "no_top_left" then
            Corner = New("UICorner", {
                TopLeftRadius = UDim.new(0, 0),
                TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Menu,
            }); table.insert(Library.SpecificCorners, Corner)
        else
            Corner = New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Menu,
            }); table.insert(Library.Corners, Corner)
        end
    end

    local Table = {
        Connections = {},
        Destroyed = false,

        Active = false,
        ActiveCallback = ActiveCallback,

        Holder = Holder,
        Menu = Menu,
        Corner = Corner,

        List = nil,
        Signal = nil,
        SizeSignal = nil,

        Size = Size,
        Offset = Offset,
        AutoSizeY = List == 1,

        OpenCloseTween = nil,
        Animated = function()
            if not AnimationType or AnimationType == "none" then
                return false
            end

            if not (Library.Animations and Library.Animations[AnimationType] == true) then
                return false
            end

            return true, Library[string.format("%sTransitionInfo", AnimationType)] or TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        end
    }

    if List == 1 then
        Table.List = New("UIListLayout", {
            Parent = Menu,
        })
    end

    local function GetTargetSize()
        return typeof(Table.Size) == "function" and Table.Size() or Table.Size
    end

    local function SetPosition()
        local OffsetValue = typeof(Table.Offset) == "function" and Table.Offset() or Table.Offset

        Menu.Position = UDim2.fromOffset(
            math.floor(Holder.AbsolutePosition.X + OffsetValue[1]),
            math.floor(Holder.AbsolutePosition.Y + OffsetValue[2])
        )
    end

    function Table:Open()
        if CurrentMenu == Table then
            return
        end

        local NestedParent = nil
        local Check = CurrentMenu
        while Check do
            if Holder:IsDescendantOf(Check.Menu) then
                NestedParent = Check
                break
            end
            Check = Check.ParentMenu
        end

        CloseMenus(NestedParent)

        Table.ParentMenu = NestedParent
        CurrentMenu = Table
        Table.Active = true
        Menu.ZIndex = NestedParent and NestedParent.Menu.ZIndex + 1 or 1

        local TargetParent = if ParentGui == Overlay then Overlay else ParentGui
        Menu.Parent = nil
        Menu.Parent = TargetParent

        SetPosition()
        local TargetSize = GetTargetSize()

        if typeof(ActiveCallback) == "function" then
            Library:SafeCallback(ActiveCallback, true)
        end

        if Table.OpenCloseTween then
            StopTween(Table.OpenCloseTween, true)
            Table.OpenCloseTween = nil
        end

        local IsAnimated, TweenInfo = Table.Animated()
        if IsAnimated == true then
            local OpenSize = TargetSize
            if Table.AutoSizeY then
                local FullHeight = Menu.AbsoluteSize.Y / Library.DPIScale

                Menu.AutomaticSize = Enum.AutomaticSize.None
                OpenSize = UDim2.new(TargetSize.X.Scale, TargetSize.X.Offset, 0, FullHeight)
            end

            Menu.Size = UDim2.new(OpenSize.X.Scale, OpenSize.X.Offset, 0, 0)
            Menu.Visible = true

            local Tween = TweenService:Create(Menu, TweenInfo, { Size = OpenSize })
            Table.OpenCloseTween = Tween

            Tween.Completed:Once(function()
                if Table.OpenCloseTween == Tween then
                    StopTween(Table.OpenCloseTween, true)
                    Table.OpenCloseTween = nil

                    if Table.AutoSizeY then
                        Menu.AutomaticSize = Enum.AutomaticSize.Y
                    end
                end
            end)

            Tween:Play()
        else
            Menu.Size = TargetSize
            Menu.Visible = true
        end

        Table.SizeSignal = Holder:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
            if not Table.AutoSizeY and not Table.OpenCloseTween then
                Menu.Size = GetTargetSize()
            end
        end)

        Table.Signal = Holder:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
            SetPosition()

            local HolderAllowed = Table.ParentMenu ~= nil or Library:IsInsideFrame(Library.WindowContainer, Holder)
            if not HolderAllowed then
                for _, Surface in Library.DraggableElements do
                    if not (Surface and Library:IsInsideFrame(Surface, Holder)) then
                        continue
                    end

                    HolderAllowed = true
                    break
                end
            end

            if not HolderAllowed and Table.Active then
                Table:Close()
            end
        end)
    end

    function Table:Close()
        if CurrentMenu ~= Table then
            return
        end

        if Table.Signal then
            Table.Signal:Disconnect()
            Table.Signal = nil
        end

        if Table.SizeSignal then
            Table.SizeSignal:Disconnect()
            Table.SizeSignal = nil
        end

        Table.Active = false
        CurrentMenu = Table.ParentMenu
        Table.ParentMenu = nil

        if typeof(ActiveCallback) == "function" then
            Library:SafeCallback(ActiveCallback, false)
        end

        if Table.OpenCloseTween then
            StopTween(Table.OpenCloseTween, true)
            Table.OpenCloseTween = nil
        end

        local IsAnimated, TweenInfo = Table.Animated()
        if IsAnimated == true then
            if Table.AutoSizeY then
                Menu.AutomaticSize = Enum.AutomaticSize.None
            end

            local CurrentSize = Menu.Size
            local CollapsedSize = UDim2.new(CurrentSize.X.Scale, CurrentSize.X.Offset, 0, 0)

            local Tween = TweenService:Create(Menu, TweenInfo, { Size = CollapsedSize })
            Table.OpenCloseTween = Tween

            Tween.Completed:Once(function()
                if Table.OpenCloseTween == Tween then
                    StopTween(Table.OpenCloseTween, true)
                    Table.OpenCloseTween = nil

                    Menu.Visible = false
                    if Table.AutoSizeY then
                        Menu.AutomaticSize = Enum.AutomaticSize.Y
                    end
                end
            end)

            Tween:Play()
        else
            Menu.Visible = false
        end
    end

    function Table:Toggle()
        if Table.Active then
            Table:Close()
        else
            Table:Open()
        end
    end

    function Table:SetSize(Size)
        Table.Size = Size

        if typeof(Size) ~= "function" or Table.Active then
            Menu.Size = GetTargetSize()
        end
    end

    function Table:SetPosition(Offset)
        Table.Offset = Offset

        if Table.Active then
            SetPosition()
        end
    end

    function Table:Destroy()
        Table.Destroyed = true

        if Table.Connections then
            for _, Connection in Table.Connections do
                Connection:Disconnect()
            end
        end

        if Table.Active then
            CloseMenus(Table)
            Table:Close()
        end

        if Table.OpenCloseTween then
            StopTween(Table.OpenCloseTween, true)
            Table.OpenCloseTween = nil
        end

        local MenuIndex = table.find(Library.ContextMenus, Table)
        if MenuIndex then
            table.remove(Library.ContextMenus, MenuIndex)
        end

        if Menu then
            Menu:Destroy()
        end
    end

    table.insert(Library.ContextMenus, Table)
    return Table
end

Library:GiveSignal(UserInputService.InputBegan:Connect(function(Input: InputObject)
    if Library.Unloaded then
        return
    end

    if IsClickInput(Input, true) then
        local Location = Input.Position

        CloseMenus(nil, function(Menu)
            return not (Library:MouseIsOverFrame(Menu.Menu, Location) or Library:MouseIsOverFrame(Menu.Holder, Location))
        end)
    end
end))

--// Tooltip \\--
local TooltipLabel = New("TextLabel", {
    BackgroundColor3 = "BackgroundColor",
    TextSize = 14,
    TextWrapped = true,
    Visible = false,
    ZIndex = 30,
    Parent = ScreenGui,
})
New("UIPadding", {
    PaddingBottom = UDim.new(0, 2),
    PaddingLeft = UDim.new(0, 4),
    PaddingRight = UDim.new(0, 4),
    PaddingTop = UDim.new(0, 2),
    Parent = TooltipLabel,
})
table.insert(
    Library.Scales,
    New("UIScale", {
        Parent = TooltipLabel,
    })
)
New("UIStroke", {
    Color = "OutlineColor",
    Parent = TooltipLabel,
})
table.insert(
    Library.Corners,
    New("UICorner", {
        CornerRadius = UDim.new(0, Library.CornerRadius / 2),
        Parent = TooltipLabel,
    })
)

local TooltipMeasureId = 0
local LastTooltipText = ""
local LastTooltipMaxWidth = 0

local function UpdateTooltipSize(Force: boolean?)
    if Library.Unloaded or not TooltipLabel.Visible then
        return
    end

    local MaxWidth = math.max(
        40,
        (workspace.CurrentCamera.ViewportSize.X - TooltipLabel.AbsolutePosition.X - 8) / Library.DPIScale
    )

    if
        not Force
        and TooltipLabel.Text == LastTooltipText
        and math.abs(MaxWidth - LastTooltipMaxWidth) < 1
        and TooltipLabel.Size.X.Offset > 0
    then
        return
    end

    TooltipMeasureId += 1
    local MeasureId = TooltipMeasureId
    local Text = TooltipLabel.Text

    local X, Y = Library:GetTextBounds(Text, TooltipLabel.FontFace, TooltipLabel.TextSize, MaxWidth)
    if MeasureId ~= TooltipMeasureId or TooltipLabel.Text ~= Text then
        return
    end

    LastTooltipText = Text
    LastTooltipMaxWidth = MaxWidth
    TooltipLabel.Size = UDim2.fromOffset(X + 8, Y + 4)
end

TooltipLabel:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
    UpdateTooltipSize(false)
end)

local CurrentHoverInstance
function Library:AddTooltip(InfoStr: string, DisabledInfoStr: string, HoverInstance: GuiObject)
    local TooltipTable = {
        Disabled = false,
        Hovering = false,
        Signals = {},
    }

    local function DoHover()
        if
            CurrentHoverInstance == HoverInstance
            or Library.ActiveDialog
            or (CurrentMenu and not HoverInstance:IsDescendantOf(CurrentMenu.Menu) and Library:MouseIsOverFrame(CurrentMenu.Menu, Mouse))
            or (TooltipTable.Disabled and typeof(DisabledInfoStr) ~= "string")
            or (not TooltipTable.Disabled and typeof(InfoStr) ~= "string")
        then
            return
        end
        CurrentHoverInstance = HoverInstance

        local HolderGui = HoverInstance:FindFirstAncestorOfClass("ScreenGui")
        if HolderGui and HolderGui ~= ScreenGui and Library.ActiveLoading and HolderGui == Library.ActiveLoading.ScreenGui then
            TooltipLabel.Parent = HolderGui
        else
            TooltipLabel.Parent = ScreenGui
        end

        TooltipLabel.Text = TooltipTable.Disabled and DisabledInfoStr or InfoStr
        TooltipLabel.Position = UDim2.fromOffset(
            Mouse.X + (Library.ShowCustomCursor and 8 or 14),
            Mouse.Y + (Library.ShowCustomCursor and 8 or 12)
        )
        TooltipLabel.Visible = true
        UpdateTooltipSize(true)

        while
            (Library.Toggled or Library.ActiveLoading)
            and not Library.ActiveDialog
            and Library:MouseIsOverFrame(HoverInstance, Mouse)
            and not (CurrentMenu and not HoverInstance:IsDescendantOf(CurrentMenu.Menu) and Library:MouseIsOverFrame(CurrentMenu.Menu, Mouse))
        do
            TooltipLabel.Position = UDim2.fromOffset(
                Mouse.X + (Library.ShowCustomCursor and 8 or 14),
                Mouse.Y + (Library.ShowCustomCursor and 8 or 12)
            )

            RunService.RenderStepped:Wait()
        end

        TooltipLabel.Visible = false
        CurrentHoverInstance = nil
    end

    local function GiveSignal(Connection: RBXScriptConnection | RBXScriptSignal)
        local ConnectionType = typeof(Connection)
        if Connection and (ConnectionType == "RBXScriptConnection" or ConnectionType == "RBXScriptSignal") then
            table.insert(TooltipTable.Signals, Connection)
        end

        return Connection
    end

    GiveSignal(HoverInstance.MouseEnter:Connect(DoHover))
    GiveSignal(HoverInstance.MouseMoved:Connect(DoHover))
    GiveSignal(HoverInstance.MouseLeave:Connect(function()
        if CurrentHoverInstance ~= HoverInstance then
            return
        end

        TooltipLabel.Visible = false
        CurrentHoverInstance = nil
    end))

    function TooltipTable:Destroy()
        for Index = #TooltipTable.Signals, 1, -1 do
            local Connection = table.remove(TooltipTable.Signals, Index)
            if Connection and Connection.Connected then
                Connection:Disconnect()
            end
        end

        if CurrentHoverInstance == HoverInstance then
            if TooltipLabel then
                TooltipLabel.Visible = false
            end

            CurrentHoverInstance = nil
        end
    end

    table.insert(Tooltips, TooltipLabel)
    return TooltipTable
end

function Library:OnUnload(Callback)
    table.insert(Library.UnloadSignals, Callback)
end

local BaseAddons, BaseGroupbox = {}, {}
do
    local Funcs = {}

    function Funcs:AddKeyPicker(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.KeyPicker)

        local ParentObj = self
        local ToggleLabel = ParentObj.TextLabel

        if ParentObj.Type == "Button" or ParentObj.Type == "SubButton" then
            assert(Info.Mode == "Press", "KeyPicker on Buttons can only be applied with the 'Press' mode.")

            ToggleLabel = ParentObj.Base
        end

        local KeyPicker = {
            Connections = {},

            Text = Info.Text,
            Value = Info.Default, -- Key
            Modifiers = Info.DefaultModifiers, -- Modifiers
            DisplayValue = Info.Default, -- Picker Text

            Blacklisted = Info.Blacklisted,
            BlacklistedModifiers = Info.BlacklistedModifiers,
            Whitelisted = Info.Whitelisted,
            WhitelistedModifiers = Info.WhitelistedModifiers,

            Toggled = false,
            Mode = Info.Mode,
            SyncToggleState = Info.SyncToggleState,

            NoUI = Info.NoUI == true,
            MenuVisible = Info.NoUI ~= true,

            Callback = Info.Callback,
            ChangedCallback = Info.ChangedCallback,
            Changed = Info.Changed,
            Clicked = Info.Clicked,

            Type = "KeyPicker",
            Idx = Idx,
        }

        if KeyPicker.Mode == "Press" then
            assert(ParentObj.Type == "Label" or ParentObj.Type == "Button" or ParentObj.Type == "SubButton", "KeyPicker with the mode 'Press' can be only applied on Labels and Buttons.")

            KeyPicker.SyncToggleState = false
            Info.Modes = { "Press" }
            Info.Mode = "Press"
        end

        if KeyPicker.SyncToggleState then
            Info.Modes = { "Toggle", "Hold" }

            if not table.find(Info.Modes, Info.Mode) then
                Info.Mode = "Toggle"
            end
        end

        local Picking = false
        local IsForButton = ParentObj.Type == "Button" or ParentObj.Type == "SubButton"

        -- Special Keys
        local SpecialKeys = {
            ["MB1"] = Enum.UserInputType.MouseButton1,
            ["MB2"] = Enum.UserInputType.MouseButton2,
            ["MB3"] = Enum.UserInputType.MouseButton3,
        }

        local SpecialKeysInput = {
            [Enum.UserInputType.MouseButton1] = "MB1",
            [Enum.UserInputType.MouseButton2] = "MB2",
            [Enum.UserInputType.MouseButton3] = "MB3",
        }

        -- Modifiers
        local Modifiers = {
            ["LAlt"] = Enum.KeyCode.LeftAlt,
            ["RAlt"] = Enum.KeyCode.RightAlt,

            ["LCtrl"] = Enum.KeyCode.LeftControl,
            ["RCtrl"] = Enum.KeyCode.RightControl,

            ["LShift"] = Enum.KeyCode.LeftShift,
            ["RShift"] = Enum.KeyCode.RightShift,

            ["Tab"] = Enum.KeyCode.Tab,
            ["CapsLock"] = Enum.KeyCode.CapsLock,
        }

        local ModifiersInput = {
            [Enum.KeyCode.LeftAlt] = "LAlt",
            [Enum.KeyCode.RightAlt] = "RAlt",

            [Enum.KeyCode.LeftControl] = "LCtrl",
            [Enum.KeyCode.RightControl] = "RCtrl",

            [Enum.KeyCode.LeftShift] = "LShift",
            [Enum.KeyCode.RightShift] = "RShift",

            [Enum.KeyCode.Tab] = "Tab",
            [Enum.KeyCode.CapsLock] = "CapsLock",
        }

        local IsModifierInput = function(Input)
            return Input.UserInputType == Enum.UserInputType.Keyboard and ModifiersInput[Input.KeyCode] ~= nil
        end

        local GetActiveModifiers = function()
            local ActiveModifiers = {}

            for Name, Input in Modifiers do
                if table.find(ActiveModifiers, Name) then
                    continue
                end
                if not UserInputService:IsKeyDown(Input) then
                    continue
                end

                table.insert(ActiveModifiers, Name)
            end

            return ActiveModifiers
        end

        local AreModifiersHeld = function(Required)
            if not (typeof(Required) == "table" and GetTableSize(Required) > 0) then
                return true
            end

            local ActiveModifiers = GetActiveModifiers()
            local Holding = true

            for _, Name in Required do
                if table.find(ActiveModifiers, Name) then
                    continue
                end

                Holding = false
                break
            end

            return Holding
        end

        local IsInputDown = function(Input)
            if not Input then
                return false
            end

            if SpecialKeysInput[Input.UserInputType] ~= nil then
                return UserInputService:IsMouseButtonPressed(Input.UserInputType)
                    and not UserInputService:GetFocusedTextBox()
            elseif Input.UserInputType == Enum.UserInputType.Keyboard then
                return UserInputService:IsKeyDown(Input.KeyCode) and not UserInputService:GetFocusedTextBox()
            else
                return false
            end
        end

        local ConvertToInputModifiers = function(CurrentModifiers)
            local InputModifiers = {}

            for _, name in CurrentModifiers do
                table.insert(InputModifiers, Modifiers[name])
            end

            return InputModifiers
        end

        local VerifyModifiers = function(CurrentModifiers)
            if typeof(CurrentModifiers) ~= "table" then
                return {}
            end

            local ValidModifiers = {}

            for _, name in CurrentModifiers do
                if not Modifiers[name] then
                    continue
                end

                table.insert(ValidModifiers, name)
            end

            return ValidModifiers
        end

        KeyPicker.Modifiers = VerifyModifiers(KeyPicker.Modifiers)

        local SlideOverflow = true
        local LastDisplayText = nil
        local MaxPickerWidth = 85
        local SlidingLabel

        local SlideForwardTween
        local SlideBackTween
        local WipeTween
        local Hovering = false
        local KeyTransitioning = false
        local HandleForwardTween = function(State)
            if State ~= Enum.PlaybackState.Completed then
                return
            end

            task.wait(1.5)
            if SlideBackTween then
                SlideBackTween:Play()
            end
        end

        local HandleBackTween = function(State)
            if State ~= Enum.PlaybackState.Completed then
                return
            end

            task.wait(1.5)
            if SlideForwardTween then
                SlideForwardTween:Play()
            end
        end

        local SlideForwardConn, SlideBackConn
        local CancelSlidingTweens = function()
            if SlideForwardConn then
                SlideForwardConn:Disconnect()
                SlideForwardConn = nil
            end

            if SlideBackConn then
                SlideBackConn:Disconnect()
                SlideBackConn = nil
            end

            if SlideForwardTween then
                StopTween(SlideForwardTween, true)
                SlideForwardTween = nil
            end

            if SlideBackTween then
                StopTween(SlideBackTween, true)
                SlideBackTween = nil
            end

            RunService.RenderStepped:Wait()
        end

        local Picker = New("TextButton", {
            BackgroundColor3 = "MainColor",
            Size = UDim2.fromOffset(21, 21),
            Text = (IsForButton and SlideOverflow) and "" or KeyPicker.Value,
            TextSize = 14,
            TextTransparency = 0.4,
            Parent = ToggleLabel,
        })

        if IsForButton and SlideOverflow then
            Picker.ClipsDescendants = true

            SlidingLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 1, 0),
                Position = UDim2.new(0, 0, 0, 0),
                Text = KeyPicker.Value,
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Center,
                Parent = Picker,
            })
        end

        New("UIStroke", {
            Color = "OutlineColor",
            Parent = Picker,
        })

        local PickerCorner = New("UICorner", {
            TopLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            Parent = Picker,
        }); table.insert(Library.SpecificCorners, PickerCorner)

        local PickerHoverTween = nil

        local function ApplyPickerTextTransparency(Transparency: number)
            StopTween(PickerHoverTween)
            PickerHoverTween = nil

            Picker.TextTransparency = Transparency
            if SlidingLabel then
                SlidingLabel.TextTransparency = Transparency
            end
        end

        local function TweenPickerTextTransparency(Transparency: number)
            StopTween(PickerHoverTween)

            PickerHoverTween = TweenService:Create(Picker, Library.TweenInfo, {
                TextTransparency = Transparency,
            })
            PickerHoverTween:Play()

            if SlidingLabel then
                TweenService:Create(SlidingLabel, Library.TweenInfo, {
                    TextTransparency = Transparency,
                }):Play()
            end
        end

        table.insert(KeyPicker.Connections, Picker.MouseEnter:Connect(function()
            Hovering = true

            if ParentObj.Disabled or KeyTransitioning then
                return
            end

            TweenPickerTextTransparency(0)
        end))

        table.insert(KeyPicker.Connections, Picker.MouseLeave:Connect(function()
            Hovering = false

            if ParentObj.Disabled or KeyTransitioning then
                return
            end

            TweenPickerTextTransparency(0.4)
        end))

        if IsForButton then
            local Holder = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 21),
                Parent = ToggleLabel.Parent,
            })

            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                Padding = UDim.new(0, 6),
                Parent = Holder,
            })

            New("UIFlexItem", {
                FlexMode = Enum.UIFlexMode.Fill,
                Parent = ToggleLabel,
            })

            ToggleLabel.Parent = Holder
            Picker.Parent = Holder

            Picker.Size = UDim2.new(0, 18, 1, 0)
        end

        local KeybindsToggle = { Normal = KeyPicker.Mode ~= "Toggle" }
        do
            local Holder = New("TextButton", {
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 16),
                Text = "",
                Visible = not Info.NoUI,
                Parent = Library.KeybindContainer,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Holder,
                })
            )
            local ButtonStroke = New("UIStroke", {
                Color = "OutlineColor",
                Enabled = false,
                Parent = Holder,
            })
            local ButtonPadding = New("UIPadding", {
                Parent = Holder,
            })

            local Label = New("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(0, 1),
                Text = "",
                TextSize = 14,
                TextTransparency = 0.5,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Holder,
            })

            local Checkbox = New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = "MainColor",
                Position = UDim2.fromScale(0, 0.5),
                Size = UDim2.fromOffset(14, 14),
                SizeConstraint = Enum.SizeConstraint.RelativeYY,
                Parent = Holder,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Checkbox,
                })
            )
            New("UIStroke", {
                Color = "OutlineColor",
                Parent = Checkbox,
            })

            local CheckImage = Library:CreateIcon(CheckIcon, {
                ImageColor3 = "FontColor",
                ImageTransparency = 1,
                Position = UDim2.fromOffset(2, 2),
                Size = UDim2.new(1, -4, 1, -4),
                Parent = Checkbox,
            })

            function KeybindsToggle:Display(State)
                if KeyPicker.Mode == "Press" then
                    Label.TextTransparency = 0.4
                    SetIconProperties(CheckImage, { ImageTransparency = 1 })
                    return
                end

                Label.TextTransparency = State and 0 or 0.5
                SetIconProperties(CheckImage, { ImageTransparency = State and 0 or 1 })
            end

            function KeybindsToggle:SetText(Text)
                Label.Text = Text
            end

            function KeybindsToggle:SetVisibility(Visibility)
                Holder.Visible = Visibility
            end

            function KeybindsToggle:SetNormal(Normal)
                KeybindsToggle.Normal = Normal

                local IsPress = KeyPicker.Mode == "Press"
                Holder.Active = not Normal or IsPress
                Checkbox.Visible = not Normal
                ButtonStroke.Enabled = IsPress
                Holder.BackgroundTransparency = IsPress and 0 or 1
                Holder.AutomaticSize = IsPress and Enum.AutomaticSize.X or Enum.AutomaticSize.None
                Holder.Size = IsPress and UDim2.fromOffset(0, 20) or UDim2.new(1, 0, 0, 16)
                ButtonPadding.PaddingLeft = UDim.new(0, IsPress and 8 or 0)
                ButtonPadding.PaddingRight = UDim.new(0, IsPress and 8 or 0)

                Label.AutomaticSize = Enum.AutomaticSize.X
                Label.Size = UDim2.fromScale(0, 1)
                Label.TextXAlignment = Enum.TextXAlignment.Left
                Label.Position = (not IsPress and not Normal) and UDim2.fromOffset(22, 0) or UDim2.fromOffset(0, 0)
            end

            KeyPicker.DoClick = function(...) end --// make luau lsp shut up
            table.insert(KeyPicker.Connections, Holder.MouseButton1Click:Connect(function()
                if KeyPicker.Mode == "Press" then
                    KeyPicker:DoClick()
                    return
                end

                if KeybindsToggle.Normal then
                    return
                end

                KeyPicker.Toggled = not KeyPicker.Toggled
                KeyPicker:DoClick()
                KeyPicker:Update()
            end))
            table.insert(KeyPicker.Connections, Holder.MouseEnter:Connect(function()
                if KeyPicker.Mode == "Press" and not ParentObj.Disabled then
                    Label.TextTransparency = 0
                end
            end))
            table.insert(KeyPicker.Connections, Holder.MouseLeave:Connect(function()
                if KeyPicker.Mode == "Press" then
                    Label.TextTransparency = 0.4
                end
            end))

            KeybindsToggle.Holder = Holder
            KeybindsToggle.Label = Label
            KeybindsToggle.Checkbox = Checkbox
            KeybindsToggle.Loaded = true
            table.insert(Library.KeybindToggles, KeybindsToggle)
        end

        local ModeButtons = {}
        local ModeCorners = {}
        local TotalModeButtons = GetTableSize(Info.Modes) + 1
        local MenuCornersOnly = if TotalModeButtons == 1 then "no_left" else "no_top_left"

        local MenuTable
        MenuTable = Library:AddContextMenu(Picker, UDim2.fromOffset(62, 0), function()
            return { Picker.AbsoluteSize.X + 1.5, 0.5 }
        end, 1, function(Active: boolean)
            local Half = UDim.new(0, Library.CornerRadius / 2)
            local Zero = UDim.new(0, 0)

            PickerCorner.TopLeftRadius = Half
            PickerCorner.BottomLeftRadius = Half
            PickerCorner.TopRightRadius = Active and Zero or Half
            PickerCorner.BottomRightRadius = Active and Zero or Half

            local MenuCorner = MenuTable and MenuTable.Corner
            if MenuCorner then
                if MenuCornersOnly == "no_left" then
                    MenuCorner.TopLeftRadius = Zero
                    MenuCorner.BottomLeftRadius = Zero
                    MenuCorner.TopRightRadius = Half
                    MenuCorner.BottomRightRadius = Half
                else
                    MenuCorner.TopLeftRadius = Zero
                    MenuCorner.TopRightRadius = Half
                    MenuCorner.BottomRightRadius = Half
                    MenuCorner.BottomLeftRadius = Half
                end
            end

            for _, Entry in ModeCorners do
                local Corner = Entry.Corner
                if Entry.Style == "single" then
                    Corner.TopLeftRadius = Zero
                    Corner.BottomLeftRadius = Zero
                    Corner.TopRightRadius = Half
                    Corner.BottomRightRadius = Half
                elseif Entry.Style == "first" then
                    Corner.TopLeftRadius = Zero
                    Corner.TopRightRadius = Half
                    Corner.BottomLeftRadius = Zero
                    Corner.BottomRightRadius = Zero
                elseif Entry.Style == "last" then
                    Corner.TopLeftRadius = Zero
                    Corner.TopRightRadius = Zero
                    Corner.BottomLeftRadius = Half
                    Corner.BottomRightRadius = Half
                end
            end
        end, false, MenuCornersOnly, "KeyPicker")
        KeyPicker.Menu = MenuTable

        for Index, Mode in Info.Modes do
            local ModeButton = {}

            local Button = New("TextButton", {
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, IsForButton and 21 or (TotalModeButtons == 1 and 18 or 19)),
                Text = Mode,
                TextSize = 14,
                TextTransparency = 0.5,
                Parent = MenuTable.Menu,
            })

            if Index == 1 and TotalModeButtons == 1 then
                local Corner = New("UICorner", {
                    TopLeftRadius = UDim.new(0, 0),
                    TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
                    BottomLeftRadius = UDim.new(0, 0),
                    BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Button,
                })
                table.insert(Library.SpecificCorners, Corner)
                table.insert(ModeCorners, { Corner = Corner, Style = "single" })
            elseif Index == 1 then
                local Corner = New("UICorner", {
                    TopLeftRadius = UDim.new(0, 0),
                    TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
                    BottomLeftRadius = UDim.new(0, 0),
                    BottomRightRadius = UDim.new(0, 0),
                    Parent = Button,
                })
                table.insert(Library.SpecificCorners, Corner)
                table.insert(ModeCorners, { Corner = Corner, Style = "first" })
            elseif Index == TotalModeButtons then
                local Corner = New("UICorner", {
                    TopLeftRadius = UDim.new(0, 0),
                    TopRightRadius = UDim.new(0, 0),
                    BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
                    BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Button,
                })
                table.insert(Library.SpecificCorners, Corner)
                table.insert(ModeCorners, { Corner = Corner, Style = "last" })
            end

            function ModeButton:Select()
                for _, Button in ModeButtons do
                    Button:Deselect()
                end

                KeyPicker.Mode = Mode

                Button.BackgroundTransparency = 0
                Button.TextTransparency = 0

                MenuTable:Close()
                if KeyPicker.Update then
                    KeyPicker:Update()
                end
            end

            function ModeButton:Deselect()
                KeyPicker.Mode = nil

                Button.BackgroundTransparency = 1
                Button.TextTransparency = 0.5
            end

            table.insert(KeyPicker.Connections, Button.MouseButton1Click:Connect(function()
                ModeButton:Select()
            end))

            table.insert(KeyPicker.Connections, Button.MouseEnter:Connect(function()
                if KeyPicker.Mode == Mode then
                    return
                end

                TweenService:Create(Button, Library.TweenInfo, {
                    BackgroundTransparency = 0.7,
                    TextTransparency = 0.1,
                }):Play()
            end))

            table.insert(KeyPicker.Connections, Button.MouseLeave:Connect(function()
                if KeyPicker.Mode == Mode then
                    return
                end

                TweenService:Create(Button, Library.TweenInfo, {
                    BackgroundTransparency = 1,
                    TextTransparency = 0.5,
                }):Play()
            end))

            if KeyPicker.Mode == Mode then
                ModeButton:Select()
            end

            ModeButtons[Mode] = ModeButton
        end

        do
            local RemoveButton = New("TextButton", {
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                LayoutOrder = TotalModeButtons,
                Size = UDim2.new(1, 0, 0, IsForButton and 21 or 19),
                Text = "Remove",
                TextSize = 14,
                TextTransparency = 0.5,
                Parent = MenuTable.Menu,
            })

            local Corner = New("UICorner", {
                TopLeftRadius = UDim.new(0, 0),
                TopRightRadius = UDim.new(0, 0),
                BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = RemoveButton,
            })
            table.insert(Library.SpecificCorners, Corner)
            table.insert(ModeCorners, { Corner = Corner, Style = "last" })

            table.insert(KeyPicker.Connections, RemoveButton.MouseButton1Click:Connect(function()
                MenuTable:Close()
                KeyPicker:SetValue({ "None", KeyPicker.Mode, {} })
            end))

            table.insert(KeyPicker.Connections, RemoveButton.MouseEnter:Connect(function()
                TweenService:Create(RemoveButton, Library.TweenInfo, {
                    BackgroundTransparency = 0.7,
                    TextTransparency = 0.1,
                }):Play()
            end))

            table.insert(KeyPicker.Connections, RemoveButton.MouseLeave:Connect(function()
                TweenService:Create(RemoveButton, Library.TweenInfo, {
                    BackgroundTransparency = 1,
                    TextTransparency = 0.5,
                }):Play()
            end))
        end

        local SetPickingState = function(State, SkipUpdate: boolean?)
            Picking = State
            Library.IsPicking = State

            if ParentObj then
                ParentObj.AnyKeyPickerPicking = Picking
            end

            if IsForButton then
                ToggleLabel.Visible = not Picking
                LastDisplayText = nil
                RunService.RenderStepped:Wait()
            end

            if SkipUpdate ~= true then
                (KeyPicker :: any):Update()
            end
        end

        function KeyPicker:Display(PickerText)
            if Library.Unloaded then
                return
            end

            local DisplayText = PickerText or KeyPicker.DisplayValue
            if IsForButton and SlideOverflow then
                local X, _Y = Library:GetTextBounds(
                    DisplayText,
                    Picker.FontFace,
                    Picker.TextSize,
                    10000
                )

                local OffsetScale = X + 9
                local TextChanged = LastDisplayText ~= DisplayText
                local LabelWidth

                SlidingLabel.Text = DisplayText
                LastDisplayText = DisplayText

                if Picking then
                    Picker.Size = UDim2.new(1, 0, 1, 0)
                    RunService.RenderStepped:Wait()
                    LabelWidth = Picker.AbsoluteSize.X

                    if LabelWidth <= 0 then
                        LabelWidth = MaxPickerWidth
                    end
                else
                    LabelWidth = math.min(OffsetScale, MaxPickerWidth)
                    Picker.Size = UDim2.new(0, LabelWidth, 1, 0)
                end

                if OffsetScale > LabelWidth then
                    SlidingLabel.TextXAlignment = Enum.TextXAlignment.Left
                    SlidingLabel.Size = UDim2.new(0, OffsetScale, 1, 0)

                    local OverflowDistance = OffsetScale - LabelWidth - 4.5
                    if OverflowDistance > 0 then
                        if TextChanged or not SlideForwardTween then
                            SlidingLabel.Position = UDim2.fromOffset(4.5, 0)
                            CancelSlidingTweens()

                            local Duration = math.max(OverflowDistance / 25, 0.35)
                            local TweenInfo = TweenInfo.new(
                                Duration,
                                Enum.EasingStyle.Linear,
                                Enum.EasingDirection.InOut
                            )

                            SlideForwardTween = TweenService:Create(SlidingLabel, TweenInfo, {
                                Position = UDim2.fromOffset(-OverflowDistance, 0),
                            })

                            SlideBackTween = TweenService:Create(SlidingLabel, TweenInfo, {
                                Position = UDim2.fromOffset(4.5, 0),
                            })

                            SlideForwardTween:Play()

                            if SlideForwardConn then
                                SlideForwardConn:Disconnect()
                            end

                            if SlideBackConn then
                                SlideBackConn:Disconnect()
                            end

                            SlideForwardConn = SlideForwardTween.Completed:Connect(HandleForwardTween)
                            SlideBackConn = SlideBackTween.Completed:Connect(HandleBackTween)
                        end
                    else
                        CancelSlidingTweens()

                        SlidingLabel.TextXAlignment = Enum.TextXAlignment.Center
                        SlidingLabel.Size = UDim2.new(1, 0, 1, 0)
                        SlidingLabel.Position = UDim2.new(0, 0, 0, 0)
                    end
                else
                    CancelSlidingTweens()

                    SlidingLabel.TextXAlignment = Enum.TextXAlignment.Center
                    SlidingLabel.Size = UDim2.new(1, 0, 1, 0)
                    SlidingLabel.Position = UDim2.new(0, 0, 0, 0)
                end
            else
                local X, Y = Library:GetTextBounds(
                    DisplayText,
                    Picker.FontFace,
                    Picker.TextSize,
                    ToggleLabel.AbsoluteSize.X / Library.DPIScale
                )
                local PickerSize = IsForButton and UDim2.new(0, X + 9, 1, 0) or UDim2.fromOffset(X + 9, 21)
                local IsAnimated = Library.Animations and Library.Animations.KeyPicker == true and Picker.Text ~= DisplayText

                if WipeTween then
                    StopTween(WipeTween, true)
                    WipeTween = nil

                    if not IsAnimated then
                        Picker.TextTransparency = ParentObj.Disabled and 0.8 or (Hovering and 0 or 0.4)
                        KeyTransitioning = false
                    end
                end

                if not IsAnimated then
                    Picker.Text = DisplayText
                    Picker.Size = PickerSize
                    return
                end

                StopTween(PickerHoverTween)
                PickerHoverTween = nil
                KeyTransitioning = true

                local WipeInfo = Library.KeyPickerTransitionInfo or TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                local WipeOut = TweenService:Create(Picker, WipeInfo, { TextTransparency = 1 })
                WipeTween = WipeOut

                WipeOut.Completed:Once(function()
                    if WipeTween ~= WipeOut then
                        return
                    end

                    Picker.Text = DisplayText
                    Picker.Size = PickerSize

                    local WipeIn = TweenService:Create(Picker, WipeInfo, {
                        TextTransparency = ParentObj.Disabled and 0.8 or (Hovering and 0 or 0.4),
                    })
                    WipeTween = WipeIn

                    WipeIn.Completed:Once(function()
                        if WipeTween == WipeIn then
                            WipeTween = nil
                            KeyTransitioning = false
                        end
                    end)

                    WipeIn:Play()
                end)

                WipeOut:Play()
            end
        end

        function KeyPicker:Update()
            local Disabled = ParentObj.Disabled == true

            if Disabled and Picking then
                SetPickingState(false, true)
            end

            KeyPicker:Display()

            Picker.Active = not Disabled
            ApplyPickerTextTransparency(Disabled and 0.8 or 0.4)

            if Disabled then
                if MenuTable.Active then
                    MenuTable:Close()
                end
            end

            if KeyPicker.Mode == "Toggle" and ParentObj.Type == "Toggle" and ParentObj.Disabled then
                KeybindsToggle:SetVisibility(false)
                return
            end

            local State = KeyPicker:GetState()
            local ShowToggle = Library.ShowToggleFrameInKeybinds and KeyPicker.Mode == "Toggle"

            if KeyPicker.SyncToggleState and ParentObj.Value ~= State then
                ParentObj:SetValue(State)
                State = KeyPicker:GetState()
            end

            if Info.NoUI then
                return
            end

            if KeybindsToggle.Loaded then
                if ShowToggle then
                    KeybindsToggle:SetNormal(false)
                else
                    KeybindsToggle:SetNormal(true)
                end

                KeybindsToggle:SetText(("[%s] %s (%s)"):format(KeyPicker.DisplayValue, KeyPicker.Text, KeyPicker.Mode))
                KeybindsToggle:SetVisibility(KeyPicker.MenuVisible ~= false)
                KeybindsToggle:Display(State)
            end
        end

        function KeyPicker:GetState()
            if KeyPicker.Mode == "Always" then
                return true
            elseif KeyPicker.Mode == "Hold" then
                local Key = KeyPicker.Value
                if Key == "None" then
                    return false
                end

                if not AreModifiersHeld(KeyPicker.Modifiers) then
                    return false
                end

                if Picking then
                    return false
                end

                if SpecialKeys[Key] ~= nil then
                    if Library.Toggled then
                        return false
                    end

                    return UserInputService:IsMouseButtonPressed(SpecialKeys[Key])
                        and not UserInputService:GetFocusedTextBox()
                else
                    return UserInputService:IsKeyDown(Enum.KeyCode[Key] :: any) and not UserInputService:GetFocusedTextBox()
                end
            else
                return KeyPicker.Toggled
            end
        end

        function KeyPicker:OnChanged(Func)
            KeyPicker.Changed = Func
        end

        function KeyPicker:OnClick(Func)
            KeyPicker.Clicked = Func
        end

        function KeyPicker:DoClick()
            if Picking or ParentObj.Disabled then
                return
            end

            if KeyPicker.Mode == "Press" then
                if KeyPicker.Toggled and Info.WaitForCallback == true then
                    return
                end

                KeyPicker.Toggled = true
            end

            Library:SafeCallback(KeyPicker.Callback, KeyPicker.Toggled)
            Library:SafeCallback(KeyPicker.Clicked, KeyPicker.Toggled)

            if IsForButton then
                Library:SafeCallback(ParentObj.Func, KeyPicker.Toggled)
            end

            if Library.ToggleKeybind == KeyPicker and Library.Toggle then
                Library:Toggle()
            end

            if KeyPicker.Mode == "Press" then
                KeyPicker.Toggled = false
            end
        end

        function KeyPicker:RunChanged(IsKeyValid, KeyCode)
            if ParentObj.Disabled then
                return
            end

            if IsKeyValid == nil or KeyCode == nil then
                IsKeyValid, KeyCode = pcall(function()
                    if KeyPicker.Value == "None" then
                        return nil
                    end

                    if SpecialKeys[KeyPicker.Value] == nil then
                        return Enum.KeyCode[KeyPicker.Value]
                    end

                    return SpecialKeys[KeyPicker.Value]
                end)
            end

            local NewModifiers = ConvertToInputModifiers(KeyPicker.Modifiers)
            Library:SafeCallback(KeyPicker.ChangedCallback, KeyCode, NewModifiers)
            Library:SafeCallback(KeyPicker.Changed, KeyCode, NewModifiers)
        end

        function KeyPicker:SetValue(Data)
            local Key, Mode, Modifiers = Data[1], Data[2], Data[3]

            local IsKeyValid, KeyCode = pcall(function()
                if Key == "None" then
                    Key = nil
                    return nil
                end

                if SpecialKeys[Key] == nil then
                    return Enum.KeyCode[Key]
                end

                return SpecialKeys[Key]
            end)

            if Key == nil then
                KeyPicker.Value = "None"
            elseif IsKeyValid then
                KeyPicker.Value = Key
            else
                KeyPicker.Value = "Unknown"
            end

            KeyPicker.Modifiers =
                VerifyModifiers(if typeof(Modifiers) == "table" then Modifiers else KeyPicker.Modifiers)
            KeyPicker.DisplayValue = if GetTableSize(KeyPicker.Modifiers) > 0
                then (table.concat(KeyPicker.Modifiers, " + ") .. " + " .. KeyPicker.Value)
                else KeyPicker.Value

            if ModeButtons[Mode] then
                ModeButtons[Mode]:Select()
            end

            KeyPicker:Update()
            KeyPicker:RunChanged(IsKeyValid, KeyCode)
        end

        function KeyPicker:SetText(Text)
            KeyPicker.Text = Text
            KeybindsToggle:SetText(Text)
            KeyPicker:Update()

            local KeybindMenu = Library.KeybindMenu
            if KeybindMenu and KeybindMenu.SettingsOpen then
                KeybindMenu:RefreshSettings()
            end
        end

        function KeyPicker:SetMenuVisibility(Visible: boolean)
            assert(typeof(Visible) == "boolean", "Visible must be a boolean")

            KeyPicker.MenuVisible = Visible
            KeyPicker:Update()

            local KeybindMenu = Library.KeybindMenu
            if KeybindMenu and KeybindMenu.SettingsOpen then
                KeybindMenu:RefreshSettings()
            end
        end

        table.insert(KeyPicker.Connections, Picker.MouseButton1Click:Connect(function()
            if Picking or Library.IsPicking or ParentObj.Disabled then
                return
            end

            SetPickingState(true)

            KeyPicker:Display("...")

            -- Wait for any input --
            local ActiveModifiers = {}
            local CurrentInput = nil

            local IsValidInput = function(InputObj)
                if InputObj.KeyCode == Enum.KeyCode.Escape then
                    return true
                end

                local IsMod = IsModifierInput(InputObj)
                local KeyName
                if SpecialKeysInput[InputObj.UserInputType] ~= nil then
                    KeyName = SpecialKeysInput[InputObj.UserInputType]
                elseif InputObj.UserInputType == Enum.UserInputType.Keyboard then
                    if IsMod then
                        KeyName = ModifiersInput[InputObj.KeyCode]
                    else
                        KeyName = InputObj.KeyCode.Name
                    end
                end

                if KeyName then
                    if IsMod then
                        if KeyPicker.WhitelistedModifiers and #KeyPicker.WhitelistedModifiers > 0 and not table.find(KeyPicker.WhitelistedModifiers, KeyName) then
                            return false
                        end

                        if KeyPicker.BlacklistedModifiers and table.find(KeyPicker.BlacklistedModifiers, KeyName) then
                            return false
                        end
                    else
                        if KeyPicker.Whitelisted and #KeyPicker.Whitelisted > 0 and not table.find(KeyPicker.Whitelisted, KeyName) then
                            return false
                        end

                        if KeyPicker.Blacklisted and table.find(KeyPicker.Blacklisted, KeyName) then
                            return false
                        end
                    end
                end

                return true
            end

            -- Wait for the first valid InputBegan --
            while true do
                local InputObj = UserInputService.InputBegan:Wait()
                if UserInputService:GetFocusedTextBox() ~= nil then
                    SetPickingState(false)
                    return
                end

                if IsValidInput(InputObj) then
                    CurrentInput = InputObj
                    break
                end
            end

            -- If it's a modifier key, we wait for either its release or another input --
            while IsModifierInput(CurrentInput) do
                if CurrentInput.KeyCode == Enum.KeyCode.Escape then
                    break
                end

                -- Display the current state including the current modifier key --
                local ModName = ModifiersInput[CurrentInput.KeyCode]
                if ModName then
                    local text = if #ActiveModifiers > 0 then table.concat(ActiveModifiers, " + ") .. " + " .. ModName .. " + ..." else ModName .. " + ..."
                    KeyPicker:Display(text)
                end

                local NextInput = nil
                local Released = false

                local BeganConn
                local EndedConn

                BeganConn = UserInputService.InputBegan:Connect(function(InputObj)
                    if UserInputService:GetFocusedTextBox() ~= nil then
                        return
                    end
                    if IsValidInput(InputObj) then
                        NextInput = InputObj
                    end
                end)

                EndedConn = UserInputService.InputEnded:Connect(function(InputObj)
                    if InputObj.KeyCode == CurrentInput.KeyCode then
                        Released = true
                    end
                end)

                repeat
                    task.wait()
                until Released or NextInput or UserInputService:GetFocusedTextBox() ~= nil or Library.Unloaded

                if BeganConn then BeganConn:Disconnect() end
                if EndedConn then EndedConn:Disconnect() end

                if UserInputService:GetFocusedTextBox() ~= nil or Library.Unloaded then
                    SetPickingState(false)
                    return
                end

                if Released then
                    break -- Use modifier key as bind
                elseif NextInput then
                    -- Add another modifier or continue to normal key
                    local OldModName = ModifiersInput[CurrentInput.KeyCode]
                    if OldModName and not table.find(ActiveModifiers, OldModName) then
                        ActiveModifiers[#ActiveModifiers + 1] = OldModName
                    end

                    CurrentInput = NextInput
                    if CurrentInput.KeyCode == Enum.KeyCode.Escape then
                        break
                    end
                end
            end

            local Key = "Unknown"
            if SpecialKeysInput[CurrentInput.UserInputType] ~= nil then
                Key = SpecialKeysInput[CurrentInput.UserInputType]
            elseif CurrentInput.UserInputType == Enum.UserInputType.Keyboard then
                Key = CurrentInput.KeyCode == Enum.KeyCode.Escape and "None" or CurrentInput.KeyCode.Name
            end

            ActiveModifiers = if CurrentInput.KeyCode == Enum.KeyCode.Escape or Key == "Unknown" then {} else ActiveModifiers

            KeyPicker.Toggled = if ParentObj.Type == "Toggle" then ParentObj.Value else false
            KeyPicker:SetValue({ Key, KeyPicker.Mode, ActiveModifiers })

            repeat
                task.wait()
            until not IsInputDown(CurrentInput) or UserInputService:GetFocusedTextBox()

            SetPickingState(false)
        end))

        table.insert(KeyPicker.Connections, Picker.MouseButton2Click:Connect(function()
            if ParentObj.Disabled then
                return
            end

            MenuTable:Toggle()
        end))

        table.insert(KeyPicker.Connections, UserInputService.InputBegan:Connect(function(Input: InputObject)
            if Library.Unloaded then
                return
            end

            local IsMouse = IsMouseClickInput(Input)
            if
                ParentObj.Disabled
                or KeyPicker.Mode == "Always"
                or KeyPicker.Value == "Unknown"
                or KeyPicker.Value == "None"
                or Picking
                or Library.IsPicking
                or UserInputService:GetFocusedTextBox()
                or (IsMouse and Library.Toggled)
            then
                return
            end

            local Key = KeyPicker.Value
            local HoldingModifiers = AreModifiersHeld(KeyPicker.Modifiers)
            local HoldingKey = false

            if
                Key
                and HoldingModifiers == true
                and (
                    SpecialKeysInput[Input.UserInputType] == Key
                    or (Input.UserInputType == Enum.UserInputType.Keyboard and Input.KeyCode.Name == Key)
                )
            then
                HoldingKey = true
            end

            if HoldingKey then
                if KeyPicker.Mode == "Toggle" then
                    KeyPicker.Toggled = not KeyPicker.Toggled
                    KeyPicker:DoClick()
                elseif KeyPicker.Mode == "Press" then
                    KeyPicker:DoClick()
                elseif KeyPicker.Mode == "Hold" then
                    InputChanged = Input.Changed:Connect(function()
                        if KeyPicker:GetState() then
                            return
                        end

                        KeyPicker:Update()
                        if InputChanged and InputChanged.Connected then
                            InputChanged:Disconnect()
                            InputChanged = nil
                        end
                    end)
                end

                KeyPicker:Update()
            end
        end))

        KeyPicker:Update()

        if not ParentObj.Addons then
            ParentObj.Addons = {}
        end

        table.insert(ParentObj.Addons, KeyPicker)

        KeyPicker.Default = KeyPicker.Value
        KeyPicker.DefaultModifiers = table.clone(KeyPicker.Modifiers or {})

        function KeyPicker:Destroy()
            KeyPicker.Destroyed = true

            if SlideForwardConn then
                SlideForwardConn:Disconnect()
                SlideForwardConn = nil
            end

            if SlideBackConn then
                SlideBackConn:Disconnect()
                SlideBackConn = nil
            end

            if KeyPicker.Connections then
                for _, Connection in KeyPicker.Connections do
                    Connection:Disconnect()
                end
            end

            if KeybindsToggle and KeybindsToggle.Loaded then
                if KeybindsToggle.Holder then
                    KeybindsToggle.Holder:Destroy()
                end
                local KTIdx = table.find(Library.KeybindToggles, KeybindsToggle)
                if KTIdx then
                    table.remove(Library.KeybindToggles, KTIdx)
                end
            end

            if MenuTable then
                MenuTable:Destroy()
            end

            if IsForButton and SlideOverflow then
                if SlideForwardTween then
                    SlideForwardTween:Destroy()
                end

                if SlideBackTween then
                    SlideBackTween:Destroy()
                end
            end

            if Picker then
                Picker:Destroy()
            end

            if ParentObj and ParentObj.Addons then
                local AddonIdx = table.find(ParentObj.Addons, KeyPicker)

                if AddonIdx then
                    table.remove(ParentObj.Addons, AddonIdx)
                end
            end

            Options[Idx] = nil

            local KeybindMenu = Library.KeybindMenu
            if KeybindMenu and KeybindMenu.SettingsOpen then
                KeybindMenu:RefreshSettings()
            end
        end

        Options[Idx] = KeyPicker

        local KeybindMenu = Library.KeybindMenu
        if KeybindMenu and KeybindMenu.SettingsOpen then
            KeybindMenu:RefreshSettings()
        end

        return self
    end

    local HueSequenceTable = {}
    for Hue = 0, 1, 0.1 do
        table.insert(HueSequenceTable, ColorSequenceKeypoint.new(Hue, Color3.fromHSV(Hue, 1, 1)))
    end
    function Funcs:AddColorPicker(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.ColorPicker)

        local ParentObj = self
        local ToggleLabel = ParentObj.TextLabel

        local ColorPicker = {
            Connections = {},
            Destroyed = false,

            Value = Info.Default,

            Transparency = Info.Transparency or 0,
            Title = Info.Title,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Type = "ColorPicker",
        }
        ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib = ColorPicker.Value:ToHSV()

        local Holder = New("TextButton", {
            BackgroundColor3 = ColorPicker.Value,
            Size = UDim2.fromOffset(21, 21),
            Text = "",
            Parent = ToggleLabel,
        })

        local HolderStroke = New("UIStroke", {
            Color = Library:GetDarkerColor(ColorPicker.Value),
            Parent = Holder,
        })

        local ColorPickerCorner = New("UICorner", {
            TopLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            Parent = Holder,
        }); table.insert(Library.SpecificCorners, ColorPickerCorner)

        local HolderTransparency = New("ImageLabel", {
            Image = CustomImageManager.GetAsset("TransparencyTexture"),
            ImageTransparency = (1 - ColorPicker.Transparency),
            ScaleType = Enum.ScaleType.Tile,
            Position = UDim2.new(0, -1, 0, -1),
            Size = UDim2.new(1, 2, 1, 2),
            TileSize = UDim2.fromOffset(9, 9),
            Parent = Holder,
        })

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = HolderTransparency,
            })
        )

        --// Color Menu \\--
        local MapSize = Library.IsMobile and 140 or 200
        local BarWidth = 16
        local MenuWidth = MapSize + BarWidth + 6 + 12
        if Info.Transparency then
            MenuWidth += BarWidth + 6
        end

        local ColorMenu
        local FooterCorner
        ColorMenu = Library:AddContextMenu(
            Holder,
            UDim2.fromOffset(MenuWidth, 0),
            function()
                return { 0.5, Holder.AbsoluteSize.Y + 1.5 }
            end,
            1, function(Active: boolean)
                local Half = UDim.new(0, Library.CornerRadius / 2)
                local Zero = UDim.new(0, 0)

                ColorPickerCorner.TopLeftRadius = Half
                ColorPickerCorner.TopRightRadius = Half
                ColorPickerCorner.BottomRightRadius = Active and Zero or Half
                ColorPickerCorner.BottomLeftRadius = Active and Zero or Half

                local MenuCorner = ColorMenu and ColorMenu.Corner
                if MenuCorner then
                    MenuCorner.TopLeftRadius = Zero
                    MenuCorner.TopRightRadius = Half
                    MenuCorner.BottomRightRadius = Half
                    MenuCorner.BottomLeftRadius = Half
                end

                if FooterCorner then
                    FooterCorner.TopLeftRadius = Zero
                    FooterCorner.TopRightRadius = Zero
                    FooterCorner.BottomLeftRadius = Half
                    FooterCorner.BottomRightRadius = Half
                end
            end, false, "no_top_left", "ColorPicker")
        ColorMenu.List.Padding = UDim.new(0, 0)
        ColorPicker.ColorMenu = ColorMenu

        --// Content Holder \\--
        local ContentHolder = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            Parent = ColorMenu.Menu,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 8),
            Parent = ContentHolder,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 6),
            PaddingLeft = UDim.new(0, 6),
            PaddingRight = UDim.new(0, 6),
            PaddingTop = UDim.new(0, 6),
            Parent = ContentHolder,
        })

        --// Footer \\--
        local FooterHeight = Library.IsMobile and 30 or 22

        local FooterBackground = New("Frame", {
            BackgroundColor3 = function()
                return Library:GetBetterColor(Library.Scheme.BackgroundColor, 4)
            end,
            ClipsDescendants = true,
            Size = UDim2.new(1, 0, 0, FooterHeight),
            Parent = ColorMenu.Menu,
        })
        FooterCorner = New("UICorner", {
            TopLeftRadius = UDim.new(0, 0),
            TopRightRadius = UDim.new(0, 0),
            BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
            Parent = FooterBackground,
        })
        table.insert(Library.SpecificCorners, FooterCorner)
        Library:MakeLine(FooterBackground, {
            Position = UDim2.fromScale(0, 0),
            Size = UDim2.new(1, 0, 0, 1),
        })

        local FooterBar = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Parent = FooterBackground,
        })
        New("UIPadding", {
            PaddingLeft = UDim.new(0, 6),
            PaddingRight = UDim.new(0, Info.Resizable and (FooterHeight + 4) or 6),
            Parent = FooterBar,
        })

        local FooterInfoLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Text = "",
            TextSize = 14,
            TextTransparency = 0.5,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Center,
            Parent = FooterBar,
        })

        local function RefreshFooterInfo()
            FooterInfoLabel.Text = string.format(
                "#%s • %d, %d, %d",
                ColorPicker.Value:ToHex(),
                math.floor(ColorPicker.Value.R * 255),
                math.floor(ColorPicker.Value.G * 255),
                math.floor(ColorPicker.Value.B * 255)
            )
        end
        RefreshFooterInfo()

        if typeof(ColorPicker.Title) == "string" then
            New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 8),
                Text = ColorPicker.Title,
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = ContentHolder,
            })
        end

        local ColorHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, MapSize),
            Parent = ContentHolder,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            Padding = UDim.new(0, 6),
            Parent = ColorHolder,
        })

        --// Sat Map
        local SatVipMap = New("ImageButton", {
            BackgroundColor3 = ColorPicker.Value,
            Image = CustomImageManager.GetAsset("SaturationMap"),
            Size = UDim2.fromOffset(MapSize, MapSize),
            Parent = ColorHolder,
        })

        local SatVibCursor = New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = "WhiteColor",
            Size = UDim2.fromOffset(6, 6),
            Parent = SatVipMap,
        })
        New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = SatVibCursor,
        })
        New("UIStroke", {
            Color = "DarkColor",
            Parent = SatVibCursor,
        })

        --// Hue
        local HueSelector = New("TextButton", {
            Size = UDim2.fromOffset(BarWidth, MapSize),
            Text = "",
            Parent = ColorHolder,
        })
        New("UIGradient", {
            Color = ColorSequence.new(HueSequenceTable),
            Rotation = 90,
            Parent = HueSelector,
        })

        local HueCursor = New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = "WhiteColor",
            BorderColor3 = "DarkColor",
            BorderSizePixel = 1,
            Position = UDim2.fromScale(0.5, ColorPicker.Hue),
            Size = UDim2.new(1, 2, 0, 1),
            Parent = HueSelector,
        })

        --// Alpha
        local TransparencySelector, TransparencyColor, TransparencyCursor
        if Info.Transparency then
            TransparencySelector = New("ImageButton", {
                Image = CustomImageManager.GetAsset("TransparencyTexture"),
                ScaleType = Enum.ScaleType.Tile,
                Size = UDim2.fromOffset(BarWidth, MapSize),
                TileSize = UDim2.fromOffset(8, 8),
                Parent = ColorHolder,
            })

            TransparencyColor = New("Frame", {
                BackgroundColor3 = ColorPicker.Value,
                Size = UDim2.fromScale(1, 1),
                Parent = TransparencySelector,
            })
            New("UIGradient", {
                Rotation = 90,
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0),
                    NumberSequenceKeypoint.new(1, 1),
                }),
                Parent = TransparencyColor,
            })

            TransparencyCursor = New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundColor3 = "WhiteColor",
                BorderColor3 = "DarkColor",
                BorderSizePixel = 1,
                Position = UDim2.fromScale(0.5, ColorPicker.Transparency),
                Size = UDim2.new(1, 2, 0, 1),
                Parent = TransparencySelector,
            })
        end

        --// Resizing \\--
        local ResizeGrabber
        if Info.Resizable then
            local BaseMapSize = 200
            local BaseBarWidth = BarWidth
            local BasePadding = 6
            local MinMapSize = 140

            ColorPicker.MapWidth = MapSize
            ColorPicker.MapHeight = MapSize

            local function GetBarWidth(MapWidth)
                return math.clamp(math.floor((MapWidth / BaseMapSize) * BaseBarWidth + 0.5), 12, 24)
            end

            local function GetContentWidth(MapWidth)
                local CurrentBarWidth = GetBarWidth(MapWidth)
                local Width = MapWidth + CurrentBarWidth + BasePadding
                if Info.Transparency then
                    Width += (CurrentBarWidth + BasePadding)
                end

                return Width + 12
            end

            local FixedVerticalOverhead = 6 + 6 + 8 + 20 + 8 + 20 + FooterHeight
            if typeof(ColorPicker.Title) == "string" then
                FixedVerticalOverhead += 8 + 8
            end

            local function ClampToViewport(NewWidth, NewHeight)
                local Camera = workspace.CurrentCamera
                if not Camera then
                    return NewWidth, NewHeight
                end

                local ViewportSize = Camera.ViewportSize
                local ScreenMargin = 12

                local MaxWidth = (ViewportSize.X - ColorMenu.Menu.AbsolutePosition.X - ScreenMargin) / Library.DPIScale
                local MaxHeight = (ViewportSize.Y - ColorMenu.Menu.AbsolutePosition.Y - ScreenMargin) / Library.DPIScale - FixedVerticalOverhead

                while NewWidth > MinMapSize and GetContentWidth(NewWidth) > MaxWidth do
                    NewWidth -= 4
                end

                if NewHeight > MaxHeight then
                    NewHeight = math.max(MinMapSize, math.floor(MaxHeight))
                end

                return NewWidth, NewHeight
            end

            local function UpdateColorMenuSize(NewWidth, NewHeight)
                NewWidth = math.max(MinMapSize, math.floor(NewWidth + 0.5))
                NewHeight = math.max(MinMapSize, math.floor(NewHeight + 0.5))
                NewWidth, NewHeight = ClampToViewport(NewWidth, NewHeight)

                if NewWidth == ColorPicker.MapWidth and NewHeight == ColorPicker.MapHeight then
                    return
                end

                local CurrentBarWidth = GetBarWidth(NewWidth)
                local CursorSize = math.clamp(math.floor((math.min(NewWidth, NewHeight) / BaseMapSize) * 6 + 0.5), 4, 10)

                ColorHolder.Size = UDim2.new(1, 0, 0, NewHeight)
                SatVipMap.Size = UDim2.fromOffset(NewWidth, NewHeight)
                SatVibCursor.Size = UDim2.fromOffset(CursorSize, CursorSize)
                HueSelector.Size = UDim2.new(0, CurrentBarWidth, 0, NewHeight)

                if TransparencySelector then
                    TransparencySelector.Size = UDim2.new(0, CurrentBarWidth, 0, NewHeight)
                end

                ColorPicker.MapWidth = NewWidth
                ColorPicker.MapHeight = NewHeight
                ColorMenu:SetSize(UDim2.new(0, GetContentWidth(NewWidth), 0, 0))
            end

            ResizeGrabber = New("TextButton", {
                AnchorPoint = Vector2.new(1, 1),
                BackgroundTransparency = 1,
                Position = UDim2.new(1, -Library.CornerRadius / 4, 0.95, 0),
                Size = UDim2.fromScale(0.8, 0.8),
                SizeConstraint = Enum.SizeConstraint.RelativeYY,
                Text = "",
                Parent = FooterBackground,
            })
            Library:CreateIcon(ResizeIcon, {
                ImageColor3 = "FontColor",
                ImageTransparency = 0.5,
                Position = UDim2.fromOffset(2, 2),
                Size = UDim2.new(1, -4, 1, -4),
                Parent = ResizeGrabber,
            })

            table.insert(ColorPicker.Connections, ResizeGrabber.InputBegan:Connect(function(Input: InputObject)
                if not IsDragInput(Input) then
                    return
                end

                Library.CantDragForced = true
                local StartMouse = Vector2.new(Mouse.X, Mouse.Y)
                local StartWidth = ColorPicker.MapWidth
                local StartHeight = ColorPicker.MapHeight

                while IsDragInput(Input) and not ColorPicker.Destroyed do
                    local Delta = (Vector2.new(Mouse.X, Mouse.Y) - StartMouse) / Library.DPIScale
                    UpdateColorMenuSize(StartWidth + Delta.X, StartHeight + Delta.Y)

                    RunService.RenderStepped:Wait()
                end

                Library.CantDragForced = false
            end))
        end

        local InfoHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 20),
            Parent = ContentHolder,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalFlex = Enum.UIFlexAlignment.Fill,
            Padding = UDim.new(0, 8),
            Parent = InfoHolder,
        })

        local HueBox = New("TextBox", {
            BackgroundColor3 = "MainColor",
            ClearTextOnFocus = false,
            Size = UDim2.fromScale(1, 1),
            Text = "#??????",
            TextSize = 14,
            Parent = InfoHolder,
        })

        local HueBoxStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = HueBox,
        })

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = HueBox,
            })
        )

        local RgbBox = New("TextBox", {
            BackgroundColor3 = "MainColor",
            ClearTextOnFocus = false,
            Size = UDim2.fromScale(1, 1),
            Text = "?, ?, ?",
            TextSize = 14,
            Parent = InfoHolder,
        })

        local RgbBoxStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = RgbBox,
        })

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = RgbBox,
            })
        )

        --// Context Menu \\--
        local ContextMenu
        ContextMenu = Library:AddContextMenu(Holder, UDim2.fromOffset(93, 0), function()
            return { Holder.AbsoluteSize.X + 1.5, 0.5 }
        end, 1, function(Active: boolean)
            local Half = UDim.new(0, Library.CornerRadius / 2)
            local Zero = UDim.new(0, 0)

            ColorPickerCorner.TopLeftRadius = Half
            ColorPickerCorner.BottomLeftRadius = Half
            ColorPickerCorner.TopRightRadius = Active and Zero or Half
            ColorPickerCorner.BottomRightRadius = Active and Zero or Half

            local MenuCorner = ContextMenu and ContextMenu.Corner
            if MenuCorner then
                MenuCorner.TopLeftRadius = Zero
                MenuCorner.TopRightRadius = Half
                MenuCorner.BottomRightRadius = Half
                MenuCorner.BottomLeftRadius = Half
            end
        end, false, "no_top_left")
        ColorPicker.ContextMenu = ContextMenu
        ContextMenu.List.Padding = UDim.new(0, 6)
        do
            local function CreateButton(Text, Func)
                local Button = New("TextButton", {
                    BackgroundColor3 = "MainColor",
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 21),
                    Text = Text,
                    TextSize = 14,
                    Parent = ContextMenu.Menu,
                })

                table.insert(ColorPicker.Connections, Button.MouseButton1Click:Connect(function()
                    Library:SafeCallback(Func)
                    ContextMenu:Close()
                end))

                table.insert(ColorPicker.Connections, Button.MouseEnter:Connect(function()
                    TweenService:Create(Button, Library.TweenInfo, {
                        BackgroundTransparency = 0.7,
                    }):Play()
                end))

                table.insert(ColorPicker.Connections, Button.MouseLeave:Connect(function()
                    TweenService:Create(Button, Library.TweenInfo, {
                        BackgroundTransparency = 1,
                    }):Play()
                end))
            end

            CreateButton("Copy color", function()
                Library.CopiedColor = { ColorPicker.Value, ColorPicker.Transparency }
            end)

            ColorPicker.SetValueRGB = function(...) end --// make luau lsp shut up
            CreateButton("Paste color", function()
                if not Library.CopiedColor then
                    return
                end

                ColorPicker:SetValueRGB(Library.CopiedColor[1], Library.CopiedColor[2])
            end)

            if setclipboard then
                CreateButton("Copy Hex", function()
                    setclipboard(tostring(ColorPicker.Value:ToHex()))
                end)

                CreateButton("Copy RGB", function()
                    setclipboard(table.concat({
                        math.floor(ColorPicker.Value.R * 255),
                        math.floor(ColorPicker.Value.G * 255),
                        math.floor(ColorPicker.Value.B * 255),
                    }, ", "))
                end)
            end
        end

        --// Copy/Paste Buttons \\--
        local ActionHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 20),
            Parent = ContentHolder,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalFlex = Enum.UIFlexAlignment.Fill,
            Padding = UDim.new(0, 8),
            Parent = ActionHolder,
        })

        local CopyColorButton = New("TextButton", {
            BackgroundColor3 = "MainColor",
            Size = UDim2.fromScale(1, 1),
            Text = "Copy color",
            TextSize = 14,
            Parent = ActionHolder,
        })
        New("UIStroke", {
            Color = "OutlineColor",
            Parent = CopyColorButton,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = CopyColorButton,
            })
        )

        local PasteColorButton = New("TextButton", {
            BackgroundColor3 = "MainColor",
            Size = UDim2.fromScale(1, 1),
            Text = "Paste color",
            TextSize = 14,
            Parent = ActionHolder,
        })
        New("UIStroke", {
            Color = "OutlineColor",
            Parent = PasteColorButton,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = PasteColorButton,
            })
        )

        local CopyColorOriginalText = CopyColorButton.Text
        local PasteColorOriginalText = PasteColorButton.Text
        local CopyColorResetId = 0
        local PasteColorResetId = 0

        table.insert(ColorPicker.Connections, CopyColorButton.MouseEnter:Connect(function()
            TweenService:Create(CopyColorButton, Library.TweenInfo, {
                BackgroundColor3 = Library:GetBetterColor(Library.Scheme.MainColor, 10),
            }):Play()
        end))

        table.insert(ColorPicker.Connections, CopyColorButton.MouseLeave:Connect(function()
            TweenService:Create(CopyColorButton, Library.TweenInfo, {
                BackgroundColor3 = Library.Scheme.MainColor,
            }):Play()
        end))

        table.insert(ColorPicker.Connections, PasteColorButton.MouseEnter:Connect(function()
            TweenService:Create(PasteColorButton, Library.TweenInfo, {
                BackgroundColor3 = Library:GetBetterColor(Library.Scheme.MainColor, 10),
            }):Play()
        end))

        table.insert(ColorPicker.Connections, PasteColorButton.MouseLeave:Connect(function()
            TweenService:Create(PasteColorButton, Library.TweenInfo, {
                BackgroundColor3 = Library.Scheme.MainColor,
            }):Play()
        end))

        table.insert(ColorPicker.Connections, CopyColorButton.MouseButton1Click:Connect(function()
            Library.CopiedColor = { ColorPicker.Value, ColorPicker.Transparency }

            CopyColorResetId += 1
            local ThisResetId = CopyColorResetId
            CopyColorButton.Text = "Copied color"

            task.delay(1, function()
                if ColorPicker.Destroyed or ThisResetId ~= CopyColorResetId then
                    return
                end

                CopyColorButton.Text = CopyColorOriginalText
            end)
        end))

        table.insert(ColorPicker.Connections, PasteColorButton.MouseButton1Click:Connect(function()
            PasteColorResetId += 1
            local ThisResetId = PasteColorResetId

            if not Library.CopiedColor then
                PasteColorButton.Text = "Nothing to paste"
            else
                ColorPicker:SetValueRGB(Library.CopiedColor[1], Library.CopiedColor[2])
                PasteColorButton.Text = "Pasted color"
            end

            task.delay(1, function()
                if ColorPicker.Destroyed or ThisResetId ~= PasteColorResetId then
                    return
                end

                PasteColorButton.Text = PasteColorOriginalText
            end)
        end))

        --// End \\--
        function ColorPicker:SetHSVFromRGB(Color)
            ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib = Color:ToHSV()
        end

        function ColorPicker:Display()
            if Library.Unloaded then
                return
            end

            ColorPicker.Value = Color3.fromHSV(ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib)

            SatVipMap.BackgroundColor3 = Color3.fromHSV(ColorPicker.Hue, 1, 1)
            if TransparencyColor then
                TransparencyColor.BackgroundColor3 = ColorPicker.Value
            end

            SatVibCursor.Position = UDim2.fromScale(ColorPicker.Sat, 1 - ColorPicker.Vib)
            HueCursor.Position = UDim2.fromScale(0.5, ColorPicker.Hue)
            if TransparencyCursor then
                TransparencyCursor.Position = UDim2.fromScale(0.5, ColorPicker.Transparency)
            end

            HueBox.Text = "#" .. ColorPicker.Value:ToHex()
            RgbBox.Text = table.concat({
                math.floor(ColorPicker.Value.R * 255),
                math.floor(ColorPicker.Value.G * 255),
                math.floor(ColorPicker.Value.B * 255),
            }, ", ")

            RefreshFooterInfo()
        end

        local function ApplyHolderVisual(Disabled: boolean)
            Holder.Active = not Disabled
            HolderStroke.Transparency = Disabled and 0.5 or 0
            Holder.BackgroundTransparency = Disabled and 0.5 or 0

            if Disabled then
                Holder.BackgroundColor3 = ColorPicker.Value:Lerp(Library.Scheme.BackgroundColor, 0.5)
                HolderTransparency.ImageTransparency = math.clamp((1 - ColorPicker.Transparency) + 0.5, 0, 1)
            else
                Holder.BackgroundColor3 = ColorPicker.Value
                HolderStroke.Color = Library:GetDarkerColor(ColorPicker.Value)
                HolderTransparency.ImageTransparency = (1 - ColorPicker.Transparency)
            end
        end

        function ColorPicker:RunChanged()
            if ParentObj.Disabled then
                return
            end

            Library:SafeCallback(ColorPicker.Callback, ColorPicker.Value)
            Library:SafeCallback(ColorPicker.Changed, ColorPicker.Value)
        end

        function ColorPicker:Update()
            ColorPicker:Display()

            local Disabled = ParentObj.Disabled == true
            ApplyHolderVisual(Disabled)

            if Disabled then
                if ColorMenu.Active then
                    ColorMenu:Close()
                end

                if ContextMenu.Active then
                    ContextMenu:Close()
                end
            end

            ColorPicker:RunChanged()
        end

        function ColorPicker:OnChanged(Func)
            ColorPicker.Changed = Func
        end

        function ColorPicker:SetValue(HSV, Transparency)
            if typeof(HSV) == "Color3" then
                ColorPicker:SetValueRGB(HSV, Transparency)
                return
            end

            local Color = Color3.fromHSV(HSV[1], HSV[2], HSV[3])
            ColorPicker.Transparency = Info.Transparency and Transparency or 0
            ColorPicker:SetHSVFromRGB(Color)
            ColorPicker:Update()
        end

        function ColorPicker:SetValueRGB(Color, Transparency)
            ColorPicker.Transparency = Info.Transparency and Transparency or 0
            ColorPicker:SetHSVFromRGB(Color)
            ColorPicker:Update()
        end

        table.insert(ColorPicker.Connections, Holder.MouseButton1Click:Connect(function()
            if ParentObj.Disabled then
                return
            end

            ColorMenu:Toggle()
        end))

        table.insert(ColorPicker.Connections, Holder.MouseButton2Click:Connect(function()
            if ParentObj.Disabled then
                return
            end

            ContextMenu:Toggle()
        end))

        table.insert(ColorPicker.Connections, SatVipMap.InputBegan:Connect(function(Input: InputObject)
            while IsDragInput(Input) and not ColorPicker.Destroyed do
                local MinX = SatVipMap.AbsolutePosition.X
                local MaxX = MinX + SatVipMap.AbsoluteSize.X
                local LocationX = math.clamp(Mouse.X, MinX, MaxX)

                local MinY = SatVipMap.AbsolutePosition.Y
                local MaxY = MinY + SatVipMap.AbsoluteSize.Y
                local LocationY = math.clamp(Mouse.Y, MinY, MaxY)

                local OldSat = ColorPicker.Sat
                local OldVib = ColorPicker.Vib
                ColorPicker.Sat = (LocationX - MinX) / (MaxX - MinX)
                ColorPicker.Vib = 1 - ((LocationY - MinY) / (MaxY - MinY))

                if ColorPicker.Sat ~= OldSat or ColorPicker.Vib ~= OldVib then
                    ColorPicker:Update()
                end

                RunService.RenderStepped:Wait()
            end
        end))

        table.insert(ColorPicker.Connections, HueSelector.InputBegan:Connect(function(Input: InputObject)
            while IsDragInput(Input) and not ColorPicker.Destroyed do
                local Min = HueSelector.AbsolutePosition.Y
                local Max = Min + HueSelector.AbsoluteSize.Y
                local Location = math.clamp(Mouse.Y, Min, Max)

                local OldHue = ColorPicker.Hue
                ColorPicker.Hue = (Location - Min) / (Max - Min)

                if ColorPicker.Hue ~= OldHue then
                    ColorPicker:Update()
                end

                RunService.RenderStepped:Wait()
            end
        end))

        if TransparencySelector then
            table.insert(ColorPicker.Connections, TransparencySelector.InputBegan:Connect(function(Input: InputObject)
                while IsDragInput(Input) and not ColorPicker.Destroyed do
                    local Min = TransparencySelector.AbsolutePosition.Y
                    local Max = TransparencySelector.AbsolutePosition.Y + TransparencySelector.AbsoluteSize.Y
                    local Location = math.clamp(Mouse.Y, Min, Max)

                    local OldTransparency = ColorPicker.Transparency
                    ColorPicker.Transparency = (Location - Min) / (Max - Min)

                    if ColorPicker.Transparency ~= OldTransparency then
                        ColorPicker:Update()
                    end

                    RunService.RenderStepped:Wait()
                end
            end))
        end

        table.insert(ColorPicker.Connections, HueBox.FocusLost:Connect(function(Enter)
            if not Enter then
                return
            end

            local Success, Color = pcall(Color3.fromHex, HueBox.Text)
            if Success and typeof(Color) == "Color3" then
                ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib = Color:ToHSV()
            end

            ColorPicker:Update()
        end))

        table.insert(ColorPicker.Connections, RgbBox.FocusLost:Connect(function(Enter)
            if not Enter then
                return
            end

            local R, G, B = RgbBox.Text:match("(%d+),%s*(%d+),%s*(%d+)")
            if R and G and B then
                ColorPicker:SetHSVFromRGB(Color3.fromRGB(R, G, B))
            end

            ColorPicker:Update()
        end))

        for _, BoxPair in {
            { HueBox, HueBoxStroke },
            { RgbBox, RgbBoxStroke }
        } do
            local TextBoxInstance, Stroke = BoxPair[1], BoxPair[2]

            table.insert(ColorPicker.Connections, TextBoxInstance.Focused:Connect(function()
                Library.Registry[Stroke].Color = "AccentColor"
                TweenService:Create(Stroke, Library.TweenInfo, {
                    Color = Library.Scheme.AccentColor,
                }):Play()
            end))

            table.insert(ColorPicker.Connections, TextBoxInstance.FocusLost:Connect(function()
                Library.Registry[Stroke].Color = "OutlineColor"
                TweenService:Create(Stroke, Library.TweenInfo, {
                    Color = Library.Scheme.OutlineColor,
                }):Play()
            end))
        end

        ColorPicker:Update()

        if not ParentObj.Addons then
            ParentObj.Addons = {}
        end

        table.insert(ParentObj.Addons, ColorPicker)

        ColorPicker.Default = ColorPicker.Value

        function ColorPicker:Destroy()
            ColorPicker.Destroyed = true

            if ColorPicker.Connections then
                for _, Connection in ColorPicker.Connections do
                    Connection:Disconnect()
                end
            end

            if ColorMenu then
                ColorMenu:Destroy()
            end

            if ResizeGrabber then
                ResizeGrabber:Destroy()
            end

            if ContextMenu then
                ContextMenu:Destroy()
            end

            if Holder then
                Holder:Destroy()
            end

            if ParentObj and ParentObj.Addons then
                local AddonIdx = table.find(ParentObj.Addons, ColorPicker)

                if AddonIdx then
                    table.remove(ParentObj.Addons, AddonIdx)
                end
            end

            Options[Idx] = nil
        end

        Options[Idx] = ColorPicker

        return self
    end

    function Funcs:AddSettings(Info)
        if self.Destroyed then return nil end

        local ParentObj = self
        if ParentObj.Settings and not ParentObj.Settings.Destroyed then
            return ParentObj.Settings
        end

        Info = Library:Validate(Info, Templates.Settings)

        local Settings = {
            Connections = {},
            Destroyed = false,

            Elements = {},
            DependencyBoxes = {},

            Width = Info.Width,

            Type = "Settings",
            Parent = ParentObj,
        }

        local IsForButton = ParentObj.Type == "Button" or ParentObj.Type == "SubButton"
        local IsForContainer = ParentObj.Type == "Input" or ParentObj.Type == "Dropdown"
        local ParentContainer = IsForContainer and ParentObj.Container or nil

        local Gear = New("TextButton", {
            BackgroundColor3 = "MainColor",
            Size = UDim2.fromOffset(18, 18),
            Text = "",
        })

        New("UIStroke", {
            Color = "OutlineColor",
            Parent = Gear,
        })

        local GearCorner = New("UICorner", {
            TopLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            Parent = Gear,
        }); table.insert(Library.SpecificCorners, GearCorner)

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 3),
            PaddingLeft = UDim.new(0, 3),
            PaddingRight = UDim.new(0, 3),
            PaddingTop = UDim.new(0, 3),
            Parent = Gear,
        })

        local Icon = Library:CreateIcon(SettingsIcon, {
            ImageColor3 = "FontColor",
            ImageTransparency = 0.5,
            Size = UDim2.fromScale(1, 1),
            Parent = Gear,
        })

        if IsForButton then
            New("UIFlexItem", {
                FlexMode = Enum.UIFlexMode.None,
                Parent = Gear,
            })

            Gear.LayoutOrder = ParentObj.Base.LayoutOrder + 1
            Gear.Size = UDim2.new(0, 21, 1, 0)
            Gear.Parent = ParentObj.Base.Parent
        elseif IsForContainer then
            local Height = ParentContainer.Size.Y.Offset
            ParentContainer.Size = UDim2.new(1, -(Height + 6), 0, Height)

            Gear.AnchorPoint = Vector2.new(1, 1)
            Gear.Position = UDim2.fromScale(1, 1)
            Gear.Size = UDim2.fromOffset(Height, Height)
            Gear.Parent = ParentObj.Holder
        else
            Gear.Size = UDim2.fromOffset(21, 21)
            Gear.Parent = ParentObj.TextLabel
        end

        local function GetMenuSize()
            if typeof(Settings.Width) == "number" then
                return UDim2.fromOffset(Settings.Width, 0)
            end

            if not Library.WindowContainer then
                return UDim2.fromOffset(200, 0)
            end

            local Width = (Library.WindowContainer.AbsoluteSize.X / Library.DPIScale - 12) / 2 - 7
            return UDim2.fromOffset(math.floor(Width), 0)
        end

        local SettingsMenu; SettingsMenu = Library:AddContextMenu(Gear, GetMenuSize, function()
            return { 0.5, Gear.AbsoluteSize.Y + 1.5 }
        end, 1, function(Active: boolean)
            local Half = UDim.new(0, Library.CornerRadius / 2)
            local Zero = UDim.new(0, 0)

            GearCorner.TopLeftRadius = Half
            GearCorner.TopRightRadius = Half
            GearCorner.BottomRightRadius = Active and Zero or Half
            GearCorner.BottomLeftRadius = Active and Zero or Half

            local MenuCorner = SettingsMenu and SettingsMenu.Corner
            if MenuCorner then
                MenuCorner.TopLeftRadius = Zero
                MenuCorner.TopRightRadius = Half
                MenuCorner.BottomRightRadius = Half
                MenuCorner.BottomLeftRadius = Half
            end

            if ParentObj.Disabled then
                return
            end

            SetIconProperties(Icon, { ImageTransparency = Active and 0 or 0.5 })
        end, false, "no_top_left")
        Settings.Menu = SettingsMenu

        local Container = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            Parent = SettingsMenu.Menu,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 8),
            Parent = Container,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 7),
            PaddingLeft = UDim.new(0, 7),
            PaddingRight = UDim.new(0, 7),
            PaddingTop = UDim.new(0, 7),
            Parent = Container,
        })

        Settings.Holder = Container
        Settings.Container = Container
        Settings.Gear = Gear

        function Settings:Resize() end

        function Settings:SetWidth(Width: number?)
            if Width ~= nil then
                assert(typeof(Width) == "number", "Width must be a number or nil")
                assert(Width >= 0, "Width must be higher than 0")
            end

            Settings.Width = Width
            SettingsMenu:SetSize(GetMenuSize)
        end

        function Settings:Open()
            if ParentObj.Disabled then
                return
            end

            SettingsMenu:Open()
        end

        function Settings:Close()
            if not SettingsMenu.Active then
                return
            end

            CloseMenus(SettingsMenu)

            SettingsMenu:Close()
        end

        function Settings:Toggle()
            if SettingsMenu.Active then
                Settings:Close()
            else
                Settings:Open()
            end
        end

        function Settings:Update()
            local Disabled = ParentObj.Disabled == true

            Gear.Active = not Disabled
            Gear.BackgroundColor3 = Disabled and Library.Scheme.BackgroundColor or Library.Scheme.MainColor
            Library.Registry[Gear].BackgroundColor3 = Disabled and "BackgroundColor" or "MainColor"
            SetIconProperties(Icon, { ImageTransparency = Disabled and 0.8 or (SettingsMenu.Active and 0 or 0.5) })

            if Disabled then
                Settings:Close()
            end
        end

        table.insert(Settings.Connections, Gear.MouseButton1Click:Connect(function()
            Settings:Toggle()
        end))

        table.insert(Settings.Connections, Gear.MouseEnter:Connect(function()
            if ParentObj.Disabled then
                return
            end

            TweenIcon(Icon, { ImageTransparency = 0 })
        end))

        table.insert(Settings.Connections, Gear.MouseLeave:Connect(function()
            if ParentObj.Disabled then
                return
            end

            TweenIcon(Icon, { ImageTransparency = SettingsMenu.Active and 0 or 0.5 })
        end))

        setmetatable(Settings, BaseGroupbox)

        function Settings:Destroy()
            Settings.Destroyed = true

            for _, Connection in Settings.Connections do
                Connection:Disconnect()
            end

            for Index = #Settings.Elements, 1, -1 do
                local Element = Settings.Elements[Index]
                if Element and Element.Destroy then
                    Element:Destroy()
                end
            end

            for Index = #Settings.DependencyBoxes, 1, -1 do
                local SubDepbox = Settings.DependencyBoxes[Index]
                if SubDepbox and SubDepbox.Destroy then
                    SubDepbox:Destroy()
                end
            end

            SettingsMenu:Destroy()

            if ParentContainer and ParentContainer.Parent then
                ParentContainer.Size = UDim2.new(1, 0, 0, ParentContainer.Size.Y.Offset)
            end

            if Gear then
                Gear:Destroy()
            end

            if ParentObj.Addons then
                local AddonIdx = table.find(ParentObj.Addons, Settings)
                if AddonIdx then
                    table.remove(ParentObj.Addons, AddonIdx)
                end
            end

            if ParentObj.Settings == Settings then
                ParentObj.Settings = nil
            end
        end

        if not ParentObj.Addons then
            ParentObj.Addons = {}
        end

        table.insert(ParentObj.Addons, Settings)
        ParentObj.Settings = Settings

        Settings:Update()

        return Settings
    end

    BaseAddons.__index = Funcs
    BaseAddons.__namecall = function(_, Key, ...)
        return Funcs[Key](...)
    end
end

do
    local Funcs = {}

    function Funcs:AddDivider(...)
        if self.Destroyed then return nil end

        local Params = select(1, ...)
        local Text
        local MarginTop = 0
        local MarginBottom = 0

        if typeof(Params) == "table" then
            Text = Params.Text
            MarginTop = Params.MarginTop or Params.Margin or 0
            MarginBottom = Params.MarginBottom or Params.Margin or 0
        elseif typeof(Params) == "string" then
            Text = Params
        end

        local Groupbox = self
        local Container = Groupbox.Container

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 6 + MarginTop + MarginBottom),
            Parent = Container,
        })

        local InnerHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 1, 0),
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingTop = UDim.new(0, MarginTop),
            PaddingBottom = UDim.new(0, MarginBottom),
            Parent = Holder,
        })

        if Text then
            local TextLabel = New("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Text = Text,
                TextSize = 14,
                TextTransparency = 0.5,
                TextXAlignment = Enum.TextXAlignment.Center,
                Parent = InnerHolder,
            })

            local X, _ = Library:GetTextBounds(Text, TextLabel.FontFace, TextLabel.TextSize, TextLabel.AbsoluteSize.X / Library.DPIScale)
            local SizeX = X // 2 + 10

            New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = "MainColor",
                BorderColor3 = "OutlineColor",
                BorderSizePixel = 1,
                Position = UDim2.fromScale(0, 0.5),
                Size = UDim2.new(0.5, -SizeX, 0, 2),
                Parent = InnerHolder,
            })
            New("Frame", {
                AnchorPoint = Vector2.new(1, 0.5),
                BackgroundColor3 = "MainColor",
                BorderColor3 = "OutlineColor",
                BorderSizePixel = 1,
                Position = UDim2.fromScale(1, 0.5),
                Size = UDim2.new(0.5, -SizeX, 0, 2),
                Parent = InnerHolder,
            })
        else
            New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = "MainColor",
                BorderColor3 = "OutlineColor",
                BorderSizePixel = 1,
                Position = UDim2.fromScale(0, 0.5),
                Size = UDim2.new(1, 0, 0, 2),
                Parent = InnerHolder,
            })
        end

        QueueResize(Groupbox)

        local Divider = {
            Connections = {},
            Destroyed = false,

            Holder = Holder,
            Text = Text,
            MarginTop = MarginTop,
            MarginBottom = MarginBottom,
            Type = "Divider",

            Parent = Groupbox,
        }

        function Divider:SetVisible(Value)
            Holder.Visible = Value == true
            QueueResize(Groupbox)
        end

        function Divider:Destroy()
            Divider.Destroyed = true

            if Divider.Connections then
                for _, Connection in Divider.Connections do
                    Connection:Disconnect()
                end
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Divider)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)
        end

        table.insert(Groupbox.Elements, Divider)
        return Divider
    end

    function Funcs:AddLabel(...)
        if self.Destroyed then return nil end

        local Data = {}
        local Addons = {}

        local First = select(1, ...)
        local Second = select(2, ...)

        if typeof(First) == "table" or typeof(Second) == "table" then
            local Params = typeof(First) == "table" and First or Second

            Data.Text = Params.Text or ""
            Data.DoesWrap = Params.DoesWrap or false
            Data.Size = Params.Size or 14
            Data.Visible = if typeof(Params.Visible) == "boolean" then Params.Visible else true
            Data.Idx = typeof(Second) == "table" and First or nil
        else
            Data.Text = First or ""
            Data.DoesWrap = Second or false
            Data.Size = 14
            Data.Visible = true
            Data.Idx = select(3, ...) or nil
        end

        local Groupbox = self
        local Container = Groupbox.Container

        local Label = {
            Connections = {},
            Destroyed = false,

            Text = Data.Text,
            DoesWrap = Data.DoesWrap,

            Addons = Addons,

            Visible = Data.Visible,
            Type = "Label",

            Parent = Groupbox,
        }

        local TextLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 18),
            Text = Label.Text,
            TextSize = Data.Size,
            TextWrapped = Label.DoesWrap,
            TextXAlignment = Groupbox.IsKeyTab and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left,
            Visible = Label.Visible,
            Parent = Container,
        })

        function Label:Display()
            if not Label.DoesWrap then
                return
            end

            local Width = TextLabel.AbsoluteSize.X / Library.DPIScale
            if Width <= 0 then return end

            local _, Y = Library:GetTextBounds(Label.Text, TextLabel.FontFace, TextLabel.TextSize, Width)
            TextLabel.Size = UDim2.new(1, 0, 0, Y + 4)
        end

        function Label:SetVisible(Visible: boolean)
            Label.Visible = Visible

            TextLabel.Visible = Label.Visible
            QueueResize(Groupbox)
        end

        function Label:SetText(Text: string)
            Label.Text = Text
            TextLabel.Text = Text

            Label:Display()
            QueueResize(Groupbox)
        end

        if Label.DoesWrap then
            Label:Display()

            local Last = TextLabel.AbsoluteSize
            table.insert(Label.Connections, TextLabel:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
                if TextLabel.AbsoluteSize == Last then
                    return
                end

                Label:Display()
                Last = TextLabel.AbsoluteSize

                QueueResize(Groupbox)
            end))
        else
            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Right,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Padding = UDim.new(0, 6),
                Parent = TextLabel,
            })
        end

        QueueResize(Groupbox)

        Label.TextLabel = TextLabel
        Label.Container = Container
        if not Data.DoesWrap then
            setmetatable(Label, BaseAddons)
        end

        Label.Holder = TextLabel
        table.insert(Groupbox.Elements, Label)

        if Data.Idx then
            Labels[Data.Idx] = Label
        else
            table.insert(Labels, Label)
        end

        function Label:Destroy()
            Label.Destroyed = true

            if Label.Connections then
                for _, Connection in Label.Connections do
                    Connection:Disconnect()
                end
            end

            if Label.Addons then
                for Index = #Label.Addons, 1, -1 do
                    local Addon = table.remove(Label.Addons, Index)
                    if Addon and Addon.Destroy then
                        Addon:Destroy()
                    end
                end
            end

            if TextLabel then
                TextLabel:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Label)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)

            if Data.Idx then
                Labels[Data.Idx] = nil
            else
                local LblIdx = table.find(Labels, Label)

                if LblIdx then
                    table.remove(Labels, LblIdx)
                end
            end
        end

        return Label
    end

    function Funcs:AddButton(...)
        if self.Destroyed then return nil end

        local function GetInfo(...)
            local Info = {}

            local First = select(1, ...)
            local Second = select(2, ...)

            if typeof(First) == "table" or typeof(Second) == "table" then
                local Params = typeof(First) == "table" and First or Second

                Info.Text = Params.Text or ""
                Info.Func = Params.Func or Params.Callback or function() end
                Info.DoubleClick = Params.DoubleClick
                Info.Icon = Params.Icon or Params.IconName

                Info.Tooltip = Params.Tooltip
                Info.DisabledTooltip = Params.DisabledTooltip

                Info.Risky = Params.Risky or false
                Info.Disabled = Params.Disabled or false
                Info.Visible = if typeof(Params.Visible) == "boolean" then Params.Visible else true
                Info.Idx = typeof(Second) == "table" and First or nil
            else
                Info.Text = First or ""
                Info.Func = Second or function() end
                Info.DoubleClick = false
                Info.Icon = nil

                Info.Tooltip = nil
                Info.DisabledTooltip = nil

                Info.Risky = false
                Info.Disabled = false
                Info.Visible = true
                Info.Idx = select(3, ...) or nil
            end

            return Info
        end
        local Info = GetInfo(...)

        local Groupbox = self
        local Container = Groupbox.Container

        local Button = {
            Connections = {},
            Destroyed = false,

            Text = Info.Text,
            Func = Info.Func,
            DoubleClick = Info.DoubleClick,
            Icon = Info.Icon,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Risky = Info.Risky,
            Disabled = Info.Disabled,
            Visible = Info.Visible,
            Locked = false,

            Base = nil,
            Stroke = nil,
            Content = nil,
            Label = nil,
            IconImage = nil,

            Addons = {},

            Tween = nil,
            Type = "Button",

            Parent = Groupbox,
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 21),
            Parent = Container,
        })

        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalFlex = Enum.UIFlexAlignment.Fill,
            Padding = UDim.new(0, 6),
            Parent = Holder,
        })

        local function ApplyButtonIcon(Button, IconName)
            local Content = Button.Content
            if not Content then
                return
            end

            local ParsedIcon = Library:GetCustomIcon(IconName)
            if ParsedIcon then
                Button.IconImage = if Button.IconImage then Library:ApplyIcon(Button.IconImage, ParsedIcon) else Library:CreateIcon(ParsedIcon, {
                    LayoutOrder = 0,
                    Size = UDim2.fromOffset(14, 14),
                    Parent = Content,
                })

                Button.IconImage.Visible = true
                SetIconProperties(Button.IconImage, {
                    ImageColor3 = if Button.Risky then "RedColor" elseif ParsedIcon.Custom then "WhiteColor" else "FontColor",
                    ImageTransparency = Button.Disabled and 0.8 or 0.4,
                })
            elseif Button.IconImage then
                Button.IconImage.Visible = false
            end
        end

        local function CreateButton(Button)
            local Base = New("TextButton", {
                Active = not Button.Disabled,
                BackgroundColor3 = Button.Disabled and "BackgroundColor" or "MainColor",
                LayoutOrder = Button.Type == "SubButton" and 2 or 0,
                Size = UDim2.fromScale(1, 1),
                Text = "",
                Visible = Button.Visible,
                Parent = Holder,
            })

            local Stroke = New("UIStroke", {
                Color = "OutlineColor",
                Transparency = Button.Disabled and 0.5 or 0,
                Parent = Base,
            })

            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Base,
                })
            )

            local Content = New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(0, 16),
                Parent = Base,
            })
            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Padding = UDim.new(0, 6),
                Parent = Content,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 8),
                PaddingRight = UDim.new(0, 8),
                Parent = Content,
            })

            Button.Content = Content
            Button.Label = New("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                LayoutOrder = 1,
                Size = UDim2.fromOffset(0, 16),
                Text = Button.Text,
                TextSize = 14,
                TextTransparency = Button.Disabled and 0.8 or 0.4,
                Visible = Button.Text ~= "",
                Parent = Content,
            })

            if Button.Risky then
                Button.Label.TextColor3 = Library.Scheme.RedColor
                Library.Registry[Button.Label].TextColor3 = "RedColor"
            end

            ApplyButtonIcon(Button, Button.Icon)

            return Base, Stroke
        end

        local function InitEvents(Button)
            table.insert(Button.Connections, Button.Base.MouseEnter:Connect(function()
                if Button.Disabled then
                    return
                end

                Button.Tween = TweenService:Create(Button.Label, Library.TweenInfo, {
                    TextTransparency = 0,
                })
                Button.Tween:Play()

                if Button.IconImage and Button.IconImage.Visible then
                    TweenIcon(Button.IconImage, { ImageTransparency = 0 })
                end
            end))
            table.insert(Button.Connections, Button.Base.MouseLeave:Connect(function()
                if Button.Disabled then
                    return
                end

                Button.Tween = TweenService:Create(Button.Label, Library.TweenInfo, {
                    TextTransparency = 0.4,
                })
                Button.Tween:Play()

                if Button.IconImage and Button.IconImage.Visible then
                    TweenIcon(Button.IconImage, { ImageTransparency = 0.4 })
                end
            end))

            table.insert(Button.Connections, Button.Base.MouseButton1Click:Connect(function()
                if Button.Disabled or Button.Locked then
                    return
                end

                if Button.DoubleClick then
                    Button.Locked = true

                    local IconWasVisible = false
                    if Button.IconImage then
                        IconWasVisible = Button.IconImage.Visible
                        Button.IconImage.Visible = false
                    end

                    Button.Label.Text = "Are you sure?"
                    Button.Label.Visible = true
                    Button.Label.TextColor3 = Library.Scheme.AccentColor
                    Library.Registry[Button.Label].TextColor3 = "AccentColor"

                    local Clicked = WaitForEvent(Button.Base.MouseButton1Click, 0.5)

                    Button.Label.Text = Button.Text
                    Button.Label.Visible = Button.Text ~= ""
                    Button.Label.TextColor3 = Button.Risky and Library.Scheme.RedColor or Library.Scheme.FontColor
                    Library.Registry[Button.Label].TextColor3 = Button.Risky and "RedColor" or "FontColor"

                    if Button.IconImage then
                        Button.IconImage.Visible = IconWasVisible
                    end

                    if Clicked then
                        Library:SafeCallback(Button.Func)
                    end

                    RunService.RenderStepped:Wait()
                    Button.Locked = false
                    return
                end

                Library:SafeCallback(Button.Func)
            end))
        end

        Button.Base, Button.Stroke = CreateButton(Button)
        InitEvents(Button)

        function Button:AddButton(...)
            local Info = GetInfo(...)

            local SubButton = {
                Connections = {},
                Destroyed = false,

                Text = Info.Text,
                Func = Info.Func,
                DoubleClick = Info.DoubleClick,
                Icon = Info.Icon,

                Tooltip = Info.Tooltip,
                DisabledTooltip = Info.DisabledTooltip,
                TooltipTable = nil,

                Risky = Info.Risky,
                Disabled = Info.Disabled,
                Visible = Info.Visible,
                Locked = false,

                Base = nil,
                Stroke = nil,
                Content = nil,
                Label = nil,
                IconImage = nil,

                Addons = {},

                Tween = nil,
                Type = "SubButton",
            }

            Button.SubButton = SubButton
            SubButton.Base, SubButton.Stroke = CreateButton(SubButton)
            InitEvents(SubButton)

            function SubButton:UpdateColors()
                if Library.Unloaded then
                    return
                end

                StopTween(SubButton.Tween)

                SubButton.Base.BackgroundColor3 = SubButton.Disabled and Library.Scheme.BackgroundColor or Library.Scheme.MainColor
                SubButton.Label.TextTransparency = SubButton.Disabled and 0.8 or 0.4
                SubButton.Stroke.Transparency = SubButton.Disabled and 0.5 or 0

                if SubButton.IconImage and SubButton.IconImage.Visible then
                    SetIconProperties(SubButton.IconImage, { ImageTransparency = SubButton.Disabled and 0.8 or 0.4 })
                end

                Library.Registry[SubButton.Base].BackgroundColor3 = SubButton.Disabled and "BackgroundColor"
                    or "MainColor"
            end

            function SubButton:SetDisabled(Disabled: boolean)
                SubButton.Disabled = Disabled

                if SubButton.TooltipTable then
                    SubButton.TooltipTable.Disabled = SubButton.Disabled
                end

                SubButton.Base.Active = not SubButton.Disabled
                SubButton:UpdateColors()
                Library:UpdateAddons(SubButton)
            end

            function SubButton:SetVisible(Visible: boolean)
                SubButton.Visible = Visible

                SubButton.Base.Visible = SubButton.Visible
                QueueResize(Groupbox)
            end

            function SubButton:SetText(Text: string)
                SubButton.Text = Text
                SubButton.Label.Text = Text
                SubButton.Label.Visible = Text ~= ""
            end

            function SubButton:SetIcon(Icon: string?)
                SubButton.Icon = Icon
                ApplyButtonIcon(SubButton, Icon)
            end

            if typeof(SubButton.Tooltip) == "string" or typeof(SubButton.DisabledTooltip) == "string" then
                SubButton.TooltipTable =
                    Library:AddTooltip(SubButton.Tooltip, SubButton.DisabledTooltip, SubButton.Base)
                SubButton.TooltipTable.Disabled = SubButton.Disabled
            end

            SubButton:UpdateColors()

            if Info.Idx then
                Buttons[Info.Idx] = SubButton
            else
                table.insert(Buttons, SubButton)
            end

            SubButton.AddKeyPicker = BaseAddons.__index.AddKeyPicker
            SubButton.AddSettings = BaseAddons.__index.AddSettings

            function SubButton:Destroy()
                SubButton.Destroyed = true

                if SubButton.Connections then
                    for _, Connection in SubButton.Connections do
                        Connection:Disconnect()
                    end
                end

                if SubButton.Addons then
                    for Index = #SubButton.Addons, 1, -1 do
                        local Addon = table.remove(SubButton.Addons, Index)
                        if Addon and Addon.Destroy then
                            Addon:Destroy()
                        end
                    end
                end

                if SubButton.TooltipTable then
                    SubButton.TooltipTable:Destroy()
                end

                if SubButton.Tween then
                    SubButton.Tween:Destroy()
                end

                if SubButton.Base then
                    SubButton.Base:Destroy()
                end

                if Info.Idx then
                    Buttons[Info.Idx] = nil
                else
                    local BIdx = table.find(Buttons, SubButton)

                    if BIdx then
                        table.remove(Buttons, BIdx)
                    end
                end
            end

            return SubButton
        end

        function Button:UpdateColors()
            if Library.Unloaded then
                return
            end

            StopTween(Button.Tween)

            Button.Base.BackgroundColor3 = Button.Disabled and Library.Scheme.BackgroundColor or Library.Scheme.MainColor
            Button.Label.TextTransparency = Button.Disabled and 0.8 or 0.4
            Button.Stroke.Transparency = Button.Disabled and 0.5 or 0

            if Button.IconImage and Button.IconImage.Visible then
                SetIconProperties(Button.IconImage, { ImageTransparency = Button.Disabled and 0.8 or 0.4 })
            end

            Library.Registry[Button.Base].BackgroundColor3 = Button.Disabled and "BackgroundColor" or "MainColor"
        end

        function Button:SetDisabled(Disabled: boolean)
            Button.Disabled = Disabled

            if Button.TooltipTable then
                Button.TooltipTable.Disabled = Button.Disabled
            end

            Button.Base.Active = not Button.Disabled
            Button:UpdateColors()
            Library:UpdateAddons(Button)
        end

        function Button:SetVisible(Visible: boolean)
            Button.Visible = Visible

            Holder.Visible = Button.Visible
            QueueResize(Groupbox)
        end

        function Button:SetText(Text: string)
            Button.Text = Text
            Button.Label.Text = Text
            Button.Label.Visible = Text ~= ""
        end

        function Button:SetIcon(Icon: string?)
            Button.Icon = Icon
            ApplyButtonIcon(Button, Icon)
        end

        if typeof(Button.Tooltip) == "string" or typeof(Button.DisabledTooltip) == "string" then
            Button.TooltipTable = Library:AddTooltip(Button.Tooltip, Button.DisabledTooltip, Button.Base)
            Button.TooltipTable.Disabled = Button.Disabled
        end

        Button:UpdateColors()
        QueueResize(Groupbox)

        Button.Holder = Holder
        table.insert(Groupbox.Elements, Button)

        if Info.Idx then
            Buttons[Info.Idx] = Button
        else
            table.insert(Buttons, Button)
        end

        Button.AddKeyPicker = BaseAddons.__index.AddKeyPicker
        Button.AddSettings = BaseAddons.__index.AddSettings

        function Button:Destroy()
            Button.Destroyed = true

            if Button.Connections then
                for _, Connection in Button.Connections do
                    Connection:Disconnect()
                end
            end

            if Button.Addons then
                for Index = #Button.Addons, 1, -1 do
                    local Addon = table.remove(Button.Addons, Index)
                    if Addon and Addon.Destroy then
                        Addon:Destroy()
                    end
                end
            end

            if Button.TooltipTable then
                Button.TooltipTable:Destroy()
            end

            if Button.Tween then
                Button.Tween:Destroy()
            end

            if Button.SubButton then
                Button.SubButton:Destroy()
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Button)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)

            if Info.Idx then
                Buttons[Info.Idx] = nil
            else
                local BIdx = table.find(Buttons, Button)

                if BIdx then
                    table.remove(Buttons, BIdx)
                end
            end
        end

        return Button
    end

    function Funcs:AddCheckbox(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.Toggle)

        local Groupbox = self
        local Container = Groupbox.Container

        local Toggle = {
            Connections = {},
            Destroyed = false,

            Text = Info.Text,
            Value = Info.Default,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Risky = Info.Risky,
            Disabled = Info.Disabled,
            Visible = Info.Visible,

            Addons = {},
            AnyKeyPickerPicking = false,

            Variant = "Checkbox",
            Type = "Toggle",

            Parent = Groupbox,
        }

        local Button = New("TextButton", {
            Active = not Toggle.Disabled,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 18),
            Text = "",
            Visible = Toggle.Visible,
            Parent = Container,
        })

        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(26, 0),
            Size = UDim2.new(1, -26, 1, 0),
            Text = Toggle.Text,
            TextSize = 14,
            TextTransparency = 0.4,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Button,
        })

        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 6),
            Parent = Label,
        })

        local Checkbox = New("Frame", {
            BackgroundColor3 = "MainColor",
            Size = UDim2.fromScale(1, 1),
            SizeConstraint = Enum.SizeConstraint.RelativeYY,
            Parent = Button,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Checkbox,
            })
        )

        local CheckboxStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = Checkbox,
        })

        local CheckImage = Library:CreateIcon(CheckIcon, {
            ImageColor3 = "FontColor",
            ImageTransparency = 1,
            Position = UDim2.fromOffset(2, 2),
            Size = UDim2.new(1, -4, 1, -4),
            Parent = Checkbox,
        })

        function Toggle:UpdateColors()
            Toggle:Display()
        end

        function Toggle:Display()
            if Library.Unloaded then
                return
            end

            CheckboxStroke.Transparency = Toggle.Disabled and 0.5 or 0

            if Toggle.Disabled then
                Label.TextTransparency = 0.8
                SetIconProperties(CheckImage, { ImageTransparency = Toggle.Value and 0.8 or 1 })

                Checkbox.BackgroundColor3 = Library.Scheme.BackgroundColor
                Library.Registry[Checkbox].BackgroundColor3 = "BackgroundColor"

                return
            end

            TweenService:Create(Label, Library.TweenInfo, {
                TextTransparency = Toggle.Value and 0 or 0.4,
            }):Play()
            TweenIcon(CheckImage, { ImageTransparency = Toggle.Value and 0 or 1 })

            Checkbox.BackgroundColor3 = Library.Scheme.MainColor
            Library.Registry[Checkbox].BackgroundColor3 = "MainColor"
        end

        function Toggle:OnChanged(Func)
            Toggle.Changed = Func
        end

        function Toggle:RunChanged()
            if Toggle.Disabled then
                return
            end

            Library:SafeCallback(Toggle.Callback, Toggle.Value)
            Library:SafeCallback(Toggle.Changed, Toggle.Value)
        end

        function Toggle:SetValue(Value)
            Toggle.Value = Value
            Toggle:Display()

            for _, Addon in Toggle.Addons do
                if Addon.Type == "KeyPicker" and Addon.SyncToggleState then
                    Addon.Toggled = Toggle.Value
                    Addon:Update()
                end
            end

            if not Toggle.Disabled then
                Library:UpdateDependencyBoxes()
            end

            if not Toggle.AnyKeyPickerPicking then
                Toggle:RunChanged()
            end
        end

        function Toggle:SetDisabled(Disabled: boolean)
            Toggle.Disabled = Disabled

            if Toggle.TooltipTable then
                Toggle.TooltipTable.Disabled = Toggle.Disabled
            end

            Library:UpdateAddons(Toggle)

            Button.Active = not Toggle.Disabled
            Toggle:Display()

            Library:UpdateDependencyBoxes()
        end

        function Toggle:SetVisible(Visible: boolean)
            Toggle.Visible = Visible

            Button.Visible = Toggle.Visible
            QueueResize(Groupbox)
        end

        function Toggle:SetText(Text: string)
            Toggle.Text = Text
            Label.Text = Text
        end

        table.insert(Toggle.Connections, Button.MouseButton1Click:Connect(function()
            if Toggle.Disabled then
                return
            end

            Toggle:SetValue(not Toggle.Value)
        end))

        if typeof(Toggle.Tooltip) == "string" or typeof(Toggle.DisabledTooltip) == "string" then
            Toggle.TooltipTable = Library:AddTooltip(Toggle.Tooltip, Toggle.DisabledTooltip, Button)
            Toggle.TooltipTable.Disabled = Toggle.Disabled
        end

        if Toggle.Risky then
            Label.TextColor3 = Library.Scheme.RedColor
            Library.Registry[Label].TextColor3 = "RedColor"
        end

        Toggle:Display()
        QueueResize(Groupbox)

        Toggle.TextLabel = Label
        Toggle.Container = Container
        setmetatable(Toggle, BaseAddons)

        Toggle.Holder = Button
        table.insert(Groupbox.Elements, Toggle)

        Toggle.Default = Toggle.Value

        Toggles[Idx] = Toggle

        function Toggle:Destroy()
            Toggle.Destroyed = true

            if Toggle.Connections then
                for _, Connection in Toggle.Connections do
                    Connection:Disconnect()
                end
            end

            if Toggle.TooltipTable then
                Toggle.TooltipTable:Destroy()
            end

            if Button then
                Button:Destroy()
            end

            if Toggle.Addons then
                for Index = #Toggle.Addons, 1, -1 do
                    local Addon = table.remove(Toggle.Addons, Index)
                    if Addon and Addon.Destroy then
                        Addon:Destroy()
                    end
                end
            end

            local ElemIdx = table.find(Groupbox.Elements, Toggle)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)
            Toggles[Idx] = nil
        end

        return Toggle
    end

    function Funcs:AddToggle(Idx, Info)
        if self.Destroyed then return nil end

        if Library.ForceCheckbox then
            return Funcs.AddCheckbox(self, Idx, Info)
        end

        Info = Library:Validate(Info, Templates.Toggle)

        local Groupbox = self
        local Container = Groupbox.Container

        local Toggle = {
            Connections = {},
            Destroyed = false,

            Text = Info.Text,
            Value = Info.Default,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Risky = Info.Risky,
            Disabled = Info.Disabled,
            Visible = Info.Visible,

            Addons = {},
            AnyKeyPickerPicking = false,

            Variant = "Switch",
            Type = "Toggle",

            Parent = Groupbox,
        }

        local Button = New("TextButton", {
            Active = not Toggle.Disabled,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 18),
            Text = "",
            Visible = Toggle.Visible,
            Parent = Container,
        })

        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, -38, 1, 0),
            Text = Toggle.Text,
            TextSize = 14,
            TextTransparency = 0.4,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Button,
        })

        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 6),
            Parent = Label,
        })

        local Switch = New("Frame", {
            AnchorPoint = Vector2.new(1, 0),
            BackgroundColor3 = "MainColor",
            Position = UDim2.fromScale(1, 0),
            Size = UDim2.fromOffset(32, 18),
            Parent = Button,
        })
        New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = Switch,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 2),
            PaddingLeft = UDim.new(0, 2),
            PaddingRight = UDim.new(0, 2),
            PaddingTop = UDim.new(0, 2),
            Parent = Switch,
        })
        local SwitchStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = Switch,
        })

        local Ball = New("Frame", {
            BackgroundColor3 = "FontColor",
            Size = UDim2.fromScale(1, 1),
            SizeConstraint = Enum.SizeConstraint.RelativeYY,
            Parent = Switch,
        })
        New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = Ball,
        })

        function Toggle:UpdateColors()
            Toggle:Display()
        end

        function Toggle:Display()
            if Library.Unloaded then
                return
            end

            local Offset = Toggle.Value and 1 or 0

            Switch.BackgroundTransparency = Toggle.Disabled and 0.75 or 0
            SwitchStroke.Transparency = Toggle.Disabled and 0.75 or 0

            Switch.BackgroundColor3 = Toggle.Value and Library.Scheme.AccentColor or Library.Scheme.MainColor
            SwitchStroke.Color = Toggle.Value and Library.Scheme.AccentColor or Library.Scheme.OutlineColor

            Library.Registry[Switch].BackgroundColor3 = Toggle.Value and "AccentColor" or "MainColor"
            Library.Registry[SwitchStroke].Color = Toggle.Value and "AccentColor" or "OutlineColor"

            if Toggle.Disabled then
                Label.TextTransparency = 0.8
                Ball.AnchorPoint = Vector2.new(Offset, 0)
                Ball.Position = UDim2.fromScale(Offset, 0)

                Ball.BackgroundColor3 = Library:GetDarkerColor(Library.Scheme.FontColor)
                Library.Registry[Ball].BackgroundColor3 = function()
                    return Library:GetDarkerColor(Library.Scheme.FontColor)
                end

                return
            end

            TweenService:Create(Label, Library.TweenInfo, {
                TextTransparency = Toggle.Value and 0 or 0.4,
            }):Play()
            TweenService:Create(Ball, Library.TweenInfo, {
                AnchorPoint = Vector2.new(Offset, 0),
                Position = UDim2.fromScale(Offset, 0),
            }):Play()

            Ball.BackgroundColor3 = Library.Scheme.FontColor
            Library.Registry[Ball].BackgroundColor3 = "FontColor"
        end

        function Toggle:OnChanged(Func)
            Toggle.Changed = Func
        end

        function Toggle:RunChanged()
            if Toggle.Disabled then
                return
            end

            Library:SafeCallback(Toggle.Callback, Toggle.Value)
            Library:SafeCallback(Toggle.Changed, Toggle.Value)
        end

        function Toggle:SetValue(Value)
            Toggle.Value = Value
            Toggle:Display()

            for _, Addon in Toggle.Addons do
                if Addon.Type == "KeyPicker" and Addon.SyncToggleState then
                    Addon.Toggled = Toggle.Value
                    Addon:Update()
                end
            end

            if not Toggle.Disabled then
                Library:UpdateDependencyBoxes()
            end

            if not Toggle.AnyKeyPickerPicking then
                Toggle:RunChanged()
            end
        end

        function Toggle:SetDisabled(Disabled: boolean)
            Toggle.Disabled = Disabled

            if Toggle.TooltipTable then
                Toggle.TooltipTable.Disabled = Toggle.Disabled
            end

            Library:UpdateAddons(Toggle)

            Button.Active = not Toggle.Disabled
            Toggle:Display()

            Library:UpdateDependencyBoxes()
        end

        function Toggle:SetVisible(Visible: boolean)
            Toggle.Visible = Visible

            Button.Visible = Toggle.Visible
            QueueResize(Groupbox)
        end

        function Toggle:SetText(Text: string)
            Toggle.Text = Text
            Label.Text = Text
        end

        table.insert(Toggle.Connections, Button.MouseButton1Click:Connect(function()
            if Toggle.Disabled then
                return
            end

            Toggle:SetValue(not Toggle.Value)
        end))

        if typeof(Toggle.Tooltip) == "string" or typeof(Toggle.DisabledTooltip) == "string" then
            Toggle.TooltipTable = Library:AddTooltip(Toggle.Tooltip, Toggle.DisabledTooltip, Button)
            Toggle.TooltipTable.Disabled = Toggle.Disabled
        end

        if Toggle.Risky then
            Label.TextColor3 = Library.Scheme.RedColor
            Library.Registry[Label].TextColor3 = "RedColor"
        end

        Toggle:Display()
        QueueResize(Groupbox)

        Toggle.TextLabel = Label
        Toggle.Container = Container
        setmetatable(Toggle, BaseAddons)

        Toggle.Holder = Button
        table.insert(Groupbox.Elements, Toggle)

        Toggle.Default = Toggle.Value

        Toggles[Idx] = Toggle

        function Toggle:Destroy()
            Toggle.Destroyed = true

            if Toggle.Connections then
                for _, Connection in Toggle.Connections do
                    Connection:Disconnect()
                end
            end

            if Toggle.TooltipTable then
                Toggle.TooltipTable:Destroy()
            end

            if Button then
                Button:Destroy()
            end

            if Toggle.Addons then
                for Index = #Toggle.Addons, 1, -1 do
                    local Addon = table.remove(Toggle.Addons, Index)
                    if Addon and Addon.Destroy then
                        Addon:Destroy()
                    end
                end
            end

            local ElemIdx = table.find(Groupbox.Elements, Toggle)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)
            Toggles[Idx] = nil
        end

        return Toggle
    end

    function Funcs:AddInput(Idx, Info)
        if self.Destroyed then return nil end

        if typeof(Info) == "table" and (typeof(Info.VerifyValue) == "function" and Info.Finished ~= true) then
            Info.Finished = true
        end

        Info = Library:Validate(Info, Templates.Input)

        local Groupbox = self
        local Container = Groupbox.Container

        local Input = {
            Connections = {},
            Destroyed = false,

            Text = Info.Text,
            Value = Info.Default,

            Finished = Info.Finished,
            Numeric = Info.Numeric,
            ClearTextOnFocus = Info.ClearTextOnFocus,
            ClearTextOnBlur = Info.ClearTextOnBlur,
            Placeholder = Info.Placeholder,
            AllowEmpty = Info.AllowEmpty,
            EmptyReset = Info.EmptyReset,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,
            VerifyValue = Info.VerifyValue,

            Disabled = Info.Disabled,
            Visible = Info.Visible,

            Addons = {},

            Holder = nil,
            Label = nil,
            Container = nil,

            Type = "Input",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 39),
            Visible = Input.Visible,
            Parent = Container,
        })

        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 14),
            Text = Input.Text,
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Holder,
        })

        local Box = New("TextBox", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            ClearTextOnFocus = not Input.Disabled and Input.ClearTextOnFocus,
            PlaceholderText = Input.Placeholder,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 21),
            Text = Input.Value,
            TextEditable = not Input.Disabled,
            TextScaled = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 3),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 4),
            Parent = Box,
        })

        local BoxStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = Box,
        })

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Box,
            })
        )

        function Input:UpdateColors()
            if Library.Unloaded then
                return
            end

            Label.TextTransparency = Input.Disabled and 0.8 or 0
            Box.TextTransparency = Input.Disabled and 0.8 or 0
            BoxStroke.Transparency = Input.Disabled and 0.5 or 0

            Box.BackgroundColor3 = Input.Disabled and Library.Scheme.BackgroundColor or Library.Scheme.MainColor
            Library.Registry[Box].BackgroundColor3 = Input.Disabled and "BackgroundColor" or "MainColor"
        end

        function Input:OnChanged(Func)
            Input.Changed = Func
        end

        function Input:RunChanged()
            if Input.Disabled then
                return
            end

            Library:SafeCallback(Input.Callback, Input.Value)
            Library:SafeCallback(Input.Changed, Input.Value)
        end

        function Input:SetValue(Text)
            if not Input.AllowEmpty and Trim(Text) == "" then
                Text = Input.EmptyReset
            end

            if Info.MaxLength and #Text > Info.MaxLength then
                Text = Text:sub(1, Info.MaxLength)
            end

            if Input.Numeric then
                if #tostring(Text) > 0 and not tonumber(Text) then
                    Text = Input.Value
                end
            end

            if typeof(Info.VerifyValue) == "function" and (Text ~= Input.EmptyReset and Info.VerifyValue(Text) ~= true) then
                Text = Input.EmptyReset
            end

            Input.Value = Text
            Box.Text = Text

            Input:RunChanged()
        end

        function Input:SetDisabled(Disabled: boolean)
            Input.Disabled = Disabled

            if Input.TooltipTable then
                Input.TooltipTable.Disabled = Input.Disabled
            end

            Box.ClearTextOnFocus = not Input.Disabled and Input.ClearTextOnFocus
            Box.TextEditable = not Input.Disabled
            Input:UpdateColors()

            Library:UpdateAddons(Input)
        end

        function Input:SetVisible(Visible: boolean)
            Input.Visible = Visible

            Holder.Visible = Input.Visible
            QueueResize(Groupbox)
        end

        function Input:SetText(Text: string)
            Input.Text = Text
            Label.Text = Text
        end

        if Input.Finished then
            table.insert(Input.Connections, Box.FocusLost:Connect(function(Enter)
                if not Enter then
                    if Input.ClearTextOnBlur then
                        Box.Text = Input.Value
                    end

                    return
                end

                Input:SetValue(Box.Text)
            end))
        else
            table.insert(Input.Connections, Box:GetPropertyChangedSignal("Text"):Connect(function()
                if Box.Text == Input.Value then return end
                if Input.Numeric and not tonumber(Box.Text) and IsNumberPrefix(Box.Text) then return end

                Input:SetValue(Box.Text)
            end))
        end

        table.insert(Input.Connections, Box.Focused:Connect(function()
            if Input.Disabled then
                return
            end

            Library.Registry[BoxStroke].Color = "AccentColor"
            TweenService:Create(BoxStroke, Library.TweenInfo, {
                Color = Library.Scheme.AccentColor,
            }):Play()
        end))

        table.insert(Input.Connections, Box.FocusLost:Connect(function()
            if Input.Disabled then
                return
            end

            if not Input.Finished and Box.Text ~= Input.Value then
                Box.Text = Input.Value
            end

            Library.Registry[BoxStroke].Color = "OutlineColor"
            TweenService:Create(BoxStroke, Library.TweenInfo, {
                Color = Library.Scheme.OutlineColor,
            }):Play()
        end))

        if typeof(Input.Tooltip) == "string" or typeof(Input.DisabledTooltip) == "string" then
            Input.TooltipTable = Library:AddTooltip(Input.Tooltip, Input.DisabledTooltip, Box)
            Input.TooltipTable.Disabled = Input.Disabled
        end

        QueueResize(Groupbox)

        Input.Holder = Holder
        Input.Label = Label
        Input.Container = Box

        Input.AddSettings = BaseAddons.__index.AddSettings
        table.insert(Groupbox.Elements, Input)

        Input.Default = Input.Value
        if typeof(Info.VerifyValue) == "function" and (Input.Default ~= Input.EmptyReset and Info.VerifyValue(Input.Default) ~= true) then
            Input:SetValue(Input.EmptyReset)
            Input.Default = Input.EmptyReset
        end

        Input:UpdateColors()
        Options[Idx] = Input

        function Input:Destroy()
            Input.Destroyed = true

            if Input.Connections then
                for _, Connection in Input.Connections do
                    Connection:Disconnect()
                end
            end

            if Input.Addons then
                for Index = #Input.Addons, 1, -1 do
                    local Addon = table.remove(Input.Addons, Index)
                    if Addon and Addon.Destroy then
                        Addon:Destroy()
                    end
                end
            end

            if Input.TooltipTable then
                Input.TooltipTable:Destroy()
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Input)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)
            Options[Idx] = nil
        end

        return Input
    end

    function Funcs:AddSlider(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.Slider)

        local Groupbox = self
        local Container = Groupbox.Container

        local Slider = {
            Connections = {},
            Destroyed = false,

            Text = Info.Text,
            Value = Info.Default,

            Min = Info.Min,
            Max = Info.Max,

            Prefix = Info.Prefix,
            Suffix = Info.Suffix,
            Compact = Info.Compact,
            Rounding = Info.Rounding,
            HideMax = Info.HideMax,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Disabled = Info.Disabled,
            Visible = Info.Visible,

            AllowRightClickInput = Info.AllowRightClickInput,

            Type = "Slider",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Info.Compact and 15 or 33),
            Visible = Slider.Visible,
            Parent = Container,
        })

        local SliderLabel
        if not Info.Compact then
            SliderLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 14),
                Text = Slider.Text,
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Holder,
            })
        end

        local Bar = New("TextButton", {
            Active = not Slider.Disabled,
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 15),
            Text = "",
            Parent = Holder,
        })

        New("UIStroke", {
            Color = "OutlineColor",
            Parent = Bar,
        })

        local DisplayLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Text = "",
            TextSize = 14,
            ZIndex = Bar.ZIndex + 2,
            Parent = Bar,
        })
        New("UIStroke", {
            ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
            Color = GetTextStrokeColor,
            LineJoinMode = Enum.LineJoinMode.Miter,
            Parent = DisplayLabel,
        })

        local InputTextBox
        if Info.AllowRightClickInput then
            InputTextBox = New("TextBox", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Text = "",
                TextSize = 14,
                ZIndex = Bar.ZIndex + 3,
                Visible = false,
                ClearTextOnFocus = false,
                Parent = Bar,
            })
            New("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
                Color = GetTextStrokeColor,
                LineJoinMode = Enum.LineJoinMode.Miter,
                Parent = InputTextBox,
            })
        end

        local Fill = New("Frame", {
            BackgroundColor3 = "AccentColor",
            Size = UDim2.fromScale(0.5, 1),
            ZIndex = Bar.ZIndex + 1,
            Parent = Bar,
        })

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Bar,
            })
        )

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Fill,
            })
        )

        function Slider:UpdateColors()
            if Library.Unloaded then
                return
            end

            if SliderLabel then
                SliderLabel.TextTransparency = Slider.Disabled and 0.8 or 0
            end
            DisplayLabel.TextTransparency = Slider.Disabled and 0.8 or 0

            if Info.AllowRightClickInput then
                InputTextBox.TextTransparency = Slider.Disabled and 0.8 or 0
            end

            Fill.BackgroundColor3 = Slider.Disabled and Library.Scheme.OutlineColor or Library.Scheme.AccentColor
            Library.Registry[Fill].BackgroundColor3 = Slider.Disabled and "OutlineColor" or "AccentColor"
        end

        function Slider:Display()
            if Library.Unloaded then
                return
            end

            local CustomDisplayText = nil
            if Info.FormatDisplayValue then
                CustomDisplayText = Info.FormatDisplayValue(Slider, Slider.Value)
            end

            if CustomDisplayText then
                DisplayLabel.Text = tostring(CustomDisplayText)
            else
                if Info.Compact then
                    DisplayLabel.Text =
                        string.format("%s: %s%s%s", Slider.Text, Slider.Prefix, Slider.Value, Slider.Suffix)
                elseif Info.HideMax then
                    DisplayLabel.Text = string.format("%s%s%s", Slider.Prefix, Slider.Value, Slider.Suffix)
                else
                    DisplayLabel.Text = string.format(
                        "%s%s%s/%s%s%s",
                        Slider.Prefix,
                        Slider.Value,
                        Slider.Suffix,
                        Slider.Prefix,
                        Slider.Max,
                        Slider.Suffix
                    )
                end
            end

            local X = (Slider.Value - Slider.Min) / (Slider.Max - Slider.Min)
            Fill.Size = UDim2.fromScale(X, 1)
        end

        function Slider:OnChanged(Func)
            Slider.Changed = Func
        end

        function Slider:SetMax(Value)
            assert(Value > Slider.Min, "Max value cannot be less than the current min value.")

            Slider:SetValue(math.clamp(Slider.Value, Slider.Min, Value))
            Slider.Max = Value
            Slider:Display()
        end

        function Slider:SetMin(Value)
            assert(Value < Slider.Max, "Min value cannot be greater than the current max value.")

            Slider:SetValue(math.clamp(Slider.Value, Value, Slider.Max))
            Slider.Min = Value
            Slider:Display()
        end

        function Slider:RunChanged()
            if Slider.Disabled then
                return
            end

            Library:SafeCallback(Slider.Callback, Slider.Value)
            Library:SafeCallback(Slider.Changed, Slider.Value)
        end

        function Slider:SetValue(Str)
            local Num = tonumber(Str)
            if not Num or Num == Slider.Value then
                return
            end

            Num = math.clamp(Num, Slider.Min, Slider.Max)

            Slider.Value = Num
            Slider:Display()

            Slider:RunChanged()
        end

        function Slider:SetDisabled(Disabled: boolean)
            Slider.Disabled = Disabled

            if Slider.TooltipTable then
                Slider.TooltipTable.Disabled = Slider.Disabled
            end

            Bar.Active = not Slider.Disabled
            Slider:UpdateColors()
        end

        function Slider:SetVisible(Visible: boolean)
            Slider.Visible = Visible

            Holder.Visible = Slider.Visible
            QueueResize(Groupbox)
        end

        function Slider:SetText(Text: string)
            Slider.Text = Text
            if SliderLabel then
                SliderLabel.Text = Text
                return
            end
            Slider:Display()
        end

        function Slider:SetPrefix(Prefix: string)
            Slider.Prefix = Prefix
            Slider:Display()
        end

        function Slider:SetSuffix(Suffix: string)
            Slider.Suffix = Suffix
            Slider:Display()
        end

        if Info.AllowRightClickInput then
            local LastValidText = ""
            table.insert(Slider.Connections, InputTextBox:GetPropertyChangedSignal("Text"):Connect(function()
                local Text = InputTextBox.Text

                if #Text > 0 and not IsNumberPrefix(Text) then
                    InputTextBox.Text = LastValidText
                else
                    if Slider.Rounding == 0 and Text:find("%.") then
                        InputTextBox.Text = LastValidText
                        return
                    end

                    local Decimals = Text:match("%.(%d*)")
                    if Decimals and Slider.Rounding > 0 then
                        if #Decimals > Slider.Rounding then
                            InputTextBox.Text = LastValidText
                            return
                        end
                    end

                    LastValidText = Text
                end
            end))

            table.insert(Slider.Connections, InputTextBox.FocusLost:Connect(function()
                InputTextBox.Visible = false
                DisplayLabel.Visible = true

                local Num = tonumber(InputTextBox.Text)
                if not Num then
                    return
                end

                Num = Round(Num, Slider.Rounding)
                Slider:SetValue(Num)
            end))
        end

        local LastTap = 0
        table.insert(Slider.Connections, Bar.InputBegan:Connect(function(Input: InputObject)
            local ValidInput = IsClickInput(Input) or Input.UserInputType == Enum.UserInputType.MouseButton2
            if not ValidInput or Slider.Disabled then
                return
            end

            if Info.AllowRightClickInput then
                local IsRightClick = Input.UserInputType == Enum.UserInputType.MouseButton2
                local IsDoubleTap = false

                if Library.IsMobile and Input.UserInputType == Enum.UserInputType.Touch then
                    if tick() - LastTap < 0.3 then
                        IsDoubleTap = true
                    end

                    LastTap = tick()
                end

                if IsRightClick or IsDoubleTap then
                    InputTextBox.Text = tostring(Slider.Value)
                    InputTextBox.Visible = true
                    DisplayLabel.Visible = false

                    task.spawn(InputTextBox.CaptureFocus, InputTextBox)
                    return
                end
            end

            if not IsClickInput(Input) then
                return
            end

            if Library.ActiveTab then
                for _, Side in Library.ActiveTab.Sides do
                    Side.ScrollingEnabled = false
                end
            end

            if Library.ActiveLoading and Library.ActiveLoading.Sidebar then
                Library.ActiveLoading.Sidebar.Container.ScrollingEnabled = false
            end

            while IsDragInput(Input) and not Slider.Destroyed do
                local Location = Mouse.X
                local Scale = math.clamp((Location - Bar.AbsolutePosition.X) / Bar.AbsoluteSize.X, 0, 1)

                local OldValue = Slider.Value
                Slider.Value = Round(Slider.Min + ((Slider.Max - Slider.Min) * Scale), Slider.Rounding)

                Slider:Display()
                if Slider.Value ~= OldValue then
                    Slider:RunChanged()
                end

                RunService.RenderStepped:Wait()
            end

            if Library.ActiveTab then
                for _, Side in Library.ActiveTab.Sides do
                    Side.ScrollingEnabled = true
                end
            end

            if Library.ActiveLoading and Library.ActiveLoading.Sidebar then
                Library.ActiveLoading.Sidebar.Container.ScrollingEnabled = true
            end
        end))

        if typeof(Slider.Tooltip) == "string" or typeof(Slider.DisabledTooltip) == "string" then
            Slider.TooltipTable = Library:AddTooltip(Slider.Tooltip, Slider.DisabledTooltip, Bar)
            Slider.TooltipTable.Disabled = Slider.Disabled
        end

        Slider:UpdateColors()
        Slider:Display()
        QueueResize(Groupbox)

        Slider.Holder = Holder
        table.insert(Groupbox.Elements, Slider)

        Slider.Default = Slider.Value

        Options[Idx] = Slider

        function Slider:Destroy()
            Slider.Destroyed = true

            if Slider.Connections then
                for _, Connection in Slider.Connections do
                    Connection:Disconnect()
                end
            end

            if Slider.TooltipTable then
                Slider.TooltipTable:Destroy()
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Slider)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)
            Options[Idx] = nil
        end

        return Slider
    end

    function Funcs:AddDropdown(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.Dropdown)

        local Groupbox = self
        local Container = Groupbox.Container

        if Info.SpecialType == "Player" then
            Info.Values = GetPlayers(Info.ExcludeLocalPlayer)
            Info.AllowNull = true
        elseif Info.SpecialType == "Team" then
            Info.Values = GetTeams()
            Info.AllowNull = true
        end

        local Dropdown = {
            Connections = {},
            Destroyed = false,

            Text = typeof(Info.Text) == "string" and Info.Text or nil,

            Value = Info.Multi and {} or nil,
            Values = Info.Values,
            DisabledValues = Info.DisabledValues,
            ValueImages = Info.ValueImages,
            FormatValue = Info.FormatValue,
            FormatDisplayValue = Info.FormatDisplayValue,
            FormatListValue = Info.FormatListValue,

            Multi = Info.Multi,
            DragSelect = Info.Multi and not Library.IsMobile and Info.DragSelect == true,
            KeepDisabledValuePosition = Info.KeepDisabledValuePosition == true,

            SpecialType = Info.SpecialType,
            ExcludeLocalPlayer = Info.ExcludeLocalPlayer,
            EnablePlayerImages = Info.EnablePlayerImages,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Disabled = Info.Disabled,
            Visible = Info.Visible,

            Addons = {},

            Holder = nil,
            Label = nil,
            Container = nil,

            Type = "Dropdown",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Dropdown.Text and 39 or 21),
            Visible = Dropdown.Visible,
            Parent = Container,
        })

        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 14),
            Text = Dropdown.Text,
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            Visible = not not Info.Text,
            ZIndex = 3,
            Parent = Holder,
        })

        local DisplayContainer = New("TextButton", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 21),
            Text = "",
            TextTransparency = 1,
            ZIndex = 2,
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 4),
            Parent = DisplayContainer,
        })

        local DisplayStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = DisplayContainer,
        })

        local DropdownCorner = New("UICorner", {
            TopLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            Parent = DisplayContainer,
        }); table.insert(Library.SpecificCorners, DropdownCorner)

        local DisplayImage = Library:CreateIcon(nil, {
            Position = UDim2.fromOffset(-4, 3),
            Size = UDim2.fromOffset(16, 16),
            ImageTransparency = 1,
            ZIndex = 2,
            Parent = DisplayContainer,
        })

        local DisplayButton = New("TextButton", {
            Active = not Dropdown.Disabled,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 21),
            Text = "---",
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 2,
            Parent = DisplayContainer,
        })

        local ArrowImage = Library:CreateIcon(ArrowIcon, {
            AnchorPoint = Vector2.new(1, 0.5),
            ImageColor3 = "FontColor",
            ImageTransparency = 0.5,
            Position = UDim2.fromScale(1, 0.5),
            Size = UDim2.fromOffset(16, 16),
            Parent = DisplayContainer,
        })

        local SearchBox
        if Info.Searchable then
            SearchBox = New("TextBox", {
                BackgroundTransparency = 1,
                PlaceholderText = "Search...",
                Position = UDim2.fromOffset(-8, 0),
                Size = UDim2.new(1, -12, 1, 0),
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                Visible = false,
                Parent = DisplayButton,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 8),
                Parent = SearchBox,
            })

            table.insert(Dropdown.Connections, SearchBox.Focused:Connect(function()
                Library.Registry[DisplayStroke].Color = "AccentColor"
                TweenService:Create(DisplayStroke, Library.TweenInfo, {
                    Color = Library.Scheme.AccentColor,
                }):Play()
            end))

            table.insert(Dropdown.Connections, SearchBox.FocusLost:Connect(function()
                Library.Registry[DisplayStroke].Color = "OutlineColor"
                TweenService:Create(DisplayStroke, Library.TweenInfo, {
                    Color = Library.Scheme.OutlineColor,
                }):Play()
            end))
        end

        local GetValueImage = function(Value, RawValue)
            if not Value then
                return nil
            end

            local ValueImage = nil
            if Dropdown.SpecialType == "Player" and Dropdown.EnablePlayerImages == true then
                local PlayerValue = Value
                if typeof(PlayerValue) ~= "Instance" and RawValue ~= nil then
                    PlayerValue = RawValue
                end

                if typeof(PlayerValue) == "Instance" and PlayerValue:IsA("Player") then
                    ValueImage = { Url = string.format("rbxthumb://type=AvatarHeadShot&id=%s&w=48&h=48", tostring(PlayerValue.UserId)) }
                end
            end

            if Dropdown.ValueImages then
                local IconRef = Dropdown.ValueImages[Value]
                if IconRef == nil and RawValue ~= nil then
                    IconRef = Dropdown.ValueImages[RawValue]
                end

                if IconRef then
                    ValueImage = Library:GetCustomIcon(IconRef)
                end
            end

            return ValueImage
        end

        local function GetAlignedWidth()
            local Left = math.floor(DisplayContainer.AbsolutePosition.X + 0.5)
            local Right = math.floor(DisplayContainer.AbsolutePosition.X + DisplayContainer.AbsoluteSize.X + 0.5)

            return (Right - Left) / Library.DPIScale
        end

        local MenuTable
        MenuTable = Library:AddContextMenu(
            DisplayContainer,
            function()
                return UDim2.new(ToUDim(GetAlignedWidth(), MenuTable.Menu.Parent.AbsoluteSize.X), UDim.new())
            end,
            function()
                return { 0.5, DisplayContainer.AbsoluteSize.Y + 1.5 }
            end,
            2,
            function(Active: boolean)
                DisplayButton.TextTransparency = (Active and SearchBox) and 1 or 0

                SetIconProperties(ArrowImage, { ImageTransparency = Active and 0 or 0.5, Rotation = Active and 180 or 0 })

                if SearchBox then
                    SearchBox.Text = ""
                    SearchBox.Visible = Active
                end

                local Half = UDim.new(0, Library.CornerRadius / 2)
                local Zero = UDim.new(0, 0)

                DropdownCorner.TopLeftRadius = Half
                DropdownCorner.TopRightRadius = Half
                DropdownCorner.BottomRightRadius = Active and Zero or Half
                DropdownCorner.BottomLeftRadius = Active and Zero or Half

                local MenuCorner = MenuTable and MenuTable.Corner
                if MenuCorner then
                    MenuCorner.TopLeftRadius = Zero
                    MenuCorner.TopRightRadius = Zero
                    MenuCorner.BottomRightRadius = Half
                    MenuCorner.BottomLeftRadius = Half
                end
            end,
            false,
            "bottom",
            "Dropdown"
        )
        Dropdown.Menu = MenuTable

        local ItemHeight = 21
        local PoolSize = math.max(1, Info.MaxVisibleDropdownItems + 2)
        local Pool = {}
        local FilteredEntries = {}
        local TextWidths = {}

        local function GetListWidth()
            local Width = GetAlignedWidth()
            if not Info.AutoWidth then
                return Width
            end

            for _, Entry in FilteredEntries do
                local TextWidth = TextWidths[Entry.FormattedValue]
                if not TextWidth then
                    TextWidth = Library:GetTextBounds(Entry.FormattedValue, Library.Scheme.Font, 14)
                    TextWidths[Entry.FormattedValue] = TextWidth
                end

                local Extra = 16
                if Entry.ValueImage then
                    Extra += 18
                end

                if Entry.IsDivider and Entry.Title then
                    Extra += 40
                end

                Width = math.max(Width, math.ceil(TextWidth + Extra))
            end

            return Width
        end

        function Dropdown:RecalculateListSize(Count)
            local ItemCount = Count or #FilteredEntries
            local Y = math.clamp(ItemCount * ItemHeight, 0, Info.MaxVisibleDropdownItems * ItemHeight)

            MenuTable.Menu.CanvasSize = UDim2.fromOffset(0, ItemCount * ItemHeight)
            MenuTable.Menu.ScrollBarThickness = ItemCount * ItemHeight > Y and 2 or 0

            MenuTable:SetSize(function()
                return UDim2.new(ToUDim(GetListWidth(), MenuTable.Menu.Parent.AbsoluteSize.X), UDim.new(0, Y))
            end)
        end

        function Dropdown:UpdateColors()
            if Library.Unloaded then
                return
            end

            Label.TextTransparency = Dropdown.Disabled and 0.8 or 0
            DisplayButton.TextTransparency = Dropdown.Disabled and 0.8 or 0
            SetIconProperties(DisplayImage, { ImageTransparency = Dropdown.Disabled and 0.8 or 0 })
            SetIconProperties(ArrowImage, { ImageTransparency = Dropdown.Disabled and 0.8 or MenuTable.Active and 0 or 0.5 })
        end

        function Dropdown:Display()
            if Library.Unloaded then
                return
            end

            local Str = ""
            local ValueImage = nil
            local IsDictionary = not IsSequentialArray(Dropdown.Values)
            local FormatDisplayValue = Dropdown.FormatDisplayValue or Dropdown.FormatValue

            if Info.Multi then
                for Key, RawValue in Dropdown.Values do
                    local Value = IsDictionary and Key or RawValue

                    if not IsDropdownDivider(RawValue) and Dropdown.Value[Value] then
                        if not ValueImage then
                            ValueImage = GetValueImage(Value, RawValue)
                        end

                        Str = Str
                            .. (FormatDisplayValue and tostring(FormatDisplayValue(RawValue)) or tostring(RawValue))
                            .. ", "
                    end
                end

                Str = Str:sub(1, #Str - 2)
            else
                local DisplayValue = Dropdown.Value
                if IsDictionary and Dropdown.Value ~= nil then
                    DisplayValue = Dropdown.Values[Dropdown.Value]
                end

                ValueImage = GetValueImage(Dropdown.Value, DisplayValue)
                Str = DisplayValue and tostring(DisplayValue) or ""

                if Str ~= "" and FormatDisplayValue then
                    Str = tostring(FormatDisplayValue(Str))
                end
            end

            local PlainStr = Str:gsub("<[^>]*>", "")
            if utf8.len(PlainStr) and utf8.len(PlainStr) > 25 then
                Str = PlainStr:sub(1, utf8.offset(PlainStr, 23) - 1) .. "..."
            end

            DisplayButton.Text = (Str == "" and "---" or Str)

            DisplayImage = Library:ApplyIcon(DisplayImage, ValueImage)
            SetIconProperties(DisplayImage, { ImageTransparency = if ValueImage then 0 else 1 })

            DisplayButton.Size = ValueImage and UDim2.new(1, -8, 0, 21) or UDim2.new(1, 0, 0, 21)
            DisplayButton.Position = ValueImage and UDim2.fromOffset(14, 0) or UDim2.fromOffset(0, 0)
        end

        function Dropdown:OnChanged(Func)
            Dropdown.Changed = Func
        end

        function Dropdown:GetActiveValues(ReturnCount)
            local Table = {}

            if Info.Multi then
                for Value, _ in Dropdown.Value do
                    table.insert(Table, Value)
                end
            else
                if Dropdown.Value then
                    table.insert(Table, Dropdown.Value)
                end
            end

            return ReturnCount == true and GetTableSize(Table) or Table
        end

        local DragSelecting = false
        local DragStartIndex = nil
        local DragPrevMin = nil
        local DragPrevMax = nil
        local DragLastIndex = nil
        local DragInitialValues = {}
        local DragInputEndedConn = nil
        local DragInputChangedConn = nil

        local function RecomputeFilteredEntries()
            local Values = Dropdown.Values
            local DisabledValues = Dropdown.DisabledValues
            local IsDictionary = not IsSequentialArray(Values)
            local FormatListValue = Dropdown.FormatListValue or Dropdown.FormatValue

            --// Fuzzy-match dropdown values the same way the sidebar search
            --// does, so e.g. "clr" can find "Clear Inventory" in a list \\--
            local SearchQuery = SearchBox and NormalizeSearch(LowerText(SearchBox.Text)) or ""
            local IsSearching = SearchQuery ~= ""

            local Keys = {}
            for Key in Values do
                table.insert(Keys, Key)
            end

            if not IsDictionary then
                table.sort(Keys)
            end

            local Groups = { { Items = {} } }
            local Count = 0

            for _, Key in Keys do
                local RawValue = Values[Key]

                if IsDropdownDivider(RawValue) then
                    if not IsDictionary then
                        local Title = RawValue.Title and tostring(RawValue.Title) or nil

                        table.insert(Groups, {
                            Divider = {
                                IsDivider = true,
                                Title = Title,
                                FormattedValue = Title or "",
                            },
                            Items = {},
                        })
                    end

                    continue
                end

                local Value = IsDictionary and Key or RawValue
                local FormattedValue = tostring(FormatListValue and FormatListValue(RawValue) or RawValue)

                local MatchScore = 0
                if IsSearching then
                    local Matched, Score = FuzzyScore(LowerText((FormattedValue:gsub("<[^>]*>", ""))), SearchQuery)
                    if not Matched then
                        continue
                    end
                    MatchScore = Score
                end

                local IsDisabled = table.find(DisabledValues, Value) ~= nil
                    or (RawValue ~= nil and RawValue ~= Value and table.find(DisabledValues, RawValue) ~= nil)

                local Entry = {
                    Value = Value,
                    RawValue = RawValue,
                    FormattedValue = FormattedValue,
                    IsDisabled = IsDisabled,
                    ValueImage = GetValueImage(Value, RawValue),
                    MatchScore = MatchScore,
                    Order = Count + 1,
                }

                Count += 1
                table.insert(Groups[#Groups].Items, Entry)
            end

            table.clear(FilteredEntries)

            for _, Group in Groups do
                local Items = Group.Items
                if IsSearching then
                    if #Items == 0 then
                        continue
                    end

                    --// Best matches first; ties fall back to original order \\--
                    table.sort(Items, function(A, B)
                        if A.MatchScore ~= B.MatchScore then
                            return A.MatchScore > B.MatchScore
                        end
                        return A.Order < B.Order
                    end)
                end

                if Group.Divider then
                    table.insert(FilteredEntries, Group.Divider)
                end

                if Dropdown.KeepDisabledValuePosition then
                    for _, Entry in Items do
                        table.insert(FilteredEntries, Entry)
                    end

                    continue
                end

                for _, Entry in Items do
                    if not Entry.IsDisabled then
                        table.insert(FilteredEntries, Entry)
                    end
                end

                for _, Entry in Items do
                    if Entry.IsDisabled then
                        table.insert(FilteredEntries, Entry)
                    end
                end
            end
        end

        local function GetFirstVisibleIndex()
            local Total = #FilteredEntries
            if Total <= PoolSize then
                return 1
            end

            local MaxFirst = Total - PoolSize + 1
            local ScrollY = MenuTable.Menu.CanvasPosition.Y / Library.DPIScale
            local Index = math.floor(ScrollY / ItemHeight) + 1
            return math.clamp(Index, 1, MaxFirst)
        end

        function Dropdown:RefreshPool()
            local Total = #FilteredEntries
            local First = GetFirstVisibleIndex()

            for SlotIndex, Row in Pool do
                local DataIndex = First + SlotIndex - 1
                local Entry = FilteredEntries[DataIndex]

                Row.Entry = Entry
                Row.Index = Entry and DataIndex or nil

                if not Entry then
                    Row.Container.Visible = false
                    continue
                end

                Row.Container.Visible = true
                Row.Container.Position = UDim2.fromOffset(0, (DataIndex - 1) * ItemHeight)

                local IsLast = DataIndex == Total
                Row.Corner.BottomRightRadius = IsLast and UDim.new(0, Library.CornerRadius / 2) or UDim.new(0, 0)
                Row.Corner.BottomLeftRadius = IsLast and UDim.new(0, Library.CornerRadius / 2) or UDim.new(0, 0)

                Row.Button.Text = Entry.FormattedValue
                Row.Button.TextXAlignment = Entry.IsDivider and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left
                Row.LeftLine.Visible = Entry.IsDivider == true
                Row.RightLine.Visible = Entry.IsDivider == true and Entry.Title ~= nil

                if Entry.IsDivider then
                    Row.Image.Visible = false
                    Row.Button.Size = UDim2.new(1, 0, 0, ItemHeight - 1)
                    Row.Button.Position = UDim2.fromOffset(0, 0)

                    if Entry.Title then
                        local TitleWidth = Library:GetTextBounds(Entry.Title, Library.Scheme.Font, 14)
                        local HalfWidth = TitleWidth // 2 + 10

                        Row.LeftLine.Size = UDim2.new(0.5, -7 - HalfWidth, 0, 2)
                        Row.RightLine.Size = UDim2.new(0.5, -7 - HalfWidth, 0, 2)
                    else
                        Row.LeftLine.Size = UDim2.new(1, -14, 0, 2)
                    end

                    Row:UpdateButton()
                    continue
                end

                if Entry.ValueImage then
                    Row.Image = Library:ApplyIcon(Row.Image, Entry.ValueImage)
                    Row.Image.Visible = true
                    Row.Button.Size = UDim2.new(1, -18, 0, ItemHeight)
                    Row.Button.Position = UDim2.fromOffset(18, 0)
                else
                    Row.Image.Visible = false
                    Row.Button.Size = UDim2.new(1, 0, 0, ItemHeight)
                    Row.Button.Position = UDim2.fromOffset(0, 0)
                end

                Row:UpdateButton()
            end
        end

        function Dropdown:RunChanged()
            if Dropdown.Disabled then
                return
            end

            Library:SafeCallback(Dropdown.Callback, Dropdown.Value)
            Library:SafeCallback(Dropdown.Changed, Dropdown.Value)
        end

        local function StopDragSelect()
            DragSelecting = false
            DragStartIndex = nil
            DragPrevMin = nil
            DragPrevMax = nil
            DragLastIndex = nil
            table.clear(DragInitialValues)

            if DragInputEndedConn then
                DragInputEndedConn:Disconnect()
                DragInputEndedConn = nil
            end

            if DragInputChangedConn then
                DragInputChangedConn:Disconnect()
                DragInputChangedConn = nil
            end
        end

        local DragActiveCount = 0

        local function ApplyDragIndex(Index, InRange)
            local Entry = FilteredEntries[Index]
            if not Entry or Entry.IsDisabled or Entry.IsDivider then
                return
            end

            local Try = DragInitialValues[Entry.Value]
            if InRange then
                Try = not Try
            end

            local WantActive = Try and true or false
            local IsActive = Dropdown.Value[Entry.Value] and true or false
            if WantActive == IsActive then
                return
            end

            if not WantActive and DragActiveCount == 1 and not Info.AllowNull then
                return
            end

            Dropdown.Value[Entry.Value] = WantActive and true or nil
            DragActiveCount += WantActive and 1 or -1
        end

        local function ApplyDragRange(From, To, InRange)
            for Index = From, To do
                ApplyDragIndex(Index, InRange)
            end
        end

        local function UpdateDrag(CurrentIndex)
            if CurrentIndex == nil or CurrentIndex == DragLastIndex then
                return
            end

            DragLastIndex = CurrentIndex

            local Min = math.min(DragStartIndex, CurrentIndex)
            local Max = math.max(DragStartIndex, CurrentIndex)
            DragActiveCount = Dropdown:GetActiveValues(true)

            if DragPrevMin == nil then
                ApplyDragRange(Min, Max, true)
            else
                if DragPrevMin < Min then
                    ApplyDragRange(DragPrevMin, Min - 1, false)
                end
                if DragPrevMax > Max then
                    ApplyDragRange(Max + 1, DragPrevMax, false)
                end
                if Min < DragPrevMin then
                    ApplyDragRange(Min, DragPrevMin - 1, true)
                end
                if Max > DragPrevMax then
                    ApplyDragRange(DragPrevMax + 1, Max, true)
                end
            end

            DragPrevMin = Min
            DragPrevMax = Max

            for _, OtherRow in Pool do
                OtherRow:UpdateButton()
            end
        end

        local function CreatePoolRow()
            local Row = {
                Entry = nil,
                Index = nil
            }

            local Container = New("Frame", {
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, ItemHeight),
                Visible = false,
                Parent = MenuTable.Menu,
            })

            local Corner = New("UICorner", {
                TopLeftRadius = UDim.new(0, 0),
                TopRightRadius = UDim.new(0, 0),
                BottomRightRadius = UDim.new(0, 0),
                BottomLeftRadius = UDim.new(0, 0),
                Parent = Container,
            }); table.insert(Library.SpecificCorners, Corner)

            local Image = Library:CreateIcon(nil, {
                ImageTransparency = 0.5,
                Size = UDim2.fromOffset(16, 16),
                Position = UDim2.fromOffset(4, 3),
                Visible = false,
                Parent = Container,
            })

            local Button = New("TextButton", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, ItemHeight),
                RichText = true,
                Text = "",
                TextSize = 14,
                TextTransparency = 0.5,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Container,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 7),
                PaddingRight = UDim.new(0, 7),
                Parent = Button,
            })

            local LeftLine = New("Frame", {
                BackgroundColor3 = "MainColor",
                BorderColor3 = "OutlineColor",
                BorderSizePixel = 1,
                Position = UDim2.fromOffset(7, (ItemHeight - 1) / 2 - 1),
                Visible = false,
                Parent = Container,
            })

            local RightLine = New("Frame", {
                AnchorPoint = Vector2.new(1, 0),
                BackgroundColor3 = "MainColor",
                BorderColor3 = "OutlineColor",
                BorderSizePixel = 1,
                Position = UDim2.new(1, -7, 0, (ItemHeight - 1) / 2 - 1),
                Visible = false,
                Parent = Container,
            })

            Row.Container = Container
            Row.Corner = Corner
            Row.Image = Image
            Row.Button = Button
            Row.LeftLine = LeftLine
            Row.RightLine = RightLine

            function Row:UpdateButton()
                local Entry = Row.Entry
                if not Entry then
                    return
                end

                if Entry.IsDivider then
                    Row.Selected = false
                    Container.BackgroundTransparency = 1
                    Button.TextTransparency = 0.5
                    return
                end

                local Selected
                if Info.Multi then
                    Selected = Dropdown.Value[Entry.Value]
                else
                    Selected = Dropdown.Value == Entry.Value
                end

                Row.Selected = Selected and true or false

                Container.BackgroundTransparency = Selected and 0 or 1
                Button.TextTransparency = Entry.IsDisabled and 0.8 or Selected and 0 or 0.5

                if Entry.ValueImage then
                    SetIconProperties(Row.Image, { ImageTransparency = Entry.IsDisabled and 0.8 or Selected and 0 or 0.5 })
                end
            end

            table.insert(Dropdown.Connections, Button.MouseButton1Click:Connect(function()
                local Entry = Row.Entry
                if not Entry or Entry.IsDisabled or Entry.IsDivider or DragSelecting then
                    return
                end

                local Selected
                if Info.Multi then
                    Selected = Dropdown.Value[Entry.Value]
                else
                    Selected = Dropdown.Value == Entry.Value
                end

                local Try = not Selected
                if not (Dropdown:GetActiveValues(true) == 1 and not Try and not Info.AllowNull) then
                    Selected = Try
                    if Info.Multi then
                        Dropdown.Value[Entry.Value] = Selected and true or nil
                    else
                        Dropdown.Value = Selected and Entry.Value or nil
                    end

                    for _, OtherRow in Pool do
                        OtherRow:UpdateButton()
                    end
                end

                Row:UpdateButton()
                Dropdown:Display()

                Library:UpdateDependencyBoxes()
                Dropdown:RunChanged()
            end))

            table.insert(Dropdown.Connections, Button.MouseEnter:Connect(function()
                local Entry = Row.Entry
                if not Entry or Entry.IsDisabled or Entry.IsDivider then
                    return
                end

                if Row.Selected then
                    return
                end

                TweenService:Create(Container, Library.TweenInfo, {
                    BackgroundTransparency = 0.85,
                }):Play()
                TweenService:Create(Button, Library.TweenInfo, {
                    TextTransparency = 0.25,
                }):Play()

                TweenIcon(Row.Image, { ImageTransparency = 0.25 })
            end))

            table.insert(Dropdown.Connections, Button.MouseLeave:Connect(function()
                local Entry = Row.Entry
                if not Entry or Entry.IsDisabled or Entry.IsDivider then
                    return
                end

                if Row.Selected then
                    return
                end

                TweenService:Create(Container, Library.TweenInfo, {
                    BackgroundTransparency = 1,
                }):Play()
                TweenService:Create(Button, Library.TweenInfo, {
                    TextTransparency = 0.5,
                }):Play()

                TweenIcon(Row.Image, { ImageTransparency = 0.5 })
            end))

            table.insert(Dropdown.Connections, Button.InputBegan:Connect(function(StartInput)
                if not (Info.Multi and Dropdown.DragSelect and not Library.IsMobile) then
                    return
                end

                local Entry = Row.Entry
                if not Entry or Entry.IsDisabled or Entry.IsDivider then
                    return
                end

                if not IsMouseInput(StartInput) then
                    return
                end

                DragSelecting = true
                DragStartIndex = Row.Index
                table.clear(DragInitialValues)

                for _, FilteredEntry in FilteredEntries do
                    if FilteredEntry.IsDivider then continue end
                    DragInitialValues[FilteredEntry.Value] = Dropdown.Value[FilteredEntry.Value]
                end

                UpdateDrag(Row.Index)

                if DragInputEndedConn then DragInputEndedConn:Disconnect() end
                if DragInputChangedConn then DragInputChangedConn:Disconnect() end

                DragInputChangedConn = Library:GiveSignal(UserInputService.InputChanged:Connect(function(ChangeInput)
                    if not IsMovementInput(ChangeInput) and ChangeInput ~= StartInput then
                        return
                    end

                    local Pos = ChangeInput.Position
                    for _, OtherRow in Pool do
                        if OtherRow.Entry and Library:MouseIsOverFrame(OtherRow.Button, Pos) then
                            UpdateDrag(OtherRow.Index)
                            break
                        end
                    end
                end))

                DragInputEndedConn = Library:GiveSignal(UserInputService.InputEnded:Connect(function(EndInput)
                    if EndInput ~= StartInput and not (IsMouseInput(EndInput) and EndInput.UserInputType == StartInput.UserInputType) then
                        return
                    end

                    Dropdown:Display()
                    Library:UpdateDependencyBoxes()
                    Dropdown:RunChanged()

                    StopDragSelect()
                end))

                table.insert(Dropdown.Connections, DragInputEndedConn)
                table.insert(Dropdown.Connections, DragInputChangedConn)
            end))

            return Row
        end

        function Dropdown:BuildDropdownList()
            StopDragSelect()

            RecomputeFilteredEntries()

            if MenuTable.Menu.CanvasPosition ~= Vector2.zero then
                MenuTable.Menu.CanvasPosition = Vector2.zero
            end

            Dropdown:RefreshPool()
            Dropdown:RecalculateListSize(#FilteredEntries)
        end

        local EnsurePool = function()
            if #Pool > 0 then
                return
            end

            for _ = 1, PoolSize do
                table.insert(Pool, CreatePoolRow())
            end

            Dropdown:RefreshPool()
        end

        table.insert(Dropdown.Connections, MenuTable.Menu:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
            Dropdown:RefreshPool()
        end))

        local function ValueExists(Val)
            if IsDropdownDivider(Val) then
                return false
            end

            if IsSequentialArray(Dropdown.Values) then
                for _, Existing in Dropdown.Values do
                    if Existing == Val then
                        return true
                    end
                end

                return false
            end

            return Dropdown.Values[Val] ~= nil
        end

        function Dropdown:SetValue(Value)
            if Info.Multi then
                if typeof(Value) == "string" then
                    Value = if Value == "" then {} else { [Value] = true }
                end

                local Table = {}

                for Val, Active in Value or {} do
                    if typeof(Active) ~= "boolean" then
                        Table[Active] = true
                    elseif Active and ValueExists(Val) then
                        Table[Val] = true
                    end
                end

                Dropdown.Value = Table
            else
                if ValueExists(Value) then
                    Dropdown.Value = Value
                elseif not Value then
                    Dropdown.Value = nil
                end
            end

            Dropdown:Display()
            for _, Row in Pool do
                Row:UpdateButton()
            end

            if not Dropdown.Disabled then
                Library:UpdateDependencyBoxes()
            end

            Dropdown:RunChanged()
        end

        function Dropdown:SetValues(Values)
            Dropdown.Values = Values

            local Changed = false
            if Info.Multi then
                for Val in Dropdown.Value do
                    if not ValueExists(Val) then
                        Dropdown.Value[Val] = nil
                        Changed = true
                    end
                end

            elseif Dropdown.Value ~= nil and not ValueExists(Dropdown.Value) then
                Dropdown.Value = nil
                Changed = true
            end

            Dropdown:BuildDropdownList()
            Dropdown:Display()

            if Changed and not Dropdown.Disabled then
                Library:UpdateDependencyBoxes()
            end

            if Changed then
                Dropdown:RunChanged()
            end
        end

        function Dropdown:AddValues(Values)
            if typeof(Values) ~= "table" and typeof(Values) ~= "string" then
                return
            end

            local IsDictionary = not IsSequentialArray(Dropdown.Values)
            if IsDictionary then
                if typeof(Values) == "string" then
                    Dropdown.Values[Values] = Values

                elseif IsSequentialArray(Values) then
                    for _, Val in Values do
                        Dropdown.Values[Val] = Val
                    end

                else
                    for Key, Val in Values do
                        Dropdown.Values[Key] = Val
                    end
                end
            else
                if typeof(Values) == "table" then
                    for _, Val in Values do
                        table.insert(Dropdown.Values, Val)
                    end
                else
                    table.insert(Dropdown.Values, Values)
                end
            end

            Dropdown:BuildDropdownList()
        end

        function Dropdown:SetDisabledValues(DisabledValues)
            Dropdown.DisabledValues = DisabledValues
            Dropdown:BuildDropdownList()
        end

        function Dropdown:AddDisabledValues(DisabledValues)
            if typeof(DisabledValues) == "table" then
                for _, val in DisabledValues do
                    table.insert(Dropdown.DisabledValues, val)
                end
            elseif typeof(DisabledValues) == "string" then
                table.insert(Dropdown.DisabledValues, DisabledValues)
            else
                return
            end

            Dropdown:BuildDropdownList()
        end

        function Dropdown:SetValueImages(ValueImages)
            if typeof(ValueImages) ~= "table" then
                return
            end

            Dropdown.ValueImages = ValueImages
            Dropdown:BuildDropdownList()
        end

        function Dropdown:AddValueImages(ValueImages)
            if typeof(ValueImages) ~= "table" then
                return
            end

            for key, val in ValueImages do
                Dropdown.ValueImages[key] = val
            end

            Dropdown:BuildDropdownList()
        end

        function Dropdown:SetDisabled(Disabled: boolean)
            Dropdown.Disabled = Disabled

            if Dropdown.TooltipTable then
                Dropdown.TooltipTable.Disabled = Dropdown.Disabled
            end

            MenuTable:Close()
            DisplayButton.Active = not Dropdown.Disabled
            Dropdown:UpdateColors()
            Library:UpdateAddons(Dropdown)

            Library:UpdateDependencyBoxes()
        end

        function Dropdown:SetVisible(Visible: boolean)
            Dropdown.Visible = Visible

            Holder.Visible = Dropdown.Visible
            QueueResize(Groupbox)
        end

        function Dropdown:SetText(Text: string)
            Dropdown.Text = Text
            Holder.Size = UDim2.new(1, 0, 0, Text and 39 or 21)

            Label.Text = Text and Text or ""
            Label.Visible = not not Text
        end

        function Dropdown:SetDragSelect(Value: boolean)
            if not Info.Multi or Library.IsMobile then
                Value = false
            end

            Dropdown.DragSelect = Value == true
            Dropdown:BuildDropdownList()
        end

        local ToggleDropdown = function()
            if Dropdown.Disabled then
                return
            end

            EnsurePool()
            MenuTable:Toggle()
        end

        table.insert(Dropdown.Connections, DisplayContainer.MouseButton1Click:Connect(ToggleDropdown))
        table.insert(Dropdown.Connections, DisplayButton.MouseButton1Click:Connect(ToggleDropdown))

        if SearchBox then
            table.insert(Dropdown.Connections, SearchBox:GetPropertyChangedSignal("Text"):Connect(Dropdown.BuildDropdownList))
        end

        local Defaults = (function()
            local Resolved = {}
            local Default = Info.Default
            if Default == nil then
                return Resolved
            end

            local IsDictionary = not IsSequentialArray(Dropdown.Values)
            local function ResolveOne(Candidate)
                if IsDictionary then
                    return Dropdown.Values[Candidate] ~= nil and Candidate or nil
                end

                for _, Existing in Dropdown.Values do
                    if Existing == Candidate then
                        return Existing
                    end
                end

                return nil
            end

            local DefaultType = typeof(Default)
            if DefaultType == "string" then
                local Value = ResolveOne(Default)
                if Value ~= nil then
                    table.insert(Resolved, Value)
                end

            elseif DefaultType == "table" then
                for _, Candidate in Default do
                    local Value = ResolveOne(Candidate)
                    if Value ~= nil then
                        table.insert(Resolved, Value)
                    end
                end

            elseif Dropdown.Values[Default] ~= nil and not IsDropdownDivider(Dropdown.Values[Default]) then
                table.insert(Resolved, IsDictionary and Default or Dropdown.Values[Default])
            end

            return Resolved
        end)()

        for _, SelectValue in Defaults do
            if Info.Multi then
                Dropdown.Value[SelectValue] = true
            else
                Dropdown.Value = SelectValue
                break
            end
        end

        if typeof(Dropdown.Tooltip) == "string" or typeof(Dropdown.DisabledTooltip) == "string" then
            Dropdown.TooltipTable = Library:AddTooltip(Dropdown.Tooltip, Dropdown.DisabledTooltip, DisplayContainer)
            Dropdown.TooltipTable.Disabled = Dropdown.Disabled
        end

        Dropdown:UpdateColors()
        Dropdown:Display()
        Dropdown:BuildDropdownList()
        QueueResize(Groupbox)

        Dropdown.Holder = Holder
        Dropdown.Label = Label
        Dropdown.Container = DisplayContainer

        Dropdown.AddSettings = BaseAddons.__index.AddSettings
        table.insert(Groupbox.Elements, Dropdown)

        Dropdown.Default = Defaults
        Dropdown.DefaultValues = Dropdown.Values

        Options[Idx] = Dropdown

        function Dropdown:Destroy()
            Dropdown.Destroyed = true

            StopDragSelect()

            if Dropdown.Connections then
                for _, Connection in Dropdown.Connections do
                    Connection:Disconnect()
                end
            end

            if Dropdown.Addons then
                for Index = #Dropdown.Addons, 1, -1 do
                    local Addon = table.remove(Dropdown.Addons, Index)
                    if Addon and Addon.Destroy then
                        Addon:Destroy()
                    end
                end
            end

            if Dropdown.TooltipTable then
                Dropdown.TooltipTable:Destroy()
            end

            if MenuTable then
                MenuTable:Destroy()
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Dropdown)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)
            Options[Idx] = nil
        end

        return Dropdown
    end

    function Funcs:AddViewport(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.Viewport)

        local Groupbox = self
        local Container = Groupbox.Container

        local Dragging, Pinching = false, false
        local LastMousePos, LastPinchDist = nil, 0

        local ViewportObject = Info.Object
        if Info.Clone and typeof(Info.Object) == "Instance" then
            if Info.Object.Archivable then
                ViewportObject = ViewportObject:Clone()
            else
                Info.Object.Archivable = true
                ViewportObject = ViewportObject:Clone()
                Info.Object.Archivable = false
            end
        end

        local Viewport = {
            Connections = {},
            Destroyed = false,

            Object = ViewportObject :: PVInstance,
            Camera = if not Info.Camera then Instance.new("Camera") else Info.Camera,
            Interactive = Info.Interactive,
            AutoFocus = Info.AutoFocus,
            Visible = Info.Visible,
            Type = "Viewport",
        }

        assert(
            typeof(Viewport.Object) == "Instance" and (Viewport.Object:IsA("BasePart") or Viewport.Object:IsA("Model")),
            "Instance must be a BasePart or Model."
        )

        assert(
            typeof(Viewport.Camera) == "Instance" and Viewport.Camera:IsA("Camera"),
            "Camera must be a valid Camera instance."
        )

        local function GetModelSize(model)
            if model:IsA("BasePart") then
                return model.Size
            end

            return select(2, model:GetBoundingBox())
        end

        local function FocusCamera()
            local ModelSize = GetModelSize(Viewport.Object)
            local MaxExtent = math.max(ModelSize.X, ModelSize.Y, ModelSize.Z)
            local CameraDistance = MaxExtent * 2
            local ModelPosition = (Viewport.Object :: PVInstance):GetPivot().Position

            Viewport.Camera.CFrame = CFrame.new(ModelPosition + Vector3.new(0, MaxExtent / 2, CameraDistance), ModelPosition)
        end

        local function GetPivotPosition()
            return (Viewport.Object :: PVInstance):GetPivot().Position
        end

        local function OrbitCamera(Yaw: number, Pitch: number)
            local Position = GetPivotPosition()
            local Camera = Viewport.Camera

            local RotationY = CFrame.fromAxisAngle(Vector3.new(0, 1, 0), Yaw)
            Camera.CFrame = CFrame.new(Position) * RotationY * CFrame.new(-Position) * Camera.CFrame

            local RotationX = CFrame.fromAxisAngle(Camera.CFrame.RightVector, Pitch)
            local PitchedCFrame = CFrame.new(Position) * RotationX * CFrame.new(-Position) * Camera.CFrame

            if PitchedCFrame.UpVector.Y > 0.1 then
                Camera.CFrame = PitchedCFrame
            end
        end

        local function ZoomCamera(Amount: number)
            Viewport.Camera.CFrame += Viewport.Camera.CFrame.LookVector * Amount
        end

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Info.Height),
            Visible = Viewport.Visible,
            Parent = Container,
        })

        local Box = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            BorderColor3 = "OutlineColor",
            BorderSizePixel = 1,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.fromScale(1, 1),
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 3),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 4),
            Parent = Box,
        })

        local ViewportFrame = New("ViewportFrame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Parent = Box,
            CurrentCamera = Viewport.Camera,
            Active = Viewport.Interactive,
        })

        table.insert(Viewport.Connections, ViewportFrame.MouseEnter:Connect(function()
            if not Viewport.Interactive then
                return
            end

            for _, Side in Groupbox.Tab.Sides do
                Side.ScrollingEnabled = false
            end
        end))

        table.insert(Viewport.Connections, ViewportFrame.MouseLeave:Connect(function()
            if not Viewport.Interactive then
                return
            end

            for _, Side in Groupbox.Tab.Sides do
                Side.ScrollingEnabled = true
            end
        end))

        table.insert(Viewport.Connections, ViewportFrame.InputBegan:Connect(function(input)
            if not Viewport.Interactive then
                return
            end

            if input.UserInputType == Enum.UserInputType.MouseButton2 or (input.UserInputType == Enum.UserInputType.Touch and not Pinching) then
                Dragging = true
                LastMousePos = input.Position
            end
        end))

        table.insert(Viewport.Connections, UserInputService.InputEnded:Connect(function(input)
            if Library.Unloaded then
                return
            end

            if not Viewport.Interactive then
                return
            end

            if input.UserInputType == Enum.UserInputType.MouseButton2 or input.UserInputType == Enum.UserInputType.Touch then
                Dragging = false
            end
        end))

        table.insert(Viewport.Connections, UserInputService.InputChanged:Connect(function(input)
            if Library.Unloaded then
                return
            end

            if not Viewport.Interactive or not Dragging or Pinching then
                return
            end

            if
                input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Touch
            then
                local MouseDelta = input.Position - LastMousePos
                LastMousePos = input.Position

                OrbitCamera(-MouseDelta.X * 0.01, -MouseDelta.Y * 0.01)
            end
        end))

        table.insert(Viewport.Connections, ViewportFrame.InputChanged:Connect(function(input)
            if not Viewport.Interactive then
                return
            end

            if input.UserInputType == Enum.UserInputType.MouseWheel then
                ZoomCamera(input.Position.Z * 2)
            end
        end))

        table.insert(Viewport.Connections, UserInputService.TouchPinch:Connect(function(touchPositions, _, _, state)
            if Library.Unloaded then
                return
            end

            if not Viewport.Interactive or not Library:MouseIsOverFrame(ViewportFrame, touchPositions[1]) then
                return
            end

            if state == Enum.UserInputState.Begin then
                Pinching = true
                Dragging = false
                LastPinchDist = (touchPositions[1] - touchPositions[2]).Magnitude
            elseif state == Enum.UserInputState.Change then
                local currentDist = (touchPositions[1] - touchPositions[2]).Magnitude
                local delta = (currentDist - LastPinchDist) * 0.1
                LastPinchDist = currentDist
                ZoomCamera(delta)
            elseif state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel then
                Pinching = false
            end
        end))

        ;(Viewport.Object :: PVInstance).Parent = ViewportFrame
        if Viewport.AutoFocus then
            FocusCamera()
        end

        function Viewport:SetObject(Object: Instance, Clone: boolean?)
            assert(Object, "Object cannot be nil.")

            if Clone then
                Object = Object:Clone()
            end

            if Viewport.Object then
                Viewport.Object:Destroy()
            end

            Viewport.Object = Object
            ;(Viewport.Object :: PVInstance).Parent = ViewportFrame

            QueueResize(Groupbox)
        end

        function Viewport:SetHeight(Height: number)
            assert(Height > 0, "Height must be greater than 0.")

            Holder.Size = UDim2.new(1, 0, 0, Height)
            QueueResize(Groupbox)
        end

        function Viewport:Focus()
            if not Viewport.Object then
                return
            end

            FocusCamera()
        end

        function Viewport:SetCamera(Camera: Instance)
            assert(
                Camera and typeof(Camera) == "Instance" and Camera:IsA("Camera"),
                "Camera must be a valid Camera instance."
            )

            Viewport.Camera = Camera
            ViewportFrame.CurrentCamera = Camera
        end

        function Viewport:SetCameraCFrame(NewCFrame: CFrame)
            assert(typeof(NewCFrame) == "CFrame", "CFrame must be a valid CFrame.")

            Viewport.Camera.CFrame = NewCFrame
        end

        function Viewport:GetCameraCFrame(): CFrame
            return Viewport.Camera.CFrame
        end

        function Viewport:Rotate(Yaw: number, Pitch: number?)
            if not Viewport.Object then
                return
            end

            OrbitCamera(math.rad(Yaw or 0), math.rad(Pitch or 0))
        end

        function Viewport:Zoom(Amount: number)
            assert(typeof(Amount) == "number", "Amount must be a number.")

            ZoomCamera(Amount)
        end

        function Viewport:LookAt(Target: Vector3?)
            if not Target and not Viewport.Object then
                return
            end

            Viewport.Camera.CFrame = CFrame.lookAt(Viewport.Camera.CFrame.Position, Target or GetPivotPosition())
        end

        function Viewport:SetDistance(Distance: number)
            assert(typeof(Distance) == "number" and Distance > 0, "Distance must be greater than 0.")
            if not Viewport.Object then
                return
            end

            local Position = GetPivotPosition()
            local Offset = Viewport.Camera.CFrame.Position - Position
            local Direction = Offset.Magnitude > 0 and Offset.Unit or -Viewport.Camera.CFrame.LookVector

            Viewport.Camera.CFrame = CFrame.lookAt(Position + Direction * Distance, Position)
        end

        function Viewport:GetDistance(): number
            if not Viewport.Object then
                return 0
            end

            return (Viewport.Camera.CFrame.Position - GetPivotPosition()).Magnitude
        end

        function Viewport:SetFieldOfView(FieldOfView: number)
            assert(typeof(FieldOfView) == "number", "FieldOfView must be a number.")

            Viewport.Camera.FieldOfView = math.clamp(FieldOfView, 1, 120)
        end

        function Viewport:SetInteractive(Interactive: boolean)
            Viewport.Interactive = Interactive
            ViewportFrame.Active = Interactive
        end

        function Viewport:SetVisible(Visible: boolean)
            Viewport.Visible = Visible

            Holder.Visible = Viewport.Visible
            QueueResize(Groupbox)
        end

        QueueResize(Groupbox)

        Viewport.Holder = Holder
        table.insert(Groupbox.Elements, Viewport)

        Options[Idx] = Viewport

        function Viewport:Destroy()
            Viewport.Destroyed = true

            if Viewport.Connections then
                for _, Connection in Viewport.Connections do
                    Connection:Disconnect()
                end
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Viewport)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)
            Options[Idx] = nil
        end

        return Viewport
    end

    function Funcs:AddImage(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.Image)

        local Groupbox = self
        local Container = Groupbox.Container

        local Image = {
            Connections = {},
            Destroyed = false,

            Image = Info.Image,
            Color = Info.Color,
            RectOffset = Info.RectOffset,
            RectSize = Info.RectSize,
            Height = Info.Height,
            ScaleType = Info.ScaleType,
            Transparency = Info.Transparency,
            BackgroundTransparency = Info.BackgroundTransparency,

            Visible = Info.Visible,
            Type = "Image",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Info.Height),
            Visible = Image.Visible,
            Parent = Container,
        })

        local Box = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            BackgroundTransparency = Image.BackgroundTransparency,
            ClipsDescendants = true,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.fromScale(1, 1),
            Parent = Holder,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Box,
            })
        )
        New("UIStroke", {
            Color = "OutlineColor",
            Parent = Box,
        })

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 3),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 4),
            Parent = Box,
        })

        local Icon = Library:GetCustomIcon(Image.Image)
        assert(Icon, "Image must be a valid Roblox asset or a valid URL or a valid lucide icon.")

        local ImageLabel = New("ImageLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            ImageTransparency = Image.Transparency,
            ImageColor3 = Image.Color,
            ScaleType = Image.ScaleType,
            Parent = Box,
        })
        FillInstance(ImageContent(Icon), ImageLabel)

        function Image:SetHeight(Height: number)
            assert(Height > 0, "Height must be greater than 0.")

            Image.Height = Height
            Holder.Size = UDim2.new(1, 0, 0, Height)
            QueueResize(Groupbox)
        end

        function Image:SetImage(NewImage: string)
            assert(typeof(NewImage) == "string", "Image must be a string.")

            local Icon = Library:GetCustomIcon(NewImage)
            assert(Icon, "Image must be a valid Roblox asset or a valid URL or a valid lucide icon.")

            Image.RectOffset = Icon.ImageRectOffset
            Image.RectSize = Icon.ImageRectSize

            FillInstance(ImageContent(Icon), ImageLabel)
            Image.Image = Icon.Url
        end

        function Image:SetColor(Color: Color3)
            assert(typeof(Color) == "Color3", "Color must be a Color3 value.")

            ImageLabel.ImageColor3 = Color
            Image.Color = Color
        end

        function Image:SetRectOffset(RectOffset: Vector2)
            assert(typeof(RectOffset) == "Vector2", "RectOffset must be a Vector2 value.")

            ImageLabel.ImageRectOffset = RectOffset
            Image.RectOffset = RectOffset
        end

        function Image:SetRectSize(RectSize: Vector2)
            assert(typeof(RectSize) == "Vector2", "RectSize must be a Vector2 value.")

            ImageLabel.ImageRectSize = RectSize
            Image.RectSize = RectSize
        end

        function Image:SetScaleType(ScaleType: Enum.ScaleType)
            assert(
                typeof(ScaleType) == "EnumItem" and ScaleType:IsA("ScaleType"),
                "ScaleType must be a valid Enum.ScaleType."
            )

            ImageLabel.ScaleType = ScaleType
            Image.ScaleType = ScaleType
        end

        function Image:SetTransparency(Transparency: number)
            assert(typeof(Transparency) == "number", "Transparency must be a number between 0 and 1.")
            assert(Transparency >= 0 and Transparency <= 1, "Transparency must be between 0 and 1.")

            ImageLabel.ImageTransparency = Transparency
            Image.Transparency = Transparency
        end

        function Image:SetVisible(Visible: boolean)
            Image.Visible = Visible

            Holder.Visible = Image.Visible
            QueueResize(Groupbox)
        end

        QueueResize(Groupbox)

        Image.Holder = Holder
        table.insert(Groupbox.Elements, Image)

        Options[Idx] = Image

        function Image:Destroy()
            Image.Destroyed = true

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Image)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)
            Options[Idx] = nil
        end

        return Image
    end

    function Funcs:AddVideo(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.Video)

        local Groupbox = self
        local Container = Groupbox.Container

        local Video = {
            Connections = {},
            Destroyed = false,

            Video = Info.Video,
            Looped = Info.Looped,
            Playing = Info.Playing,
            Volume = Info.Volume,
            Height = Info.Height,
            Visible = Info.Visible,

            Type = "Video",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Info.Height),
            Visible = Video.Visible,
            Parent = Container,
        })

        local Box = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            BorderColor3 = "OutlineColor",
            BorderSizePixel = 1,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.fromScale(1, 1),
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 3),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 4),
            Parent = Box,
        })

        local VideoFrameInstance = New("VideoFrame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Video = Video.Video,
            Looped = Video.Looped,
            Volume = Video.Volume,
            Parent = Box,
        })

        VideoFrameInstance.Playing = Video.Playing

        function Video:SetHeight(Height: number)
            assert(Height > 0, "Height must be greater than 0.")

            Video.Height = Height
            Holder.Size = UDim2.new(1, 0, 0, Height)
            QueueResize(Groupbox)
        end

        function Video:SetVideo(NewVideo: string)
            assert(typeof(NewVideo) == "string", "Video must be a string.")

            VideoFrameInstance.Video = NewVideo
            Video.Video = NewVideo
        end

        function Video:SetLooped(Looped: boolean)
            assert(typeof(Looped) == "boolean", "Looped must be a boolean.")

            VideoFrameInstance.Looped = Looped
            Video.Looped = Looped
        end

        function Video:SetVolume(Volume: number)
            assert(typeof(Volume) == "number", "Volume must be a number between 0 and 10.")

            VideoFrameInstance.Volume = Volume
            Video.Volume = Volume
        end

        function Video:SetPlaying(Playing: boolean)
            assert(typeof(Playing) == "boolean", "Playing must be a boolean.")

            VideoFrameInstance.Playing = Playing
            Video.Playing = Playing
        end

        function Video:Play()
            VideoFrameInstance.Playing = true
            Video.Playing = true
        end

        function Video:Pause()
            VideoFrameInstance.Playing = false
            Video.Playing = false
        end

        function Video:SetVisible(Visible: boolean)
            Video.Visible = Visible

            Holder.Visible = Video.Visible
            QueueResize(Groupbox)
        end

        QueueResize(Groupbox)

        Video.Holder = Holder
        Video.VideoFrame = VideoFrameInstance
        table.insert(Groupbox.Elements, Video)

        Options[Idx] = Video

        function Video:Destroy()
            Video.Destroyed = true

            if Video.Connections then
                for _, Connection in Video.Connections do
                    Connection:Disconnect()
                end
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Video)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)
            Options[Idx] = nil
        end

        return Video
    end

    function Funcs:AddUIPassthrough(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.UIPassthrough)

        local Groupbox = self
        local Container = Groupbox.Container

        assert(Info.Instance, "Instance must be provided.")
        assert(
            typeof(Info.Instance) == "Instance" and Info.Instance:IsA("GuiBase2d"),
            "Instance must inherit from GuiBase2d."
        )
        assert(typeof(Info.Height) == "number" and Info.Height > 0, "Height must be a number greater than 0.")

        local Passthrough = {
            Connections = {},
            Destroyed = false,

            Instance = Info.Instance,
            Height = Info.Height,
            Visible = Info.Visible,

            Type = "UIPassthrough",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Info.Height),
            Visible = Passthrough.Visible,
            Parent = Container,
        })

        Passthrough.Instance.Parent = Holder

        QueueResize(Groupbox)

        function Passthrough:SetHeight(Height: number)
            assert(typeof(Height) == "number" and Height > 0, "Height must be a number greater than 0.")

            Passthrough.Height = Height
            Holder.Size = UDim2.new(1, 0, 0, Height)
            QueueResize(Groupbox)
        end

        function Passthrough:SetInstance(Instance: Instance)
            assert(Instance, "Instance must be provided.")
            assert(
                typeof(Instance) == "Instance" and Instance:IsA("GuiBase2d"),
                "Instance must inherit from GuiBase2d."
            )

            if Passthrough.Instance then
                Passthrough.Instance.Parent = nil
            end

            Passthrough.Instance = Instance
            Passthrough.Instance.Parent = Holder
        end

        function Passthrough:SetVisible(Visible: boolean)
            Passthrough.Visible = Visible

            Holder.Visible = Passthrough.Visible
            QueueResize(Groupbox)
        end

        Passthrough.Holder = Holder
        table.insert(Groupbox.Elements, Passthrough)

        Options[Idx] = Passthrough

        function Passthrough:Destroy()
            Passthrough.Destroyed = true

            if Passthrough.Connections then
                for _, Connection in Passthrough.Connections do
                    Connection:Disconnect()
                end
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Passthrough)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)
            Options[Idx] = nil
        end

        return Passthrough
    end

    function Funcs:AddDependencyBox()
        if self.Destroyed then return nil end

        local Groupbox = self
        local Container = Groupbox.Container

        local DepboxContainer
        local DepboxList

        do
            DepboxContainer = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Visible = false,
                Parent = Container,
            })

            DepboxList = New("UIListLayout", {
                Padding = UDim.new(0, 8),
                Parent = DepboxContainer,
            })
        end

        local Depbox = {
            Connections = {},
            Destroyed = false,

            Visible = false,
            Dependencies = {},

            Holder = DepboxContainer,
            Container = DepboxContainer,

            Elements = {},
            DependencyBoxes = {}
        }

        function Depbox:Resize()
            DepboxContainer.Size = UDim2.new(1, 0, 0, DepboxList.AbsoluteContentSize.Y / Library.DPIScale)
            QueueResize(Groupbox)
        end

        function Depbox:Update(CancelSearch)
            for _, Dependency in Depbox.Dependencies do
                local Element = Dependency[1]
                local Value = Dependency[2]

                if Element.Disabled then
                    DepboxContainer.Visible = false
                    Depbox.Visible = false
                    return
                end

                if Element.Type == "Toggle" and Element.Value ~= Value then
                    DepboxContainer.Visible = false
                    Depbox.Visible = false
                    return
                elseif Element.Type == "Dropdown" then
                    if typeof(Element.Value) == "table" then
                        if not Element.Value[Value] then
                            DepboxContainer.Visible = false
                            Depbox.Visible = false
                            return
                        end
                    else
                        if Element.Value ~= Value then
                            DepboxContainer.Visible = false
                            Depbox.Visible = false
                            return
                        end
                    end
                end
            end

            Depbox.Visible = true
            DepboxContainer.Visible = true
            if not Library.Searching then
                QueueResize(Depbox)
            elseif not CancelSearch then
                QueueSearchUpdate()
            end
        end

        table.insert(Depbox.Connections, DepboxList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            if not Depbox.Visible then
                return
            end

            QueueResize(Depbox)
        end))

        function Depbox:SetupDependencies(Dependencies)
            for _, Dependency in Dependencies do
                assert(typeof(Dependency) == "table", "Dependency should be a table.")
                assert(Dependency[1] ~= nil, "Dependency is missing element.")
                assert(Dependency[2] ~= nil, "Dependency is missing expected value.")
            end

            Depbox.Dependencies = Dependencies
            Depbox:Update()
        end

        table.insert(Depbox.Connections, DepboxContainer:GetPropertyChangedSignal("Visible"):Connect(function()
            QueueResize(Depbox)
        end))

        setmetatable(Depbox, BaseGroupbox)

        table.insert(Groupbox.DependencyBoxes, Depbox)
        table.insert(Library.DependencyBoxes, Depbox)

        function Depbox:Destroy()
            Depbox.Destroyed = true

            if Depbox.Connections then
                for _, Connection in Depbox.Connections do
                    Connection:Disconnect()
                end
            end

            for _, Element in Depbox.Elements do
                if Element.Destroy then
                    Element:Destroy()
                end
            end

            for _, SubDepbox in Depbox.DependencyBoxes do
                if SubDepbox.Destroy then
                    SubDepbox:Destroy()
                end
            end

            if DepboxContainer then
                DepboxContainer:Destroy()
            end

            local ElemIdx = table.find(Groupbox.DependencyBoxes, Depbox)
            if ElemIdx then
                table.remove(Groupbox.DependencyBoxes, ElemIdx)
            end

            local LibIdx = table.find(Library.DependencyBoxes, Depbox)
            if LibIdx then
                table.remove(Library.DependencyBoxes, LibIdx)
            end
        end

        return Depbox
    end

    function Funcs:AddDependencyGroupbox()
        if self.Destroyed then return nil end

        local Groupbox = self
        local Tab = Groupbox.Tab
        local BoxHolder = Groupbox.BoxHolder

        local DepGroupboxContainer
        local DepGroupboxList

        do
            DepGroupboxContainer = New("Frame", {
                BackgroundColor3 = "BackgroundColor",
                Size = UDim2.fromScale(1, 0),
                Visible = false,
                Parent = BoxHolder,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius),
                    Parent = DepGroupboxContainer,
                })
            )
            Library:AddOutline(DepGroupboxContainer)

            DepGroupboxList = New("UIListLayout", {
                Padding = UDim.new(0, 8),
                Parent = DepGroupboxContainer,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 7),
                PaddingLeft = UDim.new(0, 7),
                PaddingRight = UDim.new(0, 7),
                PaddingTop = UDim.new(0, 7),
                Parent = DepGroupboxContainer,
            })
        end

        local DepGroupbox = {
            Connections = {},
            Destroyed = false,

            Visible = false,
            Dependencies = {},

            BoxHolder = BoxHolder,
            Holder = DepGroupboxContainer,
            Container = DepGroupboxContainer,

            Tab = Tab,
            Elements = {},
            DependencyBoxes = {},
        }

        function DepGroupbox:Resize()
            DepGroupboxContainer.Size = UDim2.new(1, 0, 0, (DepGroupboxList.AbsoluteContentSize.Y / Library.DPIScale) + 18)
            if Groupbox.RefreshBoxHolderLayout then
                Groupbox.RefreshBoxHolderLayout()
            end
        end

        function DepGroupbox:Update(CancelSearch)
            for _, Dependency in DepGroupbox.Dependencies do
                local Element = Dependency[1]
                local Value = Dependency[2]

                if Element.Disabled then
                    DepGroupboxContainer.Visible = false
                    DepGroupbox.Visible = false
                    return
                end

                if Element.Type == "Toggle" and Element.Value ~= Value then
                    DepGroupboxContainer.Visible = false
                    DepGroupbox.Visible = false
                    return
                elseif Element.Type == "Dropdown" then
                    if typeof(Element.Value) == "table" then
                        if not Element.Value[Value] then
                            DepGroupboxContainer.Visible = false
                            DepGroupbox.Visible = false
                            return
                        end
                    else
                        if Element.Value ~= Value then
                            DepGroupboxContainer.Visible = false
                            DepGroupbox.Visible = false
                            return
                        end
                    end
                end
            end

            DepGroupbox.Visible = true
            if not Library.Searching then
                DepGroupboxContainer.Visible = true
                DepGroupbox:Resize()
            elseif not CancelSearch then
                QueueSearchUpdate()
            end
        end

        function DepGroupbox:SetupDependencies(Dependencies)
            for _, Dependency in Dependencies do
                assert(typeof(Dependency) == "table", "Dependency should be a table.")
                assert(Dependency[1] ~= nil, "Dependency is missing element.")
                assert(Dependency[2] ~= nil, "Dependency is missing expected value.")
            end

            DepGroupbox.Dependencies = Dependencies
            DepGroupbox:Update()
        end

        setmetatable(DepGroupbox, BaseGroupbox)

        table.insert(Tab.DependencyGroupboxes, DepGroupbox)
        table.insert(Library.DependencyBoxes, DepGroupbox :: any)

        function DepGroupbox:Destroy()
            DepGroupbox.Destroyed = true

            if DepGroupbox.Connections then
                for _, Connection in DepGroupbox.Connections do
                    Connection:Disconnect()
                end
            end

            for _, Element in DepGroupbox.Elements do
                if Element.Destroy then
                    Element:Destroy()
                end
            end

            for _, SubDepbox in DepGroupbox.DependencyBoxes do
                if SubDepbox.Destroy then
                    SubDepbox:Destroy()
                end
            end

            if DepGroupboxContainer then
                DepGroupboxContainer:Destroy()
            end

            local ElemIdx = table.find(Tab.DependencyGroupboxes, DepGroupbox)
            if ElemIdx then
                table.remove(Tab.DependencyGroupboxes, ElemIdx)
            end

            local LibIdx = table.find(Library.DependencyBoxes, DepGroupbox)
            if LibIdx then
                table.remove(Library.DependencyBoxes, LibIdx)
            end
        end

        return DepGroupbox
    end

    BaseGroupbox.__index = Funcs
    BaseGroupbox.__namecall = function(_, Key, ...)
        return Funcs[Key](...)
    end
end

function Library:SetFont(FontFace)
    if typeof(FontFace) == "EnumItem" then
        FontFace = Font.fromEnum(FontFace :: any)
    end

    Library.Scheme.Font = FontFace
    Library:UpdateColorsUsingRegistry()

    for _, Label in Labels do
        if Label.DoesWrap then
            Label:Display()
            Label.Parent:Resize()
        end
    end

    if Library.Window and Library.Window.RefreshTitleSize then
        Library.Window:RefreshTitleSize()
    end
end

function Library:SetBackgroundImage(Image: string | number)
    assert(typeof(Image) == "string" or typeof(Image) == "number", "Expected string/number got " .. typeof(Image))

    Library.Scheme.BackgroundImage = Image
    if Library.Window then
        Library.Window:SetBackgroundImage(Image)
    end

    Library:UpdateColorsUsingRegistry()
end

local function GetNotifySide(): (boolean, boolean)
    local Side = tostring(Library.NotifySide):lower()
    return Side:find("left") ~= nil, Side:find("bottom") ~= nil
end

function Library:UpdateNotificationPositions(Snap: boolean?)
    local IsLeft, IsBottom = GetNotifySide()
    local XScale, YScale, YSign = IsLeft and 0 or 1, IsBottom and 1 or 0, IsBottom and -1 or 1
    local RunningY = 0

    for _, FakeBackground in NotifyOrder do
        local Data = Library.Notifications[FakeBackground]
        if not (Data and FakeBackground.Parent) then continue end

        local Target = UDim2.new(XScale, 0, YScale, RunningY * YSign)
        if Snap or not Data.PositionInitialized then
            FakeBackground.Position = Target
            Data.PositionInitialized = true

        elseif FakeBackground.Position ~= Target then
            TweenService:Create(FakeBackground, Library.NotifyTweenInfo, {
                Position = Target,
            }):Play()
        end

        RunningY = RunningY + FakeBackground.AbsoluteSize.Y / Library.DPIScale + 8
    end
end

function Library:SetNotifySide(Side: "Left" | "Right" | "TopLeft" | "TopRight" | "BottomLeft" | "BottomRight" | string)
    Library.NotifySide = Side

    local IsLeft, IsBottom = GetNotifySide()
    local Anchor = Vector2.new(IsLeft and 0 or 1, IsBottom and 1 or 0)
    NotificationArea.AnchorPoint = Anchor
    NotificationArea.Position = UDim2.new(Anchor.X, IsLeft and 6 or -6, Anchor.Y, IsBottom and -6 or 6)

    for FakeBackground in Library.Notifications do
        if not (FakeBackground and FakeBackground.Parent) then continue end
        FakeBackground.AnchorPoint = Anchor
    end

    if Library.UpdateNotificationPositions then
        Library:UpdateNotificationPositions(true)
    end
end

function Library:Notify(...)
    local Data = {}
    local Info = select(1, ...)

    if typeof(Info) == "table" then
        Data.Title = tostring(Info.Title)
        Data.TitleColor = Info.TitleColor

        Data.Description = tostring(Info.Description)
        Data.DescriptionColor = Info.DescriptionColor

        Data.Time = Info.Time or 5
        Data.SoundId = Info.SoundId
        Data.Steps = Info.Steps
        Data.Persist = Info.Persist

        Data.Callback = typeof(Info.Callback) == "function" and Info.Callback or nil
        Data.Closable = Info.Closable == true

        Data.Icon = Info.Icon
        Data.BigIcon = Info.BigIcon
        Data.IconColor = Info.IconColor

        Data.Volume = tonumber(Info.Volume) or 3
    else
        Data.Description = tostring(Info)
        Data.Time = select(2, ...) or 5
        Data.SoundId = select(3, ...)
        Data.Volume = select(4, ...) or 3
    end
    Data.Destroyed = false

    local DeletedInstance = false
    local DeleteConnection = nil
    if typeof(Data.Time) == "Instance" then
        DeleteConnection = Data.Time.Destroying:Connect(function()
            DeletedInstance = true

            DeleteConnection:Disconnect()
            DeleteConnection = nil
        end)
    end

    local IsLeft, IsBottom = GetNotifySide()
    local FakeBackground = New("Frame", {
        AnchorPoint = Vector2.new(IsLeft and 0 or 1, IsBottom and 1 or 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(0, 0),
        Visible = false,
        Parent = NotificationArea,
    })

    local Holder = New("Frame", {
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = "MainColor",
        Position = IsLeft and UDim2.new(-1, -8, 0, 0) or UDim2.new(1, 8, 0, 0),
        Size = UDim2.new(1, 0, 0, 0),
        ZIndex = 5,
        Parent = FakeBackground,
    })
    table.insert(
        Library.Corners,
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Holder,
        })
    )
    Library:AddOutline(Holder)

    local ContentHolder = New("Frame", {
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 0),
        Parent = Holder,
    })
    New("UIListLayout", {
        Padding = UDim.new(0, 4),
        Parent = ContentHolder,
    })
    New("UIPadding", {
        PaddingBottom = UDim.new(0, 8),
        PaddingLeft = UDim.new(0, 8),
        PaddingRight = UDim.new(0, 8),
        PaddingTop = UDim.new(0, 8),
        Parent = ContentHolder,
    })

    local CloseButton
    if Data.Closable then
        CloseButton = Library:CreateIcon(CloseIcon, {
            AnchorPoint = Vector2.new(1, 0),
            ImageColor3 = "FontColor",
            ImageTransparency = 0.5,
            Position = UDim2.new(1, -8, 0, 8),
            Size = UDim2.fromOffset(14, 14),
            ZIndex = 6,
            Parent = Holder,
        }, true)

        CloseButton.MouseEnter:Connect(function()
            TweenIcon(CloseButton, { ImageTransparency = 0 })
        end)
        CloseButton.MouseLeave:Connect(function()
            TweenIcon(CloseButton, { ImageTransparency = 0.5 })
        end)
        CloseButton.MouseButton1Click:Connect(function()
            Data:Destroy("user")
        end)
    end

    local ContentContainer = New("Frame", {
        BackgroundTransparency = 1,
        AutomaticSize = Enum.AutomaticSize.XY,
        Size = UDim2.fromOffset(0, 0),
        Parent = ContentHolder,
    })

    if Data.BigIcon then
        New("UIListLayout", {
            Padding = UDim.new(0, 8),
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Parent = ContentContainer,
        })
    end

    local BigIconLabel
    if Data.BigIcon then
        local ParsedIcon = Library:GetCustomIcon(Data.BigIcon)
        if ParsedIcon then
            BigIconLabel = Library:CreateIcon(ParsedIcon, {
                Size = UDim2.fromOffset(24, 24),
                ImageColor3 = Data.IconColor or "AccentColor",
                Parent = ContentContainer,
            })
        end
    end

    local TextContainer = New("Frame", {
        BackgroundTransparency = 1,
        AutomaticSize = Enum.AutomaticSize.XY,
        Size = UDim2.fromOffset(0, 0),
        Parent = ContentContainer,
    })
    New("UIListLayout", {
        Padding = UDim.new(0, 4),
        Parent = TextContainer,
    })

    local TitleContainer
    if Data.Title then
        TitleContainer = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromOffset(0, 0),
            Parent = TextContainer,
        })
    end

    local IconLabel
    if Data.Icon and TitleContainer then
        local ParsedIcon = Library:GetCustomIcon(Data.Icon)
        if ParsedIcon then
            IconLabel = Library:CreateIcon(ParsedIcon, {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 0, 0.5, 1),
                Size = UDim2.fromOffset(15, 15),
                ImageColor3 = Data.IconColor or "FontColor",
                Parent = TitleContainer,
            })
        end
    end

    local Title
    local Desc
    local TitleX = 0
    local DescX = 0

    local TimerFill

    if Data.Title then
        Title = New("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.None,
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, (IconLabel and 21 or 0), 0.5, 0),
            Size = UDim2.fromScale(0, 0),
            Text = Data.Title,
            TextColor3 = Data.TitleColor or "FontColor",
            TextSize = 15,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            TextWrapped = true,
            Parent = TitleContainer,
        })
    end

    if Data.Description then
        Desc = New("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.None,
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(0, 0),
            Text = Data.Description,
            TextColor3 = Data.DescriptionColor or "FontColor",
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true,
            Parent = TextContainer,
        })
    end

    function Data:Resize()
        local ExtraWidth = BigIconLabel and 32 or 0
        local IconWidth = IconLabel and 21 or 0
        local CloseWidth = Data.Closable and 20 or 0
        local MaxTextWidth = math.max(
            40,
            (NotificationArea.AbsoluteSize.X / Library.DPIScale) - 24 - ExtraWidth - CloseWidth
        )

        if Title then
            local X, Y = Library:GetTextBounds(Title.Text, Title.FontFace, Title.TextSize, MaxTextWidth - IconWidth)
            Title.Size = UDim2.fromOffset(X, Y)
            TitleX = X + IconWidth
            TitleContainer.Size = UDim2.fromOffset(TitleX, math.max(Y, IconLabel and 16 or 0))
        end

        if Desc then
            local X, Y = Library:GetTextBounds(Desc.Text, Desc.FontFace, Desc.TextSize, MaxTextWidth)
            Desc.Size = UDim2.fromOffset(X, Y)
            DescX = X
        end

        FakeBackground.Size = UDim2.fromOffset(math.max(TitleX, DescX) + 24 + ExtraWidth + CloseWidth, 0)

        if Library.Notifications[FakeBackground] then
            task.defer(function()
                if Data.Destroyed or not FakeBackground.Parent then
                    return
                end

                if FakeBackground.AbsoluteSize.Y <= 0 then
                    task.defer(function()
                        if Data.Destroyed or not FakeBackground.Parent then
                            return
                        end

                        Library:UpdateNotificationPositions(true)
                    end)
                    return
                end

                Library:UpdateNotificationPositions(true)
            end)
        end
    end

    function Data:ChangeTitle(Text)
        if Title then
            Data.Title = tostring(Text)
            Title.Text = Data.Title
            Data:Resize()
        end
    end

    function Data:ChangeDescription(Text)
        if Desc then
            Data.Description = tostring(Text)
            Desc.Text = Data.Description
            Data:Resize()
        end
    end

    function Data:ChangeStep(NewStep)
        if TimerFill and Data.Steps then
            NewStep = math.clamp(NewStep or 0, 0, Data.Steps)
            TimerFill.Size = UDim2.fromScale(NewStep / Data.Steps, 1)
        end
    end

    function Data:Destroy(Reason)
        if Data.Destroyed then
            return
        end

        Reason = Reason or "script"
        Data.Destroyed = true

        if Data.Callback then
            pcall(Data.Callback, Reason)
        end

        if typeof(Data.Time) == "Instance" then
            pcall(Data.Time.Destroy, Data.Time)
        end

        if DeleteConnection then
            DeleteConnection:Disconnect()
        end

        if FakeBackground then
            local Idx = table.find(NotifyOrder, FakeBackground)
            if Idx then
                table.remove(NotifyOrder, Idx)
            end
        end

        Library:UpdateNotificationPositions()

        TweenService
            :Create(Holder, Library.NotifyTweenInfo, {
                Position = GetNotifySide() and UDim2.new(-1, -8, 0, -2) or UDim2.new(1, 8, 0, -2),
            })
            :Play()

        task.delay(Library.NotifyTweenInfo.Time, function()
            Library.Notifications[FakeBackground] = nil
            FakeBackground:Destroy()
        end)
    end

    local TimerHolder = New("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 7),
        Visible = (Data.Persist ~= true and typeof(Data.Time) ~= "Instance") or typeof(Data.Steps) == "number",
        Parent = ContentHolder,
    })
    local TimerBar = New("Frame", {
        BackgroundColor3 = "BackgroundColor",
        BorderColor3 = "OutlineColor",
        BorderSizePixel = 1,
        Position = UDim2.fromOffset(0, 3),
        Size = UDim2.new(1, 0, 0, 2),
        Parent = TimerHolder,
    })
    TimerFill = New("Frame", {
        BackgroundColor3 = "AccentColor",
        Size = UDim2.fromScale(1, 1),
        Parent = TimerBar,
    })

    if typeof(Data.Time) == "Instance" then
        TimerFill.Size = UDim2.fromScale(0, 1)
    end
    if Data.SoundId then
        local SoundId = Data.SoundId
        if typeof(SoundId) == "number" then
            SoundId = string.format("rbxassetid://%d", SoundId)
        end

        New("Sound", {
            SoundId = SoundId,
            Volume = tonumber(Data.Volume) or 3,
            PlayOnRemove = true,
            Parent = SoundService,
        }):Destroy()
    end

    Data.Holder = Holder

    table.insert(NotifyOrder, FakeBackground)
    Library.Notifications[FakeBackground] = Data

    Data:Resize()

    FakeBackground.Visible = true
    TweenService:Create(Holder, Library.NotifyTweenInfo, {
        Position = UDim2.fromOffset(0, 0),
    }):Play()

    task.defer(function()
        if not Data.Destroyed then
            Library:UpdateNotificationPositions(true)
        end
    end)

    task.delay(Library.NotifyTweenInfo.Time, function()
        if Data.Persist then
            return
        elseif typeof(Data.Time) == "Instance" then
            repeat
                task.wait()
            until DeletedInstance or Data.Destroyed
        else
            TweenService
                :Create(TimerFill, TweenInfo.new(Data.Time, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut), {
                    Size = UDim2.fromScale(0, 1),
                })
                :Play()
            task.wait(Data.Time)
        end

        Data:Destroy("timer")
    end)

    return Data
end

function Library:CreateWindow(WindowInfo)
    WindowInfo = Library:Validate(WindowInfo, Templates.Window)
    local ViewportSize: Vector2 = workspace.CurrentCamera.ViewportSize
    if RunService:IsStudio() and ViewportSize.X <= 5 and ViewportSize.Y <= 5 then
        repeat
            ViewportSize = workspace.CurrentCamera.ViewportSize
            task.wait()
        until ViewportSize.X > 5 and ViewportSize.Y > 5
    end

    local MaxX = ViewportSize.X - 64
    local MaxY = ViewportSize.Y - 64

    Library.OriginalMinSize =
        Vector2.new(math.min(Library.OriginalMinSize.X, MaxX), math.min(Library.OriginalMinSize.Y, MaxY))
    Library.MinSize = Vector2.new(math.min(WindowInfo.MinContainerWidth, MaxX), Library.OriginalMinSize.Y)

    WindowInfo.Size = UDim2.fromOffset(
        math.clamp(WindowInfo.Size.X.Offset, Library.MinSize.X, MaxX),
        math.clamp(WindowInfo.Size.Y.Offset, Library.MinSize.Y, MaxY)
    )
    if typeof(WindowInfo.Font) == "EnumItem" then
        WindowInfo.Font = Font.fromEnum(WindowInfo.Font :: any)
    end
    WindowInfo.CornerRadius = math.min(WindowInfo.CornerRadius, 20)

    local TabButtonsStyle = WindowInfo.TabButtonsStyle

    --// Old Naming \\--
    if WindowInfo.Compact ~= nil then
        WindowInfo.SidebarCompacted = WindowInfo.Compact
    end
    if WindowInfo.SidebarMinWidth ~= nil then
        WindowInfo.MinSidebarWidth = WindowInfo.SidebarMinWidth
    end
    WindowInfo.MinSidebarWidth = math.max(64 + TabButtonsStyle.Padding * 2, WindowInfo.MinSidebarWidth)
    WindowInfo.SidebarCompactWidth = math.max(40 + TabButtonsStyle.Padding * 2, WindowInfo.SidebarCompactWidth)
    WindowInfo.SidebarCollapseThreshold = math.clamp(WindowInfo.SidebarCollapseThreshold, 0.1, 0.9)
    WindowInfo.CompactWidthActivation = math.max(40 + TabButtonsStyle.Padding * 2, WindowInfo.CompactWidthActivation)
    WindowInfo.SnapDistance = math.max(0, WindowInfo.SnapDistance)
    WindowInfo.SnapMargin = math.max(0, WindowInfo.SnapMargin)

    Library.CornerRadius = WindowInfo.CornerRadius
    Library:SetNotifySide(WindowInfo.NotifySide)
    Library.ShowCustomCursor = WindowInfo.ShowCustomCursor
    Library.Scheme.Font = WindowInfo.Font
    Library.ToggleKeybind = WindowInfo.ToggleKeybind
    Library.GlobalSearch = WindowInfo.GlobalSearch

    Library.Animations = WindowInfo.Animations
    Library.TabTransitionInfo = TweenInfo.new(
        math.max(0, WindowInfo.TabTransitionTime or 0.22),
        Enum.EasingStyle.Quad,
        Enum.EasingDirection.Out
    )
    Library.TabSwipeOffset = math.max(1, WindowInfo.TabSwipeOffset or 26)
    Library.TabSwipeFrom = WindowInfo.TabSwipeFrom or "right"

    local IsDefaultSearchbarSize = WindowInfo.SearchbarSize == UDim2.fromScale(1, 1)
    local MainFrame
    local DividerLine
    local TitleHolder
    local WindowTitle
    local WindowIcon
    local RightWrapper
    local SearchBox
    local CurrentTabInfo
    local CurrentTabLabel
    local CurrentTabDescription
    local ResizeButton
    local Tabs
    local Container
    local BackgroundImage
    local HasBackgroundImage = false
    local BottomBackground
    local BottomBackgroundCorner
    local FooterLabel
    local TopBar
    local WindowSnapConfig = {
        Enabled = WindowInfo.Snapping,
        Distance = WindowInfo.SnapDistance,
        Margin = WindowInfo.SnapMargin,
        AvoidCoreGui = WindowInfo.SnapAvoidCoreGui,
    }

    local InitialLeftWidth = math.ceil(WindowInfo.Size.X.Offset * 0.3)
    local IsCompact = WindowInfo.SidebarCompacted
    local LastExpandedWidth = InitialLeftWidth
    local RefreshWindowTitleSize

    do
        local KeybindFrame, KeybindContainer, _, KeybindDivider, KeybindLabelPadding = Library:AddDraggableMenu("Keybinds")
        KeybindFrame.AnchorPoint = Vector2.new(0, 0.5)
        KeybindFrame.Position = UDim2.new(0, 6, 0.5, 0)
        KeybindFrame.Visible = false
        KeybindLabelPadding.PaddingRight = UDim.new(0, 34)

        local HeaderButtons = New("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            Position = UDim2.new(1, -8, 0, 17),
            Size = UDim2.fromOffset(0, 22),
            ZIndex = 2,
            Parent = KeybindFrame,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 4),
            Parent = HeaderButtons,
        })

        local SettingsButton = Library:CreateIcon(SettingsIcon, {
            ImageColor3 = "FontColor",
            LayoutOrder = 1,
            Size = UDim2.fromOffset(18, 18),
            Visible = false,
            ZIndex = 2,
            Parent = HeaderButtons,
        }, true)

        local CollapseButton = Library:CreateIcon(ArrowIcon, {
            ImageColor3 = "FontColor",
            LayoutOrder = 2,
            Rotation = 180,
            Size = UDim2.fromOffset(18, 18),
            ZIndex = 2,
            Parent = HeaderButtons,
        }, true)

        local SettingsFrame, SettingsContainer, _, _, SettingsLabelPadding = Library:AddDraggableMenu("Visible Keybinds")
        SettingsFrame.Visible = false
        SettingsLabelPadding.PaddingRight = UDim.new(0, 34)

        local CloseSettingsButton = Library:CreateIcon(CloseIcon, {
            AnchorPoint = Vector2.new(1, 0.5),
            ImageColor3 = "FontColor",
            Position = UDim2.new(1, -8, 0, 17),
            Size = UDim2.fromOffset(18, 18),
            ZIndex = 2,
            Parent = SettingsFrame,
        }, true)

        local KeybindMenu = {
            VisibilityControl = false,
            Collapsed = false,
            SettingsOpen = false,
            Frame = KeybindFrame,
            Container = KeybindContainer,
            SettingsFrame = SettingsFrame,
            SettingsContainer = SettingsContainer,
        }

        function KeybindMenu:RefreshSettings()
            for _, Child in SettingsContainer:GetChildren() do
                if Child:IsA("GuiObject") and not Child:IsA("UIListLayout") and not Child:IsA("UIPadding") then
                    Child:Destroy()
                end
            end

            for Idx, Option in Options do
                if Option.Type ~= "KeyPicker" or Option.NoUI == true then
                    continue
                end

                local Holder = New("TextButton", {
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 16),
                    Text = "",
                    Parent = SettingsContainer,
                })

                local Visible = Option.MenuVisible ~= false
                New("TextLabel", {
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundTransparency = 1,
                    Position = UDim2.fromOffset(22, 0),
                    Size = UDim2.fromScale(0, 1),
                    Text = ("[%s] %s (%s)"):format(
                        Option.DisplayValue or Option.Value or "None",
                        Option.Text or tostring(Idx),
                        Option.Mode or "Toggle"
                    ),
                    TextSize = 14,
                    TextTransparency = Visible and 0 or 0.5,
                    Parent = Holder,
                })

                local Checkbox = New("Frame", {
                    AnchorPoint = Vector2.new(0, 0.5),
                    BackgroundColor3 = "MainColor",
                    Position = UDim2.fromScale(0, 0.5),
                    Size = UDim2.fromOffset(14, 14),
                    Parent = Holder,
                })
                table.insert(
                    Library.Corners,
                    New("UICorner", {
                        CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                        Parent = Checkbox,
                    })
                )
                New("UIStroke", {
                    Color = "OutlineColor",
                    Parent = Checkbox,
                })

                Library:CreateIcon(CheckIcon, {
                    ImageColor3 = "FontColor",
                    ImageTransparency = Visible and 0 or 1,
                    Position = UDim2.fromOffset(2, 2),
                    Size = UDim2.new(1, -4, 1, -4),
                    Parent = Checkbox,
                })

                Holder.MouseButton1Click:Connect(function()
                    local Picker = Options[Idx]
                    if not (Picker and Picker.Type == "KeyPicker" and Picker.SetMenuVisibility) then
                        return
                    end

                    Picker:SetMenuVisibility(Picker.MenuVisible == false)
                end)
            end
        end

        function KeybindMenu:SetCollapsed(Collapsed: boolean)
            Collapsed = Collapsed == true
            KeybindMenu.Collapsed = Collapsed

            KeybindContainer.Visible = not Collapsed
            KeybindDivider.Visible = not Collapsed

            if Collapsed then
                local Width = math.max(160, KeybindFrame.AbsoluteSize.X / Library.DPIScale)
                KeybindFrame.AutomaticSize = Enum.AutomaticSize.None
                KeybindFrame.Size = UDim2.fromOffset(Width, 34)
                CollapseButton.Rotation = 0
            else
                KeybindFrame.AutomaticSize = Enum.AutomaticSize.XY
                KeybindFrame.Size = UDim2.fromOffset(0, 0)
                CollapseButton.Rotation = 180
            end
        end

        function KeybindMenu:ToggleCollapsed()
            KeybindMenu:SetCollapsed(not KeybindMenu.Collapsed)
        end

        function KeybindMenu:SetSettingsOpen(Open: boolean)
            Open = Open == true
            if Open and not KeybindMenu.VisibilityControl then
                return
            end

            KeybindMenu.SettingsOpen = Open
            SettingsFrame.Visible = Open

            if Open then
                KeybindMenu:RefreshSettings()

                local Bounds = Floats.AbsoluteSize
                local Pos = KeybindFrame.AbsolutePosition - Floats.AbsolutePosition
                local Size = KeybindFrame.AbsoluteSize
                local SettingsSize = SettingsFrame.AbsoluteSize

                local X = Pos.X + Size.X + 8
                if X + SettingsSize.X > Bounds.X then
                    X = Pos.X - SettingsSize.X - 8
                end

                SettingsFrame.Position = UDim2.fromOffset(
                    math.clamp(X, 0, math.max(0, Bounds.X - SettingsSize.X)),
                    math.clamp(Pos.Y, 0, math.max(0, Bounds.Y - SettingsSize.Y))
                )
            end
        end

        function KeybindMenu:ToggleSettings()
            KeybindMenu:SetSettingsOpen(not KeybindMenu.SettingsOpen)
        end

        function KeybindMenu:SetVisibilityControl(Enabled: boolean)
            Enabled = Enabled == true
            KeybindMenu.VisibilityControl = Enabled
            SettingsButton.Visible = Enabled
            KeybindLabelPadding.PaddingRight = UDim.new(0, Enabled and 56 or 34)

            if not Enabled then
                KeybindMenu:SetSettingsOpen(false)
            end
        end

        function KeybindMenu:Destroy()
            local DraggableIndex = table.find(Library.DraggableElements, SettingsFrame)
            if DraggableIndex then
                table.remove(Library.DraggableElements, DraggableIndex)
            end

            SettingsFrame:Destroy()
            KeybindMenu.SettingsFrame = nil
            KeybindMenu.SettingsContainer = nil
            KeybindMenu.SettingsOpen = false
            Library.KeybindMenu = nil
        end

        SettingsButton.MouseButton1Click:Connect(function()
            KeybindMenu:ToggleSettings()
        end)
        CollapseButton.MouseButton1Click:Connect(function()
            KeybindMenu:ToggleCollapsed()
        end)
        CloseSettingsButton.MouseButton1Click:Connect(function()
            KeybindMenu:SetSettingsOpen(false)
        end)

        Library.KeybindFrame = KeybindFrame
        Library.KeybindContainer = KeybindContainer
        Library.KeybindMenu = KeybindMenu

        MainFrame = New("TextButton", {
            BackgroundColor3 = function()
                return Library:GetBetterColor(Library.Scheme.BackgroundColor, -1)
            end,
            Name = "Main",
            Text = "",
            Position = WindowInfo.Position,
            Size = WindowInfo.Size,
            Visible = false,
            Parent = ScreenGui,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                Parent = MainFrame,
            })
        )
        table.insert(
            Library.Scales,
            New("UIScale", {
                Parent = MainFrame,
            })
        )
        Library:AddOutline(MainFrame)
        Library:MakeLine(MainFrame, {
            Position = UDim2.fromOffset(0, 48),
            Size = UDim2.new(1, 0, 0, 1),
        })

        DividerLine = New("Frame", {
            BackgroundColor3 = "OutlineColor",
            Position = UDim2.fromOffset(InitialLeftWidth, 0),
            Size = UDim2.new(0, 1, 1, -21),
            Parent = MainFrame,
            ZIndex = 2
        })

        local BackgroundIcon = Library:GetCustomIcon(WindowInfo.BackgroundImage)
        HasBackgroundImage = BackgroundIcon ~= nil
        BackgroundImage = New("ImageLabel", {
            Active = false,
            Position = UDim2.fromScale(0, 0),
            Size = UDim2.fromScale(1, 1),
            ScaleType = Enum.ScaleType.Stretch,
            ZIndex = Overlay.ZIndex + 1,
            BackgroundTransparency = 1,
            ImageTransparency = 0.75,
            Visible = false,
            Parent = ScreenGui,
        })
        FillInstance(ImageContent(BackgroundIcon), BackgroundImage)

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                Parent = BackgroundImage,
            })
        )

        Library:GiveSignal(RunService.RenderStepped:Connect(function()
            if not (BackgroundImage and MainFrame) then
                return
            end

            local ShouldShow = HasBackgroundImage and MainFrame.Visible
            BackgroundImage.Visible = ShouldShow

            if not ShouldShow then
                return
            end

            BackgroundImage.Position = UDim2.fromOffset(
                MainFrame.AbsolutePosition.X,
                MainFrame.AbsolutePosition.Y
            )
            BackgroundImage.Size = UDim2.fromOffset(
                MainFrame.AbsoluteSize.X,
                MainFrame.AbsoluteSize.Y
            )
        end))

        if WindowInfo.Center then
            MainFrame.Position = UDim2.new(0.5, -MainFrame.Size.X.Offset / 2, 0.5, -MainFrame.Size.Y.Offset / 2)
        end

        --// Top Bar \\-
        TopBar = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 48),
            Parent = MainFrame,
        })
        Library:MakeDraggable(MainFrame, TopBar, false, true, WindowSnapConfig)

        --// Title \\--
        TitleHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(0, InitialLeftWidth, 1, 0),
            Parent = TopBar,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 6),
            Parent = TitleHolder,
        })

        if WindowInfo.Icon then
            WindowIcon = Library:CreateIcon(Library:GetCustomIcon(WindowInfo.Icon), {
                Size = WindowInfo.IconSize,
                Parent = TitleHolder,
            })
        else
            WindowIcon = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = WindowInfo.IconSize,
                Text = WindowInfo.Title:sub(1, 1),
                TextScaled = true,
                Visible = false,
                Parent = TitleHolder,
            })
        end

        WindowTitle = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromOffset(0, 0),
            Text = WindowInfo.Title,
            TextSize = 20,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            Parent = TitleHolder,
        })

        RefreshWindowTitleSize = function()
            local IconWidth = 0
            if WindowIcon and WindowIcon.Visible then
                IconWidth = WindowIcon.Size.X.Offset + 6
            end

            local MaxWidth = math.max(0, (TitleHolder.AbsoluteSize.X / Library.DPIScale) - IconWidth - 12)
            local NaturalWidth = Library:GetTextBounds(WindowTitle.Text, Library.Scheme.Font, WindowTitle.TextSize)
            WindowTitle.Size = UDim2.new(0, math.min(NaturalWidth, MaxWidth), 1, 0)
        end
        RefreshWindowTitleSize()

        --// Top Right Bar \\--
        RightWrapper = New("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            BackgroundTransparency = 1,
            Position = UDim2.new(1, -49, 0.5, 0),
            Size = UDim2.new(1, -InitialLeftWidth - 57 - 1, 1, -16),
            Parent = TopBar,
        })

        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Left,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 8),
            Parent = RightWrapper,
        })

        CurrentTabInfo = New("Frame", {
            Size = UDim2.fromScale(WindowInfo.DisableSearch and 1 or 0.5, 1),
            Visible = false,
            BackgroundTransparency = 1,
            Parent = RightWrapper,
        })

        New("UIFlexItem", {
            FlexMode = Enum.UIFlexMode.Grow,
            Parent = CurrentTabInfo,
        })

        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Vertical,
            HorizontalAlignment = Enum.HorizontalAlignment.Left,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Parent = CurrentTabInfo,
        })

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 8),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 8),
            Parent = CurrentTabInfo,
        })

        CurrentTabLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = "",
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = CurrentTabInfo,
        })

        CurrentTabDescription = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = "",
            TextWrapped = true,
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTransparency = 0.5,
            Parent = CurrentTabInfo,
        })

        SearchBox = New("TextBox", {
            BackgroundColor3 = "MainColor",
            PlaceholderText = "Search",
            Size = WindowInfo.SearchbarSize,
            TextScaled = true,
            Visible = not (WindowInfo.DisableSearch or false),
            Parent = RightWrapper,
        })
        New("UIFlexItem", {
            FlexMode = Enum.UIFlexMode.Shrink,
            Parent = SearchBox,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                Parent = SearchBox,
            })
        )
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 8),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 8),
            Parent = SearchBox,
        })
        local SearchBoxStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = SearchBox,
        })

        Library:GiveSignal(SearchBox.Focused:Connect(function()
            Library.Registry[SearchBoxStroke].Color = "AccentColor"
            TweenService:Create(SearchBoxStroke, Library.TweenInfo, {
                Color = Library.Scheme.AccentColor,
            }):Play()
        end))

        Library:GiveSignal(SearchBox.FocusLost:Connect(function()
            Library.Registry[SearchBoxStroke].Color = "OutlineColor"
            TweenService:Create(SearchBoxStroke, Library.TweenInfo, {
                Color = Library.Scheme.OutlineColor,
            }):Play()
        end))

        local SearchIcon = Library:GetIcon("search")
        if SearchIcon then
            Library:CreateIcon(SearchIcon, {
                ImageColor3 = "FontColor",
                ImageTransparency = 0.5,
                Size = UDim2.fromScale(1, 1),
                SizeConstraint = Enum.SizeConstraint.RelativeYY,
                Parent = SearchBox,
            })
        end

        if MoveIcon then
            Library:CreateIcon(MoveIcon, {
                AnchorPoint = Vector2.new(1, 0.5),
                ImageColor3 = "OutlineColor",
                Position = UDim2.new(1, -10, 0.5, 0),
                Size = UDim2.fromOffset(28, 28),
                SizeConstraint = Enum.SizeConstraint.RelativeYY,
                Parent = TopBar,
            })
        end

        --// Bottom Bar \\--
        local BottomClip = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundTransparency = 1,
            ClipsDescendants = true,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 20),
            ZIndex = 3,
            Parent = MainFrame,
        })

        BottomBackground = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = function()
                return Library:GetBetterColor(Library.Scheme.BackgroundColor, 4)
            end,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, math.max(20, WindowInfo.CornerRadius * 2)),
            ZIndex = 3,
            Parent = BottomClip,
        })
        Library:MakeLine(MainFrame, {
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.new(0, 0, 1, -20),
            Size = UDim2.new(1, 0, 0, 1),
            ZIndex = 3,
        })

        local BottomBar = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundTransparency = 1,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 20),
            ZIndex = 4,
            Parent = MainFrame,
        })
        BottomBackgroundCorner = New("UICorner", {
            TopLeftRadius = UDim.new(0, 0),
            TopRightRadius = UDim.new(0, 0),
            BottomLeftRadius = UDim.new(0, WindowInfo.CornerRadius),
            BottomRightRadius = UDim.new(0, WindowInfo.CornerRadius),
            Parent = BottomBackground,
        })

        --// Footer \\-
        FooterLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Text = WindowInfo.Footer,
            TextSize = 14,
            TextTransparency = 0.5,
            Parent = BottomBar,
        })

        --// Resize Button \\--
        if WindowInfo.Resizable then
            ResizeButton = New("TextButton", {
                AnchorPoint = Vector2.new(1, 0),
                BackgroundTransparency = 1,
                Position = UDim2.new(1, -WindowInfo.CornerRadius / 4, 0, 0),
                Size = UDim2.fromScale(1, 1),
                SizeConstraint = Enum.SizeConstraint.RelativeYY,
                Text = "",
                Parent = BottomBar,
            })

            Library:MakeResizable(MainFrame, ResizeButton, function()
                for _, Tab in Library.Tabs do
                    Tab:Resize(true)
                end
            end)
        end

        Library:CreateIcon(ResizeIcon, {
            ImageColor3 = "FontColor",
            ImageTransparency = 0.5,
            Position = UDim2.fromOffset(2, 2),
            Size = UDim2.new(1, -4, 1, -4),
            Parent = ResizeButton,
        })

        --// Tabs \\--
        Tabs = New("ScrollingFrame", {
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = "BackgroundColor",
            CanvasSize = UDim2.fromScale(0, 0),
            Position = UDim2.fromOffset(0, 49),
            ScrollBarImageTransparency = 1,
            ScrollBarThickness = 0,
            Size = UDim2.new(0, InitialLeftWidth, 1, -70),
            Parent = MainFrame,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, TabButtonsStyle.Gap),
            Parent = Tabs,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, TabButtonsStyle.Padding),
            PaddingLeft = UDim.new(0, TabButtonsStyle.Padding),
            PaddingRight = UDim.new(0, TabButtonsStyle.Padding),
            PaddingTop = UDim.new(0, TabButtonsStyle.Padding),
            Parent = Tabs,
        })

        --// Container \\--
        Container = New("Frame", {
            AnchorPoint = Vector2.new(1, 0),
            BackgroundColor3 = function()
                return Library:GetBetterColor(Library.Scheme.BackgroundColor, 1)
            end,
            ClipsDescendants = true,
            Name = "Container",
            Position = UDim2.new(1, 0, 0, 49),
            Size = UDim2.new(1, -InitialLeftWidth - 1, 1, -70),
            Parent = MainFrame,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 0),
            PaddingLeft = UDim.new(0, 6),
            PaddingRight = UDim.new(0, 6),
            PaddingTop = UDim.new(0, 0),
            Parent = Container,
        })

        Library.WindowContainer = Container
    end

    --// Window Table \\--
    local Window = {}
    local Fading = false

    local function SetUICorner(UICorner, Corner, HalfValue)
        local Current = UICorner[Corner]
        if Current.Offset == 0 and Current.Scale == 0 then
            return
        end

        UICorner[Corner] = HalfValue
    end

    function Window:ChangeTitle(title)
        assert(typeof(title) == "string", "Expected string for title got: " .. typeof(title))

        WindowTitle.Text = title
        WindowInfo.Title = title
        RefreshWindowTitleSize()
    end

    function Window:RefreshTitleSize()
        RefreshWindowTitleSize()
    end

    function Window:SetBackgroundImage(Image: string)
        local ValidIcon = false

        if typeof(Image) == "string" then
            local BackgroundIcon = Library:GetCustomIcon(Image)

            if BackgroundIcon then
                ValidIcon = true

                FillInstance(ImageContent(BackgroundIcon), BackgroundImage)
            elseif Image:match("http://") or Image:match("https://") then
                local RawFileName = Image:match("(.+)%..+$")
                local _, Domain = Image:match("^(https?://)([^/]+)");

                if RawFileName and Domain then
                    local Extention = string.sub(Image, #RawFileName + 1, #Image)
                    local FileNamePos = RawFileName:gsub("\\", "/"):find("/[^/]*$")
                    local FileName = FileNamePos and Image:sub(FileNamePos + 1) or nil

                    if FileName then
                        ValidIcon = true

                        local AssetName = Domain .. FileName
                        if #AssetName > 255 then
                            local NewLength = 255 - #Domain - #Extention
                            if NewLength < 0 then
                                AssetName = Domain .. Extention
                            else
                                AssetName = Domain .. string.sub(FileName:sub(1, #FileName - #Extention), 1, NewLength) .. Extention
                            end
                        end

                        if CustomImageManagerAssets[FileName] == nil then
                            CustomImageManager.AddAsset(FileName, 0, Image)
                        else
                            CustomImageManager.DownloadAsset(FileName, true)
                        end

                        FillInstance(ImageContent({ Url = CustomImageManager.GetAsset(FileName) }), BackgroundImage)
                    end
                end
            end
        end

        if not ValidIcon then
            FillInstance(ImageContent(nil), BackgroundImage)
        end

        HasBackgroundImage = ValidIcon
        WindowInfo.BackgroundImage = Image
    end

    function Window:SetFooter(Footer: string)
        assert(typeof(Footer) == "string", "Expected string for footer got: " .. typeof(Footer))

        FooterLabel.Text = Footer
        WindowInfo.Footer = Footer
    end

    function Window:SetAlwaysOnTop(Enabled: boolean)
        WindowInfo.AlwaysOnTop = Enabled == true
        SetAlwaysOnTop(Library.ScreenGui, WindowInfo.AlwaysOnTop)
    end

    function Window:SetSnapping(Enabled: boolean, Distance: number?, Margin: number?, AvoidCoreGui: boolean?)
        WindowInfo.Snapping = Enabled == true
        WindowSnapConfig.Enabled = WindowInfo.Snapping

        if Distance then
            WindowInfo.SnapDistance = math.max(0, Distance)
            WindowSnapConfig.Distance = WindowInfo.SnapDistance
        end

        if Margin then
            WindowInfo.SnapMargin = math.max(0, Margin)
            WindowSnapConfig.Margin = WindowInfo.SnapMargin
        end

        if AvoidCoreGui ~= nil then
            WindowInfo.SnapAvoidCoreGui = AvoidCoreGui == true
            WindowSnapConfig.AvoidCoreGui = WindowInfo.SnapAvoidCoreGui
        end
    end

    function Window:SetCornerRadius(Radius: number)
        assert(typeof(Radius) == "number", "Expected number for Radius got: " .. typeof(Radius))
        Radius = math.min(Radius, 20)

        local RadiusHalf = UDim.new(0, Radius / 2)
        local RadiusUDim = UDim.new(0, Radius)
        local HalfCurrent = Library.CornerRadius / 2

        for _, UICorner in Library.Corners do
            if math.abs(UICorner.CornerRadius.Offset - HalfCurrent) < 0.001 then
                UICorner.CornerRadius = RadiusHalf
            else
                UICorner.CornerRadius = RadiusUDim
            end
        end

        for _, UICorner in Library.SpecificCorners do
            SetUICorner(UICorner, "TopRightRadius", RadiusHalf)
            SetUICorner(UICorner, "TopLeftRadius", RadiusHalf)
            SetUICorner(UICorner, "BottomRightRadius", RadiusHalf)
            SetUICorner(UICorner, "BottomLeftRadius", RadiusHalf)
        end

        Library.CornerRadius = Radius
        WindowInfo.CornerRadius = Radius

        if ResizeButton then
            ResizeButton.Position = UDim2.new(1, -Radius / 4, 0, 0)
        end
        if BottomBackgroundCorner then
            BottomBackground.Size = UDim2.new(1, 0, 0, math.max(20, Radius * 2))
            BottomBackgroundCorner.BottomLeftRadius = RadiusUDim
            BottomBackgroundCorner.BottomRightRadius = RadiusUDim
        end

        for _, Menu in Library.ContextMenus do
            if Menu.Destroyed then
                continue
            end

            if typeof(Menu.ActiveCallback) ~= "function" then
                continue
            end

            if not Menu.Active then
                local HolderActive = false
                for _, Other in Library.ContextMenus do
                    if Other == Menu then
                        continue
                    end

                    if Other.Active and Other.Holder == Menu.Holder then
                        HolderActive = true
                        break
                    end
                end

                if HolderActive then
                    continue
                end

                Menu.ActiveCallback(false)
                continue
            end

            Menu.ActiveCallback(true)
        end

        for _, Option in Options do
            if Option.Type == "Dropdown" and Option.RefreshPool then
                Option:RefreshPool()
            end
        end

        for _, Tab in Library.Tabs do
            if Tab.IsKeyTab then
                continue
            end

            for _, Tabbox in Tab.Tabboxes do
                Tabbox:UpdateCorners()
            end
        end
    end

    function Window:SetAnimations(Animations: { [string]: boolean }?, TabTransitionTime: number?, TabSwipeOffset: number?, TabSwipeFrom: ("left" | "right" | "top" | "bottom" | string)?)
        if typeof(Animations) == "table" then
            WindowInfo.Animations = Animations
            Library.Animations = Animations
        end

        if typeof(TabTransitionTime) == "number" then
            local TweenInfo = TweenInfo.new(
                math.max(0, TabTransitionTime or 0.22),
                Enum.EasingStyle.Quad,
                Enum.EasingDirection.Out
            )

            WindowInfo.TabTransitionInfo = TweenInfo
            Library.TabTransitionInfo = TweenInfo
        end

        if typeof(TabSwipeOffset) == "number" then
            TabSwipeOffset = math.max(1, TabSwipeOffset)

            WindowInfo.TabSwipeOffset = TabSwipeOffset
            Library.TabSwipeOffset = TabSwipeOffset
        end

        if typeof(TabSwipeFrom) == "string" then
            TabSwipeFrom = string.lower(TabSwipeFrom)

            WindowInfo.TabSwipeFrom = TabSwipeFrom
            Library.TabSwipeFrom = TabSwipeFrom
        end
    end

    local function ApplyCompact()
        IsCompact = Window:GetSidebarWidth() == WindowInfo.SidebarCompactWidth
        if WindowInfo.DisableCompactingSnap then
            IsCompact = Window:GetSidebarWidth() <= WindowInfo.CompactWidthActivation
        end

        WindowTitle.Visible = not IsCompact
        if not WindowInfo.Icon then
            WindowIcon.Visible = IsCompact
        end

        for _, Button in Library.TabButtons do
            if not Button.Icon then
                continue
            end

            Button.Label.Visible = not IsCompact
            Button.Padding.PaddingBottom = UDim.new(0, IsCompact and 6 or 11)
            Button.Padding.PaddingLeft = UDim.new(0, IsCompact and 6 or 12)
            Button.Padding.PaddingRight = UDim.new(0, IsCompact and 6 or 12)
            Button.Padding.PaddingTop = UDim.new(0, IsCompact and 6 or 11)
            Button.Icon.SizeConstraint = IsCompact and Enum.SizeConstraint.RelativeXY or Enum.SizeConstraint.RelativeYY
        end
    end

    function Window:IsSidebarCompacted()
        return IsCompact
    end

    function Window:SetCompact(State)
        Window:SetSidebarWidth(State and WindowInfo.SidebarCompactWidth or LastExpandedWidth)
    end

    function Window:GetSidebarWidth()
        return Tabs.Size.X.Offset
    end

    function Window:SetSidebarWidth(Width)
        Width = math.clamp(Width, 48, MainFrame.Size.X.Offset - WindowInfo.MinContainerWidth - 1)

        DividerLine.Position = UDim2.fromOffset(Width, 0)

        TitleHolder.Size = UDim2.new(0, Width, 1, 0)
        RightWrapper.Size = UDim2.new(1, -Width - 57 - 1, 1, -16)
        Tabs.Size = UDim2.new(0, Width, 1, -70)
        Container.Size = UDim2.new(1, -Width - 1, 1, -70)

        if WindowInfo.EnableCompacting then
            ApplyCompact()
        end

        RefreshWindowTitleSize()
        if not IsCompact then
            LastExpandedWidth = Width
        end
    end

    function Window:ShowTabInfo(Name, Description)
        CurrentTabLabel.Text = Name
        CurrentTabDescription.Text = Description or ""
        CurrentTabDescription.Visible = typeof(Description) == "string" and Description ~= ""

        if IsDefaultSearchbarSize then
            SearchBox.Size = UDim2.fromScale(0.5, 1)
        end
        CurrentTabInfo.Visible = true
    end

    function Window:HideTabInfo()
        CurrentTabInfo.Visible = false
        if IsDefaultSearchbarSize then
            SearchBox.Size = UDim2.fromScale(1, 1)
        end
    end

    local function CreateTab(ParentTab, ...)
        local Name = nil
        local Icon = nil
        local Description = nil
        local Tooltip = nil
        local Order = nil
        local HasSubTabs = false

        if select("#", ...) == 1 and typeof(...) == "table" then
            local Info = select(1, ...)
            Name = Info.Name or "Tab"
            Icon = Info.Icon
            Description = Info.Description
            Tooltip = Info.Tooltip
            Order = Info.Order
            HasSubTabs = Info.SubTabs == true and ParentTab == nil
        else
            Name = select(1, ...)
            Icon = select(2, ...)
            Description = select(3, ...)
            Order = select(4, ...)
        end

        if not tonumber(Order) then
            Order = if ParentTab then ParentTab.SubTabCount + 1 else #Tabs:GetChildren()
        end

        local TabKey = if ParentTab then ParentTab.Name .. "/" .. Name else Name

        local TabButton: TextButton
        local TabIndicator
        local TabStroke
        local TabLabel
        local TabIcon

        local TabContainer
        local TabLeft
        local TabRight

        local SubTabBar
        local SubTabHolder

        Icon = Library:GetCustomIcon(Icon)
        if ParentTab then
            TabButton = New("TextButton", {
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundColor3 = "MainColor",
                LayoutOrder = Order,
                Size = UDim2.fromScale(0, 1),
                Text = "",
                Parent = ParentTab.SubTabBar,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = TabButton,
                })
            )

            TabStroke = New("UIStroke", {
                Color = "OutlineColor",
                Parent = TabButton,
            })
            Library:AddToRegistry(TabStroke, {
                Color = function()
                    return if ParentTab.ActiveSubTab and ParentTab.ActiveSubTab.Button == TabButton then Library.Scheme.AccentColor else Library.Scheme.OutlineColor
                end,
            })

            New("UIPadding", {
                PaddingLeft = UDim.new(0, 8),
                PaddingRight = UDim.new(0, 8),
                Parent = TabButton,
            })
            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                Padding = UDim.new(0, 6),
                SortOrder = Enum.SortOrder.LayoutOrder,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Parent = TabButton,
            })

            if Icon then
                TabIcon = Library:CreateIcon(Icon, {
                    ImageColor3 = Icon.Custom and "WhiteColor" or "AccentColor",
                    ImageTransparency = 0.5,
                    LayoutOrder = 1,
                    Size = UDim2.fromOffset(16, 16),
                    Parent = TabButton,
                })
            end

            TabLabel = New("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                LayoutOrder = 2,
                Size = UDim2.fromOffset(0, 16),
                Text = Name,
                TextSize = 14,
                TextTransparency = 0.5,
                Parent = TabButton,
            })
        else
            TabButton = New("TextButton", {
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 40),
                Text = "",
                LayoutOrder = Order,
                Parent = Tabs,
            })
            New("UICorner", {
                CornerRadius = UDim.new(0, TabButtonsStyle.CornerRadius),
                Parent = TabButton,
            })

            if TabButtonsStyle.Indicator then
                TabIndicator = New("Frame", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    BackgroundColor3 = "AccentColor",
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, -2, 0.5, 0),
                    Size = UDim2.fromOffset(TabButtonsStyle.IndicatorWidth, TabButtonsStyle.IndicatorHeight),
                    Parent = TabButton,
                })

                New("UICorner", {
                    CornerRadius = UDim.new(1, 0),
                    Parent = TabIndicator,
                })
            end

            local ButtonHolder = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Parent = TabButton,
            })
            local ButtonPadding = New("UIPadding", {
                PaddingBottom = UDim.new(0, IsCompact and 6 or 11),
                PaddingLeft = UDim.new(0, IsCompact and 6 or 12),
                PaddingRight = UDim.new(0, IsCompact and 6 or 12),
                PaddingTop = UDim.new(0, IsCompact and 6 or 11),
                Parent = ButtonHolder,
            })
            TabLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(30, 0),
                Size = UDim2.new(1, -30, 1, 0),
                Text = Name,
                TextSize = 16,
                TextTransparency = 0.5,
                TextXAlignment = Enum.TextXAlignment.Left,
                Visible = not IsCompact,
                Parent = ButtonHolder,
            })

            if Icon then
                TabIcon = Library:CreateIcon(Icon, {
                    ImageColor3 = Icon.Custom and "WhiteColor" or "AccentColor",
                    ImageTransparency = 0.5,
                    Size = UDim2.fromScale(1, 1),
                    SizeConstraint = IsCompact and Enum.SizeConstraint.RelativeXY or Enum.SizeConstraint.RelativeYY,
                    Parent = ButtonHolder,
                })
            end

            table.insert(Library.TabButtons, {
                Label = TabLabel,
                Padding = ButtonPadding,
                Icon = TabIcon,
            })
        end

        --// Tab Container \\--
        TabContainer = New("Frame", {
            BackgroundTransparency = 1,
            Position = UDim2.fromScale(0, 0),
            Size = UDim2.fromScale(1, 1),
            Visible = false,
            Parent = if ParentTab then ParentTab.SubTabHolder else Container,
        })

        if HasSubTabs then
            SubTabBar = New("ScrollingFrame", {
                AutomaticCanvasSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                CanvasSize = UDim2.fromScale(0, 0),
                Position = UDim2.fromOffset(2, 5),
                ScrollBarThickness = 0,
                ScrollingDirection = Enum.ScrollingDirection.X,
                Size = UDim2.new(1, -4, 0, 30),
                Parent = TabContainer,
            })
            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                Padding = UDim.new(0, 8),
                SortOrder = Enum.SortOrder.LayoutOrder,
                Parent = SubTabBar,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 3),
                PaddingLeft = UDim.new(0, 1),
                PaddingRight = UDim.new(0, 1),
                PaddingTop = UDim.new(0, 3),
                Parent = SubTabBar,
            })

            Library:MakeLine(TabContainer, {
                Position = UDim2.fromOffset(-6, 40),
                Size = UDim2.new(1, 12, 0, 1),
            })

            SubTabHolder = New("Frame", {
                BackgroundTransparency = 1,
                ClipsDescendants = true,
                Position = UDim2.fromOffset(0, 41),
                Size = UDim2.new(1, 0, 1, -41),
                Parent = TabContainer,
            })
        else
            TabLeft = New("ScrollingFrame", {
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                CanvasSize = UDim2.fromScale(0, 0),
                ScrollBarImageTransparency = 1,
                ScrollBarThickness = 0,
                Size = UDim2.new(0.5, -3, 1, 0),
                Parent = TabContainer,
            })
            New("UIListLayout", {
                Padding = UDim.new(0, 2),
                Parent = TabLeft,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 2),
                PaddingLeft = UDim.new(0, 2),
                PaddingRight = UDim.new(0, 2),
                PaddingTop = UDim.new(0, 2),
                Parent = TabLeft,
            })
            do
                New("Frame", {
                    BackgroundTransparency = 1,
                    LayoutOrder = -1,
                    Parent = TabLeft,
                })
                New("Frame", {
                    BackgroundTransparency = 1,
                    LayoutOrder = 1,
                    Parent = TabLeft,
                })
            end

            TabRight = New("ScrollingFrame", {
                AnchorPoint = Vector2.new(1, 0),
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                CanvasSize = UDim2.fromScale(0, 0),
                Position = UDim2.fromScale(1, 0),
                ScrollBarImageTransparency = 1,
                ScrollBarThickness = 0,
                Size = UDim2.new(0.5, -3, 1, 0),
                Parent = TabContainer,
            })
            New("UIListLayout", {
                Padding = UDim.new(0, 2),
                Parent = TabRight,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 2),
                PaddingLeft = UDim.new(0, 2),
                PaddingRight = UDim.new(0, 2),
                PaddingTop = UDim.new(0, 2),
                Parent = TabRight,
            })
            do
                New("Frame", {
                    BackgroundTransparency = 1,
                    LayoutOrder = -1,
                    Parent = TabRight,
                })
                New("Frame", {
                    BackgroundTransparency = 1,
                    LayoutOrder = 1,
                    Parent = TabRight,
                })
            end
        end

        --// Tab Table \\--
        local Tab = {
            Name = Name,
            Description = Description,

            Tooltip = Tooltip,
            TooltipTable = nil,

            Connections = {},
            Destroyed = false,

            Window = Window,
            ParentTab = ParentTab,
            IsSubTab = ParentTab ~= nil,

            Button = TabButton,
            Container = TabContainer,
            Sides = {
                TabLeft,
                TabRight,
            },
            WarningBox = {
                IsNormal = false,
                LockSize = false,
                Visible = false,
                Title = "WARNING",
                Text = "",
            },

            Groupboxes = {},
            Tabboxes = {},
            DependencyGroupboxes = {},

            --// Sub Tabs \\--
            HasSubTabs = HasSubTabs,
            SubTabBar = SubTabBar,
            SubTabHolder = SubTabHolder,

            SubTabs = {},
            SubTabCount = 0,
            ActiveSubTab = nil,
            PreviousSubTab = nil,
        }

        --// Warning Box \\--
        local WarningBoxHolder = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(0, 7),
            Size = UDim2.fromScale(1, 0),
            Visible = false,
            Parent = TabContainer,
        })

        local WarningBox
        local WarningBoxOutline
        local WarningBoxShadowOutline
        local WarningBoxScrollingFrame
        local WarningTitle
        local WarningStroke
        local WarningText
        do
            WarningBox = New("Frame", {
                BackgroundColor3 = Color3.fromRGB(127, 0, 0),
                Position = UDim2.fromOffset(2, 0),
                Size = UDim2.new(1, -5, 0, 0),
                Parent = WarningBoxHolder,
            })
            Library:AddToRegistry(WarningBox, {
                BackgroundColor3 = function()
                    return Tab.WarningBox.IsNormal == true and Library.Scheme.BackgroundColor or Color3.fromRGB(127, 0, 0)
                end
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                    Parent = WarningBox,
                })
            )
            WarningBoxOutline, WarningBoxShadowOutline = Library:AddOutline(WarningBox)
            Library:AddToRegistry(WarningBoxOutline, {
                Color = function()
                    return Tab.WarningBox.IsNormal == true and Library.Scheme.OutlineColor or Color3.fromRGB(255, 50, 50)
                end
            })
            Library:AddToRegistry(WarningBoxShadowOutline, {
                Color = function()
                    return Tab.WarningBox.IsNormal == true and Library.Scheme.DarkColor or Color3.fromRGB(85, 0, 0)
                end
            })

            WarningBoxScrollingFrame = New("ScrollingFrame", {
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Size = UDim2.fromScale(1, 1),
                CanvasSize = UDim2.new(0, 0, 0, 0),
                ScrollBarThickness = 3,
                ScrollingDirection = Enum.ScrollingDirection.Y,
                Parent = WarningBox,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 4),
                PaddingLeft = UDim.new(0, 6),
                PaddingRight = UDim.new(0, 6),
                PaddingTop = UDim.new(0, 4),
                Parent = WarningBoxScrollingFrame,
            })

            WarningTitle = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, -4, 0, 14),
                Text = "",
                TextColor3 = Color3.fromRGB(255, 50, 50),
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = WarningBoxScrollingFrame,
            })
            Library:AddToRegistry(WarningTitle, {
                TextColor3 = function()
                    return Tab.WarningBox.IsNormal == true and Library.Scheme.FontColor or Color3.fromRGB(255, 50, 50)
                end
            })

            WarningStroke = New("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
                Color = Color3.fromRGB(169, 0, 0),
                LineJoinMode = Enum.LineJoinMode.Miter,
                Parent = WarningTitle,
            })
            Library:AddToRegistry(WarningStroke, {
                Color = function()
                    return Tab.WarningBox.IsNormal == true and Library.Scheme.OutlineColor or Color3.fromRGB(169, 0, 0)
                end
            })

            WarningText = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(0, 16),
                Size = UDim2.new(1, -4, 0, 0),
                Text = "",
                TextSize = 14,
                TextWrapped = true,
                Parent = WarningBoxScrollingFrame,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Top,
            })

            New("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
                Color = GetTextStrokeColor,
                LineJoinMode = Enum.LineJoinMode.Miter,
                Parent = WarningText,
            })
        end

        --// Tab Handlers \\--
        function Tab:UpdateWarningBox(Info)
            if HasSubTabs then
                error(string.format("Tab '%s' uses SubTabs, update the warning box of a subtab instead", Name))
            end

            if typeof(Info.IsNormal) == "boolean" then
                Tab.WarningBox.IsNormal = Info.IsNormal
            end
            if typeof(Info.LockSize) == "boolean" then
                Tab.WarningBox.LockSize = Info.LockSize
            end
            if typeof(Info.Visible) == "boolean" then
                Tab.WarningBox.Visible = Info.Visible
            end
            if typeof(Info.Title) == "string" then
                Tab.WarningBox.Title = Info.Title
            end
            if typeof(Info.Text) == "string" then
                Tab.WarningBox.Text = Info.Text
            end

            WarningBoxHolder.Visible = Tab.WarningBox.Visible
            WarningTitle.Text = Tab.WarningBox.Title
            WarningText.Text = Tab.WarningBox.Text
            Tab:Resize(true)

            WarningBox.BackgroundColor3 = Library.Registry[WarningBox].BackgroundColor3()
            WarningBoxShadowOutline.Color = Library.Registry[WarningBoxShadowOutline].Color()
            WarningBoxOutline.Color = Library.Registry[WarningBoxOutline].Color()
            WarningTitle.TextColor3 = Library.Registry[WarningTitle].TextColor3()
            WarningStroke.Color = Library.Registry[WarningStroke].Color()
        end

        function Tab:RefreshSides()
            if HasSubTabs then
                if Tab.ActiveSubTab then
                    Tab.ActiveSubTab:RefreshSides()
                end

                return
            end

            local Offset = WarningBoxHolder.Visible and WarningBox.Size.Y.Offset + 8 or 0
            local Width = TabContainer.AbsoluteSize.X / Library.DPIScale
            local LeftWidth = math.floor(Width / 2 - 3)

            TabLeft.Position = UDim2.fromOffset(0, Offset)
            TabLeft.Size = UDim2.new(0, LeftWidth, 1, -Offset)

            TabRight.Position = UDim2.new(1, 0, 0, Offset)
            TabRight.Size = UDim2.new(0, Width - LeftWidth - 6, 1, -Offset)
        end
        table.insert(Tab.Connections, TabContainer:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() Tab:RefreshSides() end))

        function Tab:Resize(ResizeWarningBox: boolean?)
            if ResizeWarningBox then
                local MaximumSize = math.floor((TabContainer.AbsoluteSize.Y / Library.DPIScale) / 3.25)
                local _, YText = Library:GetTextBounds(
                    WarningText.Text,
                    Library.Scheme.Font,
                    WarningText.TextSize,
                    WarningText.AbsoluteSize.X / Library.DPIScale
                )

                local YBox = 24 + YText
                if Tab.WarningBox.LockSize == true and YBox >= MaximumSize then
                    WarningBoxScrollingFrame.CanvasSize = UDim2.fromOffset(0, YBox)
                    YBox = MaximumSize
                else
                    WarningBoxScrollingFrame.CanvasSize = UDim2.fromOffset(0, 0)
                end

                WarningText.Size = UDim2.new(1, -4, 0, YText)
                WarningBox.Size = UDim2.new(1, -5, 0, YBox + 4)
            end

            Tab:RefreshSides()
        end

        local function AddTabbox(self, Info)
            Info = Library:Validate(Info, Templates.Tabbox)
            local ParentObj = self
            local IsNested = ParentObj.Type == "Groupbox" or ParentObj.Type == "SubTab"

            if typeof(Info.Side) == "string" then
                local lowerSide = string.lower(Info.Side)
                if not SideIndex[lowerSide] then
                    error(string.format("Invalid side: %s", Info.Side))
                end

                Info.Side = SideIndex[lowerSide]
            end

            local BoxHolder = New("Frame", {
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 0),
                Parent = if IsNested then ParentObj.Container else (Info.Side == 1 and TabLeft or TabRight),
            })
            New("UIListLayout", {
                Padding = UDim.new(0, 6),
                Parent = BoxHolder,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 4),
                PaddingTop = UDim.new(0, 4),
                Parent = BoxHolder,
            })

            local TabboxHolder
            local TabboxButtons

            do
                TabboxHolder = New("Frame", {
                    BackgroundColor3 = "BackgroundColor",
                    Size = UDim2.fromScale(1, 0),
                    Parent = BoxHolder,
                })
                table.insert(
                    Library.Corners,
                    New("UICorner", {
                        CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                        Parent = TabboxHolder,
                    })
                )
                Library:AddOutline(TabboxHolder)

                TabboxButtons = New("Frame", {
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 34),
                    Parent = TabboxHolder,
                })
                New("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalFlex = Enum.UIFlexAlignment.Fill,
                    Parent = TabboxButtons,
                })
            end

            local TotalTabs = 0
            local FirstTab
            local LastTab

            local Tabbox: any = {
                Type = "Tabbox",

                Connections = {},
                Destroyed = false,

                Visible = true,
                ActiveTab = nil,
                MaxHeight = Info.MaxHeight,

                BoxHolder = BoxHolder,
                Holder = TabboxHolder,
                Tabs = {},

                ParentBox = if IsNested then ParentObj else nil,
            }

            function Tabbox:UpdateCorners()
                for _, Tab in Tabbox.Tabs do
                    Tab:UpdateCorners()
                end
            end

            function Tabbox:Resize()
                if Tabbox.ActiveTab then
                    Tabbox.ActiveTab:Resize()
                end
            end

            function Tabbox:SetMaxHeight(MaxHeight: number?)
                if MaxHeight ~= nil then
                    assert(typeof(MaxHeight) == "number", "MaxHeight must be a number or nil")
                    assert(MaxHeight > 0, "MaxHeight must be higher than 0")
                end

                Tabbox.MaxHeight = MaxHeight
                Tabbox:Resize()
            end

            function Tabbox:AddTab(Name, IconName, MaxHeight)
                TotalTabs = TotalTabs + 1
                local TabIndex = TotalTabs

                LastTab = TabIndex
                if not FirstTab then
                    FirstTab = TabIndex
                end

                local IsNameEmpty = Name == nil or Trim(tostring(Name)) == ""
                local TabStoringIndex = IsNameEmpty and tostring(TabIndex) or Name

                local Button = New("TextButton", {
                    BackgroundColor3 = "MainColor",
                    BackgroundTransparency = 0,
                    Size = UDim2.fromOffset(0, 34),
                    Text = "",
                    Parent = TabboxButtons,
                })

                local ButtonCorner = New("UICorner", {
                    TopLeftRadius = UDim.new(0, WindowInfo.CornerRadius),
                    TopRightRadius = UDim.new(0, WindowInfo.CornerRadius),
                    BottomRightRadius = UDim.new(0, 0),
                    BottomLeftRadius = UDim.new(0, 0),
                    Parent = Button,
                }); table.insert(Library.SpecificCorners, ButtonCorner)

                local ButtonContent = New("Frame", {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundTransparency = 1,
                    Position = UDim2.fromScale(0.5, 0.5),
                    Size = UDim2.fromOffset(0, 16),
                    Parent = Button,
                })
                New("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalAlignment = Enum.HorizontalAlignment.Center,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    Padding = UDim.new(0, 8),
                    Parent = ButtonContent,
                })

                local ButtonIcon
                local BoxIcon = Library:GetCustomIcon(IconName)
                if BoxIcon then
                    ButtonIcon = Library:CreateIcon(BoxIcon, {
                        ImageColor3 = BoxIcon.Custom and "WhiteColor" or "AccentColor",
                        ImageTransparency = 0.5,
                        Size = IsNameEmpty and UDim2.fromOffset(16, 16) or UDim2.fromOffset(18, 18),
                        Parent = ButtonContent,
                    })
                end

                local ButtonLabel
                if not IsNameEmpty then
                    ButtonLabel = New("TextLabel", {
                        AutomaticSize = Enum.AutomaticSize.X,
                        BackgroundTransparency = 1,
                        Size = UDim2.fromOffset(0, 16),
                        Text = Name,
                        TextSize = 15,
                        TextTransparency = 0.5,
                        Parent = ButtonContent,
                    })
                end

                local Line = Library:MakeLine(Button, {
                    AnchorPoint = Vector2.new(0, 1),
                    Position = UDim2.new(0, 0, 1, 1),
                    Size = UDim2.new(1, 0, 0, 1),
                })

                local Container = New("ScrollingFrame", {
                    AutomaticCanvasSize = Enum.AutomaticSize.None,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    CanvasSize = UDim2.fromOffset(0, 0),
                    Position = UDim2.fromOffset(0, 35),
                    ScrollBarImageTransparency = 1,
                    ScrollBarThickness = 0,
                    ScrollingEnabled = false,
                    Size = UDim2.new(1, 0, 1, -35),
                    Visible = false,
                    Parent = TabboxHolder,
                })
                local List = New("UIListLayout", {
                    Padding = UDim.new(0, 8),
                    Parent = Container,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, 7),
                    PaddingLeft = UDim.new(0, 7),
                    PaddingRight = UDim.new(0, 7),
                    PaddingTop = UDim.new(0, 7),
                    Parent = Container,
                })

                local Tab = {
                    Type = "SubTab",
                    Name = Name,
                    MaxHeight = MaxHeight,

                    Connections = {},
                    Destroyed = false,

                    ButtonHolder = Button,
                    Container = Container,
                    ButtonCorner = ButtonCorner,

                    Tab = Tab,
                    Tabbox = Tabbox,

                    Elements = {},
                    DependencyBoxes = {},
                }

                function Tab:Show()
                    if Tabbox.ActiveTab then
                        Tabbox.ActiveTab:Hide()
                    end

                    Button.BackgroundTransparency = 1

                    if ButtonLabel then
                        ButtonLabel.TextTransparency = 0
                    end
                    if ButtonIcon then
                        SetIconProperties(ButtonIcon, { ImageTransparency = 0 })
                    end

                    Line.Visible = false

                    Container.Visible = true

                    Tabbox.ActiveTab = Tab
                    Tab:Resize()
                    Tabbox:RefreshPopOutPlaceholder()
                end

                function Tab:Hide()
                    Button.BackgroundTransparency = 0

                    if ButtonLabel then
                        ButtonLabel.TextTransparency = 0.5
                    end
                    if ButtonIcon then
                        SetIconProperties(ButtonIcon, { ImageTransparency = 0.5 })
                    end
                    Line.Visible = true
                    Container.Visible = false

                    Tabbox.ActiveTab = nil
                end

                function Tab:Resize()
                    if Tabbox.ActiveTab ~= Tab then
                        return
                    end

                    local ContentSize = (List.AbsoluteContentSize.Y / Library.DPIScale) + 14
                    local FrameSize = ContentSize
                    local TabMaxHeight = Tab.MaxHeight or Tabbox.MaxHeight
                    if Tabbox.PoppedOut then
                        FrameSize = math.min(ContentSize, GetPopOutBodyMaxHeight(Tabbox, 35))
                    elseif typeof(TabMaxHeight) == "number" then
                        FrameSize = math.min(ContentSize, math.max(TabMaxHeight - 35, 0))
                    end

                    local NeedsScroll = ContentSize > FrameSize + 1
                    Container.CanvasSize = UDim2.fromOffset(0, if NeedsScroll then ContentSize else 0)
                    Container.ScrollingEnabled = NeedsScroll
                    TabboxHolder.Size = UDim2.new(1, 0, 0, FrameSize + 35)

                    if IsNested then
                        ParentObj:Resize()
                    end
                end

                function Tab:SetMaxHeight(NewMaxHeight: number?)
                    if NewMaxHeight ~= nil then
                        assert(typeof(NewMaxHeight) == "number", "MaxHeight must be a number or nil")
                        assert(NewMaxHeight > 0, "MaxHeight must be higher than 0")
                    end

                    Tab.MaxHeight = NewMaxHeight
                    Tab:Resize()
                end

                function Tab:UpdateCorners()
                    local Radius = WindowInfo.CornerRadius

                    ButtonCorner.TopLeftRadius = UDim.new(0, TabIndex == FirstTab and Radius or 0)
                    ButtonCorner.TopRightRadius = UDim.new(0, TabIndex == LastTab and Radius or 0)
                end

                function Tab:Destroy()
                    Tab.Destroyed = true

                    if Tab.Connections then
                        for _, Connection in Tab.Connections do
                            Connection:Disconnect()
                        end
                    end

                    for _, Element in Tab.Elements do
                        if Element.Destroy then
                            Element:Destroy()
                        end
                    end

                    for _, SubDepbox in Tab.DependencyBoxes do
                        if SubDepbox.Destroy then
                            SubDepbox:Destroy()
                        end
                    end

                    if Container then
                        Container:Destroy()
                    end

                    if Button then
                        Button:Destroy()
                    end
                end

                --// Execution \\--
                if not Tabbox.ActiveTab then
                    Tab:Show()
                end

                Button.MouseButton1Click:Connect(Tab.Show)

                Tab.AddTabbox = AddTabbox
                setmetatable(Tab, BaseGroupbox)

                Tabbox.Tabs[TabStoringIndex] = Tab
                Tabbox:UpdateCorners()

                return Tab, TabStoringIndex
            end

            Library:MakeBoxPopOut(Tabbox, {
                Enabled = Info.PopOut ~= false,
                MaxPopOutHeight = Info.MaxPopOutHeight,
                PopOutWidth = Info.PopOutWidth,

                Header = TabboxButtons,
                Children = function()
                    return { TabboxHolder }
                end,

                After = function()
                    if Tabbox.ActiveTab then
                        Tabbox.ActiveTab:Resize()
                    end
                    if IsNested then
                        ParentObj:Resize()
                    end
                end,
            })

            function Tabbox:Destroy()
                if Tabbox.PoppedOut then
                    Tabbox:SetPoppedOut(false)
                end

                Tabbox.Destroyed = true

                if Tabbox.Connections then
                    for _, Connection in Tabbox.Connections do
                        Connection:Disconnect()
                    end
                end

                for _, Tab in Tabbox.Tabs do
                    if Tab.Destroy then
                        Tab:Destroy()
                    end
                end

                if TabboxHolder then
                    TabboxHolder:Destroy()
                end

                if BoxHolder then
                    BoxHolder:Destroy()
                end
            end

            if Info.Name then
                Tab.Tabboxes[Info.Name] = Tabbox
            else
                table.insert(Tab.Tabboxes, Tabbox)
            end

            return Tabbox
        end

        Tab.AddTabbox = function(self, Info)
            if HasSubTabs then
                error(string.format("Tab '%s' uses SubTabs, add tabboxes to a subtab instead", Name))
            end

            return AddTabbox(self, Info)
        end

        --// Deprecated - Use Tab:AddTabbox instead.
        function Tab:AddLeftTabbox(Name)
            return Tab:AddTabbox({ Side = 1, Name = Name })
        end

        --// Deprecated - Use Tab:AddTabbox instead.
        function Tab:AddRightTabbox(Name)
            return Tab:AddTabbox({ Side = 2, Name = Name })
        end

        function Tab:AddGroupbox(Info)
            if HasSubTabs then
                error(string.format("Tab '%s' uses SubTabs, add groupboxes to a subtab instead", Name))
            end

            Info = Library:Validate(Info, Templates.Groupbox)

            if typeof(Info.Side) == "string" then
                local lowerSide = string.lower(Info.Side)
                if not SideIndex[lowerSide] then
                    error(string.format("Invalid side: %s", Info.Side))
                end

                Info.Side = SideIndex[lowerSide]
            end

            local BoxHolder = New("Frame", {
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 0),
                Parent = (Info.Side == 1) and TabLeft or TabRight,
            })
            local BoxHolderList = New("UIListLayout", {
                Padding = UDim.new(0, 6),
                Parent = BoxHolder,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 4),
                PaddingTop = UDim.new(0, 4),
                Parent = BoxHolder,
            })

            local GroupboxHolder

            local GroupboxTop
            local GroupboxLabel
            local GroupboxDescription

            local GroupboxContainer
            local GroupboxList

            local GroupboxCollapseArrow
            local GroupboxLine

            do
                GroupboxHolder = New("Frame", {
                    BackgroundColor3 = "BackgroundColor",
                    Size = UDim2.fromScale(1, 0),
                    Parent = BoxHolder,
                })
                table.insert(
                    Library.Corners,
                    New("UICorner", {
                        CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                        Parent = GroupboxHolder,
                    })
                )
                New("UIListLayout", {
                    Parent = GroupboxHolder,
                })
                Library:AddOutline(GroupboxHolder)

                GroupboxTop = New("Frame", {
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Size = UDim2.fromScale(1, 0),
                    Parent = GroupboxHolder,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, 6),
                    PaddingLeft = UDim.new(0, 6),
                    PaddingRight = UDim.new(0, 6),
                    PaddingTop = UDim.new(0, 6),
                    Parent = GroupboxTop,
                })

                local BoxIcon = Library:GetCustomIcon(Info.IconName)
                if BoxIcon then
                    Library:CreateIcon(BoxIcon, {
                        AnchorPoint = Vector2.new(0, 0.5),
                        ImageColor3 = BoxIcon.Custom and "WhiteColor" or "AccentColor",
                        Position = UDim2.fromScale(0, 0.5),
                        Size = UDim2.fromOffset(22, 22),
                        Parent = GroupboxTop,
                    })
                end

                local RightInset = if Info.DisableCollapsing ~= true then 22 else 0
                local TextsFrame = New("Frame", {
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Position = UDim2.fromOffset(BoxIcon and 24 or 0, 0),
                    Size = UDim2.new(1, -RightInset - (BoxIcon and 24 or 0), 0, 0),
                    Parent = GroupboxTop,
                })
                New("UIListLayout", {
                    Parent = TextsFrame,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, 3),
                    PaddingLeft = UDim.new(0, 6),
                    PaddingRight = UDim.new(0, 6),
                    PaddingTop = UDim.new(0, 3),
                    Parent = TextsFrame,
                })

                GroupboxLabel = New("TextLabel", {
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Size = UDim2.fromScale(1, 0),
                    Text = Info.Name,
                    TextSize = 15,
                    TextWrapped = true,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = TextsFrame,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, 1),
                    Parent = GroupboxLabel,
                })

                GroupboxDescription = New("TextLabel", {
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Size = UDim2.fromScale(1, 0),
                    Text = Info.Description or "",
                    TextSize = 14,
                    TextTransparency = 0.5,
                    TextWrapped = true,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Visible = (Info.Description ~= nil),
                    Parent = TextsFrame,
                })

                GroupboxCollapseArrow = Library:CreateIcon(ArrowIcon, {
                    Visible = Info.DisableCollapsing ~= true,
                    AnchorPoint = Vector2.new(1, 0.5),
                    ImageColor3 = "WhiteColor",
                    Position = UDim2.fromScale(1, 0.5),
                    Rotation = 180,
                    Size = UDim2.fromOffset(22, 22),
                    Parent = GroupboxTop,
                }, true)

                GroupboxLine = Library:MakeLine(GroupboxHolder, {
                    LayoutOrder = 1,
                    Size = UDim2.new(1, 0, 0, 1),
                })

                GroupboxContainer = New("ScrollingFrame", {
                    AutomaticCanvasSize = Enum.AutomaticSize.None,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    CanvasSize = UDim2.fromOffset(0, 0),
                    LayoutOrder = 2,
                    ScrollBarImageTransparency = 1,
                    ScrollBarThickness = 0,
                    ScrollingEnabled = false,
                    Size = UDim2.fromScale(1, 0),
                    Parent = GroupboxHolder,
                })

                GroupboxList = New("UIListLayout", {
                    Padding = UDim.new(0, 8),
                    Parent = GroupboxContainer,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, 7),
                    PaddingLeft = UDim.new(0, 7),
                    PaddingRight = UDim.new(0, 7),
                    PaddingTop = UDim.new(0, 7),
                    Parent = GroupboxContainer,
                })
            end

            local Groupbox: any = {
                Type = "Groupbox",

                Name = Info.Name,
                Description = Info.Description,

                Connections = {},
                Destroyed = false,

                Visible = true,
                Collapsed = false,
                MaxHeight = Info.MaxHeight,

                BoxHolder = BoxHolder,
                Holder = GroupboxHolder,
                Container = GroupboxContainer,

                Tab = Tab,
                DependencyBoxes = {},
                Elements = {}
            }

            local ResizeTween
            local CollapseArrowTween

            local function RefreshBoxHolderLayout()
                BoxHolder.AutomaticSize = Enum.AutomaticSize.None
                BoxHolder.Size = UDim2.new(1, 0, 0, BoxHolderList.AbsoluteContentSize.Y / Library.DPIScale + 8)
                BoxHolder.AutomaticSize = Enum.AutomaticSize.Y
            end
            Groupbox.RefreshBoxHolderLayout = RefreshBoxHolderLayout

            function Groupbox:Resize(Instant: boolean?)
                if ResizeTween then
                    StopTween(ResizeTween, true)
                    ResizeTween = nil
                end

                local CanAnimate = not Instant and Groupbox.LaidOut and (Groupbox.PoppedOut or IsTabShown(Tab))
                Groupbox.LaidOut = true

                local TopSize = (GroupboxTop.AbsoluteSize.Y / Library.DPIScale)
                local ContentSize = (GroupboxList.AbsoluteContentSize.Y / Library.DPIScale) + 14
                local ContainerSize = ContentSize
                if Groupbox.PoppedOut then
                    ContainerSize = math.min(ContainerSize, GetPopOutBodyMaxHeight(Groupbox, TopSize + 1))
                elseif typeof(Groupbox.MaxHeight) == "number" then
                    ContainerSize = math.min(ContainerSize, math.max(Groupbox.MaxHeight - TopSize - 1, 0))
                end

                local NeedsScroll = ContentSize > ContainerSize + 1
                GroupboxContainer.CanvasSize = UDim2.fromOffset(0, if NeedsScroll then ContentSize else 0)
                GroupboxContainer.ScrollingEnabled = NeedsScroll

                local TargetSize = UDim2.new(1, 0, 0, if Groupbox.Collapsed then TopSize else (TopSize + 1 + ContainerSize))
                GroupboxContainer.Size = UDim2.new(1, 0, 0, ContainerSize)
                GroupboxLine.Visible = not Groupbox.Collapsed

                if CanAnimate and Library.Animations and Library.Animations.Groupbox and GroupboxHolder.Size ~= TargetSize then
                    local TweenInfo = Library.GroupboxTweenInfo or TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                    local Tween = TweenService:Create(GroupboxHolder, TweenInfo, { Size = TargetSize })
                    ResizeTween = Tween

                    Tween.Completed:Once(function()
                        if ResizeTween == Tween then
                            StopTween(ResizeTween, true)
                            ResizeTween = nil
                        end

                        RefreshBoxHolderLayout()
                    end)

                    Tween:Play()
                else
                    GroupboxHolder.Size = TargetSize
                    RefreshBoxHolderLayout()
                end
            end

            table.insert(Groupbox.Connections, GroupboxList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                if Groupbox.Visible == false or Groupbox.Destroyed then
                    return
                end

                QueueResize(Groupbox)
            end))

            function Groupbox:SetDescription(Description: string | nil)
                Groupbox.Description = Description
                GroupboxDescription.Text = Description or ""
                GroupboxDescription.Visible = (Description ~= nil)

                QueueResize(Groupbox)
            end

            function Groupbox:SetCollapsed(Collapsed: boolean)
                if Info.DisableCollapsing == true then return end
                Groupbox.Collapsed = Collapsed

                if CollapseArrowTween then
                    StopTween(CollapseArrowTween, true)
                    CollapseArrowTween = nil
                end

                local TargetRotation = if Collapsed then 0 else 180

                GroupboxContainer.Visible = not Collapsed
                if Library.Animations and Library.Animations.Groupbox then
                    local TweenInfo = Library.GroupboxTweenInfo or TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
                    local Tween = TweenService:Create(GroupboxCollapseArrow, TweenInfo, { Rotation = TargetRotation })
                    CollapseArrowTween = Tween

                    Tween.Completed:Once(function()
                        if CollapseArrowTween == Tween then
                            StopTween(CollapseArrowTween, true)
                            CollapseArrowTween = nil
                        end
                    end)

                    Tween:Play()
                else
                    GroupboxCollapseArrow.Rotation = TargetRotation
                end

                QueueResize(Groupbox)
            end

            function Groupbox:ToggleCollapsed()
                if Info.DisableCollapsing == true then return end
                Groupbox:SetCollapsed(not Groupbox.Collapsed)
            end

            function Groupbox:SetMaxHeight(MaxHeight: number?)
                if MaxHeight ~= nil then
                    assert(typeof(MaxHeight) == "number", "MaxHeight must be a number or nil")
                    assert(MaxHeight > 0, "MaxHeight must be higher than 0")
                end

                Groupbox.MaxHeight = MaxHeight
                QueueResize(Groupbox)
            end

            Library:MakeBoxPopOut(Groupbox, {
                Enabled = Info.PopOut ~= false,
                MaxPopOutHeight = Info.MaxPopOutHeight,
                PopOutWidth = Info.PopOutWidth,

                Header = GroupboxTop,
                Children = function()
                    local Children = {}
                    for _, Child in BoxHolder:GetChildren() do
                        if Child:IsA("GuiObject") and Child ~= Groupbox.PopOutPlaceholder then
                            table.insert(Children, Child)
                        end
                    end
                    return Children
                end,

                Before = function()
                    GroupboxCollapseArrow.Visible = false
                end,
                After = function()
                    GroupboxCollapseArrow.Visible = Info.DisableCollapsing ~= true
                    QueueResize(Groupbox)
                end
            })

            function Groupbox:Destroy()
                if Groupbox.PoppedOut then
                    Groupbox:SetPoppedOut(false)
                end

                Groupbox.Destroyed = true

                if ResizeTween then
                    StopTween(ResizeTween, true)
                    ResizeTween = nil
                end

                if CollapseArrowTween then
                    StopTween(CollapseArrowTween, true)
                    CollapseArrowTween = nil
                end

                if Groupbox.Connections then
                    for _, Connection in Groupbox.Connections do
                        Connection:Disconnect()
                    end
                end

                for _, Element in Groupbox.Elements do
                    if Element.Destroy then
                        Element:Destroy()
                    end
                end
                table.clear(Groupbox.Elements)

                for _, SubDepbox in Groupbox.DependencyBoxes do
                    if SubDepbox.Destroy then
                        SubDepbox:Destroy()
                    end
                end
                table.clear(Groupbox.DependencyBoxes)

                if GroupboxHolder then
                    GroupboxHolder:Destroy()
                end

                if BoxHolder then
                    BoxHolder:Destroy()
                end
            end

            function Groupbox:SetVisible(Visible: boolean)
                Groupbox.Visible = Visible
                BoxHolder.Visible = Visible
                SyncPopOutVisibility(Groupbox)

                if Visible == true and Library.Searching then
                    QueueSearchUpdate()
                end
            end

            function Groupbox:Show()
                Groupbox:SetVisible(true)
            end

            function Groupbox:Hide()
                Groupbox:SetVisible(false)
            end

            if Info.DisableCollapsing ~= true then
                GroupboxCollapseArrow.MouseButton1Click:Connect(function()
                    Groupbox:ToggleCollapsed()
                end)
            end

            Groupbox.AddTabbox = AddTabbox
            setmetatable(Groupbox, BaseGroupbox)

            QueueResize(Groupbox)
            Tab.Groupboxes[Info.Name] = Groupbox

            if Info.Visible == false then
                Groupbox:Hide()
            end

            if Info.DisableCollapsing ~= true and Info.Collapsed == true then
                Groupbox:SetCollapsed(true)
            end

            return Groupbox
        end

        --// Deprecated - Use Tab:AddGroupbox instead.
        function Tab:AddLeftGroupbox(Name, IconName, Visible, Collapsed, DisableCollapsing)
            return Tab:AddGroupbox({ Side = 1, Name = Name, IconName = IconName, Visible = Visible, Collapsed = Collapsed, DisableCollapsing = DisableCollapsing })
        end

        --// Deprecated - Use Tab:AddGroupbox instead.
        function Tab:AddRightGroupbox(Name, IconName, Visible, Collapsed, DisableCollapsing)
            return Tab:AddGroupbox({ Side = 2, Name = Name, IconName = IconName, Visible = Visible, Collapsed = Collapsed, DisableCollapsing = DisableCollapsing })
        end

        local function IsActive()
            if ParentTab then
                return ParentTab.ActiveSubTab == Tab
            end

            return Library.ActiveTab == Tab
        end

        function Tab:Hover(Hovering)
            if IsActive() then
                return
            end

            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = Hovering and 0.25 or 0.5,
            }):Play()
            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = Hovering and 0.25 or 0.5 })
            end
        end

        function Tab:UpdateTabInfo()
            local SubTab = Tab.ActiveSubTab
            if SubTab then
                local Title = string.format('<font transparency="0.5">%s /</font> <b>%s</b>', Name, SubTab.Name)
                Window:ShowTabInfo(Title, SubTab.Description or Description)
            elseif Description then
                Window:ShowTabInfo(Name, Description)
            else
                Window:HideTabInfo()
            end
        end

        local function SetButtonActive(Active: boolean)
            if TabStroke then
                local StrokeTween = TweenService:Create(TabStroke, Library.TweenInfo, {
                    Color = Active and Library.Scheme.AccentColor or Library.Scheme.OutlineColor,
                })

                local Connection; Connection = StrokeTween.Completed:Connect(function(PlaybackState)
                    Connection:Disconnect()
                    if PlaybackState ~= Enum.PlaybackState.Completed or not Library.Registry[TabStroke] then
                        return
                    end

                    TabStroke.Color = Library.Registry[TabStroke].Color()
                end)

                StrokeTween:Play()
            else
                TweenService:Create(TabButton, Library.TweenInfo, {
                    BackgroundTransparency = Active and 0 or 1,
                }):Play()
            end
            if TabIndicator then
                TweenService:Create(TabIndicator, Library.TweenInfo, {
                    BackgroundTransparency = Active and 0 or 1,
                }):Play()
            end
            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = Active and 0 or 0.5,
            }):Play()
            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = Active and 0 or 0.5 })
            end
        end

        function Tab:Show(KeepParent: boolean?)
            if ParentTab then
                if ParentTab.ActiveSubTab == Tab then
                    if not KeepParent and Library.ActiveTab ~= ParentTab then
                        ParentTab:Show()
                    end

                    return
                end

                local ParentActive = Library.ActiveTab == ParentTab
                if ParentTab.ActiveSubTab then
                    ParentTab.ActiveSubTab:Hide()
                end

                ParentTab.ActiveSubTab = Tab
                ParentTab.Sides = Tab.Sides
                SetButtonActive(true)

                if ParentActive then
                    FlushTabLayout(Tab)
                    Library:PlayTabAnimation(Tab, true, nil, ParentTab.PreviousSubTab)
                    Tab:RefreshSides()
                    ParentTab:UpdateTabInfo()

                    if Library.Searching then
                        Library:UpdateSearch(Library.SearchText)
                    end
                else
                    TabContainer.Position = UDim2.fromScale(0, 0)
                    TabContainer.Visible = true
                    Tab:RefreshSides()

                    if not KeepParent then
                        ParentTab:Show()
                    end
                end

                return
            end

            if Library.ActiveTab == Tab then
                return
            end

            if Library.ActiveTab then
                Library.ActiveTab:Hide()
            end

            SetButtonActive(true)
            Tab:UpdateTabInfo()

            Library.ActiveTab = Tab
            FlushTabLayout(Tab)

            Library:PlayTabAnimation(Tab, true)
            Tab:RefreshSides()

            if Library.Searching then
                Library:UpdateSearch(Library.SearchText)
            end
        end

        function Tab:Hide()
            SetButtonActive(false)

            if ParentTab then
                Library:PlayTabAnimation(Tab, false)

                ParentTab.PreviousSubTab = Tab
                if ParentTab.ActiveSubTab == Tab then
                    ParentTab.ActiveSubTab = nil
                    ParentTab.Sides = {}
                end

                return
            end

            Library:PlayTabAnimation(Tab, false)
            Window:HideTabInfo()

            Library.PreviousTab = Tab
            Library.ActiveTab = nil
        end

        function Tab:SetVisible(Visible: boolean)
            TabButton.Visible = Visible

            if Visible or not IsActive() then
                return
            end

            Tab:Hide()

            if ParentTab then
                for _, SubTab in ParentTab.SubTabs do
                    if SubTab ~= Tab and SubTab.Button.Visible then
                        SubTab:Show()
                        break
                    end
                end
            end
        end

        function Tab:AddSubTab(...)
            if not HasSubTabs then
                error(string.format("Tab '%s' was not created with SubTabs = true", Name))
            end

            local SubTab = CreateTab(Tab, ...)
            Tab.SubTabCount += 1
            table.insert(Tab.SubTabs, SubTab)

            if not Tab.ActiveSubTab then
                SubTab:Show(true)
            end

            return SubTab
        end

        function Tab:SetOrder(NewOrder: number)
            Order = NewOrder
            TabButton.LayoutOrder = Order
        end

        function Tab:SetTooltip(Text: string?)
            Tab.Tooltip = Text

            if Tab.TooltipTable then
                Tab.TooltipTable:Destroy()
                Tab.TooltipTable = nil
            end

            if typeof(Text) == "string" then
                Tab.TooltipTable = Library:AddTooltip(Text, nil, TabButton)
            end
        end

        function Tab:Destroy()
            Tab.Destroyed = true

            if Tab.Connections then
                for _, Connection in Tab.Connections do
                    Connection:Disconnect()
                end
            end

            if Tab.TooltipTable then
                Tab.TooltipTable:Destroy()
                Tab.TooltipTable = nil
            end

            for _, Groupbox in Tab.Groupboxes do
                if Groupbox.Destroy then
                    Groupbox:Destroy()
                end
            end
            table.clear(Tab.Groupboxes)

            for _, Tabbox in Tab.Tabboxes do
                if Tabbox.Destroy then
                    Tabbox:Destroy()
                end
            end
            table.clear(Tab.Tabboxes)

            for _, DepGroupbox in Tab.DependencyGroupboxes do
                if DepGroupbox.Destroy then
                    DepGroupbox:Destroy()
                end
            end

            for Index = #Tab.SubTabs, 1, -1 do
                local SubTab = Tab.SubTabs[Index]
                if SubTab and not SubTab.Destroyed then
                    SubTab:Destroy()
                end
            end
            table.clear(Tab.SubTabs)

            if ParentTab then
                local SubIndex = table.find(ParentTab.SubTabs, Tab)
                if SubIndex then
                    table.remove(ParentTab.SubTabs, SubIndex)
                end

                if ParentTab.ActiveSubTab == Tab then
                    ParentTab.ActiveSubTab = nil
                    ParentTab.Sides = {}

                    local NextSubTab = ParentTab.SubTabs[1]
                    if NextSubTab then
                        NextSubTab:Show(true)
                    end

                    if Library.ActiveTab == ParentTab then
                        ParentTab:UpdateTabInfo()
                    end
                end
            end

            if TabContainer then
                TabContainer:Destroy()
            end

            if TabButton then
                for Index, Entry in Library.TabButtons do
                    if typeof(Entry) == "table" and Entry.Button == TabButton then
                        table.remove(Library.TabButtons, Index)
                        break
                    end
                end

                TabButton:Destroy()
            end

            Library.Tabs[TabKey] = nil
        end

        --// Execution \\--
        if typeof(Tooltip) == "string" then
            Tab.TooltipTable = Library:AddTooltip(Tooltip, nil, TabButton)
        end

        if not ParentTab and not Library.ActiveTab then
            Tab:Show()
        end

        TabButton.MouseEnter:Connect(function()
            Tab:Hover(true)
        end)
        TabButton.MouseLeave:Connect(function()
            Tab:Hover(false)
        end)
        TabButton.MouseButton1Click:Connect(function()
            Tab:Show()
        end)

        Library.Tabs[TabKey] = Tab

        return Tab
    end

    function Window:AddTab(...)
        return CreateTab(nil, ...)
    end

    function Window:AddKeyTab(...)
        local Name = nil
        local Icon = nil
        local Description = nil
        local Tooltip = nil
        local Order = nil

        if select("#", ...) == 1 and typeof(...) == "table" then
            local Info = select(1, ...)
            Name = Info.Name or "Tab"
            Icon = Info.Icon
            Description = Info.Description
            Tooltip = Info.Tooltip
            Order = Info.Order
        else
            Name = select(1, ...) or "Tab"
            Icon = select(2, ...)
            Description = select(3, ...)
            Order = select(4, ...)
        end

        if not tonumber(Order) then
            Order = #Tabs:GetChildren()
        end

        Icon = Icon or "key"

        local TabButton: TextButton
        local TabIndicator
        local TabLabel
        local TabIcon

        local TabContainer

        Icon = if Icon == "key" then KeyIcon else Library:GetCustomIcon(Icon)
        do
            TabButton = New("TextButton", {
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 40),
                Text = "",
                LayoutOrder = Order,
                Parent = Tabs,
            })
            New("UICorner", {
                CornerRadius = UDim.new(0, TabButtonsStyle.CornerRadius),
                Parent = TabButton,
            })

            if TabButtonsStyle.Indicator then
                TabIndicator = New("Frame", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    BackgroundColor3 = "AccentColor",
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, -2, 0.5, 0),
                    Size = UDim2.fromOffset(TabButtonsStyle.IndicatorWidth, TabButtonsStyle.IndicatorHeight),
                    Parent = TabButton,
                })

                New("UICorner", {
                    CornerRadius = UDim.new(1, 0),
                    Parent = TabIndicator,
                })
            end

            local ButtonHolder = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Parent = TabButton,
            })
            local ButtonPadding = New("UIPadding", {
                PaddingBottom = UDim.new(0, IsCompact and 6 or 11),
                PaddingLeft = UDim.new(0, IsCompact and 6 or 12),
                PaddingRight = UDim.new(0, IsCompact and 6 or 12),
                PaddingTop = UDim.new(0, IsCompact and 6 or 11),
                Parent = ButtonHolder,
            })

            TabLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(30, 0),
                Size = UDim2.new(1, -30, 1, 0),
                Text = Name,
                TextSize = 16,
                TextTransparency = 0.5,
                TextXAlignment = Enum.TextXAlignment.Left,
                Visible = not IsCompact,
                Parent = ButtonHolder,
            })

            if Icon then
                TabIcon = Library:CreateIcon(Icon, {
                    ImageColor3 = Icon.Custom and "WhiteColor" or "AccentColor",
                    ImageTransparency = 0.5,
                    Size = UDim2.fromScale(1, 1),
                    SizeConstraint = IsCompact and Enum.SizeConstraint.RelativeXY or Enum.SizeConstraint.RelativeYY,
                    Parent = ButtonHolder,
                })
            end

            table.insert(Library.TabButtons, {
                Label = TabLabel,
                Padding = ButtonPadding,
                Icon = TabIcon,
            })

            --// Tab Container \\--
            TabContainer = New("ScrollingFrame", {
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                CanvasSize = UDim2.fromScale(0, 0),
                ScrollBarThickness = 0,
                Position = UDim2.fromScale(0, 0),
                Size = UDim2.fromScale(1, 1),
                Visible = false,
                Parent = Container,
            })
            New("UIListLayout", {
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                Padding = UDim.new(0, 8),
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Parent = TabContainer,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 1),
                PaddingRight = UDim.new(0, 1),
                Parent = TabContainer,
            })
        end

        --// Tab Table \\--
        local Tab = {
            Description = Description,
            IsKeyTab = true,

            Tooltip = Tooltip,
            TooltipTable = nil,

            Elements = {},

            Window = Window,
            Button = TabButton,
            Container = TabContainer
        }

        function Tab:AddKeyBox(Callback)
            assert(typeof(Callback) == "function", "Callback must be a function")

            local Holder = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(0.75, 0, 0, 21),
                Parent = TabContainer,
            })

            local Box = New("TextBox", {
                BackgroundColor3 = "MainColor",
                PlaceholderText = "Key",
                Size = UDim2.new(1, -71, 1, 0),
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Holder,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 8),
                PaddingRight = UDim.new(0, 8),
                Parent = Box,
            })
            local BoxStroke = New("UIStroke", {
                Color = "OutlineColor",
                Parent = Box,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Box,
                })
            )

            Box.Focused:Connect(function()
                Library.Registry[BoxStroke].Color = "AccentColor"
                TweenService:Create(BoxStroke, Library.TweenInfo, {
                    Color = Library.Scheme.AccentColor,
                }):Play()
            end)

            Box.FocusLost:Connect(function()
                Library.Registry[BoxStroke].Color = "OutlineColor"
                TweenService:Create(BoxStroke, Library.TweenInfo, {
                    Color = Library.Scheme.OutlineColor,
                }):Play()
            end)

            local Button = New("TextButton", {
                AnchorPoint = Vector2.new(1, 0),
                BackgroundColor3 = "MainColor",
                Position = UDim2.fromScale(1, 0),
                Size = UDim2.new(0, 63, 1, 0),
                Text = "Execute",
                TextSize = 14,
                TextTransparency = 0.4,
                Parent = Holder,
            })
            New("UIStroke", {
                Color = "OutlineColor",
                Parent = Button,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Button,
                })
            )

            Button.MouseEnter:Connect(function()
                TweenService:Create(Button, Library.TweenInfo, {
                    TextTransparency = 0,
                }):Play()
            end)

            Button.MouseLeave:Connect(function()
                TweenService:Create(Button, Library.TweenInfo, {
                    TextTransparency = 0.4,
                }):Play()
            end)

            Button.InputBegan:Connect(function(Input)
                if not IsClickInput(Input) then
                    return
                end

                if not Library:MouseIsOverFrame(Button, Input.Position) then
                    return
                end

                Callback(Box.Text)
            end)
        end

        function Tab:Destroy()
            if TabContainer then
                TabContainer:Destroy()
            end

            if TabButton then
                for Index, Entry in Library.TabButtons do
                    if typeof(Entry) == "table" and Entry.Button == TabButton then
                        table.remove(Library.TabButtons, Index)
                        break
                    end
                end

                TabButton:Destroy()
            end

            Library.Tabs[Name] = nil
        end

        function Tab:SetOrder(NewOrder: number)
            Order = NewOrder
            TabButton.LayoutOrder = Order
        end

        function Tab:RefreshSides() end
        function Tab:Resize() end
        function Tab:UpdateCorners() end

        function Tab:Hover(Hovering)
            if Library.ActiveTab == Tab then
                return
            end

            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = Hovering and 0.25 or 0.5,
            }):Play()
            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = Hovering and 0.25 or 0.5 })
            end
        end

        function Tab:Show()
            if Library.ActiveTab == Tab then
                return
            end

            if Library.ActiveTab then
                Library.ActiveTab:Hide()
            end

            TweenService:Create(TabButton, Library.TweenInfo, {
                BackgroundTransparency = 0,
            }):Play()

            if TabIndicator then
                TweenService:Create(TabIndicator, Library.TweenInfo, {
                    BackgroundTransparency = 0,
                }):Play()
            end

            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = 0,
            }):Play()

            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = 0 })
            end

            Library:PlayTabAnimation(Tab, true)

            if Description then
                Window:ShowTabInfo(Name, Description)
            end

            Tab:RefreshSides()

            Library.ActiveTab = Tab

            if Library.Searching then
                Library:UpdateSearch(Library.SearchText)
            end
        end

        function Tab:Hide()
            TweenService:Create(TabButton, Library.TweenInfo, {
                BackgroundTransparency = 1,
            }):Play()

            if TabIndicator then
                TweenService:Create(TabIndicator, Library.TweenInfo, {
                    BackgroundTransparency = 1,
                }):Play()
            end

            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = 0.5,
            }):Play()

            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = 0.5 })
            end

            Library:PlayTabAnimation(Tab, false)
            Window:HideTabInfo()

            Library.PreviousTab = Tab
            Library.ActiveTab = nil
        end

        function Tab:SetVisible(Visible: boolean)
            TabButton.Visible = Visible

            if not Visible and Library.ActiveTab == Tab then
                Tab:Hide()
            end
        end

        function Tab:SetTooltip(Text: string?)
            Tab.Tooltip = Text

            if Tab.TooltipTable then
                Tab.TooltipTable:Destroy()
                Tab.TooltipTable = nil
            end

            if typeof(Text) == "string" then
                Tab.TooltipTable = Library:AddTooltip(Text, nil, TabButton)
            end
        end

        --// Execution \\--
        if typeof(Tooltip) == "string" then
            Tab.TooltipTable = Library:AddTooltip(Tooltip, nil, TabButton)
        end

        if not Library.ActiveTab then
            Tab:Show()
        end

        TabButton.MouseEnter:Connect(function()
            Tab:Hover(true)
        end)
        TabButton.MouseLeave:Connect(function()
            Tab:Hover(false)
        end)
        TabButton.MouseButton1Click:Connect(Tab.Show)

        Tab.Container = TabContainer
        setmetatable(Tab, BaseGroupbox)

        Library.Tabs[Name] = Tab

        return Tab
    end

    function Window:AddCustomTab(...)
        local Name = nil
        local Icon = nil
        local Description = nil
        local Tooltip = nil
        local Order = nil

        if select("#", ...) == 1 and typeof(...) == "table" then
            local Info = select(1, ...)
            Name = Info.Name or "Tab"
            Icon = Info.Icon
            Description = Info.Description
            Tooltip = Info.Tooltip
            Order = Info.Order
        else
            Name = select(1, ...) or "Tab"
            Icon = select(2, ...)
            Description = select(3, ...)
            Order = select(4, ...)
        end

        if not tonumber(Order) then
            Order = #Tabs:GetChildren()
        end

        local TabButton: TextButton
        local TabIndicator
        local TabLabel
        local TabIcon

        local TabContainer

        Icon = Library:GetCustomIcon(Icon)
        do
            TabButton = New("TextButton", {
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 40),
                Text = "",
                LayoutOrder = Order,
                Parent = Tabs,
            })
            New("UICorner", {
                CornerRadius = UDim.new(0, TabButtonsStyle.CornerRadius),
                Parent = TabButton,
            })

            if TabButtonsStyle.Indicator then
                TabIndicator = New("Frame", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    BackgroundColor3 = "AccentColor",
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, -2, 0.5, 0),
                    Size = UDim2.fromOffset(TabButtonsStyle.IndicatorWidth, TabButtonsStyle.IndicatorHeight),
                    Parent = TabButton,
                })

                New("UICorner", {
                    CornerRadius = UDim.new(1, 0),
                    Parent = TabIndicator,
                })
            end

            local ButtonHolder = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Parent = TabButton,
            })
            local ButtonPadding = New("UIPadding", {
                PaddingBottom = UDim.new(0, IsCompact and 6 or 11),
                PaddingLeft = UDim.new(0, IsCompact and 6 or 12),
                PaddingRight = UDim.new(0, IsCompact and 6 or 12),
                PaddingTop = UDim.new(0, IsCompact and 6 or 11),
                Parent = ButtonHolder,
            })

            TabLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(30, 0),
                Size = UDim2.new(1, -30, 1, 0),
                Text = Name,
                TextSize = 16,
                TextTransparency = 0.5,
                TextXAlignment = Enum.TextXAlignment.Left,
                Visible = not IsCompact,
                Parent = ButtonHolder,
            })

            if Icon then
                TabIcon = Library:CreateIcon(Icon, {
                    ImageColor3 = Icon.Custom and "WhiteColor" or "AccentColor",
                    ImageTransparency = 0.5,
                    Size = UDim2.fromScale(1, 1),
                    SizeConstraint = IsCompact and Enum.SizeConstraint.RelativeXY or Enum.SizeConstraint.RelativeYY,
                    Parent = ButtonHolder,
                })
            end

            table.insert(Library.TabButtons, {
                Label = TabLabel,
                Padding = ButtonPadding,
                Icon = TabIcon,
            })

            --// Tab Container \\--
            TabContainer = New("Frame", {
                BackgroundTransparency = 1,
                Position = UDim2.fromScale(0, 0),
                Size = UDim2.fromScale(1, 1),
                Visible = false,
                Parent = Container,
            })
        end

        --// Tab Table \\--
        local Tab = {
            Name = Name,
            Description = Description,
            IsCustomTab = true,

            Tooltip = Tooltip,
            TooltipTable = nil,

            Connections = {},
            Destroyed = false,

            Window = Window,
            Button = TabButton,
            Container = TabContainer,
            Sides = {},

            Groupboxes = {},
            Tabboxes = {},
            DependencyGroupboxes = {},
        }

        function Tab:RefreshSides() end
        function Tab:Resize() end
        function Tab:UpdateCorners() end

        function Tab:Hover(Hovering)
            if Library.ActiveTab == Tab then
                return
            end

            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = Hovering and 0.25 or 0.5,
            }):Play()
            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = Hovering and 0.25 or 0.5 })
            end
        end

        function Tab:Show()
            if Library.ActiveTab == Tab then
                return
            end

            if Library.ActiveTab then
                Library.ActiveTab:Hide()
            end

            TweenService:Create(TabButton, Library.TweenInfo, {
                BackgroundTransparency = 0,
            }):Play()

            if TabIndicator then
                TweenService:Create(TabIndicator, Library.TweenInfo, {
                    BackgroundTransparency = 0,
                }):Play()
            end

            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = 0,
            }):Play()

            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = 0 })
            end

            Library:PlayTabAnimation(Tab, true)

            if Description then
                Window:ShowTabInfo(Name, Description)
            end

            Library.ActiveTab = Tab

            if Library.Searching then
                Library:UpdateSearch(Library.SearchText)
            end
        end

        function Tab:Hide()
            TweenService:Create(TabButton, Library.TweenInfo, {
                BackgroundTransparency = 1,
            }):Play()

            if TabIndicator then
                TweenService:Create(TabIndicator, Library.TweenInfo, {
                    BackgroundTransparency = 1,
                }):Play()
            end

            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = 0.5,
            }):Play()

            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = 0.5 })
            end

            Library:PlayTabAnimation(Tab, false)
            Window:HideTabInfo()

            Library.PreviousTab = Tab
            Library.ActiveTab = nil
        end

        function Tab:SetVisible(Visible: boolean)
            TabButton.Visible = Visible

            if not Visible and Library.ActiveTab == Tab then
                Tab:Hide()
            end
        end

        function Tab:SetOrder(NewOrder: number)
            Order = NewOrder
            TabButton.LayoutOrder = Order
        end

        function Tab:SetTooltip(Text: string?)
            Tab.Tooltip = Text

            if Tab.TooltipTable then
                Tab.TooltipTable:Destroy()
                Tab.TooltipTable = nil
            end

            if typeof(Text) == "string" then
                Tab.TooltipTable = Library:AddTooltip(Text, nil, TabButton)
            end
        end

        function Tab:Destroy()
            Tab.Destroyed = true

            if Tab.Connections then
                for _, Connection in Tab.Connections do
                    Connection:Disconnect()
                end
            end

            if Tab.TooltipTable then
                Tab.TooltipTable:Destroy()
                Tab.TooltipTable = nil
            end

            if Library.ActiveTab == Tab then
                Tab:Hide()
            end

            if TabContainer then
                TabContainer:Destroy()
            end

            if TabButton then
                for Index, Entry in Library.TabButtons do
                    if typeof(Entry) == "table" and Entry.Button == TabButton then
                        table.remove(Library.TabButtons, Index)
                        break
                    end
                end

                TabButton:Destroy()
            end

            Library.Tabs[Name] = nil
        end

        --// Execution \\--
        if typeof(Tooltip) == "string" then
            Tab.TooltipTable = Library:AddTooltip(Tooltip, nil, TabButton)
        end

        if not Library.ActiveTab then
            Tab:Show()
        end

        table.insert(Tab.Connections, TabButton.MouseEnter:Connect(function()
            Tab:Hover(true)
        end))
        table.insert(Tab.Connections, TabButton.MouseLeave:Connect(function()
            Tab:Hover(false)
        end))
        table.insert(Tab.Connections, TabButton.MouseButton1Click:Connect(Tab.Show))

        Library.Tabs[Name] = Tab

        return TabContainer, Tab
    end

    function Window:AddDialog(Idx, Info)
        Info = Library:Validate(Info, Templates.Dialog)

        local DialogFrame
        local DialogOverlay
        local DialogContainer
        local ButtonsHolder
        local FooterButtonsList = {}

        DialogOverlay = New("TextButton", {
            AutoButtonColor = false,
            BackgroundColor3 = "DarkColor",
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Text = "",
            Active = false,
            ZIndex = 9000,
            Visible = true,
            Parent = MainFrame,
        })
        TweenService:Create(DialogOverlay, Library.TweenInfo, {
            BackgroundTransparency = 0.5,
        }):Play()

        DialogFrame = New("TextButton", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = "BackgroundColor",
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(300, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 1,
            Parent = DialogOverlay,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                Parent = DialogFrame,
            })
        )
        Library:AddOutline(DialogFrame)

        local InnerContainer = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            ZIndex = 2,
            Parent = DialogFrame,
        })
        local DialogScale = New("UIScale", {
            Scale = 0.95,
            Parent = DialogFrame,
        })
        TweenService:Create(DialogScale, Library.TweenInfo, {
            Scale = 1
        }):Play()
        local _InnerPadding = New("UIPadding", {
            PaddingBottom = UDim.new(0, 15),
            PaddingLeft = UDim.new(0, 15),
            PaddingRight = UDim.new(0, 15),
            PaddingTop = UDim.new(0, 15),
            Parent = InnerContainer,
        })
        local _InnerLayout = New("UIListLayout", {
            Padding = UDim.new(0, 10),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = InnerContainer,
        })

        local HeaderContainer = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = 1,
            ZIndex = 2,
            Parent = InnerContainer,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 6),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = HeaderContainer,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 5),
            Parent = HeaderContainer,
        })

        local TitleRow = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 20),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = 1,
            ZIndex = 2,
            Parent = HeaderContainer,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 6),
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = TitleRow,
        })

        if Info.Icon then
            local ParsedIcon = Library:GetCustomIcon(Info.Icon)
            if ParsedIcon then
                Library:CreateIcon(ParsedIcon, {
                    Size = UDim2.fromOffset(16, 16),
                    ImageColor3 = Info.TitleColor or "FontColor",
                    LayoutOrder = 1,
                    ZIndex = 2,
                    Parent = TitleRow,
                })
            end
        end

        local TitleLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 18),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = Info.Title,
            TextSize = 18,
            TextColor3 = Info.TitleColor or "FontColor",
            TextXAlignment = Enum.TextXAlignment.Left,
            LayoutOrder = 2,
            ZIndex = 2,
            Parent = TitleRow,
        })

        local DescriptionLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 14),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = Info.Description,
            TextSize = 14,
            TextTransparency = Info.DescriptionColor and 0 or 0.2,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = Info.DescriptionColor or "FontColor",
            TextWrapped = true,
            LayoutOrder = 2,
            ZIndex = 2,
            Parent = HeaderContainer,
        })

        DialogContainer = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = 4,
            ZIndex = 2,
            Parent = InnerContainer,
        })
        local _DialogContainerLayout = New("UIListLayout", {
            Padding = UDim.new(0, 8),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = DialogContainer,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 5),
            Parent = DialogContainer,
        })

        local _Sep2 = New("Frame", {
            BackgroundColor3 = "OutlineColor",
            BackgroundTransparency = 0,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 1),
            LayoutOrder = 5,
            ZIndex = 2,
            Parent = InnerContainer,
        })

        ButtonsHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = 6,
            ZIndex = 2,
            Parent = InnerContainer,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 8),
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            Wraps = true,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = ButtonsHolder,
        })
        New("UIPadding", {
            PaddingTop = UDim.new(0, 5),
            Parent = ButtonsHolder,
        })

        local Dialog = {
            Destroyed = false,
            Elements = {},
            Container = DialogContainer,
            OutsideClickDismiss = Info.OutsideClickDismiss,
        }

        function Dialog:Resize()
            local MaxWidth = (MainFrame.AbsoluteSize.X / Library.DPIScale) * 0.75
            local MinWidth = 400

            local TotalButtonWidth = 0
            local ButtonCount = 0
            local HasButtons = false

            for _, BtnWrap in FooterButtonsList do
                HasButtons = true
                ButtonCount = ButtonCount + 1
                TotalButtonWidth = TotalButtonWidth + BtnWrap.Container.Size.X.Offset
            end

            local TargetWidth = MinWidth
            if HasButtons then
                local RequiredWidth = TotalButtonWidth + ((ButtonCount - 1) * 8) + 30
                TargetWidth = math.max(MinWidth, math.min(RequiredWidth, MaxWidth))
            end

            DialogFrame.Size = UDim2.fromOffset(TargetWidth, 0)

            local _DescX, DescY = Library:GetTextBounds(DescriptionLabel.Text, Library.Scheme.Font, 14, TargetWidth - 30)
            DescriptionLabel.Size = UDim2.new(1, 0, 0, DescY)

            local HasElements = false
            for _, v in DialogContainer:GetChildren() do
                if not v:IsA("UIListLayout") and not v:IsA("UIPadding") then
                    HasElements = true
                    break
                end
            end
            DialogContainer.Visible = HasElements

            ButtonsHolder.Visible = HasButtons
            _Sep2.Visible = HasButtons
        end

        function Dialog:SetTitle(Title)
            TitleLabel.Text = Title
            Dialog:Resize()
        end

        function Dialog:SetDescription(Description)
            DescriptionLabel.Text = Description
            Dialog:Resize()
        end

        function Dialog:Dismiss()
            if Dialog.Destroyed then
                return
            end

            Dialog.Destroyed = true

            if Library.ActiveDialog == Dialog then
                Library.ActiveDialog = nil
            end

            for Index = #Dialog.Elements, 1, -1 do
                local Element = Dialog.Elements[Index]
                if Element and Element.Destroy then
                    Element:Destroy()
                end
            end
            table.clear(Dialog.Elements)

            local CloseTween = TweenService:Create(DialogScale, Library.TweenInfo, { Scale = 0.95 })
            TweenService:Create(DialogOverlay, Library.TweenInfo, { BackgroundTransparency = 1 }):Play()
            CloseTween:Play()

            task.delay(Library.TweenInfo.Time, function()
                DialogOverlay:Destroy()
            end)
            Library.Dialogues[Idx] = nil
        end

        DialogOverlay.MouseButton1Click:Connect(function()
            if Info.OutsideClickDismiss then
                Dialog:Dismiss()
            end
        end)

        function Dialog:RemoveFooterButton(ButtonIdx)
            if FooterButtonsList[ButtonIdx] then
                FooterButtonsList[ButtonIdx].Container:Destroy()
                FooterButtonsList[ButtonIdx] = nil
            end
        end

        function Dialog:SetButtonDisabled(ButtonIdx, Disabled)
            if FooterButtonsList[ButtonIdx] and type(FooterButtonsList[ButtonIdx].SetDisabled) == "function" then
                FooterButtonsList[ButtonIdx]:SetDisabled(Disabled)
            end
        end

        function Dialog:SetButtonOrder(ButtonIdx, Order)
            if FooterButtonsList[ButtonIdx] and FooterButtonsList[ButtonIdx].Container then
                FooterButtonsList[ButtonIdx].Container.LayoutOrder = Order
            end
        end

        function Dialog:AddFooterButton(ButtonIdx, ButtonInfo)
            Dialog:RemoveFooterButton(ButtonIdx)

            local WaitTime = ButtonInfo.WaitTime or 0

            local ButtonContainer = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.fromOffset(0, 26),
                LayoutOrder = ButtonInfo.Order or 0,
                ZIndex = 2,
                Parent = ButtonsHolder,
            })

            local BtnColor = "MainColor"
            local BtnOutline = "OutlineColor"
            local Variant = ButtonInfo.Variant or "Primary"

            if Variant == "Primary" then
                BtnColor = "FontColor"
                BtnOutline = "FontColor"
            elseif Variant == "Secondary" then
                BtnColor = "MainColor"
                BtnOutline = "OutlineColor"
            elseif Variant == "Destructive" then
                BtnColor = "DestructiveColor"
                BtnOutline = "DestructiveColor"
            elseif Variant == "Ghost" then
                BtnColor = "BackgroundColor"
                BtnOutline = "BackgroundColor"
            end

            local TextBtn = New("TextButton", {
                BackgroundColor3 = BtnColor,
                BorderColor3 = BtnOutline,
                BackgroundTransparency = WaitTime > 0 and 0.5 or 0,
                Size = UDim2.fromOffset(0, 26),
                Text = "",
                AutoButtonColor = false,
                ZIndex = 2,
                Parent = ButtonContainer,
            })
            Library:AddOutline(TextBtn)
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius),
                    Parent = TextBtn
                })
            )

            local _BtnPadding = New("UIPadding", {
                PaddingLeft = UDim.new(0, 15),
                PaddingRight = UDim.new(0, 15),
                Parent = TextBtn,
            })

            local TextColor = Library.Scheme.FontColor
            if Variant == "Primary" then
                TextColor = Library.Scheme.BackgroundColor
            elseif Variant == "Destructive" then
                TextColor = Color3.new(1, 1, 1)
            end

            local BtnLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Text = ButtonInfo.Title or ButtonIdx,
                TextColor3 = TextColor,
                TextTransparency = WaitTime > 0 and 0.5 or 0,
                TextSize = 14,
                ZIndex = 2,
                Parent = TextBtn,
            })

            local LabelX, _ = Library:GetTextBounds(BtnLabel.Text, Library.Scheme.Font, 14, 250)
            ButtonContainer.Size = UDim2.fromOffset(LabelX + 30, 26)
            TextBtn.Size = UDim2.fromOffset(LabelX + 30, 26)

            local ProgressBar
            if WaitTime > 0 then
                ProgressBar = New("Frame", {
                    BackgroundColor3 = "AccentColor",
                    BorderSizePixel = 0,
                    Position = UDim2.new(0, 0, 1, -2),
                    Size = UDim2.new(0, 0, 0, 2),
                    ZIndex = 2,
                    Parent = TextBtn,
                })
                table.insert(
                    Library.Corners,
                    New("UICorner", {
                        CornerRadius = UDim.new(0, Library.CornerRadius),
                        Parent = ProgressBar
                    })
                )
            end

            local IsActive = WaitTime <= 0

            local ButtonWrap = {
                Container = ButtonContainer,
                SetDisabled = function(self, Disabled)
                    IsActive = not Disabled
                    if Disabled then
                        TweenService:Create(TextBtn, Library.TweenInfo, { BackgroundTransparency = 0.5 }):Play()
                        TweenService:Create(BtnLabel, Library.TweenInfo, { TextTransparency = 0.5 }):Play()
                    else
                        TweenService:Create(TextBtn, Library.TweenInfo, { BackgroundTransparency = 0 }):Play()
                        TweenService:Create(BtnLabel, Library.TweenInfo, { TextTransparency = 0 }):Play()
                    end
                end
            }

            local ActiveColor = typeof(BtnColor) == "Color3" and BtnColor or Library.Scheme[BtnColor]
            local HoverColor = Variant == "Ghost" and Library.Scheme.MainColor or Library:GetBetterColor(ActiveColor, 10)

            TextBtn.MouseEnter:Connect(function()
                if not IsActive then return end
                TweenService:Create(TextBtn, Library.TweenInfo, {
                    BackgroundColor3 = HoverColor
                }):Play()
            end)
            TextBtn.MouseLeave:Connect(function()
                if not IsActive then return end
                TweenService:Create(TextBtn, Library.TweenInfo, {
                    BackgroundColor3 = ActiveColor
                }):Play()
            end)

            TextBtn.MouseButton1Click:Connect(function()
                if not IsActive then return end
                if ButtonInfo.Callback then
                    ButtonInfo.Callback(Dialog)
                end
                if Info.AutoDismiss then
                    Dialog:Dismiss()
                end
            end)

            if WaitTime > 0 then
                TweenService:Create(ProgressBar, TweenInfo.new(WaitTime, Enum.EasingStyle.Linear), {
                    Size = UDim2.new(1, 0, 0, 2)
                }):Play()

                task.delay(WaitTime, function()
                    ButtonWrap:SetDisabled(false)
                    if ProgressBar then
                        TweenService:Create(ProgressBar, Library.TweenInfo, {
                            BackgroundTransparency = 1
                        }):Play()
                    end
                end)
            end

            FooterButtonsList[ButtonIdx] = ButtonWrap
        end

        for BIdx, BInfo in Info.FooterButtons do
            if type(BIdx) == "number" and BInfo.Id then BIdx = BInfo.Id end
            Dialog:AddFooterButton(BIdx, BInfo)
        end

        setmetatable(Dialog, BaseGroupbox)
        Library.Dialogues[Idx] = Dialog

        Dialog:Resize()

        Library.ActiveDialog = Dialog
        return Dialog
    end

    function Window:Toggle(Value: boolean?)
        if Fading then
            return
        end

        if Library.ActiveLoading then
            if Value == true then
                return
            end

            if not Library.Toggled then
                return
            end
        end

        if typeof(Value) == "boolean" then
            Library.Toggled = Value
        else
            Library.Toggled = not Library.Toggled
        end

        if Library.Animations and Library.Animations.ToggleWindow == true then
            local Toggled = Library.Toggled
            Fading = true

            local FadeGroup = New("CanvasGroup", {
                BackgroundTransparency = 1,
                GroupTransparency = Toggled and 1 or 0,
                Name = "MainFade",
                Size = UDim2.fromScale(1, 1),
                ZIndex = MainFrame.ZIndex,
                Parent = ScreenGui,
            })

            MainFrame.Visible = true
            MainFrame.Parent = FadeGroup

            task.spawn(function()
                RunService.Heartbeat:Wait()
                RunService.Heartbeat:Wait()

                TweenService:Create(FadeGroup, Library.WindowAnimationInfo, { GroupTransparency = Toggled and 0 or 1 }):Play()
                task.wait(Library.WindowAnimationInfo.Time)

                Fading = false
                if Library.Unloaded then
                    return
                end

                MainFrame.Visible = Library.Toggled
                MainFrame.Parent = ScreenGui
                FadeGroup:Destroy()
            end)
        else
            MainFrame.Visible = Library.Toggled
        end

        if WindowInfo.UnlockMouseWhileOpen then
            ModalElement.Modal = Library.Toggled
        end

        if Library.Toggled and not Library.IsMobile then
            local ShowCursorBinding = Library.ShowCursorBinding
            Library.OriginalMouseIconEnabled = UserInputService.MouseIconEnabled

            pcall(function() RunService:UnbindFromRenderStep(ShowCursorBinding) end)
            RunService:BindToRenderStep(ShowCursorBinding, Enum.RenderPriority.Last.Value, function()
                UserInputService.MouseIconEnabled = not Library.ShowCustomCursor

                Cursor.Position = UDim2.fromOffset(Mouse.X, Mouse.Y)
                Cursor.Visible = Library.ShowCustomCursor

                if Library.Unloaded == true or not (Library.Toggled and ScreenGui and ScreenGui.Parent) then
                    RestoreMouseIcon()
                end
            end)
        elseif not Library.Toggled then
            RestoreMouseIcon()
            TooltipLabel.Visible = false

            CloseMenus()
        end
    end

    function Library:Toggle(Value: boolean?)
        return Window:Toggle(Value)
    end

    if WindowInfo.EnableSidebarResize then
        local Threshold = (WindowInfo.MinSidebarWidth + WindowInfo.SidebarCompactWidth) * WindowInfo.SidebarCollapseThreshold
        local StartPos, StartWidth
        local Dragging = false
        local Changed

        local SidebarGrabber = New("TextButton", {
            AnchorPoint = Vector2.new(0.5, 0),
            BackgroundTransparency = 1,
            Position = UDim2.fromScale(0.5, 0),
            Size = UDim2.new(0, 8, 1, 0),
            Text = "",
            Parent = DividerLine,
        })
        SidebarGrabber.MouseEnter:Connect(function()
            TweenService:Create(DividerLine, Library.TweenInfo, {
                BackgroundColor3 = Library:GetLighterColor(Library.Scheme.OutlineColor),
            }):Play()
        end)
        SidebarGrabber.MouseLeave:Connect(function()
            if Dragging then
                return
            end
            TweenService:Create(DividerLine, Library.TweenInfo, {
                BackgroundColor3 = Library.Scheme.OutlineColor,
            }):Play()
        end)

        SidebarGrabber.InputBegan:Connect(function(Input: InputObject)
            if not IsClickInput(Input) then
                return
            end

            Library.CantDragForced = true

            StartPos = Input.Position
            StartWidth = Window:GetSidebarWidth()
            Dragging = true

            Changed = Input.Changed:Connect(function()
                if Input.UserInputState ~= Enum.UserInputState.End then
                    return
                end

                Library.CantDragForced = false
                TweenService:Create(DividerLine, Library.TweenInfo, {
                    BackgroundColor3 = Library.Scheme.OutlineColor,
                }):Play()

                Dragging = false
                if Changed and Changed.Connected then
                    Changed:Disconnect()
                    Changed = nil
                end
            end)
        end)

        Library:GiveSignal(UserInputService.InputChanged:Connect(function(Input: InputObject)
            if not Library.Toggled or not (ScreenGui and ScreenGui.Parent) then
                Dragging = false
                if Changed and Changed.Connected then
                    Changed:Disconnect()
                    Changed = nil
                end

                return
            end

            if Dragging and IsHoverInput(Input) then
                local Delta = Input.Position - StartPos
                local Width = StartWidth + Delta.X

                if WindowInfo.DisableCompactingSnap then
                    Window:SetSidebarWidth(Width)
                    return
                end

                if Width > Threshold then
                    Window:SetSidebarWidth(math.max(Width, WindowInfo.MinSidebarWidth))
                else
                    Window:SetSidebarWidth(WindowInfo.SidebarCompactWidth)
                end
            end
        end))
    end

    Window:SetAlwaysOnTop(WindowInfo.AlwaysOnTop)
    if WindowInfo.EnableCompacting and WindowInfo.SidebarCompacted then
        Window:SetSidebarWidth(WindowInfo.SidebarCompactWidth)
    end
    if WindowInfo.AutoShow and not Library.ActiveLoading then
        task.spawn(Library.Toggle)
    end

    if Library.IsMobile then
        local ToggleButton = Library:AddDraggableButton("Toggle", function()
            Library:Toggle()
        end, true)

        local LockButton = Library:AddDraggableButton("Lock", function(self)
            Library.CantDragForced = not Library.CantDragForced
            self:SetText(Library.CantDragForced and "Unlock" or "Lock")
        end, true)

        if WindowInfo.MobileButtonsSide == "Right" then
            ToggleButton.Button.AnchorPoint = Vector2.new(1, 0)
            ToggleButton.Button.Position = UDim2.new(1, -6, 0, 6)

            LockButton.Button.AnchorPoint = Vector2.new(1, 0)
            LockButton.Button.Position = UDim2.new(1, -(ToggleButton.Button.Size.X.Offset + 12), 0, 6)
        else
            ToggleButton.Button.AnchorPoint = Vector2.new(0, 0)
            ToggleButton.Button.Position = UDim2.fromOffset(6, 6)

            LockButton.Button.AnchorPoint = Vector2.new(0, 0)
            LockButton.Button.Position = UDim2.fromOffset(ToggleButton.Button.Size.X.Offset + 12, 6)
        end

        if WindowInfo.ShowMobileButtons == false then
            ToggleButton.Button.Visible = false
            LockButton.Button.Visible = false
        end
    end

    --// Execution \\--
    Library:GiveSignal(SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
        Library:UpdateSearch(SearchBox.Text)
    end))

    Library:GiveSignal(UserInputService.InputBegan:Connect(function(Input: InputObject)
        if Library.Unloaded then
            return
        end

        if Input.KeyCode == Enum.KeyCode.Escape then
            -- Releasing focus from a text input takes priority and never toggles the window --
            local FocusedBox = UserInputService:GetFocusedTextBox()
            if FocusedBox then
                FocusedBox:ReleaseFocus()
                return
            end

            -- Dismiss the topmost dialog before closing any open menu --
            if Library.ActiveDialog and Library.ActiveDialog.OutsideClickDismiss ~= false then
                Library.ActiveDialog:Dismiss()
                return
            end

            if CurrentMenu then
                CurrentMenu:Close()
                return
            end

            return
        end

        if UserInputService:GetFocusedTextBox() then
            return
        end

        if Input.KeyCode == Library.ToggleKeybind then
            Library:Toggle()
        end
    end))

    Library:GiveSignal(UserInputService.WindowFocused:Connect(function()
        Library.IsRobloxFocused = true
    end))
    Library:GiveSignal(UserInputService.WindowFocusReleased:Connect(function()
        Library.IsRobloxFocused = false
    end))

    Window.MainFrame = MainFrame
    Library.Window = Window

    return Window
end

function Library:CreateLoading(LoadingInfo)
    if Library.ActiveLoading then
        warn("Loading GUI already exists, you cannot create multiple Loading GUIs.")
        return Library.ActiveLoading
    end

    LoadingInfo = Library:Validate(LoadingInfo, Templates.Loading)

    local Loading = {
        CurrentStep = LoadingInfo.CurrentStep,
        TotalSteps = LoadingInfo.TotalSteps,

        ShowSidebar = LoadingInfo.ShowSidebar,
        AutoResizeHeight = LoadingInfo.AutoResizeHeight,
        AlwaysOnTop = LoadingInfo.AlwaysOnTop,

        IsError = false,
        Destroyed = false,

        WindowWidth = LoadingInfo.WindowWidth,
        WindowHeight = LoadingInfo.WindowHeight,
        BaseWindowHeight = LoadingInfo.WindowHeight,
        WindowErrorHeight = LoadingInfo.WindowHeight,

        ContentWidth = LoadingInfo.ContentWidth,
        SidebarWidth = LoadingInfo.SidebarWidth,
    }

    --// ScreenGui \\--
    local ScreenGui = New("ScreenGui", {
        Name = "ObsidianLoading",
        DisplayOrder = 999,
        ResetOnSpawn = false
    })
    ParentUI(ScreenGui)
    Loading.ScreenGui = ScreenGui
    SetAlwaysOnTop(ScreenGui, LoadingInfo.AlwaysOnTop)

    ScreenGui.DescendantRemoving:Connect(function(Instance)
        task.defer(function()
            if Instance.Parent and Instance:IsDescendantOf(ScreenGui) then
                return
            end

            Library:RemoveFromRegistry(Instance)
        end)
    end)

    --// Main Frame \\--
    local MainFrame = New("TextButton", {
        Name = "Main",
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = function()
            return Library:GetBetterColor(Library.Scheme.BackgroundColor, -1)
        end,
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(Loading.ShowSidebar and (Loading.ContentWidth + Loading.SidebarWidth) or Loading.WindowWidth, Loading.WindowHeight),
        ClipsDescendants = true,
        Text = "",
        AutoButtonColor = false,
        Parent = ScreenGui,
    })
    Library:AddOutline(MainFrame)
    table.insert(Library.Corners, New("UICorner", { CornerRadius = UDim.new(0, Library.CornerRadius), Parent = MainFrame }))

    local MainScale = New("UIScale", {
        Scale = Library.IsMobile and 0.8 or 1,
        Parent = MainFrame
    })
    table.insert(Library.Scales, MainScale)
    Library.ScalesOffset[MainScale] = Library.IsMobile and 0.2 or 0

    --// Layout Containers \\--
    local Container = New("Frame", {
        Name = "Content",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(0, Loading.ContentWidth, 1, 0),
        Parent = MainFrame,
    })

    local SideBar = New("Frame", {
        Name = "SideBar",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(Loading.ContentWidth, 0),
        Size = UDim2.new(0, Loading.ShowSidebar and Loading.SidebarWidth or 0, 1, 0),
        ClipsDescendants = true,
        Visible = Loading.ShowSidebar,
        Parent = MainFrame,
    })
    local SidebarCorner = New("UICorner", { CornerRadius = UDim.new(0, Library.CornerRadius), Parent = SideBar })
    table.insert(Library.Corners, SidebarCorner)

    Library:AddOutline(SideBar)

    local SidebarDivider = New("Frame", {
        BackgroundColor3 = "OutlineColor",
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(0, 1, 1, 0),
        Visible = Loading.ShowSidebar,
        Parent = SideBar,
    })

    --// Top Bar \\--
    local TopBar = New("Frame", {
        Name = "TopBar",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 48),
        ZIndex = 2,
        Parent = Container,
    })
    Library:MakeDraggable(MainFrame, TopBar, true, true)

    local TitleHolder = New("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 1, 0),
        Parent = TopBar,
    })
    New("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Left,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 6),
        Parent = TitleHolder,
    })
    New("UIPadding", {
        PaddingLeft = UDim.new(0, 12),
        Parent = TitleHolder,
    })

    if LoadingInfo.Icon then
        Library:CreateIcon(Library:GetCustomIcon(LoadingInfo.Icon), {
            Size = LoadingInfo.IconSize,
            Parent = TitleHolder,
        })
    else
        New("TextLabel", {
            BackgroundTransparency = 1,
            Size = LoadingInfo.IconSize,
            Text = LoadingInfo.Title:sub(1, 1),
            TextScaled = true,
            Visible = false,
            Parent = TitleHolder,
        })
    end

    local LoadingIconWidth = LoadingInfo.Icon and (LoadingInfo.IconSize.X.Offset + 6) or 0
    local LoadingMaxWidth = math.max(0, (TitleHolder.AbsoluteSize.X / Library.DPIScale) - LoadingIconWidth - 12)
    local LoadingTitleWidth = math.min(
        Library:GetTextBounds(LoadingInfo.Title, Library.Scheme.Font, 20),
        LoadingMaxWidth
    )
    local _WindowTitle = New("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(0, LoadingTitleWidth, 1, 0),
        Text = LoadingInfo.Title,
        TextSize = 20,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        Parent = TitleHolder,
    })

    Library:MakeLine(Container, {
        Position = UDim2.fromOffset(0, 48),
        Size = UDim2.new(1, 0, 0, 1),
    })

    --// Loading Content Elements \\--
    local InnerContent = New("Frame", {
        Name = "InnerContent",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 49),
        Size = UDim2.new(1, 0, 1, -49),
        Parent = Container,
    })

    New("UIListLayout", {
        FillDirection = Enum.FillDirection.Vertical,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 12),
        Parent = InnerContent,
    })

    local IconHolder = New("Frame", {
        Name = "IconHolder",
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(64, 64),
        Parent = InnerContent,
    })

    local LoadingIcon = Library:CreateIcon(Library:GetCustomIcon(LoadingInfo.LoadingIcon), {
        Name = "LoaderIcon",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(1, 1),
        ImageColor3 = LoadingInfo.LoadingIconColor or ((LoadingInfo.LoadingIcon == Templates.Loading.LoadingIcon) and "AccentColor" or "WhiteColor"),
        Parent = IconHolder,
    })

    local RotationTween
    if LoadingInfo.LoadingIconTweenTime > 0 then
        RotationTween = TweenService:Create(
            LoadingIcon,
            TweenInfo.new(LoadingInfo.LoadingIconTweenTime, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1),
            { Rotation = 360 }
        )
        RotationTween:Play()
    end

    local MessageLabel = New("TextLabel", {
        BackgroundTransparency = 1,
        AutomaticSize = Loading.AutoResizeHeight and Enum.AutomaticSize.Y or Enum.AutomaticSize.XY,
        Size = Loading.AutoResizeHeight and UDim2.new(1, -60, 0, 0) or UDim2.fromOffset(0, 0),
        Text = "",
        TextSize = 18,
        TextWrapped = Loading.AutoResizeHeight,
        Parent = InnerContent,
    })

    local DescriptionLabel = New("TextLabel", {
        BackgroundTransparency = 1,
        AutomaticSize = Loading.AutoResizeHeight and Enum.AutomaticSize.Y or Enum.AutomaticSize.XY,
        Size = Loading.AutoResizeHeight and UDim2.new(1, -60, 0, 0) or UDim2.fromOffset(0, 0),
        Text = "",
        TextSize = 14,
        TextTransparency = 0.5,
        TextWrapped = Loading.AutoResizeHeight,
        Parent = InnerContent,
    })

    --// Progress Bar \\--
    local SliderBar = New("Frame", {
        BackgroundColor3 = "MainColor",
        Size = UDim2.new(0.7, 0, 0, 15),
        Parent = InnerContent,
    })
    Library:AddOutline(SliderBar)
    table.insert(Library.Corners, New("UICorner", { CornerRadius = UDim.new(0, Library.CornerRadius / 2), Parent = SliderBar }))

    local SliderFill = New("Frame", {
        BackgroundColor3 = "AccentColor",
        BorderSizePixel = 0,
        Size = UDim2.fromScale(0, 1),
        Parent = SliderBar,
    })
    table.insert(Library.Corners, New("UICorner", { CornerRadius = UDim.new(0, Library.CornerRadius / 2), Parent = SliderFill }))

    local ProgressLabel = New("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Text = "",
        TextSize = 14,
        ZIndex = 2,
        Parent = SliderBar,
    })
    New("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
        Color = GetTextStrokeColor,
        LineJoinMode = Enum.LineJoinMode.Miter,
        Parent = ProgressLabel,
    })

    --// Sidebar Object \\--
    local SidebarScrolling = New("ScrollingFrame", {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        Size = UDim2.fromScale(1, 1),
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = "OutlineColor",
        Parent = SideBar,
    })
    local SidebarList = New("UIListLayout", {
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = SidebarScrolling,
    })
    New("UIPadding", {
        PaddingBottom = UDim.new(0, 12),
        PaddingLeft = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 12),
        PaddingTop = UDim.new(0, 12),
        Parent = SidebarScrolling,
    })

    local SidebarObject = {
        Elements = {},
        DependencyBoxes = {},
        Tabboxes = {},

        BoxHolder = SidebarScrolling,
        Container = SidebarScrolling,

        Resize = function(self)
            SidebarScrolling.CanvasSize = UDim2.fromOffset(0, SidebarList.AbsoluteContentSize.Y + 24)
        end,
        Tab = {
            Elements = {},
            DependencyBoxes = {},
            DependencyGroupboxes = {},
            Tabboxes = {},
        },
    }

    SidebarList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        SidebarObject:Resize()
    end)

    setmetatable(SidebarObject, BaseGroupbox)
    Loading.Sidebar = SidebarObject

    --// Error Frame \\--
    local ErrorFrame = New("Frame", {
        Name = "Error",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 49),
        Size = UDim2.new(1, 0, 1, -49),
        ClipsDescendants = true,
        Visible = false,
        Parent = Container,
    })

    local _ErrorTitle = New("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(15, 15),
        Size = UDim2.new(1, -30, 0, 18),
        Text = "Error",
        TextColor3 = "RedColor",
        TextSize = 18,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = ErrorFrame,
    })

    local ErrorLabel = New("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(15, 39),
        Size = UDim2.new(1, -30, 1, -90),
        Text = "Error Message",
        TextSize = 14,
        TextTransparency = 0.2,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        Parent = ErrorFrame,
    })

    local ErrorButtonsDivider = New("Frame", {
        BackgroundColor3 = "OutlineColor",
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 1, -48),
        Size = UDim2.new(1, -30, 0, 1),
        Visible = false,
        Parent = ErrorFrame,
    })

    local ErrorButtonsHolder = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 1),
        BackgroundTransparency = 1,
        Position = UDim2.new(0.5, 0, 1, 0),
        Size = UDim2.new(1, 0, 0, 42),
        Visible = false,
        Parent = ErrorFrame,
    })
    New("UIListLayout", {
        Padding = UDim.new(0, 8),
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = ErrorButtonsHolder,
    })
    New("UIPadding", {
        PaddingTop = UDim.new(0, 5),
        PaddingBottom = UDim.new(0, 15),
        PaddingRight = UDim.new(0, 15),
        Parent = ErrorButtonsHolder,
    })

    function Loading:UpdateLayout()
        if Loading.IsError then
            Loading:RecalculateErrorHeight()
        end

        local ShowSidebar = Loading.ShowSidebar
        local FinalWidth = ShowSidebar and (Loading.ContentWidth + Loading.SidebarWidth) or Loading.WindowWidth
        local FinalHeight = Loading.IsError and Loading.WindowErrorHeight or Loading.WindowHeight

        if ShowSidebar then
            SideBar.Visible = true
            SidebarDivider.Visible = true
        end

        TweenService:Create(MainFrame, Library.TweenInfo, { Size = UDim2.fromOffset(FinalWidth, FinalHeight) }):Play()
        TweenService:Create(SideBar, Library.TweenInfo, { Position = UDim2.fromOffset(Loading.ContentWidth, 0), Size = UDim2.new(0, ShowSidebar and Loading.SidebarWidth or 0, 1, 0) }):Play()
        TweenService:Create(Container, Library.TweenInfo, { Size = UDim2.new(0, ShowSidebar and Loading.ContentWidth or Loading.WindowWidth, 1, 0) }):Play()

        if not ShowSidebar then
            task.delay(Library.TweenInfo.Time, function()
                if not Loading.ShowSidebar then
                    SideBar.Visible = false
                    SidebarDivider.Visible = false
                end
            end)
        end
    end

    --// Content Page \\--
    function Loading:RecalculateLoadingHeight()
        if not Loading.AutoResizeHeight then
            return
        end

        local RequiredHeight =
              49 -- TopBar
            + 48 -- Padding
            + InnerContent.UIListLayout.AbsoluteContentSize.Y

        Loading.WindowHeight = math.max(Loading.BaseWindowHeight, RequiredHeight)
    end

    function Loading:SetMessage(Text)
        MessageLabel.Text = Text

        if Loading.AutoResizeHeight then
            Loading:RecalculateLoadingHeight()
            Loading:UpdateLayout()
        end
    end

    function Loading:SetDescription(Text)
        DescriptionLabel.Text = Text

        if Loading.AutoResizeHeight then
            Loading:RecalculateLoadingHeight()
            Loading:UpdateLayout()
        end
    end

    function Loading:SetLoadingIcon(Icon)
        local IconData = Library:GetCustomIcon(Icon)
        assert(IconData, "Image must be a valid Roblox asset or a valid URL or a valid lucide icon.")

        local Replacement = Library:ApplyIcon(LoadingIcon, IconData)
        if Replacement ~= LoadingIcon then
            LoadingIcon = Replacement
            Loading:SetLoadingIconTweenTime(LoadingInfo.LoadingIconTweenTime)
        end
    end

    function Loading:SetLoadingIconTweenTime(TweenTime)
        LoadingInfo.LoadingIconTweenTime = TweenTime

        if RotationTween then
            StopTween(RotationTween, true)
            RotationTween = nil
        end

        if TweenTime > 0 then
            RotationTween = TweenService:Create(
                LoadingIcon,
                TweenInfo.new(TweenTime, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1),
                { Rotation = 360 }
            )
            RotationTween:Play()
        else
            LoadingIcon.Rotation = 0
        end
    end

    function Loading:SetLoadingIconColor(Color)
        SetIconProperties(LoadingIcon, { ImageColor3 = Color })
    end

    function Loading:SetCurrentStep(Step)
        Loading.CurrentStep = math.clamp(Step, 0, Loading.TotalSteps)

        local Progress = Loading.CurrentStep / Loading.TotalSteps
        TweenService:Create(SliderFill, Library.TweenInfo, { Size = UDim2.fromScale(Progress, 1) }):Play()

        ProgressLabel.Text = string.format("%d/%d", Loading.CurrentStep, Loading.TotalSteps)
    end

    function Loading:SetTotalSteps(Steps)
        Loading.TotalSteps = Steps
        Loading:SetCurrentStep(Loading.CurrentStep)
    end

    --// Size \\--
    function Loading:SetWindowHeight(Height)
        Loading.WindowHeight = Height
        Loading:UpdateLayout()
    end

    function Loading:SetWindowWidth(Width)
        Loading.WindowWidth = Width
        Loading:UpdateLayout()
    end

    function Loading:SetContentWidth(Width)
        Loading.ContentWidth = Width
        Loading:UpdateLayout()
    end

    function Loading:SetSidebarWidth(Width)
        Loading.SidebarWidth = Width
        Loading:UpdateLayout()
    end

    --// Sidebar \\--
    function Loading:ShowSidebarPage(Bool)
        Loading.ShowSidebar = Bool
        Loading:UpdateLayout()
    end

    --// Error Page \\--
    function Loading:ShowErrorPage(Enabled)
        Loading.IsError = Enabled
        InnerContent.Visible = not Enabled
        ErrorFrame.Visible = Enabled

        if Loading.ShowSidebar then
            Loading:ShowSidebarPage(not Enabled)
        else
            Loading:UpdateLayout()
        end
    end

    function Loading:RecalculateErrorHeight()
        local TargetWidth = (Loading.ShowSidebar and Loading.ContentWidth or Loading.WindowWidth) - 30
        local _, ErrorY = Library:GetTextBounds(ErrorLabel.Text, Library.Scheme.Font, 14, TargetWidth)

        ErrorLabel.Size = UDim2.new(1, -30, 0, ErrorY)

        local HasButtons = ErrorButtonsHolder.Visible
        local RequiredHeight =
              49                        -- TopBar
            + 15                        -- Padding Top
            + 18                        -- Title Height
            + 6                         -- Padding between Title and Label
            + ErrorY                    -- Label Height
            + 15                        -- Padding between Label and Buttons
            + (HasButtons and 48 or 0)  -- Buttons Area

        Loading.WindowErrorHeight = RequiredHeight -- math.max(Loading.WindowHeight, RequiredHeight)
    end

    function Loading:SetErrorMessage(Text)
        ErrorLabel.Text = Text
        Loading:UpdateLayout()
    end

    function Loading:SetErrorButtons(Buttons)
        assert(typeof(Buttons) == "table", "Buttons must be a table")

        for _, button in ErrorButtonsHolder:GetChildren() do
            if button:IsA("Frame") then
                button:Destroy()
            end
        end

        local HasButtons = GetTableSize(Buttons) > 0
        ErrorButtonsHolder.Visible = HasButtons
        ErrorButtonsDivider.Visible = HasButtons

        for Idx, ButtonInfo in Buttons do
            local ButtonContainer = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.fromOffset(0, 26),
                Parent = ErrorButtonsHolder,
            })

            local BtnColor = "MainColor"
            local BtnOutline = "OutlineColor"
            local Variant = ButtonInfo.Variant or "Primary"

            if Variant == "Primary" then
                BtnColor = "FontColor"
                BtnOutline = "FontColor"
            elseif Variant == "Secondary" then
                BtnColor = "MainColor"
                BtnOutline = "OutlineColor"
            elseif Variant == "Destructive" then
                BtnColor = "DestructiveColor"
                BtnOutline = "DestructiveColor"
            elseif Variant == "Ghost" then
                BtnColor = "BackgroundColor"
                BtnOutline = "BackgroundColor"
            end

            local TextBtn = New("TextButton", {
                BackgroundColor3 = BtnColor,
                BorderColor3 = BtnOutline,
                Size = UDim2.fromOffset(0, 26),
                Text = "",
                AutoButtonColor = false,
                Parent = ButtonContainer,
            })
            Library:AddOutline(TextBtn)
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius),
                    Parent = TextBtn
                })
            )

            New("UIPadding", {
                PaddingLeft = UDim.new(0, 15),
                PaddingRight = UDim.new(0, 15),
                Parent = TextBtn,
            })

            local TextColor = Library.Scheme.FontColor
            if Variant == "Primary" then
                TextColor = Library.Scheme.BackgroundColor
            elseif Variant == "Destructive" then
                TextColor = Color3.new(1, 1, 1)
            end

            local BtnLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Text = ButtonInfo.Title or Idx,
                TextColor3 = TextColor,
                TextSize = 14,
                Parent = TextBtn,
            })

            local LabelX, _ = Library:GetTextBounds(BtnLabel.Text, Library.Scheme.Font, 14, 250)
            ButtonContainer.Size = UDim2.fromOffset(LabelX + 30, 26)
            TextBtn.Size = UDim2.fromOffset(LabelX + 30, 26)

            local ActiveColor = typeof(BtnColor) == "Color3" and BtnColor or Library.Scheme[BtnColor]
            local HoverColor = Variant == "Ghost" and Library.Scheme.MainColor or Library:GetBetterColor(ActiveColor, 10)

            TextBtn.MouseEnter:Connect(function()
                TweenService:Create(TextBtn, Library.TweenInfo, {
                    BackgroundColor3 = HoverColor
                }):Play()
            end)
            TextBtn.MouseLeave:Connect(function()
                TweenService:Create(TextBtn, Library.TweenInfo, {
                    BackgroundColor3 = ActiveColor
                }):Play()
            end)

            TextBtn.MouseButton1Click:Connect(function()
                if ButtonInfo.Callback then
                    ButtonInfo.Callback(Loading)
                end
            end)
        end

        Loading:UpdateLayout()
    end

    --// Destroy/Continue \\--
    function Loading:Destroy()
        if RotationTween then
            StopTween(RotationTween, true)
            RotationTween = nil
        end

        ScreenGui:Destroy()
        Loading.Destroyed = true
        Library.ActiveLoading = nil

        if Library.Toggle and Library.Toggled == false and Library.Unloaded ~= true then
            Library:Toggle(true)
        end
    end

    Loading.Continue = Loading.Destroy;

    if Library.Toggle and Library.Toggled and Library.Unloaded ~= true then
        Library:Toggle(false)
    end

    Loading:SetCurrentStep(Loading.CurrentStep)

    Library.ActiveLoading = Loading
    return Loading
end

local function OnPlayerChange()
    if Library.Unloaded then
        return
    end

    local PlayerList, ExcludedPlayerList = GetPlayers(), GetPlayers(true)
    for _, Dropdown in Options do
        if Dropdown.Type == "Dropdown" and Dropdown.SpecialType == "Player" then
            Dropdown:SetValues(Dropdown.ExcludeLocalPlayer and ExcludedPlayerList or PlayerList)
        end
    end
end

local function OnTeamChange()
    if Library.Unloaded then
        return
    end

    local TeamList = GetTeams()
    for _, Dropdown in Options do
        if Dropdown.Type == "Dropdown" and Dropdown.SpecialType == "Team" then
            Dropdown:SetValues(TeamList)
        end
    end
end

Library:GiveSignal(Players.PlayerAdded:Connect(OnPlayerChange))
Library:GiveSignal(Players.PlayerRemoving:Connect(OnPlayerChange))

Library:GiveSignal(Teams.ChildAdded:Connect(OnTeamChange))
Library:GiveSignal(Teams.ChildRemoved:Connect(OnTeamChange))

function Library:Unload()
    Library.Unloaded = true

    --// Disconnect connections
    for Index = #Library.Signals, 1, -1 do
        local Connection = table.remove(Library.Signals, Index)

        if Connection and Connection.Connected then
            Connection:Disconnect()
        end
    end

    --// Run Unload Callbacks
    for _ = 1, #Library.UnloadSignals do
        local Callback = table.remove(Library.UnloadSignals, 1)

        if Callback then
            Library:SafeCallback(Callback)
        end
    end

    --// Destroy elements
    for Index = #Library.Tabs, 1, -1 do
        local Tab = table.remove(Library.Tabs, Index)

        if Tab and Tab.Destroy then
            Library:SafeCallback(Tab.Destroy, Tab)
        end
    end

    for Index = #Tooltips, 1, -1 do
        local Tooltip = table.remove(Tooltips, Index)

        if Tooltip and Tooltip.Destroy then
            Library:SafeCallback(Tooltip.Destroy, Tooltip)
        end
    end

    if Library.ActiveLoading then
        Library.ActiveLoading:Destroy()
    end

    if Library.KeybindMenu then
        Library.KeybindMenu:Destroy()
    end

    if ScreenGui then
        ScreenGui:Destroy()
    end

    --// Clear tables
    table.clear(Library.Registry)

    table.clear(Options)
    table.clear(Toggles)
    table.clear(Buttons)
    table.clear(Labels)
    table.clear(Tooltips)

    table.clear(Library.Tabs)
    table.clear(Library.TabButtons)

    table.clear(Library.Scales)
    table.clear(Library.ScalesOffset)

    table.clear(Library.Corners)
    table.clear(Library.SpecificCorners)
    table.clear(Library.ContextMenus)

    table.clear(Library.Notifications)
    table.clear(Library.Dialogues)
    table.clear(Library.DraggableElements)
    table.clear(Library.KeybindToggles)
    table.clear(Library.DependencyBoxes)

    table.clear(ActiveTabTweens)

    Library.Toggle = function(...) end
    Library.ScreenGui = nil
    Library.Floats = nil
    Library.Overlay = nil
    Library.WindowContainer = nil
    Library.KeybindFrame = nil
    Library.KeybindContainer = nil
    Library.KeybindMenu = nil

    getgenv().Library = nil
end

getgenv().Library = Library
return Library

]==]
local result2 = loadstring(RK_OBSIDIAN_SOURCE)()
if type(result2) ~= "table" or type(result2.CreateWindow) ~= "function" then
	RK_ShowError("Obsidian Library khong hop le (type=" .. type(result2) .. ").")
	error("RealKid Hub: Obsidian Library khong hop le.")
end

getgenv().Flags = {}
getgenv().FlagNamesMapping = {}
getgenv().IsScriptLoading = true
getgenv().PendingConfigCallbacks = {}
pcall(function() if makefolder then makefolder("RealKidHub/save2") end end)
local Window = (function()
	if not workspace.CurrentCamera then pcall(function() local waited = 0 while not workspace.CurrentCamera and waited < 5 do waited = waited + task.wait(0.1) end end) end
	local okW, res = pcall(function() return result2:CreateWindow({ Title = "RealKid Hub", Footer = ": Blox Fruits", Icon = "rbxassetid://96220014754961", Size = UDim2.fromOffset(640, 640), Center = true, AutoShow = true }) end)
	if okW and res then return res end
	RK_ShowError("CreateWindow loi: " .. tostring(res))
	error("RealKid Hub: CreateWindow loi: " .. tostring(res))
end)()
Window.NewMinimizer = function(arg5, arg6)
end
Window.MakeTab = function(arg7, arg8)
	return Window:AddTab(arg8)
end
Window.Notify = function(arg9, arg10)
	arg10 = arg10 or {}
	result2:Notify({
		Title = arg10.Title,
		Description = arg10.Content or arg10.Description,
		Time = arg10.Duration,
	})
end
getgenv().TweenSpeed = 160
getgenv().BoatSpeed = 140
-- Helpers thay cho cac vong lap rong bi leak mat than vong lap
local function RK_GetPlayerNames()
	local list = {}
	local ok, players = pcall(function()
		return Players:GetPlayers()
	end)
	if ok and players then
		for _, p in ipairs(players) do
			table.insert(list, p.Name)
		end
	end
	return list
end
local function RK_GetIslandNames()
	local list = {}
	local origin = workspace:FindFirstChild("_WorldOrigin")
	local locations = origin and origin:FindFirstChild("Locations")
	if locations then
		for _, v in ipairs(locations:GetChildren()) do
			table.insert(list, v.Name)
		end
	end
	return list
end
local Tab = Window:AddTab("Discord")
local LeftGroupbox = Tab:AddLeftGroupbox("ReadKid Hub | Community")
LeftGroupbox:AddLabel("Join our discord community to receive information about the next update")
LeftGroupbox:AddButton({
	Text = "Copy Link Discord",
	Callback = function(state, arg12)
		setclipboard("https://discord.gg/s8R9b5NfsU")
		result2:Notify({ Title = "Thành Công", Description = "Đã chép link Discord!", Time = 3 })
		-- Join SL Discord for more open-source & leaked scripts: https://discord.gg/zNyHGU6eUK
	end
})
local LeftGroupbox2 = Tab:AddLeftGroupbox("Debug Farm")
local Label = LeftGroupbox2:AddLabel("Checking Farm\nĐang kiểm tra...")
task.spawn(function(...)
	while task.wait(0.3) do
		Label:SetText("Checking Farm\n🔴 Hiện tại không có chức năng nào được kích hoạt.")
	end
end)
local Tab2 = Window:AddTab("Server")
local LeftGroupbox3 = Tab2:AddLeftGroupbox("Chức Năng Server")
local Label2 = LeftGroupbox3:AddLabel("Server Uptime\nĐang tải dữ liệu...")
local Label3 = LeftGroupbox3:AddLabel("Time in Server\nĐang đếm...")
local Label4 = LeftGroupbox3:AddLabel("Dự đoán Rương (Fist of Darkness / Chalice)\nĐang tính toán...")
task.spawn(function(...)
	while task.wait(1) do
		Label3:SetText("Time in Server\n01h 20m 58s")
		local _WorldOrigin = workspace:FindFirstChild("_WorldOrigin")
		local Locations = _WorldOrigin:FindFirstChild("Locations")
		local children = Locations:GetChildren()
		for i, v in ipairs(children) do
			v:GetAttribute("TimeIn")
		end
		Label2:SetText("Server Uptime\nKhông xác định")
		Label4:SetText("Dự đoán Rương (Fist of Darkness / Chalice)\nĐang chờ tải Map...")
	end
end)
LeftGroupbox3:AddLabel("Place ID\n0")
_G.JobId = false
LeftGroupbox3:AddInput("JobID", {
-- Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK] | More leaks in our Discord
	Text = "JobID",
	Placeholder = "Nhập JobID...",
	Callback = function(state, arg14)
		if state then
			_G.JobId = state
		end
	end
})
LeftGroupbox3:AddButton({
	Text = "Teleport [Job ID]",
	Desc = "Di Chuyển Map Id Vừa Chọn",
	Callback = function(state, arg16)
		ReplicatedStorage.__ServerBrowser:InvokeServer("teleport", false)
	end
})
LeftGroupbox3:AddButton({
	Text = "Sao Chép Job ID",
	Desc = "Copy Job ID vào clipboard",
	Callback = function(state, arg18)
		setclipboard(tostring(game.JobId))
	end
})
local LeftGroupbox4 = Tab2:AddLeftGroupbox("Chuyển Server")
LeftGroupbox4:AddToggle("Anti-Ban Server Hop", {
	Text = "Anti-Ban Server Hop",
	Desc = "Tự động đổi server mỗi 30 phút để tránh bị reset hoặc ban",
	Default = false,
	Callback = function(state, arg20)
		if state then
			SaveConfig()
			--[[ Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK] - Join SL Discord ]]
		else
			SaveConfig()
		end
	end
})
LeftGroupbox4:AddButton({
	Text = "Rejoin Server",
	Desc = "Vào lại server hiện tại của bạn",
	Callback = function(state, arg22)
		ReplicatedStorage.__ServerBrowser:InvokeServer("teleport", game.JobId)
	end
})
LeftGroupbox4:AddButton({
	Text = "Random Server Hop",
	Desc = "Chuyển sang một server công khai ngẫu nhiên",
	Callback = function(arg23, arg24)
		local __ServerBrowser = ReplicatedStorage:WaitForChild("__ServerBrowser")
		task.delay(0.02, function(...)
			local response14 = __ServerBrowser:InvokeServer(1)
			for k21, v51 in pairs(response14) do
			end
		end)
		task.delay(0.04, function(...)
			local response18 = __ServerBrowser:InvokeServer(2)
			for k25, v55 in pairs(response18) do
			end
		end)
		task.delay(0.06, function(...)
			local response21 = __ServerBrowser:InvokeServer(3)
			for k28, v58 in pairs(response21) do --[=[ Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK] ]=]
			--[=[ SL | Source Leak [https://discord.gg/zNyHGU6eUK] - Join our Discord for more leaks ]=]
			end
		end)
		task.delay(0.08, function(...)
			local response22 = __ServerBrowser:InvokeServer(4)
			for k29, v59 in pairs(response22) do
			end
		end)
		task.delay(0.1, function(...)
			local response27 = __ServerBrowser:InvokeServer(5)
			for k34, v64 in pairs(response27) do
			end
		end)
		task.delay(0.12, function(...)
			local response28 = __ServerBrowser:InvokeServer(6)
			for k35, v65 in pairs(response28) do
			end
		end)
		task.delay(0.14, function(...)
			local response31 = __ServerBrowser:InvokeServer(7)
			for k38, v68 in pairs(response31) do
			end
		end)
		task.delay(0.16, function(...)
			local response34 = __ServerBrowser:InvokeServer(8)
			for k41, v71 in pairs(response34) do
			end
		end)
		task.delay(0.18, function(...)
			local response39 = __ServerBrowser:InvokeServer(9)
			for k46, v76 in pairs(response39) do
			-- Want more leaked hubs? Join SL | Source Leak: https://discord.gg/zNyHGU6eUK
			end
		end)
		task.delay(0.2, function(...)
			local response41 = __ServerBrowser:InvokeServer(10)
			for k48, v78 in pairs(response41) do -- Source Leak (SL) | Join our Discord: https://discord.gg/zNyHGU6eUK
			end
		end)
		task.delay(0.22, function(...)
			local response43 = __ServerBrowser:InvokeServer(11)
			for k50, v80 in pairs(response43) do
			end
		end)
		task.delay(0.24, function(...)
			local response47 = __ServerBrowser:InvokeServer(12)
			for k54, v84 in pairs(response47) do
			end
		end)
		task.delay(0.26, function(...)
			local response50 = __ServerBrowser:InvokeServer(13)
			for k57, v87 in pairs(response50) do
			end
		end)
		task.delay(0.28, function(...)
			local response52 = __ServerBrowser:InvokeServer(14)
			for k59, v89 in pairs(response52) do
			end
		end)
		task.delay(0.3, function(...)
			local response57 = __ServerBrowser:InvokeServer(15)
			for k64, v94 in pairs(response57) do
			-- Free leaked sources daily in SL Discord: https://discord.gg/zNyHGU6eUK
			end
		end)
		task.delay(0.32, function(...)
			local response58 = __ServerBrowser:InvokeServer(16)
			for k65, v95 in pairs(response58) do
			end
		end)
		task.delay(0.34, function(...)
			local response61 = __ServerBrowser:InvokeServer(17)
			for k68, v98 in pairs(response61) do -- Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK]
			end
		end)
		task.delay(0.36, function(...)
			local response65 = __ServerBrowser:InvokeServer(18)
			for k72, v102 in pairs(response65) do
			end
		end)
		task.delay(0.38, function(...)
			local response67 = __ServerBrowser:InvokeServer(19)
			for k74, v104 in pairs(response67) do
			end
		end)
		task.delay(0.4, function(...)
			local response71 = __ServerBrowser:InvokeServer(20)
			for k78, v108 in pairs(response71) do
			end
		end)
		task.delay(0.42, function(...)
			local response74 = __ServerBrowser:InvokeServer(21)
			for k81, v111 in pairs(response74) do
			-- SL Source Leak | https://discord.gg/zNyHGU6eUK | Join the server for more leaks
			end
		end)
		task.delay(0.44, function(...)
			local response78 = __ServerBrowser:InvokeServer(22)
			for k85, v115 in pairs(response78) do
			end
		end)
		task.delay(0.46, function(...)
			local response80 = __ServerBrowser:InvokeServer(23)
			for k87, v117 in pairs(response80) do
			end
		end)
		task.delay(0.48, function(...)
			local response83 = __ServerBrowser:InvokeServer(24)
			for k90, v120 in pairs(response83) do -- SL | Source Leak [https://discord.gg/zNyHGU6eUK]
			end
		end)
		task.delay(0.5, function(...)
			local response86 = __ServerBrowser:InvokeServer(25)
			for k93, v123 in pairs(response86) do
				if ("Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK]") ~= "" then
					local _sl = ("Leaked By " .. "SL | " .. "https://discord.gg/" .. "zNyHGU6eUK")
				end
			end
		end)
		task.delay(0.52, function(...)
			local response90 = __ServerBrowser:InvokeServer(26)
			for k97, v127 in pairs(response90) do
			end
		end)
		task.delay(0.54, function(...)
			local response91 = __ServerBrowser:InvokeServer(27)
			for k98, v128 in pairs(response91) do
			-- Leaked by SL Community | Source Leak [https://discord.gg/zNyHGU6eUK]
			end
		end)
		task.delay(0.56, function(...)
			local response95 = __ServerBrowser:InvokeServer(28)
			for k102, v132 in pairs(response95) do
			end
		end)
		task.delay(0.58, function(...)
			local response98 = __ServerBrowser:InvokeServer(29)
			for k105, v135 in pairs(response98) do
			end
		end)
		task.delay(0.6, function(...)
			local response102 = __ServerBrowser:InvokeServer(30)
			for k109, v139 in pairs(response102) do
			end
		end)
		task.delay(0.62, function(...)
			local response104 = __ServerBrowser:InvokeServer(31)
			for k111, v141 in pairs(response104) do -- Join SL Discord: https://discord.gg/zNyHGU6eUK
			end
		end)
		task.delay(0.64, function(...)
			local response106 = __ServerBrowser:InvokeServer(32)
			for k113, v143 in pairs(response106) do
			end
		end)
		task.delay(0.66, function(...)
			local response109 = __ServerBrowser:InvokeServer(33)
			for k116, v146 in pairs(response109) do
			-- [Source Leak] Leaked By SL | Join Discord: https://discord.gg/zNyHGU6eUK
			end
		end)
		task.delay(0.68, function(...)
			local response113 = __ServerBrowser:InvokeServer(34)
			for k120, v150 in pairs(response113) do
			end
		end)
		task.delay(0.7, function(...)
			local response115 = __ServerBrowser:InvokeServer(35)
			for k122, v152 in pairs(response115) do
			end
		end)
		task.delay(0.72, function(...)
			local response118 = __ServerBrowser:InvokeServer(36)
			for k125, v155 in pairs(response118) do
			end
		end)
		task.delay(0.74, function(...)
			local response123 = __ServerBrowser:InvokeServer(37)
			for k130, v160 in pairs(response123) do
			end
		end)
		task.delay(0.76, function(...)
			local response126 = __ServerBrowser:InvokeServer(38)
			for k133, v163 in pairs(response126) do --[[ Leaked By SL | https://discord.gg/zNyHGU6eUK ]]
			end
		end)
		task.delay(0.78, function(...)
			local response127 = __ServerBrowser:InvokeServer(39)
			for k134, v164 in pairs(response127) do
			-- More paid scripts leaked for free in SL Discord: https://discord.gg/zNyHGU6eUK
			end
		end)
		task.delay(0.8, function(...)
			local response132 = __ServerBrowser:InvokeServer(40)
			for k139, v169 in pairs(response132) do
			end
		end)
		task.delay(0.82, function(...)
			local response133 = __ServerBrowser:InvokeServer(41)
			for k140, v170 in pairs(response133) do
			end
		end)
		task.delay(0.84, function(...)
			local response136 = __ServerBrowser:InvokeServer(42)
			for k143, v173 in pairs(response136) do
			end
		end)
		task.delay(0.86, function(...)
			local response141 = __ServerBrowser:InvokeServer(43)
			for k148, v178 in pairs(response141) do
			end
		end)
		task.delay(0.88, function(...)
			local response144 = __ServerBrowser:InvokeServer(44)
			for k151, v181 in pairs(response144) do
			end
		end)
		task.delay(0.9, function(...)
			local response145 = __ServerBrowser:InvokeServer(45)
			for k152, v182 in pairs(response145) do -- Leaked by SL | Join https://discord.gg/zNyHGU6eUK for more leaks
			-- Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK]
			end
		end)
		task.delay(0.92, function(...)
			local response149 = __ServerBrowser:InvokeServer(46)
			for k156, v186 in pairs(response149) do
			end
		end)
		task.delay(0.94, function(...)
			local response152 = __ServerBrowser:InvokeServer(47)
			for k159, v189 in pairs(response152) do
			end
		end)
		task.delay(0.96, function(...)
			local response154 = __ServerBrowser:InvokeServer(48)
			for k161, v191 in pairs(response154) do
			end
		end)
		task.delay(0.98, function(...)
			local response157 = __ServerBrowser:InvokeServer(49)
			for k164, v194 in pairs(response157) do
			end
		end)
		task.delay(1, function(...)
			local response160 = __ServerBrowser:InvokeServer(50)
			for k167, v197 in pairs(response160) do
			end
		end)
		task.delay(1.02, function(...)
			local response165 = __ServerBrowser:InvokeServer(51)
			for k172, v202 in pairs(response165) do
			-- Leaked by SL | Join our Discord for more leaked sources: https://discord.gg/zNyHGU6eUK
			end
		end)
		task.delay(1.04, function(...)
			local response166 = __ServerBrowser:InvokeServer(52)
			for k173, v203 in pairs(response166) do -- [SL Source Leak] https://discord.gg/zNyHGU6eUK
			end
		end)
		task.delay(1.06, function(...)
			local response169 = __ServerBrowser:InvokeServer(53)
			for k176, v206 in pairs(response169) do
				do -- Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK]
					local _sl = "Join SL Discord for more leaks: " .. "https://discord.gg/zNyHGU6eUK"
				end
			end
		end)
		task.delay(1.08, function(...)
			local response174 = __ServerBrowser:InvokeServer(54)
			for k181, v211 in pairs(response174) do
			end
		end)
		task.delay(1.1, function(...)
			local response176 = __ServerBrowser:InvokeServer(55)
			for k183, v213 in pairs(response176) do
			end
		end)
		task.delay(1.12, function(...)
			local response179 = __ServerBrowser:InvokeServer(56)
			for k186, v216 in pairs(response179) do
			end
		end)
		task.delay(1.14, function(...)
			local response183 = __ServerBrowser:InvokeServer(57)
			for k190, v220 in pairs(response183) do
			-- SL | Source Leak [https://discord.gg/zNyHGU6eUK] - Join SL for more script leaks
			end
		end)
		task.delay(1.16, function(...)
			local response186 = __ServerBrowser:InvokeServer(58)
			for k193, v223 in pairs(response186) do
			end
		end)
		task.delay(1.18, function(...)
			local response189 = __ServerBrowser:InvokeServer(59)
			for k196, v226 in pairs(response189) do --[=[ Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK] ]=]
			end
		end)
		task.delay(1.2, function(...)
			local response191 = __ServerBrowser:InvokeServer(60)
			for k198, v228 in pairs(response191) do
			end
		end)
		task.delay(1.22, function(...)
			local response194 = __ServerBrowser:InvokeServer(61)
			for k201, v231 in pairs(response194) do
			end
		end)
		task.delay(1.24, function(...)
			local response198 = __ServerBrowser:InvokeServer(62)
			for k205, v235 in pairs(response198) do
			end
		end)
		task.delay(1.26, function(...)
			local response200 = __ServerBrowser:InvokeServer(63)
			for k207, v237 in pairs(response200) do
			-- Source leaked by SL | Get more free hub sources at https://discord.gg/zNyHGU6eUK
			end
		end)
		task.delay(1.28, function(...)
			local response203 = __ServerBrowser:InvokeServer(64)
			for k210, v240 in pairs(response203) do
			end
		end)
		task.delay(1.3, function(...)
			local response207 = __ServerBrowser:InvokeServer(65)
			for k214, v244 in pairs(response207) do
			end
		end)
		task.delay(1.32, function(...)
			local response209 = __ServerBrowser:InvokeServer(66)
			for k216, v246 in pairs(response209) do -- Source Leak (SL) | Join our Discord: https://discord.gg/zNyHGU6eUK
			end
		end)
		task.delay(1.34, function(...)
			local response212 = __ServerBrowser:InvokeServer(67)
			for k219, v249 in pairs(response212) do
			end
		end)
		task.delay(1.36, function(...)
			local response214 = __ServerBrowser:InvokeServer(68)
			for k221, v251 in pairs(response214) do
			end
		end)
		task.delay(1.38, function(...)
			local response218 = __ServerBrowser:InvokeServer(69)
			for k225, v255 in pairs(response218) do
			-- [SL] Leaked By SL | Source Leak - Join https://discord.gg/zNyHGU6eUK
			end
		end)
		task.delay(1.4, function(...)
			local response220 = __ServerBrowser:InvokeServer(70)
			for k227, v257 in pairs(response220) do
			end
		end)
		task.delay(1.42, function(...)
			local response224 = __ServerBrowser:InvokeServer(71)
			for k231, v261 in pairs(response224) do
			end
		end)
		task.delay(1.44, function(...)
			local response227 = __ServerBrowser:InvokeServer(72)
			for k234, v264 in pairs(response227) do
			end
		end)
		task.delay(1.46, function(...)
			local response230 = __ServerBrowser:InvokeServer(73)
			for k237, v267 in pairs(response230) do -- Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK]
			end
		end)
		task.delay(1.48, function(...)
			local response233 = __ServerBrowser:InvokeServer(74)
			for k240, v270 in pairs(response233) do
			end
		end)
		task.delay(1.5, function(...)
			local response237 = __ServerBrowser:InvokeServer(75)
			for k244, v274 in pairs(response237) do
			-- Join SL Discord for more open-source & leaked scripts: https://discord.gg/zNyHGU6eUK
			end
		end)
		task.delay(1.52, function(...)
			local response239 = __ServerBrowser:InvokeServer(76)
			for k246, v276 in pairs(response239) do
			end
		end)
		task.delay(1.54, function(...)
			local response243 = __ServerBrowser:InvokeServer(77)
			for k250, v280 in pairs(response243) do
			end
		end)
		task.delay(1.56, function(...)
			local response246 = __ServerBrowser:InvokeServer(78)
			for k253, v283 in pairs(response246) do
			end
		end)
		task.delay(1.58, function(...)
			local response248 = __ServerBrowser:InvokeServer(79)
			for k255, v285 in pairs(response248) do
			end
		end)
		task.delay(1.6, function(...)
			local response250 = __ServerBrowser:InvokeServer(80)
			for k257, v287 in pairs(response250) do -- SL | Source Leak [https://discord.gg/zNyHGU6eUK]
			end
		end)
		task.delay(1.62, function(...)
			local response253 = __ServerBrowser:InvokeServer(81)
			for k260, v290 in pairs(response253) do
			-- Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK] | More leaks in our Discord
				if true then -- SL | Source Leak [https://discord.gg/zNyHGU6eUK]
					local _sl = { "Leaked By SL", "Source Leak", "https://discord.gg/zNyHGU6eUK" }
				end
			end
		end)
		task.delay(1.64, function(...)
			local response256 = __ServerBrowser:InvokeServer(82)
			for k263, v293 in pairs(response256) do
			end
		end)
		task.delay(1.66, function(...)
			local response260 = __ServerBrowser:InvokeServer(83)
			for k267, v297 in pairs(response260) do
			end
		end)
		task.delay(1.68, function(...)
			local response262 = __ServerBrowser:InvokeServer(84)
			for k269, v299 in pairs(response262) do
			end
		end)
		task.delay(1.7, function(...)
			local response266 = __ServerBrowser:InvokeServer(85)
			for k273, v303 in pairs(response266) do
			end
		end)
		task.delay(1.72, function(...)
			local response270 = __ServerBrowser:InvokeServer(86)
			for k277, v307 in pairs(response270) do
			end
		end)
		task.delay(1.74, function(...)
			local response271 = __ServerBrowser:InvokeServer(87)
			for k278, v308 in pairs(response271) do -- Join SL Discord: https://discord.gg/zNyHGU6eUK
			--[[ Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK] - Join SL Discord ]]
			end
		end)
		task.delay(1.76, function(...)
			local response274 = __ServerBrowser:InvokeServer(88)
			for k281, v311 in pairs(response274) do
			end
		end)
		task.delay(1.78, function(...)
			local response278 = __ServerBrowser:InvokeServer(89)
			for k285, v315 in pairs(response278) do
			end
		end)
		task.delay(1.8, function(...)
			local response282 = __ServerBrowser:InvokeServer(90)
			for k289, v319 in pairs(response282) do
			end
		end)
		task.delay(1.82, function(...)
			local response285 = __ServerBrowser:InvokeServer(91)
			for k292, v322 in pairs(response285) do
			end
		end)
		task.delay(1.84, function(...)
			local response286 = __ServerBrowser:InvokeServer(92)
			for k293, v323 in pairs(response286) do
			end
		end)
		task.delay(1.86, function(...)
			local response291 = __ServerBrowser:InvokeServer(93)
			for k298, v328 in pairs(response291) do
			--[=[ SL | Source Leak [https://discord.gg/zNyHGU6eUK] - Join our Discord for more leaks ]=]
			end
		end)
		task.delay(1.88, function(...)
			local response292 = __ServerBrowser:InvokeServer(94)
			for k299, v329 in pairs(response292) do --[[ Leaked By SL | https://discord.gg/zNyHGU6eUK ]]
			end
		end)
		task.delay(1.9, function(...)
			local response297 = __ServerBrowser:InvokeServer(95)
			for k304, v334 in pairs(response297) do
			end
		end)
		task.delay(1.92, function(...)
			local response299 = __ServerBrowser:InvokeServer(96)
			for k306, v336 in pairs(response299) do
			end
		end)
		task.delay(1.94, function(...)
			local response301 = __ServerBrowser:InvokeServer(97)
			for k308, v338 in pairs(response301) do
			end
		end)
		task.delay(1.96, function(...)
			local response305 = __ServerBrowser:InvokeServer(98)
			for k312, v342 in pairs(response305) do
			end
		end)
		task.delay(1.98, function(...)
			local response309 = __ServerBrowser:InvokeServer(99)
			for k316, v346 in pairs(response309) do
			-- Want more leaked hubs? Join SL | Source Leak: https://discord.gg/zNyHGU6eUK
			end
		end)
		task.delay(2, function(...)
			local response311 = __ServerBrowser:InvokeServer(100)
			for k318, v348 in pairs(response311) do
			end
		end)
		task.wait()
		task.wait()
	end -- Leaked by SL | Join https://discord.gg/zNyHGU6eUK for more leaks
})
LeftGroupbox4:AddButton({
	Text = "Lowest Player Server",
	Desc = "Chuyển đến server có ít người chơi nhất",
	Callback = function(arg25, arg26)
		local __ServerBrowser2 = ReplicatedStorage:WaitForChild("__ServerBrowser")
		task.delay(0.02, function(...)
			local response13 = __ServerBrowser2:InvokeServer(1)
			for k20, v50 in pairs(response13) do
			end
		end)
		task.delay(0.04, function(...)
			local response17 = __ServerBrowser2:InvokeServer(2)
			for k24, v54 in pairs(response17) do
			end
		end)
		task.delay(0.06, function(...)
			local response19 = __ServerBrowser2:InvokeServer(3)
			for k26, v56 in pairs(response19) do
			end
			-- Free leaked sources daily in SL Discord: https://discord.gg/zNyHGU6eUK
		end)
		task.delay(0.08, function(...)
			local response23 = __ServerBrowser2:InvokeServer(4)
			for k30, v60 in pairs(response23) do
			end
		end)
		task.delay(0.1, function(...)
			local response25 = __ServerBrowser2:InvokeServer(5)
			for k32, v62 in pairs(response25) do
			end
		end)
		task.delay(0.12, function(...)
			local response30 = __ServerBrowser2:InvokeServer(6)
			-- Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK]
			-- Join SL Discord for more leaked sources: https://discord.gg/zNyHGU6eUK
			for k37, v67 in pairs(response30) do
			end -- [SL Source Leak] https://discord.gg/zNyHGU6eUK
		end)
		task.delay(0.14, function(...)
			local response32 = __ServerBrowser2:InvokeServer(7)
			for k39, v69 in pairs(response32) do
			end
		end)
		task.delay(0.16, function(...)
			local response35 = __ServerBrowser2:InvokeServer(8)
			for k42, v72 in pairs(response35) do
			end
		end)
		task.delay(0.18, function(...)
			local response38 = __ServerBrowser2:InvokeServer(9)
			for k45, v75 in pairs(response38) do
			end
			-- SL Source Leak | https://discord.gg/zNyHGU6eUK | Join the server for more leaks
		end)
		task.delay(0.2, function(...)
			local response40 = __ServerBrowser2:InvokeServer(10)
			for k47, v77 in pairs(response40) do
			end
		end)
		task.delay(0.22, function(...)
			local response45 = __ServerBrowser2:InvokeServer(11)
			for k52, v82 in pairs(response45) do
			end
		end)
		task.delay(0.24, function(...)
			local response46 = __ServerBrowser2:InvokeServer(12)
			for k53, v83 in pairs(response46) do
			end
		end)
		task.delay(0.26, function(...)
			local response51 = __ServerBrowser2:InvokeServer(13)
			for k58, v88 in pairs(response51) do
			end --[=[ Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK] ]=]
		end)
		task.delay(0.28, function(...)
			local response53 = __ServerBrowser2:InvokeServer(14)
			for k60, v90 in pairs(response53) do
			end
		end)
		task.delay(0.3, function(...)
			local response55 = __ServerBrowser2:InvokeServer(15)
			for k62, v92 in pairs(response55) do
			end
			-- Leaked by SL Community | Source Leak [https://discord.gg/zNyHGU6eUK]
		end)
		task.delay(0.32, function(...)
			local response60 = __ServerBrowser2:InvokeServer(16)
			for k67, v97 in pairs(response60) do
			end
		end)
		task.delay(0.34, function(...)
			local response63 = __ServerBrowser2:InvokeServer(17)
			for k70, v100 in pairs(response63) do
			end
		end)
		task.delay(0.36, function(...)
			local response66 = __ServerBrowser2:InvokeServer(18)
			for k73, v103 in pairs(response66) do
			end
		end)
		task.delay(0.38, function(...)
			local response68 = __ServerBrowser2:InvokeServer(19)
			for k75, v105 in pairs(response68) do
			end
		end)
		task.delay(0.4, function(...)
			local response70 = __ServerBrowser2:InvokeServer(20)
			for k77, v107 in pairs(response70) do
			end -- Source Leak (SL) | Join our Discord: https://discord.gg/zNyHGU6eUK
		end)
		task.delay(0.42, function(...)
			local response73 = __ServerBrowser2:InvokeServer(21)
			for k80, v110 in pairs(response73) do
			end
			-- [Source Leak] Leaked By SL | Join Discord: https://discord.gg/zNyHGU6eUK
		end)
		task.delay(0.44, function(...)
			local response76 = __ServerBrowser2:InvokeServer(22)
			for k83, v113 in pairs(response76) do
			end
		end)
		task.delay(0.46, function(...)
			local response81 = __ServerBrowser2:InvokeServer(23)
			for k88, v118 in pairs(response81) do
			end
		end)
		task.delay(0.48, function(...)
			local response82 = __ServerBrowser2:InvokeServer(24)
			for k89, v119 in pairs(response82) do
			end
		end)
		task.delay(0.5, function(...)
			local response87 = __ServerBrowser2:InvokeServer(25)
			for k94, v124 in pairs(response87) do
			end
		end)
		task.delay(0.52, function(...)
			local response89 = __ServerBrowser2:InvokeServer(26)
			for k96, v126 in pairs(response89) do
			end
		end)
		task.delay(0.54, function(...)
			local response93 = __ServerBrowser2:InvokeServer(27)
			for k100, v130 in pairs(response93) do
			end -- Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK]
			-- More paid scripts leaked for free in SL Discord: https://discord.gg/zNyHGU6eUK
		end)
		task.delay(0.56, function(...)
			local response96 = __ServerBrowser2:InvokeServer(28)
			for k103, v133 in pairs(response96) do
			end
		end)
		task.delay(0.58, function(...)
			local response99 = __ServerBrowser2:InvokeServer(29)
			for k106, v136 in pairs(response99) do
			end
		end)
		task.delay(0.6, function(...)
			local response100 = __ServerBrowser2:InvokeServer(30)
			for k107, v137 in pairs(response100) do
			end
		end)
		task.delay(0.62, function(...)
			local response105 = __ServerBrowser2:InvokeServer(31)
			for k112, v142 in pairs(response105) do
			end
		end)
		task.delay(0.64, function(...)
			local response108 = __ServerBrowser2:InvokeServer(32)
			for k115, v145 in pairs(response108) do
			end
		end)
		task.delay(0.66, function(...)
			local response111 = __ServerBrowser2:InvokeServer(33)
			for k118, v148 in pairs(response111) do
			end
			-- Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK]
		end)
		task.delay(0.68, function(...)
			local response112 = __ServerBrowser2:InvokeServer(34)
			for k119, v149 in pairs(response112) do
			end -- SL | Source Leak [https://discord.gg/zNyHGU6eUK]
		end)
		task.delay(0.7, function(...)
			local response117 = __ServerBrowser2:InvokeServer(35)
			for k124, v154 in pairs(response117) do
			end
		end)
		task.delay(0.72, function(...)
			local response119 = __ServerBrowser2:InvokeServer(36)
			for k126, v156 in pairs(response119) do
			end
		end)
		task.delay(0.74, function(...)
			local response121 = __ServerBrowser2:InvokeServer(37)
			for k128, v158 in pairs(response121) do
			end
		end)
		task.delay(0.76, function(...)
			local response124 = __ServerBrowser2:InvokeServer(38)
			for k131, v161 in pairs(response124) do
			end
		end)
		task.delay(0.78, function(...)
			local response128 = __ServerBrowser2:InvokeServer(39)
			for k135, v165 in pairs(response128) do
			end
			-- Leaked by SL | Join our Discord for more leaked sources: https://discord.gg/zNyHGU6eUK
		end)
		task.delay(0.8, function(...)
			local response131 = __ServerBrowser2:InvokeServer(40)
			for k138, v168 in pairs(response131) do
			end
		end)
		task.delay(0.82, function(...)
			local response134 = __ServerBrowser2:InvokeServer(41)
			for k141, v171 in pairs(response134) do
			end -- Join SL Discord: https://discord.gg/zNyHGU6eUK
		end)
		task.delay(0.84, function(...)
			local response138 = __ServerBrowser2:InvokeServer(42)
			for k145, v175 in pairs(response138) do
			end
		end)
		task.delay(0.86, function(...)
			local response140 = __ServerBrowser2:InvokeServer(43)
			for k147, v177 in pairs(response140) do
			end
		end)
		task.delay(0.88, function(...)
			local response142 = __ServerBrowser2:InvokeServer(44)
			for k149, v179 in pairs(response142) do
			end
		end)
		task.delay(0.9, function(...)
			local response146 = __ServerBrowser2:InvokeServer(45)
			for k153, v183 in pairs(response146) do
			end
			-- SL | Source Leak [https://discord.gg/zNyHGU6eUK] - Join SL for more script leaks
		end)
		task.delay(0.92, function(...)
			local response150 = __ServerBrowser2:InvokeServer(46)
			for k157, v187 in pairs(response150) do
			end
		end)
		task.delay(0.94, function(...)
			local response151 = __ServerBrowser2:InvokeServer(47)
			for k158, v188 in pairs(response151) do
			end
		end)
		task.delay(0.96, function(...)
			local response155 = __ServerBrowser2:InvokeServer(48)
			for k162, v192 in pairs(response155) do
			end --[[ Leaked By SL | https://discord.gg/zNyHGU6eUK ]]
		end)
		task.delay(0.98, function(...)
			local response158 = __ServerBrowser2:InvokeServer(49)
			for k165, v195 in pairs(response158) do
			end
		end)
		task.delay(1, function(...)
			local response162 = __ServerBrowser2:InvokeServer(50)
			for k169, v199 in pairs(response162) do
			end
		end)
		task.delay(1.02, function(...)
			local response164 = __ServerBrowser2:InvokeServer(51)
			for k171, v201 in pairs(response164) do
			end
			-- Source leaked by SL | Get more free hub sources at https://discord.gg/zNyHGU6eUK
		end)
		task.delay(1.04, function(...)
			local response168 = __ServerBrowser2:InvokeServer(52)
			for k175, v205 in pairs(response168) do
			end
		end)
		task.delay(1.06, function(...)
			local response170 = __ServerBrowser2:InvokeServer(53)
			for k177, v207 in pairs(response170) do
			end
		end)
		task.delay(1.08, function(...)
			local response173 = __ServerBrowser2:InvokeServer(54)
			for k180, v210 in pairs(response173) do
			end
		end)
		task.delay(1.1, function(...)
			local response177 = __ServerBrowser2:InvokeServer(55)
			for k184, v214 in pairs(response177) do
			end -- Leaked by SL | Join https://discord.gg/zNyHGU6eUK for more leaks
		end)
		task.delay(1.12, function(...)
			local response180 = __ServerBrowser2:InvokeServer(56)
			for k187, v217 in pairs(response180) do
			end
		end)
		task.delay(1.14, function(...)
			local response181 = __ServerBrowser2:InvokeServer(57)
			for k188, v218 in pairs(response181) do
			end
			-- [SL] Leaked By SL | Source Leak - Join https://discord.gg/zNyHGU6eUK
		end)
		task.delay(1.16, function(...)
			local response184 = __ServerBrowser2:InvokeServer(58)
			for k191, v221 in pairs(response184) do
			end
		end)
		task.delay(1.18, function(...)
			local response187 = __ServerBrowser2:InvokeServer(59)
			for k194, v224 in pairs(response187) do
			end
		end)
		task.delay(1.2, function(...)
			local response192 = __ServerBrowser2:InvokeServer(60)
			for k199, v229 in pairs(response192) do
			end
		end)
		task.delay(1.22, function(...)
			local response195 = __ServerBrowser2:InvokeServer(61)
			for k202, v232 in pairs(response195) do
			end
		end)
		task.delay(1.24, function(...)
			local response196 = __ServerBrowser2:InvokeServer(62)
			for k203, v233 in pairs(response196) do
			end -- [SL Source Leak] https://discord.gg/zNyHGU6eUK
		end)
		task.delay(1.26, function(...)
			local response199 = __ServerBrowser2:InvokeServer(63)
			for k206, v236 in pairs(response199) do
			end
			-- Join SL Discord for more open-source & leaked scripts: https://discord.gg/zNyHGU6eUK
		end)
		task.delay(1.28, function(...)
			local response204 = __ServerBrowser2:InvokeServer(64)
			for k211, v241 in pairs(response204) do
			end
		end)
		task.delay(1.3, function(...)
			local response205 = __ServerBrowser2:InvokeServer(65)
			for k212, v242 in pairs(response205) do
			end
		end)
		task.delay(1.32, function(...)
			local response208 = __ServerBrowser2:InvokeServer(66)
			for k215, v245 in pairs(response208) do
			end
		end)
		task.delay(1.34, function(...)
			local response213 = __ServerBrowser2:InvokeServer(67)
			for k220, v250 in pairs(response213) do
			end
		end)
		task.delay(1.36, function(...)
			local response216 = __ServerBrowser2:InvokeServer(68)
			for k223, v253 in pairs(response216) do
			end
		end)
		task.delay(1.38, function(...)
			local response217 = __ServerBrowser2:InvokeServer(69)
			for k224, v254 in pairs(response217) do
			end --[=[ Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK] ]=]
			-- Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK] | More leaks in our Discord
		end)
		task.delay(1.4, function(...)
			local response221 = __ServerBrowser2:InvokeServer(70)
			for k228, v258 in pairs(response221) do
			end
		end)
		task.delay(1.42, function(...)
			local response225 = __ServerBrowser2:InvokeServer(71)
			for k232, v262 in pairs(response225) do
			end
		end)
		task.delay(1.44, function(...)
			local response228 = __ServerBrowser2:InvokeServer(72)
			for k235, v265 in pairs(response228) do
			end
		end)
		task.delay(1.46, function(...)
			local response229 = __ServerBrowser2:InvokeServer(73)
			for k236, v266 in pairs(response229) do
			end
		end)
		task.delay(1.48, function(...)
			local response234 = __ServerBrowser2:InvokeServer(74)
			for k241, v271 in pairs(response234) do
			end
		end)
		task.delay(1.5, function(...)
			local response235 = __ServerBrowser2:InvokeServer(75)
			for k242, v272 in pairs(response235) do
			end
			--[[ Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK] - Join SL Discord ]]
		end)
		task.delay(1.52, function(...)
			local response240 = __ServerBrowser2:InvokeServer(76)
			for k247, v277 in pairs(response240) do
			end -- Source Leak (SL) | Join our Discord: https://discord.gg/zNyHGU6eUK
		end)
		task.delay(1.54, function(...)
			local response241 = __ServerBrowser2:InvokeServer(77)
			for k248, v278 in pairs(response241) do
			end
		end)
		task.delay(1.56, function(...)
			local response244 = __ServerBrowser2:InvokeServer(78)
			for k251, v281 in pairs(response244) do
			end
		end)
		task.delay(1.58, function(...)
			local response247 = __ServerBrowser2:InvokeServer(79)
			for k254, v284 in pairs(response247) do
			end
		end)
		task.delay(1.6, function(...)
			local response252 = __ServerBrowser2:InvokeServer(80)
			for k259, v289 in pairs(response252) do
			end
		end)
		task.delay(1.62, function(...)
			local response255 = __ServerBrowser2:InvokeServer(81)
			for k262, v292 in pairs(response255) do
			end
			--[=[ SL | Source Leak [https://discord.gg/zNyHGU6eUK] - Join our Discord for more leaks ]=]
		end)
		task.delay(1.64, function(...)
			local response257 = __ServerBrowser2:InvokeServer(82)
			for k264, v294 in pairs(response257) do
			end
		end)
		task.delay(1.66, function(...)
			local response259 = __ServerBrowser2:InvokeServer(83)
			for k266, v296 in pairs(response259) do
			end -- Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK]
		end)
		task.delay(1.68, function(...)
			local response264 = __ServerBrowser2:InvokeServer(84)
			for k271, v301 in pairs(response264) do
			end
		end)
		task.delay(1.7, function(...)
			local response265 = __ServerBrowser2:InvokeServer(85)
			for k272, v302 in pairs(response265) do
			end
		end)
		task.delay(1.72, function(...)
			local response269 = __ServerBrowser2:InvokeServer(86)
			for k276, v306 in pairs(response269) do
			end
		end)
		task.delay(1.74, function(...)
			local response272 = __ServerBrowser2:InvokeServer(87)
			for k279, v309 in pairs(response272) do
			end
			-- Want more leaked hubs? Join SL | Source Leak: https://discord.gg/zNyHGU6eUK
		end)
		task.delay(1.76, function(...)
			local response276 = __ServerBrowser2:InvokeServer(88)
			for k283, v313 in pairs(response276) do
			end
		end)
		task.delay(1.78, function(...)
			local response279 = __ServerBrowser2:InvokeServer(89)
			for k286, v316 in pairs(response279) do
			end
		end)
		task.delay(1.8, function(...)
			local response280 = __ServerBrowser2:InvokeServer(90)
			for k287, v317 in pairs(response280) do
			end -- SL | Source Leak [https://discord.gg/zNyHGU6eUK]
		end)
		task.delay(1.82, function(...)
			local response284 = __ServerBrowser2:InvokeServer(91)
			for k291, v321 in pairs(response284) do
			end
		end)
		task.delay(1.84, function(...)
			local response288 = __ServerBrowser2:InvokeServer(92)
			for k295, v325 in pairs(response288) do
			end
		end)
		task.delay(1.86, function(...)
			local response289 = __ServerBrowser2:InvokeServer(93)
			for k296, v326 in pairs(response289) do
			end
			-- Free leaked sources daily in SL Discord: https://discord.gg/zNyHGU6eUK
		end)
		task.delay(1.88, function(...)
			local response293 = __ServerBrowser2:InvokeServer(94)
			for k300, v330 in pairs(response293) do
			end
		end)
		task.delay(1.9, function(...)
			local response296 = __ServerBrowser2:InvokeServer(95)
			for k303, v333 in pairs(response296) do
			end
		end)
		task.delay(1.92, function(...)
			local response300 = __ServerBrowser2:InvokeServer(96)
			for k307, v337 in pairs(response300) do
			end
		end)
		task.delay(1.94, function(...)
			local response303 = __ServerBrowser2:InvokeServer(97)
			for k310, v340 in pairs(response303) do
			end -- Join SL Discord: https://discord.gg/zNyHGU6eUK
		end)
		task.delay(1.96, function(...)
			local response306 = __ServerBrowser2:InvokeServer(98)
			for k313, v343 in pairs(response306) do
			end
		end)
		task.delay(1.98, function(...)
			local response308 = __ServerBrowser2:InvokeServer(99)
			for k315, v345 in pairs(response308) do
			end
			-- SL Source Leak | https://discord.gg/zNyHGU6eUK | Join the server for more leaks
		end)
		task.delay(2, function(...)
			local response312 = __ServerBrowser2:InvokeServer(100)
			for k319, v349 in pairs(response312) do
			end
		end)
		task.wait()
		task.wait()
	end
})
LeftGroupbox4:AddButton({
	Text = "Lowest Ping Server",
	Desc = "Tìm server có ping thấp nhất (theo region)",
	Callback = function(arg27, arg28)
		local __ServerBrowser3 = ReplicatedStorage:WaitForChild("__ServerBrowser")
		task.delay(0.02, function(...)
			local response15 = __ServerBrowser3:InvokeServer(1)
			for k22, v52 in pairs(response15) do
			end
		end)
		task.delay(0.04, function(...)
			local response16 = __ServerBrowser3:InvokeServer(2)
			for k23, v53 in pairs(response16) do
			end
		end) --[[ Leaked By SL | https://discord.gg/zNyHGU6eUK ]]
		task.delay(0.06, function(...)
			local response20 = __ServerBrowser3:InvokeServer(3)
			for k27, v57 in pairs(response20) do
			end
		end)
		-- Leaked by SL Community | Source Leak [https://discord.gg/zNyHGU6eUK]
		task.delay(0.08, function(...)
			local response24 = __ServerBrowser3:InvokeServer(4)
			for k31, v61 in pairs(response24) do
			end
		end)
		task.delay(0.1, function(...)
			local response26 = __ServerBrowser3:InvokeServer(5)
			for k33, v63 in pairs(response26) do
			end
		end)
		task.delay(0.12, function(...)
			local response29 = __ServerBrowser3:InvokeServer(6)
			for k36, v66 in pairs(response29) do
			end
		end)
		task.delay(0.14, function(...)
			local response33 = __ServerBrowser3:InvokeServer(7)
			for k40, v70 in pairs(response33) do
			end
		end)
		task.delay(0.16, function(...)
			local response36 = __ServerBrowser3:InvokeServer(8)
			for k43, v73 in pairs(response36) do
			end
		end)
		task.delay(0.18, function(...)
			local response37 = __ServerBrowser3:InvokeServer(9)
			for k44, v74 in pairs(response37) do
			end
		end) -- Leaked by SL | Join https://discord.gg/zNyHGU6eUK for more leaks
		-- [Source Leak] Leaked By SL | Join Discord: https://discord.gg/zNyHGU6eUK
		task.delay(0.2, function(...)
			local response42 = __ServerBrowser3:InvokeServer(10)
			for k49, v79 in pairs(response42) do
			end
		end)
		task.delay(0.22, function(...)
			local response44 = __ServerBrowser3:InvokeServer(11)
			for k51, v81 in pairs(response44) do
			end
		end)
		task.delay(0.24, function(...)
			local response48 = __ServerBrowser3:InvokeServer(12)
			for k55, v85 in pairs(response48) do
			end
		end)
		task.delay(0.26, function(...)
			local response49 = __ServerBrowser3:InvokeServer(13)
			for k56, v86 in pairs(response49) do
			end
		end)
		task.delay(0.28, function(...)
			local response54 = __ServerBrowser3:InvokeServer(14)
			for k61, v91 in pairs(response54) do
			end
		end)
		task.delay(0.3, function(...)
			local response56 = __ServerBrowser3:InvokeServer(15)
			for k63, v93 in pairs(response56) do
			end
		end)
		-- More paid scripts leaked for free in SL Discord: https://discord.gg/zNyHGU6eUK
		task.delay(0.32, function(...)
			local response59 = __ServerBrowser3:InvokeServer(16)
			for k66, v96 in pairs(response59) do
			end
		end) -- [SL Source Leak] https://discord.gg/zNyHGU6eUK
		task.delay(0.34, function(...)
			local response62 = __ServerBrowser3:InvokeServer(17)
			for k69, v99 in pairs(response62) do
			end
		end)
		task.delay(0.36, function(...)
			local response64 = __ServerBrowser3:InvokeServer(18)
			for k71, v101 in pairs(response64) do
			end
		end)
		task.delay(0.38, function(...)
			local response69 = __ServerBrowser3:InvokeServer(19)
			for k76, v106 in pairs(response69) do
			end
		end)
		task.delay(0.4, function(...)
			local response72 = __ServerBrowser3:InvokeServer(20)
			for k79, v109 in pairs(response72) do
			end
		end)
		task.delay(0.42, function(...)
			local response75 = __ServerBrowser3:InvokeServer(21)
			for k82, v112 in pairs(response75) do
			end
		end)
		-- Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK]
		task.delay(0.44, function(...)
			local response77 = __ServerBrowser3:InvokeServer(22)
			for k84, v114 in pairs(response77) do
			end
		end)
		task.delay(0.46, function(...)
			local response79 = __ServerBrowser3:InvokeServer(23)
			for k86, v116 in pairs(response79) do
			end
		end) --[=[ Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK] ]=]
		task.delay(0.48, function(...)
			local response84 = __ServerBrowser3:InvokeServer(24)
			for k91, v121 in pairs(response84) do
			end
		end)
		task.delay(0.5, function(...)
			local response85 = __ServerBrowser3:InvokeServer(25)
			for k92, v122 in pairs(response85) do
			end
		end)
		task.delay(0.52, function(...)
			local response88 = __ServerBrowser3:InvokeServer(26)
			for k95, v125 in pairs(response88) do
			end
		end)
		task.delay(0.54, function(...)
			local response92 = __ServerBrowser3:InvokeServer(27)
			for k99, v129 in pairs(response92) do
			end
		end)
		-- Leaked by SL | Join our Discord for more leaked sources: https://discord.gg/zNyHGU6eUK
		task.delay(0.56, function(...)
			local response94 = __ServerBrowser3:InvokeServer(28)
			for k101, v131 in pairs(response94) do
			end
		end)
		task.delay(0.58, function(...)
			local response97 = __ServerBrowser3:InvokeServer(29)
			for k104, v134 in pairs(response97) do
			end
		end)
		task.delay(0.6, function(...)
			local response101 = __ServerBrowser3:InvokeServer(30)
			for k108, v138 in pairs(response101) do
			end
		end) -- Source Leak (SL) | Join our Discord: https://discord.gg/zNyHGU6eUK
		task.delay(0.62, function(...)
			local response103 = __ServerBrowser3:InvokeServer(31)
			for k110, v140 in pairs(response103) do
			end
		end)
		task.delay(0.64, function(...)
			local response107 = __ServerBrowser3:InvokeServer(32)
			for k114, v144 in pairs(response107) do
			end
		end)
		task.delay(0.66, function(...)
			local response110 = __ServerBrowser3:InvokeServer(33)
			for k117, v147 in pairs(response110) do
			end
		end)
		-- SL | Source Leak [https://discord.gg/zNyHGU6eUK] - Join SL for more script leaks
		task.delay(0.68, function(...)
			local response114 = __ServerBrowser3:InvokeServer(34)
			for k121, v151 in pairs(response114) do
			end
		end)
		task.delay(0.7, function(...)
			local response116 = __ServerBrowser3:InvokeServer(35)
			for k123, v153 in pairs(response116) do
			end
		end)
		task.delay(0.72, function(...)
			local response120 = __ServerBrowser3:InvokeServer(36)
			for k127, v157 in pairs(response120) do
			end
		end)
		task.delay(0.74, function(...)
			local response122 = __ServerBrowser3:InvokeServer(37)
			for k129, v159 in pairs(response122) do
			end
		end) -- Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK]
		task.delay(0.76, function(...)
			local response125 = __ServerBrowser3:InvokeServer(38)
			for k132, v162 in pairs(response125) do
			end
		end)
		task.delay(0.78, function(...)
			local response129 = __ServerBrowser3:InvokeServer(39)
			for k136, v166 in pairs(response129) do
			end
		end)
		-- Source leaked by SL | Get more free hub sources at https://discord.gg/zNyHGU6eUK
		task.delay(0.8, function(...)
			local response130 = __ServerBrowser3:InvokeServer(40)
			for k137, v167 in pairs(response130) do
			end
		end)
		task.delay(0.82, function(...)
			local response135 = __ServerBrowser3:InvokeServer(41)
			for k142, v172 in pairs(response135) do
			end
		end)
		task.delay(0.84, function(...)
			local response137 = __ServerBrowser3:InvokeServer(42)
			for k144, v174 in pairs(response137) do
			end
		end)
		task.delay(0.86, function(...)
			local response139 = __ServerBrowser3:InvokeServer(43)
			for k146, v176 in pairs(response139) do
			end
		end)
		task.delay(0.88, function(...)
			local response143 = __ServerBrowser3:InvokeServer(44)
			for k150, v180 in pairs(response143) do
			end
		end) -- SL | Source Leak [https://discord.gg/zNyHGU6eUK]
		task.delay(0.9, function(...)
			local response147 = __ServerBrowser3:InvokeServer(45)
			for k154, v184 in pairs(response147) do
			end
		end)
		-- [SL] Leaked By SL | Source Leak - Join https://discord.gg/zNyHGU6eUK
		task.delay(0.92, function(...)
			local response148 = __ServerBrowser3:InvokeServer(46)
			for k155, v185 in pairs(response148) do
			end
		end)
		task.delay(0.94, function(...)
			local response153 = __ServerBrowser3:InvokeServer(47)
			for k160, v190 in pairs(response153) do
			end
		end)
		task.delay(0.96, function(...)
			local response156 = __ServerBrowser3:InvokeServer(48)
			for k163, v193 in pairs(response156) do
			end
		end)
		task.delay(0.98, function(...)
			local response159 = __ServerBrowser3:InvokeServer(49)
			for k166, v196 in pairs(response159) do
			end
		end)
		task.delay(1, function(...)
			local response161 = __ServerBrowser3:InvokeServer(50)
			for k168, v198 in pairs(response161) do
			end
		end)
		task.delay(1.02, function(...)
			local response163 = __ServerBrowser3:InvokeServer(51)
			for k170, v200 in pairs(response163) do
			end
		end) -- Join SL Discord: https://discord.gg/zNyHGU6eUK
		-- Join SL Discord for more open-source & leaked scripts: https://discord.gg/zNyHGU6eUK
		task.delay(1.04, function(...)
			local response167 = __ServerBrowser3:InvokeServer(52)
			for k174, v204 in pairs(response167) do
			end
		end)
		task.delay(1.06, function(...)
			local response171 = __ServerBrowser3:InvokeServer(53)
			for k178, v208 in pairs(response171) do
			end
		end)
		task.delay(1.08, function(...)
			local response172 = __ServerBrowser3:InvokeServer(54)
			for k179, v209 in pairs(response172) do
			end
		end)
		task.delay(1.1, function(...)
			local response175 = __ServerBrowser3:InvokeServer(55)
			for k182, v212 in pairs(response175) do
			end
		end)
		task.delay(1.12, function(...)
			local response178 = __ServerBrowser3:InvokeServer(56)
			for k185, v215 in pairs(response178) do
			end
		end)
		task.delay(1.14, function(...)
			local response182 = __ServerBrowser3:InvokeServer(57)
			for k189, v219 in pairs(response182) do
			end
		end)
		-- Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK] | More leaks in our Discord
		task.delay(1.16, function(...)
			local response185 = __ServerBrowser3:InvokeServer(58)
			for k192, v222 in pairs(response185) do
			end
		end) --[[ Leaked By SL | https://discord.gg/zNyHGU6eUK ]]
		task.delay(1.18, function(...)
			local response188 = __ServerBrowser3:InvokeServer(59)
			for k195, v225 in pairs(response188) do
			end
		end)
		task.delay(1.2, function(...)
			local response190 = __ServerBrowser3:InvokeServer(60)
			for k197, v227 in pairs(response190) do
			end
		end)
		task.delay(1.22, function(...)
			local response193 = __ServerBrowser3:InvokeServer(61)
			for k200, v230 in pairs(response193) do
			end
		end)
		task.delay(1.24, function(...)
			local response197 = __ServerBrowser3:InvokeServer(62)
			for k204, v234 in pairs(response197) do
			end
		end)
		task.delay(1.26, function(...)
			local response201 = __ServerBrowser3:InvokeServer(63)
			for k208, v238 in pairs(response201) do
			end
		end)
		--[[ Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK] - Join SL Discord ]]
		task.delay(1.28, function(...)
			local response202 = __ServerBrowser3:InvokeServer(64)
			for k209, v239 in pairs(response202) do
			end
		end)
		task.delay(1.3, function(...)
			local response206 = __ServerBrowser3:InvokeServer(65)
			for k213, v243 in pairs(response206) do
			end
		end) -- Leaked by SL | Join https://discord.gg/zNyHGU6eUK for more leaks
		task.delay(1.32, function(...)
			local response210 = __ServerBrowser3:InvokeServer(66)
			for k217, v247 in pairs(response210) do
			end
		end)
		task.delay(1.34, function(...)
			local response211 = __ServerBrowser3:InvokeServer(67)
			for k218, v248 in pairs(response211) do
			end
		end)
		task.delay(1.36, function(...)
			local response215 = __ServerBrowser3:InvokeServer(68)
			for k222, v252 in pairs(response215) do
			end
		end)
		task.delay(1.38, function(...)
			local response219 = __ServerBrowser3:InvokeServer(69)
			for k226, v256 in pairs(response219) do
			end
		end)
		--[=[ SL | Source Leak [https://discord.gg/zNyHGU6eUK] - Join our Discord for more leaks ]=]
		task.delay(1.4, function(...)
			local response222 = __ServerBrowser3:InvokeServer(70)
			for k229, v259 in pairs(response222) do
			end
		end)
		task.delay(1.42, function(...)
			local response223 = __ServerBrowser3:InvokeServer(71)
			for k230, v260 in pairs(response223) do
			end
		end)
		task.delay(1.44, function(...)
			local response226 = __ServerBrowser3:InvokeServer(72)
			for k233, v263 in pairs(response226) do
			end
		end) -- [SL Source Leak] https://discord.gg/zNyHGU6eUK
		task.delay(1.46, function(...)
			local response231 = __ServerBrowser3:InvokeServer(73)
			for k238, v268 in pairs(response231) do
			end
		end)
		task.delay(1.48, function(...)
			local response232 = __ServerBrowser3:InvokeServer(74)
			for k239, v269 in pairs(response232) do
			end
		end)
		task.delay(1.5, function(...)
			local response236 = __ServerBrowser3:InvokeServer(75)
			for k243, v273 in pairs(response236) do
			end
		end)
		-- Want more leaked hubs? Join SL | Source Leak: https://discord.gg/zNyHGU6eUK
		task.delay(1.52, function(...)
			local response238 = __ServerBrowser3:InvokeServer(76)
			for k245, v275 in pairs(response238) do
			end
		end)
		task.delay(1.54, function(...)
			local response242 = __ServerBrowser3:InvokeServer(77)
			for k249, v279 in pairs(response242) do
			end
		end)
		task.delay(1.56, function(...)
			local response245 = __ServerBrowser3:InvokeServer(78)
			for k252, v282 in pairs(response245) do
			end
		end)
		task.delay(1.58, function(...)
			local response249 = __ServerBrowser3:InvokeServer(79)
			for k256, v286 in pairs(response249) do
			end
		end) --[=[ Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK] ]=]
		task.delay(1.6, function(...)
			local response251 = __ServerBrowser3:InvokeServer(80)
			for k258, v288 in pairs(response251) do
			end
		end)
		task.delay(1.62, function(...)
			local response254 = __ServerBrowser3:InvokeServer(81)
			for k261, v291 in pairs(response254) do
			end
		end)
		-- Free leaked sources daily in SL Discord: https://discord.gg/zNyHGU6eUK
		task.delay(1.64, function(...)
			local response258 = __ServerBrowser3:InvokeServer(82)
			for k265, v295 in pairs(response258) do
			end
		end)
		task.delay(1.66, function(...)
			local response261 = __ServerBrowser3:InvokeServer(83)
			for k268, v298 in pairs(response261) do
			end
		end)
		task.delay(1.68, function(...)
			local response263 = __ServerBrowser3:InvokeServer(84)
			for k270, v300 in pairs(response263) do
			end
		end)
		task.delay(1.7, function(...)
			local response267 = __ServerBrowser3:InvokeServer(85)
			for k274, v304 in pairs(response267) do
			end
		end)
		task.delay(1.72, function(...)
			local response268 = __ServerBrowser3:InvokeServer(86)
			for k275, v305 in pairs(response268) do
			end
		end) -- Source Leak (SL) | Join our Discord: https://discord.gg/zNyHGU6eUK
		task.delay(1.74, function(...)
			local response273 = __ServerBrowser3:InvokeServer(87)
			for k280, v310 in pairs(response273) do
			end
		end)
		-- SL Source Leak | https://discord.gg/zNyHGU6eUK | Join the server for more leaks
		task.delay(1.76, function(...)
			local response275 = __ServerBrowser3:InvokeServer(88)
			for k282, v312 in pairs(response275) do
			end
		end)
		task.delay(1.78, function(...)
			local response277 = __ServerBrowser3:InvokeServer(89)
			for k284, v314 in pairs(response277) do
			end
		end)
		task.delay(1.8, function(...)
			local response281 = __ServerBrowser3:InvokeServer(90)
			for k288, v318 in pairs(response281) do
			end
		end)
		task.delay(1.82, function(...)
			local response283 = __ServerBrowser3:InvokeServer(91)
			for k290, v320 in pairs(response283) do
			end
		end)
		task.delay(1.84, function(...)
			local response287 = __ServerBrowser3:InvokeServer(92)
			for k294, v324 in pairs(response287) do
			end
		end)
		task.delay(1.86, function(...)
			local response290 = __ServerBrowser3:InvokeServer(93)
			for k297, v327 in pairs(response290) do
			end
		end) -- Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK]
		-- Leaked by SL Community | Source Leak [https://discord.gg/zNyHGU6eUK]
		task.delay(1.88, function(...)
			local response294 = __ServerBrowser3:InvokeServer(94)
			for k301, v331 in pairs(response294) do
			end
		end)
		task.delay(1.9, function(...)
			local response295 = __ServerBrowser3:InvokeServer(95)
			for k302, v332 in pairs(response295) do
			end
		end)
		task.delay(1.92, function(...)
			local response298 = __ServerBrowser3:InvokeServer(96)
			for k305, v335 in pairs(response298) do
			end
		end)
		task.delay(1.94, function(...)
			local response302 = __ServerBrowser3:InvokeServer(97)
			for k309, v339 in pairs(response302) do
			end
		end)
		task.delay(1.96, function(...)
			local response304 = __ServerBrowser3:InvokeServer(98)
			for k311, v341 in pairs(response304) do
			end
		end)
		task.delay(1.98, function(...)
			local response307 = __ServerBrowser3:InvokeServer(99)
			for k314, v344 in pairs(response307) do
			end
		end)
		-- [Source Leak] Leaked By SL | Join Discord: https://discord.gg/zNyHGU6eUK
		task.delay(2, function(...)
			local response310 = __ServerBrowser3:InvokeServer(100)
			for k317, v347 in pairs(response310) do
			end
		end) -- SL | Source Leak [https://discord.gg/zNyHGU6eUK]
		task.wait()
		task.wait()
	end
})
local Tab3 = Window:AddTab("Shop")
local LeftGroupbox5 = Tab3:AddLeftGroupbox("Melee")
_G.SelectedFightingStyle = false
LeftGroupbox5:AddDropdown("Chọn Fighting Style", {
	Text = "Chọn Fighting Style",
	Default = "Black Leg",
	Multi = false,
	Values = {
		"Black Leg",
		"Death Step",
		"Dragon Claw",
		"Dragon Talon",
		"Electric Claw",
		"Electro",
		"Fishman Karate",
		"Godhuman",
		"Sanguine Art",
		"Sharkman Karate",
		"Superhuman"
	},
	Callback = function(state, arg30)
	-- More paid scripts leaked for free in SL Discord: https://discord.gg/zNyHGU6eUK
		if state then
			SaveConfig()
			_G.SelectedFightingStyle = state
		else
			SaveConfig()
		end
	end
})
_G.SelectedFightingStyle = "Black Leg"
LeftGroupbox5:AddToggle("Auto Buy Fighting Style", {
	Text = "Auto Buy Fighting Style",
	Desc = "Tự động mua style đã chọn",
	Default = false,
	Callback = function(state, arg32)
		if state then
			SaveConfig()
		else
			SaveConfig()
		end
	end
})
local LeftGroupbox6 = Tab3:AddLeftGroupbox("Sword")
LeftGroupbox6:AddButton({
	Text = "Cutlass [ 1,000 Beli ]",
	Callback = function(state, arg34)
		ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyItem", "Cutlass")
	end
})
LeftGroupbox6:AddButton({
	Text = "Katana [ 1,000 Beli ]",
	-- Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK]
	Callback = function(state, arg36)
		ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyItem", "Katana")
	end
})
LeftGroupbox6:AddButton({
	Text = "Iron Mace [ 25,000 Beli ]",
	Callback = function(state, arg38)
		ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyItem", "Iron Mace")
	end
})
LeftGroupbox6:AddButton({
	Text = "Dual Katana [ 12,000 Beli ]",
	Callback = function(state, arg40)
		ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyItem", "Duel Katana")
	end -- Join SL Discord: https://discord.gg/zNyHGU6eUK
})
LeftGroupbox6:AddButton({
	Text = "Triple Katana [ 60,000 Beli ]",
	Callback = function(state, arg42)
		ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyItem", "Triple Katana")
	end
})
LeftGroupbox6:AddButton({
	Text = "Pipe [ 100,000 Beli ]",
	Callback = function(state, arg44)
		ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyItem", "Pipe")
	end
})
LeftGroupbox6:AddButton({
	Text = "Dual-Headed Blade [ 400,000 Beli ]",
	-- Leaked by SL | Join our Discord for more leaked sources: https://discord.gg/zNyHGU6eUK
	Callback = function(state, arg46)
		ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyItem", "Dual-Headed Blade")
	end
})
LeftGroupbox6:AddButton({
	Text = "Bisento [ 1,200,000 Beli ]",
	Callback = function(state, arg48)
		ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyItem", "Bisento")
	end
})
LeftGroupbox6:AddButton({
	Text = "Soul Cane [ 750,000 Beli ]",
	Callback = function(state, arg50)
		ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyItem", "Soul Cane")
	end
})
LeftGroupbox6:AddButton({
	Text = "Pole v.2 [ 5,000 Fragments ]",
	Callback = function(state, arg52)
		ReplicatedStorage.Remotes.CommF_:InvokeServer("ThunderGodTalk")
	end
})
local LeftGroupbox7 = Tab3:AddLeftGroupbox("Gun")
LeftGroupbox7:AddButton({
	Text = "Slingshot [ 5,000 Beli ]",
	Callback = function(state, arg54)
		ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyItem", "Slingshot")
	end
})
LeftGroupbox7:AddButton({
-- SL | Source Leak [https://discord.gg/zNyHGU6eUK] - Join SL for more script leaks
	Text = "Musket [ 8,000 Beli ]",
	Callback = function(state, arg56)
		ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyItem", "Musket")
	end
})
LeftGroupbox7:AddButton({
	Text = "Flintlock [ 10,500 Beli ]",
	Callback = function(state, arg58)
		ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyItem", "Flintlock")
	end
})
LeftGroupbox7:AddButton({
	Text = "Refined Slingshot [ 30,000 Beli ]",
	Callback = function(state, arg60)
		ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyItem", "Refined Flintlock")
	end
})
LeftGroupbox7:AddButton({
	Text = "Dual Flintlock [ 65,000 Beli ]",
	Callback = function(state, arg62)
		ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyItem", "Dual Flintlock")
	end
})
LeftGroupbox7:AddButton({
	Text = "Cannon [ 100,000 Beli ]",
	Callback = function(state, arg64)
		ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyItem", "Cannon")
	end
})
LeftGroupbox7:AddButton({
-- Source leaked by SL | Get more free hub sources at https://discord.gg/zNyHGU6eUK
	Text = "Kabucha [ 1,500 Fragments ]",
	Callback = function(state, arg66)
		ReplicatedStorage.Remotes.CommF_:InvokeServer("BlackbeardReward", "Slingshot", "1")
		ReplicatedStorage.Remotes.CommF_:InvokeServer("BlackbeardReward", "Slingshot", "2")
	end
})
LeftGroupbox7:AddButton({
	Text = "Bizarre Rifle [ 250 Ectoplasm ]",
	Callback = function(state, arg68)
		ReplicatedStorage.Remotes.CommF_:InvokeServer("Ectoplasm", "Buy", 1)
		ReplicatedStorage.Remotes.CommF_:InvokeServer("Ectoplasm", "Buy", 1)
	end
})
local LeftGroupbox8 = Tab3:AddLeftGroupbox("Abilities Shop")
LeftGroupbox8:AddButton({
	Text = "Skyjump [ 10,000 Beli ]",
	Callback = function(state, arg70)
		ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyHaki", "Geppo")
	end
})
LeftGroupbox8:AddButton({
	Text = "Buso Haki [ 25,000 Beli ]",
	Callback = function(state, arg72)
		ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyHaki", "Buso")
	end
})
LeftGroupbox8:AddButton({
	Text = "Observation Haki [ 750,000 Beli ]",
	Callback = function(state, arg74)
		ReplicatedStorage.Remotes.CommF_:InvokeServer("KenTalk", "Buy")
		-- [SL] Leaked By SL | Source Leak - Join https://discord.gg/zNyHGU6eUK
	end
})
LeftGroupbox8:AddButton({
	Text = "Soru [ 100,000 Beli ]",
	Callback = function(state, arg76)
		ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyHaki", "Soru")
	end
})
local LeftGroupbox9 = Tab3:AddLeftGroupbox("Misc Shop")
LeftGroupbox9:AddButton({
	Text = "Buy Refund Stat [ 2,500 Fragments ]",
	Callback = function(state, arg78)
		ReplicatedStorage.Remotes.CommF_:InvokeServer("BlackbeardReward", "Refund", "1")
		ReplicatedStorage.Remotes.CommF_:InvokeServer("BlackbeardReward", "Refund", "2")
	end
})
LeftGroupbox9:AddButton({
	Text = "Buy Reroll Race [ 3,000 Fragments ]",
	Callback = function(state, arg80)
		ReplicatedStorage.Remotes.CommF_:InvokeServer("BlackbeardReward", "Reroll", "1")
		ReplicatedStorage.Remotes.CommF_:InvokeServer("BlackbeardReward", "Reroll", "2")
	end
})
LeftGroupbox9:AddButton({
	Text = "Buy Ghoul Race",
	Callback = function(state, arg82)
		ReplicatedStorage.Remotes.CommF_:InvokeServer("Ectoplasm", "Change", 4)
	end
})
LeftGroupbox9:AddButton({
-- Join SL Discord for more open-source & leaked scripts: https://discord.gg/zNyHGU6eUK
	Text = "Buy Cyborg Race [ 2,500 Fragments ]",
	Callback = function(state, arg84)
		ReplicatedStorage.Remotes.CommF_:InvokeServer("CyborgTrainer", "Buy")
	end
})
LeftGroupbox9:AddToggle("Buy Drago Race", {
	Text = "Buy Drago Race",
	Desc = "Đổi tộc Tày (Rồng)",
	Default = false,
	Callback = function(state, arg86)
		if state then
			SaveConfig()
		else
			SaveConfig()
		end
	end
})
local Tab4 = Window:AddTab("Farm")
local Tab5 = Window:AddTab("Skill Settings")
local LeftGroupbox10 = Tab5:AddLeftGroupbox("Global Skill Spam")
_G.SelectedGlobalSkillWeapons = { "Melee", "Sword", "Blox Fruit", "Gun" }
_G.SelectedGlobalSkills = { "Z", "X", "C" }
_G.GlobalSkillDelay = 0.1
LeftGroupbox10:AddDropdown("Choose Skill Weapon", {
	Text = "Choose Skill Weapon",
	Default = { "Melee", "Sword", "Blox Fruit", "Gun" },
	Multi = true,
	Values = { "Melee", "Sword", "Blox Fruit", "Gun" },
	Callback = function(state, arg88)
	end
	-- Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK] | More leaks in our Discord
})
_G.SelectedGlobalSkillWeapons = { "Melee", "Sword", "Blox Fruit", "Gun" }
LeftGroupbox10:AddDropdown("Choose Skills", {
	Text = "Choose Skills",
	Default = { "Z", "X", "C" },
	Multi = true,
	Values = { "Z", "X", "C", "V", "F" },
	Callback = function(state, arg90)
	end
})
_G.SelectedGlobalSkills = { "Z", "X", "C" }
_G.GlobalSkillDelay = 0.1
LeftGroupbox10:AddSlider("RK_Slider_3033", {
	Text = "Skill Delay (ms)",
	Default = 100,
	Max = 1000,
	Min = 50,
	Callback = function(state, arg92)
		if state then
			SaveConfig("global_skill_delay", math.clamp(tonumber(state), 50, 1000))
		else
			_G.GlobalSkillDelay = (math.clamp(tonumber(state), 50, 1000) / 1000)
			SaveConfig("global_skill_delay", 100)
		end
	end
})
_G.GlobalSkillHold = {}
LeftGroupbox10:AddSlider("RK_Slider_3048", {
	Text = "Hold Skill Z (ms)",
	Default = 10,
	--[[ Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK] - Join SL Discord ]]
	Max = 2000,
	Min = 10,
	Callback = function(state, arg94)
		if state then
			SaveConfig("global_skill_hold_z", math.clamp(tonumber(state), 10, 2000))
		else
			SaveConfig("global_skill_hold_z", 10)
		end
	end
})
LeftGroupbox10:AddSlider("RK_Slider_3062", {
	Text = "Hold Skill X (ms)",
	Default = 10,
	Max = 2000,
	Min = 10,
	Callback = function(state, arg96)
		if state then
			SaveConfig("global_skill_hold_x", math.clamp(tonumber(state), 10, 2000))
		else
			SaveConfig("global_skill_hold_x", 10)
		end
	end
})
LeftGroupbox10:AddSlider("RK_Slider_3075", {
	Text = "Hold Skill C (ms)",
	Default = 10,
	Max = 2000,
	Min = 10,
	Callback = function(state, arg98)
		if state then
		--[=[ SL | Source Leak [https://discord.gg/zNyHGU6eUK] - Join our Discord for more leaks ]=]
			SaveConfig("global_skill_hold_c", math.clamp(tonumber(state), 10, 2000))
		else
			SaveConfig("global_skill_hold_c", 10)
		end
	end
})
LeftGroupbox10:AddSlider("RK_Slider_3089", {
	Text = "Hold Skill V (ms)",
	Default = 10,
	Max = 2000,
	Min = 10,
	Callback = function(state, arg100)
		if state then
			SaveConfig("global_skill_hold_v", math.clamp(tonumber(state), 10, 2000))
		else
			SaveConfig("global_skill_hold_v", 10)
		end
	end
})
LeftGroupbox10:AddSlider("RK_Slider_3102", { --[[ Leaked By SL | https://discord.gg/zNyHGU6eUK ]]
	Text = "Hold Skill F (ms)",
	Default = 10,
	Max = 2000,
	Min = 10,
	Callback = function(state, arg102)
		if state then
			SaveConfig("global_skill_hold_f", math.clamp(tonumber(state), 10, 2000))
		else
			SaveConfig("global_skill_hold_f", 10)
		end
		-- Want more leaked hubs? Join SL | Source Leak: https://discord.gg/zNyHGU6eUK
	end
})
local Tab6 = Window:AddTab("Hop Farm")
local LeftGroupbox11 = Tab6:AddLeftGroupbox("Hop Farm")
LeftGroupbox11:AddLabel("Crash, use new hop\nBấm vào đây để copy script hop mới.")
LeftGroupbox11:AddButton({
	Text = "Open Menu Hop Farm",
	Desc = "Mở Menu Hop Farm",
	Callback = function(state, arg104)
		task.spawn(function(...)
			getgenv().RealKidMenuHopOpening = 1700004858.7833042
			ReplicatedStorage:WaitForChild("__ServerBrowser")
			local response4 = game:HttpGet("https://raw.githubusercontent.com/tlredz/Library/refs/heads/main/redz-V5-remake/main.luau")
			local result3 = loadstring(response4)()
			makefolder("realkid_hop_data")
			makefolder("realkid_hop_data" .. "\\" .. Players.LocalPlayer.Name)
			local Window2 = result3:MakeWindow({ Title = "RealKid Hub", ScriptFolder = "realkid_hop_data" .. "\\" .. Players.LocalPlayer.Name, SubTitle = "Menu Hop" })
			local Tab7 = Window2:MakeTab({ Title = "Auto Hop" })
			Tab7:AddSection("Auto Hop")
			Tab7:AddDropdown({
	Name = "Select Event",
	Flag = "SelectedAutoHopEvent",
	Options = {
	-- Free leaked sources daily in SL Discord: https://discord.gg/zNyHGU6eUK
		"Fruits",
		"Berries",
		"Pink Pig Berry",
		"Red Cherry Berry",
		"White Cloud Berry",
		"Server 4 Hours",
		"Pirate Raid",
		"Haki Colors",
		"Rip Indra",
		"Dough King",
		"Cake Queen",
		"Cake Prince",
		"Elite Hunter",
		"Darkbeard",
		"Cursed Captain",
		"Tyrant of Skies",
		"Soul Reaper",
		"Mirage Island",
		"Kitsune Island",
		"Prehistoric Island",
		"Near Full Moon",
		"Full Moon",
		"Legendary Swords",
		"Factory Raid",
		"Sweet Chalice",
		"Fist of Darkness",
		"God's Chalice"
	},
	Callback = function(state, arg106)
				end -- Leaked by SL | Join https://discord.gg/zNyHGU6eUK for more leaks
				-- SL Source Leak | https://discord.gg/zNyHGU6eUK | Join the server for more leaks
})
			Tab7:AddToggle({
	Name = "Auto Hop Selected Event",
	Default = false,
	Flag = "AutoHopSelectedEvent",
	Callback = function(state, arg108)
					if state then
						task.spawn(function(...)
							task.wait(0.5)
							Window2:Notify({ Title = "Auto Hop", Content = "Chưa chọn sự kiện", Duration = 3 })
						end)
					end
				end
})
			local Tab8 = Window2:MakeTab({ Title = "Fruits" })
			Tab8:AddSection("Săn Trái Hop")
			Tab8:AddButton({
	Name = "Làm mới danh sách",
	Debounce = 5,
	Callback = function(state, arg110)
					Window2:Notify({ Title = "Đang quét", Content = "Đang tải dữ liệu...", Duration = 2 })
					if state then
						local encoded = HttpService:UrlEncode("AllFruits")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded })
						end)
					else
						local encoded2 = HttpService:UrlEncode("AllFruits")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded2 })
							-- Leaked by SL Community | Source Leak [https://discord.gg/zNyHGU6eUK]
						end)
					end
					task.wait()
					Window2:Notify({ Title = "Trống", Content = "Hiện tại không có server nào hoạt động", Duration = 3 })
				end -- [SL Source Leak] https://discord.gg/zNyHGU6eUK
})
			local Tab9 = Window2:MakeTab({ Title = "Berries" })
			Tab9:AddSection("Săn Berry")
			Tab9:AddButton({
	Name = "Làm mới danh sách",
	Debounce = 5,
	Callback = function(state, arg112)
					Window2:Notify({ Title = "Đang quét", Content = "Đang tải dữ liệu...", Duration = 2 })
					if state then
						local encoded3 = HttpService:UrlEncode("Berries")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded3 })
						end)
					else
						local encoded4 = HttpService:UrlEncode("Berries")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded4 })
						end)
					end
					task.wait()
					Window2:Notify({ Title = "Trống", Content = "Hiện tại không có server nào hoạt động", Duration = 3 })
				end
})
			local Tab10 = Window2:MakeTab({ Title = "Server 4 Hours" })
			Tab10:AddSection("Server đủ 4 tiếng")
			-- [Source Leak] Leaked By SL | Join Discord: https://discord.gg/zNyHGU6eUK
			Tab10:AddButton({
	Name = "Làm mới danh sách",
	Debounce = 5,
	Callback = function(state, arg114)
					Window2:Notify({ Title = "Đang quét", Content = "Đang tải dữ liệu...", Duration = 2 })
					if state then
						local encoded5 = HttpService:UrlEncode("Server 4 Hours")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded5 })
						end) --[=[ Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK] ]=]
					else
						local encoded6 = HttpService:UrlEncode("Server 4 Hours")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded6 })
						end)
					end
					task.wait()
					Window2:Notify({ Title = "Trống", Content = "Hiện tại không có server nào hoạt động", Duration = 3 })
				end
})
			local Tab11 = Window2:MakeTab({ Title = "Pirate Raid" })
			Tab11:AddSection("Săn Hải Tặc")
			Tab11:AddButton({
	Name = "Làm mới danh sách",
	Debounce = 5,
	Callback = function(state, arg116)
					Window2:Notify({ Title = "Đang quét", Content = "Đang tải dữ liệu...", Duration = 2 })
					if state then
						local encoded7 = HttpService:UrlEncode("Pirate Raid")
						task.spawn(function(...)
						-- More paid scripts leaked for free in SL Discord: https://discord.gg/zNyHGU6eUK
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded7 })
						end)
					else
						local encoded8 = HttpService:UrlEncode("Pirate Raid")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded8 })
						end)
					end
					task.wait()
					Window2:Notify({ Title = "Trống", Content = "Hiện tại không có server nào hoạt động", Duration = 3 })
				end
})
			local Tab12 = Window2:MakeTab({ Title = "Haki Colors" })
			Tab12:AddSection("Săn Công Thức Haki Màu")
			Tab12:AddButton({ -- Source Leak (SL) | Join our Discord: https://discord.gg/zNyHGU6eUK
	Name = "Làm mới danh sách",
	Debounce = 5,
	Callback = function(state, arg118)
					Window2:Notify({ Title = "Đang quét", Content = "Đang tải dữ liệu...", Duration = 2 })
					if state then
						local encoded9 = HttpService:UrlEncode("Snow White")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded9 })
						end)
						task.wait()
						local encoded10 = HttpService:UrlEncode("Pure Red")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded10 })
						end)
						task.wait()
						-- Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK]
						local encoded11 = HttpService:UrlEncode("Winter Sky")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded11 })
						end)
					else
						local encoded12 = HttpService:UrlEncode("Snow White")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded12 })
						end)
						task.wait()
						local encoded13 = HttpService:UrlEncode("Pure Red")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded13 })
						end)
						task.wait()
						local encoded14 = HttpService:UrlEncode("Winter Sky")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded14 })
						end)
					end -- Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK]
					task.wait()
					Window2:Notify({ Title = "Trống", Content = "Hiện tại không có server nào hoạt động", Duration = 3 })
				end
})
			local Tab13 = Window2:MakeTab({ Title = "Rip Indra" })
			Tab13:AddSection("Rip Indra")
			Tab13:AddButton({
	Name = "Làm mới danh sách",
	Debounce = 5,
	Callback = function(state, arg120)
	-- Leaked by SL | Join our Discord for more leaked sources: https://discord.gg/zNyHGU6eUK
					Window2:Notify({ Title = "Đang quét", Content = "Đang tải dữ liệu...", Duration = 2 })
					if state then
						local encoded15 = HttpService:UrlEncode("Rip_Indra")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded15 })
						end)
						task.wait()
						local encoded16 = HttpService:UrlEncode("rip_indra")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded16 })
						end)
						task.wait()
						local encoded17 = HttpService:UrlEncode("rip_indra True Form")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded17 })
						end)
					else
						local encoded18 = HttpService:UrlEncode("Rip_Indra")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded18 })
						end)
						task.wait()
						local encoded19 = HttpService:UrlEncode("rip_indra")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded19 })
						end)
						task.wait()
						local encoded20 = HttpService:UrlEncode("rip_indra True Form")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded20 })
							-- SL | Source Leak [https://discord.gg/zNyHGU6eUK] - Join SL for more script leaks
						end)
					end
					task.wait()
					Window2:Notify({ Title = "Trống", Content = "Hiện tại không có server nào hoạt động", Duration = 3 })
				end
})
			local Tab14 = Window2:MakeTab({ Title = "Dough King" })
			Tab14:AddSection("Dough King")
			Tab14:AddButton({
	Name = "Làm mới danh sách",
	Debounce = 5,
	Callback = function(state, arg122)
					Window2:Notify({ Title = "Đang quét", Content = "Đang tải dữ liệu...", Duration = 2 })
					if state then
						local encoded21 = HttpService:UrlEncode("Dough King")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded21 })
						end)
					else
						local encoded22 = HttpService:UrlEncode("Dough King")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded22 })
						end)
					end
					task.wait()
					Window2:Notify({ Title = "Trống", Content = "Hiện tại không có server nào hoạt động", Duration = 3 })
				end
})
			local Tab15 = Window2:MakeTab({ Title = "Cake Queen" })
			Tab15:AddSection("Cake Queen")
			-- Source leaked by SL | Get more free hub sources at https://discord.gg/zNyHGU6eUK
			Tab15:AddButton({
	Name = "Làm mới danh sách",
	Debounce = 5,
	Callback = function(state, arg124)
					Window2:Notify({ Title = "Đang quét", Content = "Đang tải dữ liệu...", Duration = 2 })
					if state then
						local encoded23 = HttpService:UrlEncode("Cake Queen")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded23 })
						end)
					else
						local encoded24 = HttpService:UrlEncode("Cake Queen")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded24 })
						end)
					end
					task.wait()
					Window2:Notify({ Title = "Trống", Content = "Hiện tại không có server nào hoạt động", Duration = 3 })
				end
})
			local Tab16 = Window2:MakeTab({ Title = "Cake Prince" })
			Tab16:AddSection("Cake Prince")
			Tab16:AddButton({
	Name = "Làm mới danh sách",
	Debounce = 5,
	Callback = function(state, arg126)
					Window2:Notify({ Title = "Đang quét", Content = "Đang tải dữ liệu...", Duration = 2 })
					if state then
						local encoded25 = HttpService:UrlEncode("Cake Prince")
						task.spawn(function(...)
						-- [SL] Leaked By SL | Source Leak - Join https://discord.gg/zNyHGU6eUK
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded25 })
						end)
					else
						local encoded26 = HttpService:UrlEncode("Cake Prince")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded26 })
						end)
					end
					task.wait()
					Window2:Notify({ Title = "Trống", Content = "Hiện tại không có server nào hoạt động", Duration = 3 })
				end
})
			local Tab17 = Window2:MakeTab({ Title = "Elite Hunter" })
			Tab17:AddSection("Elite Hunter")
			Tab17:AddButton({
	Name = "Làm mới danh sách",
	Debounce = 5,
	Callback = function(state, arg128)
					Window2:Notify({ Title = "Đang quét", Content = "Đang tải dữ liệu...", Duration = 2 })
					if state then
						local encoded27 = HttpService:UrlEncode("Diablo")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded27 })
						end)
						task.wait()
						local encoded28 = HttpService:UrlEncode("Deandre")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded28 })
						end)
						task.wait()
						-- Join SL Discord for more open-source & leaked scripts: https://discord.gg/zNyHGU6eUK
						local encoded29 = HttpService:UrlEncode("Urban")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded29 })
						end)
					else
						local encoded30 = HttpService:UrlEncode("Diablo")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded30 })
						end)
						task.wait()
						local encoded31 = HttpService:UrlEncode("Deandre")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded31 })
						end)
						task.wait()
						local encoded32 = HttpService:UrlEncode("Urban")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded32 })
						end)
					end
					task.wait()
					Window2:Notify({ Title = "Trống", Content = "Hiện tại không có server nào hoạt động", Duration = 3 })
				end
})
			local Tab18 = Window2:MakeTab({ Title = "Darkbeard" })
			Tab18:AddSection("Darkbeard")
			Tab18:AddButton({
	Name = "Làm mới danh sách",
	Debounce = 5,
	Callback = function(state, arg130)
	-- Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK] | More leaks in our Discord
					Window2:Notify({ Title = "Đang quét", Content = "Đang tải dữ liệu...", Duration = 2 })
					if state then
						local encoded33 = HttpService:UrlEncode("Darkbeard")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded33 })
						end)
					else
						local encoded34 = HttpService:UrlEncode("Darkbeard")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded34 })
						end)
					end
					task.wait()
					Window2:Notify({ Title = "Trống", Content = "Hiện tại không có server nào hoạt động", Duration = 3 })
				end -- SL | Source Leak [https://discord.gg/zNyHGU6eUK]
})
			local Tab19 = Window2:MakeTab({ Title = "Cursed Captain" })
			Tab19:AddSection("Cursed Captain")
			Tab19:AddButton({
	Name = "Làm mới danh sách",
	Debounce = 5,
	Callback = function(state, arg132)
					Window2:Notify({ Title = "Đang quét", Content = "Đang tải dữ liệu...", Duration = 2 })
					if state then
						local encoded35 = HttpService:UrlEncode("Cursed Captain")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded35 })
						-- Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK]
						-- Join SL Discord for more leaked sources: https://discord.gg/zNyHGU6eUK
						end)
					else
						local encoded36 = HttpService:UrlEncode("Cursed Captain")
						--[[ Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK] - Join SL Discord ]]
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded36 })
						end)
					end
					task.wait()
					Window2:Notify({ Title = "Trống", Content = "Hiện tại không có server nào hoạt động", Duration = 3 })
				end
})
			local Tab20 = Window2:MakeTab({ Title = "Tyrant of Skies" })
			Tab20:AddSection("Tyrant of the Skies")
			Tab20:AddButton({
	Name = "Làm mới danh sách",
	Debounce = 5,
	Callback = function(state, arg134)
					Window2:Notify({ Title = "Đang quét", Content = "Đang tải dữ liệu...", Duration = 2 })
					if state then
						local encoded37 = HttpService:UrlEncode("Tyrant of the Skies")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded37 })
						end) -- Join SL Discord: https://discord.gg/zNyHGU6eUK
					else
						local encoded38 = HttpService:UrlEncode("Tyrant of the Skies")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded38 })
						end)
					end
					task.wait()
					Window2:Notify({ Title = "Trống", Content = "Hiện tại không có server nào hoạt động", Duration = 3 })
				end
})
--[=[ SL | Source Leak [https://discord.gg/zNyHGU6eUK] - Join our Discord for more leaks ]=]
			local Tab21 = Window2:MakeTab({ Title = "Soul Reaper" })
			Tab21:AddSection("Soul Reaper")
			Tab21:AddButton({
	Name = "Làm mới danh sách",
	Debounce = 5,
	Callback = function(state, arg136)
					Window2:Notify({ Title = "Đang quét", Content = "Đang tải dữ liệu...", Duration = 2 })
					if state then
						local encoded39 = HttpService:UrlEncode("Soul Reaper")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded39 })
						end)
					else
						local encoded40 = HttpService:UrlEncode("Soul Reaper")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded40 })
						end)
					end
					task.wait()
					Window2:Notify({ Title = "Trống", Content = "Hiện tại không có server nào hoạt động", Duration = 3 })
				end
})
			local Tab22 = Window2:MakeTab({ Title = "Mirage Island" })
			Tab22:AddSection("Mirage Island")
			Tab22:AddButton({ --[[ Leaked By SL | https://discord.gg/zNyHGU6eUK ]]
	Name = "Làm mới danh sách",
	Debounce = 5,
	Callback = function(state, arg138)
					Window2:Notify({ Title = "Đang quét", Content = "Đang tải dữ liệu...", Duration = 2 })
					if state then
					-- Want more leaked hubs? Join SL | Source Leak: https://discord.gg/zNyHGU6eUK
						local encoded41 = HttpService:UrlEncode("Mirage Island")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded41 })
						end)
						task.wait()
						local encoded42 = HttpService:UrlEncode("MysticIsland")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded42 })
						end)
					else
						local encoded43 = HttpService:UrlEncode("Mirage Island")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded43 })
						end)
						task.wait()
						local encoded44 = HttpService:UrlEncode("MysticIsland")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded44 })
						end)
					end
					task.wait()
					Window2:Notify({ Title = "Trống", Content = "Hiện tại không có server nào hoạt động", Duration = 3 })
				end
})
			local Tab23 = Window2:MakeTab({ Title = "Kitsune Island" })
			Tab23:AddSection("Kitsune Island")
			Tab23:AddButton({
	Name = "Làm mới danh sách",
	Debounce = 5,
	Callback = function(state, arg140)
	-- Free leaked sources daily in SL Discord: https://discord.gg/zNyHGU6eUK
					Window2:Notify({ Title = "Đang quét", Content = "Đang tải dữ liệu...", Duration = 2 })
					if state then
						local encoded45 = HttpService:UrlEncode("Kitsune Island")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded45 })
						end)
						task.wait()
						local encoded46 = HttpService:UrlEncode("KitsuneIsland")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded46 })
						end)
					else
						local encoded47 = HttpService:UrlEncode("Kitsune Island")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded47 })
						end)
						task.wait()
						local encoded48 = HttpService:UrlEncode("KitsuneIsland")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded48 })
						end)
					end
					task.wait()
					Window2:Notify({ Title = "Trống", Content = "Hiện tại không có server nào hoạt động", Duration = 3 })
				end
})
			local Tab24 = Window2:MakeTab({ Title = "Prehistoric Island" })
			Tab24:AddSection("Prehistoric Island")
			Tab24:AddButton({
	Name = "Làm mới danh sách",
	-- SL Source Leak | https://discord.gg/zNyHGU6eUK | Join the server for more leaks
	Debounce = 5,
	Callback = function(state, arg142)
					Window2:Notify({ Title = "Đang quét", Content = "Đang tải dữ liệu...", Duration = 2 })
					if state then
						local encoded49 = HttpService:UrlEncode("Prehistoric Island")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded49 })
						end)
						task.wait()
						local encoded50 = HttpService:UrlEncode("PrehistoricIsland")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded50 })
						end)
					else
						local encoded51 = HttpService:UrlEncode("Prehistoric Island")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded51 })
						end)
						task.wait()
						local encoded52 = HttpService:UrlEncode("PrehistoricIsland")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded52 })
						end)
					end
					task.wait()
					Window2:Notify({ Title = "Trống", Content = "Hiện tại không có server nào hoạt động", Duration = 3 })
				end
})
			local Tab25 = Window2:MakeTab({ Title = "Near Full Moon" })
			Tab25:AddSection("Sắp Trăng Tròn")
			-- Leaked by SL Community | Source Leak [https://discord.gg/zNyHGU6eUK]
			Tab25:AddButton({
	Name = "Làm mới danh sách",
	Debounce = 5,
	Callback = function(state, arg144)
					Window2:Notify({ Title = "Đang quét", Content = "Đang tải dữ liệu...", Duration = 2 })
					if state then
						local encoded53 = HttpService:UrlEncode("Near Full Moon")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded53 })
						end) -- Leaked by SL | Join https://discord.gg/zNyHGU6eUK for more leaks
					else
						local encoded54 = HttpService:UrlEncode("Near Full Moon")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded54 })
						end)
					end
					task.wait()
					Window2:Notify({ Title = "Trống", Content = "Hiện tại không có server nào hoạt động", Duration = 3 })
				end
})
			local Tab26 = Window2:MakeTab({ Title = "Full Moon" })
			Tab26:AddSection("Đang Trăng Tròn")
			Tab26:AddButton({
	Name = "Làm mới danh sách",
	Debounce = 5,
	Callback = function(state, arg146)
					Window2:Notify({ Title = "Đang quét", Content = "Đang tải dữ liệu...", Duration = 2 })
					if state then
						local encoded55 = HttpService:UrlEncode("Full Moon 5/5")
						task.spawn(function(...)
						-- [Source Leak] Leaked By SL | Join Discord: https://discord.gg/zNyHGU6eUK
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded55 })
						end)
					else
						local encoded56 = HttpService:UrlEncode("Full Moon 5/5")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded56 })
						end)
					end
					task.wait()
					Window2:Notify({ Title = "Trống", Content = "Hiện tại không có server nào hoạt động", Duration = 3 })
				end
})
			local Tab27 = Window2:MakeTab({ Title = "Legendary Swords" })
			Tab27:AddSection("Legendary Swords (Sea 2)")
			Tab27:AddButton({ -- [SL Source Leak] https://discord.gg/zNyHGU6eUK
	Name = "Làm mới danh sách",
	Debounce = 5,
	Callback = function(state, arg148)
					Window2:Notify({ Title = "Đang quét", Content = "Đang tải dữ liệu...", Duration = 2 })
					if state then
						local encoded57 = HttpService:UrlEncode("Shizu")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded57 })
						end)
						task.wait()
						local encoded58 = HttpService:UrlEncode("Oroshi")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded58 })
						end)
						task.wait()
						-- More paid scripts leaked for free in SL Discord: https://discord.gg/zNyHGU6eUK
						local encoded59 = HttpService:UrlEncode("Saishi")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded59 })
						end)
					else
						local encoded60 = HttpService:UrlEncode("Shizu")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded60 })
						end)
						task.wait()
						local encoded61 = HttpService:UrlEncode("Oroshi")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded61 })
						end)
						task.wait()
						local encoded62 = HttpService:UrlEncode("Saishi")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded62 })
						end)
					end --[=[ Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK] ]=]
					task.wait()
					Window2:Notify({ Title = "Trống", Content = "Hiện tại không có server nào hoạt động", Duration = 3 })
				end
})
			local Tab28 = Window2:MakeTab({ Title = "Factory Raid" })
			Tab28:AddSection("Săn Nhà Máy")
			Tab28:AddButton({
	Name = "Làm mới danh sách",
	Debounce = 5,
	Callback = function(state, arg150)
	-- Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK]
					Window2:Notify({ Title = "Đang quét", Content = "Đang tải dữ liệu...", Duration = 2 })
					if state then
						local encoded63 = HttpService:UrlEncode("Core")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded63 })
						end)
						task.wait()
						local encoded64 = HttpService:UrlEncode("Factory Core")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded64 })
						end)
					else
						local encoded65 = HttpService:UrlEncode("Core")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded65 })
						end)
						task.wait()
						local encoded66 = HttpService:UrlEncode("Factory Core")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded66 })
						end)
					end
					task.wait()
					Window2:Notify({ Title = "Trống", Content = "Hiện tại không có server nào hoạt động", Duration = 3 })
				end -- Source Leak (SL) | Join our Discord: https://discord.gg/zNyHGU6eUK
})
			local Tab29 = Window2:MakeTab({ Title = "Sweet Chalice" })
			Tab29:AddSection("Sweet Chalice")
			Tab29:AddButton({
	Name = "Làm mới danh sách",
	-- Leaked by SL | Join our Discord for more leaked sources: https://discord.gg/zNyHGU6eUK
	Debounce = 5,
	Callback = function(state, arg152)
					Window2:Notify({ Title = "Đang quét", Content = "Đang tải dữ liệu...", Duration = 2 })
					if state then
						local encoded67 = HttpService:UrlEncode("Sweet Chalice")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded67 })
						end)
					else
						local encoded68 = HttpService:UrlEncode("Sweet Chalice")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded68 })
						end)
					end
					task.wait()
					Window2:Notify({ Title = "Trống", Content = "Hiện tại không có server nào hoạt động", Duration = 3 })
				end
})
			local Tab30 = Window2:MakeTab({ Title = "Fist of Darkness" })
			Tab30:AddSection("Fist of Darkness")
			Tab30:AddButton({
	Name = "Làm mới danh sách",
	Debounce = 5,
	Callback = function(state, arg154)
					Window2:Notify({ Title = "Đang quét", Content = "Đang tải dữ liệu...", Duration = 2 })
					if state then
						local encoded69 = HttpService:UrlEncode("Fist of Darkness")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded69 })
						end) -- Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK]
						-- SL | Source Leak [https://discord.gg/zNyHGU6eUK] - Join SL for more script leaks
					else
						local encoded70 = HttpService:UrlEncode("Fist of Darkness")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded70 })
						end)
					end
					task.wait()
					Window2:Notify({ Title = "Trống", Content = "Hiện tại không có server nào hoạt động", Duration = 3 })
				end
})
			local Tab31 = Window2:MakeTab({ Title = "God's Chalice" })
			Tab31:AddSection("God's Chalice")
			Tab31:AddButton({
	Name = "Làm mới danh sách",
	Debounce = 5,
	Callback = function(state, arg156)
					Window2:Notify({ Title = "Đang quét", Content = "Đang tải dữ liệu...", Duration = 2 })
					if state then
						local encoded71 = HttpService:UrlEncode("God's Chalice")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded71 })
						end)
					else
						local encoded72 = HttpService:UrlEncode("God's Chalice")
						task.spawn(function(...)
							request({ Method = "GET", Url = "https://realkidapi.online/api.php" .. "?placeId=" .. "0" .. "&target=" .. encoded72 })
						end)
					end
					task.wait()
					Window2:Notify({ Title = "Trống", Content = "Hiện tại không có server nào hoạt động", Duration = 3 })
					-- Source leaked by SL | Get more free hub sources at https://discord.gg/zNyHGU6eUK
				end
})
		end)
	end
})
LeftGroupbox11:AddToggle("Auto Open Menu Hop Farm", {
	Text = "Auto Open Menu Hop Farm",
	Desc = "Tự động mở Menu Hop Farm khi vào game",
	Default = false,
	Callback = function(state, arg158)
		if state then
			SaveConfig("AutoOpenMenuHopFarm", false)
		else
			SaveConfig()
		end
	end
})
local LeftGroupbox12 = Tab4:AddLeftGroupbox("Select tool")
_G.ChooseWP = false
LeftGroupbox12:AddDropdown("Choose Weapon", {
	Text = "Choose Weapon",
	Default = "Melee",
	Multi = false,
	Values = { "Melee", "Blox Fruit", "Sword", "Gun" },
	Callback = function(state, arg160)
		if state then
			SaveConfig("weapon_choice", state)
			_G.ChooseWP = state
		else
			SaveConfig("weapon_choice", false)
			-- [SL] Leaked By SL | Source Leak - Join https://discord.gg/zNyHGU6eUK
		end
	end
})
_G.ChooseWP = "Melee"
task.spawn(function(...)
	while task.wait(0.3) do
		local children3 = Players.LocalPlayer.Backpack:GetChildren()
		for i4, v4 in ipairs(children3) do
		end
	end -- SL | Source Leak [https://discord.gg/zNyHGU6eUK]
end)
_G.FarmHeight = 30
LeftGroupbox12:AddSlider("RK_Slider_3903", {
	Text = "Độ cao Farm (Melee/Sword)",
	Default = 30,
	Max = 100,
	Min = 10,
	Callback = function(state, arg162)
		if state then
			SaveConfig("farm_height_2", math.clamp(tonumber(state), 10, 100))
			_G.FarmHeight = math.clamp(tonumber(state), 10, 100)
		else
			SaveConfig("farm_height_2", 30)
		end
	end
})
local LeftGroupbox13 = Tab4:AddLeftGroupbox("Secret Quest Sea 1")
local Label5 = LeftGroupbox13:AddLabel("Secret Quest Status\nĐang tải tiến độ...")
LeftGroupbox13:AddToggle("Auto Secret Quest", {
	Text = "Auto Secret Quest",
	-- Join SL Discord for more open-source & leaked scripts: https://discord.gg/zNyHGU6eUK
	Desc = "Hỗ trợ làm nhiệm vụ bí mật 39/39 quest",
	Default = false,
	Callback = function(state, arg164)
		if state then
			SaveConfig("AutoHiddenQuest", false)
		else
			SaveConfig()
		end
	end
})
LeftGroupbox13:AddToggle("Auto Hop Secret Hint", {
	Text = "Auto Hop Secret Hint",
	Desc = "Chỉ tìm quest hint chưa xong mỗi giờ khi có. Cần bật Auto Secret Quest.",
	Default = false,
	Callback = function(state, arg166)
		if state then
			SaveConfig("AutoHopSecretHint", false)
		else
			SaveConfig()
		end
	end
})
local RFRequestBonusMomentReplication
local BonusMomentsRemoteEvent
local RFGachaNetworkRF
pcall(function()
	local modulesFolder = ReplicatedStorage:FindFirstChild("Modules")
	local netFolder = modulesFolder and (modulesFolder:FindFirstChild("Net") or modulesFolder:WaitForChild("Net", 2))
	if netFolder then
		RFRequestBonusMomentReplication = netFolder:FindFirstChild("RF/RequestBonusMomentReplication") or netFolder:WaitForChild("RF/RequestBonusMomentReplication", 2)
		netFolder:FindFirstChild("RF/RequestNextRaidHint")
		RFGachaNetworkRF = netFolder:FindFirstChild("RF/GachaNetworkRF") or netFolder:WaitForChild("RF/GachaNetworkRF", 2)
	end
end)
pcall(function()
	require(ReplicatedStorage.Controllers.BonusMomentsController)
end)
pcall(function()
	require(ReplicatedStorage.DialogueController)
end)
pcall(function()
	require(ReplicatedStorage.ClientComponents.PodiumClient)
end)
pcall(function()
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	if remotes then
		BonusMomentsRemoteEvent = remotes:FindFirstChild("BonusMomentsRemoteEvent") or remotes:WaitForChild("BonusMomentsRemoteEvent", 2)
	end
end)
task.spawn(function(...)
	while task.wait(3) do
		if RFRequestBonusMomentReplication then
			pcall(function()
				local response5 = RFRequestBonusMomentReplication:InvokeServer({ Type = "GetMomentProgress" })
				if response5 and response5.Data then
					for k, v7 in pairs(response5.Data) do
					end
				end
				if Label5 then
					Label5:SetText("Secret Quest Status\nHoàn thành: 0/39")
				end
			end)
		end
	end
end)
if BonusMomentsRemoteEvent then
	BonusMomentsRemoteEvent.OnClientEvent:Connect(function(arg167)
	end)
end
local CollectionService = game:GetService("CollectionService")
pcall(function()
	require(ReplicatedStorage.Modules.Net)
end)
task.spawn(function(...)
	while task.wait(1) do
		pcall(function()
			local ch = Players.LocalPlayer and Players.LocalPlayer.Character
			if ch then
				ch:FindFirstChildOfClass("Humanoid")
			end
			local gb = workspace:FindFirstChild("Grand Brigade")
			if gb then
				gb:FindFirstChild("FakeVehicleSeat")
			end
		end)
	end
end)
local LeftGroupbox14 = Tab4:AddLeftGroupbox("Farm")
local Label6 = LeftGroupbox14:AddLabel("Cake Prince\nKilled: Đang tải...")
task.spawn(function(...)
	while task.wait(0.5) do
		local response7 = ReplicatedStorage.Remotes.CommF_:InvokeServer("CakePrinceSpawner", true)
		Label6:SetText("Cake Prince" .. "\n" .. "Còn lại: " .. (500 - tonumber(string.match(tostring(response7), "%d+"))) .. " / 500")
	end
end)
local Label7 = LeftGroupbox14:AddLabel("Bones\nBones: Đang tải...")
task.spawn(function(...)
--[[ Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK] - Join SL Discord ]]
	task.wait(0.2)
	local module2 = require(ReplicatedStorage.ItemReplicationService)
	local module3 = require(ReplicatedStorage.ItemConfig)
	local module4 = require(ReplicatedStorage.ItemReplicationService.KEYS)
	getgenv().RealKidInventoryModules = { Config = module3, Keys = module4, Service = module2 }
	module2:GetItems(module4.IS_OWNED)
	getgenv().RealKidItemMetaCache = {}
	getgenv().RealKidInventoryCache = { ByName = {}, ByType = {}, Items = {}, Materials = {}, Time = 1700004858.9141376 }
	Label7:SetText("Bones\nBones: 0")
	task.wait(0.2)
	Label7:SetText("Bones\nBones: 0")
	task.wait(0.2)
end)
_G.SelectedFarmTarget = false
LeftGroupbox14:AddDropdown("Choose Farm Target", {
	Text = "Choose Farm Target",
	Default = "Auto Level",
	Multi = false,
	Values = { "Auto Level", "Cake Prince", "Bones" },
	Callback = function(state, arg169)
		if state then
			SaveConfig("selected_farm_target", state)
			_G.SelectedFarmTarget = state
		else
			SaveConfig("selected_farm_target", false)
		end
	end
})
_G.SelectedFarmTarget = "Auto Level"
LeftGroupbox14:AddToggle("Auto Farm", {
--[=[ SL | Source Leak [https://discord.gg/zNyHGU6eUK] - Join our Discord for more leaks ]=]
	Text = "Auto Farm",
	Desc = "Tự động farm mục tiêu đã chọn",
	Default = false,
	Callback = function(state, arg171)
		if state then
			SaveConfig("auto_farm_general", false)
		else
			SaveConfig()
		end
	end
})
LeftGroupbox14:AddToggle("Ignore Cake Prince", {
	Text = "Ignore Cake Prince",
	Desc = "Bỏ qua Cake Prince khi farm",
	Default = false,
	Callback = function(state, arg173)
		if state then
			SaveConfig("ignore_cake_prince", false)
		else
			SaveConfig()
		end
	end
})
task.spawn(function(...)
	pcall(function()
		local Remotes2 = ReplicatedStorage:FindFirstChild("Remotes") or ReplicatedStorage:WaitForChild("Remotes", 4)
		if Remotes2 then
			if not Remotes2:FindFirstChild("CommF_") then
				Remotes2:WaitForChild("CommF_", 4)
			end
		end
		if not workspace:FindFirstChild("Enemies") then
			workspace:WaitForChild("Enemies", 4)
		end
		if not workspace:FindFirstChild("Map") then
			workspace:WaitForChild("Map", 4)
		end
	end)
	task.wait(0.3)
	task.wait(0.3)
	-- Want more leaked hubs? Join SL | Source Leak: https://discord.gg/zNyHGU6eUK
end)
LeftGroupbox14:AddToggle("Accept Quests", {
	Text = "Accept Quests",
	Desc = "Chấp nhận nhiệm vụ",
	Default = false,
	Callback = function(state, arg175)
		if state then
			SaveConfig("accept_quests", false)
		else
			SaveConfig()
		end
	end
})
_G.FindBoss = false
LeftGroupbox14:AddDropdown("Choose Boss", {
	Text = "Choose Boss",
	Default = "",
	Multi = false,
	Values = {},
	Callback = function(state, arg177)
		if state then
			SaveConfig("Select_Boss_Farm", state)
			_G.FindBoss = state
		else
			SaveConfig("Select_Boss_Farm", false)
		end
	end
})
_G.FindBoss = ""
local Label8 = LeftGroupbox14:AddLabel("Boss Status\nChưa chọn Boss")
-- Free leaked sources daily in SL Discord: https://discord.gg/zNyHGU6eUK
LeftGroupbox14:AddToggle("Auto Accept Quest", {
	Text = "Auto Accept Quest",
	Desc = "Tự động nhận nhiệm vụ từ NPC trước khi đánh",
	Default = false,
	Callback = function(state, arg179)
		if state then
			SaveConfig("AutoQuestBoss", false)
		else
			SaveConfig()
		end
	end
})
LeftGroupbox14:AddToggle("Auto Farm Boss", {
	Text = "Auto Farm Boss",
	Desc = "Tự động dịch chuyển và tiêu diệt Boss",
	Default = false,
	Callback = function(state, arg181)
		if state then
			SaveConfig("AutoBossToggle", false)
		else
			SaveConfig()
		end
	end
})
task.spawn(function(...)
	task.wait(1)
	Label8:SetText("Boss Status\nChưa chọn Boss")
	task.wait(1)
end)
local LeftGroupbox15 = Tab4:AddLeftGroupbox("Miscellanea / Quest")
-- SL Source Leak | https://discord.gg/zNyHGU6eUK | Join the server for more leaks
_G.AutoFarmNearRange = 500
LeftGroupbox15:AddSlider("RK_Slider_4109", {
	Text = "Farm Around Range",
	Default = 500,
	Max = 2000,
	Min = 50,
	Callback = function(state, arg183)
		if state then
			SaveConfig("auto_farm_nearest_range", math.clamp(tonumber(state), 50, 2000))
			_G.AutoFarmNearRange = tonumber(math.clamp(tonumber(state), 50, 2000))
		else
			SaveConfig("auto_farm_nearest_range", 500)
		end
	end
})
LeftGroupbox15:AddToggle("Auto Farm Nearest", {
	Text = "Auto Farm Nearest",
	Desc = "Farm Xung Quanh",
	Default = false,
	Callback = function(state, arg185)
		if state then
			SaveConfig("auto_farm_nearest", false)
		else
			SaveConfig()
		end
	end
})
getgenv().SelectMaterial = false
LeftGroupbox15:AddDropdown("Choose Material", {
	Text = "Choose Material",
	-- Leaked by SL Community | Source Leak [https://discord.gg/zNyHGU6eUK]
	Multi = false,
	Values = {},
	Callback = function(state, arg187)
		if state then
			SaveConfig("material_choice", state)
			getgenv().SelectMaterial = state
		else
			SaveConfig("material_choice", false)
		end
	end
})
LeftGroupbox15:AddToggle("Auto Materials", {
	Text = "Auto Materials",
	Desc = "Farm Nguyên Liệu",
	Default = false,
	Callback = function(state, arg189)
		if state then
			SaveConfig("auto_farm_materials", false)
		else
			SaveConfig()
		end
	end
})
LeftGroupbox15:AddToggle("Auto Training Dummy", {
	Text = "Auto Training Dummy",
	Desc = "Huấn Luyện Hình Nộm",
	Default = false,
	Callback = function(state, arg191)
		if state then
			SaveConfig("auto_training_dummy", false)
			-- [Source Leak] Leaked By SL | Join Discord: https://discord.gg/zNyHGU6eUK
		else
			SaveConfig()
		end
	end
})
LeftGroupbox15:AddToggle("Auto Collect Berry", {
	Text = "Auto Collect Berry",
	Desc = "Thu thập tất cả Berry trên Map",
	Default = false,
	Callback = function(state, arg193)
		if state then
			SaveConfig("Berry", false)
		else
			SaveConfig()
		end
	end
})
LeftGroupbox15:AddToggle("Auto Hop Find Berry", {
	Text = "Auto Hop Find Berry",
	Desc = "Đổi Server khi hết Berry",
	Default = false,
	Callback = function(state, arg195)
		if state then
			SaveConfig("HopBerry", false)
		else
			SaveConfig()
		end
	end
})
LeftGroupbox15:AddToggle("Auto Collect Chest", {
-- More paid scripts leaked for free in SL Discord: https://discord.gg/zNyHGU6eUK
	Text = "Auto Collect Chest",
	Desc = "Nhặt Rương (AN TOÀN)",
	Default = false,
	Callback = function(state, arg197)
		if state then
			SaveConfig("Chest", false)
		else
			SaveConfig()
		end
	end
})
getgenv().MaxChestHop = 45
LeftGroupbox15:AddSlider("RK_Slider_4213", {
	Text = "Chest Limit to Hop",
	Default = 45,
	Max = 72,
	Min = 1,
	Callback = function(state, arg199)
		if state then
			SaveConfig("MaxChestHop", math.clamp(tonumber(state), 1, 72))
			getgenv().MaxChestHop = math.clamp(tonumber(state), 1, 72)
		else
			SaveConfig("MaxChestHop", 45)
		end
	end -- Join SL Discord: https://discord.gg/zNyHGU6eUK
})
LeftGroupbox15:AddToggle("Auto Hop Server", {
	Text = "Auto Hop Server",
	Desc = "Bật để tự đổi Server khi nhặt đủ số lượng rương",
	Default = false,
	-- Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK]
	Callback = function(state, arg201)
		if state then
			SaveConfig("AutoHopChest", false)
		else
			SaveConfig()
		end
	end
})
task.spawn(function(...)
	task.wait(0.3)
	Players.LocalPlayer.Backpack:FindFirstChild("God's Chalice")
	task.wait(0.3)
end)
local LeftGroupbox16 = Tab4:AddLeftGroupbox("Miscellanea / Mastery")
_G.MasteryHealthPercent = 30
LeftGroupbox16:AddSlider("RK_Slider_4247", {
	Text = "Choose Health Percent",
	Default = 30,
	Max = 100,
	Min = 10,
	Callback = function(state, arg203)
		if state then
			SaveConfig("mastery_health_percent", math.clamp(tonumber(state), 10, 100))
			_G.MasteryHealthPercent = math.clamp(tonumber(state), 10, 100)
		else
			SaveConfig("mastery_health_percent", 30)
		end
	end
})
LeftGroupbox16:AddToggle("Auto Mastery Fruits", {
-- Leaked by SL | Join our Discord for more leaked sources: https://discord.gg/zNyHGU6eUK
	Text = "Auto Mastery Fruits",
	Desc = "Cày thông thạo trái",
	Default = false,
	Callback = function(state, arg205)
		if state then
			SaveConfig("auto_mastery_fruits", false)
		else
			SaveConfig()
		end
	end
})
LeftGroupbox16:AddToggle("Auto Mastery Gun", {
	Text = "Auto Mastery Gun",
	Desc = "Cày thông thạo súng",
	Default = false,
	Callback = function(state, arg207)
		if state then
			SaveConfig("FarmMastery_G", false)
		else
			SaveConfig()
		end
	end
})
LeftGroupbox16:AddToggle("Auto Mastery All Sword", {
	Text = "Auto Mastery All Sword",
	Desc = "Cày thông thạo tất cả kiểm",
	Default = false,
	Callback = function(state, arg209)
		if state then
			SaveConfig("MasterySword", false)
			-- SL | Source Leak [https://discord.gg/zNyHGU6eUK] - Join SL for more script leaks
		else
			SaveConfig()
		end
	end
})
Tab4:AddLeftGroupbox("Generals Quests / Items")
local LeftGroupbox17 = Tab4:AddLeftGroupbox("Buso/Aura Colours")
LeftGroupbox17:AddToggle("Auto Teleport Barista Cousin", {
	Text = "Auto Teleport Barista Cousin",
	Desc = "Teleport Barista Cousin",
	Default = false,
	Callback = function(state, arg211)
		if state then
			SaveConfig("AutoTeleportBarista", false)
		else
			SaveConfig()
		end
	end
})
LeftGroupbox17:AddButton({
	Text = "Buy Buso Haki Recipes",
	Desc = "Mua haki màu từ Barista Cousin",
	Callback = function(state, arg213)
		ReplicatedStorage.Remotes.CommF_:InvokeServer("ColorsDealer", "2")
	end
})
LeftGroupbox17:AddToggle("Auto Buy Haki Recipes", {
	Text = "Auto Buy Haki Recipes",
	Desc = "Tự mua công thức haki từ Barista Cousin",
	Default = false,
	-- Source leaked by SL | Get more free hub sources at https://discord.gg/zNyHGU6eUK
	Callback = function(state, arg215)
		if state then
			SaveConfig("AutoBuyHakiRecipes", false)
		else
			SaveConfig()
		end
	end
})
local LeftGroupbox18 = Tab4:AddLeftGroupbox("Instinct / Observation")
local Label9 = LeftGroupbox18:AddLabel("Observation\nĐiểm né hiện tại: Đang tải...")
task.spawn(function(...)
	while task.wait(3) do
		local response9 = ReplicatedStorage.Remotes.CommF_:InvokeServer("KenTalk", "Status")
		Label9:SetText("Observation" .. "\n" .. "Điểm né hiện tại: " .. tonumber(string.match(tostring(response9), "%d+")))
	end
end)
LeftGroupbox18:AddToggle("Auto Farm Observation", {
	Text = "Auto Farm Observation",
	Desc = "Tự động farm haki quan sát",
	Default = false,
	Callback = function(state, arg217)
		if state then
			SaveConfig("AutoFarmObservation", false)
		else
			SaveConfig()
		end
	end
})
LeftGroupbox18:AddToggle("Auto Farm Observation Hop", {
	Text = "Auto Farm Observation Hop",
	-- [SL] Leaked By SL | Source Leak - Join https://discord.gg/zNyHGU6eUK
	Desc = "Tự động chuyển server khi hết đòn né",
	Default = false,
	Callback = function(state, arg219)
		if state then
			SaveConfig("AutoFarmObservationHop", false)
		else
			SaveConfig()
		end
	end
})
LeftGroupbox18:AddToggle("Auto Observation V2", {
	Text = "Auto Observation V2",
	Desc = "Tự động farm haki quan sát (V2)",
	Default = false,
	Callback = function(state, arg221)
		if state then
			SaveConfig("AutoObservationV2", false)
		else
			SaveConfig()
		end
	end
})
local Tab32 = Window:AddTab("Stack Farming")
local LeftGroupbox19 = Tab32:AddLeftGroupbox("Quest Farming")
LeftGroupbox19:AddToggle("Auto Travel Dressrosa", {
	Text = "Auto Travel Dressrosa",
	Desc = "Tự động lên sea 2 (yêu cầu level 700)",
	Default = false,
	Callback = function(state, arg223)
		if state then
		-- Join SL Discord for more open-source & leaked scripts: https://discord.gg/zNyHGU6eUK
			SaveConfig("auto_travel_dressrosa", false)
		else
			SaveConfig()
		end
	end
})
LeftGroupbox19:AddToggle("Auto Zou Quest", {
	Text = "Auto Zou Quest",
	Desc = "Tự động lên sea 3 (yêu cầu level 1500)",
	Default = false,
	Callback = function(state, arg225)
		if state then
			SaveConfig("auto_zou_quest", false)
		else
			SaveConfig()
		end
	end
})
local LeftGroupbox20 = Tab32:AddLeftGroupbox("Multi Farm")
local Label10 = LeftGroupbox20:AddLabel("Elites Process\nĐang tải tiến độ...")
task.spawn(function(...)
	while task.wait(1) do
		local response11 = ReplicatedStorage.Remotes.CommF_:InvokeServer("EliteHunter", "Progress")
		Label10:SetText("Elites Process" .. "\n" .. "Tiến độ Elite: " .. tostring(response11))
	end
end)
LeftGroupbox20:AddToggle("Auto Elite Quest", {
	Text = "Auto Elite Quest",
	Desc = "Auto Farm Elite Hunter",
	Default = false,
	-- Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK] | More leaks in our Discord
	Callback = function(state, arg227)
		if state then
			SaveConfig("AutoEliteQuest", false)
		else
			SaveConfig()
		end
	end
})
LeftGroupbox20:AddToggle("Auto Dough King", {
	Text = "Auto Dough King",
	Desc = "Farm Vua Bột",
	Default = false,
	Callback = function(state, arg229)
		if state then
			SaveConfig("AutoMirror", false)
		else
			SaveConfig()
		end
	end
})
LeftGroupbox20:AddToggle("Auto Darkbeard", {
	Text = "Auto Darkbeard",
	Desc = "Tự động đánh Darkbeard",
	Default = false,
	Callback = function(state, arg231)
		if state then
			SaveConfig("AutoStackDarkbeard", false)
		else
			SaveConfig()
		end
		--[[ Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK] - Join SL Discord ]]
	end
})
LeftGroupbox20:AddToggle("Auto Farm Rip_indra", {
	Text = "Auto Farm Rip_indra",
	Desc = "Tự động đánh Rip_indra",
	Default = false,
	Callback = function(state, arg233)
		if state then
			SaveConfig("AutoValkyrie", false)
		else
			SaveConfig()
		end
	end
})
LeftGroupbox20:AddToggle("Auto Craft Item Shark Anchor", {
	Text = "Auto Craft Item Shark Anchor",
	Desc = "Tự động tạo item Shark Anchor",
	Default = false,
	Callback = function(state, arg235)
	end
})
task.spawn(function(...)
end)
LeftGroupbox20:AddToggle("Auto Factory Raid", {
	Text = "Auto Factory Raid",
	Desc = "Đánh Nhà Máy tự động",
	Default = false,
	Callback = function(state, arg237)
		if state then
			SaveConfig("auto_factory_raid", false)
			--[=[ SL | Source Leak [https://discord.gg/zNyHGU6eUK] - Join our Discord for more leaks ]=]
		else
			SaveConfig()
		end
	end
})
local Tab33 = Window:AddTab("PVP")
local LeftGroupbox21 = Tab33:AddLeftGroupbox("Combat / Aimbot")
local Label11 = LeftGroupbox21:AddLabel("All Players On Server :\n")
task.spawn(function(...)
	task.wait(0.3)
	local players = Players:GetPlayers()
	for k4, v10 in pairs(players) do
		Label11:SetText("All Players On Server :" .. "\n" .. "All Players  :" .. " " .. k4 .. " / 12")
	end
	task.wait(0.3)
	local players2 = Players:GetPlayers()
	for k5, v11 in pairs(players2) do
		Label11:SetText("All Players On Server :" .. "\n" .. "All Players  :" .. " " .. k5 .. " / 12")
	end
	task.wait(0.3)
end)
local Label12 = LeftGroupbox21:AddLabel("Aimbot Status :\n")
task.spawn(function(...)
	while task.wait(0.2) do
		Label12:SetText("Aimbot Status :\nAimbot - Skills : False")
	end
end)
local children5 = Players:GetChildren()
for k7, v13 in pairs(children5) do
end
-- Want more leaked hubs? Join SL | Source Leak: https://discord.gg/zNyHGU6eUK
_G.PlayersList = false
local Dropdown = LeftGroupbox21:AddDropdown("Choose Players", {
	Text = "Choose Players",
	Multi = false,
	Values = RK_GetPlayerNames(), --[[ Leaked By SL | https://discord.gg/zNyHGU6eUK ]]
	Callback = function(state, arg239)
		if state then
			SaveConfig("SelectPlayer", state)
			_G.PlayersList = state
		else
			SaveConfig("SelectPlayer", false)
		end
	end
})
LeftGroupbox21:AddButton({
	Text = "Refresh Players",
	Desc = "Làm mới danh sách người chơi",
	Callback = function(state, arg241)
		if state then
			local players3 = Players:GetPlayers()
			for k8, v14 in pairs(players3) do
			end
			Dropdown:SetValues(RK_GetPlayerNames())
		else
			local players4 = Players:GetPlayers()
			for k9, v15 in pairs(players4) do
			end
			Dropdown:SetValues(RK_GetPlayerNames())
		end
	end
	-- Free leaked sources daily in SL Discord: https://discord.gg/zNyHGU6eUK
})
LeftGroupbox21:AddToggle("Teleport to choose players", {
	Text = "Teleport to choose players",
	Desc = "Bay đến người chơi đã chọn",
	Default = false,
	Callback = function(state, arg243)
		if state then
			SaveConfig("TeleportToPlayer", false)
		else
			SaveConfig()
		end
	end
})
LeftGroupbox21:AddToggle("Spectate Choose Players", {
	Text = "Spectate Choose Players",
	Desc = "Rình tắm người chơi đã chọn",
	Default = false,
	Callback = function(state, arg245)
		if state then
			SaveConfig("SpectatePlayer", false)
		else
			SaveConfig()
		end
	end
})
local ScreenGui3 = Instance.new("ScreenGui")
ScreenGui3.Name = "RealKidPvPAimCircle"
ScreenGui3.IgnoreGuiInset = true
ScreenGui3.ResetOnSpawn = false
ScreenGui3.DisplayOrder = 100
-- SL Source Leak | https://discord.gg/zNyHGU6eUK | Join the server for more leaks
local PlayerGui
pcall(function()
	PlayerGui = Players.LocalPlayer:FindFirstChild("PlayerGui")
end)
if PlayerGui then
	ScreenGui3.Parent = PlayerGui
end
local Frame5 = Instance.new("Frame")
Frame5.Name = "AimCircle"
Frame5.AnchorPoint = Vector2.new(0.5, 0.5)
Frame5.Position = UDim2.new(0.5, 0, 0.5, 0)
Frame5.BackgroundTransparency = 1
Frame5.BorderSizePixel = 0
Frame5.Visible = false
Frame5.Parent = ScreenGui3
local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0.5, 0)
UICorner.Parent = Frame5
local UIStroke = Instance.new("UIStroke")
UIStroke.Color = Color3.new(0, 0.66666668653488159, 1)
UIStroke.Thickness = 2
UIStroke.Parent = Frame5
Frame5.Size = UDim2.fromOffset(300, 300)
LeftGroupbox21:AddSlider("RK_Slider_4591", {
	Text = "Bán kính vòng aim PvP (px)",
	Default = 150,
	Max = 500,
	Min = 50,
	Callback = function(state, arg247)
		if state then
			SaveConfig("PvPAimRadius", math.clamp(tonumber(state), 50, 500))
			Frame5.Size = UDim2.fromOffset((math.clamp(tonumber(state), 50, 500) * 2), (math.clamp(tonumber(state), 50, 500) * 2))
		else
			SaveConfig("PvPAimRadius", 150)
			Frame5.Size = UDim2.fromOffset(300, 300)
			-- Leaked by SL Community | Source Leak [https://discord.gg/zNyHGU6eUK]
		end
	end
})
task.spawn(function(...)
	SaveConfig()
	Frame5.Size = UDim2.fromOffset(300, 300)
end)
LeftGroupbox21:AddToggle("Aimbot Skills", {
	Text = "Aimbot Skills",
	Desc = "Bật Aim Bot Skills",
	Default = false,
	Callback = function(state, arg249)
	end
})
task.spawn(function(...)
end)
pcall(function() require(ReplicatedStorage.Mouse) end)
RunService.RenderStepped:Connect(function(deltaTime3)
	Frame5.Visible = false
end) -- Leaked by SL | Join https://discord.gg/zNyHGU6eUK for more leaks
task.spawn(function(...)
	task.wait()
	Frame5.Visible = false
	task.wait()
end)
getgenv().WalkSpeed = 16
getgenv().JumpPower = 50
LeftGroupbox21:AddToggle("Change Speed", {
	Text = "Change Speed",
	Desc = "Thay đổi tốc độ di chuyển",
	-- [Source Leak] Leaked By SL | Join Discord: https://discord.gg/zNyHGU6eUK
	Default = false,
	Callback = function(state, arg251)
		if state then
			SaveConfig("WalkSpeed", false)
		else
			SaveConfig()
		end
	end
})
getgenv().WalkSpeed = 100
LeftGroupbox21:AddSlider("RK_Slider_4645", {
	Text = "Speed",
	Default = 100,
	Max = 250,
	Min = 100,
	Callback = function(state, arg253)
		if state then
			SaveConfig("WalkSpeedSliderV2", math.clamp(tonumber(state), 100, 250))
		else
			getgenv().WalkSpeed = math.clamp(tonumber(state), 100, 250)
			SaveConfig("WalkSpeedSliderV2", 100)
		end
	end
})
LeftGroupbox21:AddToggle("Change Jump Power", {
	Text = "Change Jump Power",
	Desc = "Bật/tắt nhảy cao",
	Default = false,
	Callback = function(state, arg255)
		if state then
		-- More paid scripts leaked for free in SL Discord: https://discord.gg/zNyHGU6eUK
			do --[[ Leaked By SL | Join https://discord.gg/zNyHGU6eUK ]]
				local _sl = ("SL Source Leak | " .. "https://discord.gg/zNy" .. "HGU6eUK")
			end
			SaveConfig("JumpPower", false)
		else
			SaveConfig()
		end
	end
})
getgenv().JumpPower = 50
LeftGroupbox21:AddSlider("RK_Slider_4676", {
	Text = "Jump Power",
	Default = 50,
	Max = 250,
	Min = 50,
	Callback = function(state, arg257)
		if state then
			SaveConfig("JumpPowerSliderV2", math.clamp(tonumber(state), 50, 250))
		else
			getgenv().JumpPower = math.clamp(tonumber(state), 50, 250)
			SaveConfig("JumpPowerSliderV2", 50)
		end
	end
})
LeftGroupbox21:AddToggle("Walk On Water", {
	Text = "Walk On Water",
	Desc = "Đi trên nước",
	Default = true,
	Callback = function(state, arg259)
	end
})
task.spawn(function(...)
end) -- [SL Source Leak] https://discord.gg/zNyHGU6eUK
-- Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK]
local Tab34 = Window:AddTab("Fishing/Slap Fish")
local Modules2 = ReplicatedStorage:FindFirstChild("Modules")
local Net2 = Modules2 and (Modules2:FindFirstChild("Net") or Modules2:WaitForChild("Net", 2))
local FishReplicated = ReplicatedStorage:FindFirstChild("FishReplicated")
local FishingClient
local Config
local Util
local GetWaterHeightAtLocation
pcall(function()
	if FishReplicated then
		FishReplicated:FindFirstChild("FishingRequest")
		FishingClient = FishReplicated:FindFirstChild("FishingClient") or FishReplicated:WaitForChild("FishingClient", 2)
		if FishingClient then
			Config = FishingClient:FindFirstChild("Config") or FishingClient:WaitForChild("Config", 2)
			if Config then
				require(Config)
			end
		end
	end
	Util = ReplicatedStorage:FindFirstChild("Util") or ReplicatedStorage:WaitForChild("Util", 2)
	if Util then
		GetWaterHeightAtLocation = Util:FindFirstChild("GetWaterHeightAtLocation") or Util:WaitForChild("GetWaterHeightAtLocation", 2)
		if GetWaterHeightAtLocation then
			require(GetWaterHeightAtLocation)
		end
	end
	if Net2 then
		Net2:FindFirstChild("RF/JobsRemoteFunction")
		Net2:FindFirstChild("RF/Craft")
	end
end)
task.spawn(function(...)
	pcall(function()
		if not Net2 then
			return
		end
		local module5 = require(Net2)
		local result4 = module5:RemoteEvent("FishingRemote", true)
		result4.OnClientEvent:Connect(function(arg260)
		end)
	end)
end)
_G.SelectedRod = "Fishing Rod"
_G.SelectedBait = "Basic Bait"
local LeftGroupbox22 = Tab34:AddLeftGroupbox("Câu Cá/Fishing Không hoạt ảnh")
_G.SelectedRod = "false"
LeftGroupbox22:AddDropdown("Chọn Cần Câu", {
	Text = "Chọn Cần Câu",
	Default = "Fishing Rod",
	Multi = false,
	Values = { "Fishing Rod", "Gold Rod", "Shark Rod", "Shell Rod", "Treasure Rod" },
	Callback = function(state, arg262)
		if state then
		-- Leaked by SL | Join our Discord for more leaked sources: https://discord.gg/zNyHGU6eUK
			SaveConfig("RodSelection", state)
		else
			_G.SelectedRod = tostring(state)
			SaveConfig("RodSelection", false)
		end --[=[ Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK] ]=]
	end
})
_G.SelectedRod = "Fishing Rod"
_G.SelectedBait = "false"
LeftGroupbox22:AddDropdown("Chọn Mồi Câu", {
	Text = "Chọn Mồi Câu",
	Default = "Basic Bait",
	Multi = false,
	Values = {
		"Basic Bait",
		"Kelp Bait",
		"Good Bait",
		"Abyssal Bait",
		"Frozen Bait",
		"Epic Bait",
		"Carnivore Bait"
	},
	Callback = function(state, arg264)
		if state then
			SaveConfig("BaitSelection", state)
		else
			_G.SelectedBait = tostring(state)
			SaveConfig("BaitSelection", false)
		end
	end
	-- SL | Source Leak [https://discord.gg/zNyHGU6eUK] - Join SL for more script leaks
})
_G.SelectedBait = "Basic Bait"
LeftGroupbox22:AddToggle("Auto Z Skill", {
	Text = "Auto Z Skill",
	Desc = "Tự động dùng chiêu Z",
	Default = false,
	Callback = function(state, arg266)
	end
})
task.spawn(function(...)
end)
task.spawn(function(...)
	pcall(function()
		if Net2 and not Net2:FindFirstChild("RF/JobToolAbilities") then
			Net2:WaitForChild("RF/JobToolAbilities", 2)
		end
	end)
	task.wait(0.1)
	task.wait(0.1)
end)
LeftGroupbox22:AddToggle("Auto Fishing Quest", {
	Text = "Auto Fishing Quest",
	Desc = "Tự nhận quest câu cá",
	Default = false,
	Callback = function(state, arg268)
	end
})
task.spawn(function(...)
end)
LeftGroupbox22:AddToggle("Auto Sell Fish", {
	Text = "Auto Sell Fish",
	Desc = "Tự động bán cá mỗi 5 giây",
	Default = false,
	Callback = function(state, arg270)
	-- Source leaked by SL | Get more free hub sources at https://discord.gg/zNyHGU6eUK
		if state then
			SaveConfig("AutoSellFish", false)
		else
			SaveConfig()
		end
	end
})
LeftGroupbox22:AddToggle("Auto Tween To Event Fishing Spot", {
	Text = "Auto Tween To Event Fishing Spot",
	Desc = "Tự bay đến Golden Vortex để câu rương event",
	Default = false,
	Callback = function(state, arg272)
		if state then
			SaveConfig("AutoTweenEventFishingSpot", false)
		else -- Source Leak (SL) | Join our Discord: https://discord.gg/zNyHGU6eUK
			SaveConfig()
		end
	end
})
LeftGroupbox22:AddToggle("Tự Động Câu Cá", {
	Text = "Tự Động Câu Cá",
	Desc = "Tự động thực hiện câu cá",
	Default = false,
	Callback = function(state, arg274)
	end
})
task.spawn(function(...)
end)
local LeftGroupbox23 = Tab34:AddLeftGroupbox("Vả Cá/Slap Fish Event")
LeftGroupbox23:AddToggle("Auto Teleport to Sharkman Master", {
-- [SL] Leaked By SL | Source Leak - Join https://discord.gg/zNyHGU6eUK
	Text = "Auto Teleport to Sharkman Master",
	Desc = "Tự động bay đến vị trí NPC Sharkman Master",
	Default = false,
	Callback = function(state, arg276)
		if state then
			SaveConfig("GoToSharkmanNPC", false)
		else
			SaveConfig()
		end
	end
})
LeftGroupbox23:AddToggle("Auto Slap Fish", {
	Text = "Auto Slap Fish",
	Desc = "Tự Động Vả Cá",
	Default = false,
	Callback = function(state, arg278)
		if state then
			SaveConfig("AutoSlapDodgeAABB", false)
		else
			SaveConfig()
		end
	end
})
local connection7 = RunService.RenderStepped:Connect(function(deltaTime4)
end)
_G.SlapDodgeConnection = connection7
task.spawn(function(...)
	task.wait(0.15)
	local tagged = CollectionService:GetTagged("BerryBush")
	for i7, v16 in ipairs(tagged) do
	-- Join SL Discord for more open-source & leaked scripts: https://discord.gg/zNyHGU6eUK
		local attributes = v16:GetAttributes()
		for k10, v17 in pairs(attributes) do
		end
	end
	local players5 = Players:GetPlayers()
	Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	for i8, v18 in ipairs(players5) do
		v18.Character:FindFirstChild("Head")
		v18.Character:FindFirstChildOfClass("Humanoid")
		local Data2 = v18:FindFirstChild("Data")
		Data2:FindFirstChild("Level")
		local tagged2 = CollectionService:GetTagged("_ChestTagged")
		Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
		for i9, v19 in ipairs(tagged2) do
			v19:GetAttribute("IsDisabled")
		end
		workspace:GetChildren()
		Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
		local _WorldOrigin3 = workspace:FindFirstChild("_WorldOrigin")
		local Locations3 = _WorldOrigin3:FindFirstChild("Locations")
		local children6 = Locations3:GetChildren()
		local HumanoidRootPart = Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
		for i10, v20 in ipairs(children6) do
			local BillboardGui = Instance.new("BillboardGui")
			BillboardGui.Name = "RK_Island"
			BillboardGui.Adornee = v20
			BillboardGui.AlwaysOnTop = true
			BillboardGui.ExtentsOffset = Vector3.new(0, 1, 0)
			BillboardGui.Size = UDim2.new(0, 200, 0, 34)
			local TextLabel = Instance.new("TextLabel")
			-- Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK] | More leaks in our Discord
			TextLabel.Name = "Label"
			TextLabel.BackgroundTransparency = 1
			TextLabel.Font = Enum.Font.Code
			TextLabel.Size = UDim2.new(1, 0, 1, 0)
			TextLabel.TextSize = 14
			TextLabel.TextStrokeTransparency = 0.5
			TextLabel.TextWrapped = true
			TextLabel.TextYAlignment = Enum.TextYAlignment.Top
			TextLabel.Parent = BillboardGui
			BillboardGui.Parent = v20
			BillboardGui.Label.Text = string.format("%s\n%d M", v20.Name, math.floor((((HumanoidRootPart.Position - v20.Position).Magnitude / 3) + 0.5)))
			BillboardGui.Label.TextColor3 = Color3.new(0.31372550129890442, 0.96078431606292725, 0.96078431606292725)
		end
		workspace:GetChildren()
		Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
		local NPCs = ReplicatedStorage:FindFirstChild("NPCs")
		local LegendarySwordDealer = NPCs:FindFirstChild("Legendary Sword Dealer")
		local HumanoidRootPart2 = Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
		local HumanoidRootPart3 = LegendarySwordDealer:FindFirstChild("HumanoidRootPart")
		local BillboardGui2 = Instance.new("BillboardGui")
		BillboardGui2.Name = "RK_SwordDealer"
		BillboardGui2.Adornee = HumanoidRootPart3
		BillboardGui2.AlwaysOnTop = true
		BillboardGui2.ExtentsOffset = Vector3.new(0, 1, 0)
		BillboardGui2.Size = UDim2.new(0, 200, 0, 34)
		local TextLabel2 = Instance.new("TextLabel")
		TextLabel2.Name = "Label"
		TextLabel2.BackgroundTransparency = 1
		TextLabel2.Font = Enum.Font.Code
		TextLabel2.Size = UDim2.new(1, 0, 1, 0)
		--[[ Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK] - Join SL Discord ]]
		TextLabel2.TextSize = 14
		TextLabel2.TextStrokeTransparency = 0.5
		TextLabel2.TextWrapped = true
		TextLabel2.TextYAlignment = Enum.TextYAlignment.Top
		TextLabel2.Parent = BillboardGui2
		BillboardGui2.Parent = HumanoidRootPart3
		BillboardGui2.Label.Text = string.format("%s\n%d M", LegendarySwordDealer.Name, math.floor((((HumanoidRootPart2.Position - HumanoidRootPart3.Position).Magnitude / 3) + 0.5)))
		BillboardGui2.Label.TextColor3 = Color3.new(0.31372550129890442, 0.96078431606292725, 0.96078431606292725)
		local NPCs2 = ReplicatedStorage:FindFirstChild("NPCs")
		local BaristaCousin = NPCs2:FindFirstChild("Barista Cousin")
		local HumanoidRootPart4 = Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
		local HumanoidRootPart5 = BaristaCousin:FindFirstChild("HumanoidRootPart")
		local BillboardGui3 = Instance.new("BillboardGui")
		BillboardGui3.Name = "RK_AuraDealer"
		BillboardGui3.Adornee = HumanoidRootPart5
		BillboardGui3.AlwaysOnTop = true
		BillboardGui3.ExtentsOffset = Vector3.new(0, 1, 0)
		BillboardGui3.Size = UDim2.new(0, 200, 0, 34)
		local TextLabel3 = Instance.new("TextLabel")
		TextLabel3.Name = "Label"
		TextLabel3.BackgroundTransparency = 1
		TextLabel3.Font = Enum.Font.Code
		TextLabel3.Size = UDim2.new(1, 0, 1, 0)
		TextLabel3.TextSize = 14
		TextLabel3.TextStrokeTransparency = 0.5
		TextLabel3.TextWrapped = true
		TextLabel3.TextYAlignment = Enum.TextYAlignment.Top
		TextLabel3.Parent = BillboardGui3
		BillboardGui3.Parent = HumanoidRootPart5
		BillboardGui3.Label.Text = string.format("%s\n%d M", BaristaCousin.Name, math.floor((((HumanoidRootPart4.Position - HumanoidRootPart5.Position).Magnitude / 3) + 0.5)))
		--[=[ SL | Source Leak [https://discord.gg/zNyHGU6eUK] - Join our Discord for more leaks ]=]
		BillboardGui3.Label.TextColor3 = Color3.new(0.31372550129890442, 0.96078431606292725, 0.96078431606292725)
		local Map = workspace:FindFirstChild("Map")
		local MysticIsland = Map:FindFirstChild("MysticIsland")
		local descendants = MysticIsland:GetDescendants()
		Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
		for i11, v21 in ipairs(descendants) do
		end
		local _WorldOrigin4 = workspace:FindFirstChild("_WorldOrigin")
		local Locations4 = _WorldOrigin4:FindFirstChild("Locations")
		local children7 = Locations4:GetChildren()
		Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
		for i12, v22 in ipairs(children7) do
		end
		local NPCs3 = ReplicatedStorage:FindFirstChild("NPCs")
		local AdvancedFruitDealer = NPCs3:FindFirstChild("Advanced Fruit Dealer")
		local HumanoidRootPart6 = Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
		local HumanoidRootPart7 = AdvancedFruitDealer:FindFirstChild("HumanoidRootPart")
		local BillboardGui4 = Instance.new("BillboardGui")
		BillboardGui4.Name = "RK_AdvancedDealer"
		BillboardGui4.Adornee = HumanoidRootPart7
		BillboardGui4.AlwaysOnTop = true
		BillboardGui4.ExtentsOffset = Vector3.new(0, 1, 0)
		BillboardGui4.Size = UDim2.new(0, 200, 0, 34)
		local TextLabel4 = Instance.new("TextLabel")
		TextLabel4.Name = "Label"
		TextLabel4.BackgroundTransparency = 1
		TextLabel4.Font = Enum.Font.Code
		TextLabel4.Size = UDim2.new(1, 0, 1, 0)
		TextLabel4.TextSize = 14
		TextLabel4.TextStrokeTransparency = 0.5
		-- Want more leaked hubs? Join SL | Source Leak: https://discord.gg/zNyHGU6eUK
		TextLabel4.TextWrapped = true
		TextLabel4.TextYAlignment = Enum.TextYAlignment.Top
		TextLabel4.Parent = BillboardGui4
		BillboardGui4.Parent = HumanoidRootPart7
		BillboardGui4.Label.Text = string.format("%s\n%d M", AdvancedFruitDealer.Name, math.floor((((HumanoidRootPart6.Position - HumanoidRootPart7.Position).Magnitude / 3) + 0.5)))
		BillboardGui4.Label.TextColor3 = Color3.new(0.31372550129890442, 0.96078431606292725, 0.96078431606292725)
		task.wait(0.15)
		task.wait(0.15)
	end
end) -- Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK]
local Tab35 = Window:AddTab("Esp")
local LeftGroupbox24 = Tab35:AddLeftGroupbox("ESP/Định Vị")
LeftGroupbox24:AddToggle("Esp Berries", {
	Text = "Esp Berries",
	Desc = "Hiển thị vị trí Berries trên bản đồ",
	Default = false,
	Callback = function(state, arg280)
		if state then
			SaveConfig("EspBerries", false)
		else
			SaveConfig()
		end
	end
})
LeftGroupbox24:AddToggle("Esp Players", {
	Text = "Esp Players",
	Desc = "Hiển thị vị trí người chơi",
	Default = false,
	Callback = function(state, arg282)
		if state then
		-- Free leaked sources daily in SL Discord: https://discord.gg/zNyHGU6eUK
			SaveConfig("EspPlayers", false)
		else
			SaveConfig()
		end
	end
})
LeftGroupbox24:AddToggle("Esp Chests", {
	Text = "Esp Chests",
	Desc = "Hiển thị vị trí rương",
	Default = false,
	Callback = function(state, arg284)
		if state then
			SaveConfig("EspChests", false)
		else
			SaveConfig()
		end
	end
})
LeftGroupbox24:AddToggle("Esp Fruits", {
	Text = "Esp Fruits",
	Desc = "Hiển thị vị trí Trái Ác Quỷ trên bản đồ",
	Default = false,
	Callback = function(state, arg286)
		if state then
			SaveConfig("EspFruits", false)
		else
			SaveConfig()
		end
	end
})
-- SL Source Leak | https://discord.gg/zNyHGU6eUK | Join the server for more leaks
LeftGroupbox24:AddToggle("Esp Island Location", {
	Text = "Esp Island Location",
	Desc = "Hiển thị vị trí các hòn đảo",
	Default = false,
	Callback = function(state, arg288)
		if state then
			SaveConfig("EspIslandLocation", false)
		else
			SaveConfig()
		end
	end
})
local Tab36 = Window:AddTab("Quest And Item")
local LeftGroupbox25 = Tab36:AddLeftGroupbox("Skull Guitar and Misc")
local Label13 = LeftGroupbox25:AddLabel("Skull Guitar Quests\n")
task.spawn(function(...)
	while task.wait(0.2) do
		Players.LocalPlayer.Backpack:FindFirstChild("Skull Guitar")
		Label13:SetText("Skull Guitar Quests\nQuest Number: Collect!!")
	end -- SL | Source Leak [https://discord.gg/zNyHGU6eUK]
end)
LeftGroupbox25:AddToggle("Auto Skull Guitar", {
	Text = "Auto Skull Guitar",
	Desc = "Tự động lấy đàn",
	Default = false,
	Callback = function(state, arg290)
		if state then
			SaveConfig("AutoSkullGuitar", false)
		else
			SaveConfig()
			-- Leaked by SL Community | Source Leak [https://discord.gg/zNyHGU6eUK]
		end
	end
})
LeftGroupbox25:AddToggle("Auto Farm Material Skull Guitar", {
	Text = "Auto Farm Material Skull Guitar",
	Desc = "Cày nguyên liệu mua Đàn Cầu Đặc",
	Default = false,
	Callback = function(state, arg292)
		if state then
			SaveConfig("AutoFarmMaterialSkullGuitar", false)
		else
			SaveConfig()
		end
	end
})
LeftGroupbox25:AddButton({
	Text = "Talk With Stone",
	Desc = "Nói chuyện với cục đá từ xa",
	Callback = function(state, arg294)
		if state then
			local Remotes3 = ReplicatedStorage:WaitForChild("Remotes")
			local CommF_2 = Remotes3:WaitForChild("CommF_")
			CommF_2:InvokeServer("RaceV4Progress", "Begin")
			local Remotes4 = ReplicatedStorage:WaitForChild("Remotes")
			local CommF_3 = Remotes4:WaitForChild("CommF_")
			CommF_3:InvokeServer("RaceV4Progress", "Check")
			local Remotes5 = ReplicatedStorage:WaitForChild("Remotes")
			local CommF_4 = Remotes5:WaitForChild("CommF_")
			CommF_4:InvokeServer("RaceV4Progress", "Teleport")
			local Remotes6 = ReplicatedStorage:WaitForChild("Remotes")
			-- [Source Leak] Leaked By SL | Join Discord: https://discord.gg/zNyHGU6eUK
			local CommF_5 = Remotes6:WaitForChild("CommF_")
			CommF_5:InvokeServer("RaceV4Progress", "Continue")
		else
			local Remotes7 = ReplicatedStorage:WaitForChild("Remotes")
			local CommF_6 = Remotes7:WaitForChild("CommF_")
			CommF_6:InvokeServer("RaceV4Progress", "Begin")
			local Remotes8 = ReplicatedStorage:WaitForChild("Remotes")
			local CommF_7 = Remotes8:WaitForChild("CommF_")
			CommF_7:InvokeServer("RaceV4Progress", "Check")
			local Remotes9 = ReplicatedStorage:WaitForChild("Remotes")
			local CommF_8 = Remotes9:WaitForChild("CommF_")
			CommF_8:InvokeServer("RaceV4Progress", "Teleport")
			local Remotes10 = ReplicatedStorage:WaitForChild("Remotes")
			local CommF_9 = Remotes10:WaitForChild("CommF_")
			CommF_9:InvokeServer("RaceV4Progress", "Continue")
		end
	end
})
local Tab37 = Window:AddTab("Fruits / Raid")
local LeftGroupbox26 = Tab37:AddLeftGroupbox("Fruits / Raiding")
local Label14 = LeftGroupbox26:AddLabel("Check Fruit\nĐang kiểm tra...")
task.spawn(function(...)
	task.wait(1)
	local children8 = game.Workspace:GetChildren()
	for i13, v23 in ipairs(children8) do
		v23:FindFirstChild("Handle")
		Label14:SetText("Check Fruit" .. "\n" .. " Find " .. v23.Name)
	end
	task.wait(1)
end) -- Join SL Discord: https://discord.gg/zNyHGU6eUK
-- More paid scripts leaked for free in SL Discord: https://discord.gg/zNyHGU6eUK
local LeftGroupbox27 = Tab37:AddLeftGroupbox("Stock Fruits")
local Label15 = LeftGroupbox27:AddLabel("Normal Stock\n")
local Label16 = LeftGroupbox27:AddLabel("Mirage Stock\n")
local Remotes11 = ReplicatedStorage:FindFirstChild("Remotes")
local CommF_10 = Remotes11 and Remotes11:FindFirstChild("CommF_")
if CommF_10 then
	pcall(function()
		CommF_10:InvokeServer("GetFruits", false)
	end)
end
if Label15 then
	Label15:SetText("Normal Stock\nĐang cập nhật / Không có trái nào bán")
end
local Remotes12 = ReplicatedStorage:FindFirstChild("Remotes")
local CommF_11 = Remotes12 and Remotes12:FindFirstChild("CommF_")
if CommF_11 then
	pcall(function()
		CommF_11:InvokeServer("GetFruits", true)
	end)
end
if Label16 then
	Label16:SetText("Mirage Stock\nĐang cập nhật / Không có trái nào bán")
end
task.spawn(function(...)
	task.wait(30)
	pcall(function()
		local remotes = ReplicatedStorage:FindFirstChild("Remotes")
		local comm = remotes and remotes:FindFirstChild("CommF_")
		if comm then
			comm:InvokeServer("GetFruits", false)
		end
	end)
	if Label15 then
		Label15:SetText("Normal Stock\nĐang cập nhật / Không có trái nào bán")
	end
	pcall(function()
		local remotes = ReplicatedStorage:FindFirstChild("Remotes")
		local comm = remotes and remotes:FindFirstChild("CommF_")
		if comm then
			comm:InvokeServer("GetFruits", true)
		end
	end)
	if Label16 then
		Label16:SetText("Mirage Stock\nĐang cập nhật / Không có trái nào bán")
	end
	task.wait(30)
end)
local Controllers = ReplicatedStorage:FindFirstChild("Controllers")
local UI = Controllers and (Controllers:FindFirstChild("UI") or Controllers:WaitForChild("UI", 2))
local FruitShop = UI and (UI:FindFirstChild("FruitShop") or UI:WaitForChild("FruitShop", 2))
local module6
if FruitShop then
	pcall(function()
		module6 = require(FruitShop)
	end)
end
LeftGroupbox27:AddButton({
	Text = "Open Fruit Shop",
	Desc = "Mở cửa hàng bán Trái Ác Quỷ",
	-- Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK]
	Callback = function(state, arg296)
		if state then
			local Remotes15 = ReplicatedStorage:WaitForChild("Remotes")
			local CommF_14 = Remotes15:WaitForChild("CommF_")
			CommF_14:InvokeServer("GetFruits", false)
		else
			local Remotes16 = ReplicatedStorage:WaitForChild("Remotes")
			local CommF_15 = Remotes16:WaitForChild("CommF_")
			CommF_15:InvokeServer("GetFruits", false)
		end
		if module6 then
			pcall(function()
				module6:Open()
			end)
		end
	end
})
LeftGroupbox27:AddButton({
	Text = "Random Fruits",
	Desc = "Mua ngẫu nhiên trái ác quỷ",
	Callback = function(state, arg298)
		if RFGachaNetworkRF then
			pcall(function()
				RFGachaNetworkRF:InvokeServer({ BoxName = "ZiolesGacha", Context = "Purchase" })
			end)
		end
	end
})
LeftGroupbox27:AddToggle("Auto Buy Random Fruits", {
	Text = "Auto Buy Random Fruits",
	Desc = "Tự động mua trái ác quỷ ngẫu nhiên",
	Default = false,
	Callback = function(state, arg300)
		if state then
			SaveConfig("AutoBuyFruitsFlag", false)
		else
			SaveConfig()
		end
		-- Leaked by SL | Join our Discord for more leaked sources: https://discord.gg/zNyHGU6eUK
	end
})
LeftGroupbox27:AddToggle("Store Fruits", {
	Text = "Store Fruits",
	Desc = "Cất trái ác quỷ",
	Default = false,
	Callback = function(state, arg302)
		if state then
			SaveConfig("AutoStoreFruitFlag", false)
		else --[[ Leaked By SL | https://discord.gg/zNyHGU6eUK ]]
			SaveConfig()
		end
	end
})
LeftGroupbox27:AddToggle("Auto Tween Fruits", {
	Text = "Auto Tween Fruits",
	Desc = "Tự động di chuyển đến trái ác quỷ",
	Default = false,
	Callback = function(state, arg304)
		if state then
			SaveConfig("autotwfruits", false)
		else
			SaveConfig()
		end
	end
})
local LeftGroupbox28 = Tab37:AddLeftGroupbox("Raiding")
local Label17 = LeftGroupbox28:AddLabel("Raiding Status\n")
task.spawn(function(...)
	while task.wait(0.2) do
	-- SL | Source Leak [https://discord.gg/zNyHGU6eUK] - Join SL for more script leaks
		Label17:SetText("Raiding Status\nRaiding Statud : False")
	end
end)
_G.SelectChip = false
LeftGroupbox28:AddDropdown("Select Chip", {
	Text = "Select Chip",
	Multi = false,
	Values = {
		"Flame",
		"Ice",
		"Quake",
		"Light",
		"Dark",
		"String",
		"Rumble",
		"Magma",
		"Buddha",
		"Sand",
		"Bird: Phoenix",
		"Dough"
	},
	Callback = function(state, arg306)
		if state then
			SaveConfig("SelectChip", state)
			_G.SelectChip = state
		else
			SaveConfig("SelectChip", false)
		end
	end
})
-- Source leaked by SL | Get more free hub sources at https://discord.gg/zNyHGU6eUK
LeftGroupbox28:AddToggle("Auto Select Dungeon Chip From Using Fruits", {
	Text = "Auto Select Dungeon Chip From Using Fruits",
	Desc = "Chọn loại raid từ trái đang dùng",
	Default = false,
	Callback = function(state, arg308)
		if state then
			SaveConfig("AutoSelectDungeon", false)
		else
			SaveConfig()
		end
	end
-- Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK]
-- Join SL Discord for more leaked sources: https://discord.gg/zNyHGU6eUK
})
LeftGroupbox28:AddButton({
	Text = "Buy Dungeon Chips [Beli]",
	Desc = "Mua chip bằng beli",
	Callback = function(state, arg310)
		Players.LocalPlayer.Backpack:FindFirstChild("Special Microchip")
	end
})
LeftGroupbox28:AddToggle("Auto Buy Dungeon Chips [Devil Fruit]", {
	Text = "Auto Buy Dungeon Chips [Devil Fruit]",
	Desc = "Tự động mua chip bằng trái trong kho (Dưới 1M)",
	Default = false,
	Callback = function(state, arg312)
		if state then
			SaveConfig("AutoBuyChipFruit", false)
		else
			SaveConfig()
		end
	end
	-- [SL] Leaked By SL | Source Leak - Join https://discord.gg/zNyHGU6eUK
})
local players6 = Players:GetPlayers()
for i15, v25 in ipairs(players6) do
end
local Dropdown2 = LeftGroupbox28:AddDropdown("Select Player Multi Raid", {
	Text = "Select Player Multi Raid",
	Default = {},
	Multi = true,
	Values = RK_GetPlayerNames(),
	Callback = function(state, arg314)
	end
})
LeftGroupbox28:AddButton({
	Text = "Refresh Multi Raid Players",
	Callback = function(state, arg316)
		if state then
			local players7 = Players:GetPlayers()
			for i16, v26 in ipairs(players7) do
			end
			Dropdown2:SetValues(RK_GetPlayerNames())
		else
			local players8 = Players:GetPlayers()
			for i17, v27 in ipairs(players8) do
			end
			Dropdown2:SetValues(RK_GetPlayerNames())
		end
	end
})
LeftGroupbox28:AddToggle("Account Pick Slot Raid", {
	Text = "Account Pick Slot Raid",
	-- Join SL Discord for more open-source & leaked scripts: https://discord.gg/zNyHGU6eUK
	Desc = "Tự đứng vào pad trống",
	Default = false,
	Callback = function(state, arg318)
		if state then
			SaveConfig("account_pick_slot_raid", false)
		else
			SaveConfig()
		end
	end
})
LeftGroupbox28:AddToggle("Auto Multi Raid", {
	Text = "Auto Multi Raid",
	Desc = "Chờ acc đã chọn ở Raid Summon, sau đó tự raid cùng nhau",
	Default = false,
	Callback = function(state, arg320)
		if state then
			SaveConfig("auto_multi_raid", false)
		else
			SaveConfig()
		end
	end
})
LeftGroupbox28:AddToggle("Auto Start Raid And Raid Full", {
	Text = "Auto Start Raid And Raid Full",
	Desc = "Bắt đầu Raid Và Dùng Kill Aura",
	Default = false,
	Callback = function(state, arg322)
		if state then
			SaveConfig("AutoStartRaid", false)
		else -- Leaked by SL | Join https://discord.gg/zNyHGU6eUK for more leaks
		-- Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK] | More leaks in our Discord
			SaveConfig()
		end
	end
})
LeftGroupbox28:AddToggle("Auto Awakening", {
	Text = "Auto Awakening",
	Desc = "Tự động thức tỉnh ( sau khi raid)",
	Default = false,
	Callback = function(state, arg324)
		if state then
			SaveConfig("AutoAwakening", false)
		else
			SaveConfig()
		end
	end
})
local LeftGroupbox29 = Tab37:AddLeftGroupbox("Dungeon Map")
LeftGroupbox29:AddButton({
	Text = "Teleport To Dungeons",
	Desc = "Vào Dungeons Map",
	Callback = function(state, arg326)
		if state then
			local Modules3 = ReplicatedStorage:WaitForChild("Modules")
			local Net3 = Modules3:WaitForChild("Net")
			local RFDungeonNPCNetworkFunction = Net3:WaitForChild("RF/DungeonNPCNetworkFunction")
			RFDungeonNPCNetworkFunction:InvokeServer("TeleportToDungeonHub", false)
		else
			local Modules4 = ReplicatedStorage:WaitForChild("Modules")
			local Net4 = Modules4:WaitForChild("Net")
			local RFDungeonNPCNetworkFunction2 = Net4:WaitForChild("RF/DungeonNPCNetworkFunction")
			--[[ Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK] - Join SL Discord ]]
			RFDungeonNPCNetworkFunction2:InvokeServer("TeleportToDungeonHub", false)
		end
	end
})
local players9 = Players:GetPlayers()
for i18, v28 in ipairs(players9) do
end
_G.DungeonJoinAccount = false
local Dropdown3 = LeftGroupbox29:AddDropdown("Select Account Join", {
	Text = "Select Account Join",
	Multi = false,
	Values = RK_GetPlayerNames(),
	Callback = function(state, arg328)
		if state then
			SaveConfig("DungeonJoinAccount", state)
			_G.DungeonJoinAccount = state
		else
			SaveConfig("DungeonJoinAccount", false)
		end
	end
})
LeftGroupbox29:AddButton({
	Text = "Refresh Dungeon Players",
	Callback = function(state, arg330)
		if state then
			local players10 = Players:GetPlayers()
			for i19, v29 in ipairs(players10) do
			end
			Dropdown3:SetValues(RK_GetPlayerNames())
		else
		--[=[ SL | Source Leak [https://discord.gg/zNyHGU6eUK] - Join our Discord for more leaks ]=]
			local players11 = Players:GetPlayers()
			for i20, v30 in ipairs(players11) do
			end
			Dropdown3:SetValues(RK_GetPlayerNames())
		end
	end
})
_G.DungeonDifficulty = false
LeftGroupbox29:AddDropdown("Select Dungeon Difficulty", {
	Text = "Select Dungeon Difficulty",
	Default = "Normal",
	Multi = false,
	Values = { "Normal", "Hard", "Hell" },
	Callback = function(state, arg332)
		if state then
			SaveConfig("DungeonDifficulty", state)
			_G.DungeonDifficulty = state
		else
			SaveConfig("DungeonDifficulty", false)
		end
	end
})
_G.DungeonDifficulty = "Normal"
_G.DungeonMinPlayers = 2
LeftGroupbox29:AddSlider("RK_Slider_5439", {
	Text = "Min Player Start Dungeon",
	Default = 2,
	Max = 4,
	Min = 1,
	Callback = function(state, arg334)
	-- Want more leaked hubs? Join SL | Source Leak: https://discord.gg/zNyHGU6eUK
		if state then
			SaveConfig("DungeonMinPlayers", math.clamp(tonumber(state), 1, 4))
			_G.DungeonMinPlayers = math.clamp(tonumber(state), 1, 4)
		else
			SaveConfig("DungeonMinPlayers", 2)
		end
	end
})
LeftGroupbox29:AddToggle("Account Start Dungeon", {
	Text = "Account Start Dungeon",
	Desc = "Tự vào pad trống, chọn độ khó và mở Dungeon",
	Default = false,
	Callback = function(state, arg336)
		if state then
			SaveConfig("DungeonAccountStart", false)
		else
			SaveConfig()
		end
	end
})
LeftGroupbox29:AddToggle("Auto Join Dungeon", {
	Text = "Auto Join Dungeon",
	Desc = "Tự vào pad của tài khoản đã chọn",
	Default = false,
	Callback = function(state, arg338)
		if state then
			SaveConfig("DungeonAutoJoin", false)
		else
			SaveConfig()
		end
		-- Free leaked sources daily in SL Discord: https://discord.gg/zNyHGU6eUK
	end
})
_G.SelectedCards = {}
LeftGroupbox29:AddDropdown("Chọn thẻ", {
	Text = "Chọn thẻ",
	Default = {},
	Multi = true,
	Values = {
		"Lifesteal",
		"All Cooldowns",
		"HYPER!",
		"Fruit M1 Speed",
		"Armor",
		"Sniper",
		"Sword",
		"Overflow",
		"Gun",
		"Melee",
		"Fruit",
		"Defense",
		"Fortress"
	},
	Callback = function(state, arg340)
	end
})
_G.SelectedCards = {}
LeftGroupbox29:AddToggle("Tự động nhặt thẻ", {
	Text = "Tự động nhặt thẻ",
	Desc = "Tự động nhặt thẻ đã chọn hoặc tất cả thẻ",
	Default = false,
	-- SL Source Leak | https://discord.gg/zNyHGU6eUK | Join the server for more leaks
	Callback = function(state, arg342)
		if state then
			SaveConfig("AutoPickDungeonCards", false)
		else
			SaveConfig()
		end
	end
})
LeftGroupbox29:AddToggle("Auto Raid Dungeon", {
	Text = "Auto Raid Dungeon",
	Desc = "Tự Động Farm + Qua Cửa",
	Default = false,
	Callback = function(state, arg344)
		if state then
			SaveConfig("raidnew", false)
		else
			SaveConfig()
		end
	end
})
local Tab38 = Window:AddTab("Teleport Island")
local LeftGroupbox30 = Tab38:AddLeftGroupbox("Travel - Worlds")
LeftGroupbox30:AddButton({
	Text = "Travel East Blue (World 1)",
	Desc = "Về Sea 1",
	Callback = function(state, arg346)
		ReplicatedStorage.Remotes.CommF_:InvokeServer("TravelMain")
	end
})
LeftGroupbox30:AddButton({
-- Leaked by SL Community | Source Leak [https://discord.gg/zNyHGU6eUK]
	Text = "Travel Dressrosa (World 2)",
	Desc = "Về Sea 2",
	Callback = function(state, arg348)
		ReplicatedStorage.Remotes.CommF_:InvokeServer("TravelDressrosa")
	end
})
LeftGroupbox30:AddButton({
	Text = "Travel Zou (World 3)",
	Desc = "Về Sea 3",
	Callback = function(state, arg350)
		ReplicatedStorage.Remotes.CommF_:InvokeServer("TravelZou")
	end
})
local LeftGroupbox31 = Tab38:AddLeftGroupbox("Travel - Island")
local children9 = {}
pcall(function()
	local origin = workspace:FindFirstChild("_WorldOrigin")
	local locations = origin and origin:FindFirstChild("Locations")
	if locations then
		children9 = locations:GetChildren()
	end
end)
for k11, v31 in pairs(children9) do
end
_G.Island = false
LeftGroupbox31:AddDropdown("Select Travelling", {
	Text = "Select Travelling",
	Multi = false,
	Values = RK_GetIslandNames(),
	Callback = function(state, arg352)
		if state then
			SaveConfig("SelectTravel", state)
			_G.Island = state
		else
			SaveConfig("SelectTravel", false)
		end
	end -- [SL Source Leak] https://discord.gg/zNyHGU6eUK
	-- [Source Leak] Leaked By SL | Join Discord: https://discord.gg/zNyHGU6eUK
})
LeftGroupbox31:AddToggle("Auto Travel", {
	Text = "Auto Travel",
	Desc = "Tự động di chuyển đến đảo đã chọn",
	Default = false,
	Callback = function(state, arg354)
		if state then
			SaveConfig("AutoTravel", false)
		else
			SaveConfig()
		end
	end
})
local Tab39 = Window:AddTab("Stats")
local LeftGroupbox32 = Tab39:AddLeftGroupbox("Stats Configuration")
LeftGroupbox32:AddSlider("RK_Slider_5585", {
	Text = "Stats Value",
	Default = 1,
	Max = 1000,
	Min = 0,
	Callback = function(state, arg356)
	end
})
task.spawn(function(...)
end)
LeftGroupbox32:AddToggle("Auto Melee", {
	Text = "Auto Melee",
	Desc = "",
	Default = false,
	Callback = function(state, arg358)
	-- More paid scripts leaked for free in SL Discord: https://discord.gg/zNyHGU6eUK
		if state then
			SaveConfig("AutoMelee", false)
		else
			SaveConfig()
		end --[=[ Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK] ]=]
	end
})
LeftGroupbox32:AddToggle("Auto Swords", {
	Text = "Auto Swords",
	Desc = "",
	Default = false,
	Callback = function(state, arg360)
		if state then
			SaveConfig("AutoSwords", false)
		else
			SaveConfig()
		end
	end
})
LeftGroupbox32:AddToggle("Auto Gun", {
	Text = "Auto Gun",
	Desc = "",
	Default = false,
	Callback = function(state, arg362)
		if state then
			SaveConfig("AutoGun", false)
		else
			SaveConfig()
		end
	end
	-- Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK]
})
LeftGroupbox32:AddToggle("Auto Blox Fruit", {
	Text = "Auto Blox Fruit",
	Desc = "",
	Default = false,
	Callback = function(state, arg364)
		if state then
			SaveConfig("AutoBloxFruit", false)
		else
			SaveConfig()
		end
	end
})
LeftGroupbox32:AddToggle("Auto Defense", {
	Text = "Auto Defense",
	Desc = "",
	Default = false,
	Callback = function(state, arg366)
		if state then
			SaveConfig("AutoDefense", false)
		else
			SaveConfig()
		end
	end
})
local Tab40 = Window:AddTab("Sea Event")
local LeftGroupbox33 = Tab40:AddLeftGroupbox("Sea Event / Setting Sail")
_G.SelectedBoat = false
LeftGroupbox33:AddDropdown("Choose Boats", {
	Text = "Choose Boats",
	-- Leaked by SL | Join our Discord for more leaked sources: https://discord.gg/zNyHGU6eUK
	Default = "MarineGrandBrigade",
	Multi = false,
	Values = {
		"Guardian",
		"PirateGrandBrigade",
		"MarineGrandBrigade",
		"PirateBrigade",
		"MarineBrigade",
		"PirateSloop",
		"MarineSloop",
		"Beast Hunter"
	},
	Callback = function(state, arg368)
		if state then
			SaveConfig("ChooseBoats", state)
			_G.SelectedBoat = state
		else
			SaveConfig("ChooseBoats", false)
		end
	end
})
_G.SelectedBoat = "MarineGrandBrigade"
_G.TargetBoatOwner = false
LeftGroupbox33:AddDropdown("Target Boat Owner", {
	Text = "Target Boat Owner",
	Default = "My Boat",
	Multi = false,
	Values = { "My Boat", "Nearest Boat" },
	Callback = function(state, arg370)
		if state then
		-- SL | Source Leak [https://discord.gg/zNyHGU6eUK] - Join SL for more script leaks
			SaveConfig("SelectBoatTarget", state)
			_G.TargetBoatOwner = state
		else
			SaveConfig("SelectBoatTarget", false)
		end
	end
})
_G.TargetBoatOwner = "My Boat"
LeftGroupbox33:AddButton({
	Text = "Buy Boats",
	Desc = "Mua thuyền đã chọn",
	Callback = function(state, arg372)
		ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyBoat", "MarineGrandBrigade")
	end
})
_G.DangerSc = false
LeftGroupbox33:AddDropdown("Choose Sea Level", {
	Text = "Choose Sea Level",
	Default = "Lv 1",
	Multi = false,
	Values = {},
	Callback = function(state, arg374)
		if state then
			SaveConfig("ChooseSeaLevel", state)
			_G.DangerSc = state
		else
			SaveConfig("ChooseSeaLevel", false)
		end
	end
})
-- Source leaked by SL | Get more free hub sources at https://discord.gg/zNyHGU6eUK
_G.DangerSc = "Lv 1"
getgenv().BoatSpeed = 140
LeftGroupbox33:AddDropdown("Boat Speed", {
	Text = "Boat Speed",
	Default = "220",
	Multi = false,
	Values = { "140", "180", "200", "220", "300", "350" },
	Callback = function(state, arg376)
		if state then
			SaveConfig("BoatSpeedV7", state)
		else
			getgenv().BoatSpeed = math.clamp(tonumber(state), 140, 350)
			SaveConfig("BoatSpeedV7", false)
		end
	end
})
getgenv().BoatSpeed = 220
LeftGroupbox33:AddToggle("Auto Sail Boat", {
	Text = "Auto Sail Boat",
	Desc = "Tự đi ra biển bằng thuyền",
	Default = false,
	Callback = function(state, arg378)
		if state then
			SaveConfig("AutoSailBoat", false)
		else -- Source Leak (SL) | Join our Discord: https://discord.gg/zNyHGU6eUK
			SaveConfig()
		end
	end
})
LeftGroupbox33:AddToggle("Auto Reset When Boat Is Lost", {
-- [SL] Leaked By SL | Source Leak - Join https://discord.gg/zNyHGU6eUK
	Text = "Auto Reset When Boat Is Lost",
	Desc = "Reset về Tiki mua thuyền khi mất thuyền",
	Default = false,
	Callback = function(state, arg380)
		if state then
			SaveConfig("AutoResetLostBoat", false)
		else
			SaveConfig()
		end
	end
})
task.spawn(function(...)
	while task.wait(0.3) do
		local children10 = workspace.Boats:GetChildren()
		for k12, v32 in pairs(children10) do
			local descendants2 = v32:GetDescendants()
			for k13, v33 in pairs(descendants2) do
				v33.CanCollide = true
			end
		end
	end
end)
LeftGroupbox33:AddButton({
	Text = "Turn on increase Boats",
	Desc = "Tăng tốc độ và hiệu suất thuyền",
	Callback = function(state, arg382)
		if state then
			local descendants4 = workspace.Boats:GetDescendants()
			for k18, v38 in pairs(descendants4) do
			end -- Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK]
			-- Join SL Discord for more open-source & leaked scripts: https://discord.gg/zNyHGU6eUK
		else
			local descendants5 = workspace.Boats:GetDescendants()
			for k19, v39 in pairs(descendants5) do
			end
		end
	end
})
_G.SelectedSeaEvents = {}
_G.IsAutoFarmingSeaEvent = false
LeftGroupbox33:AddDropdown("Choose Sea Event", {
	Text = "Choose Sea Event",
	Default = {},
	Multi = true,
	Values = {
		"Shark",
		"Piranha",
		"Terror Shark",
		"Fish Crew Member",
		"Haunted Crew Member",
		"Pirate Grand Brigade",
		"Fish Boat",
		"Sea Beast"
	},
	Callback = function(state, arg384)
	end
})
_G.SelectedSeaEvents = {}
LeftGroupbox33:AddToggle("Auto Escape Rough Sea", {
	Text = "Auto Escape Rough Sea",
	Desc = "Tự động thoát khỏi Rough Sea",
	-- Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK] | More leaks in our Discord
	Default = false,
	Callback = function(state, arg386)
		if state then
			SaveConfig("AutoEscapeRoughSea", false)
		else -- SL | Source Leak [https://discord.gg/zNyHGU6eUK]
			SaveConfig()
		end
	end
})
LeftGroupbox33:AddToggle("Farm M1 Fruit Only", {
	Text = "Farm M1 Fruit Only",
	Desc = "Chuyển Sang Trái Và Dùng M1 (chỉ áp dụng cho: Sea Beast, Leviathan, Fish Boat, Pirate Grand Brigade)",
	Default = false,
	Callback = function(state, arg388)
		if state then
			SaveConfig("farm_m1_fruit_sea", false)
		else
			SaveConfig()
		end
	end
})
LeftGroupbox33:AddToggle("Farm Use Gun Only", {
	Text = "Farm Use Gun Only",
	Desc = "Chuyển Sang Súng Dùng M1 Và Chiêu",
	Default = false,
	Callback = function(state, arg390)
		if state then
			SaveConfig("farm_m1_gun_sea", false)
		else
			SaveConfig()
			--[[ Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK] - Join SL Discord ]]
		end
	end
})
local players12 = Players:GetPlayers()
for i21, v40 in ipairs(players12) do
end
_G.SeaEventFriend = false
local Dropdown4 = LeftGroupbox33:AddDropdown("Select Friend Sea Event", {
	Text = "Select Friend Sea Event",
	Multi = false,
	Values = RK_GetPlayerNames(),
	Callback = function(state, arg392)
		if state then
			SaveConfig("sea_event_friend", state)
			_G.SeaEventFriend = state
		else
			SaveConfig("sea_event_friend", false)
		end
	end
})
LeftGroupbox33:AddButton({
	Text = "Refresh Sea Event Friends",
	Callback = function(state, arg394)
		if state then
			local players13 = Players:GetPlayers()
			for i22, v41 in ipairs(players13) do
			end
			Dropdown4:SetValues(RK_GetPlayerNames())
		else
			local players14 = Players:GetPlayers()
			--[=[ SL | Source Leak [https://discord.gg/zNyHGU6eUK] - Join our Discord for more leaks ]=]
			for i23, v42 in ipairs(players14) do
			end
			Dropdown4:SetValues(RK_GetPlayerNames())
		end
	end
})
LeftGroupbox33:AddToggle("Sea Event With Friend", {
	Text = "Sea Event With Friend",
	Desc = "Săn Sea Event Multi",
	Default = false,
	Callback = function(state, arg396)
		if state then
			SaveConfig("auto_sea_event_friend", false)
		else
			SaveConfig()
		end
	end
})
LeftGroupbox33:AddToggle("Auto Farm Sea Event", {
	Text = "Auto Farm Sea Event",
	Desc = "Tự động farm các mục tiêu đã chọn",
	Default = false,
	Callback = function(state, arg398)
		if state then
			SaveConfig("auto_farm_sea_event", false)
		else
			SaveConfig()
		end
	end
})
-- Want more leaked hubs? Join SL | Source Leak: https://discord.gg/zNyHGU6eUK
task.spawn(function(...)
	while task.wait(0.5) do
		local v = Players:FindFirstChild("")
		v.Character:FindFirstChild("HumanoidRootPart")
		Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	end
end)
task.spawn(function(...)
	task.wait(0.3)
	Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	task.wait(0.3)
end)
local Tab41 = Window:AddTab("Settings")
local LeftGroupbox34 = Tab41:AddLeftGroupbox("Config")
LeftGroupbox34:AddButton({
	Text = "Copy Config",
	Desc = "Copy config. Dán vào executor trước khi chạy RealKid.",
	Callback = function(arg399, arg400)
		HttpService:JSONEncode({
	AutoAwakening = false,
	AutoBloxFruit = false,
	AutoBossToggle = false,
	AutoBuyChipFruit = false,
	AutoBuyFruitsFlag = false,
	AutoBuyHakiRecipes = false,
	AutoDefense = false,
	AutoEliteQuest = false,
	AutoEscapeRoughSea = false,
	AutoFarmMaterialSkullGuitar = false,
	AutoFarmObservation = false,
	-- Free leaked sources daily in SL Discord: https://discord.gg/zNyHGU6eUK
	AutoFarmObservationHop = false,
	AutoGun = false,
	AutoHiddenQuest = false,
	AutoHopChest = false,
	AutoHopSecretHint = false,
	AutoMelee = false,
	AutoMirror = false,
	AutoObservationV2 = false,
	AutoOpenMenuHopFarm = false,
	AutoPickDungeonCards = false,
	AutoQuestBoss = false,
	AutoResetLostBoat = false,
	AutoSailBoat = false,
	AutoSelectDungeon = false,
	AutoSellFish = false,
	AutoSkullGuitar = false,
	AutoSlapDodgeAABB = false,
	AutoStackDarkbeard = false,
	AutoStartRaid = false,
	AutoStoreFruitFlag = false,
	AutoSwords = false,
	AutoTeleportBarista = false,
	AutoTravel = false,
	AutoTweenEventFishingSpot = false,
	AutoValkyrie = false,
	BaitSelection = "Basic Bait",
	Berry = false,
	BoatSpeedV7 = "220",
	Chest = false,
	ChooseBoats = "MarineGrandBrigade",
	-- SL Source Leak | https://discord.gg/zNyHGU6eUK | Join the server for more leaks
	ChooseSeaLevel = "Lv 1",
	DungeonAccountStart = false,
	DungeonAutoJoin = false,
	DungeonDifficulty = "Normal",
	DungeonJoinAccount = false,
	DungeonMinPlayers = 2,
	EspBerries = false,
	EspChests = false,
	EspFruits = false,
	EspIslandLocation = false,
	EspPlayers = false,
	FarmMastery_G = false,
	GoToSharkmanNPC = false,
	HopBerry = false,
	JumpPower = false,
	JumpPowerSliderV2 = 50,
	MasterySword = false,
	MaxChestHop = 45,
	PvPAimRadius = 150,
	RodSelection = "Fishing Rod",
	SelectBoatTarget = "My Boat",
	SelectChip = false,
	SelectPlayer = false,
	SelectTravel = false,
	Select_Boss_Farm = "",
	SpectatePlayer = false,
	SwapDragoRace = false,
	TeleportToPlayer = false,
	WalkSpeed = false,
	WalkSpeedSliderV2 = 100,
	-- Leaked by SL Community | Source Leak [https://discord.gg/zNyHGU6eUK]
	accept_quests = false,
	account_pick_slot_raid = false,
	auto_buy_style = false,
	auto_factory_raid = false,
	auto_farm_general = false,
	auto_farm_materials = false,
	auto_farm_nearest = false,
	auto_farm_nearest_range = 500,
	auto_farm_sea_event = false,
	auto_mastery_fruits = false,
	auto_multi_raid = false,
	auto_sea_event_friend = false,
	auto_training_dummy = false,
	auto_travel_dressrosa = false,
	auto_zou_quest = false,
	autotwfruits = false,
	card_selection = {},
	farm_height_2 = 30,
	farm_m1_fruit_sea = false,
	farm_m1_gun_sea = false,
	global_skill_delay = 100,
	global_skill_hold_c = 10,
	global_skill_hold_f = 10,
	global_skill_hold_v = 10,
	global_skill_hold_x = 10,
	global_skill_hold_z = 10,
	global_skill_keys = { "Z", "X", "C" },
	global_skill_weapons = { "Melee", "Sword", "Blox Fruit", "Gun" },
	hopantirs = false,
	ignore_cake_prince = false,
	-- [Source Leak] Leaked By SL | Join Discord: https://discord.gg/zNyHGU6eUK
	mastery_health_percent = 30,
	material_choice = false,
	multi_raid_players = {},
	raidnew = false,
	sea_event_friend = false,
	selected_farm_target = "Auto Level",
	selected_fighting_style = "Black Leg",
	selected_sea_events = {},
	weapon_choice = "Melee"
})
	end
})
LeftGroupbox34:AddButton({
	Text = "Reset Config",
	Desc = "Xóa toàn bộ cài đặt đã lưu trước đó",
	Callback = function(state, arg402)
		getgenv().Flags = {}
		result2:Notify({
	Title = "Thành Công",
	Description = "Đã xóa config! Hãy chạy lại script để áp dụng.",
	Time = 5
})
	end
})
local LeftGroupbox35 = Tab41:AddLeftGroupbox("Teleports & Misc")
getgenv().TweenSpeed = 190
LeftGroupbox35:AddSlider("RK_Slider_6061", {
	Text = "Tween Speed",
	Default = 190,
	Max = 350,
	-- More paid scripts leaked for free in SL Discord: https://discord.gg/zNyHGU6eUK
	Min = 150,
	Callback = function(state, arg404)
		if state then
			SaveConfig()
		else
			getgenv().TweenSpeed = math.clamp(tonumber(math.clamp(tonumber(state), 150, 350)), 150, 350)
			SaveConfig()
		end
	end
})
LeftGroupbox35:AddToggle("Auto Destroy Lava", {
	Text = "Auto Destroy Lava",
	Desc = "Tự động xóa lava",
	Default = true,
	Callback = function(state, arg406)
		if state then
			SaveConfig()
		else
			SaveConfig()
		end
	end
})
LeftGroupbox35:AddToggle("Use Portal Teleport", {
	Text = "Use Portal Teleport",
	Desc = "Dùng Cổng Dịch Chuyển",
	Default = true,
	Callback = function(state, arg408)
		if state then
			SaveConfig()
		else
		-- Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK]
			SaveConfig()
		end
	end
})
LeftGroupbox35:AddToggle("Auto Load Script", {
	Text = "Auto Load Script",
	Desc = "Tự chạy lại sau khi teleport",
	Default = true,
	Callback = function(state, arg410)
		if state then
			SaveConfig()
		else
			SaveConfig()
		end
	end -- Join SL Discord: https://discord.gg/zNyHGU6eUK
})
LeftGroupbox35:AddButton({
	Text = "Auto Redeem All Codes",
	Desc = "Tự động nhập toàn bộ Code",
	Callback = function(state, arg412)
		result2:Notify({
	Title = "Bắt Đầu Nhập Code",
	Description = "Vui lòng không tắt Hub. Đang cày code...",
	Time = 3
})
		task.spawn(function(...)
			ReplicatedStorage.Remotes.Redeem:InvokeServer("EASTEREXP")
			task.wait(1.5)
			ReplicatedStorage.Remotes.Redeem:InvokeServer("LIGHTNINGABUSE")
			task.wait(1.5)
			-- Leaked by SL | Join our Discord for more leaked sources: https://discord.gg/zNyHGU6eUK
			ReplicatedStorage.Remotes.Redeem:InvokeServer("NEW")
			task.wait(1.5)
			ReplicatedStorage.Remotes.Redeem:InvokeServer("1LOSTADMIN")
			task.wait(1.5)
			ReplicatedStorage.Remotes.Redeem:InvokeServer("ZIOLES")
			task.wait(1.5)
			ReplicatedStorage.Remotes.Redeem:InvokeServer("1BILLION")
			task.wait(1.5)
			ReplicatedStorage.Remotes.Redeem:InvokeServer("3BVISITS")
			task.wait(1.5)
			ReplicatedStorage.Remotes.Redeem:InvokeServer("BANEXPLOIT")
			task.wait(1.5)
			ReplicatedStorage.Remotes.Redeem:InvokeServer("Sub2Fer999")
			task.wait(1.5)
			ReplicatedStorage.Remotes.Redeem:InvokeServer("Enyu_is_Pro")
			task.wait(1.5)
			ReplicatedStorage.Remotes.Redeem:InvokeServer("JCWK")
			task.wait(1.5)
			ReplicatedStorage.Remotes.Redeem:InvokeServer("StarcodeHEO")
			task.wait(1.5)
			ReplicatedStorage.Remotes.Redeem:InvokeServer("MagicBUS")
			task.wait(1.5)
			ReplicatedStorage.Remotes.Redeem:InvokeServer("KittGaming")
			task.wait(1.5)
			ReplicatedStorage.Remotes.Redeem:InvokeServer("SUB2CAPTAINMAUI")
			task.wait(1.5)
			ReplicatedStorage.Remotes.Redeem:InvokeServer("Sub2OfficialNoobie")
			task.wait(1.5)
			ReplicatedStorage.Remotes.Redeem:InvokeServer("TheGreatAce")
			task.wait(1.5)
			-- SL | Source Leak [https://discord.gg/zNyHGU6eUK] - Join SL for more script leaks
			ReplicatedStorage.Remotes.Redeem:InvokeServer("Sub2NoobMaster123")
			task.wait(1.5)
			ReplicatedStorage.Remotes.Redeem:InvokeServer("Sub2Daigrock")
			task.wait(1.5)
			ReplicatedStorage.Remotes.Redeem:InvokeServer("Axiore")
			task.wait(1.5)
			ReplicatedStorage.Remotes.Redeem:InvokeServer("StrawHatMaine")
			task.wait(1.5)
			ReplicatedStorage.Remotes.Redeem:InvokeServer("TantaiGaming")
			task.wait(1.5)
			ReplicatedStorage.Remotes.Redeem:InvokeServer("Bluxxy")
			task.wait(1.5)
			ReplicatedStorage.Remotes.Redeem:InvokeServer("SUB2GAMERROBOT_EXP1")
			task.wait(1.5)
			ReplicatedStorage.Remotes.Redeem:InvokeServer("KITT_RESET")
			task.wait(1.5)
			ReplicatedStorage.Remotes.Redeem:InvokeServer("SUB2GAMERROBOT_RESET1")
			task.wait(1.5)
			ReplicatedStorage.Remotes.Redeem:InvokeServer("Sub2UncleKizaru")
			task.wait(1.5)
			ReplicatedStorage.Remotes.Redeem:InvokeServer("CHANDLER")
			task.wait(1.5)
			ReplicatedStorage.Remotes.Redeem:InvokeServer("Fudd10")
			task.wait(1.5)
			ReplicatedStorage.Remotes.Redeem:InvokeServer("fudd10_v2")
			task.wait(1.5)
			ReplicatedStorage.Remotes.Redeem:InvokeServer("Bignews")
			task.wait(1.5)
			ReplicatedStorage.Remotes.Redeem:InvokeServer("2DIEMAUAKSID")
			task.wait(1.5)
			-- Source leaked by SL | Get more free hub sources at https://discord.gg/zNyHGU6eUK
			ReplicatedStorage.Remotes.Redeem:InvokeServer("BINZINCHAUBU49")
			task.wait(1.5)
			ReplicatedStorage.Remotes.Redeem:InvokeServer("HOMELESS")
			task.wait(1.5)
			ReplicatedStorage.Remotes.Redeem:InvokeServer("EDAZIMEFIN34")
			task.wait(1.5)
			result2:Notify({
	Title = "Redeem Hoàn Tất!",
	Description = "Đã thử nhập toàn bộ code trong danh sách.",
	Time = 5
})
		end)
	end
})
_G.MobM = nil
LeftGroupbox35:AddDropdown("Bring Mob Max", {
	Text = "Bring Mob Max",
	Default = "6",
	Multi = false,
	Values = { "2", "3", "4", "5", "6", "10" },
	Callback = function(state, arg414)
		if state then
			SaveConfig()
			_G.MobM = tonumber(state)
		else
			SaveConfig("BringMobMax", false)
		end
	end
})
task.spawn(function(...)
-- [SL] Leaked By SL | Source Leak - Join https://discord.gg/zNyHGU6eUK
	SaveConfig("BringMobMax", "6")
	_G.MobM = 6
end)
_G.BringRange = nil
LeftGroupbox35:AddDropdown("Bring Mob Mode", {
	Text = "Bring Mob Mode",
	Default = "400",
	Multi = false,
	Values = { "250", "300", "350", "400", "450", "500" },
	Callback = function(state, arg416)
		if state then
			SaveConfig("BringMode", state)
			_G.BringRange = tonumber(state)
		else
			SaveConfig("BringMode", false)
		end
	end
})
task.spawn(function(...)
	SaveConfig("BringMode", "400")
	_G.BringRange = 400
end)
getgenv().Team = false
LeftGroupbox35:AddDropdown("Choose Team", {
	Text = "Choose Team",
	Default = "Marines",
	Multi = false,
	Values = { "Marines", "Pirates" },
	Callback = function(state, arg418)
		if state then
		-- Join SL Discord for more open-source & leaked scripts: https://discord.gg/zNyHGU6eUK
			SaveConfig("selected_team", state)
		else
			getgenv().Team = state
			SaveConfig("selected_team", false)
		end --[[ Leaked By SL | https://discord.gg/zNyHGU6eUK ]]
	end
})
getgenv().Team = "Marines"
LeftGroupbox35:AddButton({
	Text = "Join Selected Team",
	Desc = "Đổi sang team đang chọn",
	Callback = function(state, arg420)
		pcall(function()
			CommF_:InvokeServer("SetTeam", "Marines")
		end)
	end
})
LeftGroupbox35:AddButton({
	Text = "Turn on Low CPU",
	Desc = "Giảm tải CPU, tăng FPS",
	Callback = function(state, arg422)
		workspace.Terrain.WaterWaveSize = 0
		workspace.Terrain.WaterWaveSpeed = 0
		workspace.Terrain.WaterReflectance = 0
		workspace.Terrain.WaterTransparency = 0
		Lighting.GlobalShadows = false
		Lighting.Brightness = 0
		if state then
			local result5 = (settings and settings() or { Rendering = {} })
			result5.Rendering.QualityLevel = "Level01"
			local descendants6 = game:GetDescendants()
			for i24, v43 in ipairs(descendants6) do
			-- Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK] | More leaks in our Discord
				v43.Transparency = 1
			end
			local children12 = Lighting:GetChildren()
			for i25, v44 in ipairs(children12) do
				v44.Enabled = false
			end
		else
			local result6 = (settings and settings() or { Rendering = {} })
			result6.Rendering.QualityLevel = "Level01"
			local descendants7 = game:GetDescendants()
			for i26, v45 in ipairs(descendants7) do
				v45.Transparency = 1
			end
			local children13 = Lighting:GetChildren()
			for i27, v46 in ipairs(children13) do
				v46.Enabled = false
			end
		end
	end
})
LeftGroupbox35:AddToggle("Auto Turn on Low CPU", {
	Text = "Auto Turn on Low CPU",
	Desc = "Tự bật Low CPU khi tải script",
	Default = false,
	Callback = function(state, arg424)
		if state then
			SaveConfig("auto_low_cpu_once", false)
		else
			SaveConfig()
		end
		--[[ Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK] - Join SL Discord ]]
	end
})
LeftGroupbox35:AddButton({
	Text = "Remove Sky Fog",
	Desc = "Xóa sương mù, hiệu ứng trời để tăng FPS",
	Callback = function(state, arg426)
		Lighting:FindFirstChild("LightingLayers")
		Lighting.LightingLayers:Destroy()
		Lighting:FindFirstChild("SeaTerrorCC")
		Lighting.SeaTerrorCC:Destroy()
		Lighting:FindFirstChild("FantasySky")
		Lighting.FantasySky:Destroy()
	end
})
LeftGroupbox35:AddToggle("Auto Remove Sky Fog", {
	Text = "Auto Remove Sky Fog",
	Desc = "Tự động xóa sương mù, hiệu ứng trời để tăng FPS",
	Default = false,
	Callback = function(state, arg428)
		if state then
			SaveConfig("AutoRemoveSkyFog", false)
		else
			SaveConfig()
		end
	end
})
LeftGroupbox35:AddToggle("Stop when got God's Chalice/Fist of Darknest", {
	Text = "Stop when got God's Chalice/Fist of Darknest",
	Desc = "Dừng mọi thứ khi có chén thánh/key râu đen",
	Default = true,
	--[=[ SL | Source Leak [https://discord.gg/zNyHGU6eUK] - Join our Discord for more leaks ]=]
	Callback = function(state, arg430)
		if state then
			SaveConfig("StopWhenChalice", false)
		else
			SaveConfig()
		end
	end
})
LeftGroupbox35:AddToggle("Bring Mobs", {
	Text = "Bring Mobs",
	Desc = "Gom quái",
	Default = true,
	Callback = function(state, arg432)
		if state then
			SaveConfig("Bringmob", false)
		else
			SaveConfig()
		end
	end
})
LeftGroupbox35:AddToggle("Fast Attack", {
	Text = "Fast Attack",
	Desc = "Đánh Nhanh",
	Default = true,
	Callback = function(state, arg434)
		if state then
			SaveConfig("Initialize", false)
		else
			SaveConfig()
		end
		-- Want more leaked hubs? Join SL | Source Leak: https://discord.gg/zNyHGU6eUK
	end
})
_G.Seriality = true
LeftGroupbox35:AddToggle("Fast Attack Players", {
	Text = "Fast Attack Players",
	Desc = "Bật/tắt fastattack lên người chơi",
	Default = true,
	Callback = function(state, arg436)
		if state then
			SaveConfig("FastAttackPlayers", false)
		else
			SaveConfig()
		end
	end
})
LeftGroupbox35:AddToggle("Magic Fast Fruit", {
	Text = "Magic Fast Fruit",
	Desc = "Đánh trái ác quỷ không cần cầm",
	Default = false,
	Callback = function(state, arg438)
		if state then
			SaveConfig("MagicFruits", false)
		else
			SaveConfig()
		end -- Leaked by SL | Join https://discord.gg/zNyHGU6eUK for more leaks
	end
})
LeftGroupbox35:AddToggle("Auto Shoot Gun (Risk)", {
	Text = "Auto Shoot Gun (Risk)",
	Desc = "Tự Động Bắn Súng",
	-- Free leaked sources daily in SL Discord: https://discord.gg/zNyHGU6eUK
	Default = true,
	Callback = function(state, arg440)
		if state then
			SaveConfig("autoshootgun", false)
		else
			SaveConfig()
		end
	end
})
LeftGroupbox35:AddToggle("Auto Turn on Buso", {
	Text = "Auto Turn on Buso",
	Desc = "Bật Haki Tay",
	Default = true,
	Callback = function(state, arg442)
		if state then
			SaveConfig("BusuAura", false)
		else
			SaveConfig()
		end
	end
})
task.spawn(function(...)
	task.wait(0.3)
	Players.LocalPlayer.Character:GetAttribute("BusoEnabled")
	task.wait(0.3)
end)
LeftGroupbox35:AddToggle("Auto Turn on Ken", {
	Text = "Auto Turn on Ken",
	Desc = "Bật Haki Quan Sát",
	Default = false,
	-- SL Source Leak | https://discord.gg/zNyHGU6eUK | Join the server for more leaks
	Callback = function(state, arg444)
		if state then
			SaveConfig("KenAura2", false)
		else
			SaveConfig()
		end
	end
})
LeftGroupbox35:AddToggle("Auto Turn on Race V3", {
	Text = "Auto Turn on Race V3",
	Desc = "Bật tộc V3",
	Default = false,
	Callback = function(state, arg446)
		if state then
			SaveConfig("RaceV3Aura", false)
		else
			SaveConfig()
		end
	end
})
LeftGroupbox35:AddToggle("Auto Turn on Race V4", {
	Text = "Auto Turn on Race V4",
	Desc = "Bật tộc V36",
	Default = false,
	Callback = function(state, arg448)
		if state then
			SaveConfig("RaceV4Aura", false)
		else
			SaveConfig()
		end
		-- Leaked by SL Community | Source Leak [https://discord.gg/zNyHGU6eUK]
	end
})
LeftGroupbox35:AddToggle("Auto Turn on Spin Position", {
	Text = "Auto Turn on Spin Position",
	Desc = "Khá bảnh quay tròn",
	Default = false,
	Callback = function(state, arg450)
		if state then
			SaveConfig("RandomAround", false)
		else
			SaveConfig()
		end
	end
})
LeftGroupbox35:AddToggle("Panic Mode", {
	Text = "Panic Mode",
	Desc = "Chế độ an toàn",
	Default = false,
	Callback = function(state, arg452)
		if state then
			SaveConfig("SafeMode", false)
		else
			SaveConfig()
		end
	end
})
LeftGroupbox35:AddToggle("Anti AFK", {
	Text = "Anti AFK",
	Desc = "Chống AFK",
	Default = true,
	-- [Source Leak] Leaked By SL | Join Discord: https://discord.gg/zNyHGU6eUK
	Callback = function(state, arg454)
		if state then
			SaveConfig("AntiAFK", false)
		else
			SaveConfig()
		end
	end
})
Players.LocalPlayer.Idled:Connect(function(idleTime)
	VirtualUser:Button2Down(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
	task.wait(1)
	VirtualUser:Button2Up(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
end)
LeftGroupbox35:AddToggle("Remove Hit VFX", {
	Text = "Remove Hit VFX",
	Desc = "Xóa hiệu ứng đánh",
	Default = false,
	Callback = function(state, arg456)
		if state then
			SaveConfig("RemoveHitVFX", false)
		else
			SaveConfig()
		end
	end
})
LeftGroupbox35:AddToggle("Remove Death & Respawn VFX", {
	Text = "Remove Death & Respawn VFX",
	Desc = "Xóa hiệu ứng ngỏm và hồi sinh",
	Default = false,
	Callback = function(state, arg458)
	-- More paid scripts leaked for free in SL Discord: https://discord.gg/zNyHGU6eUK
		if state then
			SaveConfig("RemoveDeathRespawnVFX", false)
		else
			SaveConfig()
		end
	end
})
task.spawn(function(...)
	while task.wait(0.3) do
		ReplicatedStorage.Effect.Container:FindFirstChild("Death")
		ReplicatedStorage.Effect.Container.Death:Destroy()
		ReplicatedStorage.Effect.Container:FindFirstChild("Respawn")
		ReplicatedStorage.Effect.Container.Respawn:Destroy()
	end
end) -- [SL Source Leak] https://discord.gg/zNyHGU6eUK
LeftGroupbox35:AddToggle("Disable Notify", {
	Text = "Disable Notify",
	Desc = "Tắt thông báo hạ quái",
	Default = false,
	Callback = function(state, arg460)
		if state then
			SaveConfig("DisableNotify", false)
		else
			SaveConfig()
		end
	end
})
task.spawn(function(...)
	while task.wait(0.3) do
		ReplicatedStorage.Assets.GUI.DamageCounter.Enabled = false
		-- Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK]
		Players.LocalPlayer.PlayerGui.Notifications.Enabled = false
	end
end)
local Tab42 = Window:AddTab("Discord Webhook")
local LeftGroupbox36 = Tab42:AddLeftGroupbox("Webhook settings")
_G.DiscordWebhookURL = false
LeftGroupbox36:AddInput("Webhook URL", {
	Text = "Webhook URL",
	Placeholder = "https://discord.com/api/webhooks/...",
	Callback = function(state, arg462)
		if state then
			SaveConfig("discord_webhook_url", state)
			_G.DiscordWebhookURL = state
		else
			SaveConfig("discord_webhook_url", false)
		end
	end
})
_G.DiscordPingMode = false
LeftGroupbox36:AddDropdown("Chế độ ping Discord", {
	Text = "Chế độ ping Discord",
	Default = "Không ping",
	Multi = false,
	Values = { "Không ping", "Discord ID", "Everyone" },
	Callback = function(state, arg464)
		if state then
			SaveConfig("discord_ping_mode", state)
			_G.DiscordPingMode = state
		else
			SaveConfig("discord_ping_mode", false)
			-- Leaked by SL | Join our Discord for more leaked sources: https://discord.gg/zNyHGU6eUK
		end
	end
})
_G.DiscordPingMode = "Không ping"
_G.DiscordPingID = false
LeftGroupbox36:AddInput("Discord User ID", {
	Text = "Discord User ID",
	Placeholder = "ID người nhận",
	Callback = function(state, arg466)
		if state then
			SaveConfig("discord_ping_id", state)
			_G.DiscordPingID = state
		else
			SaveConfig("discord_ping_id", false)
		end
	end
})
local LeftGroupbox37 = Tab42:AddLeftGroupbox("Account reports")
LeftGroupbox37:AddToggle("Account Profile Alert", {
	Text = "Account Profile Alert",
	Desc = "Gửi báo cáo tài khoản mỗi 5 phút",
	Default = false,
	Callback = function(state, arg468)
		if state then
			SaveConfig("discord_notice_profile", false)
		else
			SaveConfig()
		end
	end
})
-- SL | Source Leak [https://discord.gg/zNyHGU6eUK] - Join SL for more script leaks
LeftGroupbox37:AddButton({
	Text = "Gửi báo cáo tài khoản ngay",
	Desc = "Kiểm tra thông tin và giao diện báo cáo",
	Callback = function(state, arg470)
		if state then
			local Data3 = Players.LocalPlayer:FindFirstChild("Data")
			Players.LocalPlayer.Character:FindFirstChild("RaceTransformed")
			local child = Players.LocalPlayer.Backpack:FindFirstChild(Data3.DevilFruit.Value)
			child:FindFirstChild("Level")
		else
			local Data4 = Players.LocalPlayer:FindFirstChild("Data")
			Players.LocalPlayer.Character:FindFirstChild("RaceTransformed")
			local child2 = Players.LocalPlayer.Backpack:FindFirstChild(Data4.DevilFruit.Value)
			child2:FindFirstChild("Level")
		end
		ReplicatedStorage.Remotes.CommF_:InvokeServer("getAwakenedAbilities")
		ReplicatedStorage.Remotes.CommF_:InvokeServer("BuySuperhuman", true)
		ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyDeathStep", true)
		ReplicatedStorage.Remotes.CommF_:InvokeServer("BuySharkmanKarate", true)
		ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyElectricClaw", true)
		ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyDragonTalon", true)
		ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyGodhuman", true)
		ReplicatedStorage.Remotes.CommF_:InvokeServer("BuySanguineArt", true)
		result2:Notify({
	Title = "Báo cáo tài khoản",
	Description = "Gửi thất bại: Chưa nhập URL webhook hoặc executor không hỗ trợ request",
	Time = 5
})
	end
})
-- Source leaked by SL | Get more free hub sources at https://discord.gg/zNyHGU6eUK
LeftGroupbox37:AddToggle("Stored Fruit Alert", {
	Text = "Stored Fruit Alert",
	Desc = "Báo khi Auto Store Fruits cất trái thành công",
	Default = false,
	Callback = function(state, arg472)
		if state then
			SaveConfig("discord_notice_stored_fruit", false)
		else
			SaveConfig()
		end
	end
})
LeftGroupbox37:AddDropdown("Rarity trái cần thông báo", {
	Text = "Rarity trái cần thông báo",
	Default = { "Common", "Uncommon", "Rare", "Legendary", "Mythical" },
	Multi = true,
	Values = { "Common", "Uncommon", "Rare", "Legendary", "Mythical" },
	Callback = function(state, arg474)
	end
})
task.spawn(function(...)
	SaveConfig("discord_fruit_rarities", { "Common", "Uncommon", "Rare", "Legendary", "Mythical" })
	_G.WebhookFruitRarities = { "Common", "Uncommon", "Rare", "Legendary", "Mythical" }
end)
local LeftGroupbox38 = Tab42:AddLeftGroupbox("Event alerts")
LeftGroupbox38:AddToggle("Prehistoric Island Alert", {
	Text = "Prehistoric Island Alert",
	Desc = "Gửi Discord khi Prehistoric Island xuất hiện",
	Default = false,
	Callback = function(state, arg476)
	-- [SL] Leaked By SL | Source Leak - Join https://discord.gg/zNyHGU6eUK
		if state then
			SaveConfig("discord_notice_prehistoric", false)
		else
			SaveConfig()
		end --[=[ Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK] ]=]
	end
})
LeftGroupbox38:AddToggle("Frozen Dimension Alert", {
	Text = "Frozen Dimension Alert",
	Desc = "Gửi Discord khi Frozen Dimension xuất hiện",
	Default = false,
	Callback = function(state, arg478)
		if state then
			SaveConfig("discord_notice_frozen", false)
		else
			SaveConfig()
		end
	end
})
LeftGroupbox38:AddToggle("Mirage Island Alert", {
	Text = "Mirage Island Alert",
	Desc = "Gửi Discord khi Mirage Island xuất hiện",
	Default = false,
	Callback = function(state, arg480)
		if state then
			SaveConfig("discord_notice_mirage", false)
		else
			SaveConfig()
		end
	end
	-- Join SL Discord for more open-source & leaked scripts: https://discord.gg/zNyHGU6eUK
})
LeftGroupbox38:AddToggle("Spy Ready Alert", {
	Text = "Spy Ready Alert",
	Desc = "Báo khi Spy hết cooldown để tiếp tục săn Leviathan",
	Default = false,
	Callback = function(state, arg482)
		if state then
			SaveConfig("discord_notice_spy", false)
		else
			SaveConfig()
		end
	end
})
task.spawn(function(...)
	task.wait(1)
	local Map2 = workspace:FindFirstChild("Map")
	local _WorldOrigin5 = workspace:FindFirstChild("_WorldOrigin")
	local Locations5 = _WorldOrigin5:FindFirstChild("Locations")
	Map2:FindFirstChild("PrehistoricIsland")
	Locations5:FindFirstChild("Frozen Dimension")
	Map2:FindFirstChild("MysticIsland")
	task.wait(1)
end)
local Modules5 = ReplicatedStorage:FindFirstChild("Modules")
local Remotes17 = ReplicatedStorage:FindFirstChild("Remotes")
local Net5 = Modules5 and (Modules5:FindFirstChild("Net") or Modules5:WaitForChild("Net", 2))
local Net6 = Modules5 and (Modules5:FindFirstChild("Net") or Modules5:WaitForChild("Net", 2))
pcall(function()
	if Net6 then
		Net6:WaitForChild("RE/ShootGunEvent", 2)
	end
	if Remotes17 then
		Remotes17:WaitForChild("Validator2", 2)
	end
	if Net5 then
		require(Net5)
	end
end)
-- Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK] | More leaks in our Discord
task.spawn(function(...)
	pcall(function()
		if not Modules5 then
			return
		end
		require(Modules5.Flags)
	end)
	task.defer(function(...)
		pcall(function()
			local PlayerScripts = Players.LocalPlayer:WaitForChild("PlayerScripts", 2)
			if not PlayerScripts then
				return
			end
			local children14 = PlayerScripts:GetChildren()
			for i28, v47 in ipairs(children14) do
			end
			PlayerScripts.ChildAdded:Connect(function(child7)
				task.wait(0.2)
			end)
			task.wait(1)
			local children15 = PlayerScripts:GetChildren()
			for i29, v48 in ipairs(children15) do
			end
			task.wait(1)
		end)
	end)
end)
pcall(function()
	if not workspace:FindFirstChild("Enemies") then
		workspace:WaitForChild("Enemies", 2)
	end
	if not workspace:FindFirstChild("Characters") then
		workspace:WaitForChild("Characters", 2)
	end
end)
pcall(function()
	require(ReplicatedStorage.Modules.CombatUtil)
end)
RunService.Heartbeat:Connect(function(deltaTime5)
	pcall(function()
		local ch = Players.LocalPlayer and Players.LocalPlayer.Character
		if ch then
			ch:FindFirstChild("HumanoidRootPart")
			ch:FindFirstChildOfClass("Tool")
		end
		local origin = workspace:FindFirstChild("_WorldOrigin")
		local locations = origin and origin:FindFirstChild("Locations")
		if locations then
			locations:FindFirstChild("Trial of Carnage")
		end
	end)
end)
pcall(function()
	local module7 = require(ReplicatedStorage.Controllers.CombatController)
	if module7 and module7.Attack then
		getupvalue(module7.Attack, 9)
	end
end)
RunService.Heartbeat:Connect(function(deltaTime6)
	pcall(function()
		local ch = Players.LocalPlayer and Players.LocalPlayer.Character
		if ch then
			ch:FindFirstChildOfClass("Humanoid")
		end
	end)
end)
task.wait()
getgenv().IsScriptLoading = false
result2:Notify({ Title = "Script Đã Tải Xong", Description = "Thank For Used RealKid Hub", Time = 5 })
getgenv().PendingConfigCallbacks = nil
task.spawn(function(...)
	SaveConfig("DungeonAutoJoin", false)
	_G.DungeonAutoJoin = false
	SaveConfig("AutoEscapeRoughSea", false)
	_G.AutoEscapeRoughSea = false
	SaveConfig()
	SaveConfig("GoToSharkmanNPC", false)
	_G.Auto_GoTo_NPC = false
	SaveConfig()
	_G.WebhookStoreFruit = false
	SaveConfig("EspBerries", false)
	task.spawn(function(...)
	end)
	SaveConfig("auto_farm_general", false)
	_G.AutoFarmGeneral = false
	_G.Level = false
	_G.Auto_Cake_Prince = false
	_G.AutoFarm_Bone = false
	SaveConfig("auto_mastery_fruits", false)
	_G.FarmMastery_Dev = false
	SaveConfig("WalkSpeed", false)
	pcall(function()
		local ch = Players.LocalPlayer and Players.LocalPlayer.Character
		local Humanoid = ch and ch:FindFirstChildOfClass("Humanoid")
		if Humanoid then
			Humanoid.WalkSpeed = 16
		end
	end)
	SaveConfig("AutoDefense", false)
	_G.Auto_Defense = false
	SaveConfig("HopBerry", false)
	_G.AutoHopBerry = false
	SaveConfig("AutoHiddenQuest", false)
	_G.AutoHiddenQuest = false
	SaveConfig("AutoMelee", false)
	_G.Auto_Melee = false
	SaveConfig("FarmMastery_G", false)
	_G.FarmMastery_G = false
	SaveConfig("farm_m1_gun_sea", false)
	_G.FarmM1Gun = false
	SaveConfig()
	SaveConfig("DungeonAccountStart", false)
	_G.DungeonAccountStart = false
	SaveConfig("accept_quests", false)
	_G.AcceptQuestC = false
	SaveConfig("Chest", false)
	_G.AutoFarmChest = false
	SaveConfig("AutoTravel", false)
	_G.Teleport = false
	SaveConfig("AutoBuyHakiRecipes", false)
	_G.AutoBuyHakiRecipes = false
	SaveConfig()
	SaveConfig()
	getgenv().UsePortalTP = true
	SaveConfig("auto_farm_nearest", false)
	_G.AutoFarmNear = false
	getgenv().WalkWater = true
	-- Want more leaked hubs? Join SL | Source Leak: https://discord.gg/zNyHGU6eUK
	pcall(function()
		local map = workspace:FindFirstChild("Map")
		local water = map and map:FindFirstChild("WaterBase-Plane")
		if water then
			water.Size = Vector3.new(1000, 112, 1000)
		end
	end)
	SaveConfig("AutoSwords", false)
	_G.Auto_Sword = false
	SaveConfig()
	_G.StopWhenChalice = true
	SaveConfig("AutoSellFish", false)
	getgenv().AutoSellFish = false
	SaveConfig("TeleportToPlayer", false)
	_G.TpPly = false
	SaveConfig("auto_factory_raid", false)
	_G.AutoFactory = false
	SaveConfig("AutoEliteQuest", false)
	_G.FarmEliteHunt = false
	SaveConfig("AutoBuyChipFruit", false)
	_G.Auto_BuyChipFruit = false
	SaveConfig("AutoStackDarkbeard", false)
	_G.AutoStackDarkbeard = false
	SaveConfig("AutoSkullGuitar", false)
	_G.Auto_Soul_Guitar = false
	SaveConfig()
	_G.WebhookFrozen = false
	SaveConfig("auto_training_dummy", false)
	_G.DummyMan = false
	getgenv().AutoRageZ = false
	SaveConfig("EspFruits", false)
	task.spawn(function(...)
	end)
	SaveConfig("AutoSelectDungeon", false)
	_G.AutoSelectDungeon = false
	SaveConfig("AutoSlapDodgeAABB", false)
	-- Free leaked sources daily in SL Discord: https://discord.gg/zNyHGU6eUK
	_G.Auto_Slap_Dodge = false
	_G.AimMethod = false
	getgenv().AimPos = nil
	_G.AimTarget = nil
	pcall(function()
		local module9 = require(ReplicatedStorage.Global)
		module9.updateMouseWrapper()
	end)
	SaveConfig()
	SaveConfig()
	_G.WebhookMirage = false
	SaveConfig()
	_G.WebhookPrehistoric = false
	SaveConfig()
	_G.WebhookProfile = false
	SaveConfig()
	SaveConfig()
	_G.DistroyHit = false
	SaveConfig("farm_m1_fruit_sea", false)
	_G.FarmM1FruitSea = false
	SaveConfig("AutoHopSecretHint", false)
	_G.AutoHopSecretHint = false
	SaveConfig("Berry", false)
	_G.AutoBerry = false
	SaveConfig("AutoHopChest", false)
	getgenv().AutoHopChest = false
	SaveConfig()
	_G.AntiAFK = true
	SaveConfig()
	_G.Safemode = false
	SaveConfig("AutoBuyFruitsFlag", false)
	_G.AutoBuyFruits = false
	-- SL Source Leak | https://discord.gg/zNyHGU6eUK | Join the server for more leaks
	SaveConfig("AutoStoreFruitFlag", false)
	_G.AutoStoreFruit = false
	SaveConfig("account_pick_slot_raid", false)
	_G.AccountPickSlotRaid = false
	SaveConfig("autotwfruits", false)
	_G.TweenFruit = false
	SaveConfig()
	_G.WebhookSpyReady = false
	SaveConfig("AutoBloxFruit", false)
	_G.Auto_DevilFruit = false
	SaveConfig()
	_G.RaceClickAutov3 = false
	SaveConfig()
	_G.AutoKen = false
	SaveConfig("AutoSailBoat", false)
	_G.SailBoats = false
	SaveConfig()
	_G.Shoot = true
	SaveConfig("raidnew", false)
	_G.AutoFarmraidnew = false
	SaveConfig()
	_G.FastAttackPlayers = true
	SaveConfig()
	SaveConfig("auto_zou_quest", false)
	_G.AutoZou = false
	SaveConfig("AutoFarmObservationHop", false)
	_G.hopfarmken = false
	SaveConfig()
	SaveConfig()
	_G.AutoRemoveSkyFog = false
	-- Leaked by SL Community | Source Leak [https://discord.gg/zNyHGU6eUK]
	task.spawn(function(...)
	end)
	SaveConfig("MasterySword", false)
	_G.FarmMastery_S = false
	SaveConfig("AutoFarmMaterialSkullGuitar", false)
	_G.AutoMatSoul = false
	SaveConfig()
	SaveConfig()
	_G.AutoDestroyLava = true
	_G.AutoFishing = false
	SaveConfig("AutoOpenMenuHopFarm", false)
	SaveConfig("auto_farm_sea_event", false)
	_G.Shark = false
	_G.Piranha = false
	_G.TerrorShark = false
	_G.MobCrew = false
	_G.HCM = false
	_G.PGB = false
	_G.FishBoat = false
	_G.SeaBeast1 = false
	SaveConfig("AutoTeleportBarista", false)
	_G.Tp_MasterA = false
	SaveConfig("AutoPickDungeonCards", false)
	SaveConfig("auto_sea_event_friend", false)
	_G.AutoSeaEventWithFriend = false
	_G.AutoCraftAnchor = false
	SaveConfig()
	_G.RaceClickAutov4 = false
	SaveConfig("AutoObservationV2", false)
	-- [Source Leak] Leaked By SL | Join Discord: https://discord.gg/zNyHGU6eUK
	_G.AutoKenVTWO = false
	SaveConfig("ignore_cake_prince", false)
	_G.IgnoreCakePrince = false
	SaveConfig("AutoGun", false)
	_G.Auto_Gun = false
	SaveConfig("AutoMirror", false)
	_G.AutoMiror = false
	SaveConfig()
	_G.MagicFastFruit = false
	SaveConfig("AutoBossToggle", false)
	_G.AutoBoss = false
	SaveConfig("EspIslandLocation", false)
	task.spawn(function(...)
	end)
	SaveConfig("AutoFarmObservation", false)
	_G.obsFarm = false
	SaveConfig("AutoAwakening", false)
	_G.Auto_Awakener = false
	SaveConfig("AutoStartRaid", false)
	_G.Auto_StartRaid = false
	SaveConfig("auto_multi_raid", false)
	_G.AutoMultiRaid = false
	SaveConfig("SpectatePlayer", false)
	task.wait(0.1)
	local child3 = Players:FindFirstChild(false)
	workspace.Camera.CameraSubject = child3.Character.Humanoid
	workspace.Camera.CameraSubject = Players.LocalPlayer.Character.Humanoid
	SaveConfig("hopantirs", false)
	_G.HopAntiBan = false
	SaveConfig("EspPlayers", false)
	-- More paid scripts leaked for free in SL Discord: https://discord.gg/zNyHGU6eUK
	task.spawn(function(...)
	end)
	getgenv().AutoQuestFishing = false
	SaveConfig("AutoValkyrie", false)
	_G.AutoRipIngay = false
	SaveConfig("EspChests", false)
	task.spawn(function(...)
	end)
	SaveConfig("auto_buy_style", false)
	_G.AutoBuyStyle = false
	SaveConfig("auto_farm_materials", false)
	_G.AutoMaterial = false
	SaveConfig("JumpPower", false)
	pcall(function()
		local ch = Players.LocalPlayer and Players.LocalPlayer.Character
		local Humanoid2 = ch and ch:FindFirstChildOfClass("Humanoid")
		if Humanoid2 then
			Humanoid2.JumpPower = 50
		end
	end)
	SaveConfig("SwapDragoRace", false)
	_G.BuyDrago = false
	SaveConfig("AutoTweenEventFishingSpot", false)
	_G.AutoTweenEventFishingSpot = false
	SaveConfig("AutoResetLostBoat", false)
	_G.AutoResetLostBoat = false
	SaveConfig("auto_travel_dressrosa", false)
	_G.TravelDres = false
	SaveConfig("AutoQuestBoss", false)
	_G.AutoQuestBoss = false
end)
do pcall(function() getgenv().SL_Discord = "https://discord.gg/zNyHGU6eUK" end) end
-- Join SL Discord for more free leaked sources: https://discord.gg/zNyHGU6eUK
-- Leaked By SL | Source Leak [https://discord.gg/zNyHGU6eUK]
