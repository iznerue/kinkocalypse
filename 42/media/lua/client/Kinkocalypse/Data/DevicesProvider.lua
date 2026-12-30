require("Kinkocalypse/Data/Constants");
require("Kinkocalypse/Data/ClassDefinitions");
require("Kinkocalypse/Data/Restrictions");
require("Kinkocalypse/ModConfigs");
require("Kinkocalypse/Utils");

require("Kinkocalypse/LocksController");
require("Kinkocalypse/Data/LocksProvider");
require("Kinkocalypse/ItemsController");

Kinkocalypse = Kinkocalypse or {};

function Kinkocalypse.GetDeviceBodyparts(item)
	if not item then return {}; end

	local bodyParts = {};
	local bloodClothingParts = item:getBloodClothingType();
	if not bloodClothingParts or bloodClothingParts:isEmpty() then
		return bodyParts;
	end

	local bloodParts = BloodClothingType.getCoveredParts(bloodClothingParts);
	if not bloodParts then return bodyParts; end

	for i = 0, bloodParts:size() - 1 do
		local bloodPart = bloodParts:get(i);
		local bodyPart = Kinkocalypse.Constants.BloodPartToBodyPart[bloodPart];
		if bodyPart then
			bodyParts[bodyPart] = bodyPart;
		end
	end
	return bodyParts;
end

function Kinkocalypse.CreateAbstractItemData(item, durabilityExtraMul, sturdinessExtraMul, locksCount)
	if not item then return; end
	local deviceData = Kinkocalypse.ClassDefinitions.CreateBase_DeviceData();
	durabilityExtraMul = durabilityExtraMul or 1.0;
	sturdinessExtraMul = sturdinessExtraMul or 1.0;

	deviceData.DurabilityMax = Kinkocalypse.Configs.SpawnDeviceDurablitiyMult * 
		ZombRand(Kinkocalypse.Configs.SpawnDeviceDurablitiyMin, Kinkocalypse.Configs.SpawnDeviceDurablitiyMax);
	deviceData.DurabilityMax = deviceData.DurabilityMax * durabilityExtraMul;

	deviceData.Sturdiness = Kinkocalypse.Configs.SpawnDeviceSturdinessMult * 
		ZombRand(Kinkocalypse.Configs.SpawnDeviceSturdinessMin, Kinkocalypse.Configs.SpawnDeviceSturdinessMax);
	deviceData.Sturdiness = deviceData.Sturdiness * sturdinessExtraMul;
	
	deviceData.IsBroken = Kinkocalypse.GetChance(Kinkocalypse.Configs.SpawnDeviceBrokenChance) or false;

	deviceData.Durability = deviceData.IsBroken and 0 or deviceData.DurabilityMax;
	
	if locksCount and locksCount > 0 then
		if Kinkocalypse.GetChance(Kinkocalypse.Configs.SpawnDeviceExtraLockChance) then 
			locksCount = locksCount + 1;
		end
		deviceData.Locks = Kinkocalypse.CreateRandomLocks(locksCount);
		deviceData.LocksCount = locksCount;
	end
	
	deviceData.BodyParts = Kinkocalypse.GetDeviceBodyparts(item);
	return deviceData;
end

function Kinkocalypse.InitializeRestrictionDevice(item, deviceData)
	if not item or not deviceData then return; end
	item:getModData().KinkDeviceData = Kinkocalypse.DeepCopy(deviceData);
end

function Kinkocalypse.CreateChainsData(item, durabilityExtraMul, sturdinessExtraMul, chainSlot, bindedPosition, chainLength)
	if not item then return; end
	local chainData = Kinkocalypse.ClassDefinitions.CreateBase_DeviceChainData();
	durabilityExtraMul = durabilityExtraMul or 1.0;
	sturdinessExtraMul = sturdinessExtraMul or 1.0;
	
	chainData.ChainsSlot = chainSlot;
	
	chainData.DurabilityMax = Kinkocalypse.Configs.SpawnDeviceDurablitiyMult *
		ZombRand(Kinkocalypse.Configs.SpawnDeviceDurablitiyMin, Kinkocalypse.Configs.SpawnDeviceDurablitiyMax);
	chainData.DurabilityMax = chainData.DurabilityMax * durabilityExtraMul;
	chainData.Durability = chainData.DurabilityMax;
	
	chainData.Sturdiness = Kinkocalypse.Configs.SpawnDeviceSturdinessMult *
		ZombRand(Kinkocalypse.Configs.SpawnDeviceSturdinessMin, Kinkocalypse.Configs.SpawnDeviceSturdinessMax);
	chainData.Sturdiness = chainData.Sturdiness * sturdinessExtraMul;
	
	chainData.ChainLock = Kinkocalypse.ClassDefinitions.CreateBase_LockData();
	chainData.ChainLock.KeyId = Kinkocalypse.LocksController.GenerateChainsKeyId();
	chainData.ChainLock.IsOpen = false;

	chainData.ChainLock.DurabilityMax = Kinkocalypse.Configs.SpawnLockDurablitiyMult *
		ZombRand(Kinkocalypse.Configs.SpawnLockDurablitiyMin, Kinkocalypse.Configs.SpawnLockDurablitiyMax);
	chainData.ChainLock.Durability = chainData.ChainLock.DurabilityMax;
	chainData.ChainLock.Sturdiness = Kinkocalypse.Configs.SpawnLockSturdinessMult *
		ZombRand(Kinkocalypse.Configs.SpawnLockSturdinessMin, Kinkocalypse.Configs.SpawnLockSturdinessMax);
	chainData.ChainLock.LockLevel = Kinkocalypse.Configs.SpawnLockLevelMult *
		ZombRand(Kinkocalypse.Configs.SpawnLockLevelMin, Kinkocalypse.Configs.SpawnLockLevelMax);

	chainData.ChainLock.IsBroken = false;
	chainData.ChainLock.IsSelfLock = false;
	chainData.ChainLock.IsWelded = false;
	if chainSlot == "WorldChain" and bindedPosition then
		chainData.WorldPosition = Kinkocalypse.DeepCopy(bindedPosition);
		chainData.Length = chainLength or 3.0;
	end
	return chainData;
end

-----------------------------------------------
-- 			Handle items creation			 --
-----------------------------------------------

-- Steel collar
function Kinkocalypse.OnCreateSteelCollar(item)
	local deviceData = Kinkocalypse.CreateAbstractItemData(item, 1.0, 1.0, 1);
	
	deviceData.Restrictions = {"BlockNeck" };
	deviceData.AllowChains = true;
	deviceData.Effects.Comfort = -0.1;
	deviceData.Effects.Pain = 0.01;
	
	deviceData.ChainsSlots = { "WorldChain" };
	Kinkocalypse.InitializeRestrictionDevice(item, deviceData);
end

function Kinkocalypse.OnCreateSteelCollarBell(item)
	local deviceData = Kinkocalypse.CreateAbstractItemData(item, 1.0, 1.0, 1);
	
	deviceData.Restrictions = {"BlockNeck" };
	deviceData.AllowChains = true;
	deviceData.Effects.Comfort = -0.1;
	deviceData.Effects.Pain = 0.01;
	deviceData.Effects.MoveNoise = 5;
	
	deviceData.ChainsSlots = { "WorldChain" };
	Kinkocalypse.InitializeRestrictionDevice(item, deviceData);
end

function Kinkocalypse.OnCreateSteelWristsCuffs(item)
	local deviceData = Kinkocalypse.CreateAbstractItemData(item, 1.0, 1.0, 1);
	
	deviceData.AllowChains = true;
	deviceData.Effects.ActionSpeed = 0.1;
	deviceData.Effects.CombatSpeed = -0.1;
	deviceData.Effects.Comfort = -0.1;
	deviceData.Effects.Pain = 0.01;
	deviceData.ChainsSlots = { "WristChainFront", "WristChainBack" };
	
	Kinkocalypse.InitializeRestrictionDevice(item, deviceData);
end

function Kinkocalypse.OnCreateSteelWristsCuffsElbow(item)
	local deviceData = Kinkocalypse.CreateAbstractItemData(item, 1.0, 1.0, 1);
	
	deviceData.AllowChains = true;
	deviceData.Effects.ActionSpeed = 0.15;
	deviceData.Effects.CombatSpeed = -0.1;
	deviceData.Effects.Comfort = -0.1;
	deviceData.Effects.Pain = 0.01;
	deviceData.ChainsSlots = { "WristChainFront", "WristChainBack" };
	
	Kinkocalypse.InitializeRestrictionDevice(item, deviceData);
end

function Kinkocalypse.OnCreateSteelAnklesCuffs(item)
	local deviceData = Kinkocalypse.CreateAbstractItemData(item, 1.0, 1.0, 1);
	
	deviceData.AllowChains = true;
	deviceData.Effects.MoveSpeed = -0.005;
	deviceData.Effects.Comfort = -0.1;
	deviceData.Effects.Pain = 0.01;
	deviceData.ChainsSlots = { "AnkleChain", "AnkleChainTight" };
	
	Kinkocalypse.InitializeRestrictionDevice(item, deviceData);
end

function Kinkocalypse.OnCreateSteelCorset(item)
	local deviceData = Kinkocalypse.CreateAbstractItemData(item, 1.0, 1.0, 1);
	
	deviceData.Restrictions = { "BlockBreath" };
	deviceData.Effects.ActionSpeed = 0.15;
	deviceData.Effects.MoveSpeed = -0.01;
	deviceData.Effects.CombatSpeed = -0.1;
	deviceData.Effects.Stamina = -0.000003;
	deviceData.Effects.Comfort = -0.01;
	deviceData.Effects.Pain = 0.05;
	
	Kinkocalypse.InitializeRestrictionDevice(item, deviceData);
end

function Kinkocalypse.OnCreateSteelBlindfold(item)
	local deviceData = Kinkocalypse.CreateAbstractItemData(item, 1.0, 1.0, 1);
	
	deviceData.DeviceType = Kinkocalypse.ClassDefinitions.DeviceType_Blindfold;
	deviceData.Restrictions = { "BlockVision" };
	deviceData.Effects.Comfort = -0.1;
	
	Kinkocalypse.InitializeRestrictionDevice(item, deviceData);
end

function Kinkocalypse.OnCreateSteelGag(item)
	local deviceData = Kinkocalypse.CreateAbstractItemData(item, 1.0, 1.0, 1);
	
	deviceData.DeviceType = Kinkocalypse.ClassDefinitions.DeviceType_Gag;
	deviceData.Restrictions = { "BlockTalk", "BlockEating" };
	deviceData.Effects.Comfort = -0.1;
	deviceData.Effects.Pain = 0.005;

	deviceData.GagData = Kinkocalypse.ClassDefinitions.CreateBase_DeviceGagData();
	deviceData.GagData.HasPlug = false;
	deviceData.GagData.IsPlugRemovable = false;
	deviceData.GagData.PlugLock = nil;
	deviceData.GagData.IsPlugged = true;
	deviceData.GagData.AllowDrink = false;
	deviceData.GagData.AllowEat = false;

	Kinkocalypse.InitializeRestrictionDevice(item, deviceData);
end

function Kinkocalypse.OnCreateRingGag(item)
	local deviceData = Kinkocalypse.CreateAbstractItemData(item, 1.0, 1.0, 1);
	
	deviceData.DeviceType = Kinkocalypse.ClassDefinitions.DeviceType_Gag;
	deviceData.Restrictions = { "BlockTalk" };
	deviceData.Effects.Comfort = -0.1;
	deviceData.Effects.Pain = 0.005;

	deviceData.GagData = Kinkocalypse.ClassDefinitions.CreateBase_DeviceGagData();
	deviceData.GagData.HasPlug = false;
	deviceData.GagData.IsPlugRemovable = false;
	deviceData.GagData.PlugLock = nil;
	deviceData.GagData.IsPlugged = true;
	deviceData.GagData.AllowDrink = true;
	deviceData.GagData.AllowEat = true;

	Kinkocalypse.InitializeRestrictionDevice(item, deviceData);
end

function Kinkocalypse.OnCreateBallGag(item)
	local deviceData = Kinkocalypse.CreateAbstractItemData(item, 1.0, 1.0, 1);
	
	deviceData.DeviceType = Kinkocalypse.ClassDefinitions.DeviceType_Gag;
	deviceData.Restrictions = { "BlockTalk", "BlockEating" };
	deviceData.Effects.Comfort = -0.1;
	deviceData.Effects.Pain = 0.005;

	deviceData.GagData = Kinkocalypse.ClassDefinitions.CreateBase_DeviceGagData();
	deviceData.GagData.HasPlug = false;
	deviceData.GagData.IsPlugRemovable = false;
	deviceData.GagData.PlugLock = nil;
	deviceData.GagData.IsPlugged = true;
	deviceData.GagData.AllowDrink = true;
	deviceData.GagData.AllowEat = false;

	Kinkocalypse.InitializeRestrictionDevice(item, deviceData);
end

function Kinkocalypse.OnCreateSteelGagWithPlug(item)
	local deviceData = Kinkocalypse.CreateAbstractItemData(item, 1.0, 1.0, 1);
	
	deviceData.DeviceType = Kinkocalypse.ClassDefinitions.DeviceType_Gag;
	deviceData.Restrictions = { "BlockTalk" };
	deviceData.Effects.Comfort = -0.1;
	deviceData.Effects.Pain = 0.005;

	deviceData.GagData = Kinkocalypse.ClassDefinitions.CreateBase_DeviceGagData();
	deviceData.GagData.HasPlug = true;
	
	-- use only for pluggble gags
	deviceData.GagData.DurabilityMax = Kinkocalypse.Configs.SpawnDeviceDurablitiyMult *
		ZombRand(Kinkocalypse.Configs.SpawnDeviceDurablitiyMin, Kinkocalypse.Configs.SpawnDeviceDurablitiyMax);
	deviceData.GagData.Durability = deviceData.GagData.DurabilityMax;
	deviceData.GagData.Sturdiness = Kinkocalypse.Configs.SpawnDeviceSturdinessMult *
		ZombRand(Kinkocalypse.Configs.SpawnDeviceSturdinessMin, Kinkocalypse.Configs.SpawnDeviceSturdinessMax);
	
	deviceData.GagData.IsPlugRemovable = true;
	deviceData.GagData.AllowWeld = true;
	deviceData.GagData.PlugLock = nil;
	if Kinkocalypse.GetChance(Kinkocalypse.Configs.SpawnDeviceExtraLockChance) then
		deviceData.GagData.PlugLock = Kinkocalypse.CreateRandomLock();
	end
	deviceData.GagData.IsPlugged = true;
	deviceData.GagData.AllowDrink = false;
	deviceData.GagData.AllowEat = false;

	Kinkocalypse.InitializeRestrictionDevice(item, deviceData);
end

function Kinkocalypse.OnCreateSteelChastityBelt(item)
	local deviceData = Kinkocalypse.CreateAbstractItemData(item, 1.0, 1.0, 1);
	
	deviceData.Restrictions = { "BlockGenitails" };
	deviceData.RequiredGender = Kinkocalypse.Constants.Gender_Neutral;
	deviceData.Effects.ActionSpeed = 0.05;
	deviceData.Effects.MoveSpeed = -0.0025;
	deviceData.Effects.Comfort = -0.1;
	deviceData.Effects.Pain = 0.02;
	
	Kinkocalypse.InitializeRestrictionDevice(item, deviceData);
end

function Kinkocalypse.OnCreateSteelChastityBeltWithChains(item)
	local deviceData = Kinkocalypse.CreateAbstractItemData(item, 1.0, 1.0, 1);
	
	deviceData.Restrictions = { "BlockGenitails" };
	deviceData.ChainsSlots = { "ThighsChain" };
	deviceData.RequiredGender = Kinkocalypse.Constants.Gender_Neutral;
	deviceData.Effects.ActionSpeed = 0.05;
	deviceData.Effects.MoveSpeed = -0.005;
	deviceData.Effects.Comfort = -0.1;
	deviceData.Effects.Pain = 0.02;
	deviceData.AllowChains = true;
	
	Kinkocalypse.InitializeRestrictionDevice(item, deviceData);
end

function Kinkocalypse.OnCreateSteelChastityBra(item)
	local deviceData = Kinkocalypse.CreateAbstractItemData(item, 1.0, 1.0, 1);
	
	deviceData.Restrictions = { "BlockNipples" };
	deviceData.RequiredGender = Kinkocalypse.Constants.Gender_Neutral;
	deviceData.Effects.ActionSpeed = 0.1;
	deviceData.Effects.CombatSpeed = -0.1;
	deviceData.Effects.Stamina = -0.000001;
	deviceData.Effects.Comfort = -0.1;
	deviceData.Effects.Pain = 0.01;
	
	Kinkocalypse.InitializeRestrictionDevice(item, deviceData);
end

function Kinkocalypse.OnCreateSteelSlaveAnklets(item)
	local deviceData = Kinkocalypse.CreateAbstractItemData(item, 1.0, 1.0, 1);
	
	deviceData.Restrictions = { "BlockRunning", "BlockShoes" };
	deviceData.Effects.MoveSpeed = -0.1;
	deviceData.Effects.Stamina = -0.00002;
	deviceData.Effects.Comfort = -0.1;
	deviceData.Effects.Pain = 0.1;
	deviceData.Effects.TripChance = 25;
	
	Kinkocalypse.InitializeRestrictionDevice(item, deviceData);
end


function Kinkocalypse.OnCreateReinforcedLatexBodysuit(item)
	local deviceData = Kinkocalypse.CreateAbstractItemData(item, 1.0, 1.0, 1);
	
	deviceData.Restrictions = { "BlockNipples" };
	deviceData.AllowWeld = false;
	deviceData.Effects.ActionSpeed = 0.05;
	deviceData.Effects.CombatSpeed = -0.1;
	deviceData.Effects.Comfort = -0.1;
	
	Kinkocalypse.InitializeRestrictionDevice(item, deviceData);
end

function Kinkocalypse.OnCreateReinforcedLatexCorset(item)
	local deviceData = Kinkocalypse.CreateAbstractItemData(item, 1.0, 1.0, 1);
	
	deviceData.Restrictions = { "BlockBreath" };
	deviceData.AllowWeld = false;
	deviceData.Effects.ActionSpeed = 0.15;
	deviceData.Effects.MoveSpeed = -0.01;
	deviceData.Effects.CombatSpeed = -0.1;
	deviceData.Effects.Stamina = -0.000003;
	deviceData.Effects.Comfort = -0.01;
	deviceData.Effects.Pain = 0.05;
	
	Kinkocalypse.InitializeRestrictionDevice(item, deviceData);
end

function Kinkocalypse.OnCreateReinforcedLatexGloves(item)
	local deviceData = Kinkocalypse.CreateAbstractItemData(item, 1.0, 1.0, 1);
	
	deviceData.AllowWeld = false;
	deviceData.Effects.ActionSpeed = 0.15;
	deviceData.Effects.CombatSpeed = -0.1;
	deviceData.Effects.Comfort = -0.1;
	
	Kinkocalypse.InitializeRestrictionDevice(item, deviceData);
end

function Kinkocalypse.OnCreateReinforcedLatexGlovesPony(item)
	local deviceData = Kinkocalypse.CreateAbstractItemData(item, 1.0, 1.0, 1);
	
	deviceData.Restrictions = { "BlockHands" };
	deviceData.AllowWeld = false;
	deviceData.Effects.ActionSpeed = 0.25;
	deviceData.Effects.CombatSpeed = -0.5;
	deviceData.Effects.Comfort = -0.1;
	
	Kinkocalypse.InitializeRestrictionDevice(item, deviceData);
end

function Kinkocalypse.OnCreateSteelBallHandcuffs(item)
	local deviceData = Kinkocalypse.CreateAbstractItemData(item, 1.0, 1.0, 1);
	
	deviceData.Restrictions = { "BlockHands" };
	deviceData.AllowWeld = true;
	deviceData.Effects.ActionSpeed = 0.25;
	deviceData.Effects.CombatSpeed = -0.5;
	deviceData.Effects.Comfort = -0.1;
	
	Kinkocalypse.InitializeRestrictionDevice(item, deviceData);
end

function Kinkocalypse.OnCreateReinforcedLatexBoots(item)
	local deviceData = Kinkocalypse.CreateAbstractItemData(item, 1.0, 1.0, 1);
	
	deviceData.Restrictions = { "BlockRunning" };
	deviceData.AllowWeld = false;
	deviceData.Effects.MoveSpeed = -0.05;
	deviceData.Effects.Stamina = -0.000005;
	
	Kinkocalypse.InitializeRestrictionDevice(item, deviceData);
end

function Kinkocalypse.OnCreateReinforcedLatexBootsPony(item)
	local deviceData = Kinkocalypse.CreateAbstractItemData(item, 1.0, 1.0, 1);
	
	deviceData.Restrictions = { "BlockRunning" };
	deviceData.AllowWeld = false;
	deviceData.Effects.MoveSpeed = -0.05;
	deviceData.Effects.Stamina = -0.000005;
	deviceData.Effects.MoveNoise = 2;
	
	Kinkocalypse.InitializeRestrictionDevice(item, deviceData);
end

function Kinkocalypse.OnCreateReinforcedLatexHood(item)
	local deviceData = Kinkocalypse.CreateAbstractItemData(item, 1.0, 1.0, 1);
	deviceData.AllowWeld = false;
	deviceData.Effects.Comfort = -0.1;
	Kinkocalypse.InitializeRestrictionDevice(item, deviceData);
end

function Kinkocalypse.OnCreateReinforcedLatexHoodBlinded(item)
	local deviceData = Kinkocalypse.CreateAbstractItemData(item, 1.0, 1.0, 1);
	
	deviceData.AllowWeld = false;
	deviceData.Restrictions = { "BlockVision" };
	deviceData.Effects.Comfort = -0.1;
	
	Kinkocalypse.InitializeRestrictionDevice(item, deviceData);
end


function Kinkocalypse.OnCreateSteel_Plug_Anal(item)
	local deviceData = Kinkocalypse.CreateAbstractItemData(item, 1.0, 1.0);
	
	deviceData.DeviceType = Kinkocalypse.ClassDefinitions.DeviceType_Plug;
	deviceData.Restrictions = { "BlockAnus" };
	deviceData.AllowWeld = false;
	if Kinkocalypse.GetChance(Kinkocalypse.Configs.SpawnDeviceExtraLockChance) then
		deviceData.Locks = { Kinkocalypse.CreateRandomLock() };
		deviceData.LocksCount = 1;
	end
	
	deviceData.VibrationData = Kinkocalypse.ClassDefinitions.CreateBase_DeviceVibrationData();
	deviceData.VibrationData.ArousalMod = 0.001;
	deviceData.VibrationData.ArousalModOnVibration = 0.01;
	deviceData.VibrationData.ArousalModOnWalk = 0.003;
	
	Kinkocalypse.InitializeRestrictionDevice(item, deviceData);
end

function Kinkocalypse.OnCreateSteel_Plug_Vaginal(item)
	local deviceData = Kinkocalypse.CreateAbstractItemData(item, 1.0, 1.0);
	
	deviceData.DeviceType = Kinkocalypse.ClassDefinitions.DeviceType_Plug;
	deviceData.Restrictions = { "BlockGenitailsPlug" };
	deviceData.AllowWeld = false;
	deviceData.CheckGenitailsBlock = true;
	deviceData.RequiredGender = Kinkocalypse.Constants.Gender_Female;
	if Kinkocalypse.GetChance(Kinkocalypse.Configs.SpawnDeviceExtraLockChance) then 
		deviceData.Locks = { Kinkocalypse.CreateRandomLock() };
		deviceData.LocksCount = 1;
	end
	
	deviceData.VibrationData = Kinkocalypse.ClassDefinitions.CreateBase_DeviceVibrationData();
	deviceData.VibrationData.ArousalMod = 0.003;
	deviceData.VibrationData.ArousalModOnVibration = 0.025;
	deviceData.VibrationData.ArousalModOnWalk = 0.01;
	
	Kinkocalypse.InitializeRestrictionDevice(item, deviceData);
end

function Kinkocalypse.OnCreateSteel_Piercing_Nipples(item)
	local deviceData = Kinkocalypse.CreateAbstractItemData(item, 1.0, 1.0);
	
	deviceData.DeviceType = Kinkocalypse.ClassDefinitions.DeviceType_Piercing;
	deviceData.Restrictions = { "PiercedNipples" };
	deviceData.CheckNipplesBlock = true;
	
	if Kinkocalypse.GetChance(250) then
		deviceData.VibrationData = Kinkocalypse.ClassDefinitions.CreateBase_DeviceVibrationData();
		deviceData.VibrationData.ArousalMod = 0.001;
		deviceData.VibrationData.ArousalModOnVibration = 0.015;
		deviceData.VibrationData.ArousalModOnWalk = 0.001;
	end
	
	Kinkocalypse.InitializeRestrictionDevice(item, deviceData);
end

function Kinkocalypse.OnCreateSteel_Piercing_Genetails(item)
	local deviceData = Kinkocalypse.CreateAbstractItemData(item, 1.0, 1.0);
	
	deviceData.DeviceType = Kinkocalypse.ClassDefinitions.DeviceType_Piercing;
	deviceData.Restrictions = { "PiercedGenitails" };
	deviceData.CheckGenitailsBlock = true;
	
	if Kinkocalypse.GetChance(250) then
		deviceData.VibrationData = Kinkocalypse.ClassDefinitions.CreateBase_DeviceVibrationData();
		deviceData.VibrationData.ArousalMod = 0.002;
		deviceData.VibrationData.ArousalModOnVibration = 0.025;
		deviceData.VibrationData.ArousalModOnWalk = 0.003;
	end

	Kinkocalypse.InitializeRestrictionDevice(item, deviceData);
end

function Kinkocalypse.OnCreateSteel_Piercing_NipplesBell(item)
	local deviceData = Kinkocalypse.CreateAbstractItemData(item, 1.0, 1.0);
	
	deviceData.DeviceType = Kinkocalypse.ClassDefinitions.DeviceType_Piercing;
	deviceData.Restrictions = { "PiercedNipples" };
	deviceData.CheckNipplesBlock = true;
	deviceData.Effects.MoveNoise = 3;
	
	if Kinkocalypse.GetChance(250) then
		deviceData.VibrationData = Kinkocalypse.ClassDefinitions.CreateBase_DeviceVibrationData();
		deviceData.VibrationData.ArousalMod = 0.001;
		deviceData.VibrationData.ArousalModOnVibration = 0.015;
		deviceData.VibrationData.ArousalModOnWalk = 0.001;
	end
	
	Kinkocalypse.InitializeRestrictionDevice(item, deviceData);
end

function Kinkocalypse.OnCreateSteel_Piercing_GenetailsBell(item)
	local deviceData = Kinkocalypse.CreateAbstractItemData(item, 1.0, 1.0);
	
	deviceData.DeviceType = Kinkocalypse.ClassDefinitions.DeviceType_Piercing;
	deviceData.Restrictions = { "PiercedGenitails" };
	deviceData.CheckGenitailsBlock = true;
	deviceData.Effects.MoveNoise = 3;
	
	if Kinkocalypse.GetChance(250) then
		deviceData.VibrationData = Kinkocalypse.ClassDefinitions.CreateBase_DeviceVibrationData();
		deviceData.VibrationData.ArousalMod = 0.002;
		deviceData.VibrationData.ArousalModOnVibration = 0.025;
		deviceData.VibrationData.ArousalModOnWalk = 0.003;
	end

	Kinkocalypse.InitializeRestrictionDevice(item, deviceData);
end

return DevicesProvider;
