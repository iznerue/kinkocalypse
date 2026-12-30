require("Kinkocalypse/Data/Constants");
require("Kinkocalypse/Data/ClassDefinitions");
require("Kinkocalypse/Data/Restrictions");
require("Kinkocalypse/ModConfigs");
require("Kinkocalypse/Utils");

Kinkocalypse = Kinkocalypse or {};
Kinkocalypse.LocksController = Kinkocalypse.LocksController or {};

local LocksController = Kinkocalypse.LocksController;

function LocksController.GenerateKeyId() return ZombRand(1, Kinkocalypse.Constants.MaxKeyId); end
function LocksController.GenerateChainsKeyId() return ZombRand(Kinkocalypse.Constants.MaxKeyId + 1, Kinkocalypse.Constants.MaxChainKeyId); end

function LocksController.IsUnbreakable(lock)
	return lock and type(lock.Sturdiness) == "number" and lock.Sturdiness >= Kinkocalypse.Constants.Unbreakable;
end

function LocksController.GetKeyData(item)
	if item == nil then return nil; end	
	local keyData = item:getModData().KinkKeyData;
	if not Kinkocalypse.IsObjClassValid(keyData, Kinkocalypse.ClassDefinitions.KeyClassType) then
		return nil;
	end	
	return keyData;
end

function LocksController.HasMasrterKey(player)
	if not Kinkocalypse.Configs.EnableModDebug then return false; end
	return Kinkocalypse.PlayerHasItem(player, "Kinkocalypse.RestrictionsMasterKey");
end

function LocksController.GetKeyFromLock(player, lock, ignoreMaster)
	if not Kinkocalypse.IsObjClassValid(lock, Kinkocalypse.ClassDefinitions.LockClassType) then
		print("KinkDbg: GetKeyFromLock - Invalid lock type or object is null!"); 
		return nil, nil;
	end	
	
	player = player or getPlayer();	
	local inventory = player:getInventory();
	local keys = inventory:FindAll("Kinkocalypse.RestrictionsKey");
	if not keys or keys:isEmpty() or keys:size() <= 0 then
		return nil, nil;
	end
	
	for i = 0, keys:size() - 1 do
		local keyItm = keys:get(i);
		if keyItm then
			local keyData = LocksController.GetKeyData(keyItm);
			if keyData then
				local isKeyMatch = lock.KeyId ~= Kinkocalypse.Constants.NoKey and lock.KeyId == keyData.KeyId;
				if not keyData.IsBroken and isKeyMatch then
					return keyItm, keyData;
				end
			end
		end
	end	
	return nil, nil;
end

function LocksController.HasKeyFromLock(player, lock)
	if not Kinkocalypse.IsObjClassValid(lock, Kinkocalypse.ClassDefinitions.LockClassType) then
		print("KinkDbg: HasKeyFromLock - Invalid lock type or object is null!");
		return false;
	end	
	
	local keyItm, keyData = LocksController.GetKeyFromLock(player, lock);
	if keyItm and keyData then return true;	end
	if LocksController.HasMasrterKey(player) then return true; end
	return false;
end


function LocksController.RemoveLockPickingItem(player)
	return Kinkocalypse.RemoveItem(player, "Base.Paperclip");
end


function LocksController.CanUnlock(player, lock)
	if not Kinkocalypse.IsObjClassValid(lock, Kinkocalypse.ClassDefinitions.LockClassType) then
		print("KinkDbg: CanUnlock - Invalid lock type or object is null!");
		return true;
	end
	
	player = player or getPlayer();
	if lock.IsBroken or lock.IsJammed or lock.IsWelded or lock.IsOpen then return false; end
	if LocksController.HasKeyFromLock(player, lock) then return true; end
	return false;
end

function LocksController.CanLock(player, lock)
	if not Kinkocalypse.IsObjClassValid(lock, Kinkocalypse.ClassDefinitions.LockClassType) then
		print("KinkDbg: CanLock - Invalid lock type or object is null!");
		return false;
	end	
	player = player or getPlayer();
	
	if lock.IsJammed or not lock.IsOpen then return false; end
	if lock.IsSelfLock then return true;
	elseif not LocksController.HasKeyFromLock(player, lock) then return false; end
	return true;
end

function LocksController.CanUnlockAll(player, locks)
	if not locks then return true; end
	
	player = player or getPlayer();
	for i, lock in pairs(locks) do
		if not LocksController.CanUnlock(player, lock) then return false; end
	end
	return true;
end

function LocksController.CanLockAll(player, locks)
	if not locks then return true; end
	
	player = player or getPlayer();
	for i, lock in pairs(locks) do
		if not LocksController.CanLock(player, lock) then return false; end
	end
	return true;
end

function LocksController.IsAnyLocked(locks)
	if not locks then return false; end

	for i, lock in pairs(locks) do
		if Kinkocalypse.IsObjClassValid(lock, Kinkocalypse.ClassDefinitions.LockClassType) and not lock.IsBroken and not lock.IsOpen then
			return true;
		end
	end
	return false;
end

function LocksController.IsAnyWelded(locks)
	if not locks then return false; end

	for i, lock in pairs(locks) do
		if Kinkocalypse.IsObjClassValid(lock, Kinkocalypse.ClassDefinitions.LockClassType) and lock.IsWelded then
			return true;
		end
	end
	return false;
end

function LocksController.IsAnyBroken(locks)
	if not locks then return false; end

	for i, lock in pairs(locks) do
		if Kinkocalypse.IsObjClassValid(lock, Kinkocalypse.ClassDefinitions.LockClassType) and lock.IsBroken then
			return true;
		end
	end
	return false;
end

function LocksController.IsAnyWeldedOrBroken(locks)
	if not locks then return false; end

	for i, lock in pairs(locks) do
		if Kinkocalypse.IsObjClassValid(lock, Kinkocalypse.ClassDefinitions.LockClassType) and (lock.IsBroken or lock.IsWelded) then
			return true;
		end
	end
	return false;
end

function LocksController.GetLockedCount(player, locks)
	if not locks then return 0; end
	local lockedCount = 0;

	for i, lock in pairs(locks) do
		if Kinkocalypse.IsObjClassValid(lock, Kinkocalypse.ClassDefinitions.LockClassType) and not lock.IsBroken and not lock.IsOpen then
			lockedCount = lockedCount + 1;
		end
	end
	return lockedCount;
end


local function ChangeLockOpenState(player, lock, state)
	if not lock then
		print("KinkDbg: ChangeLockOpenState - Invalid lock!")
		return false;
	end
	if state ~= true and state ~= false then
		print("KinkDbg: ChangeLockOpenState - Invalid lock state!")
		return false;
	end
	
	local changeState = true;
	local breackBonusChance = lock.DurabilityMax - lock.Durability;
	if Kinkocalypse.GetChance(Kinkocalypse.Configs.LockBreakChance + breackBonusChance) then
		local key, keyData = LocksController.GetKeyFromLock(player, lock, true);
		if key and keyData then
			Kinkocalypse.DoKeyBrokeComent(player);
			keyData.IsBroken = true;
			lock.Durability = lock.Durability - ZombRand(1, 10);
			if state == true and not LocksController.IsUnbreakable(lock)
			and Kinkocalypse.GetChance(200 + (breackBonusChance * 0.5)) then
				lock.IsJammed = true;
				lock.Durability = lock.Durability - ZombRandFloat(5.0, 15.0);
			end
			if state == true then changeState = false; end
		end
	end
	
	if changeState then
		lock.IsOpen = state;
		--print("KinkDbg: ChageLockState set to "..tostring(lock.IsOpen));
	end
	return changeState;
end

function LocksController.Lock(player, lock, onlySelfLock)
	if not Kinkocalypse.IsObjClassValid(lock, Kinkocalypse.ClassDefinitions.LockClassType) then
		print("KinkDbg: Lock - Invalid lock!")
		return false;
	end
	
	player = player or getPlayer();
	local locked = false;
	
	local canLock = LocksController.CanLock(player, lock);
	if onlySelfLock and lock.IsSelfLock ~= true then
		canLock = false; 
	end
	if canLock and ChangeLockOpenState(player, lock, false) then
		locked = true;
	end
	return locked;
end

function LocksController.LockAll(player, locks, onlySelfLock)
	if not locks then return 0, locks; end
	player = player or getPlayer();
	local lockedCount = 0;
	
	for i, lock in pairs(locks) do
		if Kinkocalypse.IsObjClassValid(lock, Kinkocalypse.ClassDefinitions.LockClassType) then
			local canLock = LocksController.CanLock(player, lock);
			if onlySelfLock and not lock.IsSelfLock then canLock = false; end
			if canLock and ChangeLockOpenState(player, lock, false) then
				lockedCount = lockedCount + 1;
			end
		end
	end
	
	return lockedCount, locks;
end

function LocksController.UnlockAll(player, locks, ignoreKeys)
	if not locks then return false, 0, 0, locks; end
	player = player or getPlayer();
	
	local locksToUnlock = LocksController.GetLockedCount(player, locks);
	local locksUnlocked = 0;
	ignoreKeys = ignoreKeys or LocksController.HasMasrterKey(player);
	
	for i, lock in pairs(locks) do
		if Kinkocalypse.IsObjClassValid(lock, Kinkocalypse.ClassDefinitions.LockClassType) then
			if ignoreKeys then 
				lock.IsOpen = true;
				locksUnlocked = locksUnlocked + 1;
			else
				local canUnlock = LocksController.CanUnlock(player, lock);
				if canUnlock and ChangeLockOpenState(player, lock, true) then
					locksUnlocked = locksUnlocked + 1;
				end
			end
		end
	end
	return locksUnlocked == locksToUnlock, locksUnlocked, locksToUnlock, locks;
end

function LocksController.Unlock(player, lock, ignoreKeys)
	if not Kinkocalypse.IsObjClassValid(lock, Kinkocalypse.ClassDefinitions.LockClassType) then
		print("KinkDbg: Lock - Invalid lock!")
		return false;
	end
	
	player = player or getPlayer();
	ignoreKeys = ignoreKeys or LocksController.HasMasrterKey(player);
	local unlocked = false;
	
	if ignoreKeys then
		lock.IsOpen = true;
		unlocked = true;
	else
		local canUnlock = LocksController.CanUnlock(player, lock);
		if canUnlock and ChangeLockOpenState(player, lock, true) then
			unlocked = true;
		end
	end
	return unlocked;
end

return LocksController;
