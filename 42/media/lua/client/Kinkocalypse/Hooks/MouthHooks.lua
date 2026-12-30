require("Kinkocalypse/Data/TimedActions");
require("Kinkocalypse/VoiceApi");
require("TimedActions/ISEatFoodAction");
require("TimedActions/ISTakeWaterAction");

Kinkocalypse = Kinkocalypse or {};
Kinkocalypse.Hooks = Kinkocalypse.Hooks or {};
Kinkocalypse.Hooks.ConditionalSpeech = Kinkocalypse.Hooks.ConditionalSpeech or {};
Kinkocalypse.Hooks.ISEatFoodAction = Kinkocalypse.Hooks.ISEatFoodAction or {};
Kinkocalypse.Hooks.ISTakeWaterAction = Kinkocalypse.Hooks.ISTakeWaterAction or {};

function Kinkocalypse.IsLiquidOrSmoke(foodType)
	if not foodType then return false; end
	return foodType == "2handbowl" or foodType == "candrink" or foodType == "Pot" or
		foodType == "Cigarettes" or foodType == "cigarettes" or foodType == "pot" or
		foodType == "Candrink" or foodType == "Popcan" or foodType == "popcan";
end

function Kinkocalypse.GagAllowConsume(player, kinkData, isLiquid, doComent)
	kinkData = kinkData or Kinkocalypse.PlayerController.GetPlayerModData(player);
	if not kinkData then return true; end
	local gagData = kinkData.GagData;
	local result = true;
	
	if gagData then
		--print("KinkDbg: GagAllowConsume - HasPlug: "..tostring(gagData.HasPlug).." IsPlugged: "..tostring(gagData.IsPlugged));
		if gagData.HasPlug and gagData.IsPlugged then result = false;
		elseif not gagData.HasPlug then
			if isLiquid and not gagData.AllowDrink then result = false;
			elseif not gagData.AllowEat then result = false; end
		end
	
		if doComent and not result then
			Kinkocalypse.DoGagComent(player, kinkData);
		end
	end
	return result;
end

function Kinkocalypse.Hooks.ISEatFoodAction.isValid(self)
	self.kinkData = self.kinkData or Kinkocalypse.PlayerController.GetPlayerModData(self.character);
	self.actionKinkMeta = self.actionKinkMeta or Kinkocalypse.TimedActionsMeta[self.Type];
	self.kinkComment = self.kinkComment or false;
	local origFunc = Kinkocalypse.TimedActionsMeta["ISEatFoodAction"].OriginalHandlers.isValid;
	
	if self.kinkData and self.kinkData.GagData then	
		local gagData = self.kinkData.GagData;
		local isLiquidOrSmoke = Kinkocalypse.IsLiquidOrSmoke(self.item:getEatType());
		
		-- Handle panel gags
		if Kinkocalypse.GagAllowConsume(self.character, self.kinkData, isLiquidOrSmoke, self.kinkComment ~= false) == false then
			self.kinkComment = true;
			ISBaseTimedAction.perform(self);
			return false;
		end
	end
	return origFunc(self);
end

function Kinkocalypse.Hooks.ISTakeWaterAction.isValid(self)
	self.kinkData = self.kinkData or Kinkocalypse.PlayerController.GetPlayerModData(self.character);
	self.actionKinkMeta = self.actionKinkMeta or Kinkocalypse.TimedActionsMeta[self.Type];
	self.kinkComment = self.kinkComment or false;
	local origFunc = Kinkocalypse.TimedActionsMeta["ISTakeWaterAction"].OriginalHandlers.isValid;
	
	-- 'self.item == nil' means that player is drinking
	if self.kinkData and self.kinkData.GagData and self.item == nil then
		if Kinkocalypse.GagAllowConsume(self.character, self.kinkData, true, self.kinkComment ~= false) == false then
			self.kinkComment = true;
			ISBaseTimedAction.perform(self);
			return false;
		end
	end
	return origFunc(self);
end


function Kinkocalypse.Hooks.ConditionalSpeech.Say(player, dialogue, vocal_volume)
	local kinkData = Kinkocalypse.PlayerController and Kinkocalypse.PlayerController.GetPlayerModData(player);

	if kinkData and kinkData.Restrictions["BlockTalk"] then
		local moan = Kinkocalypse.CreateMoanText(dialogue);	
		vocal_volume = 0
		dialogue = moan.." ("..dialogue..")";
	end
	Kinkocalypse.Hooks.ConditionalSpeech.OriginalSay(player, dialogue, vocal_volume);
end

function Kinkocalypse.InitializeSpeech()
	local ok, ConditionalSpeech = pcall(require, "ConditionalSpeech02_Core");
	if ok and ConditionalSpeech then
		if ConditionalSpeech.Say and ConditionalSpeech.Say ~= Kinkocalypse.Hooks.ConditionalSpeech.Say then
			Kinkocalypse.Hooks.ConditionalSpeech.OriginalSay = ConditionalSpeech.Say;
			ConditionalSpeech.Say = Kinkocalypse.Hooks.ConditionalSpeech.Say;
			print("KinkDbg: ConditionalSpeech hooked!");
		end
	else
		print("KinkDbg: ConditionalSpeech not found!");
	end
end