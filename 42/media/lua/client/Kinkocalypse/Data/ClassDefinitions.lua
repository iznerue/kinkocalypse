require("Kinkocalypse/Data/Constants");

Kinkocalypse = Kinkocalypse or {};
Kinkocalypse.ClassDefinitions = Kinkocalypse.ClassDefinitions or {};

local ClassDefinitions = Kinkocalypse.ClassDefinitions;

ClassDefinitions.LockClassType = ClassDefinitions.LockClassType or "LockClass";
ClassDefinitions.KeyClassType = ClassDefinitions.KeyClassType or "KeyClass";
ClassDefinitions.DeviceClassType = ClassDefinitions.DeviceClassType or "DeviceClass";
ClassDefinitions.DeviceEffectClassType = ClassDefinitions.DeviceEffectClassType or "DeviceEffectClass";
ClassDefinitions.BondageClassType = ClassDefinitions.BondageClassType or "BondageClass";
ClassDefinitions.GagDataClassType = ClassDefinitions.GagDataClassType or "GagDataClass";
ClassDefinitions.ChainDataClassType = ClassDefinitions.ChainDataClassType or "ChainDataClass";
ClassDefinitions.VibratorDataClassType = ClassDefinitions.VibratorDataClassType or "VibratorDataClass";

ClassDefinitions.DeviceType_General = ClassDefinitions.DeviceType_General or "General";
ClassDefinitions.DeviceType_Gag = ClassDefinitions.DeviceType_Gag or "Gag";
ClassDefinitions.DeviceType_Blindfold = ClassDefinitions.DeviceType_Blindfold or "Blindfold";
ClassDefinitions.DeviceType_Plug = ClassDefinitions.DeviceType_Plug or "Plug";
ClassDefinitions.DeviceType_Piercing = ClassDefinitions.DeviceType_Piercing or "Piercing";

-- Lock data
function ClassDefinitions.CreateBase_LockData()
    return {
		ObjType = ClassDefinitions.LockClassType;
		KeyId = Kinkocalypse.Constants.NoKey;
		LockLevel = 0;
		Durability = 100;
		DurabilityMax = 100;
		Sturdiness = 0.0;
		IsOpen = true;
		IsBroken = false;
		IsJammed = false;
		IsWelded = false;
		IsSelfLock = true;										-- lock when item equipped
	};
end

-- Key data
function ClassDefinitions.CreateBase_KeyData()
    return {
		ObjType = ClassDefinitions.KeyClassType;
		KeyId = Kinkocalypse.Constants.NoKey;
		IsBroken = false;
	};
end

-- Effect data
function ClassDefinitions.CreateBase_DeviceEffectData()
    return {
		ObjType = ClassDefinitions.DeviceEffectClassType;
		ActionSpeed = 0.0;
		MoveSpeed = 0.0;
		CombatSpeed = 0.0;
		Stamina = 0.0;
		Comfort = 0.0;
		Arousal = 0.0;
		Pain = 0.0;
		DropWeaponChance = 0.0;
		TripChance = 0;
		MoveNoise = 0.0;
		StaticNoise = 0.0;
		WeightMod = 0.0;
	};
end

function ClassDefinitions.CreateBase_DeviceGagData()
    return {
		ObjType = ClassDefinitions.GagDataClassType;
		Durability = 100;
		DurabilityMax = 100;
		Sturdiness = 0.0;
		HasPlug = false;
		IsPlugRemovable = false;
		PlugLock = nil;
		IsPlugged = true;
		IsWelded = false;
		IsBroken = false;
		AllowDrink = true;
		AllowEat = false;
		AllowWeld = true;
	};
end

function ClassDefinitions.CreateBase_DeviceChainData()
    return {
		ObjType = ClassDefinitions.ChainDataClassType;
		ChainsSlot = "";
		ChainLock = nil;
		Durability = 100;
		DurabilityMax = 100;
		Sturdiness = 0.0;
		IsBroken = false;
		IsWelded = false;
		WorldPosition = nil;
		Length = 3.0;
	};
end

function ClassDefinitions.CreateBase_DeviceVibrationData()
    return {
		ObjType = ClassDefinitions.VibratorDataClassType;
		IsVibrating = false;
		CurrentVibratuionPower = 0.0;
		ArousalMod = 0.0;
		ArousalModOnVibration = 0.0;
		ArousalModOnWalk = 0.0;
	};
end

-- Device data
function ClassDefinitions.CreateBase_DeviceData()
    return {
		ObjType = ClassDefinitions.DeviceClassType;
		DeviceType = ClassDefinitions.DeviceType_General;
		Locks = {};
		LocksCount = 0;
		BlockedLocksCount = 0;
		Restrictions = {};												-- List of applied restrictions to character		
		Effects = ClassDefinitions.CreateBase_DeviceEffectData();		-- Effects of device
		BodyParts = {};													-- Binded bodyparts, to apply pain/discomfort
		Durability = 100;
		DurabilityMax = 100;
		Sturdiness = 0.0;
		IsWelded = false;
		IsBroken = false;
		IsEquiped = false;
		IsChained = false;
		AllowDirt = false;
		AllowDamage = false;
		AllowChains = false;
		AllowWeld = true;
		CheckNipplesBlock = false;
		CheckGenitailsBlock = false;
		CheckTongueBlock = false;
		RequiredGender = Kinkocalypse.Constants.Gender_Neutral;
		WearTimeStart = 0.0;
		WearTime = 0.0;
		GagData = nil;
		ChainsSlots = {};
		ChainsData = nil;
		VibrationData = nil;
	};
end

-- Players bondage data
function ClassDefinitions.CreateBase_BondageData()
    return {
		ObjType = ClassDefinitions.BondageClassType;
		Restrictions = {};
		EquippedItems = {};
		EquippedItemsCount = 0;
		Effects = ClassDefinitions.CreateBase_DeviceEffectData();
		
		IsBlinded = false;
		IsDeafed = false;
		IsFemale = false;
		IsNoseWasPierced = false;
		IsNipplesWasPierced = false;
		IsGenitailsWasPierced = false;
		IsTongueWasPierced = false;
		IsNipplesBlocked = false;
		IsGenitailsBlocked = false;
		IsTongueBlocked = false;
		
		GagData = nil;
		WorldChainsData = nil;
		HandsChainsItem = nil;
		VibrationData = ClassDefinitions.CreateBase_DeviceVibrationData();
		VibrationWasStarted = false;
		CurrentArousal = 0.0;
		CurrentComfort = 0.0;
		CurrentMoveSpeedMult = 1.0;
		CurrentActionSpeedMult = 1.0;
		BaseWeight = 8;
		WorldPos = nil;
		NextArousalUpdateMinute = 0;
	};
end

-- Return module
return ClassDefinitions;
