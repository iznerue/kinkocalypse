require("Kinkocalypse/Data/Constants");
require("Kinkocalypse/Data/ClassDefinitions");
require("Kinkocalypse/Data/Restrictions");
require("Kinkocalypse/ModConfigs");
require("Kinkocalypse/Utils");
require("Kinkocalypse/LocksController");

Kinkocalypse = Kinkocalypse or {};

function Kinkocalypse.InitializeRestrictionKey(item)
	if not item then return; end
	
	local keyData = Kinkocalypse.ClassDefinitions.CreateBase_KeyData();
	keyData.KeyId = Kinkocalypse.LocksController.GenerateKeyId();
	if Kinkocalypse.GetChance(Kinkocalypse.Configs.SpawnKeyBrokenChance) then
		keyData.IsBroken = true;
	end
	item:getModData().KinkKeyData = keyData;
end

function Kinkocalypse.CreateRandomLock()
	local lockData = Kinkocalypse.ClassDefinitions.CreateBase_LockData();
	lockData.KeyId = Kinkocalypse.LocksController.GenerateKeyId();
	lockData.IsOpen = true;

	lockData.DurabilityMax = Kinkocalypse.Configs.SpawnLockDurablitiyMult * 
		ZombRand(Kinkocalypse.Configs.SpawnLockDurablitiyMin, Kinkocalypse.Configs.SpawnLockDurablitiyMax);

	lockData.Sturdiness = Kinkocalypse.Configs.SpawnLockSturdinessMult * 
		ZombRand(Kinkocalypse.Configs.SpawnLockSturdinessMin, Kinkocalypse.Configs.SpawnLockSturdinessMax);

	lockData.LockLevel = Kinkocalypse.Configs.SpawnLockLevelMult * 
		ZombRand(Kinkocalypse.Configs.SpawnLockLevelMin, Kinkocalypse.Configs.SpawnLockLevelMax);

	lockData.IsBroken = Kinkocalypse.GetChance(Kinkocalypse.Configs.SpawnLockBrokenChance) or false;
	lockData.IsSelfLock = Kinkocalypse.GetChance(Kinkocalypse.Configs.SpawnLockSelfLockedChance) or false;
	lockData.IsWelded = lockData.IsSelfLock and Kinkocalypse.GetChance(Kinkocalypse.Configs.SpawnLockWeldedChance) or false;

	if Kinkocalypse.GetChance(Kinkocalypse.Configs.SpawnLockUnbreakebleChance) then
		lockData.Sturdiness = Kinkocalypse.Constants.Unbreakable;
		lockData.DurabilityMax = 999;
		lockData.IsBroken = false;
	end

	if Kinkocalypse.GetChance(Kinkocalypse.Configs.SpawnLockUnpickableChance) then
		lockData.KeyId = Kinkocalypse.Constants.NoKey;
		lockData.LockLevel = 999;
		lockData.IsSelfLock = true;
		lockData.IsBroken = false;
	end

	if Kinkocalypse.GetChance(Kinkocalypse.Configs.SpawnOneWayLockChance) then
		lockData.KeyId = Kinkocalypse.Constants.NoKey;
		lockData.IsSelfLock = true;
		lockData.IsBroken = false;
	end

	lockData.Durability = lockData.IsBroken and 0 or lockData.DurabilityMax;
	return lockData;
end

function Kinkocalypse.CreateRandomLocks(count)
	if not count or count < 0 then count = 1; end
	local locks = {};
	for i = 1, count do
		local lock = Kinkocalypse.CreateRandomLock()
		table.insert(locks, lock)
	end	
	return locks;
end

return Kinkocalypse;