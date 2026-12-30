require("Kinkocalypse/Data/Constants");
require("Kinkocalypse/Data/ClassDefinitions");
require("Kinkocalypse/Data/Restrictions");
require("Kinkocalypse/ModConfigs");
require("Kinkocalypse/Utils");
require("Kinkocalypse/LocksController");

Kinkocalypse = Kinkocalypse or {};
Kinkocalypse.ItemsController = Kinkocalypse.ItemsController or {};

local ItemsController = Kinkocalypse.ItemsController;
local VibrationCheckIntervalMinutes = 10;
local VibrationToggleChance = 100; -- GetChance uses a 1,000-point scale: 100 = 10%.

local GenderNeutralChastityItems = {
	["Kinkocalypse.ChastityBelt_Female_Steel"] = true;
	["Kinkocalypse.ChastityBelt_ThighsChains_Female_Steel"] = true;
	["Kinkocalypse.ChastityBra_Steel"] = true;
};

-- A destroyed lock is no longer a component of its restraint. Older saves can
-- contain IsBroken=true/IsOpen=false locks created before that invariant was
-- enforced, so normalize them whenever their device data is accessed.
local function RemoveDestroyedLocks(deviceData)
	if not deviceData then return; end
	local function RestoreUnbreakableLock(lock)
		lock.IsBroken = false;
		lock.IsJammed = false;
		if type(lock.Durability) ~= "number" or lock.Durability <= 0 then
			lock.Durability = math.max(1, tonumber(lock.DurabilityMax) or 1);
		end
	end

	local locks = deviceData.Locks;
	if locks then
		for i = #locks, 1, -1 do
			local lock = locks[i];
			if Kinkocalypse.IsObjClassValid(lock, Kinkocalypse.ClassDefinitions.LockClassType) then
				if lock.IsJammed == nil then lock.IsJammed = false; end
			end
			if Kinkocalypse.IsObjClassValid(lock, Kinkocalypse.ClassDefinitions.LockClassType) and lock.IsBroken then
				if Kinkocalypse.LocksController.IsUnbreakable(lock) then
					RestoreUnbreakableLock(lock);
				else
					table.remove(locks, i);
				end
			end
		end
		deviceData.LocksCount = #locks;
		deviceData.BlockedLocksCount = Kinkocalypse.LocksController.GetLockedCount(nil, locks);
	end

	if deviceData.GagData and deviceData.GagData.PlugLock then
		local lock = deviceData.GagData.PlugLock;
		if lock.IsJammed == nil then lock.IsJammed = false; end
		if lock.IsBroken then
			if Kinkocalypse.LocksController.IsUnbreakable(lock) then RestoreUnbreakableLock(lock);
			else deviceData.GagData.PlugLock = nil; end
		end
	end
	if deviceData.ChainsData and deviceData.ChainsData.ChainLock then
		local lock = deviceData.ChainsData.ChainLock;
		if lock.IsJammed == nil then lock.IsJammed = false; end
		if lock.IsBroken then
			if Kinkocalypse.LocksController.IsUnbreakable(lock) then RestoreUnbreakableLock(lock);
			else deviceData.ChainsData.ChainLock = nil; end
		end
	end
end

function ItemsController.GetDeviceData(item)
	if not item then return nil; end
	
	local deviceData = item:getModData().KinkDeviceData;
	if not Kinkocalypse.IsObjClassValid(deviceData, Kinkocalypse.ClassDefinitions.DeviceClassType) then
		return nil;
	end

	-- Migrate chastity devices created before they were made wearable by either sex.
	if GenderNeutralChastityItems[item:getFullType()] then
		deviceData.RequiredGender = Kinkocalypse.Constants.Gender_Neutral;
	end
	RemoveDestroyedLocks(deviceData);

	return deviceData;
end

function ItemsController.UpdateDeviceData(item, deviceData)
	if not item then return; end
	local md = item:getModData();
	if not md then return; end
	
	if deviceData and Kinkocalypse.IsObjClassValid(deviceData, Kinkocalypse.ClassDefinitions.DeviceClassType) then
		md.KinkDeviceData = deviceData;
	else
		md.KinkDeviceData = nil;
	end
end


function ItemsController.IsBondageItem(item)
	local deviceData = ItemsController.GetDeviceData(item);
	return deviceData ~= nil;
end

function ItemsController.IsItemWelded(item)
	local deviceData = ItemsController.GetDeviceData(item);
	if deviceData then return deviceData.IsWelded; end
	return false;
end

function ItemsController.IsItemBroken(item)
	local deviceData = ItemsController.GetDeviceData(item);
	if deviceData then return deviceData.IsBroken; end
	return false;
end

function ItemsController.IsFootLocation(location)
	local meta = Kinkocalypse.GetBodyLocationMeta(location);
	if meta then return meta.IsShoes; end
	return false;
end

function ItemsController.IsFaceLocation(location)
	local meta = Kinkocalypse.GetBodyLocationMeta(location);
	if meta then return meta.IsFace; end
	return false;
end

function ItemsController.IsLowerBodyLocation(location)
	local meta = Kinkocalypse.GetBodyLocationMeta(location);
	if meta then return meta.IsLowerBody; end
	return false;
end

function ItemsController.IsSkirtLocation(location)
	local meta = Kinkocalypse.GetBodyLocationMeta(location);
	if meta then return meta.IsSkirt; end
	return false;
end

function ItemsController.IsUpperBodyLocation(location)
	local meta = Kinkocalypse.GetBodyLocationMeta(location);
	if meta then return meta.IsUpperBody; end
	return false;
end

-- return locks count
function ItemsController.GetLocksCount(item, deviceData)
	if not item then return 0; end
	local locksCount = 0;
	deviceData = deviceData or ItemsController.GetDeviceData(item);
	if not (deviceData and deviceData.Locks) then return 0; end
	for _ in pairs(deviceData.Locks) do locksCount = locksCount + 1; end
	return locksCount;
end

function ItemsController.HasLocks(item)
	return ItemsController.GetLocksCount(item) > 0;
end


------------------------------------------------------------------------------------------
--							General devices operations 									--
------------------------------------------------------------------------------------------

local function predicateNotBroken(item) return not item:isBroken(); end

local function GetWeldingItem(player, fuelRequired)
	player = player or getPlayer();
	if not player then return nil; end
	fuelRequired = fuelRequired or 0.1;
	return player:getInventory():getFirstTypeEvalRecurse("Base.BlowTorch",
		function(item) return item:getCurrentUsesFloat() >= fuelRequired; end);
end

function ItemsController.HasWeldingItems(player, fuelRequired)
	return GetWeldingItem(player, fuelRequired) ~= nil;
end

function ItemsController.HasLockingItems(player) return Kinkocalypse.PlayerHasItem(player, "Base.Padlock"); end
function ItemsController.HasLockPickingItems(player) return Kinkocalypse.PlayerHasItem(player, "Base.Paperclip"); end
function ItemsController.HasChainingItems(player) return Kinkocalypse.PlayerHasItem(player, "Base.Padlock"); end

function ItemsController.GetMetalCuttingItem(player)
	player = player or getPlayer();
	if not player then return nil, nil; end

	local inventory = player:getInventory();
	local tool = inventory:getFirstTagEvalRecurse(ItemTag.SAW, predicateNotBroken);
	if tool then return tool, "Condition"; end

	tool = inventory:getFirstTagEvalRecurse(ItemTag.FILE, predicateNotBroken);
	if tool then return tool, "Condition"; end

	tool = GetWeldingItem(player, 0.1);
	if tool then return tool, "Fuel"; end
	return nil, nil;
end

function ItemsController.HasMetalCuttingItems(player)
	local tool = ItemsController.GetMetalCuttingItem(player);
	return tool ~= nil;
end

local function ConsumeWeldingItem(torch, gasUsed)
	if not torch then return false; end
	local useDelta = torch:getCurrentUsesFloat() - gasUsed;
	if useDelta < 0 then useDelta = 0.0; end
	torch:setCurrentUsesFloat(useDelta);
	return true;
end

function ItemsController.UseWeldingItem(player, gasUsed)
	player = player or getPlayer();
	if not player then return; end

	gasUsed = gasUsed or 0.1;
    local torch = GetWeldingItem(player, gasUsed);
	return ConsumeWeldingItem(torch, gasUsed);
end


local function DamageItem(item, damage)
	if item then
		local cond = item:getCondition();
		cond = cond - damage;
		if cond < 0 then cond = 0; end
		item:setCondition(cond);
		if cond <= 0 then item:setBroken(true); end
	end
end

function ItemsController.UseMetalCuttingItem(player, tool, resourceType)
	if not tool then
		tool, resourceType = ItemsController.GetMetalCuttingItem(player);
	end
	if not tool then return false; end
	if resourceType == "Fuel" then
		return ConsumeWeldingItem(tool, 0.1);
	end
	DamageItem(tool, 1);
	return true;
end

-- Check if player can do damage to device or it's part
function ItemsController.CanBreakDevice(player, item, tag, objData)
	local kinkData = Kinkocalypse.PlayerController.GetPlayerModData(player or getPlayer());
	if not kinkData then return false; end
	if not objData then return false; end
	if Kinkocalypse.LocksController.IsUnbreakable(objData) then
		return false;
	end
	
	if kinkData.Restrictions["BlockHandsBack"] and tag ~= "Chains" then
		return false;
	end
	
	if not ItemsController.HasMetalCuttingItems(player) then return false; end
	
	if Kinkocalypse.IsObjClassValid(objData, Kinkocalypse.ClassDefinitions.GagDataClassType) then
		if not objData.HasPlug then return false; end
	end
	if not objData.Durability then return false; end
	if objData.Durability <= 0 or objData.IsBroken then return false; end
	return true;
end

-- Check if player can fix device or it's part
function ItemsController.CanRepairDevice(player, item, tag, objData)
	-- Disabled until repair has defined tools, materials, and resource costs.
	return false;
end


-- Check if player can weld device or it's part
function ItemsController.CanWeldDevice(player, item, tag, objData)
	local kinkData = Kinkocalypse.PlayerController.GetPlayerModData(player or getPlayer());
	if not kinkData then return false; end
	if not objData then return false; end
	
	if (kinkData.Restrictions["BlockHandsBack"] or kinkData.Restrictions["BlockHands"]) and tag ~= "Chains" then
		return false;
	end
	if not ItemsController.HasWeldingItems(player) then return false; end
	
	local isWeldeble = false;
	if Kinkocalypse.IsObjClassValid(objData, Kinkocalypse.ClassDefinitions.DeviceClassType) then
		isWeldeble = objData.AllowWeld == true and not objData.IsWelded;
	elseif Kinkocalypse.IsObjClassValid(objData, Kinkocalypse.ClassDefinitions.LockClassType) or
		Kinkocalypse.IsObjClassValid(objData, Kinkocalypse.ClassDefinitions.ChainDataClassType) then
		isWeldeble = not objData.IsWelded;
	elseif Kinkocalypse.IsObjClassValid(objData, Kinkocalypse.ClassDefinitions.GagDataClassType) then
		isWeldeble = objData.IsPlugRemovable == true and objData.HasPlug == true and objData.IsPlugged == true and not objData.IsWelded;
	end
	return isWeldeble;
end

-- Check if player can un-weld device or it's part
function ItemsController.CanUnWeldDevice(player, item, tag, objData)
	local kinkData = Kinkocalypse.PlayerController.GetPlayerModData(player or getPlayer());
	if not kinkData then return false; end
	if not objData then return false; end
	
	if (kinkData.Restrictions["BlockHandsBack"] or kinkData.Restrictions["BlockHands"]) and tag ~= "Chains" then
		return false;
	end
	if not ItemsController.HasMetalCuttingItems(player) then return false; end
	
	local isWeldeble = false;
	if Kinkocalypse.IsObjClassValid(objData, Kinkocalypse.ClassDefinitions.DeviceClassType) then
		isWeldeble = objData.AllowWeld == true and objData.IsWelded;
	elseif Kinkocalypse.IsObjClassValid(objData, Kinkocalypse.ClassDefinitions.ChainDataClassType) then
		isWeldeble = objData.IsWelded;
	elseif Kinkocalypse.IsObjClassValid(objData, Kinkocalypse.ClassDefinitions.GagDataClassType) then
		isWeldeble = objData.IsPlugRemovable == true and objData.HasPlug == true and objData.IsWelded;
	end
	return isWeldeble;
end


-- Check if player can plug devices gag
function ItemsController.CanPlugGagDevice(player, item, tag, objData)
	local kinkData = Kinkocalypse.PlayerController.GetPlayerModData(player or getPlayer());
	if not kinkData then return false; end
	if not Kinkocalypse.IsObjClassValid(objData, Kinkocalypse.ClassDefinitions.GagDataClassType) then
		return false;
	end
	if kinkData.Restrictions["BlockHandsBack"] then return false; end
	return objData.HasPlug and objData.IsPlugRemovable and not objData.IsPlugged;
end

-- Check if player can un-plug devices gag
function ItemsController.CanUnPlugGagDevice(player, item, tag, objData)
	local kinkData = Kinkocalypse.PlayerController.GetPlayerModData(player or getPlayer());
	if not kinkData then return false; end
	if not Kinkocalypse.IsObjClassValid(objData, Kinkocalypse.ClassDefinitions.GagDataClassType) then
		--return false;
	end
	
	if kinkData.Restrictions["BlockHandsBack"] then return false; end
	if objData.HasPlug and objData.IsPlugRemovable then
		if objData.IsBroken then return true; end
		if objData.IsWelded then return false; end
		if objData.PlugLock then
			if not Kinkocalypse.LocksController.CanUnlock(player, objData.PlugLock) then return false; end
		end
		if not objData.IsPlugged then return false; end
		return true;
	end
	return false;
end


-- Check if player can lock device's lock
function ItemsController.CanLockDevice(player, item, tag, objData)
	local kinkData = Kinkocalypse.PlayerController.GetPlayerModData(player or getPlayer());
	if not kinkData then return false; end
	if not Kinkocalypse.IsObjClassValid(objData, Kinkocalypse.ClassDefinitions.LockClassType) then
		return false;
	end
	if kinkData.Restrictions["BlockHandsBack"] and tag ~= "Chains" then return false; end
	return Kinkocalypse.LocksController.CanLock(player, objData);
end

-- Check if player can un-lock device's lock
function ItemsController.CanUnlockDevice(player, item, tag, objData)
	local kinkData = Kinkocalypse.PlayerController.GetPlayerModData(player or getPlayer());
	if not kinkData then return false; end
	if not Kinkocalypse.IsObjClassValid(objData, Kinkocalypse.ClassDefinitions.LockClassType) then
		return false;
	end
	if kinkData.Restrictions["BlockHandsBack"] and tag ~= "Chains" then return false; end
	return Kinkocalypse.LocksController.CanUnlock(player, objData);
end

-- Check if player can pick-lock device's lock
function ItemsController.CanPickLockDevice(player, item, tag, objData)
	local kinkData = Kinkocalypse.PlayerController.GetPlayerModData(player or getPlayer());
	if not kinkData then return false; end
	if not Kinkocalypse.IsObjClassValid(objData, Kinkocalypse.ClassDefinitions.LockClassType) then
		return false;
	end
	if (kinkData.Restrictions["BlockHandsBack"] or kinkData.Restrictions["BlockHands"]) and tag ~= "Chains" then return false; end
	if not ItemsController.HasLockPickingItems(player) then return false; end
	if objData.IsBroken then return false; end
	if objData.IsJammed then return false; end
	if objData.IsWelded then return false; end
	if objData.IsOpen then return false; end
	local lockLevel = tonumber(objData.LockLevel);
	if not lockLevel or lockLevel < 0 or lockLevel >= 999 then return false; end
	return true;
end


-- Check if player can chain device
function ItemsController.CanChainDevice(player, item, tag, objData)
	local kinkData = Kinkocalypse.PlayerController.GetPlayerModData(player or getPlayer());
	if not kinkData then return false; end
	if not objData then return false; end
	
	if not objData.AllowChains then return false; end
	if not ItemsController.HasChainingItems(player) then return false; end
	return objData.ChainsData == nil;
end

-- Check if player can un-chain device
function ItemsController.CanUnChainDevice(player, item, tag, objData)
	local kinkData = Kinkocalypse.PlayerController.GetPlayerModData(player or getPlayer());
	if not kinkData then return false; end
	if not Kinkocalypse.IsObjClassValid(objData, Kinkocalypse.ClassDefinitions.ChainDataClassType) then
		return false;
	end
	
	if objData.IsBroken then return true; end
	if objData.IsWelded then return false; end
	if objData.ChainLock and not Kinkocalypse.LocksController.CanUnlock(player, objData.ChainLock) then return false; end
	return true;
end


-- try to break device
function ItemsController.DamageDevice(player, item, tag, objData)
	local kinkData = Kinkocalypse.PlayerController.GetPlayerModData(player or getPlayer());
	if not kinkData then return; end
	
	if not ItemsController.CanBreakDevice(player, item, tag, objData) then 
		print("KinkDbg: DamageDevice - cant break device!"); 
		return;
	end
	
	local tool, resourceType = ItemsController.GetMetalCuttingItem(player);
	if not tool then return; end
	-- All cutting does ten times the former damage. A finite-fuel blowtorch is
	-- twice as effective again, for a total multiplier of twenty.
	local actionDamageMultiplier = resourceType == "Fuel" and 20.0 or 10.0;
	local damage = Kinkocalypse.PlayerController.GetDeviceDamage(player, kinkData, objData.Sturdiness, actionDamageMultiplier);
	ItemsController.UseMetalCuttingItem(player, tool, resourceType);
	if damage > 0 then
		objData.Durability = objData.Durability - damage;
		if objData.Durability <= 0 then
			player:Say("*crack*");
			objData.Durability = 0;
			objData.IsBroken = true;
			
			local isLock = Kinkocalypse.IsObjClassValid(objData, Kinkocalypse.ClassDefinitions.LockClassType);
			local isChain = Kinkocalypse.IsObjClassValid(objData, Kinkocalypse.ClassDefinitions.ChainDataClassType);
			
			if isLock then
				-- Cutting a padlock destroys and removes it; it cannot become a
				-- broken-but-closed lock that permanently blocks the restraint.
				objData.IsOpen = true;
				RemoveDestroyedLocks(ItemsController.GetDeviceData(item));
			elseif isChain then objData = nil; end
		end
	end
end


-- chain device
function ItemsController.ChainDevice(player, item, tag, objData, chainSlot)
	local kinkData = Kinkocalypse.PlayerController.GetPlayerModData(player or getPlayer());
	if not kinkData then return; end

	if ItemsController.CanChainDevice(player, item, tag, objData) then
		objData.ChainsData = Kinkocalypse.CreateChainsData(item, 1.0, 1.0, chainSlot, kinkData.WorldPos);
		
		Kinkocalypse.RemoveItem(player, "Base.Padlock");
		local key = player:getInventory():AddItem("Kinkocalypse.RestrictionsKey");
		local keyData = Kinkocalypse.LocksController.GetKeyData(key);
		keyData.KeyId = objData.ChainsData.ChainLock.KeyId;
		keyData.IsBroken = false;
		
		if Kinkocalypse.LocksController.Lock(player, objData.ChainsData.ChainLock, false) then player:Say("*click*"); end
	end
end

-- un-chain device
function ItemsController.UnChainDevice(player, item, tag, objData)
	local kinkData = Kinkocalypse.PlayerController.GetPlayerModData(player or getPlayer());
	if not kinkData then return; end
	
	local unchained = false;
	if ItemsController.CanUnChainDevice(player, item, tag, objData) then
		if objData.ChainLock and Kinkocalypse.LocksController.Unlock(player, objData.ChainLock, false) then
			local key, keyData = Kinkocalypse.LocksController.GetKeyFromLock(player, objData.ChainLock);
			local inv = player:getInventory();
			inv:AddItem("Base.Padlock");
			if key ~= nil and instanceof(key, "InventoryItem") then
				inv:Remove(key);
			end
			unchained = true;
		elseif not objData.ChainLock then unchained = true; end
	end
	
	if unchained then
		local deviceData = ItemsController.GetDeviceData(item);
		deviceData.ChainsData = nil;
	end
end


function ItemsController.InsertGagPlugDevice(player, item, tag, objData)
	if ItemsController.CanPlugGagDevice(player, item, tag, objData) then
		objData.IsPlugged = true;
		if objData.PlugLock and Kinkocalypse.LocksController.Lock(player, objData.PlugLock, true) then
			player:Say("*click*");
		end
	end
end

function ItemsController.RemoveGagPlugDevice(player, item, tag, objData)
	if ItemsController.CanUnPlugGagDevice(player, item, tag, objData) then
		local unplugged = false;
		if objData.PlugLock and Kinkocalypse.LocksController.Unlock(player, objData.PlugLock, false) then
			unplugged = true;
		elseif not objData.PlugLock then
			unplugged = true;
		end
		
		if unplugged then
			objData.IsPlugged = false;
		end
	end
end


-- try weld object
function ItemsController.WeldDevice(player, item, tag, objData)
	if ItemsController.CanWeldDevice(player, item, tag, objData) then
		objData.IsWelded = true;
		ItemsController.UseWeldingItem(player, 0.1);
	end
end

function ItemsController.UnWeldDevice(player, item, tag, objData)
	if ItemsController.CanUnWeldDevice(player, item, tag, objData) then
		objData.IsWelded = false;
		ItemsController.UseMetalCuttingItem(player);
	end
end


-- try pick-lock device object
function ItemsController.PickLockDevice(player, item, tag, objData)
	if ItemsController.CanPickLockDevice(player, item, tag, objData) then
		local kinkData = Kinkocalypse.PlayerController.GetPlayerModData(player or getPlayer());
		if not kinkData then return; end
		local isSuccess, isPickBroken, isLockBroken = Kinkocalypse.PlayerController.GetPickLockStats(player, kinkData, objData.LockLevel);
		local damage = 0.0;
		
		if isPickBroken then
			Kinkocalypse.LocksController.RemoveLockPickingItem(player);
			damage = damage + ZombRandFloat(1.0, 2.0);
			isSuccess = false;
		end
		
		if isLockBroken then
			damage = damage + ZombRandFloat(3.0, 10.0);
			isSuccess = false;
			if not Kinkocalypse.LocksController.IsUnbreakable(objData)
			and Kinkocalypse.GetChance(25 + (damage * 10)) then
				objData.IsJammed = true;
			end
		end
		
		if objData.Sturdiness then
			damage = damage - (damage * (objData.Sturdiness * 0.01));
		end
		
		if damage > 0 then
			objData.Durability = objData.Durability - damage;
			if objData.Durability <= 0 then
				player:Say("*crack*");
				objData.Durability = 0.0;
				objData.IsBroken = true;
				
				if Kinkocalypse.GetChance(5) then
					objData.IsOpen = true;
					isSuccess = true;
				end	
			end
		end
		
		if isSuccess then
			Kinkocalypse.LocksController.Unlock(player, objData, true);
			Kinkocalypse.DoPickLockComent(player, kinkData);
		else Kinkocalypse.DoFailComent(player, kinkData); end
	end
end


function ItemsController.LockDevice(player, item, tag, objData)
	if ItemsController.CanLockDevice(player, item, tag, objData) then
		Kinkocalypse.LocksController.Lock(player, objData, false);
	end
end

function ItemsController.UnLockDevice(player, item, tag, objData)
	if ItemsController.CanUnlockDevice(player, item, tag, objData) then
		Kinkocalypse.LocksController.Unlock(player, objData, false);
	end
end

function ItemsController.RepairDevice(player, item, tag, objData)
	if ItemsController.CanRepairDevice(player, item, tag, objData) then 
		local kinkData = Kinkocalypse.PlayerController.GetPlayerModData(player or getPlayer());
		if not kinkData then return; end
		
		if objData.Durability and objData.DurabilityMax then
			local metalWork = player:getPerkLevel(Perks.MetalWelding) or 0;
			local successMul = ZombRandFloat(0.5 + (metalWork * 0.25), 1.5 + (metalWork * 0.5));
			local repairPower = Kinkocalypse.PlayerController.GetDeviceDamage(player, kinkData, 1) * successMul;
			
			if repairPower > 0 then
				objData.Durability = objData.Durability + repairPower;
				if objData.Durability > objData.DurabilityMax then objData.Durability = objData.DurabilityMax; end
				if objData.Durability > 0 and objData.IsBroken then objData.IsBroken = false; end
			end
		end
	end
end

----------------------------------------------------
-- 				Internal processors				  --
----------------------------------------------------

local function RegisterBondageItem(item, state, kinkData)
	local itemName = item:getFullType();
	if state then
		kinkData.EquippedItems[itemName] =
		{ 
			ItemId = itemName;
			BodyLocation = tostring(item:getBodyLocation());
			Item = item;
			State = state;
			Data = Kinkocalypse.DeepCopy(ItemsController.GetDeviceData(item));
		};
	else kinkData.EquippedItems[itemName] = nil; end
end


-- Check and register all worn bondage items
local function CheckWornBondageItems(player, kinkData)
	local wornItems = player:getWornItems();
	if not wornItems then return; end
	
	for i = 0, wornItems:size() - 1 do
		local item = wornItems:get(i):getItem();
		if item and ItemsController.IsBondageItem(item) then
			RegisterBondageItem(item, true, kinkData);
		end
	end
end

-- Release registrations for devices that are no longer the item worn in their slot.
local function CheckRegisteredBondageItems(player, kinkData)
	kinkData.EquippedItemsCount = 0;
	if not kinkData.EquippedItems then return; end

	for indx, itemData in pairs(kinkData.EquippedItems) do
		if itemData and itemData.State then
			local item = itemData.Item;
			local bodyLocation = Kinkocalypse.ResolveBodyLocation(itemData.BodyLocation);
			if item and bodyLocation and player:getWornItem(bodyLocation) == item then
				kinkData.EquippedItemsCount = kinkData.EquippedItemsCount + 1;
			else
				-- A normal unequip, transfer, or another item taking this body slot
				-- must release the registration. Recreating it here duplicated dropped
				-- items and made mutually-exclusive items fight every frame.
				local deviceData = ItemsController.GetDeviceData(item);
				if deviceData then deviceData.IsEquiped = false; end
				kinkData.EquippedItems[indx] = nil;
			end
		end
	end
end


----------------------------------------------------
-- 				Internal processors				  --
----------------------------------------------------

local function ApplyItemBondageStats(player, item, kinkData, deviceData)
	deviceData = deviceData or ItemsController.GetDeviceData(item);	
	if not Kinkocalypse.IsObjClassValid(deviceData, Kinkocalypse.ClassDefinitions.DeviceClassType) then 
		print("KinkDbg: ApplyItemBondageStats, device data is null or invalid type!");
		return;
	end
	
	kinkData.Effects.ActionSpeed = kinkData.Effects.ActionSpeed + deviceData.Effects.ActionSpeed;
	kinkData.Effects.MoveSpeed = kinkData.Effects.MoveSpeed + deviceData.Effects.MoveSpeed;
	kinkData.Effects.CombatSpeed = kinkData.Effects.CombatSpeed + deviceData.Effects.CombatSpeed;
	kinkData.Effects.Stamina = kinkData.Effects.Stamina + deviceData.Effects.Stamina;
	kinkData.Effects.Comfort = kinkData.Effects.Comfort + deviceData.Effects.Comfort;
	kinkData.Effects.Arousal = kinkData.Effects.Arousal + deviceData.Effects.Arousal;
	kinkData.Effects.Pain = kinkData.Effects.Pain + deviceData.Effects.Pain;
	kinkData.Effects.DropWeaponChance = kinkData.Effects.DropWeaponChance + deviceData.Effects.DropWeaponChance;
	kinkData.Effects.TripChance = kinkData.Effects.TripChance + deviceData.Effects.TripChance;
	kinkData.Effects.MoveNoise = kinkData.Effects.MoveNoise + deviceData.Effects.MoveNoise;
	kinkData.Effects.StaticNoise = kinkData.Effects.StaticNoise + deviceData.Effects.StaticNoise;
	kinkData.Effects.WeightMod = kinkData.Effects.WeightMod + deviceData.Effects.WeightMod;
	
	-- affect body
	local playerStats = player:getStats();
	local bodyDamage = player:getBodyDamage();
	for i, bodyPartId in ipairs(deviceData.BodyParts) do
		local bodyPart = bodyDamage:getBodyPart(bodyPartId);
		local stiffness = bodyPart:getStiffness();
		
		if stiffness <= 50 and deviceData.Effects.Pain and deviceData.Effects.Pain > 0 then
			stiffness = stiffness + deviceData.Effects.Pain;
			bodyPart:setStiffness(stiffness);
		end
	end	
end

-- check worn bondage items state 
local function MaintainBondageItems(player, kinkData)
	if not kinkData.EquippedItems then return; end
	
	local gameTime = getGameTime();
	local currentHour = gameTime:getWorldAgeHours();
	local currentMinute = math.floor(currentHour * 60);
	local checkVibrationToggle = false;
	local nextVibrationCheck = tonumber(kinkData.NextVibrationCheckMinute);
	if not nextVibrationCheck or nextVibrationCheck < currentMinute - VibrationCheckIntervalMinutes then
		kinkData.NextVibrationCheckMinute = currentMinute + VibrationCheckIntervalMinutes;
	elseif currentMinute >= nextVibrationCheck then
		checkVibrationToggle = true;
		kinkData.NextVibrationCheckMinute = currentMinute + VibrationCheckIntervalMinutes;
	end
	
	for indx, itemData in pairs(kinkData.EquippedItems) do
		local item = itemData.Item;
		local deviceData = ItemsController.GetDeviceData(item);
		local bodyLocationId = item and item:getBodyLocation();
		local bodyLocationMeta = Kinkocalypse.GetBodyLocationMeta(bodyLocationId);
		
		if deviceData then
			if not deviceData.AllowDamage then
				local curCond = item:getCondition();
				local maxCond = item:getConditionMax();
				if curCond < maxCond then item:setCondition(math.min(curCond + 1, maxCond)); end
			end
			
			if not deviceData.AllowDirt and item:IsClothing() then
				-- Build 42 removed aggregate get/setDirtyness. Dirt is now stored
				-- per covered body part; wetness and blood retain aggregate accessors.
				local coveredParts = item:getCoveredParts();
				if coveredParts then
					for i = 0, coveredParts:size() - 1 do
						local part = coveredParts:get(i);
						local dirt = item:getDirt(part);
						if dirt > 0 then item:setDirt(part, math.max(0.0, dirt * 0.99)); end
					end
				end
				local wet = item:getWetness();
				if wet > 0 then item:setWetness(math.max(0.0, wet * 0.99)); end
				local blood = item:getBloodLevel();
				if blood > 0 then item:setBloodLevel(math.max(0.0, blood * 0.99)); end
			end
			
			deviceData.IsEquiped = true;
			deviceData.WearTime = currentHour - deviceData.WearTimeStart;
			deviceData.BlockedLocksCount = Kinkocalypse.LocksController.GetLockedCount(player, deviceData.Locks);
			
			if deviceData.Sturdiness >= Kinkocalypse.Constants.Unbreakable then
				deviceData.Durability = deviceData.DurabilityMax;
			elseif not deviceData.IsBroken and deviceData.Durability <= 0 then 
				deviceData.Durability = 0;
				deviceData.IsBroken = true;
			end
			
			if bodyLocationMeta then
				if bodyLocationMeta.BlockNipples then kinkData.IsNipplesBlocked = true; end
				if bodyLocationMeta.BlockGenitails then kinkData.IsGenitailsBlocked = true; end
				if bodyLocationMeta.BlockTongue then kinkData.IsTongueBlocked = true; end
			end
			
			ApplyItemBondageStats(player, item, kinkData, deviceData);
			for i, restrictionId in pairs(deviceData.Restrictions) do
				kinkData.Restrictions[restrictionId] = Kinkocalypse.Restrictions[restrictionId];
			end
			
			-- process gag
			if deviceData.GagData then
				kinkData.GagData = Kinkocalypse.DeepCopy(deviceData.GagData);
				kinkData.Restrictions["BlockTalk"] = Kinkocalypse.Restrictions["BlockTalk"];
				if (kinkData.GagData.HasPlug and kinkData.GagData.IsPlugged) or not kinkData.GagData.AllowEat then
					kinkData.Restrictions["BlockEating"] = Kinkocalypse.Restrictions["BlockEating"];
				end
				if (kinkData.GagData.HasPlug and kinkData.GagData.IsPlugged) or not kinkData.GagData.AllowDrink then
					kinkData.Restrictions["BlockDrinking"] = Kinkocalypse.Restrictions["BlockDrinking"];
				end
			end
			
			-- process vibrators! 
			if deviceData.VibrationData then
				if checkVibrationToggle and Kinkocalypse.GetChance(VibrationToggleChance) then
					if ItemsController.ToggleVibration(player, item, kinkData, deviceData.VibrationData) then
						kinkData.VibrationWasStarted = true;
					end
				end
				
				local extraArousal = 0.0;
				if deviceData.VibrationData.IsVibrating then
					kinkData.VibrationData.IsVibrating = true;
					extraArousal = kinkData.VibrationData.ArousalModOnVibration * deviceData.VibrationData.CurrentVibratuionPower;
					if Kinkocalypse.GetChance(1) then 
						player:Say("*Bzz-z* ("..item:getDisplayName()..")");
						addSound(nil, kinkData.WorldPos.x, kinkData.WorldPos.y, kinkData.WorldPos.z, 1, deviceData.VibrationData.CurrentVibratuionPower);
					end
				end
				kinkData.VibrationData.ArousalMod = kinkData.VibrationData.ArousalMod + (deviceData.VibrationData.ArousalMod + extraArousal);
				kinkData.VibrationData.ArousalModOnWalk = kinkData.VibrationData.ArousalModOnWalk + (deviceData.VibrationData.ArousalModOnWalk + extraArousal);
			end	
			
			-- process chains
			if deviceData.AllowChains and Kinkocalypse.IsObjClassValid(deviceData.ChainsData, Kinkocalypse.ClassDefinitions.ChainDataClassType) then
				local chainData = Kinkocalypse.ChainSlots[deviceData.ChainsData.ChainsSlot];
				if deviceData.ChainsData.ChainsSlot == "WorldChain" then
					kinkData.WorldChainsData = {
						WorldPosition = {
							x = deviceData.ChainsData.WorldPosition.x,
							y = deviceData.ChainsData.WorldPosition.y,
							z = deviceData.ChainsData.WorldPosition.z,
						}, 
						Length = deviceData.ChainsData.Length 
					};
				end
				for i, restrictionId in ipairs(chainData.Restrictions) do
					kinkData.Restrictions[restrictionId] = Kinkocalypse.Restrictions[restrictionId];
				end
			end
			RegisterBondageItem(item, true, kinkData);
		end
	end
end


----------------------------------------------------
-- 					Events API					  --
----------------------------------------------------

function ItemsController.ProcessEquipment(player, kinkData)
	player = player or getPlayer();
	kinkData = kinkData or Kinkocalypse.PlayerController.GetPlayerModData(player);
	if not Kinkocalypse.IsObjClassValid(kinkData, Kinkocalypse.ClassDefinitions.BondageClassType) then return; end
	
	CheckWornBondageItems(player, kinkData);
	CheckRegisteredBondageItems(player, kinkData);
	MaintainBondageItems(player, kinkData);
end

function ItemsController.ProcessEquipmentChange(player, kinkData)
	player = player or getPlayer();
	kinkData = kinkData or Kinkocalypse.PlayerController.GetPlayerModData(player);
	if not Kinkocalypse.IsObjClassValid(kinkData, Kinkocalypse.ClassDefinitions.BondageClassType) then return; end

	CheckWornBondageItems(player, kinkData);
	CheckRegisteredBondageItems(player, kinkData);
end


------------------------------------------------------------------------------------------
--								Equip operations 										--
------------------------------------------------------------------------------------------

function ItemsController.CanUnEquipItem(item, player, kinkData)
	if not item then return false, ""; end
	
	player = player or getPlayer();
	kinkData = kinkData or Kinkocalypse.PlayerController.GetPlayerModData(player);
	local canUnequip = true;
	local text = "";
	
	-- These are implementation-owned hand models for active restraints. They
	-- disappear when the controlling restraint is released, never directly.
	if Kinkocalypse.IsSystemChainItem(item) then
		return false, getText("UI_TXT_Kinkocalypse_EquipReason_SystemChainItem");
	end
	
	if Kinkocalypse.LocksController.HasMasrterKey(player) then return true; end
	
	local deviceData = ItemsController.GetDeviceData(item);
	local bodyLocationId = item:getBodyLocation();
	local bodyLocationMeta = Kinkocalypse.GetBodyLocationMeta(bodyLocationId);
	
	-- check chains restrictions
	if bodyLocationMeta then
		if kinkData.Restrictions["BlockHandsBack"] and (bodyLocationMeta.IsFace or bodyLocationMeta.IsUpperBody) then
			canUnequip = false;
			text = Kinkocalypse.AddTagToText(text, getText("UI_TXT_Kinkocalypse_EquipReason_HandsTiedBack"));
		end	
		if kinkData.Restrictions["BlockHandsForward"] and bodyLocationMeta.IsUpperBody then
			canUnequip = false;
			text = Kinkocalypse.AddTagToText(text, getText("UI_TXT_Kinkocalypse_EquipReason_HandsTied"));
		end
		if (kinkData.Restrictions["BlockAnkles"] or kinkData.Restrictions["BlockThighs"]) and 
			(bodyLocationMeta.IsLowerBody and bodyLocationMeta.IsSkirt == false) then
			canUnequip = false;
			text = Kinkocalypse.AddTagToText(text, getText("UI_TXT_Kinkocalypse_EquipReason_LegsTied"));
		end
		if kinkData.Restrictions["BlockShoes"] and bodyLocationMeta.IsShoes then 
			canUnequip = false;
			text = Kinkocalypse.AddTagToText(text, getText("UI_TXT_Kinkocalypse_EquipReason_OtherItemIsBlocked"));
		end
	elseif deviceData then
		print("KinkDbg: ItemsController.CanUnEquipItem - Body location meta not registered: ", bodyLocationId);
	end

	-- check device props...
	if deviceData then
		if not deviceData.IsBroken then
			-- ...welded
			if deviceData.IsWelded or Kinkocalypse.LocksController.IsAnyWelded(deviceData.Locks) then
				canUnequip = false;
				text = Kinkocalypse.AddTagToText(text, getText("UI_TXT_Kinkocalypse_EquipReason_DeviceWelded"));
				--print("KinkDbg: ItemsController.CanUnEquipItem - device or lock welded.");
			end
			
			-- ...locks
			if Kinkocalypse.LocksController.IsAnyLocked(deviceData.Locks) then
				canUnequip = false;
				text = Kinkocalypse.AddTagToText(text, getText("UI_TXT_Kinkocalypse_EquipReason_DeviceLocked"));
				--print("KinkDbg: ItemsController.CanUnEquipItem - device locked.");
			end
		end
		
		-- check if item covered by other bondage
		if (deviceData.CheckNipplesBlock and kinkData.IsNipplesBlocked) or (deviceData.CheckGenitailsBlock and kinkData.IsGenitailsBlocked) then
			canUnequip = false;
			text = Kinkocalypse.AddTagToText(text, getText("UI_TXT_Kinkocalypse_EquipReason_DeviceCoveredByOtherDevice"));
		end
	end	
	return canUnequip, text;
end

function ItemsController.CanEquipItem(item, player, kinkData)
	if not item then return false, ""; end
	
	player = player or getPlayer();
	kinkData = kinkData or Kinkocalypse.PlayerController.GetPlayerModData(player);
	if not player:getInventory():contains(item) then return false, ""; end
	
	local canEquip = true;
	local text = "";
	local deviceData = ItemsController.GetDeviceData(item);
	local bodyLocationId = item:getBodyLocation();	
	local bodyLocationMeta = Kinkocalypse.GetBodyLocationMeta(bodyLocationId);
	local deviceData = ItemsController.GetDeviceData(item);
	local equippedItem = player:getWornItem(bodyLocationId);
	
	-- check chains restrictions
	if bodyLocationMeta then
		if kinkData.Restrictions["BlockHandsBack"] and (bodyLocationMeta.IsFace or bodyLocationMeta.IsUpperBody) then
			canEquip = false;
			text = Kinkocalypse.AddTagToText(text, getText("UI_TXT_Kinkocalypse_EquipReason_HandsTiedBack"));
		end	
		if kinkData.Restrictions["BlockHandsForward"] and bodyLocationMeta.IsUpperBody then
			canEquip = false;
			text = Kinkocalypse.AddTagToText(text, getText("UI_TXT_Kinkocalypse_EquipReason_HandsTied"));
		end
		if (kinkData.Restrictions["BlockAnkles"] or kinkData.Restrictions["BlockThighs"]) and 
			(bodyLocationMeta.IsLowerBody and bodyLocationMeta.IsSkirt == false) then
			canEquip = false;
			text = Kinkocalypse.AddTagToText(text, getText("UI_TXT_Kinkocalypse_EquipReason_LegsTied"));
		end
	elseif deviceData then
		print("KinkDbg: Body location meta not registered: ", bodyLocationId);
	end
	
	-- check equipped item
	if equippedItem then
		local canUnequipEquipped, equippedText = ItemsController.CanUnEquipItem(equippedItem, player, kinkData);
		if not canUnequipEquipped then
			canEquip = false;
			text = Kinkocalypse.AddTagToText(text, getText("UI_TXT_Kinkocalypse_EquipReason_OtherItemIsBlocked").." ("..equippedItem:getDisplayName()..")");
		end
	end

	-- check device props...
	if deviceData then
		-- ...welded
		if deviceData.IsWelded then
			canEquip = false;
			text = Kinkocalypse.AddTagToText(text, getText("UI_TXT_Kinkocalypse_EquipReason_DeviceWelded"));
		end
		
		-- ...gender
		if (kinkData.IsFemale and deviceData.RequiredGender ~= Kinkocalypse.Constants.Gender_Neutral and deviceData.RequiredGender ~= Kinkocalypse.Constants.Gender_Female)
		or (not kinkData.IsFemale and deviceData.RequiredGender ~= Kinkocalypse.Constants.Gender_Neutral and deviceData.RequiredGender ~= Kinkocalypse.Constants.Gender_Male) then
			canEquip = false;
			text = Kinkocalypse.AddTagToText(text, getText("UI_TXT_Kinkocalypse_EquipReason_IncorrectGender"));
		end
		
		-- ...locks
		if Kinkocalypse.LocksController.IsAnyLocked(deviceData.Locks) then
			canEquip = false;
			text = Kinkocalypse.AddTagToText(text, getText("UI_TXT_Kinkocalypse_EquipReason_DeviceLocked"));
		end
	end	
	return canEquip, text;
end


function ItemsController.UnequipItem(item, player, kinkData)
	if not item then return false; end
	player = player or getPlayer();
	kinkData = kinkData or Kinkocalypse.PlayerController.GetPlayerModData(player);
	if player == nil then return false; end
	if not Kinkocalypse.IsObjClassValid(kinkData, Kinkocalypse.ClassDefinitions.BondageClassType) then return; end
	
	local deviceData = ItemsController.GetDeviceData(item);
	local canUnequip, text = ItemsController.CanUnEquipItem(item, player, kinkData);
	
	if canUnequip then
		if deviceData then
			Kinkocalypse.LocksController.UnlockAll(player, deviceData.Locks, true);
			canUnequip, text = ItemsController.CanUnEquipItem(item, player, kinkData);
			
			deviceData.BlockedLocksCount = 0;
			deviceData.IsEquiped = false;
			deviceData.WearTime = 0.0;
			deviceData.WearTimeStart = nil;
			if canUnequip then 
				RegisterBondageItem(item, false, kinkData);
				ItemsController.UpdateDeviceData(item, deviceData);
			end
		end
		if canUnequip then player:removeWornItem(item); end
	end
	return canUnequip;
end

function ItemsController.EquipItem(item, player, kinkData, wasEquipped)
	if not item then return; end
	
	player = player or getPlayer();
	kinkData = kinkData or Kinkocalypse.PlayerController.GetPlayerModData(player);
	if player == nil then return; end
	if not Kinkocalypse.IsObjClassValid(kinkData, Kinkocalypse.ClassDefinitions.BondageClassType) then return; end
	
	local canEquip, text = ItemsController.CanEquipItem(item, player, kinkData);
	local deviceData = ItemsController.GetDeviceData(item);
	local bodyLocationId = item:getBodyLocation();
	
	if canEquip or wasEquipped then
		-- handle bondage device
		if deviceData then
			local lockCount = Kinkocalypse.LocksController.LockAll(player, deviceData.Locks, true);
			deviceData.BlockedLocksCount = Kinkocalypse.LocksController.GetLockedCount(player, deviceData.Locks);
			deviceData.IsEquiped = true;
			if not wasEquipped then
				if lockCount > 0 then player:Say("*click*"); end
				deviceData.WearTimeStart = getGameTime():getWorldAgeHours();
				deviceData.WearTime = 0.0;
				
				if deviceData.VibrationData then
					Kinkocalypse.MakeOrgasmSound(player, kinkData);
				end
				
				-- Handle piercing items.
				-- add slight pain on first equip
				if deviceData.Restrictions["PiercedNipples"] or deviceData.Restrictions["PiercedGenitails"] then
					local bodyDamage = player:getBodyDamage();
					local bodyPart = nil;
					local stiffness = nil;
					if deviceData.Restrictions["PiercedNipples"] and not kinkData.IsNipplesWasPierced then
						bodyPart = bodyDamage:getBodyPart(BodyPartType.Torso_Upper);
						stiffness = bodyPart:getStiffness();
						if stiffness <= 50 then
							stiffness = stiffness + 15 + ZombRand(10);
							bodyPart:setStiffness(stiffness);
						end
						Kinkocalypse.DoPiercingComent(player, kinkData);
						kinkData.IsNipplesWasPierced = true;
					end
					
					if deviceData.Restrictions["PiercedGenitails"] and not kinkData.IsGenitailsWasPierced then
						bodyPart = bodyDamage:getBodyPart(BodyPartType.Groin);
						stiffness = bodyPart:getStiffness();
						if stiffness <= 50 then
							stiffness = stiffness + 20 + ZombRand(15);
							bodyPart:setStiffness(stiffness);
						end
						Kinkocalypse.DoPiercingComent(player, kinkData);
						kinkData.IsGenitailsWasPierced = true;
					end
				end
			end
			RegisterBondageItem(item, true, kinkData);
			ItemsController.UpdateDeviceData(item, deviceData);
		end
		player:setWornItem(bodyLocationId, item);
	end
end

function ItemsController.ToggleVibration(player, item, kinkData, vibrationData)
	player = player or getPlayer();
	kinkData = kinkData or Kinkocalypse.PlayerController.GetPlayerModData(player);
	if not Kinkocalypse.IsObjClassValid(kinkData, Kinkocalypse.ClassDefinitions.BondageClassType) then return; end
	
	local itemName = "";
	if item then itemName = item:getDisplayName(); end
	
	if not vibrationData.IsVibrating then
		player:Say("*Bzz-z* ("..itemName..")");
		vibrationData.IsVibrating = true;
		vibrationData.CurrentVibratuionPower = ZombRandFloat(1.0, 3.0);
		addSound(nil, kinkData.WorldPos.x, kinkData.WorldPos.y, kinkData.WorldPos.z, 1, 1);
		return true;
	else
		vibrationData.IsVibrating = false;
		vibrationData.CurrentVibratuionPower = 0.0;
		return false;
	end
end

return ItemsController;
