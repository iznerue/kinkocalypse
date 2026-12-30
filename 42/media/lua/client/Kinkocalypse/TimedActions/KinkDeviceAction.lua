require("Kinkocalypse/Data/Constants");
require("Kinkocalypse/Data/ClassDefinitions");
require("Kinkocalypse/Data/Restrictions");
require("Kinkocalypse/ModConfigs");
require("Kinkocalypse/Utils");
require("Kinkocalypse/LocksController");
require("Kinkocalypse/ItemsController");
require("TimedActions/ISBaseTimedAction");
require("TimedActions/ISWearClothing");

KinkDeviceAction = ISBaseTimedAction:derive("KinkDeviceAction");

local function ValidateDeviceAction(self)
    local vehicle = self.character:getVehicle();
	local result = nil;
    if vehicle and vehicle:isDriver(self.character) then return false; end
	
	self.kinkData = self.kinkData or Kinkocalypse.PlayerController.GetPlayerModData(self.character);
	self.kinkDeviceData = self.kinkDeviceData or Kinkocalypse.ItemsController.GetDeviceData(self.item);
	
	if not self.kinkDeviceActionTag or self.kinkDeviceActionTag == "" then
		print("KinkDbg: KinkDeviceAction:isValid() - Bugged device action. Type: '"..self.kinkDeviceActionType.."' Tag: '"..self.kinkDeviceActionTag.."'");
		return false;
	end
	if not self.kinkDeviceActionType or self.kinkDeviceActionType == "" then
		print("KinkDbg: KinkDeviceAction:isValid() - Bugged device action. Type: '"..self.kinkDeviceActionType.."' Tag: '"..self.kinkDeviceActionTag.."'");
		return false;
	end
	
	local isTagValid = false;
	for i, tag in pairs(self.kinkDeviceActionData.Tags) do
		if tag == self.kinkDeviceActionTag then 
			isTagValid = true;
			break;
		end
	end
	if not isTagValid then
		print("KinkDbg: KinkDeviceAction:isValid() - Tag is not supported by action. Type: '"..self.kinkDeviceActionType.."' Tag: '"..self.kinkDeviceActionTag.."'");
		return false;
	end
	
	-- check if cpecific item covered by others
	if (self.kinkDeviceData.CheckNipplesBlock and self.kinkData.IsNipplesBlocked) or 
		(self.kinkDeviceData.CheckGenitailsBlock and self.kinkData.IsGenitailsBlocked) then
		Kinkocalypse.SayQuiet(self.character, getText("UI_TXT_Kinkocalypse_EquipReason_DeviceCoveredByOtherDevice"), self.kinkData);
		return false;
	end
	
	-- check by action
	if self.kinkDeviceActionType == "Break" then
		result = Kinkocalypse.ItemsController.CanBreakDevice(self.character, self.item, self.kinkDeviceActionTag, self.kinkDeviceTarget);
	elseif self.kinkDeviceActionType == "Repair" then
		result = Kinkocalypse.ItemsController.CanRepairDevice(self.character, self.item, self.kinkDeviceActionTag, self.kinkDeviceTarget);	
	elseif self.kinkDeviceActionType == "Weld" then
		result = Kinkocalypse.ItemsController.CanWeldDevice(self.character, self.item, self.kinkDeviceActionTag, self.kinkDeviceTarget);
	elseif self.kinkDeviceActionType == "UnWeld" then
		result = Kinkocalypse.ItemsController.CanUnWeldDevice(self.character, self.item, self.kinkDeviceActionTag, self.kinkDeviceTarget);
	elseif self.kinkDeviceActionType == "Lock" then
		result = Kinkocalypse.ItemsController.CanLockDevice(self.character, self.item, self.kinkDeviceActionTag, self.kinkDeviceTarget);
	elseif self.kinkDeviceActionType == "UnLock" then
		result = Kinkocalypse.ItemsController.CanUnlockDevice(self.character, self.item, self.kinkDeviceActionTag, self.kinkDeviceTarget);
	elseif self.kinkDeviceActionType == "LockPick" then
		result = Kinkocalypse.ItemsController.CanPickLockDevice(self.character, self.item, self.kinkDeviceActionTag, self.kinkDeviceTarget);
	elseif self.kinkDeviceActionType == "InsertGagPlug" then
		result = Kinkocalypse.ItemsController.CanPlugGagDevice(self.character, self.item, self.kinkDeviceActionTag, self.kinkDeviceTarget);
	elseif self.kinkDeviceActionType == "RemoveGagPlug" then
		result = Kinkocalypse.ItemsController.CanUnPlugGagDevice(self.character, self.item, self.kinkDeviceActionTag, self.kinkDeviceTarget);
	elseif self.kinkDeviceActionType == "Chain" then
		result = Kinkocalypse.ItemsController.CanChainDevice(self.character, self.item, self.kinkDeviceActionTag, self.kinkDeviceTarget);
	elseif self.kinkDeviceActionType == "UnChain" then
		result = Kinkocalypse.ItemsController.CanUnChainDevice(self.character, self.item, self.kinkDeviceActionTag, self.kinkDeviceTarget);
	end

	-- final result
	if result == false then
		Kinkocalypse.DoImposibleComment(self.character, self.kinkData);
		return result;
	elseif result == true then return result; end

	print("KinkDbg: Invalid kinkDeviceActionType? Type: '"..self.kinkDeviceActionType.."' Tag: '"..self.kinkDeviceActionTag.."'");
	return (result ~= nil) and result or true;
end

function KinkDeviceAction:isValidStart()
	return ValidateDeviceAction(self);
end

-- Build 42 calls isValid continuously while the action runs. The full tool and
-- device validation belongs at the start and completion boundaries.
function KinkDeviceAction:isValid()
	return self.character ~= nil and self.item ~= nil;
end

local function isAlreadyEquipped(player, item)
	if item and player and item:getCategory() == "Clothing" and item:getBodyLocation() ~= "" then
		return player:getWornItem(item:getBodyLocation()) == item;
	end
	return false;
end

function KinkDeviceAction:start()
	self.item:setJobType(self.kinkDeviceActionType..' '..self.item:getDisplayName());
	self.item:setJobDelta(0.0);
	self:setActionAnim("WearClothing");
	
	if self.item:IsClothing() and isAlreadyEquipped(self.character ,self.item) then
		local meta = Kinkocalypse.GetBodyLocationMeta(self.item:getBodyLocation());
		local anim = (meta and meta.Animation) or "";
		self:setAnimVariable("WearClothingLocation", anim);
	else
		self:setAnimVariable("WearClothingLocation", "");
	end
end

function KinkDeviceAction:stop()
    self.item:setJobDelta(0.0);
    ISBaseTimedAction.stop(self);
end

function KinkDeviceAction:update()
	local enduranceMult = 1.0;
	if self.kinkData.VibrationData.IsVibrating then enduranceMult = enduranceMult + 0.15; end
	if self.kinkData.Restrictions["BlockBreath"] then enduranceMult = enduranceMult + 0.1; end
	if self.kinkData.Restrictions["BlockHandsBack"] then enduranceMult = enduranceMult + 0.5; end
	if self.kinkData.Restrictions["BlockHands"] then enduranceMult = enduranceMult + 0.5; end
	if self.kinkData.Restrictions["BlockHandsForward"] then enduranceMult = enduranceMult + 0.25; end
	
	local enduranceDelta = (self.kinkData.Effects.Stamina * 1.5) * enduranceMult;
	self.character:getStats():add(CharacterStat.ENDURANCE, enduranceDelta);
end

function KinkDeviceAction:complete()
	if not ValidateDeviceAction(self) then return false; end

	if self.kinkDeviceActionType == "Break" then
		Kinkocalypse.ItemsController.DamageDevice(self.character, self.item, self.kinkDeviceActionTag, self.kinkDeviceTarget);
	elseif self.kinkDeviceActionType == "Repair" then
		Kinkocalypse.ItemsController.RepairDevice(self.character, self.item, self.kinkDeviceActionTag, self.kinkDeviceTarget);
	elseif self.kinkDeviceActionType == "Weld" then
		Kinkocalypse.ItemsController.WeldDevice(self.character, self.item, self.kinkDeviceActionTag, self.kinkDeviceTarget);
	elseif self.kinkDeviceActionType == "UnWeld" then
		Kinkocalypse.ItemsController.UnWeldDevice(self.character, self.item, self.kinkDeviceActionTag, self.kinkDeviceTarget);
	elseif self.kinkDeviceActionType == "Lock" then
		Kinkocalypse.ItemsController.LockDevice(self.character, self.item, self.kinkDeviceActionTag, self.kinkDeviceTarget);
	elseif self.kinkDeviceActionType == "UnLock" then
		Kinkocalypse.ItemsController.UnLockDevice(self.character, self.item, self.kinkDeviceActionTag, self.kinkDeviceTarget);
	elseif self.kinkDeviceActionType == "LockPick" then
		Kinkocalypse.ItemsController.PickLockDevice(self.character, self.item, self.kinkDeviceActionTag, self.kinkDeviceTarget);
	elseif self.kinkDeviceActionType == "InsertGagPlug" then
		Kinkocalypse.ItemsController.InsertGagPlugDevice(self.character, self.item, self.kinkDeviceActionTag, self.kinkDeviceTarget);
	elseif self.kinkDeviceActionType == "RemoveGagPlug" then
		Kinkocalypse.ItemsController.RemoveGagPlugDevice(self.character, self.item, self.kinkDeviceActionTag, self.kinkDeviceTarget);
	elseif self.kinkDeviceActionType == "Chain" then
		Kinkocalypse.ItemsController.ChainDevice(self.character, self.item, self.kinkDeviceActionTag, self.kinkDeviceTarget, self.chainSlot);
	elseif self.kinkDeviceActionType == "UnChain" then
		Kinkocalypse.ItemsController.UnChainDevice(self.character, self.item, self.kinkDeviceActionTag, self.kinkDeviceTarget);
	end
	return true;
end

function KinkDeviceAction:perform()
    self.item:setJobDelta(0.0);

	ISBaseTimedAction.perform(self);
end

function KinkDeviceAction:new(character, item, kinkDeviceActionType, kinkDeviceActionTag, kinkDeviceTarget, chainSlot)
	local o = ISBaseTimedAction.new(self, character);
	o.item = item;
	o.stopOnWalk = true;
	o.stopOnRun = true;
	o.fromHotbar = true;
	
	o.kinkDeviceActionType = kinkDeviceActionType;
	o.kinkDeviceActionTag = kinkDeviceActionTag;
	o.kinkDeviceTarget = kinkDeviceTarget;
	o.chainSlot = chainSlot;
	
	o.kinkDeviceActionTagMeta = Kinkocalypse.Constants.KinkDeviceActionMetaTags[kinkDeviceActionTag];
	o.kinkData = Kinkocalypse.PlayerController.GetPlayerModData(character);
	o.kinkDeviceData = Kinkocalypse.ItemsController.GetDeviceData(item);
	o.kinkDeviceActionData = Kinkocalypse.Constants.KinkDeviceActionMeta[kinkDeviceActionType];
	
	o.maxTime = (o.kinkDeviceActionData and o.kinkDeviceActionData.Time) or 60;
	if o.kinkDeviceActionTagMeta then 
		o.maxTime = o.maxTime * o.kinkDeviceActionTagMeta.TimeMult;
	end
	return o;
end
