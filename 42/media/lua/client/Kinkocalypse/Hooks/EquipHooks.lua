require("Kinkocalypse/Data/TimedActions");
require("Kinkocalypse/VoiceApi");
require("Kinkocalypse/ItemsController");
require("TimedActions/ISBaseTimedAction");
require("TimedActions/ISWearClothing");
require("TimedActions/ISUnequipAction");
require("TimedActions/ISEquipWeaponAction");
require("TimedActions/ISInventoryTransferAction");

Kinkocalypse = Kinkocalypse or {};
Kinkocalypse.Hooks = Kinkocalypse.Hooks or {};
Kinkocalypse.Hooks.ISWearClothing = Kinkocalypse.Hooks.ISWearClothing or {};
Kinkocalypse.Hooks.ISUnequipAction = Kinkocalypse.Hooks.ISUnequipAction or {};
Kinkocalypse.Hooks.ISInventoryTransferAction = Kinkocalypse.Hooks.ISInventoryTransferAction or {};

function Kinkocalypse.Hooks.ISWearClothing.isValid(self)
	--print("KinkDbg: Call hook 'ISWearClothing.isValid'".." Item: "..self.item:getFullType());
	self.kinkData = self.kinkData or Kinkocalypse.PlayerController.GetPlayerModData(self.character);
	self.actionKinkMeta = self.actionKinkMeta or Kinkocalypse.TimedActionsMeta[self.Type];

	local isContainer = instanceof(self.item, "InventoryContainer") and self.item:canBeEquipped() ~= "";
	local isClothing = self.item:getCategory() == "Clothing" and self.item:getBodyLocation() ~= "";
	self.kinkHookRequired = isClothing and not isContainer;	
	self.kinkComment = self.kinkComment or false;
	
	if self.kinkHookRequired then
		local canEquip, text = Kinkocalypse.ItemsController.CanEquipItem(self.item, self.character, self.kinkData);
		if not canEquip then
			--print("KinkDbg: Call hook 'ISWearClothing.perform' can't equip".." Item: "..self.item:getFullType());
			if not self.kinkComment then
				self.kinkComment = true;
				Kinkocalypse.SayQuiet(self.character, getText("UI_TXT_Kinkocalypse_EquipImpossible").."["..text.."]", self.kinkData);
			end
			ISBaseTimedAction.perform(self);
			return false;
		end
	end
	if isContainer then
		if self.kinkData.Restrictions["BlockHandsBack"] then
			if not self.kinkComment then
				self.kinkComment = true;
				Kinkocalypse.DoTiedHandsComent(self.character, self.kinkData, true);
			end
			ISBaseTimedAction.perform(self);
			return false;
		end
		if self.kinkData.Restrictions["BlockHandsForward"] then
			if not self.kinkComment then
				self.kinkComment = true;
				Kinkocalypse.DoTiedHandsComent(self.character, self.kinkData, false);
			end
			ISBaseTimedAction.perform(self);
			return false;
		end
	end
	
	--print("KinkDbg: Call hook 'ISWearClothing.isValid' return default!?".." Item: "..self.item:getFullType());
	return Kinkocalypse.TimedActionsMeta["ISWearClothing"].OriginalHandlers.isValid(self);
end

function Kinkocalypse.Hooks.ISWearClothing.perform(self)
	Kinkocalypse.TimedActionsMeta["ISWearClothing"].OriginalHandlers.perform(self);
end

function Kinkocalypse.Hooks.ISWearClothing.complete(self)
	if not self.item then return false; end
	local isContainer = instanceof(self.item, "InventoryContainer") and self.item:canBeEquipped() ~= "";
	local isClothing = self.item:getCategory() == "Clothing" and self.item:getBodyLocation() ~= "";
	if isContainer or not isClothing then
		return Kinkocalypse.TimedActionsMeta["ISWearClothing"].OriginalHandlers.complete(self);
	end
	if self:isAlreadyEquipped(self.item) then return false; end

	self.kinkData = self.kinkData or Kinkocalypse.PlayerController.GetPlayerModData(self.character);
	local canEquip = Kinkocalypse.ItemsController.CanEquipItem(self.item, self.character, self.kinkData);
	if not canEquip then return false; end
	Kinkocalypse.ItemsController.EquipItem(self.item, self.character, self.kinkData, false);
	return self.character:getWornItem(self.item:getBodyLocation()) == self.item;
end


local function CanStartUnequip(self)
	if not self.item or not self.character then return false; end
	self.kinkData = self.kinkData or Kinkocalypse.PlayerController.GetPlayerModData(self.character);
	self.actionKinkMeta = self.actionKinkMeta or Kinkocalypse.TimedActionsMeta[self.Type];
	self.kinkComment = self.kinkComment or false;

	-- CanUnEquipItem already treats missing restriction keys as inactive, so
	-- ordinary equipment follows this path and is delegated to vanilla below.
	local canUnequip, text = Kinkocalypse.ItemsController.CanUnEquipItem(self.item, self.character, self.kinkData);
	if not canUnequip then
		if not self.kinkComment then
			self.kinkComment = true;
			Kinkocalypse.SayQuiet(self.character, getText("UI_TXT_Kinkocalypse_UnEquipImpossible").."["..text.."]", self.kinkData);
		end
		return false;
	end
	return true;
end

function Kinkocalypse.Hooks.ISUnequipAction.isValidStart(self)
	if not CanStartUnequip(self) then return false; end
	local original = Kinkocalypse.TimedActionsMeta["ISUnequipAction"].OriginalHandlers.isValidStart;
	if original then return original(self); end
	return true;
end

function Kinkocalypse.Hooks.ISUnequipAction.isValid(self)
	--print("KinkDbg: Call hook 'ISUnequipAction.isValid'".." Item: "..self.item:getFullType());
	if not CanStartUnequip(self) then return false; end
	return Kinkocalypse.TimedActionsMeta["ISUnequipAction"].OriginalHandlers.isValid(self);
end

function Kinkocalypse.Hooks.ISUnequipAction.perform(self)
	Kinkocalypse.TimedActionsMeta["ISUnequipAction"].OriginalHandlers.perform(self);
end

function Kinkocalypse.Hooks.ISUnequipAction.complete(self)
	if not CanStartUnequip(self) then return false; end
	if Kinkocalypse.ItemsController.UnequipItem(self.item, self.character, self.kinkData) ~= true then return false; end
	return Kinkocalypse.TimedActionsMeta["ISUnequipAction"].OriginalHandlers.complete(self);
end

function Kinkocalypse.Hooks.ISInventoryTransferAction.isValid(self)
	--print("KinkDbg: Call hook 'ISInventoryTransferAction.isValid'");
	self.kinkData = self.kinkData or Kinkocalypse.PlayerController.GetPlayerModData(self.character);
	self.actionKinkMeta = self.actionKinkMeta or Kinkocalypse.TimedActionsMeta[self.Type];
	self.kinkComment = self.kinkComment or false;
	
	if self.character:isEquipped(self.item) then
		local canUnequip, text = Kinkocalypse.ItemsController.CanUnEquipItem(self.item, self.character, self.kinkData);
		if not canUnequip then
			if not self.kinkComment then
				self.kinkComment = true;
				Kinkocalypse.SayQuiet(self.character, getText("UI_TXT_Kinkocalypse_UnEquipImpossible").."["..text.."]", self.kinkData);
			end
			return false;
		end
		local slotItem = self.character:getWornItem(self.item:getBodyLocation());
		if slotItem then
			canUnequip, text = Kinkocalypse.ItemsController.CanUnEquipItem(slotItem, self.character, self.kinkData);
			if not canUnequip then
				if not self.kinkComment then
					self.kinkComment = true;
					Kinkocalypse.SayQuiet(self.character, getText("UI_TXT_Kinkocalypse_UnEquipImpossible").."["..text.."]", self.kinkData);
				end
				return false;
			end
		end
	end
	return Kinkocalypse.TimedActionsMeta["ISInventoryTransferAction"].OriginalHandlers.isValid(self);
end

function Kinkocalypse.Hooks.ISInventoryTransferAction.perform(self)
	--print("KinkDbg: Call hook 'ISInventoryTransferAction.perform'");
	self.kinkData = self.kinkData or Kinkocalypse.PlayerController.GetPlayerModData(self.character);
	self.actionKinkMeta = self.actionKinkMeta or Kinkocalypse.TimedActionsMeta[self.Type];
	self.kinkComment = self.kinkComment or false;
	local wasDrop = false;
	
	if self.queueList and self.kinkData.Restrictions["BlockHands"] then
		for idx, queuedItem in ipairs(self.queueList) do
			if queuedItem.items then
				for i = #queuedItem.items, 1, -1 do
					local item = queuedItem.items[i];
					if item and Kinkocalypse.GetChance(250) then
						local container = item:getContainer();
						if container then container:Remove(item); end
						self.character:getCurrentSquare():AddWorldInventoryItem(item, ZombRandFloat(0.0, 1.0), ZombRandFloat(0.0, 1.0), 0);
						table.remove(queuedItem.items, i);
						wasDrop = true;
					end
				end
			end
		end
	end
	if wasDrop then
		Kinkocalypse.DoFailComent(self.character, self.kinkData);
	end
	
	-- bug fix
	if not self.item then
		self.action:stopTimedActionAnim();
		self.action:setLoopedAction(false);

		if self.onCompleteFunc then
			local args = self.onCompleteArgs
			self.onCompleteFunc(args[1], args[2], args[3], args[4], args[5], args[6], args[7], args[8])
		end

		-- needed to remove from queue / start next.
		ISBaseTimedAction.perform(self);
	end
	Kinkocalypse.TimedActionsMeta["ISInventoryTransferAction"].OriginalHandlers.perform(self);
end
