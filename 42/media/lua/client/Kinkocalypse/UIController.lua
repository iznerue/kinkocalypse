require("ISUI/ISToolTipInv");
require("Kinkocalypse/Data/Constants");
require("Kinkocalypse/Data/ClassDefinitions");
require("Kinkocalypse/Data/Restrictions");
require("Kinkocalypse/ModConfigs");

require("Kinkocalypse/Utils");
require("Kinkocalypse/LocksController");
require("Kinkocalypse/ItemsController");

Kinkocalypse = Kinkocalypse or {};
Kinkocalypse.UIController = Kinkocalypse.UIController or {};
Kinkocalypse.Hooks = Kinkocalypse.Hooks or {};
Kinkocalypse.Hooks.ISToolTipInv = Kinkocalypse.Hooks.ISToolTipInv or {};

local UIController = Kinkocalypse.UIController;

local function IsObjHasCondition(objData)
	return Kinkocalypse.IsObjClassValid(objData, Kinkocalypse.ClassDefinitions.LockClassType) or
		Kinkocalypse.IsObjClassValid(objData, Kinkocalypse.ClassDefinitions.DeviceClassType) or
		Kinkocalypse.IsObjClassValid(objData, Kinkocalypse.ClassDefinitions.GagDataClassType) or
		Kinkocalypse.IsObjClassValid(objData, Kinkocalypse.ClassDefinitions.ChainDataClassType);
end

local function IsObjHasKeyIdLine(objData)
	return Kinkocalypse.IsObjClassValid(objData, Kinkocalypse.ClassDefinitions.LockClassType) or
		Kinkocalypse.IsObjClassValid(objData, Kinkocalypse.ClassDefinitions.KeyClassType);
end

local function GetObjConditionLine(objData)
	if not IsObjHasCondition(objData) then return nil; end
	local text = "";
	text = getText("UI_TXT_Kinkocalypse_DeviceInfo_Condition");
	text = text..string.format("%.2f / %.2f", objData.Durability, objData.DurabilityMax);
	
	if objData.Sturdiness then
		text = text.." (";
		local sturdinessLevel = tonumber(objData.Sturdiness) or 0;
		local sturdinessIndex;

		if sturdinessLevel >= 100 then sturdinessIndex = 10;
		elseif sturdinessLevel <= 0 then sturdinessIndex = 0;
		else sturdinessIndex = math.floor(sturdinessLevel / 10); end
		
		sturdinessIndex = math.max(0, math.min(sturdinessIndex, 10));
		text = text..getText("UI_TXT_Kinkocalypse_Sturdiness_"..tostring(sturdinessIndex));
		if Kinkocalypse.Configs.ShowLocksExtraInfo then
			-- InventoryItem treats tooltip text as a format string in Build 42.
			text = text.." - "..tostring(sturdinessLevel).."%%";
		end
		text = text..")";
	end
	return text;
end

local function GetObjKeyIdLine(objData)
	if not IsObjHasKeyIdLine(objData) then return nil; end
	local text = getText("UI_TXT_Kinkocalypse_DeviceInfo_KeyId");

	if type(objData.KeyId) ~= "number" or objData.KeyId < 1 then
		text = text..getText("UI_TXT_Kinkocalypse_DeviceInfo_NoKey");
	elseif objData.KeyId >= Kinkocalypse.Constants.MaxKeyId then
		text = text.."#"..tostring(objData.KeyId);
	else text = text.."#"..Kinkocalypse.NumberToString(objData.KeyId, 5); end
	
	return text;
end

local function GetObjStateTags(objData)
	if not objData then return nil; end
	local text = "";
	
	if objData.IsWelded then text = Kinkocalypse.AddTagToText(text, getText("UI_TXT_Kinkocalypse_DeviceInfo_Welded"), "|"); end
	if objData.IsBroken then text = Kinkocalypse.AddTagToText(text, getText("UI_TXT_Kinkocalypse_DeviceInfo_Broken"), "|"); end
	if objData.IsJammed then text = Kinkocalypse.AddTagToText(text, getText("UI_TXT_Kinkocalypse_DeviceInfo_Jammed"), "|"); end
	if objData.IsSelfLock then text = Kinkocalypse.AddTagToText(text, getText("UI_TXT_Kinkocalypse_DeviceInfo_LockStateSelfLockable"), "|"); end

	if text == "" then text = getText("UI_TXT_Kinkocalypse_DeviceInfo_Ok"); end	
	return text;
end

local function CreateSectionText(text) return "   [ "..text.." ]   "; end


-- get bondge key info
function UIController.GetBondageKeyInfo(item, keyData)
	local text = "";
	if not item then return text; end

	keyData = keyData or Kinkocalypse.LocksController.GetKeyData(item);
	if keyData and Kinkocalypse.IsObjClassValid(keyData, Kinkocalypse.ClassDefinitions.KeyClassType) then
		text = GetObjKeyIdLine(keyData);
		if keyData.IsBroken then
			text = text.." ("..getText("UI_TXT_Kinkocalypse_DeviceInfo_Broken")..")";
		end
	end
	return text;
end

-- get lock info
function UIController.GetDeviceLockInfo(lockData, name)
	local text = "";
	if Kinkocalypse.IsObjClassValid(lockData, Kinkocalypse.ClassDefinitions.LockClassType) then
		local line_name, line_level, line_keyId, line_state, line_conditions;
		
		-- create name/header line
		line_name = getText("UI_TXT_Kinkocalypse_DeviceInfo_LockName");
		if name then line_name = line_name.." - "..tostring(name); end
		
		-- create lock level line 
		line_level = getText("UI_TXT_Kinkocalypse_DeviceInfo_LockLevel");
		local lockLevel = tonumber(lockData.LockLevel) or 0;
		local lockLevelIndex;

		if lockLevel >= 150 then lockLevelIndex = 10;
		elseif lockLevel <= 0 then lockLevelIndex = 0;
		else lockLevelIndex = math.floor(lockLevel / 15); end
		
		lockLevelIndex = math.max(0, math.min(lockLevelIndex, 10));
		line_level = line_level..getText("UI_TXT_Kinkocalypse_LockDifficulty_"..tostring(lockLevelIndex));
		if Kinkocalypse.Configs.ShowLocksExtraInfo then
			line_level = line_level.." ("..tostring(lockLevel)..")";
		end
		
		-- create key line
		line_keyId = GetObjKeyIdLine(lockData).." | ";
		if lockData.IsOpen == true then line_keyId = line_keyId..getText("UI_TXT_Kinkocalypse_DeviceInfo_LockStateOpen");
		else line_keyId = line_keyId..getText("UI_TXT_Kinkocalypse_DeviceInfo_LockStateClosed"); end
		
		-- create condition line
		line_conditions = GetObjConditionLine(lockData);
		
		-- create tags line
		line_state = GetObjStateTags(lockData);
		line_state = "["..line_state.."]";
		
		-- build info
		text = line_name;
		text = Kinkocalypse.AddLineToText(text, line_level);
		text = Kinkocalypse.AddLineToText(text, line_keyId);
		text = Kinkocalypse.AddLineToText(text, line_conditions);
		text = Kinkocalypse.AddLineToText(text, line_state);
	end
	return text;
end

-- get locks info
function UIController.GetDeviceLocksInfo(item, deviceData)
	local text = "";
	deviceData = deviceData or Kinkocalypse.ItemsController.GetDeviceData(item);
	local locksCount = Kinkocalypse.ItemsController.GetLocksCount(item, deviceData);
	if locksCount <= 0 then return text; end
	
	text = "   < "..getText("UI_TXT_Kinkocalypse_DeviceInfo_LockSection").." ["..tostring(locksCount).."]   > ";
	for i, lock in pairs(deviceData.Locks) do
		local infoLine = UIController.GetDeviceLockInfo(lock, tostring(i));
		text = Kinkocalypse.AddLineToText(text, infoLine);
		text = Kinkocalypse.AddLineToText(text, " ");
	end	
	return text;
end

-- get generic bondage info
function UIController.GetDeviceInfo(item, deviceData)
	local text = "";
	if not item then return text; end

	deviceData = deviceData or Kinkocalypse.ItemsController.GetDeviceData(item);
	if not deviceData then return text; end
	
	local line_header, line_locks, line_conditions, line_states, line_gender, line_wear, line_gag, line_chains, line_chainsSlots, line_vibrator;
	
	-- create generic info
	line_conditions = GetObjConditionLine(deviceData);
	line_locks = UIController.GetDeviceLocksInfo(item, deviceData);	
	line_states = GetObjStateTags(deviceData);
	
	if deviceData.RequiredGender == Kinkocalypse.Constants.Gender_Female then 
		line_gender = getText("UI_TXT_Kinkocalypse_DeviceInfo_GenderRequired")..getText("UI_TXT_Kinkocalypse_DeviceInfo_GenderFemale");
	elseif deviceData.RequiredGender == Kinkocalypse.Constants.Gender_Male then 
		line_gender = getText("UI_TXT_Kinkocalypse_DeviceInfo_GenderRequired")..getText("UI_TXT_Kinkocalypse_DeviceInfo_GenderMale");
	end
	
	line_header = getText("UI_TXT_Kinkocalypse_DeviceInfo_DeviceSection");
	if deviceData.IsEquiped then 
		line_header = line_header.." | "..getText("UI_TXT_Kinkocalypse_DeviceInfo_Equiped");
		line_wear = getText("UI_TXT_Kinkocalypse_DeviceInfo_EquipedTime")..Kinkocalypse.NumberToDate(deviceData.WearTime);
	end
	
	line_chainsSlots = "";
	for i, chainSlot in pairs(deviceData.ChainsSlots) do
		local chainSlotTmpLine = getText("UI_TXT_Kinkocalypse_DeviceInfo_ChainSlot_"..chainSlot);
		if deviceData.ChainsData and deviceData.ChainsData.ChainsSlot == chainSlot then
			chainSlotTmpLine = "<"..chainSlotTmpLine..">";
		end
		line_chainsSlots = Kinkocalypse.AddTagToText(line_chainsSlots, chainSlotTmpLine);
	end	
	
	-- creatre gag info
	if deviceData.GagData then
		line_gag = CreateSectionText(getText("UI_TXT_Kinkocalypse_DeviceInfo_GagSection"));
		
		local plugStateLine = getText("UI_TXT_Kinkocalypse_DeviceInfo_GagState");
		if deviceData.GagData.IsPlugged then plugStateLine = plugStateLine..getText("UI_TXT_Kinkocalypse_DeviceInfo_GagState_Inserted");
		else plugStateLine = plugStateLine..getText("UI_TXT_Kinkocalypse_DeviceInfo_GagState_Removed"); end
		line_gag = Kinkocalypse.AddLineToText(line_gag, plugStateLine);
		
		if deviceData.GagData.HasPlug then
			line_gag = Kinkocalypse.AddLineToText(line_gag, GetObjConditionLine(deviceData.GagData));
			line_gag = Kinkocalypse.AddLineToText(line_gag, "["..GetObjStateTags(deviceData.GagData).."]");
			
			if deviceData.GagData.PlugLock then
				line_gag = Kinkocalypse.AddLineToText(line_gag, "");
				local plugLockLine = UIController.GetDeviceLockInfo(deviceData.GagData.PlugLock, getText("UI_TXT_Kinkocalypse_DeviceInfo_GagSection"));
				line_gag = Kinkocalypse.AddLineToText(line_gag, plugLockLine);
			end
		end
	end
	
	-- create chains info
	if deviceData.ChainsData then
		line_chains = CreateSectionText(getText("UI_TXT_Kinkocalypse_DeviceInfo_ChainsSection"));
		line_chains = Kinkocalypse.AddLineToText(line_chains, GetObjConditionLine(deviceData.ChainsData));
		line_chains = Kinkocalypse.AddLineToText(line_chains, GetObjStateTags(deviceData.ChainsData));
		
		if deviceData.ChainsData.ChainLock then
			line_chains = Kinkocalypse.AddLineToText(line_chains, "");
			local chainsLockLine = UIController.GetDeviceLockInfo(deviceData.ChainsData.ChainLock, getText("UI_TXT_Kinkocalypse_DeviceInfo_ChainsSection"));
			line_chains = Kinkocalypse.AddLineToText(line_chains, chainsLockLine);
		end
	end
	
	-- create vibration info
	if deviceData.VibrationData then
		local vibratorStatusLine = getText("UI_TXT_Kinkocalypse_DeviceInfo_VibratorIsOn");
		if deviceData.VibrationData.IsVibrating then
			vibratorStatusLine = vibratorStatusLine..getText("UI_TXT_Kinkocalypse_Yes");
			vibratorStatusLine = Kinkocalypse.AddLineToText(vibratorStatusLine, 
				getText("UI_TXT_Kinkocalypse_DeviceInfo_VibratorPower")..string.format("%.2f", deviceData.VibrationData.CurrentVibratuionPower));
		else vibratorStatusLine = vibratorStatusLine..getText("UI_TXT_Kinkocalypse_No"); end
		
		line_vibrator = CreateSectionText(getText("UI_TXT_Kinkocalypse_DeviceInfo_VibratorSection"));
		line_vibrator = Kinkocalypse.AddLineToText(line_vibrator, vibratorStatusLine);
	end
	
	
	line_states = "["..line_states.."]";
	line_header = CreateSectionText(line_header);
	if line_locks == "" then line_locks = nil; end
	if line_chainsSlots == "" then line_chainsSlots = nil; end
	
	-- build result
	text = Kinkocalypse.AddLineToText(text, line_header);
	text = Kinkocalypse.AddLineToText(text, line_conditions);
	if line_gender then text = Kinkocalypse.AddLineToText(text, line_gender); end
	if line_chainsSlots then text = Kinkocalypse.AddLineToText(text, line_chainsSlots); end
	if line_wear then text = Kinkocalypse.AddLineToText(text, line_wear); end
	text = Kinkocalypse.AddLineToText(text, line_states);
	
	if line_locks then
		text = Kinkocalypse.AddLineToText(text, "");
		text = Kinkocalypse.AddLineToText(text, line_locks);
	end
	
	if line_gag then text = Kinkocalypse.AddLineToText(text, line_gag); end
	if line_chains then text = Kinkocalypse.AddLineToText(text, line_chains); end
	if line_vibrator then text = Kinkocalypse.AddLineToText(text, line_vibrator); end
	
	return text;
end

function UIController.GetDebugInfo()
	local text = "";
	local player = getPlayer();
	local kinkData = Kinkocalypse.PlayerController.GetPlayerModData(player);
	if not kinkData then return "KinkData is null?!"; end;
	
	text = Kinkocalypse.AddLineToText(text, "EquippedItems ("..tostring(kinkData.EquippedItemsCount).."):");
	for indx, itemData in pairs(kinkData.EquippedItems) do
		text = Kinkocalypse.AddLineToText(text, itemData.ItemId);
	end
	text = Kinkocalypse.AddLineToText(text, "");
	
	text = Kinkocalypse.AddLineToText(text, "Restrictions:");
	for restrictionId, restriction in pairs(kinkData.Restrictions) do
		text = Kinkocalypse.AddLineToText(text, restriction.Id);
	end
	text = Kinkocalypse.AddLineToText(text, "");
	
	text = Kinkocalypse.AddLineToText(text, "Item effects:");
	text = Kinkocalypse.AddLineToText(text, "MoveSpeed: "..tostring(kinkData.Effects.MoveSpeed));
	text = Kinkocalypse.AddLineToText(text, "ActionSpeed: "..tostring(kinkData.Effects.ActionSpeed));
	text = Kinkocalypse.AddLineToText(text, "DropWeaponChance: "..tostring(kinkData.Effects.DropWeaponChance));
	text = Kinkocalypse.AddLineToText(text, "TripChance: "..tostring(kinkData.Effects.TripChance));
	text = Kinkocalypse.AddLineToText(text, "CombatSpeed: "..tostring(kinkData.Effects.CombatSpeed));
	text = Kinkocalypse.AddLineToText(text, "Stamina: "..tostring(kinkData.Effects.Stamina));
	text = Kinkocalypse.AddLineToText(text, "Comfort: "..tostring(kinkData.Effects.Comfort));
	text = Kinkocalypse.AddLineToText(text, "Arousal: "..tostring(kinkData.Effects.Arousal));
	text = Kinkocalypse.AddLineToText(text, "MoveNoise: "..tostring(kinkData.Effects.MoveNoise));
	text = Kinkocalypse.AddLineToText(text, "StaticNoise: "..tostring(kinkData.Effects.StaticNoise));
	text = Kinkocalypse.AddLineToText(text, "WeightMod: "..tostring(kinkData.Effects.WeightMod));
	text = Kinkocalypse.AddLineToText(text, "Pain: "..tostring(kinkData.Effects.Pain));
	text = Kinkocalypse.AddLineToText(text, "");
	
	text = Kinkocalypse.AddLineToText(text, "Player stats:");
	text = Kinkocalypse.AddLineToText(text, "CurrentArousal: "..tostring(kinkData.CurrentArousal));	
	text = Kinkocalypse.AddLineToText(text, "CurrentMoveSpeedMult: "..tostring(kinkData.CurrentMoveSpeedMult));
	text = Kinkocalypse.AddLineToText(text, "CurrentActionSpeedMult: "..tostring(kinkData.CurrentActionSpeedMult));
	text = Kinkocalypse.AddLineToText(text, "");
	text = Kinkocalypse.AddLineToText(text, "WorldPos:");	
	text = Kinkocalypse.AddLineToText(text, "X="..tostring(kinkData.WorldPos.x));
	text = Kinkocalypse.AddLineToText(text, "Y="..tostring(kinkData.WorldPos.y));
	text = Kinkocalypse.AddLineToText(text, "Z="..tostring(kinkData.WorldPos.z));
	text = Kinkocalypse.AddLineToText(text, "");
	
	return text;
end

function UIController.GetItemToolTipInv(item)
	local text = "";
	if not item then return text; end
	
	local itemType = item:getFullType();
	if itemType == "Kinkocalypse.RestrictionsMasterKey" and Kinkocalypse.Configs.EnableModDebug then
		text = UIController.GetDebugInfo();
	elseif itemType == "Kinkocalypse.RestrictionsKey" then
		local keydata = Kinkocalypse.LocksController.GetKeyData(item);
		text = UIController.GetBondageKeyInfo(item, keyData);
	elseif Kinkocalypse.ItemsController.IsBondageItem(item) then
		local deviceData = Kinkocalypse.ItemsController.GetDeviceData(item);
		text = UIController.GetDeviceInfo(item, deviceData);
	end
	return text;
end

----------------------------------------------------
-- 						Hooks					  --
----------------------------------------------------

local function RenderToolTipInv(self)
	if not self.item then
		print("KinkDbg: ", "RenderToolTipInv, item seems nil!?");
	end
	
	local text = UIController.GetItemToolTipInv(self.item);
	if text and type(text) == "string" and text ~= "" then
		self.item:setTooltip(text);
	end
	Kinkocalypse.Hooks.ISToolTipInv.OriginalRender(self);
end

function UIController.InitializeUi()
	if Kinkocalypse.Hooks.ISToolTipInv and Kinkocalypse.Hooks.ISToolTipInv.OriginalRender then
        return;
    end
    Kinkocalypse.Hooks.ISToolTipInv = Kinkocalypse.Hooks.ISToolTipInv or {};
    Kinkocalypse.Hooks.ISToolTipInv.OriginalRender = ISToolTipInv.render;
    ISToolTipInv.render = RenderToolTipInv;
end

return UIController;
