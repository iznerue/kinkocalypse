require("Kinkocalypse/ModConfigs");
require("Kinkocalypse/Data/Constants");
require("Kinkocalypse/Data/ClassDefinitions");
require("Kinkocalypse/Data/Restrictions");
require("Kinkocalypse/Utils");
require("Kinkocalypse/VoiceApi");
require("Kinkocalypse/LocksController");
require("Kinkocalypse/ItemsController");
require("TimedActions/ISTransferAction");

Kinkocalypse = Kinkocalypse or {};
Kinkocalypse.PlayerController = Kinkocalypse.PlayerController or {};

local PlayerController = Kinkocalypse.PlayerController;
PlayerController.UpdateTimer = 999;
PlayerController.MoveTimer = 999;
local ArousalUpdateIntervalMinutes = 1;
local ArousalUpdateScale = 25.0;
local MovementArousalScale = 3.0;
local WalkingTripChanceScale = 0.2;

-- Disabled external integrations: ZomboWin floor animation and ZWBF womb API.
-- PlayerController.ZombWinFloorCumFunc = require("ZomboWin/AnimationEvents/Cum");
-- PlayerController.Womb = require("ZWBF/ZWBFWomb");

function PlayerController.BuildPlayerModData(player)
	if not player then return nil; end
	
	local kinkData = Kinkocalypse.ClassDefinitions.CreateBase_BondageData();
	kinkData.IsFemale = player:isFemale();
	kinkData.WorldPos = { x = player:getX(), y = player:getY(), z = player:getZ() };
	kinkData.BaseWeight = player:getMaxWeightBase(); --TODO - check is it correctr value
	kinkData.CurrentArousal = 0.0;
	kinkData.CurrentComfort = 100.0;
	
	kinkData.VibrationData.ArousalMod = Kinkocalypse.Constants.StaticArousalGrowth;
	kinkData.VibrationData.ArousalModOnVibration = 0.0;
	kinkData.VibrationData.ArousalModOnWalk = 0.0;
	kinkData.VibrationData.IsVibrating = false;
	
	return kinkData;
end

function PlayerController.GetPlayerModData(player)
	player = player or getPlayer();
	if not player then return nil; end	
	local kinkData = player:getModData().KinkModData;
	if not Kinkocalypse.IsObjClassValid(kinkData, Kinkocalypse.ClassDefinitions.BondageClassType) then 
		kinkData = PlayerController.BuildPlayerModData(player);
		player:getModData().KinkModData = kinkData;
	end	
	return kinkData;
end

function PlayerController.ChangeArousalLevel(player, arousal, kinkData)
	player = player or getPlayer();
	if not player then return; end
	if type(arousal) ~= "number" then return; end
	
	kinkData = kinkData or PlayerController.GetPlayerModData(player);
	if kinkData then
		kinkData.CurrentArousal = Kinkocalypse.ChangeValueSafe(kinkData.CurrentArousal, arousal, 0.0, 100.0);
	end
end

function PlayerController.GetDeviceDamage(player, kinkData, sturdiness, actionDamageMultiplier)
	player = player or getPlayer();
	kinkData = kinkData or PlayerController.GetPlayerModData(player);
	local function predicateNotBroken(item) return not item:isBroken(); end
	
	local damage = 0.0;
	local damMin, damMax = 0.0, 0.0;
	local damageMul = 0.1;
	if kinkData then
		local inventory = player:getInventory();
		local strength = player:getPerkLevel(Perks.Strength) or 1;
		local fitness = player:getPerkLevel(Perks.Fitness) or 1;
		local metalWork = player:getPerkLevel(Perks.MetalWelding) or 0;
		
		if Kinkocalypse.ItemsController.HasMetalCuttingItems(player) then damageMul = damageMul + 1.0; end
		if kinkData.Restrictions["BlockHandsForward"] then damageMul = damageMul * 0.5; end
		if kinkData.Restrictions["BlockHandsBack"] or kinkData.Restrictions["BlockHands"] then damageMul = damageMul * 0.1; end
		if kinkData.Restrictions["BlockBreath"] then damageMul = damageMul * 0.95; end
		if kinkData.VibrationData.IsVibrating then damageMul = damageMul * 0.95; end
	
		damage = strength + (fitness * 0.75) + (metalWork * 0.5);
		damMin = damage * 0.5;
		damMax = damage * 1.5;
		damage = ZombRand(damMin, damMax) * damageMul * (actionDamageMultiplier or 1.0);
		
		-- count also object resistance
		if sturdiness and type(sturdiness) == "number" then
			local hardness = sturdiness * 0.01;
			if hardness < 0.0 then hardness = 0.0; end
			if hardness > 1.0 then hardness = 1.0; end
			-- Square normalized hardness so ordinary hardness is meaningful without
			-- making the upper half of the range overwhelmingly resistant.
			damage = damage * (1.0 - (hardness * hardness));
			if damage < 0 then damage = 0.0; end
		end
	end
	return damage;
end

function PlayerController.GetPickLockStats(player, kinkData, lockLevel)
	player = player or getPlayer();
	kinkData = kinkData or PlayerController.GetPlayerModData(player);
	if not kinkData then return false, false, false; end
	lockLevel = lockLevel or 50;
	
	local fitness = player:getPerkLevel(Perks.Fitness) or 1;
	local mechanics = player:getPerkLevel(Perks.Mechanics) or 0;
	local skillValue = fitness + (mechanics * 2);
	
	local ratio = (skillValue + 1) / (lockLevel + 1);
	local successChance = math.log10(ratio + 1) * 100;
	successChance = math.min(95, math.max(0.1, successChance));
	if ZombRand(10000) == 777 then successChance = successChance + 25 + ZombRand(25); end
	
	local breakPickChance = 5 + (100 - successChance) * 0.5;
	breakPickChance = math.min(90, breakPickChance);

	local breakLockChance = (100 - successChance) * 0.15;
	breakLockChance = math.min(30, breakLockChance);
	
	if kinkData.Restrictions["BlockHandsForward"] then
		breakPickChance = breakPickChance * 1.25;
		breakLockChance = breakLockChance * 1.15;
		successChance = successChance * 0.85;
	end
	if kinkData.Restrictions["BlockHandsBack"] or kinkData.Restrictions["BlockHands"] then
		breakPickChance = breakPickChance * 1.5;
		breakLockChance = breakLockChance * 1.25;
		successChance = successChance * 0.5;
	end
	if kinkData.Restrictions["BlockBreath"] then
		breakPickChance = breakPickChance * 1.15;
		breakLockChance = breakLockChance * 1.05;
		successChance = successChance * 0.95;
	end
	if kinkData.VibrationData.IsVibrating then
		breakPickChance = breakPickChance * 1.2;
		breakLockChance = breakLockChance * 1.1;
		successChance = successChance * 0.9;
	end
	
	local isSuccess = ZombRandFloat(0.0, 100.0) <= successChance;
	-- A successful pick opens the lock. Tool breakage and lock damage are
	-- consequences of a failed attempt, not independent rolls that can revoke it.
	if isSuccess then return true, false, false; end
	local isPickBroken = ZombRandFloat(0.0, 100.0) <= breakPickChance;
	local isLockBroken = ZombRandFloat(0.0, 100.0) <= breakLockChance;
	
	return isSuccess, isPickBroken, isLockBroken;
end

-- drop items in hands, but check for specific items
function PlayerController.DropHandsItems(player, kinkData)
	player = player or getPlayer();
	kinkData = kinkData or PlayerController.GetPlayerModData(player);
	if not kinkData then return; end;
	
	-- prevent deop chains item from hands
	local righthandItem = player:getPrimaryHandItem();
	local leftHandItem = player:getSecondaryHandItem();
	for _, handChainName in ipairs(Kinkocalypse.Constants.HandsChainsList) do
		if righthandItem and righthandItem:getFullType() == handChainName then return; end
		if leftHandItem and leftHandItem:getFullType() == handChainName then return; end
	end
	
	player:dropHandItems();
end

-- randomly drop some restriction keys on call
function PlayerController.DropRestrictionKeys(player, kinkData)
	player = player or getPlayer();
	kinkData = kinkData or PlayerController.GetPlayerModData(player);
	if not kinkData then return; end;

	local inventory = player:getInventory();
	local keys = inventory:FindAll("Kinkocalypse.RestrictionsKey");
	if not keys or keys:isEmpty() then return; end
	
	local dropKeysTable = {};
	for i = 0, keys:size() - 1 do
		local keyItm = keys:get(i)
		if keyItm and Kinkocalypse.GetChance(75) then
			table.insert(dropKeysTable, keyItm);
		end
	end
	if #dropKeysTable == 0 then return; end
	
	local square = player:getCurrentSquare();
	if not square then return; end
	local dropX,dropY,dropZ = ISTransferAction.GetDropItemOffset(player, square, dropKeysTable[1]);
	
	for _,lostKey in ipairs(dropKeysTable) do
		inventory:Remove(lostKey);
		square:AddWorldInventoryItem(lostKey, dropX, dropY, dropZ);
	end
end

-- enable or disable blindnes
function PlayerController.BlindCharacter(player, state, kinkData)
	player = player or getPlayer();
	if not player then return; end
	kinkData = kinkData or PlayerController.GetPlayerModData(player);	
	if not kinkData then return; end;
	
	local isEnabled = state == true;
	if kinkData.IsBlinded == isEnabled then return; end

	local playerNum = player:getPlayerNum();
	local sm = getSearchMode();
	local psm = sm:getSearchModeForPlayer(playerNum);
	local blur = psm:getBlur();	
	local desat = psm:getDesat();
	local radius = psm:getRadius();
	local gradient = psm:getGradientWidth();
	local dark = psm:getDarkness();
	
	sm:setEnabled(playerNum, isEnabled);
	kinkData.IsBlinded = isEnabled;
	if isEnabled then
		-- Keep the character visible while obscuring the surrounding area.
		blur:setAll(1.0);
		desat:setAll(1.0);
		radius:setAll(8.0);
		gradient:setAll(2.0);
		dark:setAll(1.0);
	else
		blur:reset();
		desat:reset();
		radius:reset();
		gradient:reset();
		dark:reset();
	end
end

function PlayerController.TripCharacter(player, kinkData, withoutComment)
	player = player or getPlayer();
	kinkData = kinkData or PlayerController.GetPlayerModData(player);
	if not kinkData then return; end;
	
	local stats = player:getStats();
	local bodyDamage = player:getBodyDamage();
	
	--player:setZ(player:getZ() + 0.1);
	player:setKnockedDown(true);
	stats:setTripping(true);
	stats:setTrippingRotAngle(ZombRandFloat(0.0, 180.0));
	addSound(nil, kinkData.WorldPos.x, kinkData.WorldPos.y, kinkData.WorldPos.z, ZombRand(1, 4), ZombRand(1, 4));
	  
	if withoutComment ~= true and Kinkocalypse.GetChance(200) then Kinkocalypse.DoFallComent(player, kinkData); end	
	if Kinkocalypse.GetChance(100) then PlayerController.DropHandsItems(player); end
	if Kinkocalypse.GetChance(50) then PlayerController.DropRestrictionKeys(player); end
	
	if Kinkocalypse.GetChance(100) then
		local stiffness, pain, foot = 0, 0, nil;
		if Kinkocalypse.GetChance(500) then foot = bodyDamage:getBodyPart(BodyPartType.Foot_R);
		else foot = bodyDamage:getBodyPart(BodyPartType.Foot_L); end
		stiffness = foot:getStiffness();
		pain = foot:getAdditionalPain();
		stiffness = stiffness + ZombRand(5, 20);
		pain = pain + ZombRand(3, 10);
		foot:setAdditionalPain(pain);
		foot:setStiffness(stiffness);
	end
end

-- wet lower body
function PlayerController.WetCharacterPants(player, wetness, kinkData)
	player = player or getPlayer();
	kinkData = kinkData or PlayerController.GetPlayerModData(player);
	if not kinkData then return; end;
	
	local wornItems = player:getWornItems();
	local stats = player:getStats();
	local bodyDamage = player:getBodyDamage();
	wetness = tonumber(wetness) or 1;
	if wetness < 0.1 then wetness = 0.1; end

	for i, bodyPartInfo in ipairs(Kinkocalypse.Constants.LowerBodyParts) do
		local bodyPart = bodyDamage:getBodyPart(bodyPartInfo.BodyPartId);
		local curWet = bodyPart:getWetness();
		
		curWet = curWet + (wetness * bodyPartInfo.ApplyMult);
		if curWet > bodyPartInfo.MaxWetness then curWet = bodyPartInfo.MaxWetness; end
		bodyPart:setWetness(curWet);
		player:addDirt(bodyPartInfo.DirtPartId, wetness * bodyPartInfo.ApplyMult, false);
	end	
	
	if not wornItems then return; end
	for i = 0, wornItems:size() - 1 do
		local item = wornItems:get(i):getItem();
		if item and item:IsClothing() and ItemsController.IsLowerBodyLocation(item:getBodyLocation()) then
			local coveredParts = item:getCoveredParts();
			if coveredParts then
				for j = 0, coveredParts:size() - 1 do
					local part = coveredParts:get(j);
					item:setDirt(part, math.min(1.0, item:getDirt(part) + (wetness * 0.001)));
				end
			end
			item:setWetness(item:getWetness() + (wetness * 0.15));
		end
	end
end

function PlayerController.CumOnFloor(player, kinkData)
	player = player or getPlayer();
	kinkData = kinkData or PlayerController.GetPlayerModData(player);
	if not kinkData or not PlayerController.ZombWinFloorCumFunc then return; end;
	PlayerController.ZombWinFloorCumFunc({ character = player }, {});
end

function PlayerController.OrgasmCharacter(player, kinkData, orgasmPowerMult)
	player = player or getPlayer();
	kinkData = kinkData or PlayerController.GetPlayerModData(player);
	if not kinkData then return; end;
	
	orgasmPowerMult = (type(orgasmPowerMult) == "number" and orgasmPowerMult) or 1.0;
	if Kinkocalypse.HasTrait(player, "sexaddict") then orgasmPowerMult = orgasmPowerMult + 0.25; end
	if Kinkocalypse.HasTrait(player, "nymphomaniac") then orgasmPowerMult = orgasmPowerMult + 0.15; end
	if Kinkocalypse.HasTrait(player, "lewd") then orgasmPowerMult = orgasmPowerMult + 0.05; end
	if Kinkocalypse.HasTrait(player, "submissive") and kinkData.EquippedItemsCount >= 3 then orgasmPowerMult = orgasmPowerMult + 0.25; end
	if Kinkocalypse.HasTrait(player, "masochist") and kinkData.EquippedItemsCount >= 3 then orgasmPowerMult = orgasmPowerMult + 0.15; end
	if Kinkocalypse.IsProfession(player, "prostitute") then orgasmPowerMult = orgasmPowerMult - 0.5; end
	if Kinkocalypse.IsProfession(player, "sexslave") then orgasmPowerMult = orgasmPowerMult - 0.2; end

	local orgasmPower = ZombRandFloat(35.0, 70.0) * orgasmPowerMult;	
	Kinkocalypse.MakeOrgasmSound(player, kinkData);
	PlayerController.ChangeArousalLevel(player, orgasmPower * (-1), kinkData); 
	PlayerController.WetCharacterPants(player, orgasmPower, kinkData);
	PlayerController.CumOnFloor(player, kinkData);
	
	if Kinkocalypse.GetChance(orgasmPower) then PlayerController.DropHandsItems(player, kinkData); end
	if Kinkocalypse.GetChance(orgasmPower) then PlayerController.TripCharacter(player, kinkData, true); end
	
	local bodyDamage = player:getBodyDamage();
	local stats = player:getStats();
	local unhappyness = stats:get(CharacterStat.UNHAPPINESS);
	local boredom = stats:get(CharacterStat.BOREDOM);
	local stress = stats:get(CharacterStat.STRESS);
	local endurance = stats:get(CharacterStat.ENDURANCE);
	local fatigue = stats:get(CharacterStat.FATIGUE);
	
	boredom = Kinkocalypse.ChangeValueSafe(boredom, -(orgasmPower * 0.75), 0.0, 100.0);
	unhappyness = Kinkocalypse.ChangeValueSafe(unhappyness, -(orgasmPower * 0.5), 0.0, 100.0);
	stress = Kinkocalypse.ChangeValueSafe(stress, -(orgasmPower * 0.003), 0.0, 1.0);
	endurance = Kinkocalypse.ChangeValueSafe(endurance, -(orgasmPower * 0.002), 0.0, 1.0);
	fatigue = Kinkocalypse.ChangeValueSafe(fatigue, -(orgasmPower * 0.001), 0.0, 1.0);
	
	stats:set(CharacterStat.UNHAPPINESS, unhappyness);
	stats:set(CharacterStat.BOREDOM, boredom);
	stats:set(CharacterStat.STRESS, stress);
	stats:set(CharacterStat.ENDURANCE, endurance);
	stats:set(CharacterStat.FATIGUE, fatigue);
end


----------------------------------------------------
-- 				Internal processors				  --
----------------------------------------------------

-- force player to equip chains in hands slot
local function ProcessPlayerHandsRestrictions(player, kinkData, chainItemName, isForced)
	local righthandItem = player:getPrimaryHandItem();
	local leftHandItem = player:getSecondaryHandItem();
	local doSwap = false;
	local chainsItem = nil;
	
	if not chainItemName or chainItemName == "" then
		if kinkData.HandsChainsItem then
			if kinkData.HandsChainsItem:getWorldItem() then kinkData.HandsChainsItem:getWorldItem():removeFromSquare(); end
			if kinkData.HandsChainsItem:getContainer() then kinkData.HandsChainsItem:getContainer():Remove(kinkData.HandsChainsItem); end
			kinkData.HandsChainsItem = nil;
		end	
		
		for _, handChainName in ipairs(Kinkocalypse.Constants.HandsChainsList) do
			if righthandItem and righthandItem:getFullType() == handChainName then player:setPrimaryHandItem(nil); end
			if leftHandItem and leftHandItem:getFullType() == handChainName then player:setSecondaryHandItem(nil); end
		end	
	else
		local isHandsFree = (righthandItem == nil) and (leftHandItem == nil);
		local isChainInRightHand = (righthandItem and righthandItem:getFullType() == chainItemName) or false;
		local isChainInLeftHand = (leftHandItem and leftHandItem:getFullType() == chainItemName) or false;

		if isForced then doSwap = not isChainInRightHand or not isChainInLeftHand;
		else doSwap = isHandsFree and (not isChainInRightHand or not isChainInLeftHand); end
	end
	
	if doSwap then
		chainsItem = Kinkocalypse.FindItemNearby(player, chainItemName);
		if not chainsItem then chainsItem = player:getInventory():AddItem(chainItemName); end
	end
	
	-- equip chains
	if doSwap and chainsItem then
		player:setPrimaryHandItem(chainsItem);
		player:setSecondaryHandItem(chainsItem);
		kinkData.HandsChainsItem = chainsItem;
	else
		if righthandItem and righthandItem:getFullType() == chainItemName then
			kinkData.HandsChainsItem = righthandItem;
		elseif leftHandItem and leftHandItem:getFullType() == chainItemName then
			kinkData.HandsChainsItem = leftHandItem;
		end
	end
	
	-- search and clear all system items (except current)
	for _, handChainName in ipairs(Kinkocalypse.Constants.HandsChainsList) do
		local systemItems = Kinkocalypse.FindAllItemsNearby(player, handChainName);
		for _, item in ipairs(systemItems) do
			local doRemove = item ~= nil;
			if item and (item == righthandItem or item == leftHandItem) and item:getFullType() == chainItemName then doRemove = false; end
			if kinkData.HandsChainsItem and (kinkData.HandsChainsItem == item) then
				doRemove = false;
			end
			
			if doRemove then
				if item:getWorldItem() then item:getWorldItem():removeFromSquare();
				elseif item:getContainer() then item:getContainer():Remove(item); end
			end
		end
	end
	
	-- return lost item
	if kinkData.HandsChainsItem and kinkData.HandsChainsItem:getContainer() ~= player:getInventory() then
		if kinkData.HandsChainsItem:getWorldItem() then kinkData.HandsChainsItem:getWorldItem():removeFromSquare();
		elseif kinkData.HandsChainsItem:getContainer() then kinkData.HandsChainsItem:getContainer():Remove(kinkData.HandsChainsItem); end
		player:getInventory():AddItem(kinkData.HandsChainsItem);
	end
end

-- calculate bondage debufs
local function ProcessPlayerRestrictions(player, kinkData)
	for restrictionId, restriction in pairs(kinkData.Restrictions) do
		kinkData.Effects.MoveSpeed = kinkData.Effects.MoveSpeed + (restriction.MoveSpeed or 0);
		kinkData.Effects.ActionSpeed = kinkData.Effects.ActionSpeed + (restriction.ActionSpeed or 0);
		kinkData.Effects.DropWeaponChance = kinkData.Effects.DropWeaponChance + (restriction.DropWeaponChance or 0);
		kinkData.Effects.TripChance = kinkData.Effects.TripChance + (restriction.TripChance or 0);
		kinkData.Effects.CombatSpeed = kinkData.Effects.CombatSpeed + (restriction.CombatSpeed or 0);
		kinkData.Effects.Stamina = kinkData.Effects.Stamina + (restriction.Stamina or 0);
		kinkData.Effects.Comfort = kinkData.Effects.Comfort + (restriction.Comfort or 0);
		kinkData.Effects.Arousal = kinkData.Effects.Arousal + (restriction.Arousal or 0);
		kinkData.Effects.MoveNoise = kinkData.Effects.MoveNoise + (restriction.MoveNoise or 0);
		kinkData.Effects.StaticNoise = kinkData.Effects.StaticNoise + (restriction.StaticNoise or 0);
		kinkData.Effects.WeightMod = kinkData.Effects.WeightMod + (restriction.WeightMod or 0);
		kinkData.Effects.Pain = kinkData.Effects.Pain + (restriction.Pain or 0);
	end
	
	local canShout = true;
	local authMeeleActions = true;
	local authStomp = true;
	local ignoreAiming = false;
	local handsRestricted = false;
	
	PlayerController.BlindCharacter(player, kinkData.Restrictions["BlockVision"] ~= nil, kinkData);
	if kinkData.Restrictions["BlockTalk"] then canShout = false; end
	
	-- process hands restrictions
	if kinkData.Restrictions["BlockHandsBack"] and not handsRestricted then
		handsRestricted = true;
		authMeeleActions = false;
		ignoreAiming = true;
		ProcessPlayerHandsRestrictions(player, kinkData, "Kinkocalypse.Sys_Chains_Back", true);
	end
	if kinkData.Restrictions["BlockHands"] and not handsRestricted then
		handsRestricted = true;
		authMeeleActions = false;
		ignoreAiming = true;
		ProcessPlayerHandsRestrictions(player, kinkData, "Kinkocalypse.Sys_BlockHands", true);
	end
	if kinkData.Restrictions["BlockHandsForward"] and not handsRestricted then
		handsRestricted = true;
		ProcessPlayerHandsRestrictions(player, kinkData, "Kinkocalypse.Sys_Chains_Front", false);
	end
		
	-- simple ensure to clear hands chains
	if not handsRestricted then ProcessPlayerHandsRestrictions(player, kinkData, nil); end
	
	-- process slave anklets
	if kinkData.Restrictions["BlockShoes"] then
		local shoes = player:getWornItem(ItemBodyLocation.SHOES);
		if shoes and not Kinkocalypse.ItemsController.IsBondageItem(shoes) then
			player:removeWornItem(shoes);
		end
	end
	if kinkData.Restrictions["BlockAnkles"] then authStomp = false; end
	
	if PlayerController.Womb and kinkData.IsFemale then
		if kinkData.Restrictions["BlockGenitails"] then
			PlayerController.Womb:setContraceptive(true);
		end
	end
	
	player:setCanShout(canShout);
	player:setAuthorizeMeleeAction(authMeeleActions);
	player:setIgnoreAimingInput(ignoreAiming);
	player:setAuthorizeShoveStomp(authStomp);
end

-- calcualte and apply player stats based on restrictions
local function ProcessPlayerStats(player, kinkData)
	-- calc movement speed
	kinkData.CurrentMoveSpeedMult = Kinkocalypse.ChangeValueSafe(1.0, kinkData.Effects.MoveSpeed, 0.25, 2.5);
	if SpeedFramework then SpeedFramework.SetPlayerSpeed(player, kinkData.CurrentMoveSpeedMult); end
	
	-- calc action speed
	kinkData.CurrentActionSpeedMult = Kinkocalypse.ChangeValueSafe(1.0, kinkData.Effects.ActionSpeed, 1.0, 10.0);
	
	-- Apply persistent arousal on game time rather than render/update frequency.
	local currentMinute = tonumber(getGameTime():getMinutesStamp()); --math.floor(getGameTime():getWorldAgeHours() * 60);
	local nextArousalUpdate = tonumber(kinkData.NextArousalUpdateMinute);
	local processArousal = false;
	if not nextArousalUpdate or nextArousalUpdate < currentMinute - ArousalUpdateIntervalMinutes then
		kinkData.NextArousalUpdateMinute = currentMinute + ArousalUpdateIntervalMinutes;
	elseif currentMinute >= nextArousalUpdate then
		processArousal = true;
		kinkData.NextArousalUpdateMinute = currentMinute + ArousalUpdateIntervalMinutes;
	end

	-- calc arousal
	local arousalMult = 1.0;
	local arousalDelta = kinkData.Effects.Arousal + kinkData.VibrationData.ArousalMod;
	local canCum = kinkData.VibrationData.IsVibrating or false;
	local cumChance = 1;
	
	local hornyTrhMod = 0.0;
	local hornyTrh = 50.0;
	local veryHornyTrh = 75.0;
	local extremlyHornyTrh = 90.0;
	local preventStarving = false;
	local preventDeath = false;
	
	if Kinkocalypse.HasTrait(player, "sexaddict") then
		arousalMult = arousalMult + 0.1;
		cumChance = cumChance + 2;
		hornyTrhMod = hornyTrhMod - 10.0;
	end
	if Kinkocalypse.HasTrait(player, "nymphomaniac") then
		arousalMult = arousalMult + 0.05;
		cumChance = cumChance + 1;
		hornyTrhMod = hornyTrhMod - 5.0;
	end
	if Kinkocalypse.HasTrait(player, "lewd") then
		arousalMult = arousalMult + 0.05;
		cumChance = cumChance + 1;
		hornyTrhMod = hornyTrhMod - 3.0;
	end
	if Kinkocalypse.HasTrait(player, "submissive") and kinkData.EquippedItemsCount >= 3 then
		arousalMult = arousalMult + 0.1;
		cumChance = cumChance + 1;
		hornyTrhMod = hornyTrhMod - 5.0;
	end
	if Kinkocalypse.HasTrait(player, "masochist") and kinkData.EquippedItemsCount >= 3 then
		arousalMult = arousalMult + 0.1;
		cumChance = cumChance + 1;
		hornyTrhMod = hornyTrhMod - 3.0;
	end
	
	if Kinkocalypse.IsProfession(player, "prostitute") then 
		arousalMult = arousalMult - 0.15;
		cumChance = cumChance - 1;
		hornyTrhMod = hornyTrhMod + 10.0;
	end
	if Kinkocalypse.IsProfession(player, "sexslave") then
		arousalMult = arousalMult - 0.15;
		if kinkData.EquippedItemsCount >= 3 then preventDeath = true; end
		preventStarving = true;
	end
	
	arousalDelta = arousalDelta * arousalMult;
	if processArousal then
		PlayerController.ChangeArousalLevel(player, arousalDelta * ArousalUpdateScale, kinkData);
	end
	
	hornyTrh = Kinkocalypse.ChangeValueSafe(hornyTrh, hornyTrhMod, 0.0, 80.0);
	veryHornyTrh = Kinkocalypse.ChangeValueSafe(veryHornyTrh, hornyTrhMod, 0.0, 90.0);
	extremlyHornyTrh = Kinkocalypse.ChangeValueSafe(extremlyHornyTrh, hornyTrhMod, 0.0, 90.0);
	
	if kinkData.CurrentArousal >= extremlyHornyTrh then
		cumChance = cumChance + 5;
	elseif kinkData.CurrentArousal >= veryHornyTrh then
		cumChance = cumChance + 3;
	elseif kinkData.CurrentArousal >= hornyTrh then
		cumChance = cumChance + 1;
	end
	
	if kinkData.IsFemale then cumChance = Kinkocalypse.ChangeValueSafe(cumChance, cumChance * 0.75, 1, 20); end
	
	-- make orgasm if canCum
	if processArousal and canCum and kinkData.CurrentArousal > hornyTrh and Kinkocalypse.GetChance(cumChance) then
		PlayerController.OrgasmCharacter(player, kinkData, kinkData.CurrentArousal * 0.01);
	end
	
	-- handle stats
	local bodyDamage = player:getBodyDamage();
	local stats = player:getStats();
	
	local health = bodyDamage:getHealth();
	local unhappyness = stats:get(CharacterStat.UNHAPPINESS);
	local boredom = stats:get(CharacterStat.BOREDOM);
	local stress = stats:get(CharacterStat.STRESS);
	local drunkenness = stats:get(CharacterStat.INTOXICATION);
	local hunger = stats:get(CharacterStat.HUNGER);
	local thirst = stats:get(CharacterStat.THIRST);
	
	-- player need cum otherwise she would suffer
	if processArousal and kinkData.CurrentArousal >= hornyTrh then
		local depressionGrowthMult = 1.0 + ((kinkData.CurrentArousal - hornyTrh) * 0.01);
		local drunkennessTrh = 20;
		local wetPantsChance = 1;
		
		if kinkData.CurrentArousal >= extremlyHornyTrh then
			depressionGrowthMult = depressionGrowthMult * 1.25;
			drunkennessTrh = drunkennessTrh + 30;
			wetPantsChance = wetPantsChance + 10;
		elseif kinkData.CurrentArousal >= veryHornyTrh then
			depressionGrowthMult = depressionGrowthMult * 1.1;
			drunkennessTrh = drunkennessTrh + 15;
			wetPantsChance = wetPantsChance + 5;
		end
		
		if unhappyness <= 75 then
			unhappyness = Kinkocalypse.ChangeValueSafe(unhappyness, 0.005 * depressionGrowthMult, 0.0, 100.0);
			stats:set(CharacterStat.UNHAPPINESS, unhappyness);
		end
		if stress <= 0.35 then
			stress = Kinkocalypse.ChangeValueSafe(stress, 0.00001 * depressionGrowthMult, 0.0, 1.0);
			stats:set(CharacterStat.STRESS, stress);
		end
		if boredom <= 50 then
			boredom = Kinkocalypse.ChangeValueSafe(boredom, 0.003 * depressionGrowthMult, 0.0, 100.0);
			stats:set(CharacterStat.BOREDOM, boredom);
		end
		
		-- high arousal cause some 'temptation effect' like booze...
		if drunkenness <= drunkennessTrh then
			drunkenness = Kinkocalypse.ChangeValueSafe(drunkenness, 0.001 * depressionGrowthMult, 0.0, 100.0);
			stats:set(CharacterStat.INTOXICATION, drunkenness);
		end
		
		--Start wetting pants a bit
		if Kinkocalypse.GetChance(wetPantsChance) then
			if kinkData.IsFemale then PlayerController.WetCharacterPants(player, (kinkData.CurrentArousal - hornyTrh + wetPantsChance) * 0.025, kinkData);
			else PlayerController.WetCharacterPants(player, (kinkData.CurrentArousal - hornyTrh + wetPantsChance) * 0.01, kinkData); end
		end
	end
	
	if preventStarving and kinkData.GagData then 
		if hunger > 0.9 then stats:set(CharacterStat.HUNGER, 0.9); end
		if thirst > 0.9 then stats:set(CharacterStat.THIRST, 0.9); end
	end
	
	if preventDeath and health <= 50 then
		bodyDamage:AddGeneralHealth(0.1 + arousalDelta);
	end
end

local function ProcessPlayerComments(player, kinkData)
	local stopComent = false;
	
	if kinkData.VibrationWasStarted and Kinkocalypse.GetChance(250) then 
		Kinkocalypse.DoPlugOnComent(player, kinkData);
		stopComent = true;
	end	

	if stopComent or Kinkocalypse.GetChance(Kinkocalypse.Configs.PlayerRandomCommentChanceBlocker) then return; end;
	
	if Kinkocalypse.GetChance(kinkData.CurrentArousal) and kinkData.CurrentArousal > 75 then
		Kinkocalypse.DoHornyComment(player, kinkData);
	elseif Kinkocalypse.GetChance(50) and kinkData.IsBlinded then
		Kinkocalypse.DoBlindComent(player, kinkData);
	elseif Kinkocalypse.GetChance(50) and kinkData.GagData then
		Kinkocalypse.DoGagComent(player, kinkData);	
	elseif Kinkocalypse.GetChance(75) and kinkData.VibrationData.IsVibrating then
		Kinkocalypse.DoPlugComent(player, kinkData);
	elseif Kinkocalypse.GetChance(50) and (kinkData.Restrictions["BlockAnus"] or kinkData.Restrictions["BlockGenitailsPlug"]) then
		Kinkocalypse.DoPlugComent(player, kinkData);
	elseif Kinkocalypse.GetChance(50) and kinkData.Restrictions["BlockGenitails"] then
		Kinkocalypse.DoChastityBeltComent(player, kinkData);
	elseif Kinkocalypse.GetChance(50) and kinkData.Restrictions["BlockNeck"] then
		Kinkocalypse.DoCollarComent(player, kinkData);
	elseif Kinkocalypse.GetChance(50) and kinkData.Restrictions["BlockRunning"] then
		Kinkocalypse.DoSlaveAnkletsComent(player, kinkData);
	elseif Kinkocalypse.GetChance(50) and kinkData.Restrictions["BlockBreath"] then
		Kinkocalypse.DoCorsetComent(player, kinkData);
	elseif Kinkocalypse.GetChance(50) and (kinkData.Restrictions["PiercedNipples"] or kinkData.Restrictions["PiercedGenitails"]) then
		Kinkocalypse.DoPiercingComent(player, kinkData);
	end
end

local function ProcessPlayerPosition(player, kinkData)
	local curX, curY, curZ = player:getX(), player:getY(), player:getZ();
	
	if not kinkData.WorldPos then
		kinkData.WorldPos = { x = curX, y = curY, z = curZ };
		return;
	end

	-- check world chains
	if kinkData.WorldChainsData and kinkData.WorldChainsData.WorldPosition then
		local chainPos = kinkData.WorldChainsData.WorldPosition;
		local chainLength = kinkData.WorldChainsData.Length or 1.5;

		local dx = curX - chainPos.x;
		local dy = curY - chainPos.y;
		local dz = curZ - chainPos.z;
		local dist = math.sqrt(dx * dx + dy * dy + dz * dz);

		if dist > chainLength then
			local norm = chainLength / dist;
			curX = chainPos.x + dx * norm;
			curY = chainPos.y + dy * norm;
			curZ = chainPos.z + dz * norm;
			
			player:setX(curX);
			player:setY(curY);
			player:setZ(curZ);
			kinkData.WorldPos = { x = curX, y = curY, z = curZ };
		end
	end
end

-- clear stats before update loop
local function ClearPlayerStats(player, kinkData)
	kinkData.Effects.ActionSpeed = 0.0;
	kinkData.Effects.MoveSpeed = 0.0;
	kinkData.Effects.CombatSpeed = 0.0;
	kinkData.Effects.Stamina = 0.0;
	kinkData.Effects.Comfort = 0.0;
	kinkData.Effects.Arousal = 0.0;
	kinkData.Effects.Pain = 0.0;
	kinkData.Effects.DropWeaponChance = 0.0;
	kinkData.Effects.TripChance = 0;
	kinkData.Effects.MoveNoise = 0;
	kinkData.Effects.StaticNoise = 0.0;
	kinkData.Effects.WeightMod = 0.0;
	
	for k in pairs(kinkData.Restrictions) do
		kinkData.Restrictions[k] = nil;
	end
	
	kinkData.WorldChainsData = nil;
	kinkData.GagData = nil;
	
	kinkData.VibrationData.ArousalMod = Kinkocalypse.Constants.StaticArousalGrowth;
	kinkData.VibrationData.ArousalModOnVibration = 0.0;
	kinkData.VibrationData.ArousalModOnWalk = 0.0;
	kinkData.VibrationData.IsVibrating = false;
	
	kinkData.IsNipplesBlocked = false;
	kinkData.IsGenitailsBlocked = false;
	kinkData.IsTongueBlocked = false;
	kinkData.VibrationWasStarted = false;
end

local function ProcessPlayerCheats(player, kinkData)
	if not Kinkocalypse.Configs.DisableCheatsMode or Kinkocalypse.Configs.DisableCheatsMode <= 0 then return; end
	if Kinkocalypse.Configs.DisableCheatsMode == 1 and kinkData.EquippedItemsCount == 0 then return; end
	
	if CheatCoreCM then
		CheatCoreCM.IsGod = false;
		CheatCoreCM.IsAmmo = false;
		CheatCoreCM.IsGhost = false;
		player:getModData().IsGod = false;
		player:getModData().IsGhost = false;
		
		CheatCoreCM.IsHunger = false;
		CheatCoreCM.IsThirst = false;
		CheatCoreCM.IsPanic = false;
		CheatCoreCM.IsSanity = false;
		CheatCoreCM.IsStress = false;
		CheatCoreCM.IsFatigue = false;
		CheatCoreCM.IsAnger = false;
		CheatCoreCM.IsPain = false;
		CheatCoreCM.IsSickness = false;
		CheatCoreCM.IsDrunkenness = false;
		CheatCoreCM.IsEndurance = false;
		CheatCoreCM.IsFitness = false;
		
		CheatCoreCM.IsTemperature = false;
		CheatCoreCM.IsWet = false;
		CheatCoreCM.IsUnhappy = false;
		CheatCoreCM.DoPreventDeath = false;
		CheatCoreCM.IsBoredom = false;
		CheatCoreCM.IsRepair = false;
		
		if ISUICheatMenu and ISUICheatMenu.createMenuEntries then
			Events.OnFillWorldObjectContextMenu.Remove(ISUICheatMenu.createMenuEntries);
		end
	end
	
	player:setTimedActionInstantCheat(false);
	player:setMovablesCheat(false);
	player:setMechanicsCheat(false);
	player:setHealthCheat(false);
	player:setFarmingCheat(false);
	player:setBuildCheat(false);
	player:setUnlimitedCarry(false);
	player:setGodMod(false);
	player:setInvisible(false);
	player:setAvoidDamage(false);
	player:setGhostMode(false);
end

local function ProcessPlayer(player, kinkData)
	player = player or getPlayer();
	if not player then return; end
	
	if not player:isAsleep() then
		-- clear (update) players bondage effects and restrictions
		ClearPlayerStats(player, kinkData);
		
		Kinkocalypse.ItemsController.ProcessEquipment(player, kinkData);
		ProcessPlayerRestrictions(player, kinkData);
		ProcessPlayerStats(player, kinkData);
		ProcessPlayerComments(player, kinkData);
		
		ProcessPlayerCheats(player, kinkData);
	end
end

local function ProcessPlayerMovement(player)
	player = player or getPlayer();
	if not player or not player:isLocalPlayer() then return; end
	local kinkData = PlayerController.GetPlayerModData(player);
	if not kinkData then return; end
	
	local enduranceMult = 1.0;
	local tripMult = 1.0;
	local isRunning = false;
	local tripImmediatly = false;
	local tripChance = kinkData.Effects.TripChance;
	local extraArousal = 0.0;
	
	if player:isRunning() then
		enduranceMult = enduranceMult + 0.75;
		tripMult = tripMult + 0.5;
		isRunning = true;
	end
	if player:isSprinting() then
		enduranceMult = enduranceMult + 1.5;
		tripMult = tripMult + 1.0;
		isRunning = true;
	end
	if kinkData.VibrationData.IsVibrating then
		enduranceMult = enduranceMult + 0.25;
		tripMult = tripMult + 0.1;
	end
	
	if kinkData.Restrictions["BlockAnkles"] then
		enduranceMult = enduranceMult + 0.5;
		if isRunning then 
			tripMult = tripMult + 3.0;
			tripImmediatly = true;
		end
	end
	if kinkData.Restrictions["BlockRunning"] then
		enduranceMult = enduranceMult + 0.15;
		if isRunning then
			tripMult = tripMult + 2.0;
		end
	end
	if kinkData.Restrictions["BlockBreath"] then
		enduranceMult = enduranceMult + 0.25;
	end	
	if kinkData.Restrictions["PiercedNipples"] then extraArousal = extraArousal + 0.001; end
	if kinkData.Restrictions["PiercedGenitails"] then extraArousal = extraArousal + 0.001; end

	local enduranceDelta = kinkData.Effects.Stamina * enduranceMult;
	player:getStats():add(CharacterStat.ENDURANCE, enduranceDelta);
	PlayerController.ChangeArousalLevel(player,
		(kinkData.VibrationData.ArousalModOnWalk + extraArousal) * MovementArousalScale, kinkData);
	if not isRunning then tripMult = tripMult * WalkingTripChanceScale; end
	tripChance = tripChance * tripMult;
	
	if kinkData.Effects.MoveNoise >= 1 then
		addSound(nil, kinkData.WorldPos.x, kinkData.WorldPos.y, kinkData.WorldPos.z, kinkData.Effects.MoveNoise, kinkData.Effects.MoveNoise);
	end
	
	if tripImmediatly or Kinkocalypse.GetChance(tripChance) then
		PlayerController.TripCharacter(player, kinkData);
	end
end


-----------------------------------------------
-- 				Handle events				 --
-----------------------------------------------

local function OnAIStateChange(character, currentState, previousState)
	if not character or not instanceof(character, "IsoPlayer") then return; end
	if not character:isLocalPlayer() or character:isDead() then return; end

	local isPlayerInitialized, kinkData = Kinkocalypse.IsPlayerInitialized(character);
	if not kinkData or not isPlayerInitialized then return; end
	
	local stateMachine = character:getStateMachine();
	local doTrip = false;
	
	local handsBlocked = kinkData.Restrictions["BlockHands"] ~= nil;
	local handsTiedFront = kinkData.Restrictions["BlockHandsForward"] ~= nil;
	local handsTiedBack = kinkData.Restrictions["BlockHandsBack"] ~= nil;
	local legsBlocked =  kinkData.Restrictions["BlockAnkles"] ~= nil;
	
	local currentStateName = (currentState and currentState:getName()) or "???";
	local previousStateName = (previousState and previousState:getName()) or "???";
	--character:Say("StateChange - Was: '"..previousStateName.."' | Now: '"..currentStateName.."'");
	
	if currentStateName == "ClimbThroughWindowState" and handsTiedBack then
		character:setVariable("ClimbWindowStarted", true);
		character:setVariable("ClimbWindowEnd", true);
		character:setVariable("ClimbWindowFinished", true);
		doTrip = true;
	elseif currentStateName == "ClimbDownSheetRopeState" and (handsTiedBack or handsBlocked) then
		character:setVariable("ClimbRope", false);
		doTrip = true;
	elseif currentStateName == "ClimbSheetRopeState" and (handsTiedBack or handsBlocked) then
		character:setVariable("ClimbRope", false);
		doTrip = true;
	elseif currentStateName == "ClimbOverFenceState" and (handsTiedBack and legsBlocked) then
		character:setVariable("ClimbingFence", true);
		character:setVariable("ClimbFenceStarted", true);
		character:setVariable("ClimbFenceFinished", true);
		doTrip = true;
	elseif currentStateName == "ClimbOverWallState" and (handsTiedBack or handsBlocked or legsBlocked) then
		--character:setVariable("ClimbingFence", true);
		character:setVariable("ClimbFenceStarted", true);
		character:setVariable("ClimbFenceFinished", true);
		doTrip = true;
	elseif currentStateName == "CloseWindowState" and handsTiedBack then
		character:setVariable("bCloseWindow", false);
	elseif currentStateName == "OpenWindowState" and handsTiedBack then
		character:setVariable("bOpenWindow", false);
	end
	
	if doTrip then
		PlayerController.TripCharacter(character, kinkData);
	end
end
-- maybe handle these states later / or they blocked by other way
--[[
	AttackState
	PlayerAimState
	PlayerGetUpState
	PlayerStrafeState
	SmashWindowState
]]--

local function OnPlayerUpdate(player)
	player = player or getPlayer();
	if not player or not player:isLocalPlayer() then return; end
	if player:isDead() then return; end
	
	local kinkData = PlayerController.GetPlayerModData(player);
	if not kinkData then return; end
	
	PlayerController.UpdateTimer = PlayerController.UpdateTimer + 1;
	if PlayerController.UpdateTimer >= 10 then
		ProcessPlayer(player, kinkData);
		PlayerController.UpdateTimer = 0;
	end
	ProcessPlayerPosition(player, kinkData);
end

local function OnPlayerMove(player)
	PlayerController.MoveTimer = PlayerController.MoveTimer + 1;
	if PlayerController.MoveTimer >= 100 then
		ProcessPlayerMovement(player);
		PlayerController.MoveTimer = 0;
	end
end

local function OnClothingUpdated(character) PlayerController.UpdateTimer = 999; end

local function OnGameStart()
	local player = player or getPlayer();
	if not player or not player:isLocalPlayer() then return; end
	if player:isDead() then return; end
	
	local kinkData = PlayerController.GetPlayerModData(player);
	if not kinkData then return; end
	
	kinkData.IsBlinded = false;
	kinkData.IsDeafed = false;
	ProcessPlayerPosition(player, kinkData);
end

Events.OnGameStart.Add(OnGameStart);
Events.OnPlayerMove.Add(OnPlayerMove);
Events.OnPlayerUpdate.Add(OnPlayerUpdate);
Events.OnClothingUpdated.Add(OnClothingUpdated);
Events.OnAIStateChange.Add(OnAIStateChange);

return PlayerController;
