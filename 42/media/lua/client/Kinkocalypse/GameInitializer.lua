require("Kinkocalypse/Data/Constants");
require("Kinkocalypse/Data/ClassDefinitions");
require("Kinkocalypse/Data/Restrictions");
require("Kinkocalypse/ModConfigs");
require("Kinkocalypse/Utils");

require("Kinkocalypse/LocksController");
require("Kinkocalypse/Data/LocksProvider");
require("Kinkocalypse/ItemsController");
require("Kinkocalypse/Data/DevicesProvider");
require("Kinkocalypse/PlayerController");

Kinkocalypse = Kinkocalypse or {};
Kinkocalypse.BondageGearList = Kinkocalypse.BondageGearList or {};
Kinkocalypse.BondageGearSlotsList = Kinkocalypse.BondageGearSlotsList or {
	"PlugVaginal",
	"PlugAnal",
	"PiercingNipples",
	"PiercingGenetails",
	"Collar",
	"WristCuffs",
	"AnkleCuffs",
	"Corset",
	"BodySuit",
	"ChastityBra",
	"ChastityBelt",
	"Gloves",
	"Boots",
	"Hood",
	"Gag",
	"Blindfold"
};

local function AddBondageGearToList(name, flags)
	if Kinkocalypse.BondageGearList[name] then
		print("KinkDbg: BondageGear '"..name.." is registered already!");
		return;
	end
	
    Kinkocalypse.BondageGearList[name] = {
        Id = name,
        OnlyFemale = Kinkocalypse.ParseInitializationFlag(flags, "OnlyFemale", false),
		AllowRandom = Kinkocalypse.ParseInitializationFlag(flags, "AllowRandom", true),
		RandomChance = flags.RandomChance or 50,
		Slot = flags.Slot or "",
    };
end

function Kinkocalypse.OverrideProfessions()
	-- Build 42 profession cost is declared in KinkCharacters.txt.
end

function Kinkocalypse.InitializeProfessions()
	Kinkocalypse.OverrideProfessions();
	
	AddBondageGearToList("Kinkocalypse.Collar_Steel", { Slot = "Collar", RandomChance = 150 });
	AddBondageGearToList("Kinkocalypse.Cuffs_Wrists_Steel", { Slot = "WristCuffs", RandomChance = 150 });
	AddBondageGearToList("Kinkocalypse.Cuffs_WristsAndElbows_Steel", { Slot = "WristCuffs", RandomChance = 150 });
	AddBondageGearToList("Kinkocalypse.Cuffs_Ankles_Steel", { Slot = "AnkleCuffs", RandomChance = 150 });
	AddBondageGearToList("Kinkocalypse.Corset_Steel", { Slot = "Corset", RandomChance = 150 });
	AddBondageGearToList("Kinkocalypse.Blindfold_Steel", { Slot = "Blindfold", RandomChance = 25 });
	AddBondageGearToList("Kinkocalypse.Gag_Panel_Steel", { Slot = "Gag", RandomChance = 15 });
	AddBondageGearToList("Kinkocalypse.Gag_Panel_Plug_Steel", { Slot = "Gag", RandomChance = 25 });
	AddBondageGearToList("Kinkocalypse.ChastityBelt_Female_Steel", { Slot = "ChastityBelt", OnlyFemale = true, RandomChance = 250 });
	AddBondageGearToList("Kinkocalypse.ChastityBelt_ThighsChains_Female_Steel", { Slot = "ChastityBelt", OnlyFemale = true, RandomChance = 250 });
	AddBondageGearToList("Kinkocalypse.ChastityBra_Steel", { Slot = "ChastityBra", OnlyFemale = true, RandomChance = 250 });
	AddBondageGearToList("Kinkocalypse.SlaveAnklets_Steel", { Slot = "Boots", RandomChance = 50 });
	AddBondageGearToList("Kinkocalypse.Reinforced_Latex_Bodysuit", { Slot = "BodySuit", RandomChance = 200 });
	AddBondageGearToList("Kinkocalypse.Reinforced_Latex_Corset", { Slot = "Corset", RandomChance = 150 });
	AddBondageGearToList("Kinkocalypse.Reinforced_Latex_Gloves", { Slot = "Gloves", RandomChance = 150 });
	AddBondageGearToList("Kinkocalypse.Reinforced_Latex_Boots", { Slot = "Boots", RandomChance = 150 });
	AddBondageGearToList("Kinkocalypse.Reinforced_Latex_Hood", { Slot = "Hood", RandomChance = 150 });
	AddBondageGearToList("Kinkocalypse.Reinforced_Latex_Hood_Blinded", { Slot = "Hood", RandomChance = 25 });
	AddBondageGearToList("Kinkocalypse.Steel_Plug_Anal", { Slot = "PlugAnal", RandomChance = 250 });
	AddBondageGearToList("Kinkocalypse.Steel_Plug_Vaginal", { Slot = "PlugVaginal", OnlyFemale = true, RandomChance = 150 });
	AddBondageGearToList("Kinkocalypse.Piercing_Nipples", { Slot = "PiercingNipples", RandomChance = 100 });
	AddBondageGearToList("Kinkocalypse.Piercing_Genetails", { Slot = "PiercingGenetails", RandomChance = 100 });
	AddBondageGearToList("Kinkocalypse.Collar_Steel_Bell", { Slot = "Collar", RandomChance = 100 });
	AddBondageGearToList("Kinkocalypse.Piercing_Nipples_Bell", { Slot = "PiercingNipples", RandomChance = 75 });
	AddBondageGearToList("Kinkocalypse.Piercing_Genetails_Bell", { Slot = "PiercingGenetails", RandomChance = 75 });
	AddBondageGearToList("Kinkocalypse.Reinforced_Latex_Boots_Pony", { Slot = "Boots", RandomChance = 100 });
	AddBondageGearToList("Kinkocalypse.Reinforced_Latex_Gloves_Pony", { Slot = "Gloves", RandomChance = 25 });
	AddBondageGearToList("Kinkocalypse.Reinforced_Latex_BondageMittens", { Slot = "Gloves", RandomChance = 25 });
	AddBondageGearToList("Kinkocalypse.Steel_Ball_Handcuffs", { Slot = "Gloves", RandomChance = 20 });
	AddBondageGearToList("Kinkocalypse.Gag_Ring", { Slot = "Gag", RandomChance = 50 });
	AddBondageGearToList("Kinkocalypse.Gag_Ball", { Slot = "Gag", RandomChance = 30 });
end


function Kinkocalypse.AddAllItems(player)
	if not player then return; end

	local inventory = player:getInventory();
	for name, data in pairs(Kinkocalypse.BondageGearList) do
		if data.Id and data.Id ~= "" then
			inventory:AddItem(data.Id);
		end
	end
	inventory:AddItem("Kinkocalypse.RestrictionsMasterKey");
	inventory:AddItem("Base.BlowTorch");
	inventory:AddItem("Base.Saw");
	
	inventory:AddItems("Base.Padlock", 5);
	inventory:AddItems("Base.Paperclip", 25);
end

function Kinkocalypse.GetRandomBondageItemBySlot(slotName, isFemale)
	local matchingItems = {}

	local totalWeight = 0.0;
	for _, gear in pairs(Kinkocalypse.BondageGearList) do
		if gear.Slot == slotName and (isFemale or not gear.OnlyFemale) then
			table.insert(matchingItems, gear);
			totalWeight = totalWeight + gear.RandomChance;
		end
	end
	
	if #matchingItems == 0 then return nil; end
	local roll = ZombRand(totalWeight);
	local accumulated = 0;

	for _, gear in ipairs(matchingItems) do
		accumulated = accumulated + gear.RandomChance;
		if roll < accumulated then return gear.Id; end
	end
	return matchingItems[ZombRand(#matchingItems) + 1].Id
end

local function ProcessDeviceLocks(item, deviceData, weldChance)
	deviceData = deviceData or Kinkocalypse.ItemsController.GetDeviceData(item);
	if deviceData and deviceData.Locks then
		for i, lock in pairs(deviceData.Locks) do
			lock.IsOpen = false;
			lock.IsBroken = false;
			if Kinkocalypse.GetChance(weldChance) then
				lock.IsWelded = true;
			end
		end
	end
end

local function ProcessDeviceChains(item, deviceData, chainsWeldChance, locksWeldChance)
	deviceData = deviceData or Kinkocalypse.ItemsController.GetDeviceData(item);
	if deviceData and deviceData.ChainsSlots and #deviceData.ChainsSlots > 0 then
		local selectedChain = deviceData.ChainsSlots[ZombRand(#deviceData.ChainsSlots) + 1];
		if selectedChain and selectedChain ~= "" and selectedChain ~= "WorldChain" then
			deviceData.ChainsData = Kinkocalypse.CreateChainsData(item, 1.0, 1.0, selectedChain, nil);
			if Kinkocalypse.GetChance(chainsWeldChance) then
				deviceData.ChainsData.IsWelded = true;
			end
			
			deviceData.ChainsData.ChainLock.IsOpen = false;
			deviceData.ChainsData.ChainLock.IsBroken = false;
			if Kinkocalypse.GetChance(locksWeldChance) then
				deviceData.ChainsData.ChainLock.IsWelded = true;
			end
		end
	end
end

local function OnNewGame(player, square)
	if Kinkocalypse.Configs.EnableModDebug then
		Kinkocalypse.AddAllItems(player);
	end
	
	local isFemale = player:isFemale();
	local inventory = player:getInventory();
	local kinkData = Kinkocalypse.PlayerController.GetPlayerModData(player);
	local addRandomDevices = false;
	local getRandomDeviceMult = 1.0;
	local devicesSlot = {};
	local deviceWeldChance = 0;
	local deviceLocksWeldChance = 0;
	local deviceChainsChance = 0;
	
	-- handle professions
	if Kinkocalypse.IsProfession(player, "sexslave") then
		getRandomDeviceMult = getRandomDeviceMult + 2.0;
		addRandomDevices = true;
		deviceWeldChance = deviceWeldChance + 100;
		deviceLocksWeldChance = deviceLocksWeldChance + 50;
		deviceChainsChance = deviceChainsChance + 25;
		
		if Kinkocalypse.Configs.EnableSexSlavePresetitems and isFemale then
			devicesSlot["Collar"] = "Kinkocalypse.Collar_Steel";
			devicesSlot["WristCuffs"] = "Kinkocalypse.Cuffs_WristsAndElbows_Steel";
			devicesSlot["AnkleCuffs"] = "Kinkocalypse.Cuffs_Ankles_Steel";
			devicesSlot["ChastityBelt"] = "Kinkocalypse.ChastityBelt_ThighsChains_Female_Steel";
			devicesSlot["ChastityBra"] = "Kinkocalypse.ChastityBra_Steel";
			devicesSlot["PiercingNipples"] = "Kinkocalypse.Piercing_Nipples";
			devicesSlot["PiercingGenetails"] = "Kinkocalypse.Piercing_Genetails";
			devicesSlot["PlugVaginal"] = "Kinkocalypse.Steel_Plug_Vaginal";
			devicesSlot["PlugAnal"] = "Kinkocalypse.Steel_Plug_Anal";
			devicesSlot["Corset"] = "Kinkocalypse.Corset_Steel";
			devicesSlot["Gag"] = "Kinkocalypse.Gag_Panel_Plug_Steel";
		else
			devicesSlot["Collar"] = Kinkocalypse.GetRandomBondageItemBySlot("Collar", isFemale);
			devicesSlot["WristCuffs"] = Kinkocalypse.GetRandomBondageItemBySlot("WristCuffs", isFemale);
			devicesSlot["AnkleCuffs"] = Kinkocalypse.GetRandomBondageItemBySlot("AnkleCuffs", isFemale);
			devicesSlot["ChastityBelt"] = Kinkocalypse.GetRandomBondageItemBySlot("ChastityBelt", isFemale);
			devicesSlot["ChastityBra"] = Kinkocalypse.GetRandomBondageItemBySlot("ChastityBra", isFemale);
			devicesSlot["PiercingNipples"] = Kinkocalypse.GetRandomBondageItemBySlot("PiercingNipples", isFemale);
			devicesSlot["PiercingGenetails"] = Kinkocalypse.GetRandomBondageItemBySlot("PiercingGenetails", isFemale);
			devicesSlot["PlugVaginal"] = Kinkocalypse.GetRandomBondageItemBySlot("PlugVaginal", isFemale);
			devicesSlot["PlugAnal"] = Kinkocalypse.GetRandomBondageItemBySlot("PlugAnal", isFemale);
		end
	end
	if Kinkocalypse.IsProfession(player, "prostitute") then
		getRandomDeviceMult = getRandomDeviceMult + 0.5;
		addRandomDevices = true;
	end
	
	-- handle traits
	if Kinkocalypse.HasTrait(player, "sexaddict") then
		getRandomDeviceMult = getRandomDeviceMult + 0.5;
		deviceWeldChance = deviceWeldChance + 25;
		deviceLocksWeldChance = deviceLocksWeldChance + 10;
		deviceChainsChance = deviceChainsChance + 5;
	end	
	if Kinkocalypse.HasTrait(player, "nymphomaniac") then
		getRandomDeviceMult = getRandomDeviceMult + 0.25;
		addRandomDevices = true;
	end
	if Kinkocalypse.HasTrait(player, "lewd") then
		getRandomDeviceMult = getRandomDeviceMult + 0.5;
		deviceWeldChance = deviceWeldChance + 25;
		deviceLocksWeldChance = deviceLocksWeldChance + 10;
		deviceChainsChance = deviceChainsChance + 5;
		addRandomDevices = true;
	end
	if Kinkocalypse.HasTrait(player, "submissive") then
		getRandomDeviceMult = getRandomDeviceMult + 1.5;
		deviceWeldChance = deviceWeldChance + 50;
		deviceLocksWeldChance = deviceLocksWeldChance + 20;
		deviceChainsChance = deviceChainsChance + 15;
		addRandomDevices = true;
	end
	if Kinkocalypse.HasTrait(player, "wimp") then
		devicesSlot["ChastityBelt"] = Kinkocalypse.GetRandomBondageItemBySlot("ChastityBelt", isFemale);
		devicesSlot["ChastityBra"] = Kinkocalypse.GetRandomBondageItemBySlot("ChastityBra", isFemale);
	end
	
	-- add random bondage gears
	if addRandomDevices or Kinkocalypse.Configs.EnableRandomRestrictionsOnStart then
		for name, data in pairs(Kinkocalypse.BondageGearList) do
			if not devicesSlot[data.Slot] and data.Id and data.Id ~= "" then
				local chance = data.RandomChance * getRandomDeviceMult;
				if Kinkocalypse.GetChance(chance) then
					devicesSlot[data.Slot] = data.Id;
				end
			end
		end
	end
	
	-- and process devices
	local hasAnyDevices = false;
	for _, id in pairs(devicesSlot) do
		if id ~= nil and id ~= "" then
			hasAnyDevices = true;
			break;
		end
	end
	
	if hasAnyDevices then
		for i, slotName in ipairs(Kinkocalypse.BondageGearSlotsList) do
			local itemId = devicesSlot[slotName];
			if itemId ~= nil and itemId ~= "" then
				local item = inventory:AddItem(itemId);
				if item then
					local deviceData = Kinkocalypse.ItemsController.GetDeviceData(item);
					if deviceData then
						Kinkocalypse.ItemsController.EquipItem(item, player, kinkData, false);
						ProcessDeviceLocks(item, deviceData, deviceLocksWeldChance);
						if deviceData.AllowWeld and Kinkocalypse.GetChance(deviceWeldChance) then
							deviceData.IsWelded = true;
						end
						if deviceData.AllowChains and Kinkocalypse.GetChance(deviceChainsChance) then
							ProcessDeviceChains(item, deviceData, deviceWeldChance, deviceLocksWeldChance);
						end
					end
				end
			end
		end
	end
	kinkData.IsPlayerInitialized = true;
end

Events.OnNewGame.Add(OnNewGame);
