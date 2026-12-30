require("Kinkocalypse/Data/Constants");
require("Kinkocalypse/Data/ClassDefinitions");
require("Kinkocalypse/Data/Restrictions");
require("Kinkocalypse/Data/TimedActions");
require("Kinkocalypse/Utils");
require("Kinkocalypse/VoiceApi");

require("Kinkocalypse/LocksController");
require("Kinkocalypse/ItemsController");
require("Kinkocalypse/PlayerController");

require("TimedActions/ISBaseTimedAction");
require("Kinkocalypse/Hooks/BaseTimedActionHooks");
require("Kinkocalypse/Hooks/EquipHooks");
require("Kinkocalypse/Hooks/MouthHooks");
-- Disabled external integration: ZomboWin hook.
-- require("Kinkocalypse/Hooks/ZombWin");

Kinkocalypse = Kinkocalypse or {};
Kinkocalypse.Hooks = Kinkocalypse.Hooks or {};
Kinkocalypse.TimedActionsApi = Kinkocalypse.TimedActionsApi or {};

local TimedActionsApi = Kinkocalypse.TimedActionsApi;
-- Keep the prior wrapper reference across a Lua reload so it can never be
-- mistaken for a vanilla (or another mod's) handler.
local PreviousIsTimedActionValid = TimedActionsApi.IsTimedActionValid;

function TimedActionsApi.IsTimedActionValid(self)
	self.kinkData = self.kinkData or Kinkocalypse.PlayerController.GetPlayerModData(self.character);
	self.actionKinkMeta = self.actionKinkMeta or Kinkocalypse.TimedActionsMeta[self.Type];
	self.kinkComment = self.kinkComment or false;
	--print("KinkDbg: Call hook 'TimedActionsApi.IsTimedActionValid'".." Type: "..self.Type);
	--self.character:Say("Action: "..self.Type);

	local altFunc = Kinkocalypse.Hooks[self.Type] and Kinkocalypse.Hooks[self.Type].isValid or nil;
	local result = true;
	
	if altFunc then
		return altFunc(self);
	elseif self.actionKinkMeta then
		-- Apply generic validation rules
		-- check bondage mittens
		if self.actionKinkMeta.BlockIfHandsBlocked and self.kinkData.Restrictions["BlockHands"] then
			if not self.kinkComment then Kinkocalypse.DoTiedHandsComent(self.character, self.kinkData, false); end
			result = false;
		end
		
		-- Check hands behind
		if self.actionKinkMeta.BlockIfHandsTiedBack and self.kinkData.Restrictions["BlockHandsBack"] then
			if not self.kinkComment then Kinkocalypse.DoTiedHandsComent(self.character, self.kinkData, true); end
			result = false;
		end
		
		-- Check hands forward
		if self.actionKinkMeta.BlockIfHandsTied and self.kinkData.Restrictions["BlockHandsForward"] then
			if not self.kinkComment then Kinkocalypse.DoTiedHandsComent(self.character, self.kinkData, false); end
			result = false;
		end
		
		-- Check hands blindness
		if self.actionKinkMeta.BlockIfBlinded and self.kinkData.Restrictions["BlockVision"] then
			if not self.kinkComment then Kinkocalypse.DoBlindComent(self.character, self.kinkData); end
			result = false;
		end
		
		-- Check gag
		if self.actionKinkMeta.BlockIfGaged and self.kinkData.GagData then
			local gagData = self.kinkData.GagData;
			local isLiquidOrSmoke = true;
			if self.item then isLiquidOrSmoke = Kinkocalypse.IsLiquidOrSmoke(self.item:getEatType()); end
			
			if Kinkocalypse.GagAllowConsume(self.character, self.kinkData, isLiquidOrSmoke, self.kinkComment ~= false) == false then
				self.kinkComment = true;
				result = false;
			end
		end
		
		-- Check if legs tightly cuffed
		if self.actionKinkMeta.BlockIfLegsTied and self.kinkData.Restrictions["BlockAnkles"] then
			if not self.kinkComment then Kinkocalypse.DoTiedLegsComent(self.character, self.kinkData); end
			result = false;
		end
		
		if self.actionKinkMeta.BlockIfAnusBlocked and self.kinkData.Restrictions["BlockAnus"] then
			if not self.kinkComment then Kinkocalypse.DoImposibleComment(self.character, self.kinkData); end
			result = false;
		end
		
		if self.actionKinkMeta.BlockIfGenitailsBlocked and self.kinkData.Restrictions["BlockGenitails"] then
			if not self.kinkComment then Kinkocalypse.DoImposibleComment(self.character, self.kinkData); end
			result = false;
		end
		
		if self.actionKinkMeta.BlockIfChained and self.kinkData.WorldChainsData ~= nil then
			if not self.kinkComment then Kinkocalypse.DoImposibleComment(self.character, self.kinkData); end
			result = false;
		end
			
		if self.kinkData.CurrentArousal > 75 and self.actionKinkMeta.BlockIfTooHorny and Kinkocalypse.GetChance(50) then
			if not self.kinkComment then Kinkocalypse.DoHornyComment(self.character, self.kinkData); end
			result = false;
		end
	end
	
	if result == false then
		self.kinkComment = true;
		return result;
	end
	
	local originalIsValid = self.actionKinkMeta.OriginalHandlers.isValid;
	if not originalIsValid and not self.actionKinkMeta.MissingOriginalWarningShown then
		self.actionKinkMeta.MissingOriginalWarningShown = true;
		print("KinkDbg: TimedActionsApi.IsTimedActionValid ".." '"..self.Type.."' original func is missing!");
	end
	if originalIsValid and originalIsValid ~= TimedActionsApi.IsTimedActionValid then
		result = originalIsValid(self);
		if result == nil then result = false; end
		return result;
	end
	
	return true;
end

function TimedActionsApi.RegisterOriginalHandlers()
	for i, actionMeta in pairs(Kinkocalypse.TimedActionsMeta) do
		if actionMeta then
			local pathName = actionMeta.PathName or actionMeta.Id;
			local path = actionMeta.RequirePath or ("TimedActions/"..pathName);
			local success, err = pcall(require, path);
			if not success then
				print("KinkDbg: Can't load TimedAction: "..path, err);
			else
				print("KinkDbg: Register hook action: "..actionMeta.Id.."...");
				local action = _G[actionMeta.Id];
				if not action then
					print("KinkDbg: Register hook action is null: "..actionMeta.Id.." ("..tostring(action)..")");
				else
					actionMeta.OriginalHandlers = actionMeta.OriginalHandlers or {};
					for _, funcName in ipairs(Kinkocalypse.TimedActionsFuncs) do
						local currentFunc = action[funcName];
						local hookFunc = Kinkocalypse.Hooks[actionMeta.Id] and Kinkocalypse.Hooks[actionMeta.Id][funcName];
						local replacementFunc = hookFunc;
						if not replacementFunc and funcName == "isValid" then
							replacementFunc = TimedActionsApi.IsTimedActionValid;
						end

						-- Capture exactly the handler that this mod is about to replace. This
						-- preserves vanilla or an earlier mod's hook in the call chain. Keep
						-- the first capture, and never capture either generation of our own
						-- generic wrapper during repeated initialization/Lua reloads.
						if not actionMeta.OriginalHandlers[funcName]
						and currentFunc and replacementFunc
						and currentFunc ~= replacementFunc
						and currentFunc ~= PreviousIsTimedActionValid then
							actionMeta.OriginalHandlers[funcName] = currentFunc;
						end
					end
				end
			end
		else
			print("KinkDbg: Can't load TimedAction: "..i);
		end
	end
end

function TimedActionsApi.HookOriginalHandlers()
	for i, actionMeta in pairs(Kinkocalypse.TimedActionsMeta) do
		if actionMeta and not actionMeta.Hooked then
			local actionName = actionMeta.Id;
			local action = _G[actionName];
			
			print("KinkDbg: Hook action: "..actionName.."...");
			
			if action then
				-- hook all action's functions
				for _, funcName in ipairs(Kinkocalypse.TimedActionsFuncs) do
					local currentFunc = action[funcName];
					local originalFunc = actionMeta.OriginalHandlers[funcName];
					local hookTableFunc = Kinkocalypse.Hooks[actionName] and Kinkocalypse.Hooks[actionName][funcName];
					local newHandler = nil;
					
					-- we have somewere initialized not generic hook
					if hookTableFunc and hookTableFunc ~= currentFunc and hookTableFunc ~= originalFunc then
						newHandler = hookTableFunc;
					end
					
					if newHandler then action[funcName] = newHandler;
					elseif not newHandler and funcName == "isValid" then
						action[funcName] = TimedActionsApi.IsTimedActionValid;
					end
                end
				actionMeta.Hooked = true;
			else print("KinkDbg: TimedAction not found: "..actionName); end
		end
	end	
end

function TimedActionsApi.InitZomboWin()
	if Kinkocalypse.ZomboWinClient then
		if Kinkocalypse.Hooks.ZomboWin.OriginalPlay and 
			Kinkocalypse.ZomboWinClient.AnimationHandler.Play ~= Kinkocalypse.Hooks.ZomboWin.Play then
			Kinkocalypse.ZomboWinClient.AnimationHandler.Play = Kinkocalypse.Hooks.ZomboWin.Play;
		end
		
		-- Add acts listeners/callbacks (like orgasm call, or perform arousal moddifier)
		Kinkocalypse.TableInsertUnique(Kinkocalypse.ZomboWinClient.AnimationHandler.ActionEvents.Perform, Kinkocalypse.Hooks.ZomboWin.Perform);
		--Kinkocalypse.TableInsertUnique(Kinkocalypse.ZomboWinClient.AnimationHandler.ActionEvents.Start, Kinkocalypse.Hooks.ZomboWin.Start);
		--Kinkocalypse.TableInsertUnique(Kinkocalypse.ZomboWinClient.AnimationHandler.ActionEvents.Stop, Kinkocalypse.Hooks.ZomboWin.Stop);
		Kinkocalypse.TableInsertUnique(Kinkocalypse.ZomboWinClient.AnimationHandler.ActionEvents.Update, Kinkocalypse.Hooks.ZomboWin.Update);
		--Kinkocalypse.TableInsertUnique(Kinkocalypse.ZomboWinClient.AnimationHandler.ActionEvents.WaitToStart, Kinkocalypse.Hooks.ZomboWin.WaitToStart);
	end
end

function TimedActionsApi.InitTimedActionQueueHooks()
	if Kinkocalypse.Hooks.ISTimedActionQueue.addToQueueOriginal and 
		ISTimedActionQueue.addToQueue ~= Kinkocalypse.Hooks.ISTimedActionQueue.addToQueue then
		ISTimedActionQueue.addToQueue = Kinkocalypse.Hooks.ISTimedActionQueue.addToQueue;
	end
	if Kinkocalypse.Hooks.ISTimedActionQueue.addOriginal and 
		ISTimedActionQueue.add ~= Kinkocalypse.Hooks.ISTimedActionQueue.add then
		ISTimedActionQueue.add = Kinkocalypse.Hooks.ISTimedActionQueue.add;
	end
	if Kinkocalypse.Hooks.ISTimedActionQueue.addAfterOriginal and 
		ISTimedActionQueue.addAfter ~= Kinkocalypse.Hooks.ISTimedActionQueue.addAfter then
		ISTimedActionQueue.addAfter = Kinkocalypse.Hooks.ISTimedActionQueue.addAfter;
	end
end

function TimedActionsApi.InitializeTimedActions()
	Kinkocalypse.InitializeTimedActionsMeta();
	
	TimedActionsApi.RegisterOriginalHandlers();
	TimedActionsApi.HookOriginalHandlers();
	TimedActionsApi.InitTimedActionQueueHooks();
	-- Disabled external integration: ZomboWin action callbacks.
	-- TimedActionsApi.InitZomboWin();
	
	WearClothingAnimations = WearClothingAnimations or {};
	for name, meta in pairs(Kinkocalypse.Constants.BodyLocationsMeta) do
		if meta.Animation and meta.Animation ~= "" then
			WearClothingAnimations[name] = meta.Animation;
			print("KinkDbg: Animation set for "..name.." = "..meta.Animation);
		end
	end
end

return TimedActionsApi;
