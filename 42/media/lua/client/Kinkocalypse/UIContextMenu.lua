require("Kinkocalypse/Data/Constants");
require("Kinkocalypse/Data/ClassDefinitions");
require("Kinkocalypse/Data/Restrictions");
require("Kinkocalypse/ModConfigs");

require("Kinkocalypse/Utils");
require("Kinkocalypse/LocksController");
require("Kinkocalypse/ItemsController");
require("Kinkocalypse/TimedActions/KinkDeviceAction");
require("ISUI/ISInventoryPane");
require("ISUI/ISInventoryPaneContextMenu");

Kinkocalypse = Kinkocalypse or {};
Kinkocalypse.UIController = Kinkocalypse.UIController or {};

local function onDeviceActionSelected(player, item, actionType, actionTag, objData, chainsSlot)
    ISTimedActionQueue.add(KinkDeviceAction:new(player, item, actionType, actionTag, objData, chainsSlot));
end

local function createDeviceKey(player, item, objData)
    if Kinkocalypse.IsObjClassValid(objData, Kinkocalypse.ClassDefinitions.LockClassType) then
		local keyId = objData.KeyId;
		if keyId > 0 then
			local key = player:getInventory():AddItem("Kinkocalypse.RestrictionsKey");
			local keyData = Kinkocalypse.LocksController.GetKeyData(key);
			keyData.KeyId = keyId;
			keyData.IsBroken = false;
		end
	end
end

local function addLockSubMenu(menu, item, player, actionTag, lockData)
	if lockData.IsOpen then
		local lockLock = menu:addOption(getText("UI_TXT_Kinkocalypse_DeviceActions_Lock"), player, onDeviceActionSelected, item, "Lock", actionTag, lockData);
		lockLock.notAvailable = Kinkocalypse.ItemsController.CanLockDevice(player, item, actionTag, lockData) == false;
	else
		local unLockLock = menu:addOption(getText("UI_TXT_Kinkocalypse_DeviceActions_UnLock"), player, onDeviceActionSelected, item, "UnLock", actionTag, lockData);
		unLockLock.notAvailable = Kinkocalypse.ItemsController.CanUnlockDevice(player, item, actionTag, lockData) == false;
	end
	
	local pickLock = menu:addOption(getText("UI_TXT_Kinkocalypse_DeviceActions_PickLock"), player, onDeviceActionSelected, item, "LockPick", actionTag, lockData);
	pickLock.notAvailable = Kinkocalypse.ItemsController.CanPickLockDevice(player, item, actionTag, lockData) == false;

	local breakLock = menu:addOption(getText("UI_TXT_Kinkocalypse_DeviceActions_Break"), player, onDeviceActionSelected, item, "Break", actionTag, lockData);
	breakLock.notAvailable = Kinkocalypse.ItemsController.CanBreakDevice(player, item, actionTag, lockData) == false;

	--local repairLock = menu:addOption(getText("UI_TXT_Kinkocalypse_DeviceActions_Repair"), player, onDeviceActionSelected, item, "Repair", actionTag, lockData);
	--repairLock.notAvailable = Kinkocalypse.ItemsController.CanRepairDevice(player, item, actionTag, lockData) == false;
	
	local weldLock = menu:addOption(getText("UI_TXT_Kinkocalypse_DeviceActions_Weld"), player, onDeviceActionSelected, item, "Weld", actionTag, lockData);
	weldLock.notAvailable = Kinkocalypse.ItemsController.CanWeldDevice(player, item, actionTag, lockData) == false;

	if Kinkocalypse.Configs.EnableModDebug then
		--menu:addOption("Get key", player, createDeviceKey, item, lockData);
	end
end

local function addDeviceGeneralSubMenu(menu, item, player, actionTag, objData)
	local breakMenu = menu:addOption(getText("UI_TXT_Kinkocalypse_DeviceActions_Break"), player, onDeviceActionSelected, item, "Break", actionTag, objData);
	breakMenu.notAvailable = Kinkocalypse.ItemsController.CanBreakDevice(player, item, actionTag, objData) == false;

	-- Repair is intentionally unavailable until it has proper tool/material costs.

	if objData.IsWelded then
		local unWeldMenu = menu:addOption(getText("UI_TXT_Kinkocalypse_DeviceActions_UnWeld"), player, onDeviceActionSelected, item, "UnWeld", actionTag, objData);
		unWeldMenu.notAvailable = Kinkocalypse.ItemsController.CanUnWeldDevice(player, item, actionTag, objData) == false;
	else
		local weldMenu = menu:addOption(getText("UI_TXT_Kinkocalypse_DeviceActions_Weld"), player, onDeviceActionSelected, item, "Weld", actionTag, objData);
		weldMenu.notAvailable = Kinkocalypse.ItemsController.CanWeldDevice(player, item, actionTag, objData) == false;
	end
end

local function OnFillInventoryObjectContextMenu(playerInfo, context, itemsInfo)
	local items = ISInventoryPane.getActualItems(itemsInfo);
	local player = getSpecificPlayer(playerInfo);
  
	for _, item in ipairs(items) do
		local deviceData = Kinkocalypse.ItemsController.GetDeviceData(item);
		if deviceData then
			local subMenu = ISContextMenu:getNew(context);
			context:addSubMenu(context:addOption(getText("UI_TXT_Kinkocalypse_DeviceActions_Header")), subMenu);
			addDeviceGeneralSubMenu(subMenu, item, player, "Device", deviceData);
			
			if deviceData.Locks then
				for i, lock in pairs(deviceData.Locks) do
					local lockMenu = ISContextMenu:getNew(subMenu);
					subMenu:addSubMenu(subMenu:addOption(getText("UI_TXT_Kinkocalypse_DeviceInfo_LockName").." ["..tostring(i).."]"), lockMenu);
					if lock then addLockSubMenu(lockMenu, item, player, "Lock", lock); end;
				end
			end
			
			if deviceData.GagData and deviceData.GagData.HasPlug and deviceData.GagData.IsPlugRemovable then
				local gagMenu = ISContextMenu:getNew(subMenu);
				subMenu:addSubMenu(subMenu:addOption(getText("UI_TXT_Kinkocalypse_DeviceActions_GagHeader")), gagMenu);
				
				if deviceData.GagData.IsPlugged then
					local unPlugMenu = gagMenu:addOption(getText("UI_TXT_Kinkocalypse_DeviceActions_UnPlugGag"), player, onDeviceActionSelected, item, "RemoveGagPlug", "Gag", deviceData.GagData);
					unPlugMenu.notAvailable = Kinkocalypse.ItemsController.CanUnPlugGagDevice(player, item, "Gag", deviceData.GagData) == false;
				else
					local plugMenu = gagMenu:addOption(getText("UI_TXT_Kinkocalypse_DeviceActions_PlugGag"), player, onDeviceActionSelected, item, "InsertGagPlug", "Gag", deviceData.GagData);
					plugMenu.notAvailable = Kinkocalypse.ItemsController.CanPlugGagDevice(player, item, "Gag", deviceData.GagData) == false;
				end
				
				addDeviceGeneralSubMenu(gagMenu, item, player, "Gag", deviceData.GagData);
				if deviceData.GagData.PlugLock then
					local gagLockMenu = ISContextMenu:getNew(gagMenu);
					gagMenu:addSubMenu(gagMenu:addOption(getText("UI_TXT_Kinkocalypse_DeviceInfo_LockName")), gagLockMenu);
					addLockSubMenu(gagLockMenu, item, player, "Gag", deviceData.GagData.PlugLock);
				end
			end
			
			if deviceData.AllowChains then
				local chainsMenu = ISContextMenu:getNew(subMenu);
				subMenu:addSubMenu(subMenu:addOption(getText("UI_TXT_Kinkocalypse_DeviceActions_ChainsHeader")), chainsMenu);
				
				if Kinkocalypse.ItemsController.CanChainDevice(player, item, "Chain", deviceData) then
					for i, v in ipairs(deviceData.ChainsSlots) do
						if v == "WorldChain" then
							chainsMenu:addOption(getText("UI_TXT_Kinkocalypse_DeviceActions_Chain_World"), player, onDeviceActionSelected, item, "Chain", "Chain", deviceData, v);
						elseif v == "WristChainFront" then
							chainsMenu:addOption(getText("UI_TXT_Kinkocalypse_DeviceActions_Chain_HandsForward"), player, onDeviceActionSelected, item, "Chain", "Chain", deviceData, v);
						elseif v == "WristChainBack" then
							chainsMenu:addOption(getText("UI_TXT_Kinkocalypse_DeviceActions_Chain_HandsBack"), player, onDeviceActionSelected, item, "Chain", "Chain", deviceData, v);
						elseif v == "AnkleChain" then
							chainsMenu:addOption(getText("UI_TXT_Kinkocalypse_DeviceActions_Chain_Legs"), player, onDeviceActionSelected, item, "Chain", "Chain", deviceData, v);
						elseif v == "AnkleChainTight" then
							chainsMenu:addOption(getText("UI_TXT_Kinkocalypse_DeviceActions_Chain_LegsTight"), player, onDeviceActionSelected, item, "Chain", "Chain", deviceData, v);
						elseif v == "ThighsChain" then
							chainsMenu:addOption(getText("UI_TXT_Kinkocalypse_ChainsInfo_ThighsChain"), player, onDeviceActionSelected, item, "Chain", "Chain", deviceData, v);
						end
					end
				end
				
				if deviceData.ChainsData then
					local unChainMenu = chainsMenu:addOption(getText("UI_TXT_Kinkocalypse_DeviceActions_UnChain"), player, onDeviceActionSelected, item, "UnChain", "Chain", deviceData.ChainsData);
					unChainMenu.notAvailable = Kinkocalypse.ItemsController.CanUnChainDevice(player, item, "Chain", deviceData.ChainsData) == false;
					
					addDeviceGeneralSubMenu(chainsMenu, item, player, "Chain", deviceData.ChainsData);
					if deviceData.ChainsData.ChainLock then
						local chainLockMenu = ISContextMenu:getNew(chainsMenu);
						chainsMenu:addSubMenu(chainsMenu:addOption(getText("UI_TXT_Kinkocalypse_DeviceInfo_LockName")), chainLockMenu);
						addLockSubMenu(chainLockMenu, item, player, "Chain", deviceData.ChainsData.ChainLock);
					end
				end
			end
		end
	end
end

Events.OnFillInventoryObjectContextMenu.Add(OnFillInventoryObjectContextMenu);
