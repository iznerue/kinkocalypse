require("Kinkocalypse/Utils");
require("Kinkocalypse/VoiceApi");
require("Kinkocalypse/PlayerController");

Kinkocalypse = Kinkocalypse or {};
Kinkocalypse.Hooks = Kinkocalypse.Hooks or {};
Kinkocalypse.Hooks.ZomboWin = Kinkocalypse.Hooks.ZomboWin or {};

local zomboWinSuccessLoad, zomboWin = pcall(require, "ZomboWin/ZomboWin");
Kinkocalypse.ZomboWinClient = Kinkocalypse.ZomboWinClient or (zomboWinSuccessLoad and zomboWin);
if Kinkocalypse.ZomboWinClient then
    Kinkocalypse.Hooks.ZomboWin.OriginalPlay = Kinkocalypse.ZomboWinClient.AnimationHandler.Play;
end

local function GetActTags(action)
	local tagSet = {}
	for _, tag in ipairs(action.tags) do tagSet[tag] = true; end
	return tagSet;
end

function Kinkocalypse.GetActDescription(action)
	local tags = GetActTags(action);
	local isTits = action.id == "Yonchi_titstease" or action.id == "Consent_Cowgirl" or action.id == "Yonchi_breastpump" or false;
	local isAnal = tags["Anal"]; 
	local isMast = tags["Solo"] or tags["MastSit"] or tags["Masturbation"] or tags["Mast"] or false;
	local isOral = action.id == "Consent_BJ" or action.id == "Consent_OralDomination" or tags["Oral"] or false;
	local isDefeat = tags["zDefeat"] or tags["Defeat"] or tags["Rough"] or false;
	
	return isTits, isAnal, isMast, isOral, isDefeat, tags;
end


function Kinkocalypse.Hooks.ZomboWin.Play(worldobjects, actors, animationData, disableCancel, disableWalk, includesBandit, callbacks)
	local player = actors[1];
	player = player or getPlayer();
	local kinkData = Kinkocalypse.PlayerController.GetPlayerModData(player);
	
	local origFunc = Kinkocalypse.Hooks.ZomboWin.OriginalPlay or Kinkocalypse.ZomboWinClient.AnimationHandler.Play;
	if kinkData then
		local isTits, isAnal, isMast, isOral, isDefeat, tags = Kinkocalypse.GetActDescription(animationData);
		if isMast then
		
			-- Prevent act by restrictions
			if kinkData.Restrictions["BlockHandsBack"] then
				Kinkocalypse.DoTiedHandsComent(player, kinkData, true);
				return;
			end
			
			-- Check hands forward
			if isAnal and (kinkData.Restrictions["BlockHandsForward"] or kinkData.Restrictions["BlockAnus"]) then
				Kinkocalypse.DoTiedHandsComent(player, kinkData, false);
				return;
			end
			
			-- Check gag
			if isOral and kinkData.GagData then
				-- Handle panel gags
				if kinkData.GagData.HasPlug and kinkData.GagData.IsPlugged then
					Kinkocalypse.DoGagComent(player, kinkData);
					return;
				-- Handle other gags
				elseif not kinkData.GagData.AllowEat then
					Kinkocalypse.DoGagComent(player, kinkData);
					return;
				end
			end
			
			if isTits and kinkData.Restrictions["BlockNipples"] then
				Kinkocalypse.DoImposibleComment(player, kinkData);
				return;
			end
			
			if kinkData.Restrictions["BlockGenitails"] then
				Kinkocalypse.DoImposibleComment(player, kinkData);
				return;
			end
		end
	end
	
	local results = origFunc(worldobjects, actors, animationData, disableCancel, disableWalk, includesBandit, callbacks);
	for i = 1, #results do
		results[i].animData = animationData;
	end
	return results;
end


-- Create zombWin act callbacks

function Kinkocalypse.Hooks.ZomboWin.Perform(action)
	local player = action.character;
	player = player or getPlayer();
	local kinkData = Kinkocalypse.PlayerController.GetPlayerModData(player);
	
	if kinkData then
		local orgasmPowerMult = 0.1;
		local canCum = true;
		local cumChance = (kinkData.IsFemale == true) and 900 or 1000;
		local isTits, isAnal, isMast, isOral, isDefeat, tags = Kinkocalypse.GetActDescription(action.animData);
		
		if isDefeat and (not player:hasTrait("Lewd") or not player:hasTrait("Masochist") or player:hasTrait("Wimp") or 
			not player:hasTrait("submissive") or player:hasTrait("dominate")) then return; end
		
		if isMast then orgasmPowerMult = orgasmPowerMult + 0.25;
		else orgasmPowerMult = orgasmPowerMult + 0.5; end
		
		if isAnal then
			if kinkData.IsFemale then orgasmPowerMult = orgasmPowerMult + 0.1;
			else orgasmPowerMult = orgasmPowerMult + 0.2; end
			cumChance = cumChance - 150;
		end

		if isTits and kinkData.IsFemale then
			orgasmPowerMult = orgasmPowerMult + 0.1;
			cumChance = cumChance - 150;
		end
		if isOral then canCum = false; end

		if kinkData.IsFemale then 
			cumChance = Kinkocalypse.ChangeValueSafe(cumChance, cumChance * 0.75, 1, 1000);
			orgasmPowerMult = orgasmPowerMult + 0.1;
		end
		
		if canCum and Kinkocalypse.GetChance(cumChance) then
			Kinkocalypse.PlayerController.OrgasmCharacter(player, kinkData, orgasmPowerMult);
		end
	end
end

function Kinkocalypse.Hooks.ZomboWin.Update(action)
	local player = action.character;
	player = player or getPlayer();
	local kinkData = Kinkocalypse.PlayerController.GetPlayerModData(player);
	if kinkData then
		Kinkocalypse.PlayerController.ChangeArousalLevel(player, -0.01, kinkData);
	end
end

-- Not used. At least for now...
function Kinkocalypse.Hooks.ZomboWin.Start(action) end
function Kinkocalypse.Hooks.ZomboWin.Stop(action) end
function Kinkocalypse.Hooks.ZomboWin.WaitToStart(action) end
